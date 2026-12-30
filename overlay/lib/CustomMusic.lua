-- Poke Rave custom music library.
-- PLAYER MUSIC has two intentionally different paths:
--   * desktop LINK MUSIC FOLDER keeps the chosen folder as source-of-truth;
--   * ADD MUSIC FILE copies player-selected audio into Poke Rave's private cache.
-- The import path is the mobile-safe fallback when Android/iOS cannot grant a
-- persistent directory token. Source folders are never modified.
local V=...
local mod=V.mod
local C={}
local decoderFromBytes
-- Only use for handles we constructed ourselves. LÖVE's synchronous
-- decoder/source constructors keep their own native references to the data.
local function release1179(obj)
  if (type(obj)=='userdata' or type(obj)=='table') and type(obj.release)=='function' then pcall(obj.release,obj) end
end
local verifiedBytes=setmetatable({},{__mode="k"})
local originalByDigest,originalCatalog={},{}
-- Pass1167. Import evidence belongs to the selected source, never to the
-- filename, an index hint, or a Lua table supplied by a playback caller.
local sessions612=setmetatable({},{__mode='k'})
local sessionSerial612=0
local function proof612(track)
  if type(track)~='table' or not track.custom then return end
  local p=verifiedBytes[track] or sessions612[track]
  if p and p.hash==track.contentHash and p.session==track._streamIdentity and
     p.kind==track.sourceKind and p.file==track.file and p.path==track.externalPath and
     p.cache==track.cacheKey and p.token==track.folderToken and p.relative==track.relativePath then
    return p
  end
end
local function bind612(p,track)
  p.kind,p.file,p.path=track.sourceKind,track.file,track.externalPath
  p.cache,p.token,p.relative=track.cacheKey,track.folderToken,track.relativePath
  return p
end
function C.match612(track)
  local p=proof612(track)
  if p and p.score and not p.score.myBeat and p.kind=='imported' then
    local sha=p.originalSha or p.hash
    if originalByDigest[sha]==p.score then return p.score.file,sha end
  end
  return nil
end
function C.measured612(track)
  local p=proof612(track)
  if not p then return false end
  if p.score then return C.match612(track)~=nil end
  return p.analysis~=nil and p.analysis==track.analysisKey and p.spectrum==track.spectrumKey and
    p.length==track.duration and p.frames==track.analysisCount and p.bands==track.spectrumCount
end
local function digest(bytes)
  if type(bytes)~="string" or not(love and love.data and love.data.hash and love.data.encode) then return nil end
  local ok,value=pcall(function()return love.data.encode("string","hex",love.data.hash("sha256",bytes))end)
  return ok and type(value)=="string" and #value==64 and value or nil
end
function C.registerOriginalCatalog(rows)
  originalCatalog={}
  for _,row in ipairs(rows or {})do originalCatalog[row.file]=row end
  local ok,atlas=pcall(V.require,"DirectorThesisAudioAtlas")
  if ok and type(atlas)=="table" then
    for file,meta in pairs(atlas.tracks or {})do
      if originalCatalog[file] and type(meta.sha256)=="string" then originalByDigest[meta.sha256]=originalCatalog[file] end
    end
  end
end
function C.recordingIdentity495(track)
  local e=proof612(track)
  if not e or not e.score then return nil end
  return {source=e.pcmProof and 'exact_decoded_pcm' or 'exact_file_bytes',file=e.score.file,originalSha=e.originalSha or e.hash,contentHash=e.hash,pcmDigest=e.pcmProof}
end
function C.verifiedScore(track)
  local evidence=proof612(track)
  return evidence and evidence.score or nil
end
C.LINK_INDEX="custom_music/linked_index.tsv" -- v2 legacy single-file index; read for migration
C.LINK_META="custom_music/linked_index.meta"
C.LINK_SHARD_PREFIX="custom_music/linked_index."
C.LINK_SHARD_ROWS=512
C.LINK_SOURCE="custom_music/linked_folder.txt"
C.LINK_DISPLAY="custom_music/linked_folder_display.txt"
C.ANALYSIS_PREFIX="custom_music/analysis_v4/"
C.ANALYSIS_META_PREFIX="custom_music/analysis_meta_v2/"
C.ANALYSIS_RATE=50
C.ANALYSIS_CHANNELS=13
C.SPECTRUM_PREFIX="custom_music/spectrum_v3/"
C.SPECTRUM_RATE=50
C.SPECTRUM_BANDS=32
C.SPECTRUM_EDGES={40,47,56,65,77,91,107,126,149,175,206,243,286,337,397,468,551,650,765,902,1062,1252,1475,1737,2047,2412,2841,3348,3944,4647,5475,6451,7600}
C.IMPORT_INDEX="custom_music/imported_index.tsv"
C.INDEX=C.IMPORT_INDEX -- compatibility alias for older 1.1.0 tests/tools
C.SOURCE=C.LINK_SOURCE
C.INBOX="imports/PokeRaveMusic"
C.MAX_IMPORTED=100
C.MAX_FILES=C.MAX_IMPORTED -- old name now means only the optional import cap
C.MAX_FILE_BYTES=64*1024*1024 -- engine mod.cache per-write ceiling for imported/transient data
C.SUPPORTED={ogg=true,mp3=true,wav=true,flac=true}
C._linked={};C._imported={};C._tracks={};C._loaded=false;C._lastStatus="";C._scanStats={found=0,accepted=0,duplicates=0,empty=0}
C._pendingFolder=false;C._pendingImport=false;C._importSerial=0;C._leaseSerial=0

local loadAnalysisMeta
local clearTrackAnalysis -- resolved after key helpers; clears only retired private imports
local function trim(s) return tostring(s or ""):gsub("^%s+",""):gsub("%s+$","") end
local function extOf(path) return (tostring(path or ""):match("%.([%w]+)$") or ""):lower() end
local function basename(path) return tostring(path or ""):gsub("\\","/"):match("([^/]+)$") or tostring(path or "") end
local function normalizePath(path) return tostring(path or ""):gsub("\\","/"):gsub("/+","/") end
local function safeName(name,ordinal)
  name=basename(name):gsub("[^%w%._%- ]","_"):gsub("^%.*","")
  if name=="" then name="track_"..tostring(ordinal or 1)..".ogg" end
  if #name>96 then local ex="."..extOf(name);name=name:sub(1,math.max(1,92-#ex))..ex end
  return name
end
local function titleOf(name)
  local t=basename(name):gsub("%.[%w]+$","")
  t=t:gsub("[%[_%- ]*[Bb][Pp][Mm][%]_%- ]*%d%d%d?","")
  t=t:gsub("[ _%-]*%d%d%d?%s*[Bb][Pp][Mm]%s*$","")
  t=t:gsub("[ _%-]*[Bb][Pp][Mm]%s*%d%d%d?%s*$","")
  t=t:gsub("[_%-]+"," "):gsub("%s+"," ")
  return trim(t)~="" and trim(t) or "Custom Track"
end
local function bpmOf(name)
  local lower=tostring(name or ""):lower()
  local n=tonumber(lower:match("(%d%d%d?)%s*[_%- ]*bpm") or lower:match("bpm%s*[_%- ]*(%d%d%d?)"))
  if n and n>=70 and n<=220 then return math.floor(n+.5) end
  return 128
end
local HASH_MOD=2147483647
local function showSeedOf(value)
  local h=216613626 % HASH_MOD
  local s=tostring(value or "")
  for i=1,#s do h=(h*16777619+s:byte(i)*131)%HASH_MOD end
  if h<1 then h=1 end
  return h
end
local function customIdentity(path,title)
  local seed=showSeedOf(normalizePath(path).."|"..tostring(title or ""))
  return seed,"custom:"..tostring(seed)
end

-- Give the Smart DJ real musical context for user libraries instead of assigning
-- a random pseudo-genre. Filename/folder genre hints win; otherwise BPM bands
-- provide a useful fallback. Only uncategorizable ties fall back to the stable
-- per-song seed, so the same library builds consistently across boots.
local GENRE_HINTS={
  {"drum[%s_%-]*[&n]?[%s_%-]*bass","dnb",5},{"%f[%a]dnb%f[%A]","dnb",5},
  {"hardstyle","hard_dance",5},{"hard[%s_%-]*dance","hard_dance",5},
  {"psy[%s_%-]*trance","psytrance",5},{"psytrance","psytrance",5},
  {"future[%s_%-]*rave","future_rave",4},{"big[%s_%-]*room","bigroom",5},
  {"bass[%s_%-]*house","bass_house",4},{"future[%s_%-]*house","future_house",4},
  {"progressive[%s_%-]*house","progressive",3},{"progressive","progressive",3},
  {"future[%s_%-]*bass","future_bass",4},{"melodic","melodic",3},
  {"dubstep","dubstep",5},{"trance","trance",4},{"techno","techno",4},
  {"electro","electro",4},{"house","house",3},
}
local function classifyCustom(identity,title,bpm,seed)
  local text=(tostring(identity or "").." "..tostring(title or "")):lower():gsub("\\","/")
  for _,hint in ipairs(GENRE_HINTS) do if text:find(hint[1]) then return hint[2],hint[3] end end
  bpm=tonumber(bpm) or 128
  if bpm>=165 then return "dnb",5 end
  if bpm>=148 then return "hard_dance",5 end
  if bpm>=138 then return "trance",4 end
  if bpm>=132 then return "techno",4 end
  if bpm>=124 then return ((seed or 1)%2==0) and "house" or "electro",3 end
  if bpm>=116 then return "melodic",3 end
  return "downtempo",2
end
local function rowFor(opts)
  opts=opts or {};local file=opts.file or basename(opts.path);local title=opts.title or titleOf(file)
  local bpm=tonumber(opts.bpm) or bpmOf(file)
  local identity=opts.identity or opts.path or file
  local seed,signature=customIdentity(identity,title)
  local family,energy=classifyCustom(identity,title,bpm,seed)
  local row={
    file=file,title=title,style=opts.style or "CUSTOM",bpm=bpm,
    show="custom_live",custom=true,sourceKind=opts.sourceKind or "linked",
    cacheKey=opts.cacheKey,externalPath=opts.externalPath,folderToken=opts.folderToken,
    relativePath=opts.relativePath,showSeed=seed,signatureName=signature,
    family=family,energy=energy,size=tonumber(opts.size),
  }
  -- Hydrate verified recordings only when selected; catalog scans never read the audio.
  row.contentHash=opts.contentHash
  if row.contentHash and loadAnalysisMeta then pcall(loadAnalysisMeta,row) end
  return row
end

local function cacheRead(key)
  if not (mod and mod.cache and type(mod.cache.read)=="function") then return nil end
  local ok,v=pcall(function() return mod.cache:read(key) end);if ok then return v end;return nil
end
local function cacheWrite(key,data)
  if not (mod and mod.cache and type(mod.cache.write)=="function") then return nil,"cache unavailable" end
  local ok,a,b=pcall(function() return mod.cache:write(key,data) end)
  if not ok then return nil,tostring(a) end;if a==false or a==nil then return nil,tostring(b or "cache write failed") end;return true
end
local function cacheDelete(key)
  if not (mod and mod.cache and type(mod.cache.delete)=="function") then return false end
  local ok,v=pcall(function() return mod.cache:delete(key) end);return ok and v~=false
end
local function esc(s) local v=tostring(s or ""):gsub("%%","%%25"):gsub("\t","%%09"):gsub("\r","%%0D"):gsub("\n","%%0A");return v end
local function unesc(s) local v=tostring(s or ""):gsub("%%0[Aa]","\n"):gsub("%%0[Dd]","\r"):gsub("%%09","\t"):gsub("%%25","%%");return v end

local function parseImportedIndex(raw)
  local out={};if type(raw)~="string" then return out end
  for line in raw:gmatch("[^\r\n]+") do if line:sub(1,1)~="#" then
    local file,title,bpm,size,hash=line:match("^([^\t]+)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t(%x+)$")
    if not file then file,title,bpm,size=line:match("^([^\t]+)\t([^\t]*)\t([^\t]*)\t([^\t]*)$") end
    if not file then file,title,bpm=line:match("^([^\t]+)\t([^\t]*)\t([^\t]*)$") end
    if file and C.SUPPORTED[extOf(file)] then out[#out+1]=rowFor{file=file,title=title~="" and title or nil,bpm=bpm,size=size,contentHash=hash,sourceKind="imported",cacheKey="custom_music/files/"..file,identity="imported/"..file} end
  end end;return out
end
local function parseLinkedIndex(raw)
  local out={};if type(raw)~="string" then return out end
  for line in raw:gmatch("[^\r\n]+") do if line:sub(1,1)~="#" then
    local locator,rel,title,bpm,size,token=line:match("^([^\t]*)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t(.*)$")
    locator,rel,title,token=unesc(locator),unesc(rel),unesc(title),unesc(token)
    local source=(token~="" and "host" or "desktop")
    local file=basename(rel~="" and rel or locator)
    if C.SUPPORTED[extOf(file)] then out[#out+1]=rowFor{file=file,title=title~="" and title or nil,bpm=bpm,size=size,sourceKind="linked",externalPath=(source=="desktop" and locator or nil),folderToken=(source=="host" and token or nil),relativePath=rel,identity=(token~="" and token or locator).."/"..rel} end
  end end;return out
end
local function mergeTracks()
  local out,seen={},{ }
  local function add(r)
    local k=tostring(r.sourceKind).."|"..tostring(r.folderToken or r.externalPath or r.cacheKey or "").."|"..tostring(r.relativePath or r.file or "")
    if not seen[k] then seen[k]=true;out[#out+1]=r end
  end
  for _,r in ipairs(C._linked) do add(r) end
  for _,r in ipairs(C._imported) do add(r) end
  C._tracks=out;return out
end
local function shardKey(generation,index)
  return C.LINK_SHARD_PREFIX..tostring(generation).."."..string.format("%06d",index)..".tsv"
end
local function parseLinkMeta(raw)
  if type(raw)~="string" then return nil end
  local version,generation,shards,count=raw:match("^([^\t\r\n]+)\t([^\t\r\n]+)\t(%d+)\t(%d+)")
  if version~="v3" or not generation then return nil end
  return {generation=generation,shards=tonumber(shards) or 0,count=tonumber(count) or 0}
end
local function readLinkedIndex()
  local meta=parseLinkMeta(cacheRead(C.LINK_META))
  if meta and meta.shards>=0 then
    local out={}
    for i=1,meta.shards do
      local rows=parseLinkedIndex(cacheRead(shardKey(meta.generation,i)))
      for _,r in ipairs(rows) do out[#out+1]=r end
    end
    if #out==meta.count then return out end
  end
  return parseLinkedIndex(cacheRead(C.LINK_INDEX))
end
function C.reload()
  C.cancelNext1177()
  C._linked=readLinkedIndex();C._imported=parseImportedIndex(cacheRead(C.IMPORT_INDEX));C._loaded=true;return mergeTracks()
end
function C.tracks() if not C._loaded then C.reload() end;return C._tracks end
function C.linkedTracks() if not C._loaded then C.reload() end;return C._linked end
function C.importedTracks() if not C._loaded then C.reload() end;return C._imported end
function C.count() return #C.tracks() end
function C.linkedCount() return #C.linkedTracks() end
function C.importedCount() return #C.importedTracks() end
function C.status() return C._lastStatus end
function C.inboxPath() return C.INBOX end
local function folderNameFromSource(source)
  source=trim(source)
  local path=source:match("^path:(.*)$")
  if path and path~="" then return basename(path:gsub("/$","")) end
  return nil
end
function C.folderDisplayLabel()
  local label=trim(cacheRead(C.LINK_DISPLAY))
  if label=="" then label=folderNameFromSource(cacheRead(C.LINK_SOURCE)) or "" end
  if label=="" and #C.linkedTracks()>0 then label="SELECTED FOLDER" end
  if label=="" then return "CHOOSE" end
  if #label>18 then label=label:sub(1,15).."..." end
  return label
end
function C.folderDisplayFull()
  local label=trim(cacheRead(C.LINK_DISPLAY))
  if label~="" then return label end
  return folderNameFromSource(cacheRead(C.LINK_SOURCE)) or ""
end

-- Commit the imported-song catalog last. Mod cache normally stages each write,
-- but a faulty adapter can report success for truncated data or a failed write.
-- A reported success is never enough to publish a song or lose the prior index.
local function writeImportedIndex(rows)
  local lines={"# Poke Rave imported Player Music v3 (max 100 private-cache tracks)"}
  for _,r in ipairs(rows) do
    local columns={r.file,r.title,tostring(r.bpm or 128),tostring(r.size or "")}
    if r.contentHash then columns[5]=r.contentHash end
    lines[#lines+1]=table.concat(columns,"\t")
  end
  local body=table.concat(lines,"\n").."\n"
  local previous=cacheRead(C.IMPORT_INDEX)
  local ok,err=cacheWrite(C.IMPORT_INDEX,body)
  if ok and cacheRead(C.IMPORT_INDEX)==body then
    C._loaded=false;C.reload();return true
  end
  -- Restore only this importer's index revision. Never delete pre-existing
  -- audio files or replace another writer's unrelated cache records.
  local observed=cacheRead(C.IMPORT_INDEX)
  if observed~=previous then
    if previous==nil then
      if not cacheDelete(C.IMPORT_INDEX) or cacheRead(C.IMPORT_INDEX)~=nil then
        return nil,"Player Music catalog verification failed; incomplete index requires recovery"
      end
    else
      local restored=cacheWrite(C.IMPORT_INDEX,previous)
      if not restored or cacheRead(C.IMPORT_INDEX)~=previous then
        return nil,"Player Music catalog verification failed; prior index requires recovery"
      end
    end
  end
  return nil,tostring(err or "Player Music catalog write did not verify")
end
local function linkedLine(r)
  return table.concat({esc(r.externalPath or ""),esc(r.relativePath or r.file or ""),esc(r.title or ""),tostring(r.bpm or 128),tostring(r.size or ""),esc(r.folderToken or "")},"\t")
end
local function newShardGeneration(rows)
  local first=rows[1] and (rows[1].relativePath or rows[1].externalPath or rows[1].file) or ""
  local last=rows[#rows] and (rows[#rows].relativePath or rows[#rows].externalPath or rows[#rows].file) or ""
  C._indexGenerationSerial=(C._indexGenerationSerial or 0)+1
  return tostring(showSeedOf(table.concat({#rows,first,last,os.time and os.time() or 0,
    os.clock and math.floor(os.clock()*1000000) or 0,C._indexGenerationSerial},"|")))
end
local function deleteShardSet(meta)
  if not meta then return end
  for i=1,meta.shards or 0 do cacheDelete(shardKey(meta.generation,i)) end
end
-- Pass904: Publish linked folders only after every shard has survived a byte-exact
-- readback. The manifest is the commit marker; until it verifies, the previous
-- library remains the only published library, including on an interrupted scan.
-- Do not treat a "success" return from an unreliable cache adapter as durable.
local function writeLinkedIndex(rows,sourceLabel,displayLabel)
  rows=rows or {}
  local baseline=cacheRead(C.LINK_META)
  local previous=parseLinkMeta(baseline)
  local shardCount=math.ceil(#rows/C.LINK_SHARD_ROWS)
  local generation
  local free=false
  -- Never overwrite a pre-existing generation, including an orphan from a
  -- failed earlier attempt. A catalog commit must not mutate the previous one.
  for attempt=1,16 do
    generation=newShardGeneration(rows)
    free=not(previous and previous.generation==generation)
    if free then
      for i=1,shardCount do
        if cacheRead(shardKey(generation,i))~=nil then free=false;break end
      end
    end
    if free then break end
  end
  if not free then return nil,"could not allocate unused linked-index generation" end
  local staged={}
  local function discardStaged()
    for _,key in ipairs(staged) do cacheDelete(key) end
  end
  for shard=1,shardCount do
    local lines={"# Poke Rave linked custom music v3 shard "..shard.."/"..shardCount.." - metadata only"}
    local first=(shard-1)*C.LINK_SHARD_ROWS+1
    local last=math.min(#rows,shard*C.LINK_SHARD_ROWS)
    for i=first,last do lines[#lines+1]=linkedLine(rows[i]) end
    local key=shardKey(generation,shard)
    local body=table.concat(lines,"\n").."\n"
    staged[#staged+1]=key
    local ok,err=cacheWrite(key,body)
    if not ok or cacheRead(key)~=body then
      discardStaged()
      return nil,tostring(err or ("linked-index shard "..shard.." did not verify"))
    end
  end
  if cacheRead(C.LINK_META)~=baseline then
    discardStaged()
    return nil,"linked catalog changed during refresh; old library left untouched"
  end
  local metaBody=("v3\t%s\t%d\t%d\n"):format(generation,shardCount,#rows)
  local ok,err=cacheWrite(C.LINK_META,metaBody)
  if not ok or cacheRead(C.LINK_META)~=metaBody then
    -- A partial or false-success manifest write must never retire old shards.
    local observed=cacheRead(C.LINK_META)
    local restored=observed==baseline
    if not restored then
      if baseline==nil then
        restored=cacheDelete(C.LINK_META) and cacheRead(C.LINK_META)==nil
      else
        local restoredWrite=cacheWrite(C.LINK_META,baseline)
        restored=restoredWrite and cacheRead(C.LINK_META)==baseline
      end
    end
    if restored then
      discardStaged()
      return nil,tostring(err or "linked-index manifest did not verify; old catalog restored")
    end
    -- Do not destroy any data a broken manifest may now reference.
    return nil,"linked-index manifest recovery required; staged shards preserved"
  end
  -- The commit marker now names fully verified data. Only now retire old
  -- generations/legacy index and refresh the in-memory music list.
  if not previous or previous.generation~=generation then deleteShardSet(previous) end
  cacheDelete(C.LINK_INDEX)
  local metadataWarning
  if sourceLabel~=nil then
    local body=tostring(sourceLabel).."\n"
    local accepted=cacheWrite(C.LINK_SOURCE,body)
    if not accepted or cacheRead(C.LINK_SOURCE)~=body then
      metadataWarning="folder location metadata did not verify"
    end
  end
  local shown=displayLabel or folderNameFromSource(sourceLabel or "")
  if shown and shown~="" then
    local body=tostring(shown).."\n"
    local accepted=cacheWrite(C.LINK_DISPLAY,body)
    if not accepted or cacheRead(C.LINK_DISPLAY)~=body then
      metadataWarning=metadataWarning and (metadataWarning.."; display label did not verify")
        or "folder display metadata did not verify"
    end
  end
  C._loaded=false;C.reload()
  return true,metadataWarning
end

local function detectAudioExt(data)
  if type(data)~="string" or #data<4 then return nil end
  if data:sub(1,4)=="OggS" then return "ogg" end
  if data:sub(1,4)=="fLaC" then return "flac" end
  if #data>=12 and data:sub(1,4)=="RIFF" and data:sub(9,12)=="WAVE" then return "wav" end
  if data:sub(1,3)=="ID3" then return "mp3" end
  local a,b=data:byte(1,2);if a==0xFF and b and b>=0xE0 then return "mp3" end
  return nil
end

-- All-or-nothing index publication for a chosen import batch. Audio is
-- prepared and read back first; until the catalog commits, none of it is
-- described as an imported song. Existing files (even unindexed orphans) are
-- never overwritten by another import with the same display filename.
local function importBytes(entries)
  entries=entries or {}
  local baseline=cacheRead(C.IMPORT_INDEX)
  local rows=parseImportedIndex(baseline)
  local used={};for _,r in ipairs(rows) do used[r.file]=true end
  local added,skipped=0,0
  local created={}
  for _,entry in ipairs(entries) do
    if #rows>=C.MAX_IMPORTED then skipped=skipped+1
    else
      local data=entry.data;local ex=extOf(entry.name);if not C.SUPPORTED[ex] then ex=detectAudioExt(data) end
      local readable=true
      if ex and type(data)=="string" and #data<=C.MAX_FILE_BYTES and love and love.sound and love.sound.newDecoder and love.filesystem and love.filesystem.newFileData then
        local dec=decoderFromBytes(data,entry.name)
        readable=false
        if dec and type(dec.decode)=="function" then
          local ok,first=pcall(dec.decode,dec)
          if ok and first then
            local counted,n=pcall(first.getSampleCount,first)
            readable=counted and type(n)=='number' and n>0
            release1179(first)
          end
        end
        release1179(dec)
      end
      if ex and C.SUPPORTED[ex] and readable and type(data)=="string" and #data>0 and #data<=C.MAX_FILE_BYTES then
        C._importSerial=C._importSerial+1
        local sourceName=tostring(entry.name or "")
        if not C.SUPPORTED[extOf(sourceName)] then sourceName=(entry.title or ("Player Track "..string.format("%02d",#rows+1))).."."..ex end
        local name=safeName(sourceName,#rows+1);if extOf(name)~=ex then name=name:gsub("%.[^%.]+$","").."."..ex end
        local stem=name:gsub("(%.[^%.]+)$","");local suffix=name:match("(%.[^%.]+)$") or ("."..ex);local base=stem;local n=2
        local key="custom_music/files/"..name
        while used[name] or cacheRead(key)~=nil do
          name=base.."_"..n..suffix;n=n+1;key="custom_music/files/"..name
        end
        local ok=cacheWrite(key,data)
        if ok and cacheRead(key)==data then
          used[name]=true;created[#created+1]={key=key,bytes=data}
          added=added+1
          rows[#rows+1]={file=name,title=entry.title or titleOf(sourceName),bpm=entry.bpm or bpmOf(sourceName),size=#data,contentHash=digest(data)}
        else
          -- The filename was unused before this write. Do not let a partial
          -- binary persist and be mistaken for a complete audio import.
          if cacheRead(key)~=nil then cacheDelete(key) end
          skipped=skipped+1
        end
      else skipped=skipped+1 end
    end
  end
  if added>0 then
    if cacheRead(C.IMPORT_INDEX)~=baseline then
      C._lastStatus="Player Music catalog changed during import; no new songs published. Prepared audio kept for recovery."
      C._loaded=false;C.reload();return 0,skipped+added
    end
    local committed,why=writeImportedIndex(rows)
    if not committed then
      local cleaned=0
      -- If another writer touched the index, leave prepared audio for manual
      -- recovery rather than risk deleting a newly referenced file.
      if cacheRead(C.IMPORT_INDEX)==baseline then
        for _,item in ipairs(created) do
          if cacheRead(item.key)==item.bytes and cacheDelete(item.key) then cleaned=cleaned+1 end
        end
      end
      C._loaded=false;C.reload()
      C._lastStatus=("Player Music import not saved: %s. %d/%d new audio copies cleaned; no success reported.")
        :format(tostring(why),cleaned,#created)
      return 0,skipped+added
    end
  end
  C._lastStatus=("Added %d Player Music track%s. %d/%d saved locally%s")
    :format(added,added==1 and "" or "s",#rows,C.MAX_IMPORTED,skipped>0 and ("; skipped "..skipped) or "")
  return added,skipped
end

local function engine(name) local ok,m=pcall(require,name);if ok then return m end;return nil end
-- Pass928: optional bounded pipe reads prevent a restricted desktop host
-- from buffering an arbitrarily large selected song through popen('*a').
-- The default unlimited mode remains only for existing small UI/scan commands;
-- all fallback audio byte transports below MUST supply a byte ceiling.
local function shellRead(command,mode,maxOutputBytes)
  local function consume(pipe,close)
    local cap=maxOutputBytes and math.max(0,math.floor(maxOutputBytes))
    local ok,data=pcall(function() return pipe:read(cap and (cap+1) or "*a") end)
    pcall(close,pipe)
    if not ok or type(data)~="string" then return nil,"unreadable" end
    if cap and #data>cap then return nil,"too_large" end
    return data
  end
  local H=engine("src.core.HostShell")
  if H and type(H.popen)=="function" then
    local ok,p=pcall(H.popen,command,mode or "r",{envPrefix=""})
    if not ok or not p then return nil,"unreadable" end
    return consume(p,function(handle)
      if H.pclose then H.pclose(handle) elseif handle.close then handle:close() end
    end)
  end
  -- Alternate/Gen2 desktop hosts can use the shell fallback for textual scans
  -- and BASE64, never for uncapped audio byte reads.
  if io and type(io.popen)=="function" then
    local ok,p=pcall(io.popen,command,mode or "r")
    if not ok or not p then return nil,"unreadable" end
    return consume(p,function(handle)if handle.close then handle:close()end end)
  end
  return nil,"unreadable"
end
-- In the absence of HostShell, use POSIX single-argument quoting, not double
-- quotes: double quotes still expand $(), backticks and shell variables inside
-- a player-chosen filename or folder name. Windows PowerShell uses psSingle.
local function shellQuote(s)
  local H=engine("src.core.HostShell")
  if H and type(H.quote)=="function" then return H.quote(s) end
  return "'"..tostring(s or ""):gsub("'", "'\\''").."'"
end
local function inferredOs()
  if love and love.system and type(love.system.getOS)=="function" then local ok,v=pcall(love.system.getOS);if ok and type(v)=="string" and v~="" then return v end end
  if jit and type(jit.os)=="string" then if jit.os=="OSX" then return "OS X" end;return jit.os end
  if package and package.config and package.config:sub(1,1)=="\\" then return "Windows" end
  return "Unknown"
end
local function platform()
  local P=engine("src.core.Platform");local d=nil
  if P and type(P.detect)=="function" then local ok,v=pcall(P.detect);if ok and type(v)=="table" then d=v end end
  d=d or {};local osName=tostring(d.os or inferredOs() or "Unknown")
  local mobile=(d.mobile==true) or osName=="Android" or osName=="iOS"
  local spawn=d.canSpawnProcess
  if spawn==nil then spawn=(not mobile) and io and type(io.popen)=="function" or false end
  return {os=osName,canSpawnProcess=spawn==true,mobile=mobile,hasNativePicker=d.hasNativePicker}
end
local function psSingle(s) return "'"..tostring(s or ""):gsub("'","''").."'" end
local function mediaFolders() return mod and (mod.mediaFolders or mod.media_folders or mod.media) or nil end
local function persistenceFs() local S=engine("src.core.SaveData");return S and S.persistenceFs and S.persistenceFs() or nil end
function C.isMobile() local p=platform();local osName=tostring(p and p.os or "Unknown");return (p and p.mobile==true) or osName=="Android" or osName=="iOS" end

-- Player-facing capability gate. Folder linking is intentionally desktop-only
-- in 1.1.46; mobile uses ADD MUSIC FILE through the Recomp-owned document picker.
function C.folderCapability()
  local p=platform();local osName=tostring(p and p.os or "Unknown")
  local mobile=(p and p.mobile==true) or osName=="Android" or osName=="iOS"
  -- 1.1.46 UX rule: folder linking is a desktop workflow. Mobile always shows
  -- the row disabled and uses ADD MUSIC FILE instead, even if an experimental
  -- host happens to expose a directory token. This keeps the UI predictable.
  if mobile then return {available=false,mode="mobile_import",mobile=true,os=osName} end
  local M=mediaFolders();local chooser=M and (M.choose or M.select or M.requestFolder) or nil
  if type(chooser)=="function" then return {available=true,mode="host",mobile=false,os=osName} end
  if p and p.canSpawnProcess then return {available=true,mode="desktop",mobile=false,os=osName} end
  return {available=false,mode="unsupported",mobile=false,os=osName}
end
function C.folderLinkAvailable() return C.folderCapability().available==true end
function C.folderActionLabel()
  local cap=C.folderCapability()
  if cap.available then
    local n=C.linkedCount and C.linkedCount() or 0
    local label=C.folderDisplayLabel()
    if n>0 then return (tostring(n).." SONGS | "..label):sub(1,28) end
    return label
  end
  return cap.mobile and "DESKTOP ONLY" or "UNAVAILABLE"
end
function C.libraryStatus()
  local st=C._scanStats or{}
  return {linked=C.linkedCount(),imported=C.importedCount(),total=C.count(),folder=C.folderDisplayFull(),found=tonumber(st.found)or 0,accepted=tonumber(st.accepted)or 0,duplicates=tonumber(st.duplicates)or 0,empty=tonumber(st.empty)or 0,lastStatus=C._lastStatus}
end

local function chooseDesktopFolder(osName)
  if osName=="Windows" then
    local cmd='powershell -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; $d=New-Object System.Windows.Forms.FolderBrowserDialog; $d.Description=\'Choose Poke Rave music folder\'; if($d.ShowDialog() -eq \'OK\'){[Console]::Write($d.SelectedPath)}"'
    return trim(shellRead(cmd,"r"))
  elseif osName=="OS X" then return trim(shellRead("osascript -e "..shellQuote('POSIX path of (choose folder with prompt "Choose Poke Rave music folder")'),"r"))
  elseif osName=="Linux" then
    local path=trim(shellRead("zenity --file-selection --directory --title="..shellQuote("Choose Poke Rave music folder").." 2>/dev/null","r"));if path=="" then path=trim(shellRead("kdialog --getexistingdirectory . 2>/dev/null","r")) end;return path
  end;return nil
end
local function chooseDesktopAudioFile(osName)
  if osName=="Windows" then
    local cmd='powershell -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; $d=New-Object System.Windows.Forms.OpenFileDialog; $d.Title=\'Add Player Music\'; $d.Filter=\'Audio (*.ogg;*.mp3;*.wav;*.flac)|*.ogg;*.mp3;*.wav;*.flac|All files (*.*)|*.*\'; if($d.ShowDialog() -eq \'OK\'){[Console]::Write($d.FileName)}"'
    return trim(shellRead(cmd,"r"))
  elseif osName=="OS X" then
    return trim(shellRead("osascript -e "..shellQuote('POSIX path of (choose file with prompt "Add Player Music")'),"r"))
  elseif osName=="Linux" then
    local path=trim(shellRead("zenity --file-selection --title="..shellQuote("Add Player Music").." --file-filter="..shellQuote("Audio | *.ogg *.mp3 *.wav *.flac").." 2>/dev/null","r"))
    if path=="" then path=trim(shellRead("kdialog --getopenfilename . "..shellQuote("*.ogg *.mp3 *.wav *.flac|Audio").." 2>/dev/null","r")) end
    return path
  end
  return nil
end
local function relativeTo(folder,path)
  local f=normalizePath(folder):gsub("/$","");local p=normalizePath(path);if p:sub(1,#f)==f then return p:sub(#f+1):gsub("^/","") end;return basename(p)
end
-- A completed directory scan is NOT the same thing as an empty shell output.
-- With the old best-effort "find" / Get-ChildItem path, an inaccessible drive,
-- an interrupted listing, or a shell failure silently published an empty Player
-- Music catalog on the next refresh. Only an explicit successful END marker can
-- authorize replacing an existing linked index, including replacing it with an
-- intentionally empty (but accessible) folder.
local DESKTOP_SCAN_DONE="__POKE_RAVE_PLAYER_MUSIC_SCAN_COMPLETE_905__"
local function listDesktop(folder,osName)
  if type(folder)~="string" or folder=="" then
    return nil,"no desktop music folder selected"
  end
  local text
  if osName=="Windows" then
    -- PowerShell -ErrorAction Stop is essential: inaccessible subfolders must
    -- terminate enumeration rather than create a partial, publishable catalog.
    -- [char]9 is a real tab; a single-quoted `t would be a literal two chars.
    local cmd="powershell -NoProfile -Command \"$ErrorActionPreference='Stop'; try { Get-ChildItem -LiteralPath "..psSingle(folder).." -File -Recurse -ErrorAction Stop | Where-Object { @('.ogg','.mp3','.wav','.flac') -contains $_.Extension.ToLowerInvariant() } | ForEach-Object { [Console]::WriteLine(($_.FullName + [char]9 + $_.Length)) }; [Console]::WriteLine('"..DESKTOP_SCAN_DONE.."') } catch { exit 1 }\""
    text=shellRead(cmd,"r")
  elseif osName=="OS X" or osName=="Linux" then
    local find="find "..shellQuote(folder).." -type f \\( -iname '*.ogg' -o -iname '*.mp3' -o -iname '*.wav' -o -iname '*.flac' \\) "
    -- BSD/macOS find lacks GNU -printf. An empty folder still prints the
    -- completion marker, but a failed find (even with partial rows) does not.
    local format=(osName=="OS X") and "-print" or "-printf '%p\\t%s\\n'"
    text=shellRead(find..format.." 2>/dev/null && printf '%s\\n' "..shellQuote(DESKTOP_SCAN_DONE),"r")
  else
    return nil,"desktop music scanner is unavailable on this operating system"
  end
  local output=tostring(text or "")
  -- Requiring the *final* nonblank line rules out a successful partial prefix
  -- followed by a crashed process or a malformed/corrupted shell response.
  if output:match("([^\r\n]+)%s*$")~=DESKTOP_SCAN_DONE then
    return nil,"directory scan did not complete; previous Player Music library kept"
  end
  local rows,seen={},{}
  local found,duplicates,empty,malformed=0,0,0,0
  local root=normalizePath(folder):gsub("/+$","")
  local boundary=root.."/"
  for line in output:gmatch("[^\r\n]+") do
    if line~=DESKTOP_SCAN_DONE then
      local path,size
      if osName=="OS X" then path=line else path,size=line:match("^(.-)\t(%d+)$") end
      path=path and trim(path) or ""
      local canonical=normalizePath(path)
      local within=canonical:sub(1,#boundary)==boundary
      if osName=="Windows" then within=canonical:sub(1,#boundary):lower()==boundary:lower() end
      if path=="" or not within or not C.SUPPORTED[extOf(path)] or (osName~="OS X" and size==nil) then
        malformed=malformed+1
      else
        found=found+1
        local nsize=tonumber(size)
        if nsize and nsize<=0 then empty=empty+1 else
          -- Windows paths are case-insensitive. On a case-sensitive Linux or
          -- macOS volume, Mix.MP3 and mix.mp3 can be distinct playable tracks.
          local identity=(osName=="Windows") and canonical:lower() or canonical
          if seen[identity] then duplicates=duplicates+1 else
            seen[identity]=true
            rows[#rows+1]=rowFor{file=basename(path),title=titleOf(path),bpm=bpmOf(path),sourceKind="linked",externalPath=path,relativePath=relativeTo(folder,path),size=size,identity=path}
          end
        end
      end
    end
  end
  if malformed>0 then
    return nil,("directory scan returned %d malformed or out-of-folder entr%s; previous Player Music library kept")
      :format(malformed,malformed==1 and "y" or "ies")
  end
  C._scanStats={found=found,accepted=#rows,duplicates=duplicates,empty=empty}
  table.sort(rows,function(a,b)return tostring(a.relativePath):lower()<tostring(b.relativePath):lower() end)
  return rows,nil
end
local function readExternalDirect(path)
  if type(path)~="string" or path=="" then return nil end
  local ok,f=pcall(io.open,path,"rb")
  if not ok or not f then return nil end
  local okSize,size=pcall(function() local n=f:seek("end");f:seek("set",0);return n end)
  if okSize and tonumber(size) and tonumber(size)>C.MAX_FILE_BYTES then pcall(function() f:close() end);return nil,"too_large" end
  -- A seek may be unsupported or a file may grow between seek and read.
  -- Never fall back to read('*a'): one bounded read detects both conditions.
  local okRead,data=pcall(function() return f:read(C.MAX_FILE_BYTES+1) end)
  pcall(function() f:close() end)
  if okRead and type(data)=="string" then
    if #data>C.MAX_FILE_BYTES then return nil,"too_large" end
    if okSize and type(size)=="number" and #data~=size then return nil,"changed" end
    if #data>0 then return data end
  end
  return nil,"unreadable"
end
local function decodeBase64(text)
  text=trim(text)
  if text=="" then return nil end
  if love and love.data and type(love.data.decode)=="function" then
    local ok,v=pcall(love.data.decode,"string","base64",text)
    if ok and type(v)=="string" and #v>0 then return v end
  end
  return nil
end
local function readExternal(path,osName)
  -- Normal desktop installs can read the folder path selected by the player
  -- directly. Prefer this over a subprocess: it is binary-safe on Windows and
  -- avoids cmd.exe / PowerShell pipe text-mode corruption.
  local direct,why=readExternalDirect(path)
  if direct then return direct end
  -- A changed direct file cannot be silently retried via a second reader:
  -- that could publish a mixed/truncated recording after the original check.
  if why=="too_large" or why=="changed" then return nil,why end
  if osName=="Windows" then
    -- Open the *same file handle* used for the size check. ReadBytes(length)
    -- cannot allocate beyond the configured cap, and ReadByte catches growth
    -- while reading. Only Base64 crosses the Windows text-mode subprocess pipe.
    local oversized="__POKE_RAVE_PLAYER_MUSIC_TOO_LARGE_928__"
    local cmd="powershell -NoProfile -Command \"$ErrorActionPreference='Stop'; $s=[IO.File]::OpenRead("..psSingle(path).."); try { if($s.Length -gt "..C.MAX_FILE_BYTES..") { [Console]::Write('"..oversized.."') } else { $r=New-Object System.IO.BinaryReader($s); $b=$r.ReadBytes([int]$s.Length); if($b.Length -ne $s.Length -or $s.ReadByte() -ge 0) { exit 1 }; [Console]::Write([Convert]::ToBase64String($b)) } } finally { $s.Dispose() }\""
    local encoded,whyPipe=shellRead(cmd,"r",math.ceil(C.MAX_FILE_BYTES/3)*4+128)
    if encoded==oversized or whyPipe=="too_large" then return nil,"too_large"end
    if type(encoded)~="string"then return nil,"unreadable"end
    local data=decodeBase64(encoded)
    if type(data)=="string" then
      if #data>C.MAX_FILE_BYTES then return nil,"too_large"end
      if #data>0 then return data end
    end
    return nil,"unreadable"
  elseif osName=="Linux" or osName=="OS X" then
    -- A separately bounded size probe keeps cat from reading huge files. The
    -- bounded pipe read also detects growth between the probe and the copy.
    local quoted=shellQuote(path)
    local sizeText=shellRead("wc -c < "..quoted,"r",64)
    local bytes=type(sizeText)=="string"and tonumber(sizeText:match("^%s*(%d+)%s*$"))or nil
    if not bytes then return nil,"size_unavailable"end
    if bytes>C.MAX_FILE_BYTES then return nil,"too_large"end
    local data,whyPipe=shellRead("cat < "..quoted,"r",C.MAX_FILE_BYTES)
    if whyPipe then return nil,whyPipe end
    if type(data)~="string" or #data~=bytes or #data==0 then return nil,"unreadable"end
    return data
  end
  return nil,"unreadable"
end

local MOBILE_STAGE="picked_mod.zip"
local PICK_ERROR="pick_error.flag"
local function stageInfo(path)
  local fs=persistenceFs();if not(fs and fs.getInfo) then return nil,fs end
  local ok,info=pcall(fs.getInfo,path,"file");return ok and info or nil,fs
end
local function stageRead(path)
  local info,fs=stageInfo(path);if not info or not fs or type(fs.read)~="function" then return nil,info end
  if tonumber(info.size) and tonumber(info.size)>C.MAX_FILE_BYTES then return false,info end
  -- The persistence adapter may omit size metadata or ignore its size hint.
  -- Reject the returned buffer too, even when getInfo() did not know its size.
  local ok,data=pcall(fs.read,path,C.MAX_FILE_BYTES+1)
  if ok and type(data)=="string" and #data>C.MAX_FILE_BYTES then return false,info end
  if ok then return data,info end
  return nil,info
end
local function stageRemove(path)
  local fs=persistenceFs();if fs and type(fs.remove)=="function" then pcall(fs.remove,path) end
end
local function mobilePickSkip()
  local fs=persistenceFs();local skip={}
  if fs and type(fs.getDirectoryItems)=="function" then
    local ok,names=pcall(fs.getDirectoryItems,"")
    if ok and type(names)=="table" then for _,name in ipairs(names) do if tostring(name):lower():match("%.zip$") and name~=MOBILE_STAGE then skip[name]=true end end end
  end
  return skip
end
local function beginMobileImport()
  -- iOS dismiss/cancel does not publish pick_error.flag. If the player is back
  -- in-game and presses ADD MUSIC FILE again while no result/error exists, the
  -- prior picker is necessarily gone, so allow a clean re-open instead of
  -- leaving the row stuck on PICKER OPEN for the rest of the session. Android
  -- publishes a result/error and therefore stays on the normal consume path.
  if C._pendingImport then
    -- A staged result belongs to the outstanding request, including an
    -- oversize result. Only pollMobileImport may consume it.
    if stageInfo(MOBILE_STAGE) or stageInfo(PICK_ERROR) then
      C._lastStatus="Finishing the previous music selection...";return false
    end
    C._pendingImport=false
  end
  -- This is a shared mod inbox. Never open another picker over a pending
  -- mod, even when size is unknown, zero, or beyond the music import limit.
  -- The ownership check needs only metadata, never a complete file read.
  if stageInfo(MOBILE_STAGE) then
    C._lastStatus="A pending mod-import file is already waiting in the Recomp inbox. Finish or clear that import before adding Player Music.";return false
  end
  local R=engine("src.import.RomImporter")
  if not(R and type(R.chooseMod)=="function") then C._lastStatus="This Recomp build does not expose the mobile document picker needed for Player Music import.";return false end
  -- Reuse the engine-owned SAF / Files picker without installing anything as a
  -- mod. chooseMod only needs these fields to open its native `mod` picker;
  -- Poke Rave consumes picked_mod.zip itself on return before the launcher sees it.
  local fake={workState=nil,isNX=false,nativePicker=false,android=true,pickSkip=mobilePickSkip(),modNotice=nil}
  fake.ensureModsInboxDir=function() return true end
  fake.rescanModsAction=function() end
  fake._installMod=function(self) self.modNotice={ok=false,text="reserved for Poke Rave Player Music"} end
  local ok,err=pcall(R.chooseMod,fake)
  if not ok or not fake.pickPending then C._lastStatus="Could not open the mobile music picker: "..tostring(err or "picker unavailable");return false end
  C._pendingImport=true;C._lastStatus="Choose an OGG, MP3, WAV or FLAC file. Poke Rave will copy it into Player Music when you return.";return true
end
local function pollMobileImport()
  if not C._pendingImport then return false end
  local errData=stageRead(PICK_ERROR)
  if type(errData)=="string" then
    stageRemove(PICK_ERROR);C._pendingImport=false
    if errData:find("cancelled:",1,true)==1 then C._lastStatus="Music selection cancelled." else C._lastStatus="Android/iOS could not read that music file. Try the system Files/Documents picker." end
    return false
  end
  local data,info=stageRead(MOBILE_STAGE)
  if data==false then stageRemove(MOBILE_STAGE);C._pendingImport=false;C._lastStatus=("That music file is too large. Player Music imports are limited to %d MB per file."):format(math.floor(C.MAX_FILE_BYTES/1024/1024));return false end
  if type(data)~="string" or #data==0 then return false end
  local ex=detectAudioExt(data)
  if not ex then stageRemove(MOBILE_STAGE);C._pendingImport=false;C._lastStatus="That file is not a supported OGG, MP3, WAV or FLAC recording.";return false end
  stageRemove(MOBILE_STAGE);C._pendingImport=false
  local ordinal=C.importedCount()+1
  local added=importBytes{{name=("Player Track %02d.%s"):format(ordinal,ex),title=("Player Track %02d"):format(ordinal),data=data}}
  return (tonumber(added) or 0)>0
end

function C.importFileAvailable()
  local p=platform()
  if C.isMobile() then
    if p and p.hasNativePicker==false then return false end
    local R=engine("src.import.RomImporter")
    return R and type(R.chooseMod)=="function"
  end
  return p and p.canSpawnProcess==true
end
function C.importFileActionLabel()
  if C._pendingImport then return "PICKER OPEN" end
  if not C.importFileAvailable() then return "UNAVAILABLE" end
  return ("ADD FILE (%d/%d)"):format(C.importedCount(),C.MAX_IMPORTED)
end
function C.importFile()
  if C.importedCount()>=C.MAX_IMPORTED then C._lastStatus=("Player Music local storage is full (%d files). Clear saved music or use a desktop linked folder."):format(C.MAX_IMPORTED);return 0 end
  if C.isMobile() then return beginMobileImport() and 0 or 0 end
  local p=platform();if not(p and p.canSpawnProcess) then C._lastStatus="Player Music file import is unavailable on this host.";return 0 end
  local path=chooseDesktopAudioFile(p.os);if not path or path=="" then C._lastStatus="Music selection cancelled.";return 0 end
  local data,readWhy=readExternal(path,p.os)
  if type(data)~="string" or #data==0 then
    if readWhy=="too_large"then
      C._lastStatus=("That music file exceeds the safe %d MB local-import limit. Use a desktop linked folder when direct streaming is available."):format(math.floor(C.MAX_FILE_BYTES/1024/1024))
    elseif readWhy=="size_unavailable"then
      C._lastStatus="Could not verify the selected music file size; no import was attempted."
    else C._lastStatus="Could not read the selected music file."end
    return 0
  end
  local ex=detectAudioExt(data) or extOf(path);if not C.SUPPORTED[ex] then C._lastStatus="That file is not a supported OGG, MP3, WAV or FLAC recording.";return 0 end
  local added=importBytes{{name=basename(path),data=data}};if added==0 and C._lastStatus:find("Added 0",1,true) then C._lastStatus="Could not decode a playable recording from the selected file." end;return added
end
function C.clearImported()
  local rows=C.importedTracks()
  for _,r in ipairs(rows) do
    -- Removing private audio must also retire its decoded cue/spectrum/tempo
    -- identity. Otherwise a later different recording with the same safe name
    -- AND byte length reuses the previous song's show and visual waveform.
    if clearTrackAnalysis then clearTrackAnalysis(r) end
    if r.cacheKey then cacheDelete(r.cacheKey) else cacheDelete("custom_music/files/"..tostring(r.file or "")) end
  end
  cacheDelete(C.IMPORT_INDEX);C._imported={};C._loaded=false;C.reload();C._lastStatus=("Cleared %d locally saved Player Music track%s. Linked folders were not changed."):format(#rows,#rows==1 and "" or "s");return #rows
end

local function rowsFromHostList(token,items)
  local rows={}
  for _,it in ipairs(type(items)=="table" and items or {}) do
    local rel=type(it)=="table" and (it.path or it.relativePath or it.name) or tostring(it)
    local name=basename(rel);if C.SUPPORTED[extOf(name)] then rows[#rows+1]=rowFor{file=name,title=(type(it)=="table" and it.title) or titleOf(name),bpm=(type(it)=="table" and it.bpm) or bpmOf(name),size=type(it)=="table" and it.size or nil,sourceKind="linked",folderToken=token,relativePath=rel,identity=tostring(token).."/"..tostring(rel)} end
  end
  return rows
end
local function pageParts(value)
  if type(value)~="table" then return {},nil end
  if value.items or value.files then
    return value.items or value.files,value.nextCursor or value.next_cursor or value.cursorNext or value.cursor_next
  end
  return value,nil
end
local function hostListRows(M,token,initial,initialCursor,refresh)
  local rows,seenPath,seenCursor={},{},{}
  local complete=true
  local function append(items)
    for _,r in ipairs(rowsFromHostList(token,items)) do
      local key=normalizePath(r.relativePath or r.file or ""):lower()
      if key~="" and not seenPath[key] then seenPath[key]=true;rows[#rows+1]=r end
    end
  end
  local items,cursor=pageParts(initial)
  if initial then append(items) end
  if not initial then
    if not (M and type(M.list)=="function") then complete=false
    else
      local ok,v=pcall(function() return M:list(token,{recursive=true,extensions={"ogg","mp3","wav","flac"},refresh=refresh==true}) end)
      if ok and type(v)=="table" then items,cursor=pageParts(v);append(items) else complete=false end
    end
  end
  cursor=initialCursor or cursor
  -- Cursor pagination has no song/page count ceiling. Repeated cursors are
  -- refused solely to keep a buggy host from looping forever. An interrupted
  -- page walk is NOT committed, so a temporary provider error can never erase
  -- a previously valid linked catalog with a partial/empty scan.
  while complete and cursor and cursor~="" do
    local cursorKey=tostring(cursor)
    if seenCursor[cursorKey] then complete=false;break end
    seenCursor[cursorKey]=true
    if not (M and type(M.list)=="function") then complete=false;break end
    local ok,v=pcall(function() return M:list(token,{recursive=true,extensions={"ogg","mp3","wav","flac"},cursor=cursor}) end)
    if not ok or type(v)~="table" then complete=false;break end
    items,cursor=pageParts(v);append(items)
  end
  table.sort(rows,function(a,b)return tostring(a.relativePath):lower()<tostring(b.relativePath):lower() end)
  return rows,complete
end
local function acceptHostFolder(result)
  if type(result)~="table" then return 0 end
  local token=result.token or result.id or result.handle
  if not token then return 0 end
  local M=mediaFolders()
  local initial=(result.items or result.files) and result or nil
  local rows,complete=hostListRows(M,token,initial,result.nextCursor or result.next_cursor or result.cursorNext or result.cursor_next)
  if not complete then C._lastStatus="Music folder access was interrupted before the full library was indexed; previous linked library was kept.";return 0 end
  local display=result.displayName or result.name or result.label or result.folderName or result.path or "SELECTED FOLDER"
  local persisted,why=writeLinkedIndex(rows,"token:"..tostring(token),basename(tostring(display)))
  if not persisted then
    C._lastStatus="Linked folder was not saved: "..tostring(why)..". Previous library kept."
    return 0
  end
  C._lastStatus=("Linked %d track%s from selected folder; no song-count cap%s.")
    :format(#rows,#rows==1 and "" or "s",why and ("; "..why) or "")
  return #rows
end

function C.linkFolder()
  if C.isMobile() then C._lastStatus="LINK MUSIC FOLDER is desktop-only in Poke Rave. Use ADD MUSIC FILE on Android/iOS.";return 0 end
  local M=mediaFolders()
  if M then
    local chooser=M.choose or M.select or M.requestFolder
    if type(chooser)=="function" then
      local ok,res=pcall(chooser,M,{id="poke_rave_music",purpose="music",recursive=true,extensions={"ogg","mp3","wav","flac"},persistent=true})
      if ok and type(res)=="table" and (res.token or res.id or res.handle) then return acceptHostFolder(res) end
      if ok and (res==true or res=="pending" or (type(res)=="table" and res.pending)) then C._pendingFolder=true;C._lastStatus="Music folder picker opened. Poke Rave will link it when selection returns.";return 0 end
    end
  end
  local p=platform()
  if p.canSpawnProcess then
    local folder=chooseDesktopFolder(p.os);if not folder or folder=="" then C._lastStatus="Music folder selection cancelled.";return 0 end
    local rows,scanProblem=listDesktop(folder,p.os)
    if not rows then
      C._lastStatus="Linked folder not changed: "..tostring(scanProblem or "scan incomplete")
      return 0
    end
    local persisted,why=writeLinkedIndex(rows,"path:"..folder,basename(folder))
    if not persisted then
      C._lastStatus="Linked folder was not saved: "..tostring(why)..". Previous library kept."
      return 0
    end
    C._lastStatus=("Linked %d track%s from %s; files stay in place%s.")
      :format(#rows,#rows==1 and "" or "s",folder,why and ("; "..why) or "")
    return #rows
  end
  local cap=C.folderCapability()
  if cap.mobile then
    C._lastStatus="Player Music folder linking is unavailable on this mobile host. Update Gen1Recomp to a build with persistent media-folder access."
  else
    C._lastStatus="Player Music folder linking is unavailable on this host. Use a supported desktop build or a host with persistent media-folder access."
  end
  return 0
end

function C.update()
  local changed=pollMobileImport()
  if C._pendingFolder then
    local M=mediaFolders();if not M then C._pendingFolder=false
    else
      local poll=M.poll or M.consumeSelection or M.selected
      if type(poll)=="function" then local ok,res=pcall(poll,M,"poke_rave_music");if ok and res then C._pendingFolder=false;acceptHostFolder(res);changed=true end end
    end
  end
  return changed==true
end

function C.refreshLinked()
  local M=mediaFolders();local linked=C.linkedTracks()
  -- A folder token must remain refreshable even when the folder was empty at
  -- link time. Older code recovered the token only from linked[1], which means
  -- an initially empty folder lost its only usable locator even though
  -- LINK_SOURCE correctly persisted token:<id>. This is exactly the common
  -- workflow of linking a folder first and dropping an MP3 into it later.
  local source=trim(cacheRead(C.LINK_SOURCE))
  local sourceToken=source:match("^token:(.*)$")
  local token=(linked[1] and linked[1].folderToken) or sourceToken
  if token and token~="" and M and type(M.list)=="function" then
    local rows,complete=hostListRows(M,token,nil,nil,true)
    if complete then
      local persisted,why=writeLinkedIndex(rows,"token:"..tostring(token),C.folderDisplayFull())
      if not persisted then
        C._lastStatus="Linked folder refresh was not saved: "..tostring(why)..". Previous library kept."
        return #linked
      end
      C._lastStatus=("Refreshed linked folder: %d track%s%s.")
        :format(#rows,#rows==1 and "" or "s",why and ("; "..why) or "")
      return #rows
    end
    C._lastStatus="Linked folder refresh was interrupted; previous library was kept.";return #linked
  end
  local folder=source:match("^path:(.*)$");local p=platform()
  if folder and p.canSpawnProcess then
    local rows,scanProblem=listDesktop(folder,p.os)
    if not rows then
      C._lastStatus="Linked folder refresh not saved: "..tostring(scanProblem or "scan incomplete")
      return #linked
    end
    local persisted,why=writeLinkedIndex(rows,source,C.folderDisplayFull())
    if not persisted then
      C._lastStatus="Linked folder refresh was not saved: "..tostring(why)..". Previous library kept."
      return #linked
    end
    C._lastStatus=("Refreshed linked folder: %d track%s%s.")
      :format(#rows,#rows==1 and "" or "s",why and ("; "..why) or "")
    return #rows
  end
  C._lastStatus="No linked music folder is available. Choose LINK MUSIC FOLDER first.";return 0
end

-- PLAYER MUSIC is supposed to behave like a live linked library. Selecting it
-- is therefore a natural refresh boundary: discover files added since the
-- folder was linked before RaveMusic builds its playback deck. Imported-only
-- libraries simply reload their private index without manufacturing an error.
function C.refreshForPlayback()
  local source=trim(cacheRead(C.LINK_SOURCE))
  if source:match("^token:.+") or source:match("^path:.+") then
    C.refreshLinked()
  else
    C.reload()
  end
  return C.count()
end

function C.unlinkFolder()
  local linked=C.linkedTracks();local token=linked[1] and linked[1].folderToken
  -- Empty folders have no row to carry the provider's revocation token.
  if #linked==0 then token=trim(cacheRead(C.LINK_SOURCE)):match("^token:(.+)$") end
  local M=mediaFolders();local forget=M and (M.forget or M.unlink or M.revoke)
  if token and type(forget)=="function" then pcall(forget,M,token) end
  local meta=parseLinkMeta(cacheRead(C.LINK_META));deleteShardSet(meta)
  cacheDelete(C.LINK_META);cacheDelete(C.LINK_INDEX);cacheDelete(C.LINK_SOURCE);cacheDelete(C.LINK_DISPLAY)
  C._linked={};C._loaded=true;mergeTracks();C._lastStatus="Linked music folder disconnected. Source files were not changed.";return true
end

-- Pass929: the legacy inbox scanner formerly held up to 100 complete 64 MiB
-- recordings in `entries` before importing. That can exceed several GiB and
-- crash a phone even when every individual file is within the safe limit.
-- Import one verified file at a time. Each successful file commits its own
-- index revision, so a later corrupt/unreadable file cannot unpublish earlier
-- successes or the player's existing music. No inbox source file is removed.
function C.scanInbox()
  local S=engine("src.core.SaveData");local fs=S and S.persistenceFs and S.persistenceFs() or nil
  if not fs then C._lastStatus="Gen1Recomp persistence filesystem unavailable.";return 0 end
  if fs.createDirectory then pcall(fs.createDirectory,C.INBOX) end
  local names={};if fs.getDirectoryItems then local ok,v=pcall(fs.getDirectoryItems,C.INBOX);if ok and type(v)=="table" then names=v end end
  local added,skipped,readable=0,0,0
  for _,name in ipairs(names) do
    -- Ignore provider-supplied paths: entries must be plain filenames inside
    -- the private inbox, never a way to reach other saved game files.
    if type(name)=="string" and #name>0 and name==basename(name) and not name:find("..",1,true) and C.SUPPORTED[extOf(name)] then
      if C.importedCount()>=C.MAX_IMPORTED then skipped=skipped+1
      else
        local path=C.INBOX.."/"..name
        local okInfo,info=pcall(function()return fs.getInfo and fs.getInfo(path,"file") end)
        local expected=okInfo and type(info)=="table" and tonumber(info.size) or nil
        -- An absent or inaccurate size is not license to request unlimited
        -- bytes from the Gen1Recomp persistence adapter. Fail closed.
        if not(expected and expected==expected and expected>0 and expected<=C.MAX_FILE_BYTES and expected==math.floor(expected)) or type(fs.read)~="function" then skipped=skipped+1
        else
          local ok,data=pcall(fs.read,path,C.MAX_FILE_BYTES+1)
          if ok and type(data)=="string" and #data==expected then
            readable=readable+1
            local n=importBytes({{name=name,data=data}})
            added=added+(tonumber(n)or 0)
            if not n or n==0 then skipped=skipped+1 end
          else skipped=skipped+1 end
          data=nil
        end
      end
    end
  end
  if readable==0 and added==0 then
    C._lastStatus=skipped>0 and ("No inbox songs imported; %d unreadable, oversized or unavailable file%s skipped."):format(skipped,skipped==1 and "" or "s") or ("No supported audio found in "..C.INBOX..".")
  else
    C._lastStatus=("Added %d inbox song%s to Player Music one at a time%s. Source files unchanged.")
      :format(added,added==1 and "" or "s",skipped>0 and ("; skipped "..skipped) or "")
  end
  return added
end
function C.importUpTo100() return C.importFile() end
function C.rescanImports() C.reload();C._lastStatus=("Player Music contains %d linked and %d locally saved track%s."):format(C.linkedCount(),C.importedCount(),C.count()==1 and "" or "s");return C.count() end
-- Compatibility names from the first 1.1.0 work-in-progress.
C.importFolder=C.importUpTo100
function C.rescan() C.reload();return C.count() end

local function cachedInput(track)
  if not (track and track.cacheKey) then return nil end
  local bytes=cacheRead(track.cacheKey);if type(bytes)~="string" or #bytes==0 then return nil end
  -- Standard Gen1Recomp persistence maps mod_cache paths onto the LOVE read path.
  return "mod_cache/rave_fx/"..track.cacheKey,bytes
end
function C.fileData(track)
  if not (track and track.custom) then return nil end
  if track.sourceKind=="imported" then return cachedInput(track) end
  return nil
end

local function mediaNewSource(track,mode)
  local M=mediaFolders();if not(M and track and track.folderToken) then return nil end
  local f=M.newSource or M.openSource
  if type(f)~="function" then return nil end
  local ok,src=pcall(f,M,track.folderToken,track.relativePath,mode or "stream")
  if ok and src then return src end;return nil
end
local function mediaRead(track)
  local M=mediaFolders();if not(M and track and track.folderToken and type(M.read)=="function") then return nil end
  local ok,v=pcall(function() return M:read(track.folderToken,track.relativePath) end);if ok and type(v)=="string" then return v end;return nil
end
local function mediaStageSource(track,mode)
  local M=mediaFolders();if not(M and track and track.folderToken and type(M.stage)=="function" and love and love.audio and love.audio.newSource) then return nil end
  local ok,res=pcall(function() return M:stage(track.folderToken,track.relativePath,{purpose="audio_stream",temporary=true}) end)
  if not ok or not res then return nil end
  local path,lease
  if type(res)=="table" then path=res.path or res.file or res.relativePath;lease=res.lease or res.token or res.id else path=res end
  if type(path)~="string" or path=="" then return nil end
  local made,src=pcall(love.audio.newSource,path,mode or "stream")
  if not made or not src then
    if type(M.release)=="function" then pcall(function() M:release(lease or path) end) end
    return nil
  end
  return src,{kind="host-stage",media=M,lease=lease or path,path=path}
end
local function desktopDirectSource(track,mode)
  if not(track and track.externalPath and track.relativePath and love and love.audio and love.audio.newSource) then return nil end
  -- A few desktop hosts allow the selected absolute path directly. It costs
  -- nothing to probe and avoids depending on a host-private CacheFs module.
  local directOk,direct=pcall(love.audio.newSource,track.externalPath,mode or "stream")
  if directOk and direct then return direct end
  local source=trim(cacheRead(C.LINK_SOURCE));local folder=source:match("^path:(.*)$")
  if not folder or folder=="" then
    local full=normalizePath(track.externalPath);local rel=normalizePath(track.relativePath)
    if full:sub(-#rel)==rel then folder=full:sub(1,#full-#rel):gsub("/$","") end
  end
  if not folder or folder=="" then return nil end
  local CacheFs=engine("src.import.CacheFs")
  if not(CacheFs and type(CacheFs.withMounted)=="function") then return nil end
  local mountPoint=("__poke_rave_media_%d"):format(tonumber(track.showSeed) or 1)
  local ok,src=pcall(function()
    return CacheFs.withMounted(folder,mountPoint,function()
      -- Static decode closes the borrowed PHYSFS file before withMounted unmounts,
      -- so the song is read directly from the linked folder with no cache copy.
      return love.audio.newSource(mountPoint.."/"..normalizePath(track.relativePath),mode or "static")
    end)
  end)
  if ok and src then return src end
  return nil
end
local function openSource612(track,mode)
  if not(track and track.custom and love and love.audio and love.audio.newSource) then return nil end
  if track.sourceKind=="imported" then
    -- Pass929: a normal 30-64 MiB imported track should be decoded straight
    -- from its private cached virtual FILE. The old cachedInput() eagerly
    -- pulled the whole song into a Lua string even when native streaming worked.
    -- Validate names before passing index metadata to the host audio loader.
    local key=track.cacheKey
    if type(key)~="string" or not key:match("^custom_music/files/[%w%._%- ]+$") or key:find("..",1,true) then return nil end
    local input="mod_cache/rave_fx/"..key
    local ok,src=pcall(love.audio.newSource,input,mode or "stream");if ok and src then return src end
    -- Some Gen2 hosts do not expose the cache path to LÖVE. Only those
    -- hosts use the bounded in-memory fallback after the normal decoder fails.
    local _,bytes=cachedInput(track)
    if type(bytes)=="string" and #bytes>0 and #bytes<=C.MAX_FILE_BYTES and love.filesystem and type(love.filesystem.newFileData)=="function" then
      local okFd,fd=pcall(love.filesystem.newFileData,bytes,tostring(track.file or "player_music.ogg"))
      if okFd and fd then
        local ok2,src2=pcall(love.audio.newSource,fd,mode or "stream")
        release1179(fd)
        if ok2 and src2 then return src2,{kind="memory-import"} end
      end
    end
    return nil
  end
  if track.sourceKind~="linked" then return nil end
  -- Preferred path: host owns the persistent external-folder permission and
  -- hands back a Source. This is the no-copy route on hosts that can mount or
  -- directly decode an external media handle.
  local src=mediaNewSource(track,mode);if src then return src,{kind="host"} end
  -- Mobile hosts that cannot hand LOVE a native Source can stage only the
  -- currently playing document into a private temporary decoder path. This is
  -- still an unlimited linked library: the user never imports the folder, the
  -- source-of-truth remains the granted folder, and the one-file stage is
  -- released as soon as playback ends. It also avoids the 64 MB mod.cache write
  -- ceiling for large WAV/FLAC tracks.
  local staged,stageLease=mediaStageSource(track,mode);if staged then return staged,stageLease end
  -- Desktop Gen1Recomp already exposes a scoped external-directory borrow in
  -- CacheFs.withMounted. Decode straight from that folder without copying.
  src=desktopDirectSource(track,mode);if src then return src,{kind="desktop-direct"} end
  -- Compatibility path: still NO BULK IMPORT. Read only the track about to play
  -- and stage one ephemeral decoder file. It is deleted as soon as that Source
  -- is stopped, so the selected folder remains the library/source-of-truth.
  local p=platform();local data,readWhy
  if track.externalPath then data,readWhy=readExternal(track.externalPath,p.os) else data=mediaRead(track) end
  if type(data)~="string" or #data==0 then
    C._lastStatus=(readWhy=="too_large") and "Linked track is too large for the desktop fallback decoder; direct folder streaming is required." or ("Could not open linked Player Music track: "..tostring(track.file or "unknown file"))
    return nil
  end
  if #data>C.MAX_FILE_BYTES then C._lastStatus="Linked track is too large for this host's transient decoder; a direct media-folder host bridge is required.";return nil end
  -- Prefer an in-memory FileData decoder before writing any transient cache.
  -- This is especially important on Windows: if PHYSFS mounting the external
  -- folder is unavailable, the real selected file can still play without
  -- relying on mod_cache path remapping or a binary PowerShell pipe.
  if love and love.filesystem and type(love.filesystem.newFileData)=="function" then
    local okFd,fd=pcall(love.filesystem.newFileData,data,tostring(track.file or "player_music.mp3"))
    if okFd and fd then
      local okSrc,directSrc=pcall(love.audio.newSource,fd,mode or "stream")
      release1179(fd)
      if okSrc and directSrc then return directSrc,{kind="memory-direct"} end
    end
  end
  C._leaseSerial=C._leaseSerial+1
  local ex=extOf(track.file);if not C.SUPPORTED[ex] then ex="ogg" end
  local key=("custom_music/live/%d_%d.%s"):format(tonumber(track.showSeed) or 1,C._leaseSerial,ex)
  local ok=cacheWrite(key,data);data=nil;if not ok then return nil end
  local input="mod_cache/rave_fx/"..key;local made,s=pcall(love.audio.newSource,input,mode or "stream")
  if not made or not s then cacheDelete(key);return nil end
  return s,{kind="transient",cacheKey=key}
end
-- Only a successful open invalidates the old readout. A failed replay must
-- leave the deck that is already sounding untouched. A folder can change a
-- file under the same relative name, size and tag between plays.
local stages612=setmetatable({},{__mode='k'})
local derived612={
 '_meter1177','_grid1177','_basis1177',
 'contentHash','_streamIdentity','_analysisDetail','_attackRefresh486',
 'analysisKey','analysisRate','analysisCount','spectrumKey','spectrumRate','spectrumCount',
 'recordedAttacks486','_recordingImpactPlan486','quietIntervals','recordingSilent',
 'pulseTimes','tempoMap','beatOrigin','pulseStride','tempoVerified','keyVerified',
 '_pulseGridChecked489','_pulseGridChecked490','importGrid489','importGrid490',
 'multiband490','multibandCandidates490','importGrid612','acousticSections','_spectralPhraseBar','_spectralPhrase',
 'detectedBpm','bpmConfidence','keyPc','keyMode','keyConfidence','musicalKey','scoreTimingSource'
}
local function retire612(track)
  verifiedBytes[track],sessions612[track],stages612[track]=nil,nil,nil
  for i=1,#derived612 do track[derived612[i]]=nil end
  track._awaiting612=true
end
function C.newSource(track,mode)
  local src,lease=openSource612(track,mode)
  if src and track.sourceKind=='linked' then
    retire612(track)
    if lease and lease.kind=='host-stage' then
      stages612[track]=lease
      lease.track612=track
    end
  end
  return src,lease
end
function C.releaseLease(lease)
  if type(lease)~="table" then return end
  if lease.track612 then
    if stages612[lease.track612]==lease then stages612[lease.track612]=nil end
    lease.track612=nil
  end
  if lease.kind=="transient" and lease.cacheKey then cacheDelete(lease.cacheKey);return end
  if lease.kind=="host-stage" and lease.media and type(lease.media.release)=="function" then pcall(function() lease.media:release(lease.lease) end) end
end


-- Player-folder light analysis -------------------------------------------------
-- Build a lightweight 13-channel semantic cue map from the actual decoded recording on
-- first playback. The result is cached as compact bytes and reused on later
-- plays, so custom music gets a genuine sound-linked show without continuous FFT
-- cost during gameplay.
local function cacheIdentity(track)
  if track and track.contentHash then return "pcm485_"..track.contentHash end
  if track and track._streamIdentity then return track._streamIdentity end
  return tostring(math.floor(tonumber(track and track.showSeed) or 1)).."_"..tostring(math.floor(tonumber(track and track.size) or 0))
end
local function analysisKey(track)
  return C.ANALYSIS_PREFIX..cacheIdentity(track)..".bin"
end
local function analysisMetaKey(track)
  return C.ANALYSIS_META_PREFIX..cacheIdentity(track)..".tsv"
end
local function spectrumKey(track)
  return C.SPECTRUM_PREFIX..cacheIdentity(track)..".bin"
end
-- Keep at most the active and adjacent player-music pages. In particular,
-- never attach a full PCM-derived byte string to every visited folder row.
local hot612,warm612
local function paired612(semantic,spectrum)
  if type(semantic)~='string' or type(spectrum)~='string' then return false end
  local n,m=#semantic/C.ANALYSIS_CHANNELS,#spectrum/C.SPECTRUM_BANDS
  -- A final partial 20 ms block can end between the two decimation grids.
  return n>=1 and m>=1 and n%1==0 and m%1==0 and m>=n and m<=n+1
end
local function page612(track)
  local a,b=track.analysisKey,track.spectrumKey
  if not a or not b then return end
  if hot612 and hot612.a==a and hot612.b==b then return hot612 end
  if warm612 and warm612.a==a and warm612.b==b then
    hot612,warm612=warm612,hot612
    return hot612
  end
end
-- Some imports yield six even attacks only near the end. A late local
-- beatOrigin would hold an entire opening act at beat zero. Prefer a
-- distributed pulse only if the same phase wins across the recording in
-- two attack envelopes. A pulse does not identify the meter or a downbeat.
local phaseX612,phaseY612
local function grid612(track,blob)
  local pulses=track.pulseTimes
  local duration=track.duration
  local prior=track.tempoMap and track.tempoMap[1]
  if track.recordingSilent~=false or type(pulses)~='table' or #pulses<72 or
      duration<45 or (track.pulseStride or 1)~=1 or
      (prior and (#track.tempoMap>1 or (track.beatOrigin or 0)-pulses[1]<14)) then return end
  local rate=C.ANALYSIS_RATE
  local size=rate*60
  local floor,min,max,abs,sqrt=math.floor,math.min,math.max,math.abs,math.sqrt
  local count=min(#pulses,3072)
  local ix,low,body,air={},{},{},{}
  local L,M,H=0,0,0
  for j=1,count do
    local t=pulses[1+floor((j-1)*(#pulses-1)/(count-1))]
    if type(t)~='number' or t<0 or t>duration then return end
    local q=floor(t*rate+.5)
    if j>1 and ix[j-1]>=q then return end
    ix[j]=q
    local a,b,c=0,0,0
    for k=q*C.ANALYSIS_CHANNELS+1,min(#blob,(q+3)*C.ANALYSIS_CHANNELS),C.ANALYSIS_CHANNELS do
      local kick,_,snare,hat=blob:byte(k,k+3)
      a,b,c=max(a,kick),max(b,snare),max(c,hat)
    end
    a,b,c=a*a,b*b,c*c
    low[j],body[j],air[j]=a,b,c
    L,M,H=L+a,M+b,H+c
  end
  if not phaseX612 then
    phaseX612,phaseY612={},{}
    for j=0,size-1 do
      local theta=2*math.pi*j/size
      phaseX612[j],phaseY612[j]=math.cos(theta),math.sin(theta)
    end
  end
  local X,Y=phaseX612,phaseY612
  local lower=math.max(4,.01*count)*255*255
  local function strength(x,y,a,b,u,v)
    if u<lower or v<lower then return 0 end
    return .5*sqrt((x/u+a/v)^2+(y/u+b/v)^2)
  end
  local best,rival,bpm,first,second=0,0
  -- Integer BPM candidates are a bounded search, not a tempo quantizer.
  -- A fractional tempo with accumulating drift must fail the phase test.
  for tempo=60,207 do
    local lx,ly,mx,my,hx,hy=0,0,0,0,0,0
    for j=1,count do
      local n=(ix[j]*tempo)%size
      local x,y=X[n],Y[n]
      lx,ly=lx+x*low[j],ly+y*low[j]
      mx,my=mx+x*body[j],my+y*body[j]
      hx,hy=hx+x*air[j],hy+y*air[j]
    end
    local ab,ac,bc=strength(lx,ly,mx,my,L,M),strength(lx,ly,hx,hy,L,H),strength(mx,my,hx,hy,M,H)
    local score=max(ab,ac,bc)
    if score>best then
      rival,best,bpm=best,score,tempo
      if score==ab then first,second=low,body
      elseif score==ac then first,second=low,air
      else first,second=body,air end
    else rival=max(rival,score) end
  end
  if best<.31 or best-rival<.09 or rival>best*.68 then return end
  if prior and abs(prior.bpm/bpm-1)>.035 then return end
  local function vector(a,z)
    local x,y,u,v,sum1,sum2=0,0,0,0,0,0
    for j=a,z do
      local n=ix[j]*bpm%size
      local w,r=first[j],second[j]
      x,y=x+X[n]*w,y+Y[n]*w
      u,v=u+X[n]*r,v+Y[n]*r
      sum1,sum2=sum1+w,sum2+r
    end
    if sum1<=0 or sum2<=0 then return 0,0,0 end
    x,y,u,v=x/sum1,y/sum1,u/sum2,v/sum2
    return (x+u)*.5,(y+v)*.5,min(x*x+y*y,u*u+v*v)
  end
  local gx,gy,weak=vector(1,count)
  if weak<.21*.21 then return end
  local passed,early,late,j=0,false,false,1
  for segment=1,8 do
    local a=j
    while j<=count and ix[j]<=segment*rate*duration/8 do j=j+1 end
    if j-a>=8 then
      local x,y=vector(a,j-1)
      local magnitude=sqrt(x*x+y*y)
      -- Reject local phase drift greater than 0.09 of one pulse.
      if magnitude>=.18 and (x*gx+y*gy)>=.845*best*magnitude then
        passed=passed+1
        early=early or segment<=2
        late=late or segment>=7
      end
    end
  end
  if passed<5 or not early or not late then return end
  local phase=(math.atan2 or math.atan)(gy,gx)/(2*math.pi)%1
  local period=60/bpm
  local origin=phase*period
  -- Do not create beats in a measured silent pickup.
  local pickup=track.quietIntervals and track.quietIntervals[1]
  if pickup and pickup.start==0 then origin=origin+max(0,floor((pickup.finish-origin)/period+.5))*period end
  return {time=0,bpm=bpm,origin=origin,confidence=min(.82,.34+best*.65+passed*.01),
    source='distributed_attack_phase_not_meter',windows=passed,eligible=8}
end
-- Personal grid edits change an interpretation, never the measured bytes,
-- original master clock, recording hash or the evidence used by another song.
C.GRID_PREFIX1177='custom_music/grid_v1/'
local function gridFile1177(tr)
  if tr and tr.tempoVerified and type(tr.tempoMap)=='table' and tr.tempoMap[1] and
     C.measured612(tr) and not C.verifiedScore(tr) and type(tr.contentHash)=='string'
     and #tr.contentHash==64 and tr.contentHash:match('^%x+$') then
    return C.GRID_PREFIX1177..tr.contentHash..'.tsv'
  end
end
local function gridValid1177(tr,meter,rate,origin)
  return (meter==3 or meter==4 or meter==6) and (rate==.5 or rate==1 or rate==2)
     and type(origin)=='number' and origin>=0 and origin<tr.duration
end
local function applyGrid1177(tr,g)
  local basis=tr._basis1177
  if not g and not basis then return end
  if not basis then
    basis={map=tr.tempoMap,origin=tr.beatOrigin,bpm=tr.bpm,detected=tr.detectedBpm}
    tr._basis1177=basis
  end
  tr._spectralPhraseBar,tr._spectralPhrase=nil,nil
  tr._grid1177=g
  if not g then
    tr.tempoMap,tr.beatOrigin,tr.bpm,tr.detectedBpm=basis.map,basis.origin,basis.bpm,basis.detected
    tr._meter1177,tr._basis1177=nil,nil
    return
  end
  -- A downbeat set later in the track must not freeze all of the intro
  -- at beat zero. Back-count complete measures through each tempo segment.
  local first=basis.map[1]
  local at,beat,bpm=0,0,first.bpm*g.rate
  for i=2,#basis.map do
    local v=basis.map[i]
    if v.time>=g.origin then break end
    beat=beat+(v.time-at)*bpm/60
    at,bpm=v.time,v.bpm*g.rate
  end
  local left=(beat+(g.origin-at)*bpm/60)%g.meter
  if left>g.meter-.0000001 then left=0 end
  at,bpm=0,first.bpm*g.rate
  local map={}
  for i=2,#basis.map do
    local v=basis.map[i]
    local span=(v.time-at)*bpm/60
    if left>=span and not map[1] then
      left,at,bpm=left-span,v.time,v.bpm*g.rate
    else
      if not map[1] then map[1]={time=0,bpm=bpm,origin=at+left*60/bpm,source='listener_grid'} end
      map[#map+1]={time=v.time,bpm=v.bpm*g.rate,source='listener_grid'}
    end
  end
  if not map[1] then map[1]={time=0,bpm=bpm,origin=at+left*60/bpm,source='listener_grid'} end
  tr.beatOrigin,tr.tempoMap,tr._meter1177=map[1].origin,map,g.meter
  tr.bpm=map[1].bpm -- measured detectedBpm is left intact
end
local function loadGrid1177(tr)
  local key=gridFile1177(tr)
  if not key then return end
  local raw=cacheRead(key)
  if type(raw)~='string' or #raw>160 then return end
  local hash,d,m,r,o=raw:match('^(%x+) (%d+) (%d+) (%d+) (%d+)$')
  if hash==tr.contentHash and tonumber(d)==math.floor(tr.duration*1000+.5) then
    m,r,o=tonumber(m),tonumber(r)*.5,tonumber(o)*.001
    if gridValid1177(tr,m,r,o) then applyGrid1177(tr,{meter=m,rate=r,origin=o}) end
  end
end
function C.getGrid1177(tr)
  local g=tr and tr._grid1177
  if g and gridFile1177(tr) then return {meter=g.meter,rate=g.rate,origin=g.origin} end
end
function C.setGrid1177(tr,opts)
  local key=gridFile1177(tr)
  if not key then return false,'Needs a verified personal pulse' end
  local g
  local size=math.floor(tr.duration*1000+.5)
  local body=tr.contentHash..' '..size..' off'
  if opts~=nil then
    if type(opts)~='table' then return false,'Invalid grid' end
    local basis=tr._basis1177
    local m,r,o=opts.meter or 4,opts.rate or 1,opts.origin or (basis and basis.origin or tr.beatOrigin or 0)
    if not gridValid1177(tr,m,r,o) then return false,'Invalid meter, rate or downbeat' end
    local ms=math.floor(o*1000+.5)
    if ms>=size then return false,'Place downbeat inside song' end
    g={meter=m,rate=r,origin=ms*.001}
    body=tr.contentHash..' '..size..' '..m..' '..(r*2)..' '..ms
  end
  if not cacheWrite(key,body) or cacheRead(key)~=body then return false,'Could not save grid' end
  -- The desk uses a separate stream. Invalidate the paused deck's plan
  -- by replacing its tempoMap too, without opening or seeking that deck.
  for candidate in pairs(verifiedBytes) do
    if candidate.contentHash==tr.contentHash and candidate.duration==tr.duration and gridFile1177(candidate)==key then
      applyGrid1177(candidate,g)
    end
  end
  return true,g and 'Grid saved' or 'Measured grid restored'
end

-- One optional next-track read-ahead. Only existing analysis data is
-- prefetched, never audio, never linked file handles. A catalogue hint
-- can nominate a cache key. Only a verified open can claim the result.
local next1177
function C.cancelNext1177() next1177=nil end
local function boundedRead1177(key,limit)
  local c=mod and mod.cache
  if not c or type(c.info)~='function' then return end
  local ok,info=pcall(c.info,c,key)
  if not ok or type(info)~='table' or type(info.size)~='number' or
     info.size<1 or info.size>limit then return end
  local bytes=cacheRead(key)
  if type(bytes)=='string' and #bytes==info.size then return bytes end
end
function C.prepareNext1177(tr,remaining)
  if type(tr)~='table' or not tr.custom or tr.myBeat or type(remaining)~='number' or remaining>20 then
    next1177=nil;return
  end
  local q=next1177
  if q and q.tr~=tr then next1177=nil;q=nil end
  if remaining<1.5 or q and q.done then return end
  local hash=tr.contentHash
  if type(hash)~='string' or #hash~=64 then next1177=nil;return end
  if not q then
    if not hash:match('^%x+$') then return end
    local k=analysisKey(tr)
    q={tr=tr,a=k,b=spectrumKey(tr),hash=hash};next1177=q
    -- A resident page only needs a reference. Read at most one bounded
    -- sidecar per tick on a miss. Oversized sets wait for normal loading.
    local page=hot612 and hot612.a==k and hot612 or warm612 and warm612.a==k and warm612
    if page and page.b==q.b then
      q.semantic,q.spectrum,q.done=page.semantic,page.spectrum,true
    else
      q.semantic=boundedRead1177(q.a,256*1024)
      if not q.semantic then q.done=true end
    end
  elseif q.hash==hash then
    q.spectrum=boundedRead1177(q.b,512*1024)
    q.done=true
    if not paired612(q.semantic,q.spectrum) then q.semantic,q.spectrum=nil,nil end
  else next1177=nil end
end

local function admit612(track,semantic,spectrum)
  if not paired612(semantic,spectrum) then return end
  local p=proof612(track)
  if not p then track._awaiting612=nil;return end
  if track.analysisKey~=analysisKey(track) or track.spectrumKey~=spectrumKey(track) or
     not (type(track.duration)=='number' and track.duration>0 and track.duration<math.huge)
     or math.abs(track.duration-#semantic/C.ANALYSIS_CHANNELS/C.ANALYSIS_RATE)>.041 then return end
  p.analysis,p.spectrum,p.length=track.analysisKey,track.spectrumKey,track.duration
  p.frames,p.bands=#semantic/C.ANALYSIS_CHANNELS,#spectrum/C.SPECTRUM_BANDS
  track._awaiting612=nil
  local page=page612(track)
  if not page then
    page={a=p.analysis,b=p.spectrum}
    warm612,hot612=hot612,page
  end
  page.semantic,page.spectrum=semantic,spectrum
  if not p.score then
    if page.grid==nil then page.grid=grid612(track,semantic) or false end
    local g=page.grid
    if g then
      track.tempoMap,track.importGrid612={g},g
      track.tempoVerified,track.bpm,track.detectedBpm=true,g.bpm,g.bpm
      track.beatOrigin,track.bpmConfidence=g.origin,g.confidence
      track._spectralPhraseBar,track._spectralPhrase=nil,nil
      track.family,track.energy=classifyCustom(track.externalPath or track.relativePath or track.file,track.title,track.bpm,track.showSeed)
    end
    loadGrid1177(track)
    -- Bounded optional role data is loaded alongside the authenticated
    -- page, never by the renderer, playlist scan or next-song prefetch.
    local sha=p.hash
    if page.roles1178==nil and type(sha)=='string' and #sha==64 and sha:match('^%x+$') then
      local raw=boundedRead1177('custom_music/stems_v1/'..sha..'.bin',216069)
      page.roles1178=raw and V.require('DirectorStemRoles1178').valid(raw,sha,track.duration) and raw or false
    end
  end
end
-- Pass419: delete ALL audio-derived cached outputs for a retired imported
-- track, including transient hot blobs. Linked-folder sources are excluded:
-- CLEAR SAVED MUSIC must never alter another library's analysis or files.
clearTrackAnalysis=function(track)
  if not(track and track.sourceKind=="imported") then return false end
  local a,m,s=analysisKey(track),analysisMetaKey(track),spectrumKey(track)
  cacheDelete(a);cacheDelete(m);cacheDelete(s)
  if hot612 and hot612.a==a then hot612=nil end
  if warm612 and warm612.a==a then warm612=nil end
  retire612(track)
  if C._analysisBlobKey==a then C._analysisBlobKey,C._analysisBlob=nil,nil end
  if C._spectrumBlobKey==s then C._spectrumBlobKey,C._spectrumBlob=nil,nil end
  return true
end
local KEY_NAMES={"C","C#","D","D#","E","F","F#","G","G#","A","A#","B"}
loadAnalysisMeta=function(track,raw)
  if not(track and track.custom) then return nil end
  raw=raw or cacheRead(analysisMetaKey(track));if type(raw)~="string" then return nil end
  -- The original six-column v1 metadata contained tempo/key but not song
  -- length. Its analyzed PCM blob DID contain a length, so migrate old caches
  -- without re-decoding or silently falling back to an invented show duration.
  -- New v1 rows append a backward-compatible seventh duration field.
  local v,bpm,bconf,pc,mode,kconf,seconds=raw:match("^(v%d+)\t([%d%.%-]+)\t([%d%.%-]+)\t(%d+)\t([%a]+)\t([%d%.%-]+)\t([%d%.%-]+)")
  if not v then v,bpm,bconf,pc,mode,kconf=raw:match("^(v%d+)\t([%d%.%-]+)\t([%d%.%-]+)\t(%d+)\t([%a]+)\t([%d%.%-]+)") end
  if v~="v1" then return nil end
  local detail=raw:match("\nR\t([^\n]+)")
  if detail and raw~=track._analysisDetail then
    local silent,tempo,key,origin=detail:match("^(%d)\t(%d)\t(%d)\t([%d%.]+)")
    track.recordingSilent=silent=="1";track.tempoVerified=tempo=="1";track.keyVerified=key=="1";track.beatOrigin=tonumber(origin) or 0
    track.tempoMap,track.quietIntervals,track.pulseTimes={},{},{}
    for t,b,c,o in raw:gmatch("\nT\t([%d%.]+)\t([%d%.]+)\t([%d%.]+)\t([%d%.]+)") do
      track.tempoMap[#track.tempoMap+1]={time=tonumber(t),bpm=tonumber(b),confidence=tonumber(c),origin=tonumber(o)}
    end
    for a,z in raw:gmatch("\nQ\t([%d%.]+)\t([%d%.]+)")do track.quietIntervals[#track.quietIntervals+1]={start=tonumber(a),finish=tonumber(z)} end
    for at in raw:gmatch("\nP\t([%d%.]+)")do track.pulseTimes[#track.pulseTimes+1]=tonumber(at) end
    track._pulseGridChecked489=raw:find('\nPULSE489\n',1,true)~=nil or raw:find('\nPULSE489\t',1,true)~=nil
    track._pulseGridChecked490=raw:find('\nPULSE490\n',1,true)~=nil
    track.pulseStride=tonumber(raw:match('\nPULSE489\t(%d+)')) or track.pulseStride or 1
    track.importGrid489=nil
    local wins,eligible=raw:match("\nG489\t(%d+)\t(%d+)")
    if wins and track.tempoMap[1] then
      track.importGrid489={source='verified_distributed_pulse_lattice_not_meter',windows=tonumber(wins),eligible=tonumber(eligible)}
      track.tempoMap[1].source=track.importGrid489.source
    end
    track.importGrid490=nil
    local w490,e490,bands=raw:match("\nG490\t(%d+)\t(%d+)\t([123],[123])\n")
    if w490 and track.tempoMap[1] and (bands=='1,2' or bands=='1,3' or bands=='2,3') then
      track.importGrid490={source='verified_multiband_pulse_consensus_not_meter',windows=tonumber(w490),eligible=tonumber(e490),bands=bands}
      track.tempoMap[1].source=track.importGrid490.source
      track.tempoMap[1].bands=bands
      track.tempoMap[1].windows=track.importGrid490.windows
      track.tempoMap[1].eligible=track.importGrid490.eligible
    end
    track.recordedAttacks486=nil;track._recordingImpactPlan486=nil
    if raw:find("\nH486\n",1,true) then
      track.recordedAttacks486={}
      for t,k,q in raw:gmatch("\nH\t([%d%.]+)\t(%a+)\t([%d%.]+)") do
        track.recordedAttacks486[#track.recordedAttacks486+1]={tonumber(t),k,tonumber(q)}
      end
    end
    track._analysisDetail=raw
  end
  bpm=tonumber(bpm);bconf=tonumber(bconf);pc=tonumber(pc);kconf=tonumber(kconf)
  local duration=tonumber(seconds)
  if not (duration and duration==duration and duration>=.02 and duration<=7200) then
    local old=cacheRead(analysisKey(track))
    if type(old)=="string" and #old>=C.ANALYSIS_CHANNELS and #old%C.ANALYSIS_CHANNELS==0 then
      duration=(#old/C.ANALYSIS_CHANNELS)/C.ANALYSIS_RATE
    end
  end
  if duration and duration==duration and duration>=.02 and duration<=7200 then track.duration=duration end
  if bpm and bpm>=60 and bpm<=220 then track.detectedBpm=bpm;track.bpmConfidence=bconf or 0;track.bpm=math.floor(bpm+.5) end
  if pc and pc>=0 and pc<12 then track.keyPc=pc;track.keyMode=(mode=="minor")and"minor"or"major";track.keyConfidence=kconf or 0;track.musicalKey=KEY_NAMES[pc+1]..(track.keyMode=="minor"and"m"or"") end
  local score=C.verifiedScore(track)
  if score then
    track.bpm,track.detectedBpm=score.bpm,score.bpm;track.tempoVerified=true
    track.scoreTimingSource=score.myBeat and "published_conductor" or "bundled_score"
  else track.scoreTimingSource=nil end
  if track.tempoVerified==false then track.detectedBpm=nil end
  if track.keyVerified==false then track.musicalKey=nil;track.keyPc=nil;track.keyMode=nil end
  if track.bpm then local fam,en=classifyCustom(track.identity or track.externalPath or track.relativePath or track.file,track.title,track.bpm,track.showSeed);track.family,track.energy=fam,en end
  return track
end
local function saveAnalysisMeta(track,bpm,bconf,pc,mode,kconf)
  if not track then return end
  local header=string.format("v1\t%.3f\t%.4f\t%d\t%s\t%.4f\t%.6f\n",tonumber(bpm)or 128,tonumber(bconf)or 0,tonumber(pc)or 0,tostring(mode or"major"),tonumber(kconf)or 0,tonumber(track.duration)or 0)
  local parts={header}
  if track.recordingSilent~=nil then
    parts[#parts+1]=string.format("R\t%d\t%d\t%d\t%.6f\n",track.recordingSilent and 1 or 0,track.tempoVerified and 1 or 0,track.keyVerified and 1 or 0,track.beatOrigin or 0)
    for _,p in ipairs(track.tempoMap or {})do parts[#parts+1]=string.format("T\t%.6f\t%.4f\t%.4f\t%.6f\n",p.time,p.bpm,p.confidence or 0,p.origin or p.time)end
    parts[#parts+1]=string.format('PULSE489\t%d\n',track.pulseStride or 1)
    if track._pulseGridChecked490 then parts[#parts+1]='PULSE490\n' end
    local first=track.tempoMap and track.tempoMap[1]
    if first and first.source=='verified_distributed_pulse_lattice_not_meter' then
      parts[#parts+1]=string.format('G489\t%d\t%d\n',first.windows or 0,first.eligible or 0)
    elseif first and first.source=='verified_multiband_pulse_consensus_not_meter' then
      parts[#parts+1]=string.format('G490\t%d\t%d\t%s\n',first.windows or 0,first.eligible or 0,first.bands or '')
    end
    for _,p in ipairs(track.quietIntervals or {})do parts[#parts+1]=string.format("Q\t%.6f\t%.6f\n",p.start,p.finish)end
    if track.recordedAttacks486 then
      parts[#parts+1]='H486\n'
      for _,r in ipairs(track.recordedAttacks486) do parts[#parts+1]=string.format('H\t%.6f\t%s\t%.6f\n',r[1],r[2],r[3]) end
    end
    for _,t in ipairs(track.pulseTimes or {})do parts[#parts+1]=string.format("P\t%.6f\n",t)end
  end
  local raw=table.concat(parts)
  if not track._streamIdentity then cacheWrite(analysisMetaKey(track),raw) end
  loadAnalysisMeta(track,raw)
end
local function clamp01(x) x=tonumber(x) or 0;if x<0 then return 0 elseif x>1 then return 1 end;return x end
-- Absolute decoded sample positions keep analysis time independent of decoder chunk size.
-- Each channel has its own filter state. Combine measured power after filtering so
-- a wide or polarity-inverted stereo recording retains its spectrum and transients.
local function importedRhythm(frames, rate, duration)
  local peaks, flux = {}, {}
  local peakEnergy=0
  for _,row in ipairs(frames) do peakEnergy=math.max(peakEnergy,row[7]) end
  local quietThreshold=math.max(.000015, math.min(.0006,peakEnergy*.001))
  local quiet, quietStart={},nil
  for i,row in ipairs(frames) do
    local t=(i-1)/rate
    if row[7]<=quietThreshold then
      if not quietStart then quietStart=t end
    elseif quietStart then
      if t-quietStart>=.75 then quiet[#quiet+1]={start=quietStart,finish=t} end
      quietStart=nil
    end
    local prev=frames[i-1]
    if row[7]<=quietThreshold then flux[i]=0
    else
      -- Positive broadband and band-limited energy changes favor attacks with
      -- a distinct leading edge. Absolute level is retained above for silence.
      local delta=0
      for k=1,3 do delta=delta+math.max(0,row[k]-(prev and prev[k] or 0)) end
      flux[i]=delta+math.max(0,row[7]-(prev and prev[7] or 0))
    end
  end
  if quietStart and (duration-quietStart>=.75 or peakEnergy<1e-7) then quiet[#quiet+1]={start=quietStart,finish=duration} end
  local floor=math.max(.000025,peakEnergy*.025)
  local movingSum=0
  local history=math.max(4,math.floor(rate*.36))
  for i,value in ipairs(flux) do
    local threshold=math.max(floor,2.1*movingSum/math.min(i,history))
    if value>=threshold and value>0 and value>=(flux[i-1] or 0) and value>(flux[i+1] or 0) then
      local leading=i
      while leading>math.max(1,i-2) and flux[leading-1]>math.max(floor*.55,value*.15) and flux[leading-1]<=flux[leading] do leading=leading-1 end
      local t=(leading-1)/rate
      if #peaks==0 or t-peaks[#peaks]>=.12 then peaks[#peaks+1]=t end
    end
    movingSum=movingSum+value-(flux[i-history] or 0)
  end
  local map, pending, pendingCount={},nil,0
  local function regularPeriod(first)
    local values={}
    for j=first,first+4 do values[#values+1]=peaks[j+1]-peaks[j] end
    table.sort(values)
    local period=(peaks[first+5]-peaks[first])/5
    if period<.29 or period>1.05 or values[1]<period*.90 or values[5]>period*1.10 then return end
    return period,math.min(.97,1-(values[5]-values[1])/period)
  end
  for j=1,#peaks-5 do
    local period,confidence=regularPeriod(j)
    if period then
      local bpm=60/period
      local current=map[#map]
      if current and math.abs(bpm/current.bpm-1)<=.055 then
        pending,pendingCount=nil,0
      elseif pending and math.abs(bpm/pending.bpm-1)<=.055 then
        pendingCount=pendingCount+1
        if pendingCount>=2 then
          -- Two overlapping estimates share four intervals. Demand all six
          -- inter-onset intervals before admitting a distinct tempo region.
          local measured=60*6/(peaks[j+5]-peaks[j-1])
          map[#map+1]={time=#map==0 and 0 or pending.time,bpm=math.floor(measured*10+.5)/10,confidence=math.min(confidence,pending.confidence),origin=pending.time}
          pending,pendingCount=nil,0
        end
      else
        pending={time=peaks[j],bpm=bpm,confidence=confidence};pendingCount=1
      end
    else pending,pendingCount=nil,0 end
  end
  -- Dev489: only fill an empty legacy grid with independently validated
  -- pulse-lattice evidence. Keep all previously accepted tempo regions and
  -- original leading edges exactly as measured.
  if #map==0 and peakEnergy>=1e-7 then
    local ok,grid=pcall(V.require,'DirectorImportGrid489')
    if ok and type(grid)=='table' and grid.infer then
      local success,g=pcall(grid.infer,peaks,duration,flux,rate)
      if success and g then map[1]=g end
    end
  end
  local step=math.max(1,math.ceil(#peaks/16384))
  local retained={}
  for i=1,#peaks,step do retained[#retained+1]=peaks[i] end
  return quiet,peakEnergy<1e-7,retained,map,step
end

local function byte612(x) return math.floor(clamp01(x)*255+.5) end
local unpack612=table.unpack or unpack
local function decode612(decoder,track,owned)
  if not decoder or type(decoder.decode)~="function" then return nil,"decoder unavailable" end
  local function positiveNumber(object,key,fallback)
    local method=object[key]
    if type(method)=="function" then
      local ok,value=pcall(method,object)
      if ok and tonumber(value) and value>0 then return tonumber(value) end
    end
    return fallback
  end
  local sr=positiveNumber(decoder,'getSampleRate',44100)
  local ch=positiveNumber(decoder,'getChannelCount',2)
  local targetHz=C.ANALYSIS_RATE
  local semStride=math.max(1,math.floor(sr/5000))
  local specStride=math.max(1,math.floor(sr/14000))
  local keyRate,specRate=sr/semStride,sr/specStride
  local function filters(count)
    local a,b,c,d={},{},{},{}
    for i=1,count do a[i],b[i],c[i],d[i]=0,0,0,0 end
    return {a,b,c,d}
  end
  local function advance(state,coef,left,right)
    local l1,l2,r1,r2=state[1],state[2],state[3],state[4]
    for i=1,#coef do
      local a,b=l1[i],r1[i]
      l1[i],l2[i]=coef[i]*a-l2[i]+left,a
      r1[i],r2[i]=coef[i]*b-r2[i]+right,b
    end
  end
  local function power(state,coef,i)
    local l,m,r,s=state[1][i],state[2][i],state[3][i],state[4][i]
    local v=l*l+m*m-coef[i]*l*m+r*r+s*s-coef[i]*r*s
    state[1][i],state[2][i],state[3][i],state[4][i]=0,0,0,0
    return math.max(0,v*.5)
  end
  local spectra,pitches={},{}
  local keyBank,specBank=filters(12),filters(C.SPECTRUM_BANDS)
  local chroma={};local keyCount,specCount=0,0
  for j=1,12 do pitches[j]=2*math.cos(2*math.pi*261.625565*2^((j-1)/12)/keyRate);chroma[j]=0 end
  for j=1,C.SPECTRUM_BANDS do
    local center=math.sqrt(C.SPECTRUM_EDGES[j]*C.SPECTRUM_EDGES[j+1])
    spectra[j]=2*math.cos(2*math.pi*math.min(center,specRate*.46)/specRate)
  end
  local function flushKey()
    if keyCount<64 then return end
    for j=1,12 do chroma[j]=chroma[j]+power(keyBank,pitches,j) end
    keyCount=0
  end
  local spectrumFrames,frames={},{}
  local spectrumPeak=1e-12
  local function flushSpectrum()
    if specCount==0 then return end
    local row={}
    for j=1,#spectra do
      row[j]=power(specBank,spectra,j)/specCount
      spectrumPeak=math.max(spectrumPeak,row[j])
    end
    spectrumFrames[#spectrumFrames+1]=row;specCount=0
  end
  local maxima={1e-9,1e-9,1e-9,1e-9,1e-9,1e-9,1e-9}
  local acc={0,0,0,0,0,0,0}
  local samples=0
  local function flush()
    if samples==0 then return end
    local row={}
    for k=1,7 do
      local v=acc[k]/samples
      row[k]=k<=4 and math.sqrt(v) or v
      maxima[k]=math.max(maxima[k],math.abs(row[k]));acc[k]=0
    end
    frames[#frames+1]=row;samples=0
  end
  local aLow=1-math.exp(-2*math.pi*120/keyRate)
  local aMid=1-math.exp(-2*math.pi*850/keyRate)
  local lowL,lowR,midL,midR,prevL,prevR=0,0,0,0,0,0
  local total,nextSpec,nextSem=0,0,0
  local specFrame,semFrame=0,0
  while true do
    local ok,data=pcall(decoder.decode,decoder)
    if not ok then return nil,"audio decode failed" end
    if not data then break end
    owned.packet=data
    local count=positiveNumber(data,'getSampleCount',0)
    if count==0 then break end
    local channels=positiveNumber(data,'getChannelCount',ch)
    local get=data.getSample
    if type(get)~='function' then return nil,'audio samples unavailable' end
    -- LÖVE exposes normalized floating-point frames. A sound buffer ends exactly
    -- at count, while the next subsample stays on the original recording's grid.
    local limit=total+count
    while math.min(nextSem,nextSpec)<limit do
      local absolute=math.min(nextSem,nextSpec)
      local index=absolute-total
      local l=get(data,index,1);local r=channels>1 and get(data,index,2) or l
      local frame=math.floor(absolute*targetHz/sr)
      if absolute==nextSpec then
        if frame~=specFrame then flushSpectrum();specFrame=frame end
        advance(specBank,spectra,l,r);specCount=specCount+1;nextSpec=nextSpec+specStride
      end
      if absolute==nextSem then
        if frame~=semFrame then flush();semFrame=frame end
        if absolute<sr*120 then
          advance(keyBank,pitches,l,r);keyCount=keyCount+1
          if keyCount>=1024 then flushKey() end
        end
        lowL,lowR=lowL+aLow*(l-lowL),lowR+aLow*(r-lowR)
        midL,midR=midL+aMid*(l-midL),midR+aMid*(r-midR)
        acc[1]=acc[1]+(lowL^2+lowR^2)*.5
        acc[2]=acc[2]+((midL-lowL)^2+(midR-lowR)^2)*.5
        acc[3]=acc[3]+((l-midL)^2+(r-midR)^2)*.5
        acc[4]=acc[4]+((l-prevL)^2+(r-prevR)^2)*.5
        local absL,absR=math.abs(l),math.abs(r)
        acc[5]=acc[5]+math.abs(l-r)
        acc[6]=acc[6]+(absR-absL)/(absL+absR+1e-7)
        acc[7]=acc[7]+(absL+absR)*.5
        prevL,prevR=l,r;samples=samples+1;nextSem=nextSem+semStride
      end
    end
    total=limit
    owned.packet=nil
    release1179(data)
  end
  local totalT=total/sr
  flush();flushSpectrum();flushKey()
  if #frames==0 then return nil,"no decoded samples" end
  local quiet,silent,pulseTimes,tempoMap,pulseStride=importedRhythm(frames,targetHz,totalT)
  track._pulseGridChecked490=true
  track.multiband490=nil;track.multibandCandidates490=nil
  if #tempoMap==0 and not silent then
    local ok,engine=pcall(V.require,'DirectorMultibandPulse490')
    if ok and engine and engine.infer then
      local success,proposed,candidates=pcall(engine.infer,frames,targetHz,totalT)
      if success then
        track.multiband490=proposed;track.multibandCandidates490=candidates
        if proposed then tempoMap[1]=proposed end
      else track._pulseGridChecked490=false end
    else track._pulseGridChecked490=false
    end
  end
  local ok486,detector=pcall(V.require,'DirectorImportedAttacks486')
  if ok486 and type(detector)=='table' and detector.compile then
    track.recordedAttacks486=detector.compile(pulseTimes,quiet,frames,targetHz);track._recordingImpactPlan486=nil
  end
  -- Normalize base bands, then derive semantic event channels. This is lighter
  -- than an FFT and runs only once per custom song; cached playback is byte lookup.
  for _,r in ipairs(frames) do for k=1,5 do r[k]=clamp01(r[k]/math.max(maxima[k],1e-9)) end;r[6]=math.max(-1,math.min(1,r[6]*2.4));r[7]=clamp01(r[7]/math.max(maxima[7],1e-9)) end
  local semantic={};local transient={}
  for i,r in ipairs(frames) do
    local p=frames[math.max(1,i-1)];local lag=frames[math.max(1,i-math.floor(targetHz*.9))];local old=frames[math.max(1,i-math.floor(targetHz*1.35))]
    local sub,body,high,air,width,pan,energy=r[1],r[2],r[3],r[4],r[5],r[6],r[7]
    local ds=math.max(0,sub-p[1]);local db=math.max(0,body-p[2]);local dh=math.max(0,high-p[3]);local da=math.max(0,air-p[4]);local flux=clamp01((ds+db+dh+da)*3.4)
    local kick=clamp01(ds*4.2+sub*.38);local bass=clamp01(sub*.72+body*.24)
    local snare=clamp01((db*.55+dh*.45)*3.4*(1-kick*.22));local hat=clamp01((da*.72+dh*.28)*4.0)
    local lead=clamp01((body*.52+high*.36+air*.12)*(1-flux*.28));local vocal=clamp01(body*(1-clamp01(width))*1.05*(1-flux*.22))
    local riser=clamp01(math.max(0,high-lag[3])*1.5+math.max(0,air-lag[4])*1.8+math.max(0,energy-lag[7])*.7)
    local impact=clamp01(flux*.60+kick*.28+high*.12);local tr=math.max(kick,snare,hat*.72,impact*.8);transient[i]=tr
    local a=math.max(1,i-math.floor(targetHz*.34));local b=math.max(1,i-math.floor(targetHz*1.6));local sm,lm=0,0;for q=a,i do sm=sm+(transient[q] or 0) end;for q=b,i do lm=lm+(transient[q] or 0) end;sm=sm/(i-a+1);lm=lm/(i-b+1)
    local fill=clamp01(math.max(0,sm-lm*.88)*2.6);local drop=clamp01(math.max(0,energy-old[7])*2.4*(.45+.35*impact+.20*riser))
    local ratio=high-body;local pratio=p[3]-p[2];local melody=clamp01(.5+(ratio-pratio)*2.6);local density=clamp01(sm*1.55)
    -- Pack one frame at a time. Never retain a second floating point
    -- timeline and a growing table of one Lua slot per individual byte.
    semantic[i]=string.char(byte612(kick),byte612(bass),byte612(snare),byte612(hat),
      byte612(lead),byte612(vocal),byte612(riser),byte612(impact),byte612(fill),
      byte612(drop),byte612(.5+pan*.5),byte612(melody),byte612(density))
  end
  -- Tempo from normalized onset autocorrelation. This uses the already-decoded
  -- semantic transient envelope, so there is no second audio pass.
  local lagCache={}
  local function corrAt(lag)
    lag=math.max(1,math.floor(lag+.5));if lagCache[lag] then return lagCache[lag] end;local sum,aa,bb,c=0,0,0,0
    for i=lag+2,#transient do local x=(transient[i]or 0);local y=(transient[i-lag]or 0);sum=sum+x*y;aa=aa+x*x;bb=bb+y*y;c=c+1 end
    local score=(c>8 and aa>1e-6 and bb>1e-6)and(sum/math.sqrt(aa*bb))or 0;lagCache[lag]=score;return score
  end
  local bestBpm,bestScore,secondScore=128,-1,-1
  for bpm=70,200 do
    local lag=targetHz*60/bpm;local fundamental=corrAt(lag);local half=corrAt(lag*2);local double=corrAt(lag*.5)
    -- A real tempo should have support at neighbouring metrical levels. Weight
    -- the requested period most strongly, then use half/double-period evidence
    -- to reject the common 64<->128 and 75<->150 aliases.
    local score=fundamental*.72+half*.18+double*.10
    if score>bestScore then secondScore=bestScore;bestScore=score;bestBpm=bpm elseif score>secondScore then secondScore=score end
  end
  if bestBpm<86 and bestBpm*2<=200 then local doubled=bestBpm*2;if corrAt(targetHz*60/doubled)>=corrAt(targetHz*60/bestBpm)*.86 then bestBpm=doubled end end
  local bpmConfidence=clamp01((bestScore-math.max(0,secondScore))*5.4+math.max(0,bestScore-.16)*.82)
  -- Lightweight chroma/key estimate from twelve Goertzel pitch-class bins sampled
  -- during the same decode. Major/minor template correlation chooses the key.
  local MAJ={6.35,2.23,3.48,2.33,4.38,4.09,2.52,5.19,2.39,3.66,2.29,2.88};local MIN={6.33,2.68,3.52,5.38,2.60,3.53,2.54,4.75,3.98,2.69,3.34,3.17}
  local function keyScore(root,profile)local sum=0;for pc=0,11 do sum=sum+(chroma[pc+1]or 0)*(profile[((pc-root)%12)+1]or 0) end;return sum end
  local bestPc,bestMode,keyBest,keySecond=0,"major",-1,-1;for root=0,11 do for _,mode in ipairs({"major","minor"})do local sc=keyScore(root,mode=="major"and MAJ or MIN);if sc>keyBest then keySecond=keyBest;keyBest=sc;bestPc=root;bestMode=mode elseif sc>keySecond then keySecond=sc end end end
  local keyConfidence=(keyBest>0)and clamp01((keyBest-keySecond)/math.max(1e-9,keyBest)*5.5)or 0
  track.quietIntervals,track.recordingSilent,track.pulseTimes=quiet,silent,pulseTimes
  track.pulseStride=pulseStride
  track.beatOrigin=tempoMap[1] and tempoMap[1].origin or pulseTimes[1] or 0
  if #tempoMap>0 then
    bestBpm=tempoMap[1].bpm;bpmConfidence=tempoMap[1].confidence
  elseif silent or #pulseTimes<4 then
    bestBpm=tonumber(track.bpm) or 128;bpmConfidence=0
  end
  track.tempoMap=tempoMap
  track.tempoVerified=not silent and #tempoMap>0
  track.keyVerified=not silent and keyConfidence>=.20
  track.detectedBpm=bestBpm;track.bpmConfidence=bpmConfidence
  if bpmConfidence>.025 then track.bpm=bestBpm end
  track.keyPc=bestPc;track.keyMode=bestMode;track.keyConfidence=keyConfidence;track.musicalKey=KEY_NAMES[bestPc+1]..(bestMode=="minor"and"m"or"")
  -- Audio length must be known BEFORE writing its durable analysis metadata.
  -- Do not reuse stale caller duration during an explicit full reanalysis.
  if totalT>0 then track.duration=totalT end
  saveAnalysisMeta(track,track.bpm,bpmConfidence,bestPc,bestMode,keyConfidence)
  local blob=table.concat(semantic)
  -- Encode the spectrum on a shared per-track dB reference. One reference for
  -- all bands preserves the recording's real bass/mid/treble balance.
  local log10=math.log10 or function(x)return math.log(x)/math.log(10) end
  for i,row in ipairs(spectrumFrames) do
    for k=1,C.SPECTRUM_BANDS do
      local rel=math.max(1e-8,row[k]/spectrumPeak)
      local v=clamp01(1+(10*log10(rel))/52)
      row[k]=v<.055 and 0 or byte612(v)
    end
    spectrumFrames[i]=string.char(unpack612(row,1,C.SPECTRUM_BANDS))
  end
  track.duration=tonumber(track.duration) or totalT;track.analysisKey=analysisKey(track);track.analysisCount=#frames;track.analysisRate=targetHz;track.spectrumKey=spectrumKey(track);track.spectrumRate=C.SPECTRUM_RATE;track.spectrumCount=#spectrumFrames
  local sblob=table.concat(spectrumFrames)
  if not track._streamIdentity then
    cacheWrite(track.spectrumKey,sblob)
    cacheWrite(track.analysisKey,blob)
  end
  admit612(track,blob,sblob)
  return blob
end
local function analyzeDecoder(decoder,track)
  -- A malformed packet can throw from getSample after a successful
  -- decode. Keep the single outstanding buffer until it is reclaimed.
  local owned={}
  local ok,blob,why=pcall(decode612,decoder,track,owned)
  release1179(owned.packet)
  release1179(decoder)
  if not ok then return nil,'audio decode failed' end
  return blob,why
end
decoderFromBytes=function(bytes,name)
  if not(love and love.sound and type(love.sound.newDecoder)=="function" and love.filesystem and type(love.filesystem.newFileData)=="function") then return nil end
  local ok,fd=pcall(love.filesystem.newFileData,bytes,name or "custom.ogg");if not ok or not fd then return nil end
  local made,dec=pcall(love.sound.newDecoder,fd,65536)
  release1179(fd)
  if made then return dec end;return nil
end
local function analyzeDesktop(track)
  local source=trim(cacheRead(C.LINK_SOURCE));local folder=source:match("^path:(.*)$")
  if not(folder and track and track.relativePath and love and love.sound and type(love.sound.newDecoder)=="function") then return nil end
  local CacheFs=engine("src.import.CacheFs")
  if CacheFs and type(CacheFs.withMounted)=="function" then
    local mountPoint=("__poke_rave_analysis_%d"):format(tonumber(track.showSeed) or 1)
    local ok,blob=pcall(function() return CacheFs.withMounted(folder,mountPoint,function()
      local made,dec=pcall(love.sound.newDecoder,mountPoint.."/"..normalizePath(track.relativePath),65536);if not made then return nil end
      return analyzeDecoder(dec,track)
    end) end)
    if ok and blob then return blob end
  end
  -- CacheFs is a convenience, not an authority. On Gen2 desktop builds read the
  -- selected file through the same resilient path used by playback, then decode
  -- it from FileData so custom songs still receive music-linked choreography.
  if track.externalPath then
    local p=platform();local bytes=readExternal(track.externalPath,p.os)
    if type(bytes)=="string" and #bytes>0 then local dec=decoderFromBytes(bytes,track.file);if dec then return analyzeDecoder(dec,track) end end
  end
  return nil
end
function C.ensureAnalysis(track)
  if not(track and track.custom) then return nil end
  local prior=proof612(track)
  if prior then
    local page=page612(track)
    if page and prior.analysis==page.a and prior.spectrum==page.b and C.measured612(track) then
      return page.semantic
    end
  elseif sessions612[track] or verifiedBytes[track] then
    retire612(track)
  end
  local stage=stages612[track]
  local bytes
  local evidence=verifiedBytes[track]
  if not evidence and not sessions612[track] then
    if track.sourceKind=="imported" then
      local _,body=cachedInput(track);bytes=body
    elseif track.sourceKind=="linked" and not stage then
      if track.externalPath then bytes=readExternal(track.externalPath,platform().os)
      else bytes=mediaRead(track) end
    end
    local hash=digest(bytes)
    if hash then
      track.contentHash=hash
      local score=originalByDigest[hash]
      if not score and C.publishedScore then score=C.publishedScore(hash,#bytes) end
      local originalSha,pcmProof
      -- Only an imported copy whose playback uses these authenticated bytes may
      -- borrow the original score. This is full decoded sample identity, not
      -- audio similarity. It is intentionally re-proven once per track session.
      if not score and track.sourceKind=='imported' and decoderFromBytes then
        local ok,proof=pcall(function()
          local identity=V.require('DirectorPCMIdentity495')
          local dec=decoderFromBytes(bytes,track.file)
          local success,result=pcall(identity.identify,dec)
          release1179(dec)
          if success then return result end
        end)
        if ok and proof and originalByDigest[proof.sha256] and originalByDigest[proof.sha256].file==proof.file then
          score=originalByDigest[proof.sha256];originalSha=proof.sha256;pcmProof=proof.digest
        end
      end
      -- Linked Sources can be external host handles. Acoustic caches are
      -- authenticated to bytes read here, but a separate live handle cannot
      -- attest a bundled optically scored master.
      if track.sourceKind~="imported" then score=nil end
      evidence=bind612({hash=hash,score=score,originalSha=originalSha,pcmProof=pcmProof},track)
      verifiedBytes[track]=evidence
    elseif stage or love and love.data and love.data.hash then
      -- A direct-only external handle can still be decoded, but a previous
      -- process's digest or filename is never proof of the current bytes.
      track.contentHash=nil
      sessionSerial612=sessionSerial612+1
      track._streamIdentity="live612_"..tostring({}):gsub("[^%w]","").."_"..sessionSerial612
      sessions612[track]=bind612({session=track._streamIdentity},track)
    end
  end
  local allowWarm=not sessions612[track] and (evidence~=nil or not(love and love.data and love.data.hash))
  local key,skey=analysisKey(track),spectrumKey(track)
  local cached,scached
  local queued=next1177
  if queued and queued.tr==track then
    next1177=nil
    if allowWarm and evidence and queued.hash==evidence.hash and queued.a==key and queued.b==skey and
       queued.done and paired612(queued.semantic,queued.spectrum) then
      cached,scached=queued.semantic,queued.spectrum
    end
  end
  if allowWarm and not cached then cached,scached=cacheRead(key),cacheRead(skey) end
  if paired612(cached,scached) then
    track.analysisKey=key;track.analysisRate=C.ANALYSIS_RATE;track.analysisCount=math.floor(#cached/C.ANALYSIS_CHANNELS)
    track.spectrumKey=skey;track.spectrumRate=C.SPECTRUM_RATE;track.spectrumCount=math.floor(#scached/C.SPECTRUM_BANDS)
    if loadAnalysisMeta then loadAnalysisMeta(track) end
    -- Upgrade an existing measured sidecar once from the same authenticated recording. If the
    -- source cannot be read/decoded, preserve its usable cached spectrum, tempo and quiet returns.
    -- A verified bundled/project score already supplies the stronger exact source assignment.
    if (track.recordedAttacks486==nil or (track.tempoVerified==false and not track._pulseGridChecked490)) and evidence and not evidence.score and track._attackRefresh486~=evidence.hash then
      local original=bytes
      if not original and track.sourceKind=='imported' then local _,body=cachedInput(track);original=body end
      if not original and track.sourceKind=='linked' then
        original=track.externalPath and readExternal(track.externalPath,platform().os) or mediaRead(track)
      end
      if type(original)=='string' and #original>0 and digest(original)==evidence.hash then
        local decoder=decoderFromBytes(original,track.file)
        if decoder then
          track._attackRefresh486=evidence.hash
          local ok,upgraded=pcall(analyzeDecoder,decoder,track)
          if ok and type(upgraded)=='string' then return upgraded end
        end
      end
    end
    if evidence and evidence.score then track.bpm=evidence.score.bpm;track.detectedBpm=track.bpm;track.tempoVerified=true end
    if not(tonumber(track.duration) and tonumber(track.duration)>0) and #cached%C.ANALYSIS_CHANNELS==0 then
      track.duration=track.analysisCount/C.ANALYSIS_RATE
    end
    admit612(track,cached,scached)
    return cached
  end
  local blob
  if track.sourceKind=="imported" and love and love.sound and type(love.sound.newDecoder)=="function" then
    -- Prefer decoding the exact cached bytes through FileData. This works even
    -- on hosts where mod.cache is not mirrored into LOVE's virtual filesystem,
    -- while retaining the path fallback used by standard Gen1Recomp builds.
    local input="mod_cache/rave_fx/"..tostring(track.cacheKey);local dec
    if not bytes then local _,body=cachedInput(track);bytes=body end
    if type(bytes)=="string" and #bytes>0 then dec=decoderFromBytes(bytes,track.file) end
    if not dec and input then local ok,v=pcall(love.sound.newDecoder,input,65536);if ok then dec=v end end
    if dec then blob=analyzeDecoder(dec,track) end
  elseif stage then
    -- The host handed the player a temporary file. Decode exactly that
    -- lease, even if the media provider cannot return bytes via read().
    if love and love.sound and type(love.sound.newDecoder)=='function' then
      local made,dec=pcall(love.sound.newDecoder,stage.path,65536)
      if made and dec then blob=analyzeDecoder(dec,track) end
    end
  elseif track.sourceKind=="linked" then
    if bytes then local dec=decoderFromBytes(bytes,track.file);if dec then blob=analyzeDecoder(dec,track) end end
    if not blob then blob=analyzeDesktop(track) end
    if not blob then
      local bytes=mediaRead(track);if type(bytes)=="string" and #bytes>0 then local dec=decoderFromBytes(bytes,track.file);if dec then blob=analyzeDecoder(dec,track) end end
    end
  end
  if blob and evidence and evidence.score then track.bpm=evidence.score.bpm;track.detectedBpm=track.bpm;track.tempoVerified=true end
  if blob then C._lastStatus=("Analyzed %s for music-linked lightshow."):format(tostring(track.title or track.file or "custom track")) end
  return blob
end
function C.silenceAt(track,t)
  if not track or not track.custom or C.verifiedScore(track) then return false end
  if track.recordingSilent then return true end
  local intervals=track.quietIntervals or {};local first,last=1,#intervals
  while first<=last do
    local mid=math.floor((first+last)/2);local p=intervals[mid]
    if t<p.start then last=mid-1 elseif t>=p.finish then first=mid+1 else return true end
  end
  return false
end
-- A measured grid keeps fractional quarter notes continuous across tempo changes.
function C.positionAtSeconds(track,t)
  local map=track.tempoMap or {};local origin=tonumber(track.beatOrigin) or 0
  local time=origin;local beat=0;local bpm=tonumber(map[1] and map[1].bpm or track.bpm) or 128
  for i=2,#map do local p=map[i];if p.time>t then break end
    beat=beat+math.max(0,p.time-time)*bpm/60;time=p.time;bpm=p.bpm
  end
  local q=math.max(0,beat+(t-time)*bpm/60)
  local meter=track._meter1177 or 4
  return q/meter,q,bpm,meter
end
function C.secondsAtBeat(track,q)
  local map=track.tempoMap or {};local time=tonumber(track.beatOrigin) or 0
  local beat=0;local bpm=tonumber(map[1] and map[1].bpm or track.bpm) or 128
  for i=2,#map do local p=map[i];local nextBeat=beat+math.max(0,p.time-time)*bpm/60
    if q<nextBeat then break end
    beat=nextBeat;time=p.time;bpm=p.bpm
  end
  return time+math.max(0,q-beat)*60/bpm
end
-- Dev488: read-only production evidence from the authenticated current import
-- cache. An exact imported master may reuse its recording evidence; a linked
-- handle or a copied filename cannot borrow that identity. No decoder work here.
function C.productionEvidence488(track,production)
 if not track or not track.custom or track.recordingSilent then return nil end
 local proof=proof612(track)
 if proof and proof.score then
  if proof.score.myBeat then return nil end
  local original=production.recording(proof.score.file,proof.originalSha or proof.hash)
  if original then return original end
 end
 if not C.measured612(track) then return nil end
 local reader={secondsAtBeat=C.secondsAtBeat,positionAtSeconds=C.positionAtSeconds,silence=C.silenceAt,
    analysisAt=C.analysisAt,spectrumFill=C.spectrumFill}
 -- All three local readers consume five scalars immediately. The
 -- scene-window callback materializes its own independent output row.
 local bands,scratch={},{}
 function reader.features(tr,t,out)
  if not C.spectrumFill(tr,t,bands) then return nil end
  local lo,mi,hi=0,0,0
  for i=1,C.SPECTRUM_BANDS do
   local level=bands[i] or 0
   local p=level>0 and 10^((level-1)*5.2) or 0
   if i<=10 then lo=lo+p elseif i<=23 then mi=mi+p else hi=hi+p end
  end
  local sum=lo+mi+hi;if sum<=1e-9 then return nil end
  local kick,_,snare,hat,_,_,_,impact=C.analysisAt(tr,t)
  out=out or scratch
  out[1],out[2],out[3],out[4]=math.min(1,math.sqrt(sum/5)),lo/sum,mi/sum,hi/sum
  out[5]=math.max(kick or 0,snare or 0,hat or 0,impact or 0)
  return out
 end
 local evidence=production.importEvidence(track,reader)
 if evidence then
  local Craft=V.require('DirectorSceneCraft489')
  evidence.windows489=Craft.windows(evidence,function(t)
   local v=reader.features(track,t)
   if not v or C.silenceAt(track,t) then return nil end
   -- Texture proxies are distinct from source-isolated instruments.
   return {v[2]*v[1],v[3]*v[1],v[4]*v[1],v[5],v[1]}
  end,'authenticated_import_cached_spectrum')
  evidence.accentCycle=Craft.importCycle(track,reader)
  evidence.exchangeAnchors491=Craft.exchangeAnchors491(evidence,track,reader,evidence.accentCycle)
  local ok,performance=pcall(V.require,'DirectorImportPerformance612')
  if ok and performance and performance.analyze then
   if track.analysisRate==50 and track.spectrumRate==50 then reader.performancePage1177=page612(track) end
   performance.analyze(track,evidence,reader)
  end
 end
 return evidence
end

local function mix612(blob,i,j,a,b)
  return (blob:byte(i)*a+blob:byte(j)*b)/255
end
function C.analysisAt(track,t)
  if not(track and track.custom) or track._awaiting612 then return nil end
  local key=track.analysisKey or analysisKey(track)
  local page=page612(track);local blob
  if page then blob=page.semantic
  elseif track._streamIdentity then return nil
  elseif C._analysisBlobKey==key and type(C._analysisBlob)=="string" then blob=C._analysisBlob else blob=cacheRead(key);if type(blob)=="string" then C._analysisBlobKey,C._analysisBlob=key,blob end end
  if type(blob)~="string" or #blob<C.ANALYSIS_CHANNELS then return nil end
  local count=math.floor(#blob/C.ANALYSIS_CHANNELS);if count<1 then return nil end
  local rate=tonumber(track.analysisRate) or C.ANALYSIS_RATE;local p=math.max(0,tonumber(t) or 0)*rate+1
  local i=math.max(1,math.min(count,math.floor(p)));local j=math.min(count,i+1);local f=p-math.floor(p)
  -- No temporary table on the 13-channel playback/phrase read path.
  local a=1-f
  i,j=(i-1)*C.ANALYSIS_CHANNELS,(j-1)*C.ANALYSIS_CHANNELS
  return mix612(blob,i+1,j+1,a,f),mix612(blob,i+2,j+2,a,f),mix612(blob,i+3,j+3,a,f),
    mix612(blob,i+4,j+4,a,f),mix612(blob,i+5,j+5,a,f),mix612(blob,i+6,j+6,a,f),
    mix612(blob,i+7,j+7,a,f),mix612(blob,i+8,j+8,a,f),mix612(blob,i+9,j+9,a,f),
    mix612(blob,i+10,j+10,a,f),mix612(blob,i+11,j+11,a,f),mix612(blob,i+12,j+12,a,f),
    mix612(blob,i+13,j+13,a,f)
end

-- Three cache reads at decoder time, with no disk fallback. Measure the
-- transient relative to the moving bed. Seeking needs no history replay.
function C.live612(track,t)
 if not C.measured612(track) or not page612(track) or t<0 or t>=track.duration or C.silenceAt(track,t) then return end
 local k,b,s,h,line,_,rise,impact=C.analysisAt(track,t)
 local k1,b1,s1,h1,l1,_,_,i1=C.analysisAt(track,math.max(0,t-.08))
 local k2,b2,s2,h2,l2,_,_,i2=C.analysisAt(track,math.max(0,t-.24))
 if not k or not k1 or not k2 then return end
 local now=math.max(k,s,h,impact)
 local recent=.65*math.max(k1,s1,h1,i1)+.35*math.max(k2,s2,h2,i2)
 local punch=math.min(1,now*.55+math.max(0,now-recent)*.95)
 return .5*line+.32*l1+.18*l2,.60*b+.27*b1+.13*b2,punch,.55*h+.45*rise
end
function C.spectrumFill(track,t,out)
  if not(track and track.custom) or track._awaiting612 then return nil end
  local key=track.spectrumKey or spectrumKey(track)
  local page=page612(track);local blob
  if page then blob=page.spectrum
  elseif track._streamIdentity then return nil
  elseif C._spectrumBlobKey==key and type(C._spectrumBlob)=="string" then blob=C._spectrumBlob else blob=cacheRead(key);if type(blob)=="string" then C._spectrumBlobKey,C._spectrumBlob=key,blob end end
  if type(blob)~="string" or #blob<C.SPECTRUM_BANDS then return nil end
  local count=math.floor(#blob/C.SPECTRUM_BANDS);if count<1 then return nil end
  local rate=tonumber(track.spectrumRate) or C.SPECTRUM_RATE;local p=math.max(0,tonumber(t) or 0)*rate+1
  local i=math.max(1,math.min(count,math.floor(p)));local j=math.min(count,i+1);local f=p-math.floor(p);out=out or {}
  for k=1,C.SPECTRUM_BANDS do local a=blob:byte((i-1)*C.SPECTRUM_BANDS+k) or 0;local b=blob:byte((j-1)*C.SPECTRUM_BANDS+k) or a;out[k]=(a*(1-f)+b*f)/255 end
  return out
end
-- Read the order of spectral movement on four actual measured beats. The
-- same four-beat contour recalls its figure on later repetitions. Keep the
-- current result on the recording to avoid per-frame decoder/cache work.
function C.phraseAt(track,t)
  if not(track and track.custom and track.tempoVerified) or C.verifiedScore(track) or C.silenceAt(track,t) then return nil end
  local bar,_,bpm=C.positionAtSeconds(track,t);local index=math.floor(bar)
  if track._spectralPhraseBar==index then return track._spectralPhrase end
  local first,middle,total,active=nil,nil,0,0
  local bands={}
  local meter=track._meter1177 or 4
  for i=0,meter-1 do
    local when=C.secondsAtBeat(track,index*meter+i)+.025
    if when<(track.duration or math.huge) and C.spectrumFill(track,when,bands) then
      local mass,weighted=0,0
      for band,level in ipairs(bands)do
        local weight=level*level;weight=weight*weight
        mass=mass+weight;weighted=weighted+band*weight
      end
      if mass>.015 then
        local center=weighted/mass;active=active+1;total=total+center
        if i==0 then first=center elseif i==math.floor(meter*.5) then middle=center end
      end
    end
  end
  local phrase
  if active>=2 then
    local mean=total/active
    if mean<8 then phrase=bpm>=138 and "fast_low_pulse" or "low_pulse"
    elseif mean>21 then phrase="upper_pulse"
    elseif first and middle and middle-first>1.35 then phrase="rising_contour"
    elseif first and middle and first-middle>1.35 then phrase="falling_contour"
    else phrase="middle_pulse" end
  end
  track._spectralPhraseBar=index;track._spectralPhrase=phrase
  return phrase
end
function C.spectrumAt(track,t)
  local vals=C.spectrumFill(track,t,{})
  if not vals then return nil end
  return (table.unpack or unpack)(vals,1,C.SPECTRUM_BANDS)
end
C._analyzeDecoderForTest=analyzeDecoder
C._analysisKeyForTest=analysisKey;C._analysisMetaKeyForTest=analysisMetaKey;C._spectrumKeyForTest=spectrumKey;C._loadAnalysisMetaForTest=loadAnalysisMeta

-- Focused non-player test seams.
C._bpmFromNameForTest=bpmOf;C._titleFromNameForTest=titleOf;C._showSeedForTest=showSeedOf;C._classifyCustomForTest=classifyCustom
C._parseIndexForTest=parseImportedIndex;C._parseLinkedIndexForTest=parseLinkedIndex;C._importEntriesForTest=importBytes
C._chooseDesktopFolderForTest=chooseDesktopFolder;C._listDesktopForTest=listDesktop;C._platformForTest=platform;C._shellReadForTest=shellRead;C._readExternalForTest=readExternal;C._rowsFromHostListForTest=rowsFromHostList;C._hostListRowsForTest=hostListRows;C._writeLinkedIndexForTest=writeLinkedIndex;C._parseLinkMetaForTest=parseLinkMeta;C._shardKeyForTest=shardKey
function C.folderSummary()
 local linked,imported,total,analyzed=0,0,0,0
 for _,tr in ipairs(C.tracks()) do
  total=total+1
  if tr and tr.sourceKind=="linked" then linked=linked+1 elseif tr and tr.sourceKind=="imported" then imported=imported+1 end
  if tr and tr.custom then local blob=cacheRead(tr.analysisKey or analysisKey(tr));if type(blob)=="string" and #blob>=C.ANALYSIS_CHANNELS then analyzed=analyzed+1 end end
 end
 local st=C._scanStats or{}
 return {linkedFolder=C.folderDisplayFull(),linkedDisplay=C.folderDisplayLabel(),linkedCount=linked,importedCount=imported,total=total,analyzed=analyzed,rescanning=C._pendingFolder==true,scanFound=tonumber(st.found)or 0,scanAccepted=tonumber(st.accepted)or 0,scanDuplicates=tonumber(st.duplicates)or 0,scanEmpty=tonumber(st.empty)or 0,lastStatus=C._lastStatus}
end
function C.analysisSummary(track)
 if not(track and track.custom) then return {status="none"} end
 local page=page612(track)
 if not page then pcall(loadAnalysisMeta,track) end
 local hasAnalysis=page~=nil or (track._streamIdentity==nil and type(cacheRead(track.analysisKey or analysisKey(track)))=="string")
 local bpm=tonumber(track.detectedBpm or track.bpm)
 local key=tostring(track.musicalKey or "")
  if track.tempoVerified==false then bpm=nil end
 return {timingSource=track.scoreTimingSource or (track.tempoVerified and "measured" or "unverified"),status=hasAnalysis and (track.recordingSilent and "silence" or "ok") or "pending",bpm=bpm,tempo=bpm,bpmConfidence=tonumber(track.bpmConfidence)or 0,key=key~="" and key or nil,keyConfidence=tonumber(track.keyConfidence)or 0,analysisCount=tonumber(track.analysisCount)or 0,analysisRate=tonumber(track.analysisRate)or C.ANALYSIS_RATE,spectrumCount=tonumber(track.spectrumCount)or 0,spectrumRate=tonumber(track.spectrumRate)or C.SPECTRUM_RATE,source=track.sourceKind or "custom"}
end

return C
