-- Poke Rave Music Maker 1.1.68.
-- Versioned project model, sequencing/theory tools, analysis, lightshow authoring,
-- recovery/autosave and low-memory block renderer for MY BEATS.
local V=...
local mod=V.mod
local M={TAKE_LIMIT=16,FORMAT_VERSION=15,SETTINGS_KEY="music_maker/settings.lua",PROJECT_ROOT="music_maker/projects/",INDEX_KEY="music_maker/projects/index.tsv",PROJECT_EXPORT_INDEX_KEY="music_maker/projects/export_index.tsv",PROJECT_IMPORT_DIR="imports/PokeRaveProjects",USER_SAMPLE_INDEX_KEY="music_maker/user_samples/index.tsv",USER_SAMPLE_IMPORT_DIR="imports/PokeRaveSamples",PAD_KIT_KEY="music_maker/pad_kits.lua",PROJECT_PACKAGE_VERSION=3,AUTOSAVE_SECONDS=25,AUTOSAVE_KEEP=5,RENDER_RATE=44100,EXPORT_SAMPLE_RATES={44100,48000},RENDER_BLOCK=4096,TEMPO_STRETCH_VERSION=1,TEMPO_STRETCH_MAX_SECONDS=90,TEMPO_STRETCH_MIN_RATIO=.5,TEMPO_STRETCH_MAX_RATIO=2,WARP_CACHE_VERSION=2,WARP_MAX_MARKERS=16,PITCH_CACHE_VERSION=3,PITCH_MAX_SECONDS=90,PITCH_MAX_SEGMENTS=64}
M.LightCurve=V.require("LightCueAutomation961")
M.FixtureMotion=V.require("LightFixtureMotion964")
function M.loadLightAuthoring482()
 if V and type(V.require)=='function' then
  local ok,a=pcall(V.require,'LightShowAuthoring482')
  if ok and type(a)=='table' and type(a.colors)=='function' then return a end
 end
 if debug and debug.getinfo and loadfile then
  local dir=debug.getinfo(1,'S').source:match('^@(.+[/\\])[^/\\]+$')
  if dir then return assert(loadfile(dir..'LightShowAuthoring482.lua'))() end
 end
 error('LightShowAuthoring482 unavailable')
end
M.LightAuthor=M.loadLightAuthoring482()
M.AUTOMATION_CURVES={"linear","smooth","hold","ease_in","ease_out","s_curve"}
M.AUTOMATION_SHAPES={"RAMP UP","RAMP DOWN","SINE","TRIANGLE","SQUARE","ADSR"}

local function clamp(x,a,b) x=tonumber(x) or 0;if x<a then return a elseif x>b then return b end;return x end
local function deepcopy(x,seen)
 if type(x)~="table" then return x end;seen=seen or {};if seen[x] then return seen[x] end
 local o={};seen[x]=o;for k,v in pairs(x) do o[deepcopy(k,seen)]=deepcopy(v,seen) end;return o
end
-- Pass1173. History belongs to the open session. Each entry already
-- contains a complete snapshot. Walking all of those states to prepare one
-- new snapshot made a 64-edit project disproportionately expensive to use.
-- Skip only root history. Keep nested data, shared tables and cycles intact
-- so the existing strict serializer still rejects malformed documents.
function M._copyLiveProject(project)
 local copy={undo={},redo={}}
 local seen={[project]=copy}
 for key,value in pairs(project)do
  if key~="undo" and key~="redo" then copy[deepcopy(key,seen)]=deepcopy(value,seen) end
 end
 return copy
end
local function now() return (os and os.time and os.time()) or 0 end
local function slug(s)
 s=tostring(s or "UNTITLED"):gsub("[^%w%s_%-]",""):gsub("%s+","_"):gsub("_+","_"):sub(1,48)
 if s=="" then s="UNTITLED" end;return s
end
-- A portable project may supply its own ID.  Cache keys are formed by
-- appending this ID to PROJECT_ROOT, so it must never supply a path segment,
-- control character, or a hidden extension.  Existing generated IDs use
-- letters, digits and underscores; hyphens also cover legacy UUID IDs.
local function validProjectId(id)
 return type(id)=="string" and #id>0 and #id<=96 and id:match("^[%w_%-]+$")~=nil
end
local USER_SAMPLE_PREFIX="mod_cache/rave_fx/music_maker/user_samples/"
local GENERATED_SAMPLE_PREFIX="mod_cache/rave_fx/music_maker/bounces/"
-- Only filenames produced by the sample importer belong in the writable
-- user-sample cache namespace. Never turn package-controlled path segments
-- into cache keys. Existing generated names are slug[_N].wav.
local function validUserSamplePath(path)
 if type(path)~="string" or path:sub(1,#USER_SAMPLE_PREFIX)~=USER_SAMPLE_PREFIX then return false end
 local name=path:sub(#USER_SAMPLE_PREFIX+1)
 return #name>=5 and #name<=128 and name:match("^[%w_%-]+%.wav$")~=nil
end
local function validGeneratedSamplePath(path)
 if type(path)~="string" or path:sub(1,#GENERATED_SAMPLE_PREFIX)~=GENERATED_SAMPLE_PREFIX then return false end
 local name=path:sub(#GENERATED_SAMPLE_PREFIX+1)
 return #name>=5 and #name<=160 and name:match("^[%w_%-]+%.wav$")~=nil
end
local function validWritableSamplePath(path)return validUserSamplePath(path)or validGeneratedSamplePath(path)end
local function newId(prefix)
 M._serial=(M._serial or 0)+1
 local t=now()%2147483647;return (prefix or "id").."_"..string.format("%x_%x",t,M._serial)
end
local function cacheRead(key)
 local c=mod and mod.cache;if not(c and type(c.read)=="function") then return nil end
 local ok,v=pcall(function() return c:read(key) end);if ok then return v end;return nil
end
-- Pass939: project-owned track/clip/scene/note IDs use that same serial.
-- After a cold reload, first advance it past every ID already in the loaded
-- project for the current clock second. Otherwise a second newly added track
-- can duplicate an existing track and leave the song impossible to save.
-- A visited table prevents malformed cyclic data from hanging the UI; old
-- undo/redo history is excluded from the live identifier namespace.
function M._adoptProjectIdSerial(project)
 if type(project)~="table"then return 0 end
 local stamp=now()%2147483647;local floor=tonumber(M._serial)or 0
 local stack={project};local seen={};local count=0
 while #stack>0 and count<300000 do
  local v=stack[#stack];stack[#stack]=nil
  if type(v)=="table"and not seen[v]then
   seen[v]=true;count=count+1
   local id=rawget(v,"id")
   if type(id)=="string"then
    local ts,serial=id:match("^%w+_(%x+)_(%x+)$")
    if ts and tonumber(ts,16)==stamp then
     local n=tonumber(serial,16)
     if n and n>=0 and n<1000000000 and n>floor then floor=n end
    end
   end
   for key,child in pairs(v)do
    if type(child)=="table"and key~="undo"and key~="redo"then
     stack[#stack+1]=child
    end
   end
  end
 end
 M._serial=math.max(tonumber(M._serial)or 0,floor)
 return floor
end
-- Pass939: restarting the mod in the same second resets the module-local
-- serial. A fresh copy/import/new song could then reuse a saved song ID and
-- overwrite it on the next save. Allocate names against durable project
-- storage (including interrupted saves and deleted-song tombstones), and
-- never reuse the source project ID even if it is not currently on disk.
function M._freshProjectId(sourceId)
 for attempt=1,8192 do
  local id=newId("song")
  if id~=sourceId then
   local k=M.PROJECT_ROOT..id
   if cacheRead(k..".lua")==nil and cacheRead(k..".lua.tmp")==nil
      and cacheRead(k..".deleted")==nil and
      cacheRead(k..".autosave.latest")==nil and
      cacheRead(k..".recovery.latest")==nil then
    return id
   end
  end
 end
 return nil,"Unable to allocate a distinct project ID; existing songs preserved"
end
local function cacheWrite(key,data)
 local c=mod and mod.cache;if not(c and type(c.write)=="function") then return nil,"cache unavailable" end
 local ok,a,b=pcall(function() return c:write(key,data) end);if not ok then return nil,tostring(a) end
 if a==false or a==nil then return nil,tostring(b or "cache write failed") end;return true
end
-- A tiny receipt is committed only after a cache export's full bytes have
-- been read back and verified. Repeated WAV/project/MIDI exports can then
-- determine occupied names without pulling an earlier multi-MB cache blob.
-- Missing receipts are handled conservatively by the legacy full-key probe.
function M._exportCacheClaimKey(path)
 if type(path)=="string" and path:match("^exports/") then
  return "music_maker/export_claims/"..path
 end
 return nil
end
function M._markVerifiedCacheExport(path,projectId)
 local claim=M._exportCacheClaimKey(path)
 if claim then
  local receipt="VERIFIED_COMPLETE"..(projectId and ("\t"..tostring(projectId)) or "")
  local ok=cacheWrite(claim,receipt)
  return ok and cacheRead(claim)==receipt or false
 end
 return false
end
function M._cacheExportOccupied(path)
 local claim=M._exportCacheClaimKey(path)
 local receipt=claim and cacheRead(claim)
 if type(receipt)=="string" and receipt:sub(1,#"VERIFIED_COMPLETE")=="VERIFIED_COMPLETE" then return true end
 if path:match("%.prbeat$") and cacheRead(path..".part0001")~=nil then return true end
 return cacheRead(path)~=nil
end
function M._cachedProjectExportClaimId(path)
 local claim=M._exportCacheClaimKey(path)
 local v=claim and cacheRead(claim)
 return type(v)=="string" and v:match("^VERIFIED_COMPLETE\t([%w_%-]+)$") or nil
end
local function cacheDelete(key)
 local c=mod and mod.cache;if not(c and type(c.delete)=="function") then return false end
 local ok,v=pcall(function() return c:delete(key) end);return ok and v~=false
end
local function q(s) return string.format("%q",tostring(s or "")) end
local B64_CHARS="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function base64Encode(data)
 data=tostring(data or "")
 if love and love.data and type(love.data.encode)=="function" then local ok,v=pcall(love.data.encode,"string","base64",data);if ok and type(v)=="string"then return v end end
 local out={};local n=#data;local oi=0
 for i=1,n,3 do local a=data:byte(i)or 0;local b=data:byte(i+1)or 0;local c=data:byte(i+2)or 0;local v=a*65536+b*256+c;local rem=n-i+1;oi=oi+1;out[oi]=B64_CHARS:sub(math.floor(v/262144)%64+1,math.floor(v/262144)%64+1);oi=oi+1;out[oi]=B64_CHARS:sub(math.floor(v/4096)%64+1,math.floor(v/4096)%64+1);oi=oi+1;out[oi]=rem>1 and B64_CHARS:sub(math.floor(v/64)%64+1,math.floor(v/64)%64+1)or"=";oi=oi+1;out[oi]=rem>2 and B64_CHARS:sub(v%64+1,v%64+1)or"=" end
 return table.concat(out)
end
local function base64Decode(text)
 if type(text)~="string" then return nil,"Invalid Base64 asset" end
 text=text:gsub("%s","")
 -- Validate before calling a host decoder: some host implementations accept
 -- invalid padding or truncated input and silently recover altered audio.
 if #text==0 or #text%4~=0 or text:find("[^A-Za-z0-9+/=]") then return nil,"Invalid Base64 asset" end
 local pad=0
 if text:sub(-2)=="==" then pad=2 elseif text:sub(-1)=="=" then pad=1 end
 if (#text/4)*3-pad>32*1024*1024 then return nil,"Embedded audio exceeds 32 MB limit"end
 if text:sub(1,#text-pad):find("=",1,true) then return nil,"Invalid Base64 padding"end
 local last=text:sub(-4)
 local map={};for i=1,#B64_CHARS do map[B64_CHARS:sub(i,i)]=i-1 end
 if pad==2 and (map[last:sub(2,2)]or 0)%16~=0 then return nil,"Invalid Base64 padding"end
 if pad==1 and (map[last:sub(3,3)]or 0)%4~=0 then return nil,"Invalid Base64 padding"end
 if love and love.data and type(love.data.decode)=="function" then local ok,v=pcall(love.data.decode,"string","base64",text);if ok and type(v)=="string"then return v end end
 local map={};for i=1,#B64_CHARS do map[B64_CHARS:sub(i,i)]=i-1 end;local out={};local oi=0
 for i=1,#text,4 do local c1,c2,c3,c4=text:sub(i,i),text:sub(i+1,i+1),text:sub(i+2,i+2),text:sub(i+3,i+3);local a,b=map[c1],map[c2];if a==nil or b==nil then return nil,"Invalid Base64 asset"end;local d3=c3=="="and nil or map[c3];local d4=c4=="="and nil or map[c4];if c3~="="and d3==nil or c4~="="and d4==nil then return nil,"Invalid Base64 asset"end;local v=a*262144+b*4096+(d3 or 0)*64+(d4 or 0);oi=oi+1;out[oi]=string.char(math.floor(v/65536)%256);if c3~="="then oi=oi+1;out[oi]=string.char(math.floor(v/256)%256)end;if c4~="="then oi=oi+1;out[oi]=string.char(v%256)end end
 return table.concat(out)
end
local function serialize(v,depth,seen,strict)
 depth=depth or 0;if depth>32 then error("project nesting too deep") end
 local tv=type(v)
 if tv=="nil" then return "nil" elseif tv=="boolean" then return tostring(v)
 elseif tv=="number" then
  -- Pass313: never persist NaN/Infinity, which are not valid literal data.
  if strict and (v~=v or v==math.huge or v==-math.huge)then error("project contains non-finite number")end
  return tostring(v)
 elseif tv=="string" then return q(v) end
 -- Legacy non-project serializers retain their old permissive semantics;
 -- project saves/exports must never silently replace a function with nil.
 if tv~="table" then if strict then error("project contains unsupported "..tv.." value")end;return "nil" end
 seen=seen or {};if seen[v] then error("project contains cyclic table") end;seen[v]=true
 local ks={};for k in pairs(v)do local kt=type(k)
  if kt=="string" or kt=="number" then
   if strict and kt=="number" and (k~=k or k==math.huge or k==-math.huge)then error("project contains non-finite table key")end
   ks[#ks+1]=k
  elseif strict then error("project contains unsupported "..kt.." table key")end
 end
 table.sort(ks,function(a,b) return tostring(a)<tostring(b) end)
 local out={"{"};for _,k in ipairs(ks) do local key=type(k)=="number" and ("["..k.."]") or ("["..q(k).."]");out[#out+1]=key.."="..serialize(v[k],depth+1,seen,strict).."," end;out[#out+1]="}";seen[v]=nil;return table.concat(out)
end
-- Pass319: projects larger than our decoder's ceiling must never be
-- reported as successfully saved and then fail to reopen. This size limit
-- matches the data-only decoder; serialization itself is still in-memory.
M.MAX_SERIALIZED_PROJECT_BYTES=192*1024*1024
function M._guardedSerialize(document)
 local ok,bytes=pcall(serialize,document,0,{},true)
 if not ok or type(bytes)~="string"then return nil,"Project serialization failed: "..tostring(bytes)end
 if #bytes>M.MAX_SERIALIZED_PROJECT_BYTES then
  return nil,"Project serialization size exceeds the supported saved-project limit"
 end
 return bytes
end
-- Pass308: persisted Beat Maker documents are data, not Lua programs.  The
-- legacy on-disk representation is a serialized Lua table literal.  Validate
-- its *grammar* before compiling: an empty Lua environment alone cannot stop
-- a function expression, unbounded loop, or resource-exhausting code.
-- Accept the serializer's [] keys, scalar literals, tables and harmless legacy
-- identifier fields/array entries. Never accept calls, operators or comments.
function M._serializedTableLiteralOnly(raw)
 if type(raw)~="string" then return nil,"Invalid saved project data" end
 local pos,n,nodes=1,#raw,0
 local function spaces()
  local _,last=raw:find("^%s*",pos)
  if last then pos=last+1 end
 end
 local function quoted()
  local quote=raw:sub(pos,pos);if quote~='"' and quote~="'"then return false end
  pos=pos+1
  while pos<=n do
   local at=raw:find("[\\\"']",pos)
   if not at then return false end
   local ch=raw:sub(at,at)
   if ch==quote then pos=at+1;return true end
   if ch=="\\"then
    local nextch=raw:sub(at+1,at+1);if nextch=="" then return false end
    if nextch:match("%d")then
     pos=at+2;for _=1,2 do if raw:sub(pos,pos):match("%d")then pos=pos+1 else break end end
    elseif nextch=="x"then pos=at+4
    elseif nextch=="z"then
     pos=at+2;while pos<=n and raw:sub(pos,pos):match("%s")do pos=pos+1 end
    else pos=at+2 end
   else pos=at+1 end
  end
  return false
 end
 local function numberLiteral()
  local start=pos
  if raw:sub(pos,pos)=="-" then pos=pos+1 end
  if raw:sub(pos,pos+1):lower()=="0x"then
   pos=pos+2
   local digits=0
   while raw:sub(pos,pos):match("[%da-fA-F]")do pos=pos+1;digits=digits+1 end
   if raw:sub(pos,pos)=="."then pos=pos+1;while raw:sub(pos,pos):match("[%da-fA-F]")do pos=pos+1;digits=digits+1 end end
   if digits==0 then return false end
   if raw:sub(pos,pos):lower()=="p"then
    pos=pos+1;if raw:sub(pos,pos):match("[%+%-]")then pos=pos+1 end
    if not raw:sub(pos,pos):match("%d")then return false end
    while raw:sub(pos,pos):match("%d")do pos=pos+1 end
   end
  else
   local digits=0
   while raw:sub(pos,pos):match("%d")do pos=pos+1;digits=digits+1 end
   if raw:sub(pos,pos)=="."then pos=pos+1;while raw:sub(pos,pos):match("%d")do pos=pos+1;digits=digits+1 end end
   if digits==0 then return false end
   if raw:sub(pos,pos):lower()=="e"then
    pos=pos+1;if raw:sub(pos,pos):match("[%+%-]")then pos=pos+1 end
    if not raw:sub(pos,pos):match("%d")then return false end
    while raw:sub(pos,pos):match("%d")do pos=pos+1 end
   end
  end
  local v=tonumber(raw:sub(start,pos-1))
  return v~=nil and v==v and v~=math.huge and v~=-math.huge
 end
 local value
 value=function(depth)
  if depth>40 then return false end
  nodes=nodes+1;if nodes>1500000 then return false end
  spaces();local c=raw:sub(pos,pos)
  if c=='"' or c=="'"then return quoted() end
  if c=="{"then
   pos=pos+1;spaces()
   while raw:sub(pos,pos)~="}"do
    if pos>n then return false end
    nodes=nodes+1;if nodes>1500000 then return false end
    if raw:sub(pos,pos)=="["then
     pos=pos+1;spaces();local k=raw:sub(pos,pos)
     if k=='"' or k=="'"then if not quoted()then return false end
     elseif not numberLiteral()then return false end
     spaces();if raw:sub(pos,pos)~=']'then return false end;pos=pos+1
     spaces();if raw:sub(pos,pos)~='='then return false end;pos=pos+1
     if not value(depth+1)then return false end
    else
     local ident=raw:match("^([%a_][%w_]*)",pos)
     if ident then
      local endId=pos+#ident;local after=raw:match("^%s*()",endId)
      if after and raw:sub(after,after)=='='then
       pos=after+1;if not value(depth+1)then return false end
      elseif not value(depth+1)then return false end
     elseif not value(depth+1)then return false end
    end
    spaces();local sep=raw:sub(pos,pos)
    if sep==',' or sep==';'then pos=pos+1;spaces()
    elseif sep~='}'then return false end
   end
   pos=pos+1;return true
  end
  if c=='-' or c=='.' or c:match("%d")then return numberLiteral()end
  local word=raw:match("^([%a_][%w_]*)",pos)
  if word=="true" or word=="false" or word=="nil"then pos=pos+#word;return true end
  return false
 end
 if not value(0)then return nil,"Saved project must contain only literal data"end
 spaces();if pos<=n then return nil,"Saved project contains trailing expressions"end
 return true
end
local function deserialize(raw)
 if type(raw)~="string" or #raw>M.MAX_SERIALIZED_PROJECT_BYTES then return nil,"invalid project data" end
 local literal,reason=M._serializedTableLiteralOnly(raw);if not literal then return nil,reason end
 local loader=loadstring or load;local chunk,err
 if load==loader and _VERSION~="Lua 5.1" then chunk,err=load("return "..raw,"MusicMakerProject","t",{}) else chunk,err=loader("return "..raw,"MusicMakerProject") end
 if not chunk then return nil,err end
 if setfenv then pcall(setfenv,chunk,{}) end
 local ok,v=pcall(chunk);if not ok or type(v)~="table" then return nil,tostring(v or "not a project") end;return v
end
local function esc(s) return tostring(s or ""):gsub("%%","%%25"):gsub("\t","%%09"):gsub("\r","%%0D"):gsub("\n","%%0A") end
local function unesc(s) return tostring(s or ""):gsub("%%0[Aa]","\n"):gsub("%%0[Dd]","\r"):gsub("%%09","\t"):gsub("%%25","%%") end

M.SCALES={
 Major={0,2,4,5,7,9,11},["Natural Minor"]={0,2,3,5,7,8,10},["Harmonic Minor"]={0,2,3,5,7,8,11},["Melodic Minor"]={0,2,3,5,7,9,11},
 Pentatonic={0,2,4,7,9},Blues={0,3,5,6,7,10},Dorian={0,2,3,5,7,9,10},Phrygian={0,1,3,5,7,8,10},Mixolydian={0,2,4,5,7,9,10},Chromatic={0,1,2,3,4,5,6,7,8,9,10,11},
}
M.KEYS={"C","C#","D","Eb","E","F","F#","G","Ab","A","Bb","B"}
M.HARMONY_CHORD_TYPES={"Major","Minor","Sus2","Sus4","Major 7","Minor 7","Dominant 7","Power Chord"}
M.CHORDS={Major={0,4,7},Minor={0,3,7},Sus2={0,2,7},Sus4={0,5,7},["Major 7"]={0,4,7,11},["Minor 7"]={0,3,7,10},["Dominant 7"]={0,4,7,10},["Power Chord"]={0,7}}
M.STEP_CONDITIONS={"ALWAYS","FIRST","EVERY 2","EVERY 4","2 OF 4","3 OF 4","4 OF 4","FILL","NOT FILL"}
local STEP_CONDITION_SET={};for _,v in ipairs(M.STEP_CONDITIONS)do STEP_CONDITION_SET[v]=true end
local function normalizeStepCondition(v)v=tostring(v or"ALWAYS"):upper();return STEP_CONDITION_SET[v]and v or"ALWAYS"end
function M.stepConditionAllows(step,cycle,fillMode)
 local c=normalizeStepCondition(type(step)=="table"and step.condition or step);cycle=math.max(1,math.floor(tonumber(cycle)or 1));if c=="ALWAYS"then return true elseif c=="FIRST"then return cycle==1 elseif c=="EVERY 2"then return cycle%2==0 elseif c=="EVERY 4"then return cycle%4==0 elseif c=="2 OF 4"then return cycle%4==2 elseif c=="3 OF 4"then return cycle%4==3 elseif c=="4 OF 4"then return cycle%4==0 elseif c=="FILL"then return fillMode==true elseif c=="NOT FILL"then return fillMode~=true end;return true
end
M.GROOVE_PRESETS={
 {id="factory_straight",name="STRAIGHT",swing=0,groove=0,timingHumanize=0,velocityHumanize=0},
 {id="factory_shuffle",name="SHUFFLE",swing=.58,groove=.18,timingHumanize=.02,velocityHumanize=.03},
 {id="factory_loose",name="LOOSE",swing=.18,groove=.22,timingHumanize=.22,velocityHumanize=.18},
 {id="factory_pushed",name="PUSHED",swing=.08,groove=-.18,timingHumanize=.04,velocityHumanize=.08},
 {id="factory_laidback",name="LAID BACK",swing=.28,groove=.26,timingHumanize=.08,velocityHumanize=.12},
}
M.SYNTH_PRESET_ORDER={"INIT","SUPERSAW CHORDS","FESTIVAL LEAD","TRANCE LEAD","RAVE STAB","SUB PUNCH","REESE","PLUCK","PAD","ACID","WAVETABLE MOTION","FM BELL","PULSE BASS"}
M.KEYBOARD_PROFILE_ORDER={"PIANO KEYS","ELECTRIC PIANO","DRAWBAR ORGAN","STRING ENSEMBLE","BELL KEYS","CHIP KEYS","FESTIVAL LEAD","TRANCE LEAD"}
M.SYNTH_PRESETS={
 ["INIT"]={osc1={wave="saw",octave=0,semitone=0,fine=0,level=.8,wavetable=.5,pulseWidth=.5},osc2={wave="saw",octave=0,semitone=0,fine=7,level=.55,wavetable=.5,pulseWidth=.5},fm={enabled=false,index=0,ratio=2},filter={type="lowpass",cutoff=9000,resonance=.12},env={attack=.005,decay=.12,sustain=.68,release=.22},lfo={rate=1.5,filter=0,pitch=0,amp=0,pan=0,osc1=0,osc2=0,fm=0,phase=0,shape="SINE"},modEnv={attack=.005,decay=.18,sustain=0,release=.22,pitch=0,amp=0,osc1=0,osc2=0,fm=0},interaction={mode="MIX",amount=0},supersaw={enabled=false,voices=7,detune=16,spread=.72}},
 ["SUPERSAW CHORDS"]={osc1={wave="saw",octave=0,semitone=0,fine=-5,level=.72},osc2={wave="saw",octave=0,semitone=0,fine=6,level=.62},filter={type="lowpass",cutoff=7600,resonance=.18},env={attack=.018,decay=.22,sustain=.72,release=.48},lfo={rate=.35,filter=.08,pitch=0},supersaw={enabled=true,voices=9,detune=22,spread=.9}},
 ["FESTIVAL LEAD"]={osc1={wave="saw",octave=0,semitone=0,fine=0,level=.8},osc2={wave="square",octave=1,semitone=0,fine=5,level=.3},filter={type="lowpass",cutoff=10500,resonance=.16},env={attack=.002,decay=.08,sustain=.76,release=.18},lfo={rate=5.2,filter=.04,pitch=.025},supersaw={enabled=true,voices=7,detune=18,spread=.76}},
 ["TRANCE LEAD"]={osc1={wave="saw",octave=0,semitone=0,fine=-6,level=.76},osc2={wave="saw",octave=0,semitone=0,fine=7,level=.72},filter={type="lowpass",cutoff=8800,resonance=.24},env={attack=.006,decay=.15,sustain=.8,release=.34},lfo={rate=6,filter=.12,pitch=.018},supersaw={enabled=true,voices=9,detune=25,spread=.95}},
 ["RAVE STAB"]={osc1={wave="saw",octave=0,semitone=0,fine=0,level=.8},osc2={wave="square",octave=0,semitone=7,fine=0,level=.5},filter={type="lowpass",cutoff=6200,resonance=.34},env={attack=.001,decay=.11,sustain=.18,release=.12},lfo={rate=1,filter=0,pitch=0},supersaw={enabled=true,voices=5,detune=12,spread=.58}},
 ["SUB PUNCH"]={osc1={wave="sine",octave=-1,semitone=0,fine=0,level=1},osc2={wave="triangle",octave=-1,semitone=0,fine=0,level=.28},filter={type="lowpass",cutoff=420,resonance=.08},env={attack=.001,decay=.08,sustain=.82,release=.12},lfo={rate=1,filter=0,pitch=0},supersaw={enabled=false,voices=1,detune=0,spread=0}},
 ["REESE"]={osc1={wave="saw",octave=-1,semitone=0,fine=-11,level=.75},osc2={wave="saw",octave=-1,semitone=0,fine=11,level=.75},filter={type="lowpass",cutoff=2400,resonance=.28},env={attack=.012,decay=.18,sustain=.82,release=.3},lfo={rate=.55,filter=.3,pitch=.012},supersaw={enabled=true,voices=5,detune=14,spread=.8}},
 ["PLUCK"]={osc1={wave="saw",octave=0,semitone=0,fine=0,level=.78},osc2={wave="triangle",octave=1,semitone=0,fine=0,level=.28},filter={type="lowpass",cutoff=5200,resonance=.3},env={attack=.001,decay=.13,sustain=.12,release=.18},lfo={rate=1.2,filter=.08,pitch=0},supersaw={enabled=true,voices=3,detune=10,spread=.42}},
 ["PAD"]={osc1={wave="saw",octave=0,semitone=0,fine=-8,level=.58},osc2={wave="triangle",octave=0,semitone=7,fine=8,level=.42},filter={type="lowpass",cutoff=4200,resonance=.14},env={attack=.65,decay=.7,sustain=.72,release=1.5},lfo={rate=.22,filter=.25,pitch=.008},supersaw={enabled=true,voices=7,detune=19,spread=.88}},
 ["ACID"]={osc1={wave="saw",octave=-1,semitone=0,fine=0,level=.92},osc2={wave="square",octave=-1,semitone=0,fine=0,level=.18},filter={type="lowpass",cutoff=1800,resonance=.72},env={attack=.001,decay=.16,sustain=.34,release=.08},lfo={rate=3.5,filter=.42,pitch=0},supersaw={enabled=false,voices=1,detune=0,spread=0}},
 ["WAVETABLE MOTION"]={osc1={wave="wavetable",octave=0,semitone=0,fine=-4,level=.76,wavetable=.68},osc2={wave="wavetable",octave=0,semitone=7,fine=4,level=.42,wavetable=.28},filter={type="lowpass",cutoff=5800,resonance=.22},env={attack=.08,decay=.36,sustain=.7,release=.8},lfo={rate=.42,filter=.32,pitch=.004,shape="TRIANGLE"},supersaw={enabled=true,voices=5,detune=12,spread=.72}},
 ["FM BELL"]={osc1={wave="sine",octave=0,semitone=0,fine=0,level=.82},osc2={wave="sine",octave=1,semitone=0,fine=0,level=.24},fm={enabled=true,index=3.4,ratio=2.75},filter={type="highpass",cutoff=240,resonance=.08},env={attack=.001,decay=.74,sustain=.06,release=1.25},lfo={rate=4.4,filter=0,pitch=.002,shape="SINE"},supersaw={enabled=false,voices=1,detune=0,spread=0}},
 ["PULSE BASS"]={osc1={wave="pulse",octave=-1,semitone=0,fine=0,level=.9,pulseWidth=.33},osc2={wave="saw",octave=-1,semitone=0,fine=7,level=.26},filter={type="lowpass",cutoff=1450,resonance=.38},env={attack=.002,decay=.12,sustain=.74,release=.14},lfo={rate=2.2,filter=.18,pitch=0,shape="SQUARE"},supersaw={enabled=false,voices=1,detune=0,spread=0}},
 -- Keyboard-style profiles are synthesis patches, not sampled acoustic instruments.
 -- They give the playable piano surface distinct familiar characters while keeping
 -- the renderer deterministic, lightweight and portable on the same audio engine.
 ["PIANO KEYS"]={osc1={wave="triangle",octave=0,semitone=0,fine=0,level=.86},osc2={wave="sine",octave=1,semitone=0,fine=0,level=.24},filter={type="lowpass",cutoff=7200,resonance=.08},env={attack=.002,decay=.42,sustain=.34,release=.58},lfo={rate=.3,filter=.02,pitch=0},supersaw={enabled=false,voices=1,detune=0,spread=0}},
 ["ELECTRIC PIANO"]={osc1={wave="sine",octave=0,semitone=0,fine=0,level=.88},osc2={wave="triangle",octave=1,semitone=0,fine=3,level=.33},filter={type="lowpass",cutoff=6100,resonance=.12},env={attack=.004,decay=.58,sustain=.42,release=.72},lfo={rate=4.2,filter=.02,pitch=.006},supersaw={enabled=false,voices=1,detune=0,spread=0}},
 ["DRAWBAR ORGAN"]={osc1={wave="sine",octave=0,semitone=0,fine=0,level=.85},osc2={wave="square",octave=1,semitone=0,fine=0,level=.22},filter={type="lowpass",cutoff=9200,resonance=.05},env={attack=.006,decay=.04,sustain=.92,release=.16},lfo={rate=5.6,filter=.02,pitch=.009},supersaw={enabled=false,voices=1,detune=0,spread=0}},
 ["STRING ENSEMBLE"]={osc1={wave="saw",octave=0,semitone=0,fine=-5,level=.62},osc2={wave="triangle",octave=0,semitone=7,fine=5,level=.34},filter={type="lowpass",cutoff=5400,resonance=.1},env={attack=.28,decay=.48,sustain=.78,release=1.15},lfo={rate=.35,filter=.14,pitch=.006},supersaw={enabled=true,voices=5,detune=14,spread=.7}},
 ["BELL KEYS"]={osc1={wave="sine",octave=0,semitone=0,fine=0,level=.78},osc2={wave="triangle",octave=2,semitone=7,fine=0,level=.29},filter={type="highpass",cutoff=380,resonance=.08},env={attack=.001,decay=.72,sustain=.08,release=1.08},lfo={rate=3.1,filter=0,pitch=.003},supersaw={enabled=false,voices=1,detune=0,spread=0}},
 ["CHIP KEYS"]={osc1={wave="square",octave=0,semitone=0,fine=0,level=.72},osc2={wave="square",octave=1,semitone=0,fine=0,level=.22},filter={type="lowpass",cutoff=11800,resonance=.04},env={attack=.001,decay=.08,sustain=.66,release=.08},lfo={rate=6,filter=0,pitch=0},supersaw={enabled=false,voices=1,detune=0,spread=0}},
}
M.TEMPLATES={
 ["Empty Project"]={bpm=128,key="C",scale="Natural Minor",genre="Empty",tracks={}},
 ["Festival House"]={bpm=128,key="F",scale="Natural Minor",genre="Festival House"},
 ["Progressive House"]={bpm=126,key="A",scale="Natural Minor",genre="Progressive House"},
 ["Bass House"]={bpm=126,key="F",scale="Natural Minor",genre="Bass House"},
 ["Big Room"]={bpm=130,key="D",scale="Natural Minor",genre="Big Room"},
 ["Drum & Bass"]={bpm=174,key="F",scale="Natural Minor",genre="Drum & Bass"},
 Dubstep={bpm=145,key="F",scale="Natural Minor",genre="Dubstep"},
 ["Melodic Bass"]={bpm=150,key="D",scale="Natural Minor",genre="Melodic Bass"},
 Trance={bpm=138,key="A",scale="Natural Minor",genre="Trance"},Techno={bpm=136,key="F",scale="Natural Minor",genre="Techno"},
 ["Hardstyle / Hard Dance"]={bpm=150,key="F",scale="Natural Minor",genre="Hardstyle / Hard Dance"},["Classic Rave"]={bpm=150,key="C",scale="Natural Minor",genre="Classic Rave"},
 House={bpm=124,key="A",scale="Natural Minor",genre="House"},Festival={bpm=128,key="F",scale="Natural Minor",genre="Festival"},
 Trap={bpm=145,key="D",scale="Natural Minor",genre="Trap"},Chiptune={bpm=150,key="C",scale="Major",genre="Chiptune"},
 Battle={bpm=150,key="D",scale="Natural Minor",genre="Battle"},Chill={bpm=92,key="C",scale="Major",genre="Chill"},Custom={bpm=128,key="C",scale="Natural Minor",genre="Custom"},
}
M.LIGHTSHOW_FORMAT_VERSION=3
M.LIGHT_CUE_TYPES={
 laser_family="LASER FAMILY",laser_activation="LASER ACTIVE",laser_burst="LASER BURST",laser="LASER",beam_movement="BEAM MOVEMENT",beam_angle="BEAM ANGLE",beam_width="BEAM WIDTH",beam="BEAM",fixture_intensity="FIXTURE INTENSITY",fixture_movement="FIXTURE MOVEMENT",fixture_focus="FIXTURE FOCUS",color="COLOR",color_shift="COLOR SHIFT",palette="PALETTE",fog="FOG",fog_hit="FOG HIT",ground_fog="GROUND FOG",cloud_brightness="CLOUD BRIGHTNESS",cloud_flash="CLOUD FLASH",cloud="CLOUD",strobe="STROBE",wash="WASH",blackout="BLACKOUT",bass_wave="BASS WAVE",searchlight="SEARCHLIGHT",environmental_illumination="ENVIRONMENT LIGHT",pokemon_lighting="POKEMON LIGHTING",npc_lighting="NPC LIGHTING",water_lighting="WATER LIGHTING",headline="HEADLINE",drop_flash="DROP FLASH",drop_hit="DROP HIT",sweep="SWEEP",fan="FAN",atmosphere="ATMOSPHERE",special="SPECIAL"
}
M.LIGHTSHOW_LANES={"lasers","beam_movement","fixture_intensity","fixture_focus","color_palette","fog","clouds","strobe","wash","blackout","bass_waves","searchlights","environment","pokemon","npcs","water","headline"}
M.LIGHT_CUE_MOVEMENTS={"hold","double_fan","sky_sweep","scanner_lattice","burst_tunnel","laser_cage","rave_portal","kinetic_grid"}
local function lightLaneForType(kind)
 kind=tostring(kind or "special"):lower()
 if kind:find("laser",1,true)then return"lasers"elseif kind:find("beam",1,true)or kind=="sweep"or kind=="fan"then return"beam_movement"elseif kind:find("fixture_intensity",1,true)then return"fixture_intensity"elseif kind:find("focus",1,true)then return"fixture_focus"elseif kind=="color"or kind=="color_shift"or kind=="palette"then return"color_palette"elseif kind:find("ground_fog",1,true)or kind:find("fog",1,true)then return"fog"elseif kind:find("cloud",1,true)then return"clouds"elseif kind:find("strobe",1,true)then return"strobe"elseif kind:find("wash",1,true)then return"wash"elseif kind:find("blackout",1,true)then return"blackout"elseif kind:find("bass_wave",1,true)then return"bass_waves"elseif kind:find("search",1,true)then return"searchlights"elseif kind:find("environment",1,true)or kind=="atmosphere"then return"environment"elseif kind:find("pokemon",1,true)then return"pokemon"elseif kind:find("npc",1,true)then return"npcs"elseif kind:find("water",1,true)then return"water"elseif kind:find("headline",1,true)then return"headline"end
 return"fixture_intensity"
end
local function normalizeLightCue(c)
 c=c or{};c.id=c.id or newId("cue");c.type=tostring(c.type or"special"):lower();c.lane=c.lane or lightLaneForType(c.type);c.fixtureRole=c.fixtureRole or ((c.lane=="lasers"and"laser_projector")or(c.lane=="wash"and"wash")or(c.lane=="searchlights"and"searchlight")or(c.lane=="strobe"and"strobe")or(c.lane=="environment"and"uplight")or"accent");c.anchorMode=c.anchorMode or"WORLD_FIXED";c.priority=clamp(c.priority or((c.lane=="headline")and 1 or .72),0,1);c.version=tonumber(c.version)or 1;c.bar=math.max(0,tonumber(c.bar)or 0);c.amount=clamp(c.amount or .75,0,1);c.duration=math.max(.02,tonumber(c.duration)or .25)
 -- Always preserve valid authored keys; an invalid imported key array
 -- fails closed in playback rather than becoming a bright default cue.
 if c.intensityKeys~=nil then
  local keys=M.LightCurve.copy(c.intensityKeys)
  c.intensityKeys=keys or{{at=0,value=0,curve='HOLD'},{at=1,value=0,curve='LINEAR'}}
 end
 if c.fixtureMotionKeys~=nil then
  local keys=M.FixtureMotion.copy(c.fixtureMotionKeys)
  if not keys then c.muted=true end -- malformed import cannot create beams
  c.fixtureMotionKeys=keys
 end
 c.fadeIn=clamp(tonumber(c.fadeIn)or math.min(.06,c.duration*.18),0,M.LightAuthor.span(c));c.fadeOut=clamp(tonumber(c.fadeOut)or math.min(.18,c.duration*.30),0,M.LightAuthor.span(c));c.beatSync=c.beatSync==true;c.frequency=clamp(tonumber(c.frequency)or 1,.25,8);c.movementPattern=tostring(c.movementPattern or"hold"):lower();local movementOK=false;for _,v in ipairs(M.LIGHT_CUE_MOVEMENTS)do if c.movementPattern==v then movementOK=true break end end;if not movementOK then c.movementPattern="hold"end;c.movementSpeed=clamp(tonumber(c.movementSpeed)or 1,.25,4);c.spread=clamp(tonumber(c.spread)or .5,0,1);c.layer=math.floor(clamp(tonumber(c.layer)or 1,1,8));c.manualLock=c.manualLock==true;c.muted=c.muted==true;c.orphanedFixtureId=(type(c.orphanedFixtureId)=="string" and c.orphanedFixtureId~="")and c.orphanedFixtureId or nil;if c.orphanedFixtureId then c.muted=true end;c.fixtureId=(type(c.fixtureId)=="string"and c.fixtureId~="")and c.fixtureId or nil;c.origin=(c.origin=="GENERATED")and"GENERATED"or"MANUAL";return c
end
local function normalizeLightshow(ls)
 ls=ls or{};ls.formatVersion=M.LIGHTSHOW_FORMAT_VERSION;ls.cues=ls.cues or{};ls.fixtures=ls.fixtures or{};ls.lanes=ls.lanes or{};for _,lane in ipairs(M.LIGHTSHOW_LANES)do if ls.lanes[lane]==nil then ls.lanes[lane]={enabled=true}end end;for i,c in ipairs(ls.cues)do ls.cues[i]=normalizeLightCue(c)end;return ls
end

local NOTE_INDEX={C=0,["C#"]=1,Db=1,D=2,["D#"]=3,Eb=3,E=4,F=5,["F#"]=6,Gb=6,G=7,["G#"]=8,Ab=8,A=9,["A#"]=10,Bb=10,B=11}
local function rootOf(key) return NOTE_INDEX[tostring(key or "C")] or 0 end
local function defaultTrack(name,kind,instrument)
 return {id=newId("trk"),name=name,type=kind or "sample",instrument=instrument or "",color=1,volume=.82,pan=0,mute=false,solo=false,arm=false,monitor="AUTO",bus="MASTER",sends={reverb=0,delay=0},effects={},automation={},patterns={},frozen=false}
end
local function multisamplerDefaultSampler()
 return {start=0,finish=1,normalize=false,reverse=false,fadeIn=.002,fadeOut=.015,pitch=0,tune=0,mode="GATE",filterCutoff=18000,attack=0,decay=0,sustain=1,release=.03,velocitySensitivity=1}
end
local function normalizeMultisamplerZone(z,index)
 z=type(z)=="table"and z or{};z.id=(type(z.id)=="string"and z.id~="")and z.id or newId("zone");z.sample=tostring(z.sample or"");z.name=tostring(z.name or(z.sample:match("([^/]+)%.wav$")or("ZONE "..tostring(index or 1)))):sub(1,64)
 z.rootKey=math.floor(clamp(tonumber(z.rootKey)or 60,0,127)+.5);z.keyLow=math.floor(clamp(tonumber(z.keyLow)or z.rootKey,0,127)+.5);z.keyHigh=math.floor(clamp(tonumber(z.keyHigh)or z.rootKey,0,127)+.5);if z.keyLow>z.keyHigh then z.keyLow,z.keyHigh=z.keyHigh,z.keyLow end;z.rootKey=clamp(z.rootKey,z.keyLow,z.keyHigh)
 z.velLow=clamp(tonumber(z.velLow)or 0,0,1);z.velHigh=clamp(tonumber(z.velHigh)or 1,0,1);if z.velLow>z.velHigh then z.velLow,z.velHigh=z.velHigh,z.velLow end;z.roundRobinGroup=tostring(z.roundRobinGroup or""):sub(1,48);z.roundRobinIndex=math.max(1,math.floor(tonumber(z.roundRobinIndex)or 1));z.gain=clamp(tonumber(z.gain)or 1,0,2);z.tune=clamp(tonumber(z.tune)or 0,-100,100)
 local base=multisamplerDefaultSampler();z.sampler=type(z.sampler)=="table"and z.sampler or{};for k,v in pairs(base)do if z.sampler[k]==nil then z.sampler[k]=v end end;z.sampler.start=clamp(tonumber(z.sampler.start)or 0,0,.999);z.sampler.finish=clamp(tonumber(z.sampler.finish)or 1,z.sampler.start+.001,1);z.sampler.pitch=clamp(tonumber(z.sampler.pitch)or 0,-48,48);z.sampler.tune=clamp(tonumber(z.sampler.tune)or 0,-100,100);z.sampler.filterCutoff=clamp(tonumber(z.sampler.filterCutoff)or 18000,40,18000);z.sampler.attack=clamp(tonumber(z.sampler.attack)or 0,0,10);z.sampler.decay=clamp(tonumber(z.sampler.decay)or 0,0,10);z.sampler.sustain=clamp(z.sampler.sustain==nil and 1 or tonumber(z.sampler.sustain)or 1,0,1);z.sampler.release=clamp(tonumber(z.sampler.release)or .03,0,10);z.sampler.velocitySensitivity=clamp(z.sampler.velocitySensitivity==nil and 1 or tonumber(z.sampler.velocitySensitivity)or 1,0,1);z.sampler.mode=({["ONE SHOT"]=true,GATE=true,LOOP=true})[tostring(z.sampler.mode or"GATE"):upper()]and tostring(z.sampler.mode or"GATE"):upper()or"GATE";z.sampler.normalize=z.sampler.normalize==true;z.sampler.reverse=z.sampler.reverse==true;return z
end
local function normalizeMultisampler(ms)
 ms=type(ms)=="table"and ms or{};ms.enabled=ms.enabled~=false;ms.name=tostring(ms.name or"MULTISAMPLER"):sub(1,64);ms.zones=type(ms.zones)=="table"and ms.zones or{};if#ms.zones>128 then for i=#ms.zones,129,-1 do table.remove(ms.zones,i)end end;for i,z in ipairs(ms.zones)do ms.zones[i]=normalizeMultisamplerZone(z,i)end;return ms
end
local function defaultPattern(name,steps)
 return {id=newId("pat"),name=name or "Pattern",steps=steps or 16,lanes={},notes={},swing=0,groove=0,timingHumanize=0,velocityHumanize=0}
end
local function defaultLane(name,sample)
 return {id=newId("lane"),name=name or "Lane",length=16,sample=sample or "",choke=nil,mute=false,solo=false,steps={}}
end
local function defaultSynth() local x=deepcopy(M.SYNTH_PRESETS.INIT);x.preset="INIT";return x end
local function seedTemplate(p,name)
 if name=="Empty Project" then return end
 local g=tostring(p.genre):lower();local fast=g:find("drum") and true or false
 local kick=defaultTrack("KICK","sample","drums/kicks/kick_festival_01.wav");local bass=defaultTrack("BASS","synth","Synth Bass");bass.synth=defaultSynth();local chords=defaultTrack("CHORDS","synth","Supersaw");chords.synth=defaultSynth();chords.synth.supersaw.enabled=true
 local lead=defaultTrack("LEAD","synth","Lead");lead.synth=defaultSynth();local fx=defaultTrack("FX","sample","FX")
 p.tracks={kick,bass,chords,lead,fx};p.buses={MASTER={volume=.9},DRUMS={volume=1},BASS={volume=1},SYNTHS={volume=1},FX={volume=1}}
 kick.bus="DRUMS";bass.bus="BASS";chords.bus="SYNTHS";lead.bus="SYNTHS";fx.bus="FX"
 local pat=defaultPattern("MAIN GROOVE",16);local lane=defaultLane("KICK","drums/kicks/kick_festival_01.wav");for i=1,16,4 do lane.steps[i]={on=true,velocity=1,probability=1,pitch=0,nudge=0,accent=true,retrigger=1,roll=1,length=1} end;pat.lanes={lane};kick.patterns={pat}
 local bpat=defaultPattern("BASS",16);bpat.notes={{id=newId("note"),start=0,length=.85,pitch=36,velocity=.92},{id=newId("note"),start=1,length=.85,pitch=36,velocity=.9},{id=newId("note"),start=2,length=.85,pitch=43,velocity=.92},{id=newId("note"),start=3,length=.85,pitch=39,velocity=.9}};bass.patterns={bpat}
 local cpat=defaultPattern("CHORDS",16);chords.patterns={cpat};M.insertChord(p,chords.id,cpat.id,0,48,"Minor",4)
 local lpat=defaultPattern("LEAD",16);lead.patterns={lpat}
 p.scenes={{id=newId("scene"),name="INTRO",bars=8,patterns={[kick.id]=pat.id,[bass.id]=bpat.id,[chords.id]=cpat.id,[lead.id]=lpat.id},launchQuantize="BAR",followAction="NEXT",followRepeats=1,energy=.35},{id=newId("scene"),name="BUILD",bars=8,patterns={[kick.id]=pat.id,[bass.id]=bpat.id,[chords.id]=cpat.id,[lead.id]=lpat.id},launchQuantize="BAR",followAction="NEXT",followRepeats=1,energy=.7},{id=newId("scene"),name="DROP",bars=16,patterns={[kick.id]=pat.id,[bass.id]=bpat.id,[chords.id]=cpat.id,[lead.id]=lpat.id},launchQuantize="BAR",followAction="NEXT",followRepeats=1,energy=1},{id=newId("scene"),name="BREAKDOWN",bars=8,patterns={[chords.id]=cpat.id,[lead.id]=lpat.id},launchQuantize="BAR",followAction="NEXT",followRepeats=1,energy=.3}}
 p.arrangement={{sceneId=p.scenes[1].id,startBar=0,bars=8},{sceneId=p.scenes[2].id,startBar=8,bars=8},{sceneId=p.scenes[3].id,startBar=16,bars=16},{sceneId=p.scenes[4].id,startBar=32,bars=8},{sceneId=p.scenes[2].id,startBar=40,bars=8},{sceneId=p.scenes[3].id,startBar=48,bars=16}}
 p.markers={{bar=0,name="Intro",type="intro"},{bar=8,name="Build",type="build"},{bar=15.75,name="Pre-drop",type="predrop"},{bar=16,name="Drop",type="drop"},{bar=32,name="Breakdown",type="breakdown"},{bar=40,name="Final Build",type="build"},{bar=48,name="Final Drop",type="drop"},{bar=63,name="Outro",type="outro"}}
end

-- Older template sections did not carry IDs.  Without unique identities the
-- Arrange actions matched the first nil-ID section, regardless of selection.
-- Keep existing valid IDs stable so saved show/scene references remain intact.
function M.ensureArrangementIds(p)
 if type(p)~="table" or type(p.arrangement)~="table" then return 0 end
 local seen={};local changed=0
 for _,a in ipairs(p.arrangement)do
  if type(a)=="table"then
   local key=a.id
   if type(key)~="string" or key=="" or seen[key]then
    repeat key=newId("arr") until not seen[key]
    a.id=key;changed=changed+1
   end
   seen[key]=true
  end
 end
 return changed
end

function M.newProject(opts)
 opts=opts or {};local tn=opts.template or "Empty Project";local t=M.TEMPLATES[tn] or M.TEMPLATES["Empty Project"]
 local id,idError=M._freshProjectId();if not id then return nil,idError end
 local p={formatVersion=M.FORMAT_VERSION,id=id,title=tostring(opts.title or "NEW RAVE"),created=now(),modified=now(),bpm=clamp(opts.bpm or t.bpm or 128,40,260),key=opts.key or t.key or "C",scale=opts.scale or t.scale or "Natural Minor",meter=opts.meter or "4/4",template=tn,genre=t.genre or tn,mode="advanced",tracks={},buses={MASTER={volume=.9}},scenes={},arrangement={},trackRegions={},trackGroups={},compRecipes={},audioClips={},takes={},takeSettings={PADS="OVERDUB",SYNTH="OVERDUB"},recordSettings={target="AUTO",countInBars=1,preRollBars=0,punchEnabled=false,punchInBar=0,punchOutBar=4,loopTakes=true,retrospective=true},automationSettings={mode="TOUCH",thinMs=80,touchReturnMs=250},effectMacros={},effectRacks={},markers={},tempoAutomation={},meterAutomation={},modulators={},musicalTools={enabled=true,chain={{type="CHORDS",enabled=false},{type="ARP",enabled=false},{type="RHYTHM",enabled=false},{type="HUMANIZE",enabled=false},{type="VARIATION",enabled=false}}},lightshow=normalizeLightshow({preset="Festival",palette="Rainbow",customPalette={.86,.48},cues={},generated=false}),master={eq={low=0,mid=0,high=0},compressor={threshold=-8,ratio=2,attack=.02,release=.18,makeup=0},limiter={ceiling=.92},gain=1,preset="BALANCED",target="STREAMING",referenceSample=nil,referenceAnalysis=nil},favorites=false,playlists={},metronome={enabled=true,countIn=true,volume=.72},loop={enabled=false,startBar=0,endBar=4},projectSettings={quantize="1/16",snap=true,scaleLock=false,foldToScale=false,fillMode=false,swing=0,humanize=0,confirmDelete=true,projectSyncedPreview=true,previewKeyMatch=false,arrangeRipple=false,arrangeNudge=1},dirty=true,undo={},redo={},recoveryVersion=0}
 seedTemplate(p,tn);M.ensureArrangementIds(p);return p
end
-- Pass1173. Freeze moves patterns out of tr.patterns, but scenes, regions
-- and takes still own the same IDs. Validate the editable source using
-- the existing validation path. A portable project also needs a playable
-- source rather than a render path that exists only on the donor device.
-- The shallow view is read-only. The package gets a detached deep copy.
function M._editableProjectView(p)
 local view
 for i,tr in ipairs(p.tracks)do
  if type(tr)=="table" and tr.frozen and tr.freezeSource~=nil then
   local src=tr.freezeSource
   if type(src)~="table" or type(src.patterns)~="table" or type(tr.patterns)~="table" then
    return nil,"Malformed track freeze"
   end
   if next(tr.patterns) then return nil,"Track contains both frozen and live patterns. Unfreeze before saving." end
   if not view then
    view={}
    for k,v in pairs(p)do view[k]=v end
    view.tracks={}
    for j,t in ipairs(p.tracks)do view.tracks[j]=t end
    view.render=nil
   end
   local t={}
   for k,v in pairs(tr)do t[k]=v end
   t.patterns=src.patterns
   t.synth=src.synth
   t.effects=src.effects or {}
   t.automation=src.automation or {}
   t.sends=src.sends or t.sends
   t.frozen=false
   t.freezeSource=nil
   t.freezeCache=nil
   view.tracks[i]=t
  end
 end
 return view or p
end
function M.validate(p)
 local function finite(v)local n=tonumber(v);return n~=nil and n==n and n~=math.huge and n~=-math.huge end
 local function arr(v,name)if type(v)~="table"then return nil,(name or"value").." is not a table"end;return true end
 if type(p)~="table" then return nil,"Project is not a table" end
 local projectVersion=tonumber(p.formatVersion)
 if not projectVersion or projectVersion%1~=0 or projectVersion<1 or projectVersion>M.FORMAT_VERSION then return nil,"Unsupported project version" end
 if not validProjectId(p.id) then return nil,"Invalid project id" end
 if type(p.title)~="string" or p.title=="" or #p.title>96 then return nil,"Invalid song name" end
 if not finite(p.bpm) then return nil,"Invalid BPM" end;p.bpm=clamp(p.bpm,40,260)
 if not M.SCALES[p.scale] then return nil,"Invalid scale" end
 if NOTE_INDEX[tostring(p.key or"")]==nil then return nil,"Invalid key" end
 if p.meter~="4/4" and p.meter~="3/4" and p.meter~="6/8" then return nil,"Invalid meter" end
 local ok,e=arr(p.tracks,"Tracks");if not ok then return nil,e end
 p,e=M._editableProjectView(p);if not p then return nil,e end
 ok,e=arr(p.scenes,"Scenes");if not ok then return nil,e end
 ok,e=arr(p.arrangement,"Arrangement");if not ok then return nil,e end
 if p.trackRegions~=nil then ok,e=arr(p.trackRegions,"Track regions");if not ok then return nil,e end end
 if p.trackGroups~=nil then ok,e=arr(p.trackGroups,"Track groups");if not ok then return nil,e end end
 if p.compRecipes~=nil then ok,e=arr(p.compRecipes,"Comp recipes");if not ok then return nil,e end end
 if p.audioClips~=nil then ok,e=arr(p.audioClips,"Audio clips");if not ok then return nil,e end end
 if p.takes~=nil then ok,e=arr(p.takes,"Takes");if not ok then return nil,e end end
 ok,e=arr(p.lightshow,"Lightshow");if not ok then return nil,e end
 if type(p.lightshow.cues)~="table"then return nil,"Malformed lightshow cues"end
 for _,cue in ipairs(p.lightshow.cues)do
  local ok,why=M.LightCurve.validate(cue.intensityKeys)
  if not ok then return nil,'Invalid Light FX intensity curve: '..tostring(why) end
  local motionOK,motionWhy=M.FixtureMotion.validate(cue.fixtureMotionKeys)
  if not motionOK then return nil,'Invalid Light FX fixture motion: '..tostring(motionWhy) end
  if cue.fixtureMotionKeys and (not(cue.fixtureId or cue.fixtureGroupId or cue.orphanedFixtureId) or cue.anchorMode~='WORLD_FIXED')then
   return nil,'Animated fixture cue requires a world-fixed patch' end
 end
 if p.lightshow.fixtures~=nil then
  if type(p.lightshow.fixtures)~="table"or #p.lightshow.fixtures>64 then return nil,"Malformed Light FX fixture rig"end
  local fs={}
  for _,f in ipairs(p.lightshow.fixtures)do
   if type(f)~="table"or type(f.id)~="string"or #f.id<1 or #f.id>96 or fs[f.id]then return nil,"Invalid or duplicate fixture ID"end
   fs[f.id]=true
   if type(f.name)~="string"or#f.name<1 or#f.name>48 or type(f.role)~="string"or#f.role>32 then return nil,"Invalid fixture name/role"end
   if f.anchorMode~="WORLD_FIXED"then return nil,"Fixture must be world-fixed"end
   if type(f.mapId)~="string"or #f.mapId>96 or not f.mapId:match("^[%w_%-]+$")then return nil,"Invalid fixture map ID"end
   for _,axis in ipairs{"x","y","z","targetX","targetY","targetZ","beamAngle","range"}do
    if not finite(f[axis])then return nil,"Invalid fixture "..axis end
   end
   for _,axis in ipairs{"x","y","z","targetX","targetY","targetZ"}do if math.abs(f[axis])>8192 then return nil,"Fixture coordinates out of bounds"end end
   if f.beamAngle<1 or f.beamAngle>80 or f.range<1 or f.range>512 then return nil,"Fixture beam settings out of bounds"end
   if type(f.enabled)~="boolean"then return nil,"Invalid fixture enabled state"end
  end
  for _,c in ipairs(p.lightshow.cues)do
   if c.fixtureId~=nil and not fs[c.fixtureId]then return nil,"Cue references missing fixture"end
   if c.muted~=nil and type(c.muted)~="boolean"then return nil,"Invalid cue mute state"end
   if c.orphanedFixtureId and (type(c.orphanedFixtureId)~="string" or not c.muted or c.fixtureId~=nil)then return nil,"Invalid quarantined fixture cue"end
  end
 end
 local ids={};local function id(v,label)if type(v)~="string"or v==""then return nil,"Missing "..label.." id"end;if ids[v]then return nil,"Duplicate project id: "..v end;ids[v]=true;return true end
 for _,tr in ipairs(p.tracks)do
  if type(tr)~="table"then return nil,"Malformed track"end;ok,e=id(tr.id,"track");if not ok then return nil,e end
  if tr.type~="sample"and tr.type~="synth"then return nil,"Invalid track type"end
  if type(tr.patterns)~="table"then return nil,"Malformed track patterns"end
  if tr.volume~=nil and not finite(tr.volume)then return nil,"Invalid track volume"end;if tr.pan~=nil and not finite(tr.pan)then return nil,"Invalid track pan"end
  if tr.effects~=nil and type(tr.effects)~="table"then return nil,"Malformed track effects"end;if tr.automation~=nil and type(tr.automation)~="table"then return nil,"Malformed track automation"end
  if tr.multisampler~=nil then
   if type(tr.multisampler)~="table"or type(tr.multisampler.zones)~="table"or#tr.multisampler.zones>128 then return nil,"Malformed multisampler"end
   for zi,z in ipairs(tr.multisampler.zones)do if type(z)~="table"then return nil,"Malformed multisampler zone"end;ok,e=id(z.id,"multisampler zone");if not ok then return nil,e end;if type(z.sample)~="string"or z.sample==""then return nil,"Multisampler zone has no sample"end;if z.sample:sub(1,#"mod_cache/rave_fx/")=="mod_cache/rave_fx/"and not validWritableSamplePath(z.sample)then return nil,"Invalid multisampler sample path"end;for _,f in ipairs{"rootKey","keyLow","keyHigh","velLow","velHigh","roundRobinIndex","gain","tune"}do if z[f]~=nil and not finite(z[f])then return nil,"Invalid multisampler zone "..f end end;if(z.keyLow or 0)<0 or(z.keyHigh or 127)>127 or(z.keyLow or 0)>(z.keyHigh or 127)then return nil,"Invalid multisampler key range"end;if(z.velLow or 0)<0 or(z.velHigh or 1)>1 or(z.velLow or 0)>(z.velHigh or 1)then return nil,"Invalid multisampler velocity range"end;if type(z.sampler)~="table"then return nil,"Malformed multisampler sampler"end end
  end
  if projectVersion>=8 then for _,fx in ipairs(tr.effects or{})do if type(fx)~="table"or type(fx.type)~="string"or fx.type==""then return nil,"Malformed track effect"end;ok,e=id(fx.id,"effect");if not ok then return nil,e end;if fx.enabled~=nil and type(fx.enabled)~="boolean"then return nil,"Invalid effect enabled state"end end end
  for _,pat in ipairs(tr.patterns)do
   if type(pat)~="table"then return nil,"Malformed pattern"end;ok,e=id(pat.id,"pattern");if not ok then return nil,e end
   if not finite(pat.steps)or tonumber(pat.steps)<1 or tonumber(pat.steps)>256 then return nil,"Malformed pattern"end
   if type(pat.lanes)~="table"or type(pat.notes)~="table"then return nil,"Malformed pattern content"end
   for _,lane in ipairs(pat.lanes)do
    if type(lane)~="table"then return nil,"Malformed lane"end;ok,e=id(lane.id,"lane");if not ok then return nil,e end
    if lane.sample~=nil and type(lane.sample)~="string"then return nil,"Invalid lane sample"end
    if type(lane.sample)=="string" and lane.sample:sub(1,#"mod_cache/rave_fx/")=="mod_cache/rave_fx/" and not validWritableSamplePath(lane.sample) then return nil,"Invalid user sample path"end
    if lane.mute~=nil and type(lane.mute)~="boolean"then return nil,"Invalid lane mute state"end;if lane.solo~=nil and type(lane.solo)~="boolean"then return nil,"Invalid lane solo state"end
    if lane.length~=nil and(not finite(lane.length)or tonumber(lane.length)<1 or tonumber(lane.length)>256)then return nil,"Invalid lane length"end
    if type(lane.steps)~="table"then return nil,"Malformed lane steps"end
    for k,st in pairs(lane.steps)do if type(k)~="number"or k<1 or k>256 or type(st)~="table"then return nil,"Malformed step"end;for _,f in ipairs{"velocity","probability","pitch","nudge","retrigger","roll","length"}do if st[f]~=nil and not finite(st[f])then return nil,"Invalid step "..f end end;if st.condition~=nil and not STEP_CONDITION_SET[tostring(st.condition):upper()]then return nil,"Invalid step condition"end;if st.locks~=nil then if type(st.locks)~="table"then return nil,"Invalid step locks"end;for lk,lv in pairs(st.locks)do if type(lk)~="string"or not finite(lv)then return nil,"Invalid step lock"end end end end
   end
   for _,n in ipairs(pat.notes)do
    if type(n)~="table"then return nil,"Malformed note"end;ok,e=id(n.id,"note");if not ok then return nil,e end
    if not finite(n.start)or tonumber(n.start)<0 or not finite(n.length)or tonumber(n.length)<=0 or not finite(n.pitch)or not finite(n.velocity)then return nil,"Invalid note"end;if n.expression~=nil then if type(n.expression)~="table"then return nil,"Invalid note expression"end;for _,f in ipairs{"pitch","pressure","timbre","pitchEnd","pressureEnd","timbreEnd","release"}do if n.expression[f]~=nil and not finite(n.expression[f])then return nil,"Invalid note expression"end end;local cv=tostring(n.expression.curve or"LINEAR"):upper();if cv~="LINEAR"and cv~="EASE_IN"and cv~="EASE_OUT"and cv~="S_CURVE"then return nil,"Invalid note expression curve"end end
   end
  end
 end
 local trackIds,patternTargets={},{};for _,tr in ipairs(p.tracks)do trackIds[tr.id]=true;patternTargets[tr.id]=patternTargets[tr.id]or{};for _,pat in ipairs(tr.patterns or{})do patternTargets[tr.id][pat.id]=true end end
 local groupIds={};for _,g in ipairs(p.trackGroups or{})do if type(g)~="table"then return nil,"Malformed track group"end;ok,e=id(g.id,"track group");if not ok then return nil,e end;groupIds[g.id]=true;if type(g.name)~="string"or g.name==""or#g.name>48 then return nil,"Invalid track group name"end;if type(g.bus)~="string"or g.bus==""then return nil,"Invalid track group bus"end;if g.collapsed~=nil and type(g.collapsed)~="boolean"then return nil,"Invalid track group collapsed state"end end
 for _,tr in ipairs(p.tracks)do
  if tr.sends and tr.sends.auxAmount~=nil then
   local v=tr.sends.auxAmount
   if type(v)~="number" or v~=v or v<0 or v>1 or type(tr.sends.auxBus)~="string" or not(p.buses and p.buses[tr.sends.auxBus]) then return nil,"Invalid parallel return send" end
  end
  if tr.groupId~=nil and not groupIds[tr.groupId]then return nil,"Track references missing group"end;for _,fx in ipairs(tr.effects or{})do if tostring(fx.type or""):lower()=="sidechain"and fx.sourceTrackId~=nil and not trackIds[fx.sourceTrackId]then return nil,"Sidechain references missing source track"end end end
 for _,b in pairs(p.buses or{})do if type(b)=="table"then for _,fx in ipairs(b.effects or{})do if tostring(fx.type or""):lower()=="sidechain"and fx.sourceTrackId~=nil and not trackIds[fx.sourceTrackId]then return nil,"Bus sidechain references missing source track"end end end end
 local regionIds={};for _,r in ipairs(p.trackRegions or{})do if type(r)~="table"then return nil,"Malformed track region"end;ok,e=id(r.id,"track region");if not ok then return nil,e end;regionIds[r.id]=true;if not trackIds[r.trackId]then return nil,"Track region references missing track"end;if not(type(r.patternId)=="string"and patternTargets[r.trackId]and patternTargets[r.trackId][r.patternId])then return nil,"Track region references missing pattern"end;if not finite(r.startBar)or tonumber(r.startBar)<0 or not finite(r.bars)or tonumber(r.bars)<=0 then return nil,"Invalid track region timing"end;for _,f in ipairs{"sourceOffsetBeats","gain","fadeInBars","fadeOutBars","fadeInElapsedBars","fadeOutRemainingBars"}do if r[f]~=nil and not finite(r[f])then return nil,"Invalid track region "..f end end;if(r.sourceOffsetBeats or 0)<0 or(r.gain or 1)<0 or(r.gain or 1)>2 or(r.fadeInBars or 0)<0 or(r.fadeOutBars or 0)<0 or(r.fadeInElapsedBars or 0)<0 or(r.fadeOutRemainingBars or 0)<0 or(r.fadeInElapsedBars or 0)>131072 or(r.fadeOutRemainingBars or 0)>131072 then return nil,"Invalid track region mix"end;if r.loop~=nil and type(r.loop)~="boolean"then return nil,"Invalid track region loop state"end;if r.muted~=nil and type(r.muted)~="boolean"then return nil,"Invalid track region mute state"end end
 if p.compRecipes~=nil then
  local takeIds={};for _,q in ipairs(p.takes or{})do if type(q)=="table"and type(q.id)=="string"then takeIds[q.id]=q end end
  for _,cr in ipairs(p.compRecipes)do if type(cr)~="table"then return nil,"Malformed comp recipe"end;ok,e=id(cr.id,"comp recipe");if not ok then return nil,e end;if type(cr.name)~="string"or cr.name==""or#cr.name>64 then return nil,"Invalid comp recipe name"end;if not(trackIds[cr.trackId]and patternTargets[cr.trackId]and patternTargets[cr.trackId][cr.patternId])then return nil,"Comp recipe references missing pattern"end;if type(cr.baseline)~="table"or type(cr.baseline.lanes)~="table"or type(cr.baseline.notes)~="table"then return nil,"Malformed comp baseline"end;if type(cr.ranges)~="table"then return nil,"Malformed comp ranges"end;for _,rr in ipairs(cr.ranges)do local tq=takeIds[rr.takeId];if type(rr)~="table"or not tq or tq.trackId~=cr.trackId or tq.patternId~=cr.patternId or not finite(rr.fromBeat)or not finite(rr.toBeat)or tonumber(rr.fromBeat)<0 or tonumber(rr.toBeat)<=tonumber(rr.fromBeat)then return nil,"Invalid comp range"end end end
 end
 if p.takeSettings~=nil then
  if type(p.takeSettings)~="table"then return nil,"Malformed take settings"end
  for _,kind in ipairs{"PADS","SYNTH"}do local mode=p.takeSettings[kind];if mode~=nil and mode~="OVERDUB"and mode~="NEW TAKE"then return nil,"Invalid take recording mode"end end
 end
 if p.takes~=nil then
  if #p.takes>M.TAKE_LIMIT then return nil,"Too many saved takes"end
  local takeIds={}
  for _,q in ipairs(p.takes)do
   if type(q)~="table"or type(q.id)~="string"or q.id==""or takeIds[q.id]then return nil,"Malformed take"end;takeIds[q.id]=true
   if type(q.name)~="string"or q.name==""or#q.name>64 then return nil,"Invalid take name"end
   if q.kind~="PADS"and q.kind~="SYNTH"then return nil,"Invalid take kind"end
   if type(q.trackId)~="string"or type(q.patternId)~="string"or not(patternTargets[q.trackId]and patternTargets[q.trackId][q.patternId])then return nil,"Take references missing pattern"end
   if type(q.state)~="table"or not finite(q.state.steps)or tonumber(q.state.steps)<1 or tonumber(q.state.steps)>256 or type(q.state.lanes)~="table"or type(q.state.notes)~="table"then return nil,"Malformed take state"end
   if #q.state.lanes>64 or#q.state.notes>4096 then return nil,"Take state is too large"end
   for _,lane in ipairs(q.state.lanes)do
    if type(lane)~="table"or type(lane.id)~="string"or type(lane.steps)~="table"then return nil,"Malformed take lane"end
    if lane.sample~=nil and type(lane.sample)~="string" then return nil,"Invalid take sample" end
    if lane.sample and lane.sample:sub(1,#"mod_cache/rave_fx/")=="mod_cache/rave_fx/" and not validWritableSamplePath(lane.sample) then return nil,"Invalid take sample path" end
    if lane.length~=nil and(not finite(lane.length)or tonumber(lane.length)<1 or tonumber(lane.length)>256)then return nil,"Invalid take lane length"end
    for k,st in pairs(lane.steps)do if type(k)~="number"or k<1 or k>256 or type(st)~="table"then return nil,"Malformed take step"end;for _,f in ipairs{"velocity","probability","pitch","nudge","retrigger","roll","length"}do if st[f]~=nil and not finite(st[f])then return nil,"Invalid take step"end end;if st.condition~=nil and not STEP_CONDITION_SET[tostring(st.condition):upper()]then return nil,"Invalid take condition"end;if st.locks~=nil then if type(st.locks)~="table"then return nil,"Invalid take step locks"end;for lk,lv in pairs(st.locks)do if type(lk)~="string"or not finite(lv)then return nil,"Invalid take step lock"end end end end
   end
   for _,n in ipairs(q.state.notes)do if type(n)~="table"or type(n.id)~="string"or n.id==""or not finite(n.start)or tonumber(n.start)<0 or not finite(n.length)or tonumber(n.length)<=0 or not finite(n.pitch)or not finite(n.velocity)then return nil,"Malformed take note"end end
  end
 end
 for _,c in ipairs(p.audioClips or{})do
  if type(c)~="table"then return nil,"Malformed audio clip"end;ok,e=id(c.id,"audio clip");if not ok then return nil,e end
  if type(c.trackId)~="string"or not trackIds[c.trackId]then return nil,"Audio clip references missing track"end
  if type(c.sample)~="string"or c.sample==""then return nil,"Audio clip has no source"end
  if c.sample:sub(1,#"mod_cache/rave_fx/")=="mod_cache/rave_fx/"and not validWritableSamplePath(c.sample)then return nil,"Invalid audio clip user sample path"end
  if not finite(c.startBar)or tonumber(c.startBar)<0 or not finite(c.bars)or tonumber(c.bars)<=0 then return nil,"Invalid audio clip timeline"end
  for _,f in ipairs{"gain","pitch","tune","start","finish","fadeIn","fadeOut"}do if c[f]~=nil and not finite(c[f])then return nil,"Invalid audio clip "..f end end
  local st,fn=tonumber(c.start)or 0,tonumber(c.finish)or 1;if st<0 or st>=1 or fn<=st or fn>1 then return nil,"Invalid audio clip trim"end
  if (c.fadeIn~=nil and tonumber(c.fadeIn)<0)or(c.fadeOut~=nil and tonumber(c.fadeOut)<0)then return nil,"Invalid audio clip fade"end
  if c.reverse~=nil and type(c.reverse)~="boolean"then return nil,"Invalid audio clip reverse state"end;if c.loop~=nil and type(c.loop)~="boolean"then return nil,"Invalid audio clip loop state"end;if c.muted~=nil and type(c.muted)~="boolean"then return nil,"Invalid audio clip mute state"end;if c.normalize~=nil and type(c.normalize)~="boolean"then return nil,"Invalid audio clip normalize state"end
  if c.tempoSync~=nil and type(c.tempoSync)~="boolean"then return nil,"Invalid audio clip tempo-sync state"end
  if c.sourceBpm~=nil and(not finite(c.sourceBpm)or tonumber(c.sourceBpm)<30 or tonumber(c.sourceBpm)>300)then return nil,"Invalid audio clip source BPM"end
  if c.warpEnabled~=nil and type(c.warpEnabled)~="boolean"then return nil,"Invalid audio clip warp state"end;local wm=tostring(c.warpMode or"AUTO"):upper();if not({AUTO=true,BEATS=true,TONES=true,TEXTURE=true})[wm]then return nil,"Invalid audio clip warp mode"end;if c.warpMarkers~=nil then if type(c.warpMarkers)~="table"or#c.warpMarkers>M.WARP_MAX_MARKERS then return nil,"Malformed audio warp markers"end;local ps,pt=-1,-1;for _,m in ipairs(c.warpMarkers)do if type(m)~="table"or not finite(m.source)or not finite(m.target)then return nil,"Invalid audio warp marker"end;local a,b=tonumber(m.source),tonumber(m.target);if a<=0 or a>=1 or b<=0 or b>=1 or a<=ps or b<=pt then return nil,"Audio warp markers must be ordered inside the clip"end;ps,pt=a,b end end
 end
 local sceneIds={};for _,sc in ipairs(p.scenes)do if type(sc)~="table"then return nil,"Malformed scene"end;ok,e=id(sc.id,"scene");if not ok then return nil,e end;sceneIds[sc.id]=true;if sc.bars~=nil and(not finite(sc.bars)or tonumber(sc.bars)<=0)then return nil,"Invalid scene length"end;if type(sc.patterns)~="table"then return nil,"Malformed scene pattern map"end;for tid,pid in pairs(sc.patterns)do if not(trackIds[tid]and type(pid)=="string"and patternTargets[tid]and patternTargets[tid][pid])then return nil,"Scene references missing track pattern"end end;if sc.clipSettings~=nil then if type(sc.clipSettings)~="table"then return nil,"Malformed clip settings"end;for tid,cfg in pairs(sc.clipSettings)do if not trackIds[tid]or type(cfg)~="table"then return nil,"Clip settings reference missing track"end;local q=tostring(cfg.launchQuantize or"PROJECT"):upper();if q~="PROJECT"and q~="IMMEDIATE"and q~="BEAT"and q~="BAR"and q~="2 BARS"then return nil,"Invalid clip launch quantize"end;local f=tostring(cfg.followAction or"NONE"):upper();if f~="NONE"and f~="NEXT"and f~="PREVIOUS"and f~="FIRST"and f~="RANDOM"and f~="STOP"and f~="RESTART"then return nil,"Invalid clip follow action"end;if cfg.followRepeats~=nil and(not finite(cfg.followRepeats)or tonumber(cfg.followRepeats)<1 or tonumber(cfg.followRepeats)>16)then return nil,"Invalid clip follow repeats"end end end end
 for _,sc in ipairs(p.scenes)do
  if sc.followDestination~=nil and not sceneIds[sc.followDestination] then return nil,"Missing named scene destination" end
  if sc.transitions~=nil then
   if type(sc.transitions)~="table"then return nil,"Invalid scene transition rules" end
   for to,rule in pairs(sc.transitions)do
    if not sceneIds[to] or to==sc.id or type(rule)~="table" then return nil,"Invalid scene transition destination" end
    if rule.bridgeId and (not sceneIds[rule.bridgeId] or rule.bridgeId==to or rule.bridgeId==sc.id) then return nil,"Invalid scene bridge" end
    if rule.light and not ({laser_burst=true,strobe=true,blackout=true,fog_hit=true})[rule.light] then return nil,"Invalid scene light pickup" end
   end
  end
 end
 for _,a in ipairs(p.arrangement)do if type(a)~="table"or type(a.sceneId)~="string"then return nil,"Malformed arrangement section"end;if not sceneIds[a.sceneId]then return nil,"Arrangement references missing scene"end;if not finite(a.startBar)or tonumber(a.startBar)<0 or not finite(a.bars)or tonumber(a.bars)<=0 then return nil,"Invalid arrangement section"end;if a.sourceLoopBars~=nil and (type(a.sourceLoopBars)~="number"or not finite(a.sourceLoopBars)or a.sourceLoopBars<.25)then return nil,"Invalid captured scene length"end;if a.sourceOffsetBeats~=nil and (type(a.sourceOffsetBeats)~="number"or not finite(a.sourceOffsetBeats)or a.sourceOffsetBeats<0)then return nil,"Invalid section source offset"end;if a.gridSourceEndBeats~=nil and(type(a.gridSourceEndBeats)~="number"or not finite(a.gridSourceEndBeats)or a.gridSourceEndBeats<0)then return nil,"Invalid split pattern boundary"end;if a.gridSeedSectionId~=nil and(type(a.gridSeedSectionId)~="string"or#a.gridSeedSectionId>128)then return nil,"Invalid split pattern seed"end;if a.muted~=nil and type(a.muted)~="boolean"then return nil,"Invalid arrangement section mute state"end;if a.patternOverrides~=nil then if type(a.patternOverrides)~="table"then return nil,"Malformed section clip overrides"end;for tid,pid in pairs(a.patternOverrides)do if not trackIds[tid]then return nil,"Section clip override references missing track"end;if pid~=false and not(type(pid)=="string"and patternTargets[tid]and patternTargets[tid][pid])then return nil,"Section clip override references missing pattern"end end end end
 if p.tempoAutomation~=nil then if type(p.tempoAutomation)~="table"then return nil,"Malformed tempo automation"end;for _,q in ipairs(p.tempoAutomation)do if type(q)~="table"or not finite(q.bar)or tonumber(q.bar)<0 or not finite(q.bpm)or tonumber(q.bpm)<40 or tonumber(q.bpm)>260 then return nil,"Invalid tempo automation point"end end end
 if p.markers~=nil then if type(p.markers)~="table"then return nil,"Malformed markers"end;for _,m in ipairs(p.markers)do if type(m)~="table"or not finite(m.bar)or tonumber(m.bar)<0 then return nil,"Invalid marker"end end end
 for _,c in ipairs(p.lightshow.cues)do if type(c)~="table"or type(c.type)~="string"or not finite(c.bar)or tonumber(c.bar)<0 or not finite(c.duration)or tonumber(c.duration)<=0 or not finite(c.amount)then return nil,"Invalid lightshow cue"end;if tonumber(p.formatVersion or 0)>=4 and(type(c.id)~="string"or c.id==""or type(c.lane)~="string"or c.lane=="")then return nil,"Invalid World Tour lightshow cue identity"end end
 local referenceOK,referenceError=M.LightAuthor.validate(p);if not referenceOK then return nil,referenceError end
 if p.buses~=nil and type(p.buses)~="table"then return nil,"Malformed buses"end
 if projectVersion>=8 then
  for name,b in pairs(p.buses or{})do if type(name)~="string"or type(b)~="table"then return nil,"Malformed bus"end;if b.effects~=nil and type(b.effects)~="table"then return nil,"Malformed bus effects"end;for _,fx in ipairs(b.effects or{})do if type(fx)~="table"or type(fx.type)~="string"or fx.type==""then return nil,"Malformed bus effect"end;ok,e=id(fx.id,"effect");if not ok then return nil,e end;if fx.enabled~=nil and type(fx.enabled)~="boolean"then return nil,"Invalid effect enabled state"end end end
  if p.effectMacros~=nil then
   if type(p.effectMacros)~="table"or#p.effectMacros>8 then return nil,"Malformed effect macro library"end
   local mids={};for _,m in ipairs(p.effectMacros)do
    if type(m)~="table"or type(m.id)~="string"or m.id==""or mids[m.id]then return nil,"Malformed effect macro"end;mids[m.id]=true
    if type(m.name)~="string"or m.name==""or#m.name>48 or not finite(m.value)then return nil,"Invalid effect macro"end
    if type(m.mappings)~="table"or#m.mappings>12 then return nil,"Malformed effect macro mappings"end
    for _,q in ipairs(m.mappings)do if type(q)~="table"or(q.kind~="effect"and q.kind~="control")or(q.targetType~="track"and q.targetType~="bus")or type(q.targetId)~="string"or q.targetId==""or type(q.param)~="string"or q.param==""or not finite(q.min)or not finite(q.max)then return nil,"Malformed effect macro mapping"end;if q.kind=="effect"and(type(q.effectId)~="string"or q.effectId=="")then return nil,"Malformed effect macro effect mapping"end end
   end
  end
 end
 if projectVersion>=14 then
  if p.effectRacks~=nil then
   if type(p.effectRacks)~="table"or#p.effectRacks>16 then return nil,"Malformed effect rack library"end
   local rids={};for _,r in ipairs(p.effectRacks)do
    if type(r)~="table"or type(r.id)~="string"or r.id==""or rids[r.id]then return nil,"Malformed effect rack"end;rids[r.id]=true
    if type(r.name)~="string"or r.name==""or#r.name>48 or type(r.effects)~="table"or#r.effects>16 then return nil,"Invalid effect rack"end
    for _,fx in ipairs(r.effects)do if type(fx)~="table"or type(fx.type)~="string"or fx.type==""then return nil,"Malformed effect rack effect"end;if fx.enabled~=nil and type(fx.enabled)~="boolean"then return nil,"Invalid effect rack bypass state"end end
   end
  end
 end
 if p.master~=nil and type(p.master)~="table"then return nil,"Malformed master settings"end
 if p.projectSettings~=nil and type(p.projectSettings)~="table"then return nil,"Malformed project settings"end
 if p.grooveTemplates~=nil then
  if type(p.grooveTemplates)~="table"or#p.grooveTemplates>8 then return nil,"Malformed groove library"end
  local seenGroove={};for _,q in ipairs(p.grooveTemplates)do if type(q)~="table"or type(q.id)~="string"or q.id==""or seenGroove[q.id]or type(q.name)~="string"or q.name==""then return nil,"Malformed groove template"end;seenGroove[q.id]=true;for _,f in ipairs{"swing","groove","timingHumanize","velocityHumanize"}do if q[f]~=nil and not finite(q[f])then return nil,"Invalid groove template"end end end
 end
 if p.mixSnapshots~=nil then
  if type(p.mixSnapshots)~="table"or#p.mixSnapshots>6 then return nil,"Malformed mix snapshots"end
  local seenMix={};for _,q in ipairs(p.mixSnapshots)do if type(q)~="table"or type(q.id)~="string"or q.id==""or seenMix[q.id]or type(q.name)~="string"or type(q.state)~="table"then return nil,"Malformed mix snapshot"end;seenMix[q.id]=true;if q.state.tracks~=nil and type(q.state.tracks)~="table"then return nil,"Malformed mix snapshot tracks"end;if q.state.buses~=nil and type(q.state.buses)~="table"then return nil,"Malformed mix snapshot buses"end end
 end
 if p.harmonyLane~=nil then
  if type(p.harmonyLane)~="table"or type(p.harmonyLane.slots)~="table"then return nil,"Malformed harmony lane"end
  for _,q in ipairs(p.harmonyLane.slots)do if type(q)~="table"or not finite(q.rootPitch)or not finite(q.bars)or tonumber(q.bars)<=0 then return nil,"Malformed harmony chord"end;local known=false;for _,t in ipairs(M.HARMONY_CHORD_TYPES)do if q.chordType==t then known=true;break end end;if not known then return nil,"Invalid harmony chord type"end end
 end
 if p.loop~=nil then
  if type(p.loop)~="table"then return nil,"Malformed loop settings"end
  if p.loop.enabled~=nil and type(p.loop.enabled)~="boolean"then return nil,"Invalid loop enabled state"end
  if p.loop.startBar~=nil and(not finite(p.loop.startBar)or tonumber(p.loop.startBar)<0)then return nil,"Invalid loop start"end
  if p.loop.endBar~=nil and(not finite(p.loop.endBar)or tonumber(p.loop.endBar)<0)then return nil,"Invalid loop end"end
 end
 if p.recordSettings~=nil then
  if type(p.recordSettings)~="table"then return nil,"Malformed record settings"end
  local rt=tostring(p.recordSettings.target or"AUTO"):upper();local allowed={AUTO=true,NOTES=true,PADS=true,PERFORMANCE=true,AUTOMATION=true,AUDIO=true}
  if not allowed[rt]then return nil,"Invalid record target"end
  for _,f in ipairs{"countInBars","preRollBars","punchInBar","punchOutBar"}do if p.recordSettings[f]~=nil and not finite(p.recordSettings[f])then return nil,"Invalid record setting "..f end end
 end
 if p.automationSettings~=nil then
  if type(p.automationSettings)~="table"then return nil,"Malformed automation settings"end
  local am=tostring(p.automationSettings.mode or"TOUCH"):upper();if am~="READ"and am~="TOUCH"and am~="LATCH"and am~="WRITE"then return nil,"Invalid automation mode"end
  for _,f in ipairs{"thinMs","touchReturnMs"}do if p.automationSettings[f]~=nil and(not finite(p.automationSettings[f])or tonumber(p.automationSettings[f])<0)then return nil,"Invalid automation setting "..f end end
 end
 if projectVersion>=9 then
  if type(p.meterAutomation)~="table"then return nil,"Malformed meter automation"end
  for _,q in ipairs(p.meterAutomation)do if type(q)~="table"or not finite(q.bar)or tonumber(q.bar)<0 or(q.meter~="4/4"and q.meter~="3/4"and q.meter~="6/8")then return nil,"Invalid meter automation"end end
  if type(p.modulators)~="table"or#p.modulators>16 then return nil,"Malformed modulators"end
  for _,q in ipairs(p.modulators)do if type(q)~="table"or type(q.id)~="string"or q.id==""or(q.targetType~="track"and q.targetType~="bus")or type(q.targetId)~="string"or q.targetId==""or type(q.param)~="string"or q.param==""then return nil,"Malformed modulator"end;if q.shape~="SINE"and q.shape~="TRIANGLE"and q.shape~="SQUARE"and q.shape~="SAW UP"and q.shape~="SAW DOWN"and q.shape~="RANDOM"then return nil,"Invalid modulator shape"end;for _,f in ipairs{"rate","depth","offset"}do if q[f]~=nil and not finite(q[f])then return nil,"Invalid modulator"end end end
  if type(p.musicalTools)~="table"or type(p.musicalTools.chain)~="table"then return nil,"Malformed musical tools"end
  for _,sc in ipairs(p.scenes or{})do if sc.tempo~=nil and(not finite(sc.tempo)or tonumber(sc.tempo)<40 or tonumber(sc.tempo)>260)then return nil,"Invalid scene tempo"end;if sc.meter~=nil and sc.meter~="PROJECT"and sc.meter~="4/4"and sc.meter~="3/4"and sc.meter~="6/8"then return nil,"Invalid scene meter"end end
 end
 return true
end
function M.migrate(p)
 -- Migration is one-way for *known older* projects. An unknown newer schema
 -- must never be rewritten as format 5, including via load/recovery paths.
 if type(p)~="table" then return nil,"Project is not a table" end
 local v=tonumber(p.formatVersion) or 0
 if v>M.FORMAT_VERSION or v%1~=0 then return nil,"Unsupported project version: "..tostring(p.formatVersion) end
 if v<1 then return nil,"unversioned project" end
 if v<2 then p.tempoAutomation=p.tempoAutomation or {};p.lightshow=p.lightshow or {preset="Festival",palette="Rainbow",cues={}};v=2 end
 if v<3 then for _,tr in ipairs(p.tracks or {}) do tr.sends=tr.sends or {reverb=0,delay=0};tr.automation=tr.automation or {} end;v=3 end
 if v<4 then p.lightshow=normalizeLightshow(p.lightshow or {preset="Festival",palette="Rainbow",cues={}});v=4 end
 if v<5 then p.projectSettings=p.projectSettings or {quantize="1/16",snap=true,scaleLock=false,foldToScale=false,fillMode=false,swing=0,humanize=0,confirmDelete=true};p.projectSettings.foldToScale=p.projectSettings.foldToScale==true;p.projectSettings.fillMode=p.projectSettings.fillMode==true;p.projectSettings.arrangeRipple=p.projectSettings.arrangeRipple==true;local an=tonumber(p.projectSettings.arrangeNudge)or 1;local best,bestd=1,math.huge;for _,q in ipairs({.25,.5,1,2,4})do local d=math.abs(q-an);if d<bestd then best,bestd=q,d end end;p.projectSettings.arrangeNudge=best;p.projectSettings.projectSyncedPreview=p.projectSettings.projectSyncedPreview~=false;p.projectSettings.previewKeyMatch=p.projectSettings.previewKeyMatch==true;p.meterAutomation=p.meterAutomation or{};p.modulators=p.modulators or{};p.musicalTools=p.musicalTools or{enabled=true,chain={{type="CHORDS",enabled=false},{type="ARP",enabled=false},{type="RHYTHM",enabled=false},{type="HUMANIZE",enabled=false},{type="VARIATION",enabled=false}}};p.master=p.master or{};p.master.target=p.master.target or"STREAMING";p.loop=p.loop or {enabled=false,startBar=0,endBar=4};p.metronome=p.metronome or {enabled=true,countIn=true};p.metronome.volume=p.metronome.volume or .72;v=5 end
 if v<6 then p.audioClips=p.audioClips or {};v=6 end
 if v<7 then p.takes=p.takes or{};p.takeSettings=p.takeSettings or{PADS="OVERDUB",SYNTH="OVERDUB"};v=7 end
 if v<8 then p.effectMacros=p.effectMacros or{};v=8 end
 if v<9 then p.meterAutomation=p.meterAutomation or{};p.modulators=p.modulators or{};p.musicalTools=p.musicalTools or{enabled=true,chain={{type="CHORDS",enabled=false},{type="ARP",enabled=false},{type="RHYTHM",enabled=false},{type="HUMANIZE",enabled=false},{type="VARIATION",enabled=false}}};p.master=p.master or{};p.master.target=p.master.target or"STREAMING";p.projectSettings=p.projectSettings or{};p.projectSettings.projectSyncedPreview=p.projectSettings.projectSyncedPreview~=false;p.projectSettings.previewKeyMatch=p.projectSettings.previewKeyMatch==true;v=9 end
 if v<10 then p.automationSettings=p.automationSettings or{mode="TOUCH",thinMs=80,touchReturnMs=250};v=10 end
 if v<11 then for _,a in ipairs(p.arrangement or{})do a.patternOverrides=a.patternOverrides or{}end;v=11 end
 if v<12 then p.trackRegions=p.trackRegions or{};p.trackGroups=p.trackGroups or{};p.compRecipes=p.compRecipes or{};v=12 end
 if v<13 then v=13 end
 if v<14 then p.effectRacks=p.effectRacks or{};v=14 end
 if v<15 then v=15 end
 p.trackRegions=p.trackRegions or{};p.trackGroups=p.trackGroups or{};p.compRecipes=p.compRecipes or{};for _,sc in ipairs(p.scenes or{})do sc.clipSettings=sc.clipSettings or{} end;p.audioClips=p.audioClips or{};for _,c in ipairs(p.audioClips)do c.muted=c.muted==true;c.tempoSync=c.tempoSync==true;c.pitchMode=({RESAMPLE=true,PRESERVE=true,SCALE=true})[tostring(c.pitchMode or"RESAMPLE"):upper()]and tostring(c.pitchMode or"RESAMPLE"):upper()or"RESAMPLE";c.pitchStrength=clamp(tonumber(c.pitchStrength)or 1,0,1);c.pitchSegments=c.pitchSegments or{};local ps={};for _,q in ipairs(c.pitchSegments)do if type(q)=="table"then local a=math.max(0,tonumber(q.start)or 0);local b=math.max(a+.01,tonumber(q.finish)or(a+.08));ps[#ps+1]={start=a,finish=b,sourcePitch=clamp(math.floor((tonumber(q.sourcePitch)or 60)+.5),0,127),targetPitch=clamp(math.floor((tonumber(q.targetPitch)or tonumber(q.sourcePitch)or 60)+.5),0,127),targetCents=clamp(tonumber(q.targetCents)or 0,-100,100),strength=clamp(tonumber(q.strength)or 1,0,1),transition=clamp(tonumber(q.transition)or .04,0,.25),enabled=q.enabled~=false,confidence=clamp(tonumber(q.confidence)or 1,0,1)}end end;table.sort(ps,function(a,b)return a.start<b.start end);while#ps>M.PITCH_MAX_SEGMENTS do table.remove(ps)end;c.pitchSegments=ps;c.warpEnabled=c.warpEnabled==true;c.warpMode=({AUTO=true,BEATS=true,TONES=true,TEXTURE=true})[tostring(c.warpMode or"AUTO"):upper()]and tostring(c.warpMode or"AUTO"):upper()or"AUTO";c.warpMarkers=c.warpMarkers or{};table.sort(c.warpMarkers,function(a,b)return(tonumber(a.target)or 0)<(tonumber(b.target)or 0)end);if c.sourceBpm~=nil then c.sourceBpm=clamp(c.sourceBpm,30,300)end end;p.takes=p.takes or{};p.effectMacros=p.effectMacros or{};p.effectRacks=p.effectRacks or{};p.takeSettings=p.takeSettings or{PADS="OVERDUB",SYNTH="OVERDUB"};p.takeSettings.PADS=(p.takeSettings.PADS=="NEW TAKE")and"NEW TAKE"or"OVERDUB";p.takeSettings.SYNTH=(p.takeSettings.SYNTH=="NEW TAKE")and"NEW TAKE"or"OVERDUB";p.recordSettings=p.recordSettings or{target="AUTO",countInBars=1,preRollBars=0,punchEnabled=false,punchInBar=0,punchOutBar=4,loopTakes=true,retrospective=true};p.recordSettings.target=({AUTO=true,NOTES=true,PADS=true,PERFORMANCE=true,AUTOMATION=true,AUDIO=true})[tostring(p.recordSettings.target or"AUTO"):upper()]and tostring(p.recordSettings.target or"AUTO"):upper()or"AUTO";p.recordSettings.countInBars=clamp(math.floor(tonumber(p.recordSettings.countInBars)or 1),0,4);p.recordSettings.preRollBars=clamp(math.floor(tonumber(p.recordSettings.preRollBars)or 0),0,8);p.recordSettings.punchEnabled=p.recordSettings.punchEnabled==true;p.recordSettings.punchInBar=math.max(0,tonumber(p.recordSettings.punchInBar)or 0);p.recordSettings.punchOutBar=math.max(p.recordSettings.punchInBar+.25,tonumber(p.recordSettings.punchOutBar)or(p.recordSettings.punchInBar+4));p.recordSettings.loopTakes=p.recordSettings.loopTakes~=false;p.recordSettings.retrospective=p.recordSettings.retrospective~=false;p.automationSettings=p.automationSettings or{mode="TOUCH",thinMs=80,touchReturnMs=250};local am=tostring(p.automationSettings.mode or"TOUCH"):upper();p.automationSettings.mode=({READ=true,TOUCH=true,LATCH=true,WRITE=true})[am]and am or"TOUCH";p.automationSettings.thinMs=clamp(math.floor(tonumber(p.automationSettings.thinMs)or 80),20,500);p.automationSettings.touchReturnMs=clamp(math.floor(tonumber(p.automationSettings.touchReturnMs)or 250),0,2000);local fxSeen={};for _,tr in ipairs(p.tracks or{})do tr.arm=tr.arm==true;tr.monitor=({AUTO=true,IN=true,OFF=true})[tostring(tr.monitor or"AUTO"):upper()]and tostring(tr.monitor or"AUTO"):upper()or"AUTO";tr.effects=tr.effects or{};if tr.multisampler~=nil then tr.multisampler=normalizeMultisampler(tr.multisampler)end;for _,fx in ipairs(tr.effects)do if type(fx.id)~="string"or fx.id==""or fxSeen[fx.id]then repeat fx.id=newId("fx")until not fxSeen[fx.id]end;fxSeen[fx.id]=true;if fx.enabled==nil then fx.enabled=true else fx.enabled=fx.enabled~=false end end end;for _,b in pairs(p.buses or{})do if type(b)=="table"then b.effects=b.effects or{};b.automation=b.automation or{};b.sends=b.sends or{reverb=0,delay=0};for _,fx in ipairs(b.effects)do if type(fx.id)~="string"or fx.id==""or fxSeen[fx.id]then repeat fx.id=newId("fx")until not fxSeen[fx.id]end;fxSeen[fx.id]=true;if fx.enabled==nil then fx.enabled=true else fx.enabled=fx.enabled~=false end end end end;p.projectSettings=p.projectSettings or {quantize="1/16",snap=true,scaleLock=false,foldToScale=false,fillMode=false,swing=0,humanize=0,confirmDelete=true};p.projectSettings.foldToScale=p.projectSettings.foldToScale==true;p.projectSettings.fillMode=p.projectSettings.fillMode==true;p.loop=p.loop or {enabled=false,startBar=0,endBar=4};p.metronome=p.metronome or {enabled=true,countIn=true,volume=.72};for _,tr in ipairs(p.tracks or{})do for _,pat in ipairs(tr.patterns or{})do for _,lane in ipairs(pat.lanes or{})do lane.mute=lane.mute==true;lane.solo=lane.solo==true end end end;p.lightshow=normalizeLightshow(p.lightshow);M.ensureArrangementIds(p);for _,a in ipairs(p.arrangement or{})do a.patternOverrides=a.patternOverrides or{};a.muted=a.muted==true end;for _,r in ipairs(p.trackRegions or{})do r.startBar=math.max(0,tonumber(r.startBar)or 0);r.bars=math.max(.25,tonumber(r.bars)or 1);r.sourceOffsetBeats=math.max(0,tonumber(r.sourceOffsetBeats)or 0);r.gain=clamp(tonumber(r.gain)or 1,0,2);r.fadeInElapsedBars=clamp(tonumber(r.fadeInElapsedBars)or 0,0,131072);r.fadeOutRemainingBars=clamp(tonumber(r.fadeOutRemainingBars)or 0,0,131072);r.fadeInBars=clamp(tonumber(r.fadeInBars)or 0,0,r.bars+r.fadeInElapsedBars+r.fadeOutRemainingBars);r.fadeOutBars=clamp(tonumber(r.fadeOutBars)or 0,0,r.bars+r.fadeInElapsedBars+r.fadeOutRemainingBars);r.loop=r.loop~=false;r.muted=r.muted==true end;for _,g in ipairs(p.trackGroups or{})do g.collapsed=g.collapsed==true end;p.formatVersion=M.FORMAT_VERSION;return p
end
-- Pass309: a damaged index is display metadata, never authority to form
-- arbitrary cache paths. Ignore invalid IDs before a lookup, and collapse
-- duplicate rows by most-recent modification without rewriting source bytes.
local function indexRows()
 local raw=cacheRead(M.INDEX_KEY);local out,byId={},{};if type(raw)~="string"then return out end
 for line in raw:gmatch("[^\r\n]+")do
  local id,title,modified,bpm,key,scale,template=line:match("^([^\t]+)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t(.*)$")
  local projectId=id and unesc(id)or nil
  if validProjectId(projectId)then
   -- Hide only confirmed deleted/absent projects; don't hide a surviving
   -- primary just because a failed delete left a stale tombstone.
   local absent=cacheRead(M.PROJECT_ROOT..projectId..".lua")==nil
   local deleted=cacheRead(M.PROJECT_ROOT..projectId..".deleted")~=nil
   if not(absent and deleted)then
    -- Pass318: index metadata drives sorting and labels, not source authority.
    -- Bound adversarial timestamps, tempo and labels for readable UI without
    -- modifying the original index or changing any project save.
    local time=tonumber(modified)
    if not time or time~=time or time==math.huge or time==-math.huge or time<0 or time>1e12 then time=0 end
    local tempo=tonumber(bpm)
    if not tempo or tempo~=tempo or tempo==math.huge or tempo==-math.huge then tempo=128 end
    tempo=clamp(tempo,40,260)
    local displayTitle=unesc(title):gsub("%c"," "):sub(1,96)
    if displayTitle==""then displayTitle="UNTITLED"end
    local prior=byId[projectId]
    if not prior or time>prior.modified then
     byId[projectId]={id=projectId,title=displayTitle,modified=time,bpm=tempo,key=unesc(key),scale=unesc(scale),template=unesc(template)}
    end
   end
  end
 end
 for _,row in pairs(byId)do out[#out+1]=row end
 table.sort(out,function(a,b)if a.modified==b.modified then return a.id<b.id end;return a.modified>b.modified end)
 return out
end
local function writeIndex(rows)
 local o={};for _,r in ipairs(rows)do o[#o+1]=table.concat({esc(r.id),esc(r.title),tostring(r.modified or 0),tostring(r.bpm or 128),esc(r.key),esc(r.scale),esc(r.template)},"\t")end
 local data=table.concat(o,"\n")..(#o>0 and "\n"or"")
 local previous=cacheRead(M.INDEX_KEY)
 local written,why=cacheWrite(M.INDEX_KEY,data)
 if written and cacheRead(M.INDEX_KEY)==data then return true end
 -- A backend may report success after storing corrupt bytes, or report failure
 -- after mutation. Restore the prior index where possible before returning.
 if cacheRead(M.INDEX_KEY)~=previous then
  if previous==nil then cacheDelete(M.INDEX_KEY)else cacheWrite(M.INDEX_KEY,previous)end
 end
 return nil,tostring(why or"Project index verification failed")
end
function M.listProjects() return indexRows() end

M.DEFAULT_SETTINGS={
 autoSave=true,confirmDelete=true,countIn=true,defaultQuantize="1/16",restoreTooltips=true,
 uiScale=1,gridContrast=1,animationAmount=1,reducedMotion=false,trackColorIntensity=1,
 touchSensitivity=1,padSensitivity=1,hapticFeedback=false,compactMode=false,
 metronomeVolume=.72,previewVolume=.82
}
-- Pass305: settings are untrusted cache data. A string such as "false" is
-- truthy in Lua, and silently reverses booleans controlling autosave/recording.
-- Numeric strings are accepted for old settings while all returned types are
-- canonical. A malformed field never overrides a known-good default.
function M._typedSetting(key,value)
 local base=M.DEFAULT_SETTINGS[key]
 if type(base)=="boolean" then if type(value)=="boolean" then return value end;return nil end
 if type(base)=="number" then
  local n=tonumber(value)
  if n and n==n and n~=math.huge and n~=-math.huge then return n end
 end
 return nil
end
function M.loadSettings()
 local raw=cacheRead(M.SETTINGS_KEY);local t=raw and deserialize(raw) or nil;if type(t)~="table"then t={}end
 local out=deepcopy(M.DEFAULT_SETTINGS)
 for k,v in pairs(t)do if M.DEFAULT_SETTINGS[k]~=nil then
  local clean=M._typedSetting(k,v);if clean~=nil then out[k]=clean end
 end end
 out.uiScale=clamp(out.uiScale,.75,1.5);out.gridContrast=clamp(out.gridContrast,.5,1.5);out.animationAmount=clamp(out.animationAmount,0,1);out.trackColorIntensity=clamp(out.trackColorIntensity,.5,1.5);out.touchSensitivity=clamp(out.touchSensitivity,.5,2);out.padSensitivity=clamp(out.padSensitivity,.5,2);out.metronomeVolume=clamp(out.metronomeVolume,0,1);out.previewVolume=clamp(out.previewVolume,0,1)
 return out
end
-- Check exact cache bytes: a host cache may mutate a key and report failure,
-- or report success while storing incomplete data.  Restore previous bytes
-- rather than claiming durable settings on either kind of failure.
local function verifiedCacheReplace(key,data,context)
 local prior=cacheRead(key)
 local wrote,why=cacheWrite(key,data)
 if wrote and cacheRead(key)==data then M._markVerifiedCacheExport(key);return true end
 if cacheRead(key)~=prior then
  if prior==nil then cacheDelete(key) else cacheWrite(key,prior) end
 end
 if cacheRead(key)~=prior then
  return nil,context.." verification failed; previous value rollback incomplete at "..key
 end
 return nil,context.." verification failed: "..tostring(why or "stored bytes differ")
end
function M.pianoPatternPreference(projectId,patternId,view)
 if not validProjectId(projectId) or not validProjectId(patternId) then return nil end
 local key="music_maker/views/"..projectId.."/"..patternId..".tsv"
 if view then
  return verifiedCacheReplace(key,string.format("%d %d %d",view.base,view.page,view.cols),"Piano view")
 end
 local raw=cacheRead(key)
 if type(raw)~="string" then return nil end
 local a,b,c=raw:match("^(%d+) (%d+) (%d+)$")
 a,b,c=tonumber(a),tonumber(b),tonumber(c)
 if a and a<=116 and b<=256 and c>=1 and c<=256 then return {base=a,page=b,cols=c} end
end
function M.saveSettings(settings)
 settings=settings or {};if type(settings)~="table"then return nil,"Invalid Poke DAW settings"end
 local out=M.loadSettings()
 for k,v in pairs(settings)do if M.DEFAULT_SETTINGS[k]~=nil then
  local clean=M._typedSetting(k,v)
  if clean==nil then return nil,"Invalid Poke DAW setting: "..tostring(k)end
  out[k]=clean
 end end
 -- Apply the same limits as load before persisting so the returned state and
 -- durable bytes match the range shown by the actual controller UI.
 for k,v in pairs(out)do
  if k=="uiScale"then out[k]=clamp(v,.75,1.5)
  elseif k=="gridContrast"or k=="trackColorIntensity"then out[k]=clamp(v,.5,1.5)
  elseif k=="animationAmount"or k=="metronomeVolume"or k=="previewVolume"then out[k]=clamp(v,0,1)
  elseif k=="touchSensitivity"or k=="padSensitivity"then out[k]=clamp(v,.5,2)end
 end
 local ok,e=verifiedCacheReplace(M.SETTINGS_KEY,serialize(out),"Poke DAW settings save")
 if not ok then return nil,e end;return out
end
do
-- Pass1073/dev.435: dock preferences have a separate, versioned cache key.
-- They are never part of song/project serialization, undo, export or DSP state.
M.WORKBENCH_UI_KEY="music_maker/ui/workbench1073.lua"
local WB_PANELS={"browser","inspector","devices"}
local WB_FOCUS={all=true,source=true,editor=true,workflow=true}
local function sanitizedWorkbenchLayout(raw)
 if type(raw)~="table"then return nil,"INVALID LAYOUT DATA"end
 local p={schema=1,focus="all",docks={},weights={},order={}}
 if type(raw.focus)=="string"and WB_FOCUS[raw.focus]then p.focus=raw.focus end
 for _,id in ipairs(WB_PANELS)do
  local default=id~="devices"
  p.docks[id]=type(raw.docks)=="table"and type(raw.docks[id])=="boolean"and raw.docks[id]or default
  -- Avoid false falling through the Lua `and/or` expression above.
  if type(raw.docks)=="table"and raw.docks[id]==false then p.docks[id]=false end
  local n=type(raw.weights)=="table"and tonumber(raw.weights[id])or nil
  if not n or n~=n or n==math.huge or n==-math.huge then n=id=="inspector"and 1.22 or 1 end
  p.weights[id]=math.max(.55,math.min(3.5,n))
 end
 local seen={}
 if type(raw.order)=="table"then
  for i=1,math.min(#raw.order,16)do
   local id=raw.order[i]
   if (id=="browser"or id=="inspector"or id=="devices")and not seen[id]then
    p.order[#p.order+1]=id;seen[id]=true
   end
  end
 end
 for _,id in ipairs(WB_PANELS)do if not seen[id]then p.order[#p.order+1]=id end end
 return p
end
function M.loadWorkbenchUIPreferences()
 local raw=cacheRead(M.WORKBENCH_UI_KEY)
 if raw==nil then return nil,"NOT SAVED"end
 if type(raw)~="string"or #raw>4096 then return nil,"INVALID SAVED LAYOUT"end
 local decoded=deserialize(raw)
 if type(decoded)~="table"or decoded.schema~=1 then return nil,"UNSUPPORTED SAVED LAYOUT"end
 return sanitizedWorkbenchLayout(decoded)
end
function M.saveWorkbenchUIPreferences(view)
 if type(view)~="table"then return nil,"INVALID LAYOUT"end
 local p,e=sanitizedWorkbenchLayout(view);if not p then return nil,e end
 local raw=serialize(p)
 if #raw>4096 then return nil,"LAYOUT TOO LARGE"end
 local ok,why=verifiedCacheReplace(M.WORKBENCH_UI_KEY,raw,"Workbench view preferences")
 if not ok then return nil,why end
 return p
end
-- Reset affects ONLY the UI layout key. It does not reset any music setting.
function M.resetWorkbenchUIPreferences()
 return M.saveWorkbenchUIPreferences({focus="all",docks={browser=true,inspector=true,devices=false},weights={browser=1,inspector=1.22,devices=1},order=WB_PANELS})
end

end -- private UI preference locals must not consume the LuaJIT 200-local main limit
function M.resetSettings()
 local ok,e=verifiedCacheReplace(M.SETTINGS_KEY,serialize(M.DEFAULT_SETTINGS),"Poke DAW settings reset")
 if not ok then return nil,e end;return deepcopy(M.DEFAULT_SETTINGS)
end
-- Pass311: recovery generations originate in untrusted storage. An infinite,
-- fractional or imprecise counter can make Lua's descending numeric for-loop
-- never advance (1e309 - 1 == 1e309) and freeze the entire project browser.
M.MAX_RECOVERY_GENERATION=1000000000
function M._checkedRecoveryGeneration(raw)
 if raw==nil then return 0 end
 local n=tonumber(raw)
 if not n or n~=n or n<0 or n>M.MAX_RECOVERY_GENERATION or n%1~=0 then return nil end
 return n
end
function M._fallbackRecoveryGeneration(id)
 local last=0
 for i=1,256 do if cacheRead(M.PROJECT_ROOT..id..".recovery."..i..".lua")~=nil then last=i end end
 return last
end
local function projectKey(id) return M.PROJECT_ROOT..tostring(id)..".lua" end
local function deletedProjectKey(id) return M.PROJECT_ROOT..tostring(id)..".deleted" end
local SNAPSHOT_LOCK=setmetatable({},{__mode="k"})
function M.save(p,major)
 if SNAPSHOT_LOCK[p] then return nil,"Finish the active edit before saving" end
 local ok,err=M.validate(p);if not ok then return nil,err end
 M._adoptProjectIdSerial(p)
 local key=projectKey(p.id);local old=cacheRead(key)
 -- Stage persistence metadata off-project: a failure must not advertise a
 -- revision, recovery copy, or timestamp that never reached a committed save.
 local staged=M._copyLiveProject(p);staged.modified=now()
 local pointer,prior,version,rk
 if major and old then
  pointer=M.PROJECT_ROOT..p.id..".recovery.latest";prior=cacheRead(pointer)
  -- Plan recovery metadata before touching storage, then serialize a fully
  -- staged project. A malformed/cyclic table must leave *every* prior key.
  local persistedGeneration=M._checkedRecoveryGeneration(prior)
  local projectGeneration=M._checkedRecoveryGeneration(p.recoveryVersion)
  if not persistedGeneration or not projectGeneration then return nil,"Invalid project recovery pointer; existing saves preserved"end
  version=math.max(projectGeneration,persistedGeneration)+1
  if version>M.MAX_RECOVERY_GENERATION then return nil,"Project recovery counter limit reached; existing saves preserved"end
  rk=M.PROJECT_ROOT..p.id..".recovery."..version..".lua"
  staged.recoveryVersion=version
 end
 -- A filesystem may commit a newer primary while reporting an error.  A
 -- subsequent retry must advance beyond the revision actually on disk.
 local persisted=type(old)=="string" and deserialize(old) or nil
 local persistedRev=persisted and persisted.id==p.id and tonumber(persisted._saveRevision) or 0
 staged._saveRevision=math.max(tonumber(p._saveRevision)or 0,persistedRev or 0)+1
 local raw,serializeError=M._guardedSerialize(staged)
 if not raw then return nil,serializeError end
 -- Pass933: a recovery generation is not a committed save. The previous
 -- pointer must survive a failed temporary/primary write. Restore ONLY our
 -- exact staged pointer: an out-of-band writer may have committed a later
 -- generation and the cache has no compare-and-swap operation.
 local function restoreStagedRecoveryPointer()
  if not pointer then return true end
  local observed=cacheRead(pointer)
  if observed==prior then return true end
  if observed~=tostring(version)then
   return nil,"recovery pointer changed outside this save; newer value preserved"
  end
  local ok,why
  if prior==nil then ok,why=cacheDelete(pointer)
  else ok,why=cacheWrite(pointer,prior)end
  if cacheRead(pointer)~=prior then
   return nil,"recovery pointer rollback incomplete: "..tostring(why or"storage mismatch")
  end
  return true
 end
 local function failBeforeCommittedPrimary(message)
  -- A hostile backend may write the entire new primary and falsely return
  -- failure. Keep its recovery pointer in that case: it is a real committed
  -- version, even though the caller is correctly told the save was unverified.
  if pointer and cacheRead(key)~=raw then
   local ok,why=restoreStagedRecoveryPointer()
   if not ok then message=message.."; "..tostring(why)end
  end
  return nil,message
 end
 if pointer then
  local written,why=cacheWrite(rk,old)
  if not written or cacheRead(rk)~=old then return nil,"Project recovery snapshot failed: "..tostring(why or"verification mismatch")end
  written,why=cacheWrite(pointer,tostring(version))
  if not written or cacheRead(pointer)~=tostring(version) then
   local restored,restoreWhy=restoreStagedRecoveryPointer()
   local detail=restored and""or("; "..tostring(restoreWhy))
   return nil,"Project recovery pointer failed: "..tostring(why or"verification mismatch")..detail
  end
 end
 local tmp=key..".tmp"
 local good,why=cacheWrite(tmp,raw)
 if not good or cacheRead(tmp)~=raw then
  return failBeforeCommittedPrimary("Project temporary save failed: "..tostring(why or"verification mismatch"))
 end
 good,why=cacheWrite(key,raw)
 if not good then return failBeforeCommittedPrimary("Project primary save failed: "..tostring(why or"cache write rejected"))end
 if cacheRead(key)~=raw then return failBeforeCommittedPrimary("Project primary save verification failed")end
 -- All three metadata fields become authoritative only after exact primary
 -- bytes are readable. A stale interrupted-save revision remains recoverable.
 p.modified=staged.modified;p.recoveryVersion=staged.recoveryVersion;p._saveRevision=staged._saveRevision
 cacheDelete(tmp)
 p.dirty=false
 local rows=indexRows();local found=false
 for _,r in ipairs(rows)do if r.id==p.id then r.title=p.title;r.modified=p.modified;r.bpm=p.bpm;r.key=p.key;r.scale=p.scale;r.template=p.template;found=true end end
 if not found then rows[#rows+1]={id=p.id,title=p.title,modified=p.modified,bpm=p.bpm,key=p.key,scale=p.scale,template=p.template}end
 local indexed,indexError=writeIndex(rows)
 if not indexed then p._libraryIndexPending=true;return nil,"Project saved, index update failed; retry save: "..tostring(indexError or"cache write failed")end
 -- A deliberately restored song may reuse its original ID; never allow the
 -- previous deletion marker to conceal later loss of that new primary.
 local deleted=deletedProjectKey(p.id);if cacheRead(deleted)~=nil then cacheDelete(deleted)
  if cacheRead(deleted)~=nil then p._libraryIndexPending=true;return nil,"Project saved, old deletion marker could not be removed; retry save"end end
 p._libraryIndexPending=nil
 return true
end

-- Pass306: syntactically valid Lua data can still contain impossible nested
-- project structures. Neither a corrupt autosave nor a corrupt main snapshot
-- may throw out of the Library screen and prevent a valid older recovery.
function M._guardedProjectMigration(p)
 if type(p)~="table"then return nil,"Project is not a table"end
 -- Existing IDs must be reserved BEFORE legacy migration allocates missing
 -- scene, arrangement, clip or lightshow IDs.
 M._adoptProjectIdSerial(p)
 local called,migrated,why=pcall(M.migrate,p)
 if not called then return nil,"Malformed project structure"end
 if not migrated then return nil,why end
 local checked,ok,reason=pcall(M.validate,migrated)
 if not checked then return nil,"Malformed project structure"end
 if not ok then return nil,reason end
 M._adoptProjectIdSerial(migrated)
 return migrated
end
local function decodeSavedProject(raw,expectedId)
 if not raw then return nil,"Project not found"end
 local p,err=deserialize(raw);if not p then return nil,err end
 if expectedId and p.id~=expectedId then return nil,"Project identity mismatch"end
 return M._guardedProjectMigration(p)
end
function M.load(id,opts)
 if not validProjectId(id)then return nil,"Invalid project id"end
 opts=opts or {};local key=projectKey(id);local raw=cacheRead(key);if raw==nil and cacheRead(deletedProjectKey(id))~=nil then return nil,"Project was deleted"end
 -- A future-version primary is not corrupt. Do not silently choose an older
 -- temporary/recovery save and risk overwriting the newer song on save.
 if raw~=nil then local header=deserialize(raw);if type(header)=="table" then local version=tonumber(header.formatVersion);if version and (version>M.FORMAT_VERSION or version%1~=0) then return nil,"Unsupported project version: "..tostring(header.formatVersion) end end end
 local p,err=decodeSavedProject(raw,id);local primaryError=err or "Project not found";local tmpRaw=cacheRead(key..".tmp");local temp,tempErr=decodeSavedProject(tmpRaw,id)
 if temp then
  -- A failed cleanup can leave an *older* valid .tmp behind after a later
  -- primary commit.  Recover it only if it is demonstrably newer than the
  -- valid primary, or if the primary itself is unreadable.  Do not downgrade
  -- a finished song because stale temporary bytes happen to differ.
  local newer=false
  if p then
   local tr,pr=tonumber(temp._saveRevision),tonumber(p._saveRevision)
   if tr and pr then newer=tr>pr
   else
    local ta,pa=tonumber(temp._changeSerial),tonumber(p._changeSerial)
    if ta and pa then newer=ta>pa
    else newer=(tonumber(temp.modified)or 0)>(tonumber(p.modified)or 0)end
   end
  end
  if not p or newer then
   if raw~=tmpRaw then local wrote=cacheWrite(key,tmpRaw);if wrote and cacheRead(key)==tmpRaw then cacheDelete(key..".tmp") end
    temp.undo={};temp.redo={};temp.dirty=true;temp._recoveredFrom="verified_temp";temp._recoveryReason=primaryError;return temp,nil,{recovered=true,source="verified_temp",reason=primaryError}
   end
  else cacheDelete(key..".tmp") end
 end
 if p then p.undo={};p.redo={};p.dirty=false;return p end
 if opts.recover==false then return nil,primaryError end
 local recovered,re= M.recover(id);if recovered then recovered.undo={};recovered.redo={};recovered.dirty=true;recovered._recoveredFrom="recovery_copy";recovered._recoveryReason=primaryError;return recovered,nil,{recovered=true,source="recovery_copy",reason=primaryError,tempError=tempErr} end
 return nil,primaryError.."; recovery unavailable: "..tostring(re or tempErr or "none")
end
function M.delete(id)
 if not validProjectId(id)then return false,"Invalid project id"end
 local key=projectKey(id);local tmp=key..".tmp";local tombstone=deletedProjectKey(id)
 local previous=cacheRead(tombstone);local marker="deleted"
 local function undoTombstone()
  if cacheRead(tombstone)==previous then return true end
  if previous==nil then cacheDelete(tombstone)else cacheWrite(tombstone,previous)end
  return cacheRead(tombstone)==previous
 end
 -- A durable, verified deletion marker protects old autosaves and major-save
 -- recovery copies from resurrecting an intentionally removed song. Keep
 -- those recovery copies for explicit user-requested restoration.
 local written,why=cacheWrite(tombstone,marker)
 if not written or cacheRead(tombstone)~=marker then undoTombstone();return false,"Project deletion marker failed: "..tostring(why or"verification mismatch")end
 cacheDelete(tmp)
 if cacheRead(tmp)~=nil then
  local reverted=undoTombstone();return false,reverted and"Project temporary save could not be deleted"or"Project temporary save could not be deleted; deletion marker rollback failed"
 end
 cacheDelete(key)
 if cacheRead(key)~=nil then
  local reverted=undoTombstone();return false,reverted and"Project could not be deleted; project and library listing were preserved"or"Project could not be deleted; deletion marker rollback failed"
 end
 local rows=indexRows();for i=#rows,1,-1 do if rows[i].id==id then table.remove(rows,i)end end
 local indexed,why=writeIndex(rows)
 if not indexed then return true,"Project deleted; project list update failed: "..tostring(why or"cache write failed")end
 return true
end

function M.duplicateProject(p,title)
 local ok,e=M.validate(p);if not ok then return nil,e end
 M._adoptProjectIdSerial(p)
 local id,idError=M._freshProjectId(p.id);if not id then return nil,idError end
 local c=M._copyLiveProject(p);c.id=id;c.title=tostring(title or (p.title.." COPY")):sub(1,96);if c.title==""then c.title="PROJECT COPY"end;c.created=now();c.modified=c.created;c.recoveryVersion=0;c._autosaveClock=nil;c._autosavedAt=nil;c._autosaveGeneration=nil;c._recoveredFrom=nil;c._recoveryReason=nil;c.dirty=true;return c
end
function M.listRecoveryPoints(id)
 if not validProjectId(id)then return {},"Invalid project id"end
 local out={};id=tostring(id or"");local latest=M._checkedRecoveryGeneration(cacheRead(M.PROJECT_ROOT..id..".autosave.latest"))or 0
 for gen=latest,math.max(1,latest-(M.AUTOSAVE_KEEP or 5)+1),-1 do local slot=((gen-1)%(M.AUTOSAVE_KEEP or 5))+1;local raw=cacheRead(M.PROJECT_ROOT..id..".autosave."..slot..".lua");if raw then local p=deserialize(raw);if p and p.id==id and tonumber(p._autosaveGeneration)==gen then out[#out+1]={token="autosave:"..gen,source="AUTOSAVE",generation=gen,title=tostring(p.title or"UNTITLED"),modified=tonumber(p.modified)or 0}end end end
 local rlatest=M._checkedRecoveryGeneration(cacheRead(M.PROJECT_ROOT..id..".recovery.latest"))or M._fallbackRecoveryGeneration(id);for n=rlatest,math.max(1,rlatest-63),-1 do local raw=cacheRead(M.PROJECT_ROOT..id..".recovery."..n..".lua");if raw then local p=deserialize(raw);if p and p.id==id then out[#out+1]={token="recovery:"..n,source="SAVE",generation=n,title=tostring(p.title or"UNTITLED"),modified=tonumber(p.modified)or 0}end end end
 return out
end
function M.restoreRecoveryPoint(id,token)
 if not validProjectId(id)then return nil,"Invalid project id"end
 id=tostring(id or"");token=tostring(token or"");if #token>80 then return nil,"Invalid recovery point generation"end
 local kind,n=token:match("^(autosave):(%d+)$");local raw=nil
 if kind then n=M._checkedRecoveryGeneration(n);if not n or n<1 then return nil,"Invalid recovery point generation"end;local slot=((n-1)%(M.AUTOSAVE_KEEP or 5))+1;raw=cacheRead(M.PROJECT_ROOT..id..".autosave."..slot..".lua");local q,e=decodeSavedProject(raw,id);if not q or tonumber(q._autosaveGeneration)~=n then return nil,"Autosave recovery point is unavailable: "..tostring(e or"generation mismatch")end;q._autosaveGeneration=nil;q._recoveredFrom="autosave_snapshot";q.dirty=true;return q end
 kind,n=token:match("^(recovery):(%d+)$");if kind then n=M._checkedRecoveryGeneration(n);if not n or n<1 then return nil,"Invalid recovery point generation"end;raw=cacheRead(M.PROJECT_ROOT..id..".recovery."..n..".lua");if not raw then return nil,"Save recovery point is unavailable"end;local q,e=decodeSavedProject(raw,id);if not q then return nil,e end;q._recoveredFrom="recovery_copy";q.dirty=true;return q end
 return nil,"Unknown recovery point"
end
function M.recover(id)
 if not validProjectId(id)then return nil,"Invalid project id"end
 -- Prefer the newest verified rolling autosave generation, then fall back to
 -- historical major-save recovery copies.  This also powers the explicit
 -- RECOVER PREVIOUS SAVE command while keeping normal successful loads on the
 -- primary project file.
 local aLatest=M._checkedRecoveryGeneration(cacheRead(M.PROJECT_ROOT..id..".autosave.latest")) or 0
 for gen=aLatest,math.max(1,aLatest-(M.AUTOSAVE_KEEP or 5)+1),-1 do
  local slot=((gen-1)%(M.AUTOSAVE_KEEP or 5))+1;local raw=cacheRead(M.PROJECT_ROOT..id..".autosave."..slot..".lua")
  if raw then local p=decodeSavedProject(raw,id);if p and tonumber(p._autosaveGeneration)==gen then p._autosaveGeneration=nil;p._recoveredFrom="autosave_snapshot";p.dirty=true;return p end end
 end
 local latest=M._checkedRecoveryGeneration(cacheRead(M.PROJECT_ROOT..id..".recovery.latest")) or 0;if latest<=0 then latest=M._fallbackRecoveryGeneration(id)end;if latest<=0 then return nil,"No recovery version" end
 for i=latest,math.max(1,latest-63),-1 do local raw=cacheRead(M.PROJECT_ROOT..id..".recovery."..i..".lua");if raw then local p=decodeSavedProject(raw,id);if p then p.recoveryVersion=i;p._recoveredFrom="recovery_copy";p.dirty=true;return p end end end;return nil,"Recovery copies are corrupt"
end
function M.exportProjectData(p) local ok,e=M.validate(p);if not ok then return nil,e end;return M._guardedSerialize(M._copyLiveProject(p))end
-- USER_SAMPLE_PREFIX and validation are declared above M.validate.
local USER_SAMPLE_CHUNK_MAGIC="PRUS1\t"
local USER_SAMPLE_CHUNK_BYTES=256*1024
local function userSampleKey(path) if validUserSamplePath(path) then return path:sub(#"mod_cache/rave_fx/"+1) end;return nil end
local function userSampleManifest(raw)
 if type(raw)~="string"or raw:sub(1,#USER_SAMPLE_CHUNK_MAGIC)~=USER_SAMPLE_CHUNK_MAGIC then return nil end
 local size,count=raw:match("^PRUS1\t(%d+)\t(%d+)$");size,count=tonumber(size),tonumber(count);if not size or not count or size<1 or count~=math.ceil(size/USER_SAMPLE_CHUNK_BYTES) then return nil end;return size,count
end
local function userSampleChunkKey(key,i)return tostring(key)..".chunk."..string.format("%04d",i)end
-- Optional PRUS1 companion integrity index. Older PRUS1 manifests have no
-- integrity key and stay readable. Newly stored or migrated samples include a
-- checksum for each chunk; this detects same-size accidental cache damage.
-- Adler32 uses arithmetic alone for Lua 5.1/LuaJIT/Lua 5.4 portability.
local function userSampleChunkChecksum(bytes)
 local a,b=1,0
 for i=1,#bytes do
  a=a+bytes:byte(i);b=b+a
  if i%5552==0 then a=a%65521;b=b%65521 end
 end
 return string.format("%08x",(b%65521)*65536+(a%65521))
end
local function userSampleIntegrityKey(key)return tostring(key)..".integrity" end
local function readUserSampleStorage(key)
 local c=mod and mod.cache
 if not(c and type(c.read)=="function")then return nil,"User sample storage unavailable"end
 local ok,v=pcall(function()return c:read(key)end)
 if not ok then return nil,"User sample storage unreadable: "..tostring(key)end
 if v~=nil and type(v)~="string"then return nil,"User sample storage invalid: "..tostring(key)end
 return v,nil
end
local function userSampleIntegrityIndex(key,size,count)
 local raw,readProblem=readUserSampleStorage(userSampleIntegrityKey(key))
 if readProblem then return false end -- An unreadable checksum is NOT pre-Pass36 data.
 if raw==nil then return nil end -- Genuine pre-Pass36 manifest
 if type(raw)~="string"then return false end
 local items={};local declaredSize,declaredCount,digests=raw:match("^PRUS1I\t(%d+)\t(%d+)\t([0-9a-f,]+)$")
 if tonumber(declaredSize)~=size or tonumber(declaredCount)~=count or type(digests)~="string"then return false end
 for v in digests:gmatch("[^,]+")do if #v~=8 or not v:match("^[0-9a-f]+$")then return false end;items[#items+1]=v end
 if #items~=count or table.concat(items,",")~=digests then return false end
 return items
end
local function userSampleIntegrityHeader(size,checksums)
 return "PRUS1I\t"..tostring(size).."\t"..tostring(#checksums).."\t"..table.concat(checksums,",")
end
-- The mod cache is a key/value store, not a transactional filesystem.  Only
-- publish a manifest after every companion chunk is readable as written.
local activeLegacyMigrations={}
-- Unlike generic cacheRead(), a user-audio write/delete must distinguish an
-- absent key from a backend read exception. Otherwise an existing WAV could
-- be treated as a free key and permanently overwritten.
local function userSampleWriteChunked(key,bytes)
 if type(bytes)~="string"then return nil,"user sample bytes missing"end
 local original,readProblem=readUserSampleStorage(key);if readProblem then return nil,readProblem end;if original~=nil and original~=bytes then return nil,"User sample key already occupied"end
 local count=math.max(1,math.ceil(#bytes/USER_SAMPLE_CHUNK_BYTES));local written={};local checksums={}
 local integrityKey=userSampleIntegrityKey(key);local originalIntegrity,integrityProblem=readUserSampleStorage(integrityKey);if integrityProblem then return nil,integrityProblem end
 local attemptedHeader,attemptedIntegrity=nil,nil
 local function rollback()
  -- A transient cache read failure does NOT prove absence or ownership. If we
  -- cannot inspect the primary, leave potentially referenced chunks intact.
  local head,headProblem=readUserSampleStorage(key)
  if headProblem then return end
  if attemptedHeader and head==attemptedHeader and head~=original then
   if original==nil then cacheDelete(key)else cacheWrite(key,original)end
  end
  head,headProblem=readUserSampleStorage(key)
  if headProblem or head~=original then return end
  local currentIntegrity,integrityProblem=readUserSampleStorage(integrityKey)
  if integrityProblem then return end
  if attemptedIntegrity and currentIntegrity==attemptedIntegrity and currentIntegrity~=originalIntegrity then
   if originalIntegrity==nil then cacheDelete(integrityKey)else cacheWrite(integrityKey,originalIntegrity)end
  end
  currentIntegrity,integrityProblem=readUserSampleStorage(integrityKey)
  if integrityProblem or currentIntegrity~=originalIntegrity then return end
  for i=#written,1,-1 do
   local entry=written[i]
   local value,problem=readUserSampleStorage(entry.key)
   if not problem and entry.before~=entry.after and value==entry.after then
    if entry.before==nil then cacheDelete(entry.key)else cacheWrite(entry.key,entry.before)end
   end
  end
 end
 for i=1,count do
  local a=(i-1)*USER_SAMPLE_CHUNK_BYTES+1;local c=bytes:sub(a,a+USER_SAMPLE_CHUNK_BYTES-1);local ck=userSampleChunkKey(key,i)
  local head,headError=readUserSampleStorage(key)
  local ix,ixError=readUserSampleStorage(integrityKey)
  if headError or ixError or head~=original or ix~=originalIntegrity then
   rollback();return nil,headError or ixError or "User sample storage changed during chunk write; retry after reopening My Samples"
  end
  local before,chunkProblem=readUserSampleStorage(ck)
  if chunkProblem then rollback();return nil,chunkProblem end
  -- An orphan/foreign chunk at this key must not be silently replaced. The
  -- user's original audio might still be recoverable from that cache value.
  if before~=nil and before~=c then rollback();return nil,"User sample chunk key already occupied; original audio preserved"end
  written[#written+1]={key=ck,before=before,after=c}
  local ok,e=cacheWrite(ck,c)
  if not ok or cacheRead(ck)~=c then rollback();return nil,e or"User sample chunk verification failed"end
  checksums[#checksums+1]=userSampleChunkChecksum(c)
 end
 local head,headError=readUserSampleStorage(key)
 local ix,ixError=readUserSampleStorage(integrityKey)
 if headError or ixError or head~=original or ix~=originalIntegrity then
  rollback();return nil,headError or ixError or "User sample storage changed before integrity commit"
 end
 local integrity=userSampleIntegrityHeader(#bytes,checksums)
 attemptedIntegrity=integrity;local iok,ie=cacheWrite(integrityKey,integrity)
 if not iok or cacheRead(integrityKey)~=integrity then rollback();return nil,ie or"User sample integrity index verification failed"end
 local header=USER_SAMPLE_CHUNK_MAGIC..tostring(#bytes).."\t"..tostring(count)
 local head,headError=readUserSampleStorage(key)
 if headError or head~=original then rollback();return nil,headError or "User sample key changed before manifest commit"end
 attemptedHeader=header;local ok,e=cacheWrite(key,header)
 if not ok or cacheRead(key)~=header then rollback();return nil,e or"User sample manifest verification failed"end
 return true,count
end
local function migrateLegacyUserSample(key,bytes)
 if type(bytes)~="string"then return false,"legacy user sample bytes missing"end
 if activeLegacyMigrations[key] then return false,"legacy sample migration in progress"end
 local ok,e=userSampleWriteChunked(key,bytes);if not ok then return false,e end;return true
end
local function userSampleReadAll(key)
 local head=cacheRead(key);if type(head)~="string"then return nil end;local size,count=userSampleManifest(head)
 if not size then if head:sub(1,#USER_SAMPLE_CHUNK_MAGIC)==USER_SAMPLE_CHUNK_MAGIC then return nil end;local legacy=head;migrateLegacyUserSample(key,legacy);return legacy end
 local checksums=userSampleIntegrityIndex(key,size,count);if checksums==false then return nil end
 local out,total={},0;for i=1,count do local c=cacheRead(userSampleChunkKey(key,i));if type(c)~="string"or #c~=math.min(USER_SAMPLE_CHUNK_BYTES,size-(i-1)*USER_SAMPLE_CHUNK_BYTES) or (checksums and userSampleChunkChecksum(c)~=checksums[i]) then return nil end;out[#out+1]=c;total=total+#c end;if total~=size then return nil end;return table.concat(out)
end
local function userSampleDeleteStored(key)
 local head,storageProblem=readUserSampleStorage(key)
 if storageProblem then return false,storageProblem end
 local _,count=userSampleManifest(head)
 local integrityKey=userSampleIntegrityKey(key)
 -- Capture exact companion bytes BEFORE retiring the primary. If another
 -- writer changes one after this snapshot, it is no longer ours to delete.
 -- A cache read exception is not proof that a chunk is missing.
 local priorChunks={}
 if count then
  for i=1,count do
   local ck=userSampleChunkKey(key,i)
   local bytes,problem=readUserSampleStorage(ck)
   if problem then return false,problem end
   priorChunks[i]=bytes
  end
 end
 local originalIntegrity,integrityProblem=readUserSampleStorage(integrityKey)
 if integrityProblem then return false,integrityProblem end
 -- An absent primary may leave an obsolete catalog row. It does NOT confer
 -- ownership of potentially foreign orphan chunks or integrity records.
 if head==nil then return true,originalIntegrity and "Sample absent; orphan companion preserved for recovery" or nil end
 local current,primaryProblem=readUserSampleStorage(key)
 if primaryProblem or current~=head then return false,primaryProblem or "Sample changed before deletion; original audio preserved" end
 cacheDelete(key)
 local observed,readProblem=readUserSampleStorage(key)
 if readProblem or observed~=nil then return false,readProblem or "User sample could not be deleted; original audio was preserved"end
 local leftovers=0
 -- Without an atomic cache transaction, ownership must be checked for every
 -- companion independently and the primary must stay absent throughout.
 local function primaryRetired()
  local value,problem=readUserSampleStorage(key)
  return not problem and value==nil
 end
 if count then
  for i=1,count do
   local ck=userSampleChunkKey(key,i)
   local value,problem=readUserSampleStorage(ck)
   if not primaryRetired() or problem or value~=priorChunks[i] then
    leftovers=leftovers+1
   elseif value~=nil then
    cacheDelete(ck)
    local after,afterProblem=readUserSampleStorage(ck)
    if afterProblem or after~=nil then leftovers=leftovers+1 end
   end
  end
 end
 local integrity,readIntegrityProblem=readUserSampleStorage(integrityKey)
 if not primaryRetired() or readIntegrityProblem or integrity~=originalIntegrity then
  leftovers=leftovers+1
 elseif integrity~=nil then
  cacheDelete(integrityKey)
  local after,afterProblem=readUserSampleStorage(integrityKey)
  if afterProblem or after~=nil then leftovers=leftovers+1 end
 end
 if leftovers>0 then return true,"Sample deleted; "..leftovers.." cache companion(s) could not be cleaned safely"end
 return true
end
local function openUserSampleCacheReader(key)
 local head=cacheRead(key);if type(head)~="string"then return nil,"User sample unavailable"end;local size,count=userSampleManifest(head)
 if not size then
  if head:sub(1,#USER_SAMPLE_CHUNK_MAGIC)==USER_SAMPLE_CHUNK_MAGIC then return nil,"User sample chunk manifest is invalid"end
  local legacy=head;local pos=1;local pending="";local written={};local checksums={};local migrated=false;local migrationFailed=false;local closed=false;local attemptedHeader=nil
  local integrityKey=userSampleIntegrityKey(key)
  local originalIntegrity,integrityReadProblem=readUserSampleStorage(integrityKey)
  local attemptedIntegrity=nil
  -- Export may still stream the original WAV when optional migration cannot
  -- establish ownership of the primary/integrity keys. Never guess "missing".
  local ownsMigration=not activeLegacyMigrations[key] and not integrityReadProblem
  if ownsMigration then activeLegacyMigrations[key]=true end
  local function rollbackMigration()
   -- Each provisional chunk has an exact expected value. Only undo bytes this
   -- migration still owns; a foreign chunk is not an orphan we may destroy.
   if attemptedHeader then
    local current,problem=readUserSampleStorage(key)
    if not problem and current==attemptedHeader then cacheWrite(key,legacy) end
   end
   local current,primaryProblem=readUserSampleStorage(key)
   if primaryProblem then return end
   -- A foreign PRUS1 manifest could refer to these companions. A replacement
   -- *raw* sample cannot refer to our provisional chunks, so retire only
   -- chunks whose exact attempted bytes still belong to this migration.
   if current~=legacy and current~=nil and (current==attemptedHeader or current:sub(1,#USER_SAMPLE_CHUNK_MAGIC)==USER_SAMPLE_CHUNK_MAGIC) then return end
   local ix,integrityProblem=readUserSampleStorage(integrityKey)
   if integrityProblem then return end
   if attemptedIntegrity and ix==attemptedIntegrity and ix~=originalIntegrity then
    if originalIntegrity==nil then cacheDelete(integrityKey) else cacheWrite(integrityKey,originalIntegrity) end
    ix,integrityProblem=readUserSampleStorage(integrityKey)
   end
   if integrityProblem or ix~=originalIntegrity then return end
   for i=#written,1,-1 do
    local entry=written[i]
    local observed,readProblem=readUserSampleStorage(entry.key)
    if not readProblem and observed==entry.after and observed~=entry.before then
     if entry.before==nil then cacheDelete(entry.key)else cacheWrite(entry.key,entry.before)end
    end
   end
   written={};checksums={};pending=""
  end
  local function feedMigration(data,final)
   if not ownsMigration or migrationFailed or migrated then return end
   local current,primaryProblem=readUserSampleStorage(key)
   if primaryProblem or current~=legacy then migrationFailed=true;rollbackMigration();return end
   pending=pending..tostring(data or"")
   while #pending>=USER_SAMPLE_CHUNK_BYTES do
    local part=pending:sub(1,USER_SAMPLE_CHUNK_BYTES);pending=pending:sub(USER_SAMPLE_CHUNK_BYTES+1)
    local ck=userSampleChunkKey(key,#written+1)
    local before,chunkProblem=readUserSampleStorage(ck)
    if chunkProblem or before~=nil then migrationFailed=true;rollbackMigration();return end
    written[#written+1]={key=ck,before=before,after=part}
    local ok=cacheWrite(ck,part)
    local observed,readProblem=readUserSampleStorage(ck)
    if not ok or readProblem or observed~=part then migrationFailed=true;rollbackMigration();return end
    checksums[#checksums+1]=userSampleChunkChecksum(part)
   end
   if final then
    if #pending>0 then
     local ck=userSampleChunkKey(key,#written+1)
     local before,chunkProblem=readUserSampleStorage(ck)
     if chunkProblem or before~=nil then migrationFailed=true;rollbackMigration();return end
     written[#written+1]={key=ck,before=before,after=pending}
     local ok=cacheWrite(ck,pending)
     local observed,readProblem=readUserSampleStorage(ck)
     if not ok or readProblem or observed~=pending then migrationFailed=true;rollbackMigration();return end
     checksums[#checksums+1]=userSampleChunkChecksum(pending)
     pending=""
    end
    local current,primaryProblem=readUserSampleStorage(key)
    local ix,integrityProblem=readUserSampleStorage(integrityKey)
    if primaryProblem or integrityProblem or current~=legacy or ix~=originalIntegrity then migrationFailed=true;rollbackMigration();return end
    local header=USER_SAMPLE_CHUNK_MAGIC..tostring(#legacy).."\t"..tostring(#written)
    local integrity=userSampleIntegrityHeader(#legacy,checksums)
    attemptedIntegrity=integrity;local iok=cacheWrite(integrityKey,integrity)
    local observed,readProblem=readUserSampleStorage(integrityKey)
    if not iok or readProblem or observed~=integrity then migrationFailed=true;rollbackMigration();return end
    current,primaryProblem=readUserSampleStorage(key)
    if primaryProblem or current~=legacy then migrationFailed=true;rollbackMigration();return end
    attemptedHeader=header;local ok=cacheWrite(key,header)
    observed,readProblem=readUserSampleStorage(key)
    if not ok or readProblem or observed~=header then migrationFailed=true;rollbackMigration();return end
    migrated=true
   end
  end
  local R={mode="cache_legacy",migrating=ownsMigration,size=#legacy}
  function R.read(n)
   if closed or pos>#legacy then return nil end
   n=math.max(1,math.floor(tonumber(n)or 1));local v=legacy:sub(pos,pos+n-1);pos=pos+#v
   feedMigration(v,pos>#legacy);return v
  end
  function R.close()
   if closed then return end;closed=true
   if ownsMigration then if not migrated then rollbackMigration()end;activeLegacyMigrations[key]=nil end
   R.migrated=migrated;R.migrationFailed=migrationFailed;legacy=nil;head=nil
  end
  return R
 end
 local checksums=userSampleIntegrityIndex(key,size,count)
 if checksums==false then return nil,"User sample integrity index is invalid"end
 local idx,pos,chunk=1,1,nil;local R={mode="cache_chunks",size=size}
 function R.read(n) n=math.max(1,math.floor(tonumber(n)or 1));local out,need={},n
  while need>0 and idx<=count do if not chunk then chunk=cacheRead(userSampleChunkKey(key,idx));pos=1;if type(chunk)~="string"or #chunk~=math.min(USER_SAMPLE_CHUNK_BYTES,size-(idx-1)*USER_SAMPLE_CHUNK_BYTES) or (checksums and userSampleChunkChecksum(chunk)~=checksums[idx]) then return nil,"User sample chunk missing or invalid"end end;local avail=#chunk-pos+1;if avail<=0 then chunk=nil;idx=idx+1 else local take=math.min(need,avail);out[#out+1]=chunk:sub(pos,pos+take-1);pos=pos+take;need=need-take;if pos>#chunk then chunk=nil;idx=idx+1 end end end
  if #out==0 then return nil end;return table.concat(out)
 end
 function R.close()chunk=nil end;return R
end
-- The My Samples index is an authoritative discovery pointer to user audio.
-- A damaged/unreadable index must never be treated as an empty first-use list.
local function readUserSampleIndexRaw()
 local c=mod and mod.cache
 if not(c and type(c.read)=="function")then return nil,"My Samples index storage unavailable"end
 local ok,raw=pcall(function()return c:read(M.USER_SAMPLE_INDEX_KEY)end)
 if not ok then return nil,"My Samples index unreadable"end
 if raw~=nil and type(raw)~="string"then return nil,"My Samples index invalid data"end
 return raw,nil
end
-- Pass287: a verified snapshot is a *recovery candidate*, never a silent
-- replacement for the authoritative My Samples index.
M.USER_SAMPLE_INDEX_BACKUP_KEY=M.USER_SAMPLE_INDEX_KEY..".verified"
function M._parseUserSampleIndexRaw(raw)
 local out,seen={},{}
 if raw==nil or raw==""then return out,nil,raw end
 if #raw>2*1024*1024 then return nil,"My Samples index exceeds safe size"end
 if raw:match("^%s+$") then return nil,"My Samples index malformed blank data"end
 for line in (raw.."\n"):gmatch("(.-)\n")do
  if line:sub(-1)=="\r"then line=line:sub(1,-2)end
  if line~=""then
   local ep,et,sz,when=line:match("^([^\t]+)\t([^\t]*)\t(%d+)\t(%d+)$")
   if not ep then return nil,"My Samples index malformed row"end
   local path,title=unesc(ep),unesc(et)
   local size,modified=tonumber(sz),tonumber(when)
   if not validUserSamplePath(path) or seen[path] or not size or size<0 or size>1024*1024*1024 or not modified or modified<0 or modified>1000000000000 then
    return nil,"My Samples index invalid sample entry"
   end
   seen[path]=true
   out[#out+1]={path=path,title=title,size=size,modified=modified}
   if #out>10000 then return nil,"My Samples index exceeds safe row count"end
  end
 end
 -- Interior blank rows are also evidence of a partial/malformed write.
 if raw:find("\n\r?\n") or raw:sub(1,1)=="\n"then return nil,"My Samples index malformed blank row"end
 table.sort(out,function(a,b)return tostring(a.title)<tostring(b.title)end)
 return out,nil,raw
end
local function readUserSampleIndex()
 local raw,problem=readUserSampleIndexRaw();if problem then return nil,problem end
 return M._parseUserSampleIndexRaw(raw)
end
function M._snapshotVerifiedSampleIndex(data)
 -- Independent best-effort backup: a failed backup must not roll back a
 -- successfully committed primary index or destroy valid sample audio.
 if cacheRead(M.USER_SAMPLE_INDEX_BACKUP_KEY)==data then return true end
 local current,problem=readUserSampleIndexRaw()
 if problem or current~=data then return false end
 local wrote=verifiedCacheReplace(M.USER_SAMPLE_INDEX_BACKUP_KEY,data,"My Samples verified index backup")
 return wrote and cacheRead(M.USER_SAMPLE_INDEX_BACKUP_KEY)==data or false
end
function M._verifyRecoveredSampleRows(rows)
 local checked=0
 for _,entry in ipairs(rows)do
  local key=userSampleKey(entry.path)
  if not key then return nil,"Unsafe recovered sample path" end
  local reader,problem=openUserSampleCacheReader(key)
  if not reader then return nil,"Recovered sample missing or corrupt: "..tostring(entry.title).." ("..tostring(problem)..")"end
  local total=0
  while true do
   local data,err=reader.read(64*1024)
   if data==nil then
    if err then reader.close();return nil,"Recovered sample failed validation: "..tostring(entry.title).." ("..tostring(err)..")"end
    break
   end
   if type(data)~="string" or #data==0 then reader.close();return nil,"Recovered sample returned an invalid chunk" end
   total=total+#data
   if total>32*1024*1024 then reader.close();return nil,"Recovered sample exceeds safe import size"end
  end
  reader.close()
  if total~=entry.size then return nil,"Recovered sample size differs from verified index: "..tostring(entry.title) end
  checked=checked+1
 end
 return checked
end
function M.inspectUserSampleIndexRecovery()
 local rows,problem,raw=readUserSampleIndex()
 if not problem then M._pendingSampleIndexRecovery=nil;return nil,"My Samples index is already healthy"end
 if type(raw)~="string"then
  -- unreadable cache storage is not permission to replace its contents.
  local observed,storageProblem=readUserSampleIndexRaw()
  if storageProblem then return nil,"My Samples storage unreadable; no recovery write attempted"end
  raw=observed
 end
 if type(raw)~="string" or #raw>2*1024*1024 then return nil,"Damaged index cannot be safely quarantined"end
 local backup=cacheRead(M.USER_SAMPLE_INDEX_BACKUP_KEY)
 if type(backup)~="string"then return nil,"No verified My Samples recovery snapshot available"end
 local old,invalid=M._parseUserSampleIndexRaw(backup)
 if invalid or not old or #old==0 then return nil,"Verified recovery snapshot is empty or invalid"end
 M._recoveryIndexSerial=(M._recoveryIndexSerial or 0)+1
 local token="sample_index_recovery_"..tostring(M._recoveryIndexSerial)
 M._pendingSampleIndexRecovery={token=token,broken=raw,backup=backup}
 return {token=token,count=#old,problem=problem,requiresConfirmation=true}
end
function M.recoverUserSampleIndex(token)
 local pending=M._pendingSampleIndexRecovery
 M._pendingSampleIndexRecovery=nil
 if type(token)~="string" or not pending or token~=pending.token then return nil,"Recovery needs a fresh explicit confirmation"end
 local raw,problem=readUserSampleIndexRaw()
 if problem or raw~=pending.broken then return nil,"My Samples index changed or became unreadable; reopen recovery"end
 local _,invalid=M._parseUserSampleIndexRaw(raw)
 if not invalid then return nil,"My Samples index is no longer damaged"end
 if cacheRead(M.USER_SAMPLE_INDEX_BACKUP_KEY)~=pending.backup then return nil,"Verified recovery snapshot changed; reopen recovery"end
 local rows,invalidBackup=M._parseUserSampleIndexRaw(pending.backup)
 if invalidBackup or not rows or #rows==0 then return nil,"Verified recovery snapshot is invalid"end
 -- Validate each real sample before publishing a pointer to it. Do not
 -- synthesize a replacement index that silently omits damaged recordings.
 local complete,verifyError=M._verifyRecoveredSampleRows(rows)
 if not complete then return nil,verifyError end
 local quarantine=nil
 for i=1,128 do
  local candidate=M.USER_SAMPLE_INDEX_KEY..".corrupt_"..i
  if cacheRead(candidate)==nil then quarantine=candidate;break end
 end
 if not quarantine then return nil,"No free damaged-index recovery snapshot slot"end
 local quarantined,qe=verifiedCacheReplace(quarantine,raw,"Preserve damaged My Samples index")
 if not quarantined or cacheRead(quarantine)~=raw then return nil,qe or"Damaged index could not be preserved"end
 local check,ce=readUserSampleIndexRaw()
 if ce or check~=pending.broken then return nil,"My Samples index changed before recovery commit"end
 local restored,re=verifiedCacheReplace(M.USER_SAMPLE_INDEX_KEY,pending.backup,"Restore My Samples verified index")
 local postRows,postProblem,postRaw=readUserSampleIndex()
 if not restored or postProblem or postRaw~=pending.backup then return nil,tostring(re or postProblem or"Recovery verification failed").."; damaged bytes preserved"end
 M._sampleCache=nil
 return {restored=complete,quarantine=quarantine,mode="VERIFIED_SNAPSHOT"}
end
local function writeUserSampleIndex(rows,expectedRaw,deferBackup)
 local out={};for _,r in ipairs(rows or{})do out[#out+1]=table.concat({esc(r.path),esc(r.title),tostring(r.size or 0),tostring(r.modified or 0)},"\t")end
 local key=M.USER_SAMPLE_INDEX_KEY;local data=table.concat(out,"\n")..(#out>0 and"\n"or"")
 local prior,problem=readUserSampleIndexRaw();if problem then return nil,problem end
 if prior~=expectedRaw then return nil,"My Samples index changed; reopen the sample browser before editing"end
 local ok,e=cacheWrite(key,data)
 local observed,afterProblem=readUserSampleIndexRaw()
 if ok and not afterProblem and observed==data then
  if not deferBackup then M._snapshotVerifiedSampleIndex(data)end
  return true,nil,data
 end
 -- Restore only the bytes that our own failed write left behind. Never
 -- overwrite an out-of-band writer's newer change during failure recovery.
 -- Only undo our exact attempted bytes. If the backend returned different
 -- bytes, a concurrent writer may own them; restoring prior would lose data.
 if not afterProblem and observed==data and observed~=prior then
  local newest,checkProblem=readUserSampleIndexRaw()
  if not checkProblem and newest==data then
   if prior==nil then cacheDelete(key)else cacheWrite(key,prior)end
  end
 end
 local latest,latestProblem=readUserSampleIndexRaw()
 local suffix=(latestProblem or latest~=prior) and"; rollback incomplete"or""
 return nil,tostring(e or"My Samples index verification failed")..suffix
end
function M.listUserSamples() local rows,problem=readUserSampleIndex();return rows or{},problem end
local function registerUserSample(path,title,size,deferBackup)
 local rows,problem,snapshot=readUserSampleIndex();if problem then return nil,problem end
 local found=false;for _,r in ipairs(rows)do if r.path==path then r.title=title or r.title;r.size=size or r.size;r.modified=now();found=true end end
 if not found then rows[#rows+1]={path=path,title=title or path,size=size or 0,modified=now()}end
 local ok,e=writeUserSampleIndex(rows,snapshot,deferBackup);if not ok then return nil,e end;return path
end
-- Hidden take lanes and stored freeze sources also own sample references.
-- This scan is shared by transfer, collision remapping and deletion guards.
function M._visitStoredSampleLanes(p,visit)
 for _,take in ipairs(p and p.takes or {})do
  for _,lane in ipairs(take.state and take.state.lanes or {})do visit(lane) end
 end
 for _,tr in ipairs(p and p.tracks or {})do
  if tr.frozen and type(tr.freezeSource)=="table" then
   for _,pat in ipairs(tr.freezeSource.patterns or {})do
    for _,lane in ipairs(pat.lanes or {})do visit(lane) end
   end
  end
 end
end
local function referencedUserSamplePaths(p,legacy,excludeStored)
 local set,out={},{}
 local function add(path)
  if userSampleKey(path) and not set[path] then set[path]=true;out[#out+1]=path end
 end
 for _,tr in ipairs(p and p.tracks or{})do
  for _,pat in ipairs(tr.patterns or{})do for _,lane in ipairs(pat.lanes or{})do add(lane.sample) end end
  if not legacy then for _,zone in ipairs(tr.multisampler and tr.multisampler.zones or{})do add(zone.sample) end end
 end
 for _,clip in ipairs(p and p.audioClips or{})do add(clip.sample) end
 if not legacy then add(p and p.master and p.master.referenceSample) end
 if not legacy and not excludeStored then
  M._visitStoredSampleLanes(p,function(lane)add(lane.sample)end)
 end
 table.sort(out);return out
end
function M.projectUserSamples(p) return referencedUserSamplePaths(p) end
local validateWavBytes
local function rewriteAssetRefs(p,oldPath,newPath)
 local n=0
 local function replace(row,key)
  if row and row[key]==oldPath then row[key]=newPath;n=n+1 end
 end
 for _,tr in ipairs(p.tracks or{})do
  for _,pat in ipairs(tr.patterns or{})do for _,lane in ipairs(pat.lanes or{})do replace(lane,"sample") end end
  for _,zone in ipairs(tr.multisampler and tr.multisampler.zones or{})do replace(zone,"sample") end
 end
 for _,clip in ipairs(p.audioClips or{})do replace(clip,"sample") end
 replace(p.master,"referenceSample")
 M._visitStoredSampleLanes(p,function(lane)replace(lane,"sample")end)
 return n
end
local function embeddedAssetBytes(a)
 if type(a)~="table"then return nil end;if type(a.bytes)=="string"then return a.bytes end;if tostring(a.encoding or""):lower()=="base64"and type(a.data)=="string"then return base64Decode(a.data)end;return nil
end
local function restoreEmbeddedAssets(p,assets)
 -- Pass290: use a single verified-index snapshot for this multi-asset import.
 -- Intermediate rows are not durable recovery candidates until all WAVs commit.
 -- Portable import must be all-or-error: a later storage failure must not
 -- publish earlier sample-library entries from a project that never imported.
 local restored,remapped=0,0
 local _,indexProblem,priorIndex=readUserSampleIndex()
 if indexProblem then return nil,nil,indexProblem end
 local created={}
 -- Remember only index snapshots from our successful writes. The cache does
 -- not offer an atomic compare-and-swap; if another writer's bytes appear,
 -- preserve the index AND recoverable audio rather than claiming ownership.
 local lastOwnedIndex=priorIndex
 local function rememberIndex()
  local raw,problem=readUserSampleIndexRaw()
  if problem then return nil,problem end
  lastOwnedIndex=raw;return true
 end
 local needed={};for _,path in ipairs(referencedUserSamplePaths(p))do needed[path]=true end
 local function abort(reason)
  local current,problem=readUserSampleIndexRaw()
  if problem or current~=lastOwnedIndex then
   M._sampleCache=nil
   return nil,nil,tostring(reason).."; incomplete cleanup: sample index changed or became unreadable; imported audio and newer index preserved for recovery"
  end
  local errors={}
  for i=#created,1,-1 do
   local rows,indexError,observed=readUserSampleIndex()
   if indexError or observed~=lastOwnedIndex then
    errors[#errors+1]="sample index changed or became unreadable during cleanup; remaining audio preserved"
    break
   end
   local key=created[i]
   local samplePath="mod_cache/rave_fx/"..key
   local removedRow=false
   for j=#rows,1,-1 do
    if rows[j].path==samplePath then table.remove(rows,j);removedRow=true end
   end
   local itemSnapshot=lastOwnedIndex
   if removedRow then
    -- Withdraw each entry BEFORE removing its WAV. If a subsequent primary
    -- delete fails, restore only our own index update, leaving the WAV in
    -- the browser. Previously a mid-loop failure kept stale rows pointing
    -- at samples that had already been physically deleted.
    local indexed,indexWriteError,owned=writeUserSampleIndex(rows,lastOwnedIndex,true)
    if not indexed then
     errors[#errors+1]="sample library update failed before audio cleanup: "..tostring(indexWriteError)
     break
    end
    lastOwnedIndex=owned
   end
   local safeIndex,checkProblem=readUserSampleIndexRaw()
   if checkProblem or safeIndex~=lastOwnedIndex then
    errors[#errors+1]="sample index changed before audio cleanup; remaining WAVs preserved"
    break
   end
   local ok,why=userSampleDeleteStored(key)
   if not ok then
    if removedRow then
     local latest,readProblem=readUserSampleIndexRaw()
     if not readProblem and latest==lastOwnedIndex then
      if itemSnapshot==nil then cacheDelete(M.USER_SAMPLE_INDEX_KEY)
      else cacheWrite(M.USER_SAMPLE_INDEX_KEY,itemSnapshot)end
     end
     local restored,restoreProblem=readUserSampleIndexRaw()
     if restoreProblem or restored~=itemSnapshot then
      errors[#errors+1]="sample library recovery failed for "..samplePath.."; WAV preserved but row may need repair"
     else
      lastOwnedIndex=itemSnapshot
     end
    end
    errors[#errors+1]=tostring(why or"sample cleanup failed").." at "..samplePath
    break
   end
  end
  -- Restore the index only when its bytes still match our last known write.
  -- If any sample deletion failed, retain the index for discovery/recovery.
  if #errors==0 then
   local observed,readProblem=readUserSampleIndexRaw()
   if readProblem or observed~=lastOwnedIndex then
    errors[#errors+1]="sample index changed during cleanup; newer index preserved"
   elseif observed~=priorIndex then
    if priorIndex==nil then cacheDelete(M.USER_SAMPLE_INDEX_KEY)
    else cacheWrite(M.USER_SAMPLE_INDEX_KEY,priorIndex)end
    local verified,verifyProblem=readUserSampleIndexRaw()
    if verifyProblem or verified~=priorIndex then errors[#errors+1]="sample index rollback failed"end
   end
  else
   errors[#errors+1]="remaining imported audio kept in sample library for recovery"
  end
  M._sampleCache=nil
  if #errors>0 then return nil,nil,tostring(reason).."; incomplete cleanup: "..table.concat(errors,"; ")end
  return nil,nil,reason
 end
 for _,a in ipairs(assets or{})do
  local old=tostring(a.path or"");local key=userSampleKey(old)
  -- A package may carry stale extra assets; do not silently import audio
  -- that the project does not reference (and did not preflight).
  if needed[old] and key then
   local bytes=embeddedAssetBytes(a)
   local existing=userSampleReadAll(key)
   local title=a.title or old:match("([^/]+)%.wav$")or"USER SAMPLE"
   if (existing and existing~=bytes) or (not existing and cacheRead(key)~=nil) then
    local imported,why,wasCreated=M.importUserSample(tostring(title).." IMPORT.wav",bytes,true)
    if not imported then return abort("Embedded asset restore failed: "..tostring(why))end
    if wasCreated then created[#created+1]=userSampleKey(imported)end
    local remembered,re=rememberIndex();if not remembered then return abort("Embedded asset index unreadable: "..tostring(re))end
    remapped=remapped+rewriteAssetRefs(p,old,imported)
   elseif not existing then
    local ok,why=userSampleWriteChunked(key,bytes)
    if not ok then return abort("Embedded asset restore failed: "..tostring(why))end
    created[#created+1]=key
    local registered,re=registerUserSample(old,title,#bytes,true)
    if not registered then return abort("Embedded asset index failed: "..tostring(re))end
    local remembered,rememberError=rememberIndex();if not remembered then return abort("Embedded asset index unreadable: "..tostring(rememberError))end
    restored=restored+1
   else
    local registered,re=registerUserSample(old,title,#bytes,true)
    if not registered then return abort("Embedded asset index failed: "..tostring(re))end
    local remembered,rememberError=rememberIndex();if not remembered then return abort("Embedded asset index unreadable: "..tostring(rememberError))end
   end
  end
 end
 M._snapshotVerifiedSampleIndex(lastOwnedIndex)
 return restored,remapped
end
local function validatePortableAssets(p,assets,completeRoles,storedRoles)
 local needed=referencedUserSamplePaths(p)
 if #needed==0 then return true end
 local want={};for _,path in ipairs(needed)do want[path]=true end
 local seen={};local totalBytes=0
 for _,a in ipairs(assets or{})do
  if type(a)=="table"and want[a.path]then
   if seen[a.path]then return nil,"Duplicate embedded user asset: "..tostring(a.path)end
   local bytes=embeddedAssetBytes(a)
   if not bytes or not validateWavBytes(bytes) then return nil,"Invalid embedded user asset: "..tostring(a.path)end
   if a.size~=nil and tonumber(a.size)~=#bytes then return nil,"Embedded user asset size mismatch: "..tostring(a.path)end
   if #bytes>32*1024*1024 then return nil,"Embedded user asset exceeds 32 MB sample limit: "..tostring(a.path)end
   totalBytes=totalBytes+#bytes
   if totalBytes>96*1024*1024 then return nil,"Embedded user assets exceed 96 MB project limit"end
   seen[a.path]=true
  end
 end
 -- Older version-3 packages did not include take-only recordings.
 local required=completeRoles and (storedRoles and needed or referencedUserSamplePaths(p,false,true)) or referencedUserSamplePaths(p,true)
 for _,path in ipairs(required)do if not seen[path]then return nil,"Missing embedded user asset: "..tostring(path)end end
 return true
end
function M.exportProjectPackage(p)
 local ok,e=M.validate(p);if not ok then return nil,e end
 -- Pass291: a synchronous export otherwise materializes every WAV and its
 -- Base64 copy before discovering the published 96 MB aggregate ceiling.
 -- Read the authoritative index once; reject known impossible sizes before
 -- opening a single chunk, while still checking actual bytes while reading.
 local paths=referencedUserSamplePaths(p)
 local indexed={};local estimated=0;local indexSnapshot=nil;local planned={}
 local function sampleFingerprint(row)
  return table.concat({tostring(row.title),tostring(row.size),tostring(row.modified)},"\0")
 end
 local function assertCatalogStable()
  if not next(planned)then return true end
  local current,problem=readUserSampleIndexRaw()
  if problem then return nil,"Sample library changed during export; retry with current recordings"end
  if current==indexSnapshot then return true end
  local rows,readProblem=readUserSampleIndex()
  if readProblem then return nil,"Sample library changed during export; retry with current recordings"end
  local matching={};for _,row in ipairs(rows)do if planned[row.path] then matching[row.path]=sampleFingerprint(row)end end
  for path,fp in pairs(planned)do if matching[path]~=fp then
   return nil,"Sample library changed during export; retry with current recordings"
  end end
  -- Only unrelated sample rows changed. A detached portable project may
  -- still finish with its own referenced, verified audio intact.
  indexSnapshot=current
  return true
 end
 if #paths>0 then
  local rows,problem,raw=readUserSampleIndex();if problem then return nil,problem end
  indexSnapshot=raw
  for _,row in ipairs(rows)do indexed[row.path]=row end
  for _,path in ipairs(paths)do if indexed[path]then planned[path]=sampleFingerprint(indexed[path])end end
  for _,path in ipairs(paths)do
   local row=indexed[path];local size=row and tonumber(row.size)
   if size then
    estimated=estimated+size
    if estimated>96*1024*1024 then return nil,"Embedded user samples exceed 96 MB project limit (indexed preflight)"end
    if size>32*1024*1024 then return nil,"User sample exceeds 32 MB import limit (indexed preflight): "..path end
   end
  end
 end
 local copy=M._copyLiveProject(M._editableProjectView(p));copy._autosaveClock=nil
 local assets={};local total=0
 for _,path in ipairs(paths)do
  local stable,ce=assertCatalogStable();if not stable then return nil,ce end
  local key=userSampleKey(path)
  local bytes=key and userSampleReadAll(key)or nil
  stable,ce=assertCatalogStable();if not stable then return nil,ce end
  if type(bytes)~="string" then return nil,"User sample unavailable or corrupt: "..tostring(path)end
  total=total+#bytes
  if total>96*1024*1024 then return nil,"Embedded user samples exceed 96 MB project limit"end
  local row=indexed[path]
  local title=row and row.title or path:match("([^/]+)%.wav$")or"USER SAMPLE"
  assets[#assets+1]={path=path,title=title,encoding="base64",data=base64Encode(bytes),size=#bytes}
 end
 local stable,ce=assertCatalogStable();if not stable then return nil,ce end
 return M._guardedSerialize({kind="POKE_RAVE_PRBEAT",packageVersion=M.PROJECT_PACKAGE_VERSION,embedsMasterReferenceAndZones=true,embedsTakeSources=true,project=copy,embeddedAssets=assets})
end
-- Pass312: imported .prbeat assets are a *dense sequence* of records.
-- Lua's # and ipairs on sparse or non-array tables are ambiguous, while a
-- string may be iterated by mistake and crash the native Beat Maker screen.
-- Legitimate extra records remain allowed for backward-compatible inspection;
-- the importer restores only the paths actually referenced by the project.
function M._checkedPortableAssetList(value)
 if value==nil then return {} end
 if type(value)~="table"then return nil,"Malformed embedded asset manifest"end
 local count=0
 for key,asset in pairs(value)do
  if type(key)~="number" or key%1~=0 or key<1 or key>4096 or type(asset)~="table"then
   return nil,"Malformed embedded asset manifest"
  end
  count=count+1
 end
 for i=1,count do if type(value[i])~="table"then return nil,"Sparse embedded asset manifest"end end
 return value
end
-- Pass317: do not present unsupported or malformed imported projects as
-- selectable. Validate on a detached preview before the user begins import.
function M.inspectProjectData(raw)
 local root,e=deserialize(raw);if not root then return nil,e end
 local p=root;local kind="legacy";local packageVersion=0;local embedded=0
 if root.kind=="POKE_RAVE_PRBEAT"then
  kind="package";packageVersion=tonumber(root.packageVersion or 0)
  if packageVersion~=2 and packageVersion~=M.PROJECT_PACKAGE_VERSION then
   return nil,"Unsupported .prbeat package version"
  end
  p=root.project
  local assets,ae=M._checkedPortableAssetList(root.embeddedAssets)
  if not assets then return nil,ae end
  embedded=#assets
 end
 if type(p)~="table"then return nil,"Project package has no project"end
 local originalFormat=tonumber(p.formatVersion)or 0
 local preview,problem=M._guardedProjectMigration(deepcopy(p))
 if not preview then return nil,problem end
 return {kind=kind,packageVersion=packageVersion,formatVersion=originalFormat,title=preview.title,id=preview.id,embeddedAssets=embedded}
end
function M.importProjectData(raw,opts)
 local root,e=deserialize(raw);if not root then return nil,e end;local p=root;local assets=nil;local packageVersion=0;if root.kind=="POKE_RAVE_PRBEAT"then packageVersion=tonumber(root.packageVersion or 0);if packageVersion~=2 and packageVersion~=M.PROJECT_PACKAGE_VERSION then return nil,"Unsupported .prbeat package version"end;p=root.project;local manifest,me=M._checkedPortableAssetList(root.embeddedAssets);if not manifest then return nil,me end;assets=manifest end;if type(p)~="table"then return nil,"Project package has no project"end
 -- Pass307: validate the untrusted embedded project before attempting any
 -- asset restoration, ID reassignment or cache write. A nested malformed
 -- structure is a user-facing import error, not an uncaught Lua exception.
 p,e=M._guardedProjectMigration(p);if not p then return nil,e end
 opts=opts or {};local restored,remapped=0,0
 if assets and opts.restoreAssets~=false then
  local validAssets,ae=validatePortableAssets(p,assets,root.embedsMasterReferenceAndZones==true,root.embedsTakeSources==true);if not validAssets then return nil,ae end
  restored,remapped,ae=restoreEmbeddedAssets(p,assets);if restored==nil then return nil,ae end
 end
 if opts.copy or cacheRead(projectKey(p.id)) then local id,idError=M._freshProjectId(p.id);if not id then return nil,idError end;p.id=id;p.title=(p.title.." IMPORT"):sub(1,96);p.created=now();p.recoveryVersion=0 end;p.modified=now();p.undo={};p.redo={};p.dirty=true;local report={packageVersion=packageVersion,embeddedAssets=assets and#assets or 0,restoredAssets=restored,remappedAssets=remapped,missingAssets=#M.missingAssets(p)};return p,nil,report
end
local function writeAutosaveSnapshot(p)
 local pointer=M.PROJECT_ROOT..p.id..".autosave.latest";local previousPointer=cacheRead(pointer)
 local latest=M._checkedRecoveryGeneration(previousPointer)
 if not latest then return nil,"Invalid autosave recovery pointer; previous saves preserved"end
 if latest>=M.MAX_RECOVERY_GENERATION then return nil,"Autosave recovery counter limit reached"end
 local gen=latest+1;local slot=((gen-1)%(M.AUTOSAVE_KEEP or 5))+1
 local copy=M._copyLiveProject(p);copy._autosaveClock=nil;copy._autosaveGeneration=gen;copy.modified=now()
 local raw,serializeError=M._guardedSerialize(copy);if not raw then return nil,serializeError end
 local key=M.PROJECT_ROOT..p.id..".autosave."..slot..".lua";local tmp=key..".tmp";local previousSlot=cacheRead(key)
 local function restore(key,prior)
  if cacheRead(key)~=prior then if prior==nil then cacheDelete(key)else cacheWrite(key,prior)end end
  return cacheRead(key)==prior
 end
 local ok,e=cacheWrite(tmp,raw)
 if not ok or cacheRead(tmp)~=raw then cacheDelete(tmp);return nil,"Autosave temporary write failed: "..tostring(e or"verification mismatch")end
 ok,e=cacheWrite(key,raw)
 if not ok or cacheRead(key)~=raw then restore(key,previousSlot);cacheDelete(tmp);return nil,"Autosave snapshot write failed: "..tostring(e or"verification mismatch")end
 ok,e=cacheWrite(pointer,tostring(gen))
 if not ok or cacheRead(pointer)~=tostring(gen) then
  local pointerRestored=restore(pointer,previousPointer)
  if pointerRestored then restore(key,previousSlot)end
  cacheDelete(tmp)
  return nil,"Autosave recovery pointer failed: "..tostring(e or"verification mismatch")
 end
 cacheDelete(tmp);return gen
end
function M.autosave(p,dt)
 local settings=M.loadSettings();if settings.autoSave==false then return false end
 p._autosaveClock=(p._autosaveClock or 0)+(tonumber(dt) or 0)
 -- Keep elapsed time, but publish only after the gesture commits or
 -- cancels. A held fader must not overwrite a saved mix mid-drag.
 if SNAPSHOT_LOCK[p] then return false end
 -- A primary save can be durable while its library index remains uncommitted.
 -- Keep the honest clean/dirty state but retry library registration automatically.
 if p._libraryIndexPending and not p.dirty and p._autosaveClock>=M.AUTOSAVE_SECONDS then
  p._autosaveClock=0;local ok,e=M.save(p,false)
  if ok then p._autosaveError=nil;return true end
  p._autosaveError=e;return nil,e
 end
 if p.dirty and p._autosaveClock>=M.AUTOSAVE_SECONDS then p._autosaveClock=0;local gen,se=writeAutosaveSnapshot(p);if not gen then p._autosaveError=se;return nil,se end;local ok,e=M.save(p,false);if ok then p._autosavedAt=now();p._autosaveGeneration=gen;p._autosaveError=nil;return true end;p._autosaveError=e;return nil,e end;return false
end
local function snapshot(p,label)
 if SNAPSHOT_LOCK[p] then p._changeSerial=(tonumber(p._changeSerial) or 0)+1;p.dirty=true;return false end
 p.undo=p.undo or {};p.redo=p.redo or {};local copy=M._copyLiveProject(p);p.undo[#p.undo+1]={label=label or "Edit",state=copy};if #p.undo>64 then table.remove(p.undo,1) end;for i=#p.redo,1,-1 do p.redo[i]=nil end;p._changeSerial=(tonumber(p._changeSerial) or 0)+1;p.dirty=true;return true
end
function M.beginEdit(p,label) snapshot(p,label);return true end
-- A cancelled drag is not an Undo. Remember only the references that
-- opening an edit will displace. Cancellation restores the exact redo
-- branch and the oldest item of a full undo stack.
function M._gestureCheckpoint(p,owner)
 local token={owner=owner or true,redo={}}
 if p.undo and #p.undo>=64 then token.oldest=p.undo[1] end
 for i,entry in ipairs(p.redo or {})do token.redo[i]=entry end
 return token
end
function M.beginGesture(p,label,owner)
 if SNAPSHOT_LOCK[p]then return false end
 local token=M._gestureCheckpoint(p,owner)
 snapshot(p,label or "Gesture")
 token.entry=p.undo[#p.undo]
 SNAPSHOT_LOCK[p]=token
 return true
end
function M.endGesture(p,owner)
 local token=SNAPSHOT_LOCK[p]
 if owner~=nil and (not token or token.owner~=owner)then return false end
 SNAPSHOT_LOCK[p]=nil;return true
end
local function restoreInto(p,state)
 -- Library favorites are independent of edits to the song.
 local favorite=p.favorites
 -- A song edit cannot rewind persistence, retry or autosave metadata.
 local modified,revision,generation=p.modified,p._saveRevision,p.recoveryVersion
 local clock,saved,auto=p._autosaveClock,p._autosavedAt,p._autosaveGeneration
 local pending,problem=p._libraryIndexPending,p._autosaveError
 local undo,redo=p.undo,p.redo;local serial=tonumber(p._changeSerial)or 0;for k in pairs(p) do if k~="undo" and k~="redo" then p[k]=nil end end;for k,v in pairs(deepcopy(state)) do if k~="undo" and k~="redo" then p[k]=v end end;p.undo=undo;p.redo=redo;p._changeSerial=math.max(serial,tonumber(p._changeSerial)or 0)+1;p.dirty=true
 p.favorites=favorite
 p.modified,p._saveRevision,p.recoveryVersion=modified,revision,generation
 p._autosaveClock,p._autosavedAt,p._autosaveGeneration=clock,saved,auto
 p._libraryIndexPending,p._autosaveError=pending,problem
end
function M.cancelGesture(p,owner)
 local token=SNAPSHOT_LOCK[p]
 if not token or not token.entry or (owner~=nil and token.owner~=owner) then return false end
 if not p.undo or p.undo[#p.undo]~=token.entry then return false,"Edit history changed" end
 local before=table.remove(p.undo).state
 SNAPSHOT_LOCK[p]=nil
 restoreInto(p,before)
 p.dirty=before.dirty
 if token.oldest then table.insert(p.undo,1,token.oldest) end
 for i,entry in ipairs(token.redo)do p.redo[i]=entry end
 return true
end
-- Run a compound grid edit before publishing its single undo entry. Recording
-- history only on success preserves redo and a full 64-entry undo stack on failure.
function M.applyGridEdit(p,label,edit,keepOpen)
 if not p or SNAPSHOT_LOCK[p] then return false,"Another edit owns the project" end
 local source={}
 for k,v in pairs(p) do if k~="undo" and k~="redo" then source[k]=v end end
 local before=deepcopy(source)
 local token=keepOpen and M._gestureCheckpoint(p) or {owner=true}
 SNAPSHOT_LOCK[p]=token
 local called,result,reason=pcall(edit)
 if not called or not result then
  SNAPSHOT_LOCK[p]=nil
  restoreInto(p,before)
  p._changeSerial=before._changeSerial;p.dirty=before.dirty
  return false,called and reason or result
 end
 if not keepOpen then SNAPSHOT_LOCK[p]=nil end
 p.undo=p.undo or {};p.redo=p.redo or {}
 before.undo={};before.redo={}
 p.undo[#p.undo+1]={label=label,state=before}
 if keepOpen then token.entry=p.undo[#p.undo] end
 if #p.undo>64 then table.remove(p.undo,1) end
 for i=#p.redo,1,-1 do p.redo[i]=nil end
 return result
end
function M.undo(p)
 if SNAPSHOT_LOCK[p] then return false,"ACTIVE EDIT / FINISH BEFORE UNDO" end
 local e=table.remove(p.undo or {});if not e then return false end;local cur=M._copyLiveProject(p);p.redo[#p.redo+1]={label=e.label,state=cur};restoreInto(p,e.state);return true
end
function M.redo(p)
 if SNAPSHOT_LOCK[p] then return false,"ACTIVE EDIT / FINISH BEFORE REDO" end
 local e=table.remove(p.redo or {});if not e then return false end;local cur=M._copyLiveProject(p);p.undo[#p.undo+1]={label=e.label,state=cur};restoreInto(p,e.state);return true
end
local function trackById(p,id) for _,t in ipairs(p.tracks or {}) do if t.id==id then return t end end end
local function effectTarget(p,targetType,targetId)
 targetType=tostring(targetType or"track"):lower();if targetType=="bus"then local b=p.buses and p.buses[tostring(targetId or"")];return b,"bus"end;return trackById(p,targetId),"track"
end
local function normalizeEffectEntry(fx)
 fx=deepcopy(fx or{});if type(fx.id)~="string"or fx.id==""then fx.id=newId("fx")end;if fx.enabled==nil then fx.enabled=true else fx.enabled=fx.enabled~=false end;return fx
end
function M.effectById(p,targetType,targetId,effectId)
 local target=effectTarget(p,targetType,targetId);if not target then return nil end;for i,fx in ipairs(target.effects or{})do if fx.id==effectId then return fx,i,target end end;return nil
end
function M.addTrackEffect(p,trackId,fx)
 local tr=trackById(p,trackId);if not tr then return nil,"Track not found"end;snapshot(p,"Add Track Effect");tr.effects=tr.effects or{};local q=normalizeEffectEntry(fx);tr.effects[#tr.effects+1]=q;p.dirty=true;return q
end
function M.setEffectEnabled(p,targetType,targetId,effectId,enabled)
 local fx=M.effectById(p,targetType,targetId,effectId);if not fx then return nil,"Effect not found"end;snapshot(p,"Bypass Effect");fx.enabled=enabled~=false;p.dirty=true;return fx
end
function M.moveEffect(p,targetType,targetId,effectId,delta)
 local fx,i,target=M.effectById(p,targetType,targetId,effectId);if not fx then return nil,"Effect not found"end;local list=target.effects or{};local j=clamp(i+(tonumber(delta)or 0),1,#list);if j==i then return fx end;snapshot(p,"Move Effect");table.remove(list,i);table.insert(list,j,fx);p.dirty=true;return fx,j
end
function M.deleteEffect(p,targetType,targetId,effectId)
 local fx,i,target=M.effectById(p,targetType,targetId,effectId);if not fx then return nil,"Effect not found"end;snapshot(p,"Delete Effect");table.remove(target.effects,i);for _,m in ipairs(p.effectMacros or{})do for k=#(m.mappings or{}),1,-1 do local q=m.mappings[k];if q.kind=="effect"and q.targetType==targetType and q.targetId==targetId and q.effectId==effectId then table.remove(m.mappings,k)end end end;p.dirty=true;return true
end
M.EFFECT_MACRO_TEMPLATES={"FILTER","PUNCH","SPACE","GRIT"}
local function macroById(p,id)for _,m in ipairs(p.effectMacros or{})do if m.id==id then return m end end end
local function macroTargetControl(target,param,value)
 if param=="volume"then target.volume=value elseif param=="pan"then target.pan=value elseif param=="send.reverb"then target.sends=target.sends or{};target.sends.reverb=value elseif param=="send.delay"then target.sends=target.sends or{};target.sends.delay=value else return false end;return true
end
local function applyMacroMapping(p,q,value)
 local v=(tonumber(q.min)or 0)+((tonumber(q.max)or 1)-(tonumber(q.min)or 0))*clamp(value,0,1);if q.kind=="effect"then local fx=M.effectById(p,q.targetType,q.targetId,q.effectId);if not fx then return false end;fx[q.param]=v;return true end;local target=effectTarget(p,q.targetType,q.targetId);if not target then return false end;return macroTargetControl(target,q.param,v)
end
function M.listEffectMacros(p)return type(p)=="table"and(p.effectMacros or{})or{}end
function M.setEffectMacroValue(p,id,value)
 local m=macroById(p,id);if not m then return nil,"Macro not found"end;snapshot(p,"Effect Macro");m.value=clamp(value,0,1);local applied=0;for _,q in ipairs(m.mappings or{})do if applyMacroMapping(p,q,m.value)then applied=applied+1 end end;p.dirty=true;return m,applied
end
function M.addEffectMacroMapping(p,id,mapping)
 local m=macroById(p,id);if not m then return nil,"Macro not found"end;m.mappings=m.mappings or{};if#m.mappings>=12 then return nil,"Macro mapping limit reached"end;local q=deepcopy(mapping or{});q.kind=q.kind=="control"and"control"or"effect";q.targetType=q.targetType=="bus"and"bus"or"track";q.targetId=tostring(q.targetId or"");q.param=tostring(q.param or"");q.min=tonumber(q.min)or 0;q.max=tonumber(q.max)or 1;if q.targetId==""or q.param==""then return nil,"Invalid macro mapping"end;if q.kind=="effect"and(tostring(q.effectId or"")=="")then return nil,"Invalid effect mapping"end;for _,e in ipairs(m.mappings)do if e.kind==q.kind and e.targetType==q.targetType and e.targetId==q.targetId and e.effectId==q.effectId and e.param==q.param then snapshot(p,"Update Macro Mapping");e.min,e.max=q.min,q.max;applyMacroMapping(p,e,m.value);p.dirty=true;return e end end;snapshot(p,"Add Macro Mapping");m.mappings[#m.mappings+1]=q;applyMacroMapping(p,q,m.value);p.dirty=true;return q
end
function M.removeEffectMacroMapping(p,id,index)
 local m=macroById(p,id);index=math.floor(tonumber(index)or 0);if not m or index<1 or index>#(m.mappings or{})then return nil,"Macro mapping not found"end;snapshot(p,"Remove Macro Mapping");table.remove(m.mappings,index);p.dirty=true;return true
end
function M.renameEffectMacro(p,id,name)
 local m=macroById(p,id);name=tostring(name or""):gsub("[%c]"," "):gsub("^%s+",""):gsub("%s+$",""):sub(1,48);if not m then return nil,"Macro not found"end;if name==""then return nil,"Macro name is empty"end;snapshot(p,"Rename Effect Macro");m.name=name;p.dirty=true;return m
end
function M.duplicateEffectMacro(p,id)
 p.effectMacros=p.effectMacros or{};if#p.effectMacros>=8 then return nil,"Effect macro limit reached"end;local m=macroById(p,id);if not m then return nil,"Macro not found"end;snapshot(p,"Duplicate Effect Macro");local q=deepcopy(m);q.id=newId("macro");q.name=(q.name.." COPY"):sub(1,48);p.effectMacros[#p.effectMacros+1]=q;p.dirty=true;return q
end
function M.deleteEffectMacro(p,id)
 for i,m in ipairs(p.effectMacros or{})do if m.id==id then snapshot(p,"Delete Effect Macro");table.remove(p.effectMacros,i);p.dirty=true;return true end end;return nil,"Macro not found"
end
local function effectRackById(p,id)for _,r in ipairs((p and p.effectRacks)or{})do if r.id==id then return r end end end
function M.listEffectRacks(p)return type(p)=="table"and(p.effectRacks or{})or{}end
function M.saveEffectRack(p,targetType,targetId,name)
 p.effectRacks=p.effectRacks or{};if#p.effectRacks>=16 then return nil,"Effect rack limit reached"end
 local target=effectTarget(p,targetType,targetId);if not target then return nil,"Rack target is unavailable"end
 local effects=target.effects or{};if#effects==0 then return nil,"No effects to save"end
 name=tostring(name or"FX RACK"):gsub("[%c]"," "):gsub("^%s+",""):gsub("%s+$",""):sub(1,48);if name==""then name="FX RACK"end
 snapshot(p,"Save Effect Rack");local stored={};for _,fx in ipairs(effects)do local q=deepcopy(fx);q.id=nil;stored[#stored+1]=q end
 local rack={id=newId("rack"),name=name,effects=stored};p.effectRacks[#p.effectRacks+1]=rack;p.dirty=true;return rack
end
function M.applyEffectRack(p,rackId,targetType,targetId,opts)
 local rack=effectRackById(p,rackId);local target=effectTarget(p,targetType,targetId);if not rack then return nil,"Effect rack not found"end;if not target then return nil,"Rack target is unavailable"end
 opts=opts or{};snapshot(p,"Apply Effect Rack");target.effects=target.effects or{}
 if opts.replace==true then
  local removed={};for _,fx in ipairs(target.effects)do if fx.id then removed[fx.id]=true end end
  target.effects={};for _,m in ipairs(p.effectMacros or{})do for i=#(m.mappings or{}),1,-1 do local q=m.mappings[i];if q.kind=="effect"and q.targetType==targetType and q.targetId==targetId and removed[q.effectId]then table.remove(m.mappings,i)end end end
 end
 local added={};for _,fx in ipairs(rack.effects or{})do local q=normalizeEffectEntry(fx);q.id=newId("fx");target.effects[#target.effects+1]=q;added[#added+1]=q end
 p.dirty=true;return added,rack
end
function M.deleteEffectRack(p,rackId)
 for i,r in ipairs(p.effectRacks or{})do if r.id==rackId then snapshot(p,"Delete Effect Rack");table.remove(p.effectRacks,i);p.dirty=true;return true end end
 return nil,"Effect rack not found"
end
local SMART_MACRO_SPECS={
 FILTER={effects={{type="lowpass",defaults={cutoff=6500},maps={{"cutoff",500,16000}}}}},
 PUNCH={effects={{type="compressor",defaults={threshold=-10,ratio=2.5,attack=.02,release=.15,makeup=0},maps={{"threshold",-6,-24},{"ratio",1.4,4.2},{"makeup",0,2}}}}},
 SPACE={effects={{type="chorus",defaults={rate=.7,depth=.3,mix=.2},maps={{"depth",.1,.82},{"mix",.05,.58}}}},controls={{"send.reverb",0,.62},{"send.delay",0,.34}}},
 GRIT={effects={{type="saturation",defaults={amount=.25},maps={{"amount",0,.9}}},{type="distortion",defaults={drive=1},maps={{"drive",.8,3.5}}}}},
}
function M.createSmartEffectMacro(p,targetType,targetId,template,name)
 p.effectMacros=p.effectMacros or{};if#p.effectMacros>=8 then return nil,"Effect macro limit reached"end;template=tostring(template or"FILTER"):upper();local spec=SMART_MACRO_SPECS[template];if not spec then return nil,"Unknown macro template"end;local target=effectTarget(p,targetType,targetId);if not target then return nil,"Macro target is unavailable"end;snapshot(p,"Create Smart Effect Macro");target.effects=target.effects or{};target.sends=target.sends or{reverb=0,delay=0};local m={id=newId("macro"),name=tostring(name or template):sub(1,48),value=.5,mappings={}};for _,es in ipairs(spec.effects or{})do local fx=nil;for _,candidate in ipairs(target.effects)do if tostring(candidate.type or""):lower()==es.type then fx=candidate;break end end;if not fx then fx=normalizeEffectEntry(es.defaults);fx.type=es.type;target.effects[#target.effects+1]=fx elseif type(fx.id)~="string"or fx.id==""then fx.id=newId("fx")end;if fx.enabled==nil then fx.enabled=true end;for _,mp in ipairs(es.maps or{})do m.mappings[#m.mappings+1]={kind="effect",targetType=targetType,targetId=targetId,effectId=fx.id,param=mp[1],min=mp[2],max=mp[3]}end end;for _,mp in ipairs(spec.controls or{})do m.mappings[#m.mappings+1]={kind="control",targetType=targetType,targetId=targetId,param=mp[1],min=mp[2],max=mp[3]}end;p.effectMacros[#p.effectMacros+1]=m;for _,q in ipairs(m.mappings)do applyMacroMapping(p,q,m.value)end;p.dirty=true;return m
end
local function patternById(t,id) for _,q in ipairs(t and t.patterns or {}) do if q.id==id then return q end end end
local function laneById(pat,id) for _,q in ipairs(pat and pat.lanes or {}) do if q.id==id then return q end end end
local function cleanLibraryName(name,fallback)
 name=tostring(name or fallback or "PRESET"):gsub("^%s+",""):gsub("%s+$",""):gsub("%s+"," "):sub(1,32)
 return name~=""and name or(fallback or"PRESET")
end
function M.listGrooveTemplates(p)
 local out={};for _,q in ipairs(M.GROOVE_PRESETS or{})do out[#out+1]=deepcopy(q)end
 for _,q in ipairs(type(p)=="table"and p.grooveTemplates or{})do local c=deepcopy(q);c.custom=true;out[#out+1]=c end
 return out
end
function M.saveGrooveTemplate(p,trackId,patternId,name)
 local tr=trackById(p,trackId);local pat=patternById(tr,patternId);if not pat then return nil,"Pattern not found"end
 p.grooveTemplates=p.grooveTemplates or{};name=cleanLibraryName(name,"MY GROOVE")
 local existing=nil;for _,q in ipairs(p.grooveTemplates)do if q.name==name then existing=q;break end end
 if not existing and #p.grooveTemplates>=8 then return nil,"Project groove library is full"end
 snapshot(p,"Save Groove Template")
 local q=existing or{id=newId("groove")};q.name=name;q.swing=clamp(pat.swing or 0,-1,1);q.groove=clamp(pat.groove or 0,-1,1);q.timingHumanize=clamp(pat.timingHumanize or 0,0,1);q.velocityHumanize=clamp(pat.velocityHumanize or 0,0,1)
 if not existing then p.grooveTemplates[#p.grooveTemplates+1]=q end;return q
end
function M.applyGrooveTemplate(p,trackId,patternId,idOrIndex)
 local tr=trackById(p,trackId);local pat=patternById(tr,patternId);if not pat then return nil,"Pattern not found"end
 local rows=M.listGrooveTemplates(p);local q=type(idOrIndex)=="number"and rows[idOrIndex]or nil
 if not q then for _,v in ipairs(rows)do if v.id==idOrIndex then q=v;break end end end;if not q then return nil,"Groove not found"end
 snapshot(p,"Apply Groove Template");pat.swing=clamp(q.swing or 0,-1,1);pat.groove=clamp(q.groove or 0,-1,1);pat.timingHumanize=clamp(q.timingHumanize or 0,0,1);pat.velocityHumanize=clamp(q.velocityHumanize or 0,0,1);return q
end
function M.deleteGrooveTemplate(p,id)
 for i,q in ipairs(p.grooveTemplates or{})do if q.id==id then snapshot(p,"Delete Groove Template");table.remove(p.grooveTemplates,i);return true end end;return nil,"Custom groove not found"
end
local function captureMixState(p)
 local state={tracks={},buses={},master={gain=tonumber(p.master and p.master.gain)or 1}}
 for _,tr in ipairs(p.tracks or{})do state.tracks[tr.id]={volume=tr.volume or .82,pan=tr.pan or 0,mute=tr.mute==true,solo=tr.solo==true,bus=tr.bus or"MASTER",sends=deepcopy(tr.sends or{})}end
 for name,b in pairs(p.buses or{})do state.buses[name]={volume=b.volume or 1,pan=b.pan or 0,mute=b.mute==true,solo=b.solo==true,sends=deepcopy(b.sends or{})}end
 return state
end
function M.listMixSnapshots(p)return type(p)=="table"and(p.mixSnapshots or{})or{}end
function M.captureMixSnapshot(p,name)
 p.mixSnapshots=p.mixSnapshots or{};name=cleanLibraryName(name,"MIX SNAPSHOT")
 local existing=nil;for _,q in ipairs(p.mixSnapshots)do if q.name==name then existing=q;break end end
 if not existing and #p.mixSnapshots>=6 then return nil,"Mix snapshot limit reached"end
 snapshot(p,"Capture Mix Snapshot");local q=existing or{id=newId("mix")};q.name=name;q.state=captureMixState(p);q.created=now();if not existing then p.mixSnapshots[#p.mixSnapshots+1]=q end;return q
end
function M.applyMixSnapshot(p,idOrIndex)
 local q=type(idOrIndex)=="number"and(p.mixSnapshots or{})[idOrIndex]or nil;if not q then for _,v in ipairs(p.mixSnapshots or{})do if v.id==idOrIndex then q=v;break end end end
 if not(q and type(q.state)=="table")then return nil,"Mix snapshot not found"end;snapshot(p,"Apply Mix Snapshot")
 for _,tr in ipairs(p.tracks or{})do local s=q.state.tracks and q.state.tracks[tr.id];if s then tr.volume=clamp(s.volume or tr.volume or .82,0,1.5);tr.pan=clamp(s.pan or tr.pan or 0,-1,1);tr.mute=s.mute==true;tr.solo=s.solo==true;local restoredBus=tostring(s.bus or tr.bus or"MASTER");if restoredBus=="MASTER"or(p.buses and p.buses[restoredBus])then tr.bus=restoredBus end;tr.sends=deepcopy(s.sends or tr.sends or{})end end
 for name,s in pairs(q.state.buses or{})do local b=p.buses and p.buses[name];if b then b.volume=clamp(s.volume or b.volume or 1,0,1.5);b.pan=clamp(s.pan or b.pan or 0,-1,1);b.mute=s.mute==true;b.solo=s.solo==true;b.sends=deepcopy(s.sends or b.sends or{})end end
 p.master=p.master or{};if q.state.master then p.master.gain=clamp(q.state.master.gain or p.master.gain or 1,0,2)end;return q
end
function M.deleteMixSnapshot(p,id)
 for i,q in ipairs(p.mixSnapshots or{})do if q.id==id then snapshot(p,"Delete Mix Snapshot");table.remove(p.mixSnapshots,i);return true end end;return nil,"Mix snapshot not found"
end
local function fillTable(dst,src) dst=dst or {};for k,v in pairs(src or {})do if type(v)=="table"then dst[k]=fillTable(type(dst[k])=="table"and dst[k]or {},v)elseif dst[k]==nil then dst[k]=v end end;return dst end
function M.synthDefaults() return defaultSynth() end
function M.normalizeSynth(sy)
 sy=fillTable(sy or{},defaultSynth());sy.osc1=sy.osc1 or{};sy.osc2=sy.osc2 or{};sy.fm=sy.fm or{enabled=false,index=0,ratio=2}
 local allowed={sine=true,triangle=true,saw=true,square=true,pulse=true,wavetable=true};sy.osc1.wave=allowed[sy.osc1.wave]and sy.osc1.wave or"saw";sy.osc2.wave=allowed[sy.osc2.wave]and sy.osc2.wave or"saw"
 sy.osc1.wavetable=clamp(tonumber(sy.osc1.wavetable)or.5,0,1);sy.osc2.wavetable=clamp(tonumber(sy.osc2.wavetable)or.5,0,1);sy.osc1.pulseWidth=clamp(tonumber(sy.osc1.pulseWidth)or.5,.05,.95);sy.osc2.pulseWidth=clamp(tonumber(sy.osc2.pulseWidth)or.5,.05,.95);sy.osc1.level=clamp(tonumber(sy.osc1.level)or.8,0,1);sy.osc2.level=clamp(tonumber(sy.osc2.level)or.55,0,1)
 sy.fm.enabled=sy.fm.enabled==true;sy.fm.index=clamp(tonumber(sy.fm.index)or 0,0,12);sy.fm.ratio=clamp(tonumber(sy.fm.ratio)or 2,.125,16);sy.lfo=sy.lfo or{};local ls=tostring(sy.lfo.shape or"SINE"):upper();sy.lfo.shape=({SINE=true,TRIANGLE=true,SQUARE=true,SAW=true})[ls]and ls or"SINE";sy.lfo.rate=clamp(tonumber(sy.lfo.rate)or 1.5,.05,20);sy.lfo.filter=clamp(tonumber(sy.lfo.filter)or 0,0,1);sy.lfo.pitch=clamp(tonumber(sy.lfo.pitch)or 0,0,.25);sy.lfo.amp=clamp(tonumber(sy.lfo.amp)or 0,0,1);sy.lfo.pan=clamp(tonumber(sy.lfo.pan)or 0,0,1);sy.lfo.osc1=clamp(tonumber(sy.lfo.osc1)or 0,0,1);sy.lfo.osc2=clamp(tonumber(sy.lfo.osc2)or 0,0,1);sy.lfo.fm=clamp(tonumber(sy.lfo.fm)or 0,0,1);sy.lfo.phase=clamp(tonumber(sy.lfo.phase)or 0,0,1);sy.modEnv=sy.modEnv or{};sy.modEnv.attack=clamp(tonumber(sy.modEnv.attack)or.005,0,2);sy.modEnv.decay=clamp(tonumber(sy.modEnv.decay)or.18,.001,3);sy.modEnv.sustain=clamp(tonumber(sy.modEnv.sustain)or 0,0,1);sy.modEnv.release=clamp(tonumber(sy.modEnv.release)or.22,.01,5);for _,k in ipairs({"pitch","amp","osc1","osc2","fm"})do sy.modEnv[k]=clamp(tonumber(sy.modEnv[k])or 0,-1,1)end;sy.interaction=sy.interaction or{};local im=tostring(sy.interaction.mode or"MIX"):upper();sy.interaction.mode=({MIX=true,RING=true,AM=true})[im]and im or"MIX";sy.interaction.amount=clamp(tonumber(sy.interaction.amount)or 0,0,1);return sy
end
-- Display code also reads older, partially specified patches. Normalization
-- fills nested tables, so only normalize a detached patch while inspecting it.
function M.synthForDisplay(patch)
 return M.normalizeSynth(deepcopy(patch))
end
function M.applySynthPreset(p,trackId,name) local tr=trackById(p,trackId);local pr=M.SYNTH_PRESETS[name];if not tr or not pr then return false end;snapshot(p,"Synth Preset");tr.synth=M.normalizeSynth(deepcopy(pr));tr.synth.preset=name;tr.type="synth";return true end
function M.synthPresetNames() local out={};for _,n in ipairs(M.SYNTH_PRESET_ORDER)do out[#out+1]=n end;return out end
function M.keyboardProfileNames() local out={};for _,n in ipairs(M.KEYBOARD_PROFILE_ORDER)do out[#out+1]=n end;return out end
M.SYNTH_PRESET_INDEX_KEY="music_maker/synth_presets/index.tsv"
function M.saveSynthPreset(p,trackId,name)
 local tr=trackById(p,trackId)
 if not(tr and tr.synth)then return nil,"Synth track not found"end
 name=tostring(name or (p.title.." "..tr.name)):gsub("^%s+",""):gsub("%s+$",""):sub(1,48)
 if name=="" then return nil,"Preset name cannot be empty"end
 local raw=cacheRead(M.SYNTH_PRESET_INDEX_KEY)or""
 local rows,occupied={},{}
 local oldKey=nil
 for line in raw:gmatch("[^\r\n]+")do
  local n,k=line:match("^([^\t]+)\t(.+)$")
  if n then
   local entry={name=unesc(n),key=unesc(k),raw=line}
   rows[#rows+1]=entry;occupied[entry.key]=entry.name
   if entry.name==name then oldKey=entry.key end
  end
 end
 -- Old names may normalize to the same slug. Never silently replace another
 -- named preset, including one from a legacy index with a colliding key.
 local key=oldKey or ("music_maker/synth_presets/"..slug(name)..".lua")
 if not oldKey then
  local root="music_maker/synth_presets/"..slug(name)
  local counter=2
  while occupied[key] or cacheRead(key)~=nil do
   key=root.."_"..counter..".lua";counter=counter+1
   if counter>10000 then return nil,"Preset library is full"end
  end
 end
 local prior=cacheRead(key)
 local bytes=serialize(M.normalizeSynth(deepcopy(tr.synth)))
 local ok,e=verifiedCacheReplace(key,bytes,"Synth preset save")
 if not ok then return nil,e end
 local lines,found={},false
 for _,entry in ipairs(rows)do
  if entry.name==name then lines[#lines+1]=esc(name).."\t"..esc(key);found=true
  else lines[#lines+1]=entry.raw end
 end
 if not found then lines[#lines+1]=esc(name).."\t"..esc(key)end
 local newIndex=table.concat(lines,"\n").."\n"
 ok,e=verifiedCacheReplace(M.SYNTH_PRESET_INDEX_KEY,newIndex,"Synth preset library index")
 if not ok then
  -- Roll back an overwritten preset and keep the old index authoritative;
  -- report incomplete rollback explicitly, including its recoverable key.
  if cacheRead(key)~=prior then
   if prior==nil then cacheDelete(key)else cacheWrite(key,prior)end
  end
  if cacheRead(key)~=prior then
   return nil,tostring(e).."; preset rollback incomplete at "..key
  end
  return nil,e
 end
 return name
end
function M.listUserSynthPresets() local out={};local raw=cacheRead(M.SYNTH_PRESET_INDEX_KEY)or"";for line in raw:gmatch("[^\r\n]+")do local n,k=line:match("^([^\t]+)\t(.+)$");if n then out[#out+1]={name=unesc(n),key=unesc(k)}end end;return out end
function M.loadSynthPreset(p,trackId,name)
 local key=nil;for _,r in ipairs(M.listUserSynthPresets())do if r.name==name then key=r.key break end end
 if not key then return nil,"Preset not found"end
 local sy,e=deserialize(cacheRead(key))
 if type(sy)~="table"then return nil,e or"Saved sound is malformed"end
 for _,field in ipairs({"osc1","osc2","filter","env","supersaw","lfo","modEnv","interaction"})do
  if sy[field]~=nil and type(sy[field])~="table"then return nil,"Saved sound has invalid "..field end
 end
 local tr=trackById(p,trackId);if not tr then return nil,"Track not found"end
 local ok,normalized=pcall(M.normalizeSynth,sy)
 if not ok or type(normalized)~="table"then return nil,"Saved sound cannot be decoded"end
 snapshot(p,"Load Synth Preset");tr.synth=normalized;tr.synth.preset=name;tr.type="synth";return true
end
function M.addTrack(p,name,kind,instrument) snapshot(p,"Add Track");local t=defaultTrack(tostring(name or "TRACK"):sub(1,48),kind,instrument);if kind=="synth" then t.synth=defaultSynth() end;p.tracks[#p.tracks+1]=t;return t end
function M.ensureMultisampler(track)
 if type(track)~="table"then return nil end;if track.multisampler==nil then track.multisampler=normalizeMultisampler({enabled=true,name="MULTISAMPLER",zones={}})else track.multisampler=normalizeMultisampler(track.multisampler)end;return track.multisampler
end
function M.multisamplerZones(track)local ms=track and track.multisampler;if type(ms)~="table"then return{}end;return ms.zones or{}end
function M.setMultisamplerEnabled(p,trackId,on)
 local tr=trackById(p,trackId);if not tr then return nil,"Track not found"end;snapshot(p,"Multisampler Enable");local ms=M.ensureMultisampler(tr);ms.enabled=on~=false;p.dirty=true;return ms.enabled
end
function M.addMultisamplerZone(p,trackId,sample,opts)
 local tr=trackById(p,trackId);sample=tostring(sample or"");if not tr then return nil,"Track not found"end;if sample==""then return nil,"Sample path is empty"end;if#M.multisamplerZones(tr)>=128 then return nil,"Multisampler zone limit reached"end;snapshot(p,"Add Multisampler Zone");local ms=M.ensureMultisampler(tr);opts=deepcopy(opts or{});opts.sample=sample;local z=normalizeMultisamplerZone(opts,#ms.zones+1);ms.zones[#ms.zones+1]=z;ms.enabled=true;tr.instrument=ms.name;p.dirty=true;return z
end
function M.updateMultisamplerZone(p,trackId,zoneId,values)
 local tr=trackById(p,trackId);if not tr or type(tr.multisampler)~="table"then return nil,"Multisampler unavailable"end;local at,z;for i,q in ipairs(tr.multisampler.zones or{})do if q.id==zoneId or i==zoneId then at,z=i,q;break end end;if not z then return nil,"Zone not found"end;snapshot(p,"Edit Multisampler Zone");values=values or{};for _,k in ipairs{"name","rootKey","keyLow","keyHigh","velLow","velHigh","roundRobinGroup","roundRobinIndex","gain","tune"}do if values[k]~=nil then z[k]=values[k]end end;if values.sampler~=nil and type(values.sampler)=="table"then z.sampler=z.sampler or{};for k,v in pairs(values.sampler)do z.sampler[k]=v end end;tr.multisampler.zones[at]=normalizeMultisamplerZone(z,at);p.dirty=true;return tr.multisampler.zones[at]
end
function M.removeMultisamplerZone(p,trackId,zoneId)
 local tr=trackById(p,trackId);if not tr or type(tr.multisampler)~="table"then return nil,"Multisampler unavailable"end;local at;for i,q in ipairs(tr.multisampler.zones or{})do if q.id==zoneId or i==zoneId then at=i;break end end;if not at then return nil,"Zone not found"end;snapshot(p,"Remove Multisampler Zone");local z=table.remove(tr.multisampler.zones,at);p.dirty=true;return z
end
function M.clearMultisampler(p,trackId)
 local tr=trackById(p,trackId);if not tr then return nil,"Track not found"end;snapshot(p,"Clear Multisampler");tr.multisampler=normalizeMultisampler({enabled=false,name="MULTISAMPLER",zones={}});p.dirty=true;return tr.multisampler
end
local function multisamplerHash(text)local h=2166136261;for i=1,#text do h=(h*16777619+text:byte(i))%4294967296 end;return h end
function M.selectMultisamplerZone(track,pitch,velocity,eventIdentity)
 local ms=track and track.multisampler;if type(ms)~="table"or ms.enabled==false then return nil end;pitch=clamp(math.floor(tonumber(pitch)or 60),0,127);velocity=clamp(tonumber(velocity)or .8,0,1);local matches,best={},nil
 for _,z in ipairs(ms.zones or{})do if z.sample~=""and pitch>=z.keyLow and pitch<=z.keyHigh and velocity>=z.velLow and velocity<=z.velHigh then local score=(z.keyHigh-z.keyLow)*10000+math.floor((z.velHigh-z.velLow)*1000+.5);if best==nil or score<best then best=score;matches={z}elseif score==best then matches[#matches+1]=z end end end;if#matches==0 then return nil end
 table.sort(matches,function(a,b)local ag=tostring(a.roundRobinGroup or"");local bg=tostring(b.roundRobinGroup or"");if ag==bg then if(a.roundRobinIndex or 1)==(b.roundRobinIndex or 1)then return tostring(a.id)<tostring(b.id)end;return(a.roundRobinIndex or 1)<(b.roundRobinIndex or 1)end;return ag<bg end)
 local grouped={};for _,z in ipairs(matches)do local key=tostring(z.roundRobinGroup or"");if key~=""then grouped[key]=grouped[key]or{};grouped[key][#grouped[key]+1]=z end end;local groupKeys={};for k in pairs(grouped)do groupKeys[#groupKeys+1]=k end;table.sort(groupKeys);if#groupKeys>0 then local chosenGroup=groupKeys[(multisamplerHash(tostring(eventIdentity or pitch))%#groupKeys)+1];local rr=grouped[chosenGroup];return rr[(multisamplerHash(tostring(eventIdentity or pitch)..":"..chosenGroup)%#rr)+1]end
 return matches[(multisamplerHash(tostring(eventIdentity or pitch)..":"..pitch..":"..math.floor(velocity*127))%#matches)+1]
end
function M._multisamplerZoneEvent(z,pitch)
 if not z then return nil end
 local sp=deepcopy(z.sampler or multisamplerDefaultSampler());sp.tune=clamp((tonumber(sp.tune)or 0)+(tonumber(z.tune)or 0),-200,200);return{zoneId=z.id,sample=z.sample,sampler=sp,pitchOffset=(tonumber(pitch)or 60)-(tonumber(z.rootKey)or 60),gain=clamp(tonumber(z.gain)or 1,0,2),name=z.name}
end
function M.multisamplerEvent(track,pitch,velocity,eventIdentity)
 return M._multisamplerZoneEvent(M.selectMultisamplerZone(track,pitch,velocity,eventIdentity),pitch)
end
function M.autoMapMultisamplerZones(p,trackId,samples,opts)
 local tr=trackById(p,trackId);if not tr then return nil,"Track not found"end;samples=type(samples)=="table"and samples or{};if#samples==0 then return nil,"No samples selected"end;opts=opts or{};local low=clamp(math.floor(tonumber(opts.lowKey)or 36),0,127);local high=clamp(math.floor(tonumber(opts.highKey)or 84),low,127);local n=math.min(#samples,128);snapshot(p,"Auto Map Multisampler");local ms=normalizeMultisampler({enabled=true,name=tostring(opts.name or"MULTISAMPLER"),zones={}});for i=1,n do local a=math.floor(low+(high-low)*(i-1)/n+.5);local b=(i==n)and high or math.floor(low+(high-low)*i/n-.5);b=math.max(a,b);local root=math.floor((a+b)/2+.5);ms.zones[#ms.zones+1]=normalizeMultisamplerZone({sample=samples[i],rootKey=root,keyLow=a,keyHigh=b,velLow=0,velHigh=1,roundRobinGroup="",roundRobinIndex=1,sampler=multisamplerDefaultSampler()},i)end;tr.multisampler=ms;tr.instrument=ms.name;p.dirty=true;return ms.zones
end
function M.renameTrack(p,id,name) local t=trackById(p,id);name=tostring(name or ""):gsub("^%s+",""):gsub("%s+$",""):sub(1,48);if not t then return false,"Track not found" end;if name=="" then return false,"Track name cannot be empty" end;if t.name==name then return true end;snapshot(p,"Rename Track");t.name=name;return true end
local function rekeyMultisampler(track)
 if track and track.multisampler and type(track.multisampler.zones)=="table"then for i,z in ipairs(track.multisampler.zones)do z.id=newId("zone");track.multisampler.zones[i]=normalizeMultisamplerZone(z,i)end end;return track
end
-- A cloned pattern is new editable music, not another reference to the same
-- note/lane identities. Duplicate IDs make an otherwise playable song UNSAVABLE.
local function newPatternIdentity(pat)
 pat.id=newId("pat")
 for _,lane in ipairs(pat.lanes or{})do lane.id=newId("lane")end
 for _,note in ipairs(pat.notes or{})do note.id=newId("note")end
 return pat
end
function M.duplicateTrack(p,id) local tr=trackById(p,id);if not tr then return nil end;snapshot(p,"Duplicate Track");local c=rekeyMultisampler(deepcopy(tr));local patternMap={};c.id=newId("trk");c.name=(c.name.." COPY"):sub(1,48);for _,pat in ipairs(c.patterns or {}) do local old=pat.id;newPatternIdentity(pat);patternMap[old]=pat.id end;p.tracks[#p.tracks+1]=c;for _,sc in ipairs(p.scenes or{})do local old=sc.patterns and sc.patterns[id];if old and patternMap[old]then sc.patterns[c.id]=patternMap[old]end end;return c end
function M.moveTrack(p,id,newIndex) local at=nil;for i,t in ipairs(p.tracks or{})do if t.id==id then at=i break end end;if not at then return false end;newIndex=math.max(1,math.min(#p.tracks,math.floor(tonumber(newIndex)or at)));if at==newIndex then return true end;snapshot(p,"Move Track");local t=table.remove(p.tracks,at);table.insert(p.tracks,newIndex,t);return true end
function M.deleteTrack(p,id) if #(p.tracks or{})<=1 then return false,"Project needs at least one track"end;local at=nil;for i,t in ipairs(p.tracks)do if t.id==id then at=i break end end;if not at then return false,"Track not found"end;snapshot(p,"Delete Track");table.remove(p.tracks,at);for _,sc in ipairs(p.scenes or{})do if sc.patterns then sc.patterns[id]=nil end;if sc.clipSettings then sc.clipSettings[id]=nil end end;for i=#(p.audioClips or{}),1,-1 do if p.audioClips[i].trackId==id then table.remove(p.audioClips,i)end end;for i=#(p.trackRegions or{}),1,-1 do if p.trackRegions[i].trackId==id then table.remove(p.trackRegions,i)end end;for i=#(p.compRecipes or{}),1,-1 do if p.compRecipes[i].trackId==id then table.remove(p.compRecipes,i)end end;local function clearSidechains(list)for _,fx in ipairs(list or{})do if tostring(fx.type or""):lower()=="sidechain"and fx.sourceTrackId==id then fx.sourceTrackId=nil end end end;for _,tr in ipairs(p.tracks or{})do clearSidechains(tr.effects)end;for _,b in pairs(p.buses or{})do if type(b)=="table"then clearSidechains(b.effects)end end;p.dirty=true;return true end
function M.addPattern(p,trackId,name,steps) local t=trackById(p,trackId);if not t then return nil end;snapshot(p,"Add Pattern");local q=defaultPattern(tostring(name or "Pattern"):sub(1,48),steps);t.patterns[#t.patterns+1]=q;return q end
function M.renamePattern(p,trackId,id,name) local t=trackById(p,trackId);local q=patternById(t,id);name=tostring(name or ""):gsub("^%s+",""):gsub("%s+$",""):sub(1,48);if not q then return false,"Pattern not found" end;if name=="" then return false,"Pattern name cannot be empty" end;if q.name==name then return true end;snapshot(p,"Rename Pattern");q.name=name;return true end
function M.duplicatePattern(p,trackId,id) local t=trackById(p,trackId);local q=patternById(t,id);if not q then return nil end;snapshot(p,"Duplicate Pattern");local c=newPatternIdentity(deepcopy(q));c.name=(c.name.." COPY"):sub(1,48);t.patterns[#t.patterns+1]=c;return c end
function M.movePattern(p,trackId,id,newIndex) local t=trackById(p,trackId);if not t then return false end;local at=nil;for i,q in ipairs(t.patterns or{})do if q.id==id then at=i break end end;if not at then return false end;newIndex=math.max(1,math.min(#t.patterns,math.floor(tonumber(newIndex)or at)));if at==newIndex then return true end;snapshot(p,"Move Pattern");local q=table.remove(t.patterns,at);table.insert(t.patterns,newIndex,q);return true end
function M.deletePattern(p,trackId,id) local t=trackById(p,trackId);if not t then return false,"Track not found"end;if #(t.patterns or{})<=1 then return false,"Track needs at least one pattern"end;local at=nil;for i,q in ipairs(t.patterns)do if q.id==id then at=i break end end;if not at then return false,"Pattern not found"end;snapshot(p,"Delete Pattern");table.remove(t.patterns,at);local replacement=t.patterns[math.min(at,#t.patterns)] and t.patterns[math.min(at,#t.patterns)].id or nil;for _,sc in ipairs(p.scenes or{})do if sc.patterns and sc.patterns[trackId]==id then sc.patterns[trackId]=replacement end end;return true end
-- Reusable editable loop library. A loop stores project instruments and MIDI/step
-- patterns, NOT a flattened WAV or a reference to a soon-deleted scene. Import
-- rekeys every ID and places a new scene so Grid/Pads/KORG/Piano/Arrange/Mixer
-- can all contribute to the same eventual song. Source project is untouched.
M.LOOP_INDEX_KEY="music_maker/loops/index.tsv"
M.LOOP_ROOT="music_maker/loops/"
local function savedLoopRows()
 local rows,seen={},{}
 for line in tostring(cacheRead(M.LOOP_INDEX_KEY)or""):gmatch("[^\r\n]+")do
  local id,name,kind,bars,bpm=line:match("^([^\t]+)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t([^\t]*)$")
  if id then id,name=unesc(id),unesc(name);if validProjectId(id)and not seen[id]and cacheRead(M.LOOP_ROOT..id..".lua")then rows[#rows+1]={id=id,name=name,kind=kind,bars=tonumber(bars)or 1,bpm=tonumber(bpm)or 128};seen[id]=true end end
 end
 return rows
end
function M.listSavedLoops()return savedLoopRows()end
-- Library maintenance is independent of source projects: deleting a saved
-- template cannot delete an existing song or audio sample shared by songs.
function M.renameSavedLoop(id,name)
 if not validProjectId(id)then return nil,"Invalid loop ID"end
 name=tostring(name or""):gsub("^%s+",""):gsub("%s+$",""):sub(1,48)
 if name==""then return nil,"Loop name cannot be empty"end
 local rows=savedLoopRows();local selected=nil
 for _,r in ipairs(rows)do if r.id==id then selected=r break end end
 if not selected then return nil,"Saved loop not found"end
 if selected.name==name then return true end
 local key=M.LOOP_ROOT..id..".lua";local old=cacheRead(key)
 local lib,e=deserialize(old)
 if type(lib)~="table"or lib.id~=id then return nil,e or"Saved loop is damaged"end
 lib.name=name
 local ok,why=verifiedCacheReplace(key,serialize(lib),"Rename reusable loop")
 if not ok then return nil,why end
 selected.name=name
 local lines={};for _,r in ipairs(rows)do lines[#lines+1]=table.concat({esc(r.id),esc(r.name),r.kind,tostring(r.bars),tostring(r.bpm)},"\t")end
 ok,why=verifiedCacheReplace(M.LOOP_INDEX_KEY,table.concat(lines,"\n").."\n","Rename reusable loop index")
 if not ok then
  if cacheRead(key)~=old then if old==nil then cacheDelete(key)else cacheWrite(key,old)end end
  if cacheRead(key)~=old then return nil,tostring(why).."; saved loop rollback incomplete at "..key end
  return nil,why
 end
 return true
end
function M.deleteSavedLoop(id)
 if not validProjectId(id)then return nil,"Invalid loop ID"end
 local rows=savedLoopRows();local found=false;local keep={}
 for _,r in ipairs(rows)do
  if r.id==id then found=true
  else keep[#keep+1]=table.concat({esc(r.id),esc(r.name),r.kind,tostring(r.bars),tostring(r.bpm)},"\t")end
 end
 if not found then return nil,"Saved loop not found"end
 local key=M.LOOP_ROOT..id..".lua";local old=cacheRead(key)
 local oldIndex=cacheRead(M.LOOP_INDEX_KEY)
 local ok,why=verifiedCacheReplace(M.LOOP_INDEX_KEY,#keep>0 and(table.concat(keep,"\n").."\n")or"","Delete reusable loop index")
 if not ok then return nil,why end
 if not cacheDelete(key)or cacheRead(key)~=nil then
  if cacheRead(key)~=old then cacheWrite(key,old)end
  local rolled,why2=verifiedCacheReplace(M.LOOP_INDEX_KEY,oldIndex or"","Restore reusable loop index")
  if not rolled then return nil,tostring(why).."; library rollback incomplete: "..tostring(why2)end
  return nil,"Reusable loop removal failed; original entry retained"
 end
 return true
end
local function saveEditableLoop(p,name,tracks,bars,kind)
 name=tostring(name or""):gsub("^%s+",""):gsub("%s+$",""):sub(1,48)
 if name==""then return nil,"Loop name cannot be empty"end
 if #tracks==0 then return nil,"Loop has no assigned tracks"end
 bars=tonumber(bars);if not bars or bars<=0 or bars>256 then return nil,"Invalid loop length"end
 -- Validate the originating song before archiving a potentially corrupt edit.
 local valid,why=M.validate(p);if not valid then return nil,"Save the source project first: "..tostring(why)end
 local id
 for _=1,128 do id=newId("loop");if cacheRead(M.LOOP_ROOT..id..".lua")==nil then break else id=nil end end
 if not id then return nil,"Could not reserve unique loop ID"end
 local buses={}
 for _,tr in ipairs(tracks)do local bus=tr.bus or"MASTER";if bus~="MASTER"and p.buses and p.buses[bus]then buses[bus]=deepcopy(p.buses[bus])end end
 local payload={format=1,id=id,name=name,kind=kind,bars=bars,bpm=p.bpm,meter=p.meter,tracks=deepcopy(tracks),buses=buses}
 local key=M.LOOP_ROOT..id..".lua"
 local oldIndex=cacheRead(M.LOOP_INDEX_KEY)
 local raw=serialize(payload)
 local ok,e=verifiedCacheReplace(key,raw,"Reusable loop save");if not ok then return nil,e end
 local rows=savedLoopRows();rows[#rows+1]={id=id,name=name,kind=kind,bars=bars,bpm=p.bpm}
 local encoded={};for _,r in ipairs(rows)do encoded[#encoded+1]=table.concat({esc(r.id),esc(r.name),r.kind,tostring(r.bars),tostring(r.bpm)},"\t")end
 local index=table.concat(encoded,"\n").."\n"
 ok,e=verifiedCacheReplace(M.LOOP_INDEX_KEY,index,"Reusable loop library index")
 if not ok then
  cacheDelete(key)
  if cacheRead(key)~=nil then return nil,tostring(e).."; unindexed loop is recoverable at "..key end
  if cacheRead(M.LOOP_INDEX_KEY)~=oldIndex then return nil,tostring(e).."; loop index rollback incomplete"end
  return nil,e
 end
 return id
end
function M.savePatternLoop(p,trackId,patternId,name)
 local tr=trackById(p,trackId);local pat=patternById(tr,patternId)
 if not pat then return nil,"Choose a pattern to save"end
 local t=deepcopy(tr);t.patterns={deepcopy(pat)}
 local beatsPerBar=M.quarterBeatsPerBar(p)
 return saveEditableLoop(p,name or pat.name,{t},math.max(.25,(tonumber(pat.steps)or 16)/4/math.max(1,beatsPerBar)),"PATTERN")
end
function M.saveSceneLoop(p,sceneId,name)
 local sc=nil;for _,s in ipairs(p.scenes or{})do if s.id==sceneId then sc=s break end end
 if not sc then return nil,"Choose a scene to save"end
 local tracks={}
 for _,tr in ipairs(p.tracks or{})do
  local pat=patternById(tr,sc.patterns and sc.patterns[tr.id])
  if pat then local t=deepcopy(tr);t.patterns={deepcopy(pat)};tracks[#tracks+1]=t end
 end
 return saveEditableLoop(p,name or sc.name,tracks,tonumber(sc.bars)or 4,"SCENE")
end
function M.insertSavedLoop(p,id,startBar)
 if not validProjectId(id)then return nil,"Invalid loop ID"end
 local raw=cacheRead(M.LOOP_ROOT..id..".lua");if not raw then return nil,"Saved loop not found"end
 local lib,e=deserialize(raw)
 if type(lib)~="table"or lib.format~=1 or lib.id~=id or type(lib.tracks)~="table"or #lib.tracks<1 or #lib.tracks>64 then return nil,e or"Invalid saved loop"end
 local bars=tonumber(lib.bars)
 if not bars or bars<=0 or bars>256 then return nil,"Invalid saved loop length"end
 startBar=tonumber(startBar)
 if not startBar or startBar<0 or startBar>100000 then return nil,"Invalid insertion bar"end
 -- Stage in a copy. Malformed library data must never partially damage the
 -- user's existing song, change its timeline, or create duplicate identities.
 local staged=M._copyLiveProject(p)
 local sc={id=newId("scene"),name=(tostring(lib.name or"LOOP").." LOOP"):sub(1,48),bars=bars,patterns={}}
 staged.buses=staged.buses or {MASTER={volume=1}}
 local busMap={}
 for name,cfg in pairs(lib.buses or{})do
  if type(name)~="string"or type(cfg)~="table"or#name>24 then return nil,"Invalid reusable mixer bus"end
  local key=name
  if staged.buses[key]and serialize(staged.buses[key])~=serialize(cfg)then
   local suffix=2
   repeat key=name:sub(1,math.max(1,24-#tostring(suffix)-1)).."_"..suffix;suffix=suffix+1 until not staged.buses[key]or suffix>1000
   if staged.buses[key]then return nil,"No independent mixer bus available"end
  end
  if not staged.buses[key]then staged.buses[key]=deepcopy(cfg)end
  busMap[name]=key
 end
 for _,source in ipairs(lib.tracks)do
  if type(source)~="table"or type(source.patterns)~="table"or #source.patterns~=1 then return nil,"Invalid reusable track"end
  local t=rekeyMultisampler(deepcopy(source));t.id=newId("trk");t.name=(tostring(t.name or"LOOP TRACK").." LOOP"):sub(1,48)
  if t.bus and t.bus~="MASTER"then
   if not busMap[t.bus]then return nil,"Reusable loop is missing its mixer bus"end
   t.bus=busMap[t.bus]
  end
  local pat=newPatternIdentity(t.patterns[1]);t.patterns={pat};staged.tracks[#staged.tracks+1]=t;sc.patterns[t.id]=pat.id
 end
 staged.scenes[#staged.scenes+1]=sc
 local clip={id=newId("arr"),sceneId=sc.id,startBar=startBar,bars=bars};staged.arrangement[#staged.arrangement+1]=clip
 table.sort(staged.arrangement,function(a,b)return a.startBar<b.startBar end)
 local valid,why=M.validate(staged)
 if not valid then return nil,"Saved loop cannot be inserted: "..tostring(why)end
 local previousMissing={};for _,path in ipairs(M.missingAssets(p))do previousMissing[path]=true end
 for _,path in ipairs(M.missingAssets(staged))do
  if not previousMissing[path]then return nil,"Saved loop audio is unavailable: "..tostring(path)end
 end
 snapshot(p,"Insert Saved Loop")
 p.tracks=staged.tracks;p.scenes=staged.scenes;p.arrangement=staged.arrangement;p.buses=staged.buses;p.dirty=true
 return sc,clip
end
function M.addLane(p,trackId,patId,name,sample) local t=trackById(p,trackId);local q=patternById(t,patId);if not q then return nil end;snapshot(p,"Add Lane");local l=defaultLane(tostring(name or "Lane"):sub(1,48),sample);q.lanes[#q.lanes+1]=l;return l end
function M.renameLane(p,trackId,patId,laneId,name) local q=patternById(trackById(p,trackId),patId);local l=laneById(q,laneId);name=tostring(name or ""):gsub("^%s+",""):gsub("%s+$",""):sub(1,48);if not l then return false,"Lane not found" end;if name=="" then return false,"Lane name cannot be empty" end;if l.name==name then return true end;snapshot(p,"Rename Lane");l.name=name;return true end
function M.duplicateLane(p,trackId,patId,laneId) local q=patternById(trackById(p,trackId),patId);local l=laneById(q,laneId);if not l then return nil end;snapshot(p,"Duplicate Lane");local c=deepcopy(l);c.id=newId("lane");c.name=(tostring(c.name or "Lane").." COPY"):sub(1,48);q.lanes[#q.lanes+1]=c;return c end
function M.moveLane(p,trackId,patId,laneId,newIndex) local q=patternById(trackById(p,trackId),patId);if not q then return false end;local at=nil;for i,l in ipairs(q.lanes or{})do if l.id==laneId then at=i break end end;if not at then return false end;newIndex=math.max(1,math.min(#q.lanes,math.floor(tonumber(newIndex)or at)));if at==newIndex then return true end;snapshot(p,"Move Lane");local l=table.remove(q.lanes,at);table.insert(q.lanes,newIndex,l);return true end
function M.deleteLane(p,trackId,patId,laneId) local q=patternById(trackById(p,trackId),patId);if not q then return false,"Pattern not found" end;if #(q.lanes or{})<=1 then return false,"Pattern needs at least one lane" end;local at=nil;for i,l in ipairs(q.lanes)do if l.id==laneId then at=i break end end;if not at then return false,"Lane not found" end;snapshot(p,"Delete Lane");table.remove(q.lanes,at);return true end
function M.setLaneCycleMode(p,trackId,patternId,laneId,mode)
 local lane=laneById(patternById(trackById(p,trackId),patternId),laneId)
 if not lane or (mode~="RESTART" and mode~="CONTINUE") then return nil,"Invalid lane cycle" end
 if (lane.cycleMode or "RESTART")~=mode then snapshot(p,"Lane cycle");lane.cycleMode=mode end
 return true
end
function M.setLaneLength(p,trackId,patId,laneId,n) local l=laneById(patternById(trackById(p,trackId),patId),laneId);if not l then return false end;snapshot(p,"Lane Length");l.length=math.max(1,math.min(64,math.floor(tonumber(n) or 16)));return true end
function M.setLaneState(p,trackId,patId,laneId,field,value) local l=laneById(patternById(trackById(p,trackId),patId),laneId);if not l then return false,"Lane not found" end;if field~="mute"and field~="solo"then return false,"Unsupported lane state" end;local v=value==true;if l[field]==v then return true end;snapshot(p,field=="mute"and"Mute Lane"or"Solo Lane");l[field]=v;p.dirty=true;return true end
function M.setStep(p,trackId,patId,laneId,index,values)
 local l=laneById(patternById(trackById(p,trackId),patId),laneId);if not l then return false end;index=math.max(1,math.min(64,math.floor(tonumber(index) or 1)));snapshot(p,"Edit Step");local s=l.steps[index] or {on=false,velocity=.9,probability=1,pitch=0,nudge=0,accent=false,retrigger=1,roll=1,length=1,condition="ALWAYS"};for k,v in pairs(values or {}) do s[k]=v end;s.on=s.on==true;s.velocity=clamp(s.velocity or .9,0,1);s.probability=clamp(s.probability or 1,0,1);s.pitch=clamp(s.pitch or 0,-24,24);s.nudge=clamp(s.nudge or 0,-.49,.49);s.retrigger=math.max(1,math.min(8,math.floor(s.retrigger or 1)));s.roll=math.max(1,math.min(8,math.floor(s.roll or 1)));s.condition=normalizeStepCondition(s.condition);l.steps[index]=s;return s
end
M.STEP_LOCK_PARAMS={"gain","pan","reverb","delay","filter.cutoff","pitch"}
function M.setStepLock(p,trackId,patId,laneId,index,param,value)
 local l=laneById(patternById(trackById(p,trackId),patId),laneId);if not l then return nil,"Lane not found"end;index=math.max(1,math.min(64,math.floor(tonumber(index)or 1)));param=tostring(param or"");local ok=false;for _,v in ipairs(M.STEP_LOCK_PARAMS)do if v==param then ok=true break end end;if not ok then return nil,"Unsupported step lock"end;snapshot(p,"Step Parameter Lock");local st=l.steps[index]or{on=true,velocity=.9,probability=1,pitch=0,nudge=0,accent=false,retrigger=1,roll=1,length=1,condition="ALWAYS"};st.locks=st.locks or{};if value==nil then st.locks[param]=nil else st.locks[param]=tonumber(value)or 0 end;l.steps[index]=st;p.dirty=true;return st.locks
end
function M.clearStepLocks(p,trackId,patId,laneId,index)local l=laneById(patternById(trackById(p,trackId),patId),laneId);local st=l and l.steps and l.steps[math.floor(tonumber(index)or 0)];if not st then return false end;snapshot(p,"Clear Step Locks");st.locks=nil;p.dirty=true;return true end
function M.euclideanPattern(steps,hits,rotation)
 steps=math.max(1,math.min(64,math.floor(tonumber(steps)or 16)));hits=math.max(0,math.min(steps,math.floor(tonumber(hits)or 4)));rotation=math.floor(tonumber(rotation)or 0)%steps;local out={};if hits==0 then for i=1,steps do out[i]=false end;return out end
 -- Bucket distribution is deterministic, even and cheap enough for phone generation.
 for i=0,steps-1 do local source=(i-rotation)%steps;out[i+1]=((source*hits)%steps)<hits end;return out
end
function M.generateEuclidean(p,trackId,patId,laneId,opts)
 opts=opts or{};local pat=patternById(trackById(p,trackId),patId);local lane=laneById(pat,laneId);if not lane then return nil,"Lane not found"end;local steps=math.max(1,math.min(64,math.floor(tonumber(opts.steps)or lane.length or pat.steps or 16)));local hits=math.max(0,math.min(steps,math.floor(tonumber(opts.hits)or math.max(1,math.floor(steps/4)))));local rotation=math.floor(tonumber(opts.rotation)or 0);local density=clamp(opts.density==nil and 1 or opts.density,0,1);local seed=tostring(opts.seed or(p.id..":"..lane.id..":"..steps..":"..hits..":"..rotation));local patn=M.euclideanPattern(steps,hits,rotation);snapshot(p,"Generate Euclidean Rhythm");lane.length=steps;lane.steps={};for i,on in ipairs(patn)do local keep=on;if on and density<1 then local h=5381;local txt=seed..":"..i;for j=1,#txt do h=(h*33+txt:byte(j))%2147483647 end;keep=((h%100000)/100000)<=density end;if keep then lane.steps[i]={on=true,velocity=clamp((tonumber(opts.velocity)or .86)+(((i-1)%4==0)and .08 or 0),0,1),probability=1,pitch=0,nudge=0,accent=((i-1)%4==0),retrigger=1,roll=1,length=1,condition="ALWAYS"}end end;p.dirty=true;return lane
end
function M.mutateGridLane(p,trackId,patId,laneId,amount,seed)
 local pat=patternById(trackById(p,trackId),patId);local lane=laneById(pat,laneId);if not lane then return nil,"Lane not found"end;amount=clamp(amount or .2,0,1);seed=tostring(seed or(p.id..":"..lane.id..":"..now()));snapshot(p,"Mutate Rhythm");local len=math.max(1,math.min(64,lane.length or pat.steps or 16));local function rand(i,s)local h=5381;local txt=seed..":"..i..":"..s;for j=1,#txt do h=(h*33+txt:byte(j))%2147483647 end;return(h%100003)/100003 end;for i=1,len do local st=lane.steps[i];if rand(i,"toggle")<amount*.22 then if st and st.on then st.on=false else lane.steps[i]={on=true,velocity=.7+.25*rand(i,"vel"),probability=1,pitch=0,nudge=0,accent=false,retrigger=1,roll=1,length=1,condition="ALWAYS"}end elseif st and st.on then st.velocity=clamp((st.velocity or .85)+(rand(i,"dv")*2-1)*amount*.18,0,1);st.nudge=clamp((st.nudge or 0)+(rand(i,"dn")*2-1)*amount*.12,-.49,.49)end end;p.dirty=true;return lane
end

M.MOD_PARAMS={volume={min=0,max=2},pan={min=-1,max=1},reverb={min=0,max=1},delay={min=0,max=1},["filter.cutoff"]={min=30,max=18000}}
function M.addModulator(p,targetType,targetId,param,shape,opts)
 opts=opts or{};targetType=tostring(targetType or"track");param=tostring(param or"volume");if targetType~="track"and targetType~="bus"then return nil,"Unsupported modulation target"end;if not M.MOD_PARAMS[param]then return nil,"Unsupported modulation parameter"end;p.modulators=p.modulators or{};if#p.modulators>=16 then return nil,"Modulator limit reached"end;snapshot(p,"Add Modulator");local q={id=newId("mod"),targetType=targetType,targetId=tostring(targetId or""),param=param,shape=tostring(shape or"SINE"):upper(),rate=clamp(opts.rate or .5,.01,32),depth=clamp(opts.depth or .25,0,1),offset=tonumber(opts.offset)or 0,phase=tonumber(opts.phase)or 0,enabled=opts.enabled~=false};if q.shape~="SINE"and q.shape~="TRIANGLE"and q.shape~="SQUARE"and q.shape~="SAW UP"and q.shape~="SAW DOWN"and q.shape~="RANDOM"then q.shape="SINE"end;p.modulators[#p.modulators+1]=q;p.dirty=true;return q
end
function M.editModulator(p,id,vals)for _,q in ipairs(p.modulators or{})do if q.id==id then snapshot(p,"Edit Modulator");for k,v in pairs(vals or{})do q[k]=v end;q.rate=clamp(q.rate or .5,.01,32);q.depth=clamp(q.depth or .25,0,1);q.shape=tostring(q.shape or"SINE"):upper();if q.shape~="SINE"and q.shape~="TRIANGLE"and q.shape~="SQUARE"and q.shape~="SAW UP"and q.shape~="SAW DOWN"and q.shape~="RANDOM"then q.shape="SINE"end;p.dirty=true;return q end end;return nil,"Modulator not found"end
function M.removeModulator(p,id)for i,q in ipairs(p.modulators or{})do if q.id==id then snapshot(p,"Remove Modulator");table.remove(p.modulators,i);p.dirty=true;return true end end;return nil,"Modulator not found"end
local function modWave(q,t)local phase=(tonumber(q.phase)or 0)+t*(tonumber(q.rate)or .5);local x=phase%1;if q.shape=="TRIANGLE"then return 1-4*math.abs(x-.5)elseif q.shape=="SQUARE"then return x<.5 and 1 or-1 elseif q.shape=="SAW UP"then return x*2-1 elseif q.shape=="SAW DOWN"then return 1-x*2 elseif q.shape=="RANDOM"then local cell=math.floor(phase);local h=5381;local txt=tostring(q.id)..":"..cell;for i=1,#txt do h=(h*33+txt:byte(i))%2147483647 end;return((h%100003)/100003)*2-1 end;return math.sin(2*math.pi*phase)end
function M.modulationAt(p,targetType,targetId,param,t,base)
 local spec=M.MOD_PARAMS[param];if not spec then return base end;local v=tonumber(base)or 0;for _,q in ipairs(p.modulators or{})do if q.enabled~=false and q.targetType==targetType and q.targetId==targetId and q.param==param then local span=(spec.max-spec.min);v=v+(tonumber(q.offset)or 0)+(tonumber(q.depth)or 0)*span*.5*modWave(q,t or 0)end end;return clamp(v,spec.min,spec.max)
end

function M.musicalToolChain(p)local mt=p.musicalTools or{};mt.chain=mt.chain or{};return mt.chain end
function M.setMusicalToolEnabled(p,typ,enabled)local chain=M.musicalToolChain(p);typ=tostring(typ or""):upper();for _,q in ipairs(chain)do if q.type==typ then snapshot(p,"Musical Tool");q.enabled=enabled==true;p.dirty=true;return q end end;snapshot(p,"Musical Tool");local q={type=typ,enabled=enabled==true};chain[#chain+1]=q;p.dirty=true;return q end
function M.moveMusicalTool(p,typ,dir)local chain=M.musicalToolChain(p);for i,q in ipairs(chain)do if q.type==typ then local j=math.max(1,math.min(#chain,i+(dir<0 and-1 or 1)));if i==j then return q end;snapshot(p,"Move Musical Tool");table.remove(chain,i);table.insert(chain,j,q);p.dirty=true;return q end end end
function M.commitMusicalTools(p,trackId,patId,opts)
 local tr=trackById(p,trackId);local pat=patternById(tr,patId);if not pat then return nil,"Pattern not found"end;opts=opts or{};snapshot(p,"Commit Musical Tools");local applied={};for _,tool in ipairs(M.musicalToolChain(p))do if tool.enabled then if tool.type=="CHORDS"then local before=#pat.notes;M.applyHarmonyToPattern(p,trackId,patId,0,math.min(8,#((p.harmonyLane and p.harmonyLane.slots)or{})));applied[#applied+1]={tool=tool.type,changed=#pat.notes-before} elseif tool.type=="ARP"and#pat.notes>0 then local src=deepcopy(pat.notes);pat.notes=M.arpeggiate(src,tonumber(tool.rate)or .25,tool.mode or"up",tonumber(tool.octaves)or 1,tonumber(tool.bars)or 4);applied[#applied+1]={tool=tool.type,changed=#pat.notes} elseif tool.type=="RHYTHM"and#pat.notes>0 then local steps=math.max(4,math.min(32,math.floor(tonumber(tool.steps)or 16)));local hits=math.max(1,math.min(steps,math.floor(tonumber(tool.hits)or 5)));local rotation=math.floor(tonumber(tool.rotation)or 0);local gates=M.euclideanPattern(steps,hits,rotation);local qpb=M.quarterBeatsPerBar(p);local stepDur=qpb/steps;local active={};for i,on in ipairs(gates)do if on then active[#active+1]=i-1 end end;for _,n in ipairs(pat.notes or{})do local bar=math.floor((tonumber(n.start)or 0)/qpb);local within=(tonumber(n.start)or 0)-bar*qpb;local slot=math.floor(within/stepDur+.5)%steps;local best,bestD=active[1]or 0,1e9;for _,a in ipairs(active)do local d=math.abs(a-slot);if d<bestD then best,bestD=a,d end end;n.start=bar*qpb+best*stepDur end;table.sort(pat.notes,function(a,b)return(a.start or 0)<(b.start or 0)end);applied[#applied+1]={tool=tool.type,changed=#pat.notes} elseif tool.type=="HUMANIZE"then for _,n in ipairs(pat.notes or{})do local h=5381;local txt=tostring(n.id);for j=1,#txt do h=(h*33+txt:byte(j))%2147483647 end;local r=(h%10001)/10001;n.start=math.max(0,n.start+(r*2-1)*(tonumber(tool.amount)or .04));n.velocity=clamp(n.velocity+(r*2-1)*(tonumber(tool.velocity)or .06),0,1)end;applied[#applied+1]={tool=tool.type,changed=#pat.notes} elseif tool.type=="VARIATION"then for _,n in ipairs(pat.notes or{})do if((#tostring(n.id))%3)==0 then n.pitch=M.lockPitch(p,n.pitch+((n.pitch%2==0)and 2 or-2))end end;applied[#applied+1]={tool=tool.type,changed=#pat.notes} end end end;p.dirty=true;return applied
end

function M.compositionAssistStyle(prompt)
 local q=tostring(prompt or""):lower();if q:find("drum and bass",1,true)or q:find("dnb",1,true)then return"DNB"elseif q:find("lo%-fi")or q:find("lofi",1,true)or q:find("chill",1,true)then return"LO-FI"elseif q:find("hip%-hop")or q:find("hip hop",1,true)or q:find("trap",1,true)or q:find("808",1,true)then return"HIP-HOP"elseif q:find("trance",1,true)then return"TRANCE"elseif q:find("house",1,true)then return"HOUSE"else return"FESTIVAL"end
end
function M.createCompositionStarter(p,prompt)
 if not p then return nil,"Project required"end;local style=M.compositionAssistStyle(prompt);local made,e=M.createSessionStarter(p,style,{addToArrangement=true});if not made then return nil,e end;return made,style
end
M.NOTE_EXPRESSION_CURVES={"LINEAR","EASE_IN","EASE_OUT","S_CURVE"}
function M.normalizeNoteExpression(e)
 e=type(e)=="table"and e or{};local out={};out.pitch=clamp(tonumber(e.pitch)or 0,-48,48);out.pressure=clamp(tonumber(e.pressure)or 0,0,1);out.timbre=clamp(tonumber(e.timbre)or 0,-1,1);out.pitchEnd=clamp(tonumber(e.pitchEnd~=nil and e.pitchEnd or out.pitch)or out.pitch,-48,48);out.pressureEnd=clamp(tonumber(e.pressureEnd~=nil and e.pressureEnd or out.pressure)or out.pressure,0,1);out.timbreEnd=clamp(tonumber(e.timbreEnd~=nil and e.timbreEnd or out.timbre)or out.timbre,-1,1);out.release=clamp(tonumber(e.release)or 0,0,1);local c=tostring(e.curve or"LINEAR"):upper();local ok=false;for _,v in ipairs(M.NOTE_EXPRESSION_CURVES)do if c==v then ok=true break end end;out.curve=ok and c or"LINEAR";return out
end
function M.expressionCurveProgress(curve,u)
 u=clamp(tonumber(u)or 0,0,1);curve=tostring(curve or"LINEAR"):upper();if curve=="EASE_IN"then return u*u elseif curve=="EASE_OUT"then local q=1-u;return 1-q*q elseif curve=="S_CURVE"then return u*u*(3-2*u)end;return u
end
function M.addNote(p,trackId,patId,note)
 local q=patternById(trackById(p,trackId),patId);if not q then return nil end;snapshot(p,"Add Note");local n={id=newId("note"),start=math.max(0,tonumber(note.start) or 0),length=math.max(.0625,tonumber(note.length) or 1),pitch=math.max(0,math.min(127,math.floor(tonumber(note.pitch) or 60))),velocity=clamp(note.velocity or .9,0,1)};if type(note.expression)=="table"then n.expression=M.normalizeNoteExpression(note.expression)end;q.notes[#q.notes+1]=n;return n
end
function M.editNotes(p,trackId,patId,ids,delta)
 local q=patternById(trackById(p,trackId),patId);if not q then return false end;snapshot(p,"Edit Notes");local set={};for _,id in ipairs(ids or {}) do set[id]=true end;for _,n in ipairs(q.notes or {}) do if set[n.id] then n.start=math.max(0,n.start+(tonumber(delta.start) or 0));n.length=math.max(.0625,n.length+(tonumber(delta.length) or 0));n.pitch=math.max(0,math.min(127,n.pitch+(tonumber(delta.pitch) or 0)));n.velocity=clamp(n.velocity+(tonumber(delta.velocity) or 0),0,1) end end;return true
end

-- Pass947: atomic, exact note inspector values.  A group edit of START or PITCH
-- preserves relative note offsets / chord intervals; a value edit of LENGTH or
-- VELOCITY sets each selected note. Invalid/stale IDs reject the entire edit.
-- No operation creates an undo checkpoint when nothing actually changes.
function M.setNoteValues(p,trackId,patId,ids,field,number)
 local tr=trackById(p,trackId);local q=tr and patternById(tr,patId)
 if not q then return nil,"Piano pattern not found" end
 if type(ids)~="table" or #ids==0 then return nil,"Select notes first" end
 field=tostring(field or""):upper()
 if field~="START" and field~="LENGTH" and field~="PITCH" and field~="VELOCITY" then return nil,"Unknown note property" end
 number=tonumber(number)
 if not number or number~=number or number==math.huge or number==-math.huge then return nil,"Invalid numeric note value" end
 local isInt=(field=="PITCH")
 if isInt and (number~=math.floor(number) or number<0 or number>127) then return nil,"MIDI pitch must be 0 through 127" end
 if field=="VELOCITY" and (number<0 or number>1) then return nil,"Velocity must be 0 through 1" end
 if field=="LENGTH" and (number<.0625 or number>64) then return nil,"Length outside supported range" end
 if field=="START" and (number<0 or number>64) then return nil,"Start beat outside supported range" end
 local selected={};for _,id in ipairs(ids)do if type(id)~="string" or selected[id]then return nil,"Duplicate/invalid note selection" end;selected[id]=true end
 local notes={};for _,n in ipairs(q.notes or{})do if selected[n.id]then notes[#notes+1]=n end end
 if #notes~=#ids then return nil,"Selected notes changed or disappeared" end
 local earliest=math.huge;local low=128
 local patternBeats=math.max(.25,(tonumber(q.steps)or 16)/4)
 for _,n in ipairs(notes)do earliest=math.min(earliest,n.start or 0);low=math.min(low,n.pitch or 60)end
 local changes={};local changed=0
 for _,n in ipairs(notes)do
  local v
  if field=="START"then v=(n.start or 0)+(number-earliest)
  elseif field=="PITCH"then v=(n.pitch or 60)+(number-low)
  else v=number end
  if v~=v or v==math.huge or v==-math.huge then return nil,"Nonfinite note result" end
  -- Leave pattern-length extension under the explicit Add Bar command.
  -- Reject the whole group when any one note would cross a bound.
  if field=="START" and (v<0 or v>patternBeats or v+(n.length or .25)>patternBeats+1e-8)then
   return nil,"Selected note exceeds pattern; add a Piano bar first"
  end
  if field=="LENGTH" and (n.start or 0)+v>patternBeats+1e-8 then
   return nil,"Note length exceeds pattern; add a Piano bar first"
  end
  if field=="PITCH" and (v<0 or v>127)then return nil,"Group pitch exceeds MIDI range" end
  local current=field=="START"and (n.start or 0) or field=="LENGTH"and (n.length or .25) or field=="PITCH"and (n.pitch or 60) or (n.velocity or .8)
  changes[#changes+1]={n=n,v=v};if math.abs(current-v)>1e-9 then changed=changed+1 end
 end
 if changed==0 then return 0 end
 snapshot(p,"Piano Note Properties")
 local key=field:lower()
 for _,entry in ipairs(changes)do entry.n[key]=entry.v end
 p.dirty=true
 return changed
end
-- Pass948: transactionally plan selection operations before touching undo/history.
-- Selected-note identities are exact; mixed valid/missing IDs and overflowing
-- transpositions or duplicates reject the WHOLE operation, preserving audio.
function M.operateNoteSelection948(p,trackId,patId,ids,op,offset)
 local tr=trackById(p,trackId);local q=tr and patternById(tr,patId)
 if not q then return nil,"Piano pattern not found"end
 if type(ids)~="table"or #ids==0 or #ids>4096 then return nil,"Select 1-4096 MIDI notes"end
 local requested={};for _,id in ipairs(ids)do
  if type(id)~="string"or requested[id]then return nil,"Invalid or duplicate note IDs"end
  requested[id]=true
 end
 local sel={};for _,n in ipairs(q.notes or{})do if requested[n.id]then sel[#sel+1]=n end end
 if #sel~=#ids then return nil,"Selected notes changed or disappeared"end
 op=tostring(op or""):upper()
 local valid={DUPLICATE=true,REVERSE=true,LEGATO=true,OCTAVE_UP=true,OCTAVE_DOWN=true,MIRROR_PITCH=true,REVERSE_VELOCITY=true,DELETE=true}
 if not valid[op]then return nil,"Unsupported MIDI note operation"end
 local maxBeat=math.max(.25,(tonumber(q.steps)or 16)/4)
 local starts,ends={},{};local lo,hi=127,0;local earliest,latest=math.huge,0
 for _,n in ipairs(sel)do
  local start,length,pitch=tonumber(n.start),tonumber(n.length),tonumber(n.pitch)
  if not(start and length and pitch and start>=0 and length>=.0625 and start+length<=maxBeat+1e-8 and pitch>=0 and pitch<=127)then return nil,"Invalid source note boundary"end
  starts[n.id]=start;ends[n.id]=start+length
  earliest=math.min(earliest,start);latest=math.max(latest,start+length)
  lo=math.min(lo,pitch);hi=math.max(hi,pitch)
 end
 local planned={};local ordered={};for _,n in ipairs(sel)do ordered[#ordered+1]=n end
 table.sort(ordered,function(a,b)
  if a.start~=b.start then return a.start<b.start end
  if a.pitch~=b.pitch then return a.pitch<b.pitch end
  return tostring(a.id)<tostring(b.id)
 end)
 if op=="DUPLICATE"then
  offset=tonumber(offset)
  if not offset or offset~=offset or offset==math.huge or offset==-math.huge or offset<.0625 or offset>16 then return nil,"Duplicate shift must be .0625-16 beats"end
  if #q.notes+#ordered>4096 then return nil,"MIDI note limit reached"end
  for _,n in ipairs(ordered)do
   local start=starts[n.id]+offset
   if start<0 or start+(n.length or .25)>maxBeat+1e-8 then return nil,"Duplicated note exceeds pattern; extend it first"end
   planned[#planned+1]={n=n,start=start}
  end
 elseif op=="DELETE"then for _,n in ipairs(sel)do planned[#planned+1]={n=n,delete=true}end
 elseif op=="LEGATO"then
  local byPitch={};for _,n in ipairs(ordered)do local k=n.pitch;byPitch[k]=byPitch[k]or{};byPitch[k][#byPitch[k]+1]=n end
  for _,row in pairs(byPitch)do
   for i=1,#row-1 do
    local n,nextn=row[i],row[i+1]
    -- Never shorten a note to a zero or negative length when two notes coincide.
    local length=nextn.start-n.start-.01
    if length>=.0625 and math.abs(length-n.length)>1e-9 then
     planned[#planned+1]={n=n,length=length}
    end
   end
  end
 else
  for i,n in ipairs(ordered)do
   local item={n=n}
   if op=="REVERSE"then item.start=earliest+latest-ends[n.id]
   elseif op=="OCTAVE_UP"then item.pitch=n.pitch+12
   elseif op=="OCTAVE_DOWN"then item.pitch=n.pitch-12
   elseif op=="MIRROR_PITCH"then item.pitch=lo+hi-n.pitch
   elseif op=="REVERSE_VELOCITY"then item.velocity=ordered[#ordered+1-i].velocity end
   if item.pitch and (item.pitch<0 or item.pitch>127)then return nil,"Group pitch exceeds MIDI range"end
   if item.start and (item.start<0 or item.start+n.length>maxBeat+1e-8)then return nil,"Reversed note exceeds pattern"end
   if item.start or item.pitch or item.velocity then planned[#planned+1]=item end
  end
 end
 if #planned==0 then return {changed=0,ids=ids}end
 local changes=0
 for _,item in ipairs(planned)do
  local n=item.n
  if item.delete or op=="DUPLICATE" then changes=changes+1
  elseif (item.start and math.abs(item.start-n.start)>1e-9)or(item.length and math.abs(item.length-n.length)>1e-9)or(item.pitch and item.pitch~=n.pitch)or(item.velocity and math.abs(item.velocity-n.velocity)>1e-9)then changes=changes+1 end
 end
 if changes==0 then return {changed=0,ids=ids}end
 snapshot(p,"Piano Note Batch")
 local resultIds={};local deleted={}
 for _,item in ipairs(planned)do
  local n=item.n
  if item.delete then deleted[n.id]=true
  elseif op=="DUPLICATE"then
   local copy=deepcopy(n);copy.id=newId("note");copy.start=item.start
   q.notes[#q.notes+1]=copy;resultIds[#resultIds+1]=copy.id
  else
   if item.start then n.start=item.start end
   if item.length then n.length=item.length end
   if item.pitch then n.pitch=item.pitch end
   if item.velocity then n.velocity=item.velocity end
  end
 end
 if op=="DELETE"then
  for i=#q.notes,1,-1 do if deleted[q.notes[i].id]then table.remove(q.notes,i)end end
 else
  if op~="DUPLICATE"then for _,n in ipairs(ordered)do resultIds[#resultIds+1]=n.id end end
  table.sort(q.notes,function(a,b)
   if a.start~=b.start then return a.start<b.start end
   return tostring(a.id)<tostring(b.id)
  end)
 end
 p.dirty=true
 return {changed=changes,ids=resultIds,operation=op}
end

-- Exact grouped note-expression editing; percentages are converted only by
-- the controller. Missing notes, invalid numbers and no-op edits create no
-- undo history or mutated project state.
function M.setNoteExpressionValue948(p,trackId,patId,ids,field,value)
 local tr=trackById(p,trackId);local q=tr and patternById(tr,patId)
 if not q then return nil,"Piano pattern not found"end
 if type(ids)~="table"or #ids==0 or #ids>4096 then return nil,"Select notes first"end
 local set={};for _,id in ipairs(ids)do if type(id)~="string"or set[id]then return nil,"Duplicate or invalid note selection"end;set[id]=true end
 local selected={};for _,n in ipairs(q.notes or{})do if set[n.id]then selected[#selected+1]=n end end
 if #selected~=#ids then return nil,"Selected notes changed or disappeared"end
 field=tostring(field or""):upper()
 local fieldMap={PITCH_START="pitch",PITCH_END="pitchEnd",PRESSURE_START="pressure",PRESSURE_END="pressureEnd",TIMBRE_START="timbre",TIMBRE_END="timbreEnd",RELEASE="release",CURVE="curve"}
 local key=fieldMap[field];if not key then return nil,"Unknown expression field"end
 if field=="CURVE"then
  local ok=false;for _,c in ipairs(M.NOTE_EXPRESSION_CURVES)do if c==value then ok=true end end
  if not ok then return nil,"Unknown expression curve"end
 else
  value=tonumber(value)
  if not value or value~=value or value==math.huge or value==-math.huge then return nil,"Invalid expression number"end
  local lo,hi=0,1
  if field:find("PITCH",1,true)then lo,hi=-48,48
  elseif field:find("TIMBRE",1,true)then lo,hi=-1,1 end
  if value<lo or value>hi then return nil,"Expression outside supported range"end
 end
 local changed={}
 for _,n in ipairs(selected)do
  local current=M.normalizeNoteExpression(n.expression)
  if current[key]~=value then
   -- A missing controller does not send MIDI. Preserve all other authored fields.
   local edited=type(n.expression)=="table" and deepcopy(n.expression) or {}
   if field:sub(-6)=="_START" then
    -- A missing endpoint inherits its start. Keep its prior value during a start edit.
    edited[key.."End"]=current[key.."End"]
   end
   edited[key]=value
   changed[#changed+1]={n=n,value=edited}
  end
 end
 if #changed==0 then return 0 end
 snapshot(p,"Piano Note Expression Precision")
 for _,item in ipairs(changed)do item.n.expression=item.value end
 p.dirty=true
 return #changed
end

function M.setNoteExpression(p,trackId,patId,ids,values)
 local q=patternById(trackById(p,trackId),patId);if not q then return nil,"Pattern not found"end;values=values or{};local set={};for _,id in ipairs(ids or{})do set[id]=true end;local changed=0;snapshot(p,"Note Expression");for _,n in ipairs(q.notes or{})do if set[n.id]then local e=M.normalizeNoteExpression(n.expression);if values.pitch~=nil then e.pitch=clamp(tonumber(values.pitch)or 0,-48,48)end;if values.pressure~=nil then e.pressure=clamp(tonumber(values.pressure)or 0,0,1)end;if values.timbre~=nil then e.timbre=clamp(tonumber(values.timbre)or 0,-1,1)end;if values.pitchEnd~=nil then e.pitchEnd=clamp(tonumber(values.pitchEnd)or 0,-48,48)end;if values.pressureEnd~=nil then e.pressureEnd=clamp(tonumber(values.pressureEnd)or 0,0,1)end;if values.timbreEnd~=nil then e.timbreEnd=clamp(tonumber(values.timbreEnd)or 0,-1,1)end;if values.release~=nil then e.release=clamp(tonumber(values.release)or 0,0,1)end;if values.curve~=nil then local c=tostring(values.curve):upper();for _,v in ipairs(M.NOTE_EXPRESSION_CURVES)do if c==v then e.curve=c break end end end;n.expression=e;changed=changed+1 end end;if changed==0 then return nil,"No selected notes"end;p.dirty=true;return changed
end
function M.adjustNoteExpression(p,trackId,patId,ids,field,delta)
 local q=patternById(trackById(p,trackId),patId);if not q then return nil,"Pattern not found"end;field=tostring(field or""):lower();local set={};for _,id in ipairs(ids or{})do set[id]=true end;local changed=0;snapshot(p,"Note Expression");for _,n in ipairs(q.notes or{})do if set[n.id]then local e=M.normalizeNoteExpression(n.expression);if field=="pitch"then e.pitch=clamp(e.pitch+(tonumber(delta)or 0),-48,48)elseif field=="pressure"then e.pressure=clamp(e.pressure+(tonumber(delta)or 0),0,1)elseif field=="timbre"then e.timbre=clamp(e.timbre+(tonumber(delta)or 0),-1,1)elseif field=="pitch_end"then e.pitchEnd=clamp(e.pitchEnd+(tonumber(delta)or 0),-48,48)elseif field=="pressure_end"then e.pressureEnd=clamp(e.pressureEnd+(tonumber(delta)or 0),0,1)elseif field=="timbre_end"then e.timbreEnd=clamp(e.timbreEnd+(tonumber(delta)or 0),-1,1)elseif field=="release"then e.release=clamp(e.release+(tonumber(delta)or 0),0,1)elseif field=="curve"then local idx=1;for i,v in ipairs(M.NOTE_EXPRESSION_CURVES)do if v==e.curve then idx=i break end end;idx=((idx-1+(tonumber(delta)or 1))%#M.NOTE_EXPRESSION_CURVES)+1;e.curve=M.NOTE_EXPRESSION_CURVES[idx]elseif field=="copy"then e.pitchEnd=e.pitch;e.pressureEnd=e.pressure;e.timbreEnd=e.timbre elseif field=="reset"then e=M.normalizeNoteExpression({})else return nil,"Unsupported expression field"end;n.expression=e;changed=changed+1 end end;if changed==0 then return nil,"No selected notes"end;p.dirty=true;return changed
end
-- Pass910: a transactional Piano timing quantizer. Unlike the legacy full-
-- pattern hard snap, this can target one exact note selection, interpolate
-- strength, and use alternating swing grid lines. Preview uses precisely the
-- same target planner as APPLY and never creates a dirty/undo side effect.
-- On invalid input/large selections the entire operation is rejected before
-- snapshot or mutation; expression/velocity/length/IDs are never rewritten.
M.PIANO_TIMING_GRIDS={['1/4']=1,['1/8']=.5,['1/16']=.25,['1/32']=.125}
function M.quantizeNoteSelection(p,trackId,patId,ids,opts)
 local pat=patternById(trackById(p,trackId),patId)
 if not pat then return nil,'Piano pattern not found' end
 opts=type(opts)=='table'and opts or{}
 local function finiteParam(v) return type(v)=='number'and v==v and v~=math.huge and v~=-math.huge end
 local grid=opts.grid==nil and .25 or tonumber(opts.grid)
 if not finiteParam(grid)or(grid~=1 and grid~=.5 and grid~=.25 and grid~=.125)then return nil,'Unsupported timing grid' end
 local strength=opts.strength==nil and 1 or tonumber(opts.strength)
 if not finiteParam(strength)or strength<0 or strength>1 then return nil,'Timing strength must be 0..100%' end
 local swing=opts.swing==nil and 0 or tonumber(opts.swing)
 if not finiteParam(swing)or swing<-.75 or swing>.75 then return nil,'Timing swing must be -75..75%' end
 local wantedIds=nil
 if ids~=nil then
  if type(ids)~='table'then return nil,'Invalid note selection' end
  wantedIds={};for _,id in ipairs(ids)do if type(id)=='string'then wantedIds[id]=true end end
  if next(wantedIds)==nil then return nil,'Select notes before quantizing' end
 end
 local changed={};local targeted,deltaSum,deltaMax=0,0,0
 for _,n in ipairs(pat.notes or{})do
  if wantedIds==nil or wantedIds[n.id]then
   targeted=targeted+1
   -- The full project already has an undo snapshot; fail before making one
   -- when a too-large imported pattern would cause unacceptable work.
   if targeted>16384 then return nil,'Timing edit exceeds 16,384 notes; select a smaller phrase' end
   local start=tonumber(n.start)
   if not finiteParam(start)or start<0 then return nil,'Invalid source note time' end
   local near=math.floor(start/grid)
   local nearest,distance=nil,math.huge
   for slot=math.max(0,near-2),near+3 do
    local gridTime=slot*grid+(slot%2==1 and swing*grid or 0)
    local d=math.abs(start-gridTime)
    if d<distance-1e-12 then nearest,distance=gridTime,d end
   end
   local proposed=math.max(0,start+((nearest or start)-start)*strength)
   local moved=math.abs(proposed-start)
   if moved>1e-10 then
    changed[#changed+1]={note=n,start=proposed};deltaSum=deltaSum+moved
    deltaMax=math.max(deltaMax,moved)
   end
  end
 end
 if targeted==0 then return nil,'No source notes in selected scope' end
 local summary={targeted=targeted,changed=#changed,meanShiftBeats=#changed>0 and deltaSum/#changed or 0,
  maxShiftBeats=deltaMax,grid=grid,strength=strength,swing=swing,preview=opts.preview==true}
 if not opts.preview and #changed>0 then
  snapshot(p,'Piano Timing Quantize')
  for _,change in ipairs(changed)do change.note.start=change.start end
  p.dirty=true
 end
 return summary
end

-- Pass911: reproducible Piano "Feel" humanization. No math.random, note sorting,
-- per-render jitter, or full-pattern rewrite: the same seed and stable note IDs
-- give identical results in desktop/portrait and preview/apply. Simultaneous
-- chord attacks share a time offset so humanization does not arpeggiate chords.
-- The note itself retains pitch, expression, duration and identity. This is a
-- bounded explicit edit with one project snapshot, not a playback-only effect.
function M.humanizeNoteSelection(p,trackId,patId,ids,opts)
 local pat=patternById(trackById(p,trackId),patId)
 if not pat then return nil,'Piano pattern not found' end
 opts=type(opts)=='table'and opts or{}
 local function finiteParam(v)return type(v)=='number'and v==v and v~=math.huge and v~=-math.huge end
 local timeMs=opts.timeMs==nil and 15 or tonumber(opts.timeMs)
 local velPct=opts.velocityPct==nil and 6 or tonumber(opts.velocityPct)
 local seed=opts.seed==nil and 17 or tonumber(opts.seed)
 if not finiteParam(timeMs)or timeMs<0 or timeMs>80 then return nil,'Humanize time range must be 0..80 ms' end
 if not finiteParam(velPct)or velPct<0 or velPct>30 then return nil,'Humanize velocity range must be 0..30%' end
 if not finiteParam(seed)or seed%1~=0 or seed<0 or seed>9999 then return nil,'Humanize seed must be an integer from 0..9999' end
 local bpm=tonumber(p.bpm)
 if not finiteParam(bpm)or bpm<1 or bpm>1000 then return nil,'Invalid project tempo' end
 local wantedIds=nil
 if ids~=nil then
  if type(ids)~='table'then return nil,'Invalid note selection' end
  wantedIds={};for _,id in ipairs(ids)do if type(id)=='string'then wantedIds[id]=true end end
  if next(wantedIds)==nil then return nil,'Select notes before humanizing' end
 end
 local function signedHash(str)
  local h=5381
  for i=1,#str do h=(h*131+str:byte(i))%2147483647 end
  return ((h%20001)-10000)/10000
 end
 local changed={};local targeted,changedTiming,changedVelocity,maxShift,maxVel=0,0,0,0,0
 local timeBeats=timeMs*bpm/60000
 local seenIds={}
 for _,n in ipairs(pat.notes or{})do
  if wantedIds==nil or wantedIds[n.id]then
   targeted=targeted+1
   if targeted>16384 then return nil,'Feel edit exceeds 16,384 notes; select a smaller phrase' end
   local at=tonumber(n.start);local vel=tonumber(n.velocity)
   if not finiteParam(at)or at<0 or at>10000000 then return nil,'Invalid source note time' end
   if not finiteParam(vel)or vel<0 or vel>1 then return nil,'Invalid source note velocity' end
   if type(n.id)~='string'or n.id==''or seenIds[n.id]then return nil,'Invalid or duplicate source note ID' end
   seenIds[n.id]=true
   local chordKey=string.format('%.9f',at)
   local deltaTime=signedHash('time|'..seed..'|'..chordKey)*timeBeats
   local deltaVel=signedHash('velocity|'..seed..'|'..n.id)*(velPct/100)
   local newStart=math.max(0,at+deltaTime)
   local newVelocity=math.max(0,math.min(1,vel+deltaVel))
   local dt=math.abs(newStart-at);local dv=math.abs(newVelocity-vel)
   if dt>1e-10 or dv>1e-10 then
    changed[#changed+1]={note=n,start=newStart,velocity=newVelocity}
    if dt>1e-10 then changedTiming=changedTiming+1 end
    if dv>1e-10 then changedVelocity=changedVelocity+1 end
    maxShift=math.max(maxShift,dt)
    maxVel=math.max(maxVel,dv)
   end
  end
 end
 if targeted==0 then return nil,'No source notes in selected scope' end
 local summary={targeted=targeted,changed=#changed,timeChanged=changedTiming,velocityChanged=changedVelocity,
  maxShiftBeats=maxShift,maxVelocityDelta=maxVel,timeMs=timeMs,velocityPct=velPct,seed=seed,preview=opts.preview==true}
 if not opts.preview and #changed>0 then
  snapshot(p,'Piano Timing Humanize')
  for _,q in ipairs(changed)do q.note.start=q.start;q.note.velocity=q.velocity end
  p.dirty=true
 end
 return summary
end

function M.quantizeNotes(p,trackId,patId,grid) local q=patternById(trackById(p,trackId),patId);if not q then return false end;snapshot(p,"Quantize Notes");grid=tonumber(grid) or .25;for _,n in ipairs(q.notes) do n.start=math.floor(n.start/grid+.5)*grid end;return true end
function M.scaleNotes(p,rootPitch)
 local sc=M.SCALES[p.scale] or M.SCALES.Chromatic;local allowed={};for _,v in ipairs(sc) do allowed[v]=true end;local root=rootOf(p.key);local out={};for oct=-2,9 do for _,v in ipairs(sc) do local n=(rootPitch or 60)+oct*12+root+v;if n>=0 and n<=127 then out[#out+1]=n end end end;table.sort(out);return out
end
function M.lockPitch(p,pitch)
 if p.scale=="Chromatic" then return math.max(0,math.min(127,math.floor(pitch+.5))) end;local root=rootOf(p.key);local pc=((math.floor(pitch)-root)%12+12)%12;local best,d=nil,99;for _,x in ipairs(M.SCALES[p.scale] or {}) do local q=math.abs(x-pc);if q<d then best,d=x,q end end;return math.max(0,math.min(127,math.floor(pitch/12)*12+root+(best or pc)))
end
function M.noteName(pitch)
 pitch=math.floor(tonumber(pitch)or 60);local pc=((pitch%12)+12)%12;return M.KEYS[pc+1] or "C"
end
function M.scalePitchClasses(p)
 local out={};local root=rootOf(p and p.key or "C");for _,iv in ipairs(M.SCALES[p and p.scale or "Chromatic"] or M.SCALES.Chromatic)do out[(root+iv)%12]=true end;return out,root
end
local function harmonyDefaultType(p)
 local name=tostring(p and p.scale or ""):lower();if name:find("minor",1,true)or name=="dorian"or name=="phrygian"or name=="blues"then return "Minor"end;return "Major"
end
local function normalizeHarmonyLane(p,lane)
 if type(lane)~="table"then return nil end;lane.enabled=lane.enabled~=false;lane.slots=type(lane.slots)=="table"and lane.slots or{};for i=#lane.slots,1,-1 do if type(lane.slots[i])~="table"then table.remove(lane.slots,i)end end
 for i,q in ipairs(lane.slots)do q.rootPitch=math.max(0,math.min(127,math.floor(tonumber(q.rootPitch)or(rootOf(p.key)+48))));local ok=false;for _,t in ipairs(M.HARMONY_CHORD_TYPES)do if q.chordType==t then ok=true;break end end;q.chordType=ok and q.chordType or harmonyDefaultType(p);q.bars=math.max(.25,math.min(16,tonumber(q.bars)or 1));q.label=tostring(q.label or""):sub(1,32) end
 lane.mood=tostring(lane.mood or "FESTIVAL"):upper();return lane
end
function M.harmonyLane(p,create)
 if not p then return nil end;if p.harmonyLane==nil and create then p.harmonyLane={enabled=true,slots={},mood="FESTIVAL"}end;return normalizeHarmonyLane(p,p.harmonyLane)
end
function M.generateHarmonyLane(p,mood,bars)
 if not p then return nil end;snapshot(p,"Generate Harmony Lane");mood=tostring(mood or "FESTIVAL"):upper();bars=math.max(1,math.min(16,math.floor(tonumber(bars)or 8)));local roots=M.progression(p,mood);local lane={enabled=true,slots={},mood=mood};local typ=harmonyDefaultType(p)
 for i=1,bars do lane.slots[i]={rootPitch=roots[((i-1)%#roots)+1],chordType=typ,bars=1,label="BAR "..i}end;p.harmonyLane=lane;p.dirty=true;return lane
end
function M.setHarmonySlot(p,index,values)
 local lane=M.harmonyLane(p,true);if not lane then return false end;index=math.max(1,math.min(16,math.floor(tonumber(index)or 1)));snapshot(p,"Edit Harmony");while #lane.slots<index do lane.slots[#lane.slots+1]={rootPitch=rootOf(p.key)+48,chordType=harmonyDefaultType(p),bars=1,label="BAR "..(#lane.slots+1)}end;local q=lane.slots[index];values=values or{}
 if values.rootPitch~=nil then q.rootPitch=math.max(0,math.min(127,math.floor(tonumber(values.rootPitch)or q.rootPitch)))end;if values.chordType~=nil then for _,t in ipairs(M.HARMONY_CHORD_TYPES)do if values.chordType==t then q.chordType=t;break end end end;if values.bars~=nil then q.bars=math.max(.25,math.min(16,tonumber(values.bars)or q.bars))end;p.dirty=true;return q
end
function M.harmonyChordAt(p,bar)
 local lane=M.harmonyLane(p,false);if not(lane and lane.enabled and #lane.slots>0)then return nil end;local at=math.max(0,tonumber(bar)or 0);local cursor=0;for _,q in ipairs(lane.slots)do local len=tonumber(q.bars)or 1;if at<cursor+len then return q end;cursor=cursor+len end;local total=math.max(.25,cursor);local wrapped=at%total;cursor=0;for _,q in ipairs(lane.slots)do local len=tonumber(q.bars)or 1;if wrapped<cursor+len then return q end;cursor=cursor+len end;return lane.slots[1]
end
function M.applyHarmonyToPattern(p,trackId,patId,startBeat,count)
 local pat=patternById(trackById(p,trackId),patId);local lane=M.harmonyLane(p,false);if not(pat and lane and #lane.slots>0)then return 0 end;snapshot(p,"Apply Harmony Lane");startBeat=math.max(0,tonumber(startBeat)or 0);count=math.max(1,math.min(#lane.slots,math.floor(tonumber(count)or #lane.slots)));local made=0;local at=startBeat
 for i=1,count do local q=lane.slots[i];local shape=M.CHORDS[q.chordType]or M.CHORDS.Major;local beats=math.max(.25,(tonumber(q.bars)or 1)*M.quarterBeatsPerBar(p));for _,iv in ipairs(shape)do pat.notes[#pat.notes+1]={id=newId("note"),start=at,length=beats*.92,pitch=M.lockPitch(p,(tonumber(q.rootPitch)or 60)+iv),velocity=.78};made=made+1 end;at=at+beats end;p.dirty=true;return made
end
function M.insertChord(p,trackId,patId,start,rootPitch,chordType,length)
 local q=patternById(trackById(p,trackId),patId);if not q then return false end;snapshot(p,"Insert Chord");local shape=M.CHORDS[chordType] or M.CHORDS.Major;for _,iv in ipairs(shape) do q.notes[#q.notes+1]={id=newId("note"),start=start or 0,length=length or 4,pitch=M.lockPitch(p,(rootPitch or 60)+iv),velocity=.78} end;p.dirty=true;return true
end
local PROGRESSIONS={UPLIFTING={1,5,6,4},DARK={1,6,3,7},EMOTIONAL={6,4,1,5},FESTIVAL={1,5,6,4},TRANCE={6,4,1,5},HARD={1,7,6,7}}
function M.progression(p,mood) local deg=PROGRESSIONS[tostring(mood or "FESTIVAL"):upper()] or PROGRESSIONS.FESTIVAL;local sc=M.SCALES[p.scale] or M.SCALES["Natural Minor"];local out={};for _,d in ipairs(deg) do local idx=((d-1)%#sc)+1;out[#out+1]=rootOf(p.key)+sc[idx]+48 end;return out end
function M.generateMelody(p,bars,seed)
 local rnd=tonumber(seed) or 17;local sc=M.scaleNotes(p,60);local out={};bars=math.max(1,math.floor(bars or 4));local harmony=M.harmonyLane(p,false)
 for s=0,bars*16-1 do if (s%4==0) or ((rnd+s*37)%11<3) then local pitch
  if harmony and harmony.enabled and #harmony.slots>0 then local chord=M.harmonyChordAt(p,s/16);local shape=chord and(M.CHORDS[chord.chordType]or M.CHORDS.Major)or M.CHORDS.Major;local root=chord and chord.rootPitch or 48;while root<54 do root=root+12 end;while root>72 do root=root-12 end;if s%4==0 then pitch=M.lockPitch(p,root+shape[((rnd+s)%#shape)+1])else local drift=((rnd+s*13)%9)-4;pitch=M.lockPitch(p,root+drift)end
  else local idx=((rnd+s*13)%#sc)+1;pitch=sc[idx]end
  out[#out+1]={start=s/4,length=((s%4==0) and .75 or .25),pitch=pitch,velocity=.62+((rnd+s*7)%30)/100} end end;return out
end
function M.generateBassline(p,bars,style) local roots=M.progression(p,(style=="Trance" and "TRANCE") or "FESTIVAL");local harmony=M.harmonyLane(p,false);local out={};for b=0,(bars or 4)*4-1 do local root;if harmony and harmony.enabled and #harmony.slots>0 then local chord=M.harmonyChordAt(p,b/4);root=chord and chord.rootPitch or roots[(math.floor(b/4)%#roots)+1]else root=roots[(math.floor(b/4)%#roots)+1]end;out[#out+1]={start=b,length=.75,pitch=math.max(0,root-24),velocity=(b%4==0) and .95 or .78} end;return out end
function M.arpeggiate(notes,rate,mode,octaves,bars)
 local pool={};for o=0,(octaves or 1)-1 do for _,n in ipairs(notes or {}) do pool[#pool+1]=n+o*12 end end;table.sort(pool);local out={};local steps=math.floor((bars or 1)*4/(rate or .25));for i=0,steps-1 do local idx;if mode=="Down" then idx=#pool-(i%#pool) elseif mode=="Up/Down" then local span=math.max(1,#pool*2-2);local z=i%span;idx=z<#pool and z+1 or (#pool-(z-#pool+1)) elseif mode=="Random" then idx=((i*17+7)%#pool)+1 else idx=(i%#pool)+1 end;out[#out+1]={start=i*(rate or .25),length=(rate or .25)*.8,pitch=pool[idx],velocity=.75} end;return out
end
function M.setSampler(p,trackId,patId,laneId,values)
 local l=laneById(patternById(trackById(p,trackId),patId),laneId);if not l then return false end;snapshot(p,"Sampler Edit");l.sampler=l.sampler or {start=0,finish=1,normalize=false,reverse=false,fadeIn=0,fadeOut=0,pitch=0,tune=0,mode="ONE SHOT"}
 for k,v in pairs(values or {}) do l.sampler[k]=v end;l.sampler.start=clamp(l.sampler.start or 0,0,.999);l.sampler.finish=clamp(l.sampler.finish or 1,l.sampler.start+.001,1);l.sampler.pitch=clamp(l.sampler.pitch or 0,-24,24);l.sampler.tune=clamp(l.sampler.tune or 0,-100,100);l.sampler.fadeIn=clamp(l.sampler.fadeIn or 0,0,5);l.sampler.fadeOut=clamp(l.sampler.fadeOut or 0,0,5);if l.sampler.filterCutoff~=nil then l.sampler.filterCutoff=clamp(l.sampler.filterCutoff,40,18000)end;if l.sampler.attack~=nil then l.sampler.attack=clamp(l.sampler.attack,0,5)end;if l.sampler.decay~=nil then l.sampler.decay=clamp(l.sampler.decay,0,5)end;if l.sampler.sustain~=nil then l.sampler.sustain=clamp(l.sampler.sustain,0,1)end;if l.sampler.release~=nil then l.sampler.release=clamp(l.sampler.release,0,5)end;if l.sampler.velocitySensitivity~=nil then l.sampler.velocitySensitivity=clamp(l.sampler.velocitySensitivity,0,1)end;return l.sampler
end
function M.assignLaneSample(p,trackId,patId,laneId,rel)
 local l=laneById(patternById(trackById(p,trackId),patId),laneId);rel=tostring(rel or"");if not l then return false,"Lane is unavailable"end;if rel==""then return false,"Sample path is empty"end;snapshot(p,"Assign Sample");l.sample=rel;l.sampler=l.sampler or{start=0,finish=1,normalize=false,reverse=false,fadeIn=0,fadeOut=0,pitch=0,tune=0,mode="ONE SHOT"};return l
end
function M.clearLaneSample(p,trackId,patId,laneId)
 local l=laneById(patternById(trackById(p,trackId),patId),laneId);if not l then return false,"Lane is unavailable"end;snapshot(p,"Clear Sample");l.sample="";l.sampler=nil;l.sliceIndex=nil;l.sliceLabel=nil;l.steps={};p.dirty=true;return l
end
function M.commitPadRecording(p,trackId,patId,hits,opts)
 opts=opts or {};local tr=trackById(p,trackId);local pat=patternById(tr,patId);if not pat or type(hits)~="table" or #hits==0 then return 0 end;snapshot(p,"Record Pads")
 local steps=math.max(16,math.min(64,math.floor(tonumber(opts.steps) or pat.steps or 16)));pat.steps=steps;local bpm=tonumber(opts.bpm) or p.bpm or 128;local start=tonumber(opts.startTime) or hits[1].time or 0;local grid=tonumber(opts.grid) or .25;local laneForPad={};local samples=opts.samples or {}
 for _,lane in ipairs(pat.lanes or {}) do local pi=tonumber((lane.name or ""):match("PAD (%d+)"));if pi then laneForPad[pi]=lane end end
 local wrote=0
 for _,h in ipairs(hits) do local pad=math.max(1,math.min(16,math.floor(tonumber(h.pad) or 1)));local lane=laneForPad[pad];if not lane then lane=defaultLane(string.format("PAD %02d",pad),samples[pad] or h.sample or "drums/percussion/perc_01.wav");lane.length=steps;pat.lanes[#pat.lanes+1]=lane;laneForPad[pad]=lane end
  if samples[pad] then lane.sample=samples[pad] elseif h.sample then lane.sample=h.sample end;local beats=math.max(0,((tonumber(h.time) or start)-start)*bpm/60);local qb=math.floor(beats/grid+.5)*grid;local idx=(math.floor(qb*4+.5)%steps)+1;local st=lane.steps[idx] or {on=true,velocity=.9,probability=1,pitch=0,nudge=0,accent=false,retrigger=1,roll=1,length=1};st.on=true;st.velocity=clamp(h.velocity or st.velocity or .9,0,1);lane.steps[idx]=st;wrote=wrote+1
 end;p.dirty=true;return wrote
end
function M.commitNoteCapture(p,trackId,patId,events,opts)
 opts=opts or{};local pat=patternById(trackById(p,trackId),patId);if not pat or type(events)~="table"or #events==0 then return 0 end;snapshot(p,"Capture Recent Notes");local bpm=tonumber(opts.bpm)or p.bpm or 128;local grid=math.max(.03125,tonumber(opts.grid)or .25);local start=tonumber(opts.startTime)or(events[1]and events[1].time)or 0;local span=math.max(.25,tonumber(opts.patternBeats)or((pat.steps or 16)/4));local wrote=0
 for _,e in ipairs(events)do local beat=tonumber(e.beat);if beat==nil then beat=math.max(0,((tonumber(e.time)or start)-start)*bpm/60)end;local at=math.floor(beat/grid+.5)*grid;at=at%span;local pitch=math.max(0,math.min(127,math.floor((tonumber(e.pitch)or 60)+.5)));if p.projectSettings and p.projectSettings.scaleLock then pitch=M.lockPitch(p,pitch)end;pat.notes[#pat.notes+1]={id=newId("note"),start=at,length=math.max(.0625,tonumber(e.length)or grid),pitch=pitch,velocity=clamp(e.velocity or .86,0,1)};wrote=wrote+1 end;p.dirty=true;return wrote
end
function M.automationCurveName(curve)
 curve=tostring(curve or"linear"):lower();for _,v in ipairs(M.AUTOMATION_CURVES)do if curve==v then return v end end;return"linear"
end
function M.automationCurveFraction(curve,f,tension)
 f=clamp(tonumber(f)or 0,0,1);curve=M.automationCurveName(curve);if curve=="hold"then return 0 end
 tension=clamp(tonumber(tension)or 0,-1,1);if tension>0 then f=f^(1+3*tension)elseif tension<0 then f=1-(1-f)^(1-3*tension)end
 if curve=="smooth"or curve=="s_curve"then f=f*f*(3-2*f)elseif curve=="ease_in"then f=f*f elseif curve=="ease_out"then f=1-(1-f)*(1-f)end;return clamp(f,0,1)
end
do
local function insertAutomation(target,param,time,value,curve,tension)
 target.automation=target.automation or {}
 local points=target.automation[param] or {}
 target.automation[param]=points
 points[#points+1]={id=newId("auto"),time=math.max(0,tonumber(time) or 0),value=tonumber(value) or 0,
  curve=M.automationCurveName(curve),tension=clamp(tonumber(tension) or 0,-1,1)}
 table.sort(points,function(a,b)return a.time<b.time end)
 return true
end
function M.addAutomation(p,trackId,param,time,value,curve,tension)
 local target=trackId=="MASTER" and p.master or trackById(p,trackId)
 if not target then return false end
 snapshot(p,"Automation")
 return insertAutomation(target,param,time,value,curve,tension)
end
function M.automationAt(points,t,default) if type(points)~="table" or #points==0 then return default end;if t<=points[1].time then return points[1].value end;for i=1,#points-1 do local a,b=points[i],points[i+1];if t<=b.time then local f=M.automationCurveFraction(a.curve,(t-a.time)/math.max(.0001,b.time-a.time),a.tension);return a.value+(b.value-a.value)*f end end;return points[#points].value end
function M.busNames(p) local out={"MASTER"};local seen={MASTER=true};for n in pairs(p.buses or {})do if not seen[n]then out[#out+1]=n;seen[n]=true end end;table.sort(out,function(a,b)if a=="MASTER"then return true elseif b=="MASTER"then return false else return a<b end end);return out end
local function busName(name)
 name=tostring(name or "MASTER"):upper():gsub("[^%w _%-]",""):sub(1,24)
 return name~="" and name or "MASTER"
end
local function initializeBus(p,name)
 p.buses=p.buses or {}
 local b=p.buses[name] or {}
 p.buses[name]=b
 b.volume=tonumber(b.volume) or 1
 b.pan=tonumber(b.pan) or 0
 b.effects=b.effects or {}
 b.automation=b.automation or {}
 b.sends=b.sends or {reverb=0,delay=0}
 return b
end
function M.ensureBus(p,name)
 name=busName(name)
 if not(p.buses and p.buses[name]) then snapshot(p,"Add Bus") end
 return initializeBus(p,name),name
end
-- One post-fader parallel send per track, independent of the reverb and delay sends.
function M.setAuxSend(p,trackId,name,amount)
 local tr=trackById(p,trackId)
 if not tr or type(amount)~="number" or amount~=amount or amount<0 or amount>1 then return nil,"Invalid return send" end
 name=busName(name or "AUX RETURN")
 snapshot(p,"Set parallel return send")
 initializeBus(p,name);tr.sends=tr.sends or {};tr.sends.auxBus=name;tr.sends.auxAmount=amount
 return true
end
function M.setTrackBus(p,trackId,name)
 local track=trackById(p,trackId)
 if not track then return false end
 name=busName(name)
 snapshot(p,"Route Track")
 initializeBus(p,name)
 track.bus=name
 return true,name
end
function M.addBusEffect(p,name,fx)
 name=busName(name)
 snapshot(p,"Bus Effect")
 local bus=initializeBus(p,name)
 local effect=normalizeEffectEntry(fx or {type="eq",low=0,mid=0,high=0})
 bus.effects[#bus.effects+1]=effect
 return effect,name
end
function M.addBusAutomation(p,name,param,time,value,curve,tension)
 name=busName(name)
 snapshot(p,"Bus Automation")
 return insertAutomation(initializeBus(p,name),param,time,value,curve,tension)
end
end
function M.setLaneChoke(p,trackId,patId,laneId,group) local l=laneById(patternById(trackById(p,trackId),patId),laneId);if not l then return false end;snapshot(p,"Choke Group");group=tostring(group or ""):sub(1,24);l.choke=group~=""and group or nil;return true end
local function automationTarget(p,targetId,readOnly)
 targetId=tostring(targetId or "")
 if targetId=="MASTER"then
  if not readOnly then p.master.automation=p.master.automation or {} end
  return p.master
 end
 local bn=targetId:match("^BUS:(.+)$")
 if bn then
  if readOnly then return (p.buses or {})[bn]end
  local b=M.ensureBus(p,bn);b.automation=b.automation or {};return b
 end
 local tr=trackById(p,targetId)
 if tr and not readOnly then tr.automation=tr.automation or {}end
 return tr
end
function M.automationPointId(q)if type(q)~="table"then return nil end;if type(q.id)~="string"or q.id==""then q.id=newId("auto")end;return q.id end
-- Pass1073/dev439: non-mutating automation lookups for passive workstation rendering.
-- The editable path remains identity-preserving, including point repair and undo.
function M.automationPoints(p,targetId,param,readOnly)
 local t=automationTarget(p,targetId,readOnly==true);if not t then return {}end
 if readOnly then
  local pts=t.automation and t.automation[param]
  return type(pts)=="table" and pts or {}
 end
 t.automation=t.automation or {};t.automation[param]=t.automation[param] or {}
 for _,q in ipairs(t.automation[param])do M.automationPointId(q);q.curve=M.automationCurveName(q.curve);q.tension=clamp(tonumber(q.tension)or 0,-1,1)end
 return t.automation[param]
end
function M.batchAutomationEdit(p,targetId,param,ids,opts)
 local pts=M.automationPoints(p,targetId,param);opts=opts or{};local selected={};if type(ids)=="table"then for k,v in pairs(ids)do if type(k)=="number"then selected[tostring(v)]=true elseif v then selected[tostring(k)]=true end end end;local chosen={};for _,q in ipairs(pts)do if selected[tostring(M.automationPointId(q))]then chosen[#chosen+1]=q end end;if#chosen==0 then return 0,"No automation points selected"end
 snapshot(p,opts.delete and"Delete Automation Points"or"Edit Automation Points")
 if opts.delete then for i=#pts,1,-1 do if selected[tostring(M.automationPointId(pts[i]))]then table.remove(pts,i)end end;p.dirty=true;return#chosen end
 -- Studio drags use total travel from the pointer-down snapshot. Check
 -- only the edge being approached, so an existing out-of-range point
 -- can move inward without snapping to the canvas on the first edit.
 if opts.dragOrigin then
  local origin=opts.dragOrigin
  local function shifted(start,delta,lo,hi)
   if delta==0 then return start end
   if delta<0 then
    if delta<=lo-start then return lo end
    return math.max(lo,start+delta)
   end
   if delta>=hi-start then return hi end
   return math.min(hi,start+delta)
  end
  for _,q in ipairs(chosen)do
   local initial=origin.points[q.id]
   q.time=shifted(initial.time,opts.deltaTime,0,origin.duration)
   q.value=shifted(initial.value,opts.deltaValue,origin.lo,origin.hi)
  end
  table.sort(pts,function(a,b)return(tonumber(a.time)or 0)<(tonumber(b.time)or 0)end)
  p.dirty=true;return#chosen,opts.deltaTime,opts.deltaValue
 end
 local dt=tonumber(opts.deltaTime)or 0;if dt<0 then local mn=math.huge;for _,q in ipairs(chosen)do mn=math.min(mn,tonumber(q.time)or 0)end;dt=math.max(dt,-mn)end
 local dv=tonumber(opts.deltaValue)or 0;local lo=tonumber(opts.minValue);local hi=tonumber(opts.maxValue);if lo and hi and hi<lo then lo,hi=hi,lo end;if dv~=0 and(lo or hi)then local mn,mx=math.huge,-math.huge;for _,q in ipairs(chosen)do local v=tonumber(q.value)or 0;mn=math.min(mn,v);mx=math.max(mx,v)end;if lo then dv=math.max(dv,lo-mn)end;if hi then dv=math.min(dv,hi-mx)end end
 local curve=opts.curve~=nil and M.automationCurveName(opts.curve)or nil;local dten=tonumber(opts.deltaTension)or 0
 for _,q in ipairs(chosen)do if dt~=0 then q.time=math.max(0,(tonumber(q.time)or 0)+dt)end;if dv~=0 then q.value=(tonumber(q.value)or 0)+dv end;if curve then q.curve=curve end;if dten~=0 then q.tension=clamp((tonumber(q.tension)or 0)+dten,-1,1)end end
 table.sort(pts,function(a,b)return(tonumber(a.time)or 0)<(tonumber(b.time)or 0)end);p.dirty=true;return#chosen,dt,dv
end
function M.automationPointIndexById(p,targetId,param,id)
 id=tostring(id or"");if id==""then return nil end;for i,q in ipairs(M.automationPoints(p,targetId,param))do if tostring(M.automationPointId(q))==id then return i,q end end;return nil
end
function M.setAutomationPoint(p,targetId,param,index,values)
 local pts=M.automationPoints(p,targetId,param);index=math.floor(tonumber(index)or 0);if index<1 or index>#pts then return false end;snapshot(p,"Edit Automation");local q=pts[index];values=values or {};if values.time~=nil then q.time=math.max(0,tonumber(values.time)or q.time)end;if values.value~=nil then q.value=tonumber(values.value)or q.value end;if values.curve~=nil then q.curve=M.automationCurveName(values.curve)end;if values.tension~=nil then q.tension=clamp(tonumber(values.tension)or 0,-1,1)end;table.sort(pts,function(a,b)return a.time<b.time end);return true
end
function M.automationShapePoints(shape,startTime,endTime,lowValue,highValue,opts)
 opts=opts or{};shape=tostring(shape or"RAMP UP"):upper();startTime=math.max(0,tonumber(startTime)or 0);endTime=math.max(startTime+.001,tonumber(endTime)or(startTime+1));lowValue=tonumber(lowValue)or 0;highValue=tonumber(highValue)or 1;if highValue<lowValue then lowValue,highValue=highValue,lowValue end;local span=endTime-startTime;local mid=(lowValue+highValue)*.5;local out={}
 local function put(frac,value,curve,tension)out[#out+1]={id=newId("auto"),time=startTime+span*frac,value=value,curve=M.automationCurveName(curve),tension=clamp(tonumber(tension)or 0,-1,1)}end
 if shape=="RAMP DOWN"then put(0,highValue,"linear");put(1,lowValue,"linear")
 elseif shape=="SINE"then put(0,mid,"smooth");put(.25,highValue,"smooth");put(.5,mid,"smooth");put(.75,lowValue,"smooth");put(1,mid,"smooth")
 elseif shape=="TRIANGLE"then put(0,lowValue,"linear");put(.5,highValue,"linear");put(1,lowValue,"linear")
 elseif shape=="SQUARE"then put(0,lowValue,"hold");put(.5,highValue,"hold");put(1,lowValue,"linear")
 elseif shape=="ADSR"then local sustain=lowValue+(highValue-lowValue)*clamp(tonumber(opts.sustain)or .7,0,1);put(0,lowValue,"ease_out");put(.15,highValue,"ease_out");put(.35,sustain,"smooth");put(.8,sustain,"hold");put(1,lowValue,"linear")
 else put(0,lowValue,"linear");put(1,highValue,"linear")end;return out
end
function M.insertAutomationShape(p,targetId,param,startTime,endTime,shape,lowValue,highValue,opts)
 local target=automationTarget(p,targetId);if not target then return nil,"Automation target not found"end;param=tostring(param or"");if param==""then return nil,"Automation parameter is empty"end;startTime=math.max(0,tonumber(startTime)or 0);endTime=math.max(startTime+.001,tonumber(endTime)or(startTime+1));target.automation=target.automation or{};target.automation[param]=target.automation[param]or{};local generated=M.automationShapePoints(shape,startTime,endTime,lowValue,highValue,opts);snapshot(p,"Insert Automation Shape");local pts=target.automation[param];for i=#pts,1,-1 do local tm=tonumber(pts[i].time)or 0;if tm>=startTime-1e-9 and tm<=endTime+1e-9 then table.remove(pts,i)end end;for _,q in ipairs(generated)do pts[#pts+1]=q end;table.sort(pts,function(a,b)return(tonumber(a.time)or 0)<(tonumber(b.time)or 0)end);p.dirty=true;return #generated,generated
end
function M.deleteAutomationPoint(p,targetId,param,index) local pts=M.automationPoints(p,targetId,param);index=math.floor(tonumber(index)or 0);if index<1 or index>#pts then return false end;snapshot(p,"Delete Automation");table.remove(pts,index);return true end
function M.addAutomationTarget(p,targetId,param,time,value,curve,tension)
 targetId=tostring(targetId or "")
 local bus=targetId:match("^BUS:(.+)$")
 if bus then return M.addBusAutomation(p,bus,param,time,value,curve,tension) end
 return M.addAutomation(p,targetId,param,time,value,curve,tension)
end
function M.writeAutomationPoint(p,targetId,param,time,value,opts)
 local target=automationTarget(p,targetId);if not target then return nil,"Automation target not found"end;opts=opts or{};target.automation=target.automation or{};param=tostring(param or"");if param==""then return nil,"Automation parameter is empty"end;target.automation[param]=target.automation[param]or{};local pts=target.automation[param];time=math.max(0,tonumber(time)or 0);value=tonumber(value)or 0;local thin=math.max(.001,(tonumber(opts.thinMs)or(M.automationSettings(p).thinMs or 80))/1000);local overwrite=opts.overwrite==true;local window=math.max(thin,tonumber(opts.window)or thin)
 if overwrite then for i=#pts,1,-1 do local q=pts[i];if math.abs((tonumber(q.time)or 0)-time)<=window then table.remove(pts,i)end end end
 local nearest,dist=nil,math.huge;for i,q in ipairs(pts)do local d=math.abs((tonumber(q.time)or 0)-time);if d<dist then nearest,dist=i,d end end
 if nearest and dist<=thin then local q=pts[nearest];q.time=time;q.value=value;q.curve=M.automationCurveName(opts.curve or q.curve or"smooth");if opts.tension~=nil then q.tension=clamp(tonumber(opts.tension)or 0,-1,1)elseif q.tension==nil then q.tension=0 end;table.sort(pts,function(a,b)return a.time<b.time end);p.dirty=true;p._changeSerial=(tonumber(p._changeSerial)or 0)+1;return q,"replace" end
 local q={id=newId("auto"),time=time,value=value,curve=M.automationCurveName(opts.curve or"smooth"),tension=clamp(tonumber(opts.tension)or 0,-1,1)};pts[#pts+1]=q;table.sort(pts,function(a,b)return a.time<b.time end);p.dirty=true;p._changeSerial=(tonumber(p._changeSerial)or 0)+1;return q,"add"
end
function M.automationSnapshot(p,targetId,param)
 local pts=M.automationPoints(p,targetId,param);return deepcopy(pts)
end
function M.effectAutomationKey(effectId,param)return"fx:"..tostring(effectId or"")..":"..tostring(param or"")end
function M.effectAutomationParams(fx)
 local typ=tostring(fx and fx.type or""):lower();if typ=="lowpass"or typ=="highpass"then return{"cutoff"}elseif typ=="eq"then return{"low","mid","high"}elseif typ=="compressor"then return{"threshold","ratio","attack","release","makeup"}elseif typ=="chorus"then return{"rate","depth","mix"}elseif typ=="distortion"then return{"drive"}elseif typ=="saturation"then return{"amount"}elseif typ=="bitcrusher"then return{"bits"}end;return{}
end
function M.effectAutomationLane(p,targetId,effectId,param)
 return M.automationPoints(p,targetId,M.effectAutomationKey(effectId,param))
end
-- PASS82: usability-first composition helpers.  These deliberately reuse the
-- existing scene/pattern/harmony model so "easy" workflows never create a
-- second incompatible song format.
M.SMART_CREATE_MODES={"DRUMS","CHORDS","MELODY","SAMPLE","LOOPS","LIVE PADS","BLANK"}
M.SONG_BUILDER_STYLES={"EDM","SHORT","POP","LOOP PERFORMANCE"}
local function sceneById(p,id)
 for _,q in ipairs(p and p.scenes or{})do if q.id==id then return q end end
end
local function patternVariationB(p,pat)
 -- Keep the source musical idea recognizable.  A B variation only adds a
 -- restrained end-of-phrase percussion hit and shapes existing note dynamics;
 -- it never destroys the source pattern.
 for _,lane in ipairs(pat.lanes or{})do
  local name=tostring(lane.name or""):lower();local n=math.max(1,math.min(64,math.floor(tonumber(lane.length)or tonumber(pat.steps)or 16)))
  if not name:find("kick",1,true) and (name:find("snare",1,true)or name:find("clap",1,true)or name:find("hat",1,true)or name:find("perc",1,true))then
   local at=math.max(1,n-1);local st=lane.steps[at]or{on=false,velocity=.72,probability=1,pitch=0,nudge=0,accent=false,retrigger=1,roll=1,length=1,condition="ALWAYS"};st.on=true;st.velocity=clamp(st.velocity or .72,.42,.88);lane.steps[at]=st
  end
 end
 for i,n in ipairs(pat.notes or{})do n.velocity=clamp((tonumber(n.velocity)or .8)+((i%2==0)and .05 or-.04),.35,1)end
end
function M.duplicateSceneIdea(p,sceneId,kind,name)
 local src=sceneById(p,sceneId);if not src then return nil,"Scene not found"end;snapshot(p,"Duplicate Scene Idea")
 local out={id=newId("scene"),name=tostring(name or(src.name..(kind=="B"and" B"or" COPY"))):sub(1,48),bars=math.max(.25,tonumber(src.bars)or 4),patterns={}}
 for trackId,patId in pairs(src.patterns or{})do
  local tr=trackById(p,trackId);local pat=patternById(tr,patId)
  if tr and pat then local cp=deepcopy(pat);newPatternIdentity(cp);cp.name=(tostring(pat.name or"PATTERN")..(kind=="B"and" B"or" COPY")):sub(1,48);if kind=="B"then patternVariationB(p,cp)end;tr.patterns[#tr.patterns+1]=cp;out.patterns[trackId]=cp.id end
 end
 p.scenes[#p.scenes+1]=out;p.dirty=true;return out
end
local function namedScene(p,needle)
 needle=tostring(needle or""):upper();for _,q in ipairs(p.scenes or{})do if tostring(q.name or""):upper():find(needle,1,true)then return q end end
end
function M.buildSongFromScenes(p,style)
 if not p or #(p.scenes or{})==0 then return false,"Create an idea first"end
 style=tostring(style or"EDM"):upper();local list=p.scenes
 local function pick(name,fallback)return namedScene(p,name)or list[math.max(1,math.min(#list,fallback or 1))]end
 local seq
 if style=="SHORT"then seq={pick("INTRO",1),pick("DROP",2),pick("BREAK",3),pick("DROP",2)}
 elseif style=="POP"then seq={pick("INTRO",1),pick("VERSE",1),pick("DROP",2),pick("VERSE",1),pick("BREAK",3),pick("DROP",2),pick("OUTRO",#list)}
 elseif style=="LOOP PERFORMANCE"then seq={list[1],list[2]or list[1],list[3]or list[1],list[4]or list[2]or list[1]}
 else seq={pick("INTRO",1),pick("BUILD",2),pick("DROP",3),pick("BREAK",4),pick("BUILD",2),pick("DROP",3),pick("OUTRO",#list)}end
 snapshot(p,"Build Song From Ideas");p.arrangement={};local at=0
 for _,sc in ipairs(seq)do if sc then local bars=math.max(.25,tonumber(sc.bars)or 4);p.arrangement[#p.arrangement+1]={id=newId("arr"),sceneId=sc.id,startBar=at,bars=bars};at=at+bars end end
 p.dirty=true;return true,#p.arrangement
end
function M.chordPads(p,octave)
 if not p then return{}end;local scale=M.SCALES[p.scale]or M.SCALES["Natural Minor"]or{0,2,3,5,7,8,10};local root=rootOf(p.key);local base=(tonumber(octave)or 4)*12+12;local out={};local n=#scale
 local function degreePitch(i,step)local j=((i-1+step)%n)+1;local oct=math.floor((i-1+step)/n);return scale[j]+oct*12 end
 for i=1,math.min(8,n)do local r=degreePitch(i,0);local third=degreePitch(i,2)-r;local fifth=degreePitch(i,4)-r;local typ=(third==4 and fifth==7)and"Major"or((third==3 and fifth==7)and"Minor"or"Power Chord");local pitch=base+root+r;out[#out+1]={degree=i,rootPitch=math.max(0,math.min(127,pitch)),chordType=typ,label=M.noteName(pitch).." "..typ}end
 return out
end
function M.insertChordPad(p,trackId,patId,padIndex,startBeat,lengthBeats)
 local pads=M.chordPads(p,4);local q=pads[math.max(1,math.min(#pads,math.floor(tonumber(padIndex)or 1)))];if not q then return false,"Chord pad unavailable"end
 return M.insertChord(p,trackId,patId,math.max(0,tonumber(startBeat)or 0),q.rootPitch,q.chordType,math.max(.25,tonumber(lengthBeats)or M.quarterBeatsPerBar(p)))
end
function M.smartCreateProject(opts,mode)
 opts=deepcopy(opts or{});mode=tostring(mode or"DRUMS"):upper();local template=opts.template
 if mode=="BLANK"then template="Empty Project"elseif not template or template=="Empty Project"then
  template=(mode=="DRUMS"and"Trap")or(mode=="LIVE PADS"and"House")or(mode=="CHORDS"and"Festival House")or(mode=="MELODY"and"Festival House")or(mode=="SAMPLE"and"Lo-fi")or(mode=="LOOPS"and"House")or"Festival House"
 end
 opts.template=template;local p=M.newProject(opts)
 if not p then return nil,"Project could not be created"end
 if mode=="CHORDS"or mode=="MELODY"then M.generateHarmonyLane(p,(mode=="CHORDS")and"UPLIFTING"or"FESTIVAL",8)end
 return p,mode
end

M.SESSION_STARTER_STYLES={"FESTIVAL","HOUSE","TRANCE","HIP-HOP","LO-FI","DNB"}
local SESSION_DRUM_SAMPLES={
 KICK="drums/kicks/kick_festival_01.wav",SNARE="drums/snares/snare_01.wav",["HI-HAT"]="drums/hats/hat_closed_01.wav",["OPEN HAT"]="drums/hats/hat_open_11.wav",CLAP="drums/claps/clap_01.wav",PERC="drums/percussion/perc_01.wav",
}
local function starterTrack(p,name,kind,instrument)
 for _,tr in ipairs(p.tracks or{})do if tostring(tr.name or""):upper()==name then return tr end end
 local tr=M.addTrack(p,name,kind,instrument);if kind=="synth"then tr.synth=defaultSynth()end;return tr
end
local function starterPattern(p,tr,name,steps)
 local pat=M.addPattern(p,tr.id,name,steps or 32);if not pat then return nil end;pat.steps=steps or 32;return pat
end
function M.createSessionStarter(p,style,opts)
 if not p then return nil,"Project unavailable"end;opts=opts or{};style=tostring(style or"FESTIVAL"):upper();local drumStyle=({FESTIVAL="HOUSE",HOUSE="HOUSE",TRANCE="TRANCE",["HIP-HOP"]="HIP-HOP",["LO-FI"]="LO-FI",DNB="DNB"})[style]or"HOUSE";if not M.beginGesture(p,"Session Starter") then return nil,"Finish the active edit first" end
 local ok,result=pcall(function()
  local drums=starterTrack(p,"DRUMS","sample","Starter Kit");drums.bus=drums.bus~="MASTER"and drums.bus or"DRUMS";M.ensureBus(p,"DRUMS")
  local dpat=starterPattern(p,drums,"STARTER DRUMS",32);dpat.lanes={};for _,role in ipairs{"KICK","SNARE","HI-HAT","OPEN HAT","CLAP","PERC"}do dpat.lanes[#dpat.lanes+1]=defaultLane(role,SESSION_DRUM_SAMPLES[role])end;M.generateSmartDrums(p,drums.id,dpat.id,{style=drumStyle,complexity=2,intensity=2,fills=1})
  local mood=(style=="LO-FI")and"CHILL"or((style=="HIP-HOP")and"DARK"or"FESTIVAL");local harmony=M.generateHarmonyLane(p,mood,8)
  local bass=starterTrack(p,"BASS","synth","SUB PUNCH");bass.synth=M.normalizeSynth(M.SYNTH_PRESETS[style=="DNB"and"REESE"or"SUB PUNCH"]);bass.bus=bass.bus~="MASTER"and bass.bus or"BASS";M.ensureBus(p,"BASS")
  local chords=starterTrack(p,"CHORDS","synth","SUPERSAW CHORDS");chords.synth=M.normalizeSynth(M.SYNTH_PRESETS[style=="LO-FI"and"PAD"or"SUPERSAW CHORDS"]);chords.bus=chords.bus~="MASTER"and chords.bus or"SYNTHS";M.ensureBus(p,"SYNTHS")
  local lead=starterTrack(p,"LEAD","synth","FESTIVAL LEAD");lead.synth=M.normalizeSynth(M.SYNTH_PRESETS[(style=="TRANCE")and"TRANCE LEAD"or(style=="LO-FI"and"PLUCK"or"FESTIVAL LEAD")]);lead.bus=lead.bus~="MASTER"and lead.bus or"SYNTHS"
  local bpat=starterPattern(p,bass,"STARTER BASS",32);local cpat=starterPattern(p,chords,"STARTER CHORDS",32);local lpat=starterPattern(p,lead,"STARTER MELODY",32)
  local at=0;for i,q in ipairs(harmony and harmony.slots or{})do local len=math.max(.25,tonumber(q.bars)or 1)*M.quarterBeatsPerBar(p);bpat.notes[#bpat.notes+1]={id=newId("note"),start=at,length=math.max(.2,len*.86),pitch=math.max(24,(tonumber(q.rootPitch)or 48)-12),velocity=.82};at=at+len;if i>=8 then break end end
  M.applyHarmonyToPattern(p,chords.id,cpat.id,0,math.min(8,#((harmony and harmony.slots)or{})))
  at=0;for i,q in ipairs(harmony and harmony.slots or{})do local len=math.max(.25,tonumber(q.bars)or 1)*M.quarterBeatsPerBar(p);local root=M.lockPitch(p,(tonumber(q.rootPitch)or 60)+12);lpat.notes[#lpat.notes+1]={id=newId("note"),start=at,length=.45,pitch=root,velocity=.74};lpat.notes[#lpat.notes+1]={id=newId("note"),start=at+math.min(1,len*.5),length=.32,pitch=M.lockPitch(p,root+7),velocity=.68};at=at+len;if i>=8 then break end end
  local sc=M.addScene(p,"STARTER IDEA",8);sc.patterns[drums.id]=dpat.id;sc.patterns[bass.id]=bpat.id;sc.patterns[chords.id]=cpat.id;sc.patterns[lead.id]=lpat.id;sc.launchQuantize="BAR";sc.followAction="NONE";sc.energy=.7
  if opts.addToArrangement~=false then local last=0;for _,a in ipairs(p.arrangement or{})do last=math.max(last,(a.startBar or 0)+(a.bars or 0))end;M.placeScene(p,sc.id,last,8)end
  return{scene=sc,tracks={drums,bass,chords,lead},patterns={dpat,bpat,cpat,lpat},style=style}
 end)
 if not ok then M.cancelGesture(p);return nil,result end;M.endGesture(p);p.dirty=true;return result
end
M.SMART_DRUMMER_STYLES={"HOUSE","TRANCE","HIP-HOP","POP","LO-FI","DNB"}
local SMART_DRUM_ROLES={KICK=true,SNARE=true,["HI-HAT"]=true,["OPEN HAT"]=true,CLAP=true,PERC=true}
local function smartDrumLanes(pat)
 local out={}
 for _,lane in ipairs(pat and pat.lanes or{})do
  local name=tostring(lane.name or""):upper()
  if SMART_DRUM_ROLES[name]then out[name]=lane end
 end
 return out
end
local function smartStep(velocity,accent,retrigger,probability)
 return{on=true,velocity=clamp(tonumber(velocity)or.8,0,1),probability=clamp(tonumber(probability)or 1,0,1),pitch=0,nudge=0,accent=accent==true,retrigger=math.max(1,math.min(8,math.floor(tonumber(retrigger)or 1))),roll=1,length=1,condition="ALWAYS"}
end
local function setSmartHit(lane,index,velocity,accent,retrigger,probability)
 if not lane then return 0 end
 index=math.floor(tonumber(index)or 0);local n=math.max(1,math.min(64,math.floor(tonumber(lane.length)or 16)))
 if index<1 or index>n then return 0 end
 lane.steps=lane.steps or{};lane.steps[index]=smartStep(velocity,accent,retrigger,probability);return 1
end
local function eachSmartBar(steps,fn)
 steps=math.max(1,math.min(64,math.floor(tonumber(steps)or 16)))
 local base=0
 while base<steps do fn(base,math.min(16,steps-base));base=base+16 end
end
function M.generateSmartDrums(p,trackId,patId,opts)
 opts=opts or{};local pat=patternById(trackById(p,trackId),patId);if not pat then return nil,"Pattern not found"end
 local lanes=smartDrumLanes(pat);if not lanes.KICK then return nil,"Smart Drummer needs a KICK lane"end
 local style=tostring(opts.style or"HOUSE"):upper();local valid=false;for _,v in ipairs(M.SMART_DRUMMER_STYLES)do if v==style then valid=true break end end;if not valid then style="HOUSE"end
 local complexity=math.max(0,math.min(4,math.floor(tonumber(opts.complexity)or 2)));local intensity=math.max(0,math.min(4,math.floor(tonumber(opts.intensity)or 2)));local fills=math.max(0,math.min(4,math.floor(tonumber(opts.fills)or 1)))
 snapshot(p,"Smart Drummer");local steps=math.max(4,math.min(64,math.floor(tonumber(pat.steps)or 16)));local count=0
 for name,lane in pairs(lanes)do lane.length=steps;lane.steps={} end
 local hard=.68+intensity*.07;local soft=.44+intensity*.055;local ghost=.28+intensity*.04
 local function hit(role,base,pos,vel,accent,retrigger,prob)local lane=lanes[role];if lane then count=count+setSmartHit(lane,base+pos,vel,accent,retrigger,prob)end end
 eachSmartBar(steps,function(base,span)
  local function H(role,pos,vel,accent,retrigger,prob)if pos<=span then hit(role,base,pos,vel,accent,retrigger,prob)end end
  if style=="HOUSE"or style=="TRANCE"then
   for _,i in ipairs{1,5,9,13}do H("KICK",i,hard,true)end;H("SNARE",5,hard*.86,true);H("SNARE",13,hard*.9,true);H("CLAP",5,hard*.66,false);H("CLAP",13,hard*.72,false)
   for _,i in ipairs{3,7,11,15}do H("HI-HAT",i,soft,false)end
   if complexity>=2 then for _,i in ipairs{1,5,9,13}do H("HI-HAT",i,ghost,false,nil,.92)end end
   if complexity>=3 then for _,i in ipairs{4,8,12,16}do H("OPEN HAT",i,soft*.92,false)end end
   if complexity>=4 then H("PERC",6,ghost,false);H("PERC",12,soft,false);H("KICK",16,soft,false)end
  elseif style=="HIP-HOP"then
   for _,i in ipairs{1,7,11}do H("KICK",i,hard,i==1)end;H("SNARE",5,hard*.9,true);H("SNARE",13,hard*.92,true)
   for i=1,16,2 do H("HI-HAT",i,(i%4==1)and soft or ghost,false)end
   if complexity>=2 then H("KICK",15,soft,false);H("HI-HAT",16,soft,false,nil,.9)end
   if complexity>=3 then H("PERC",8,ghost,false);H("PERC",12,soft,false);H("KICK",10,soft*.9,false)end
   if complexity>=4 then H("HI-HAT",14,soft,false,2);H("SNARE",16,ghost,false,nil,.55)end
  elseif style=="LO-FI"then
   H("KICK",1,hard,true);H("KICK",10,soft,false);H("SNARE",5,hard*.82,true);H("SNARE",13,hard*.84,true)
   for i=1,16,2 do H("HI-HAT",i,(i%4==1)and soft*.9 or ghost,false,nil,.92)end
   if complexity>=2 then H("KICK",15,ghost,false);H("PERC",7,ghost,false,nil,.75)end
   if complexity>=3 then H("HI-HAT",12,ghost,false);H("PERC",16,ghost,false,nil,.65)end
   if complexity>=4 then H("SNARE",12,ghost,false,nil,.45);H("HI-HAT",16,soft,false,2)end
  elseif style=="DNB"then
   H("KICK",1,hard,true);H("KICK",11,hard*.9,false);H("SNARE",5,hard,true);H("SNARE",13,hard,true)
   for i=1,16,2 do H("HI-HAT",i,(i%4==1)and soft or ghost,false)end
   if complexity>=2 then H("KICK",7,soft,false);H("KICK",16,soft*.9,false)end
   if complexity>=3 then for _,i in ipairs{4,8,12,16}do H("OPEN HAT",i,ghost,false,nil,.82)end end
   if complexity>=4 then H("PERC",6,ghost,false);H("PERC",15,soft,false);H("HI-HAT",16,soft,false,2)end
  else -- POP
   H("KICK",1,hard,true);H("KICK",9,hard*.9,true);H("SNARE",5,hard*.88,true);H("SNARE",13,hard*.9,true);H("CLAP",5,soft,false);H("CLAP",13,soft,false)
   for _,i in ipairs{3,7,11,15}do H("HI-HAT",i,soft,false)end
   if complexity>=2 then H("KICK",11,soft,false);for _,i in ipairs{1,5,9,13}do H("HI-HAT",i,ghost,false)end end
   if complexity>=3 then H("OPEN HAT",16,soft,false);H("PERC",8,ghost,false)end
   if complexity>=4 then H("KICK",15,ghost,false);H("HI-HAT",14,soft,false,2)end
  end
 end)
 -- Fill intensity only changes the last phrase, so the core groove remains recognizable.
 if fills>0 then local start=math.max(1,steps-3);for i=start,steps do
  if fills>=1 then count=count+setSmartHit(lanes.SNARE,i,ghost+(i-start)*.08,false,(fills>=3 and i==steps)and 2 or 1)end
  if fills>=2 then count=count+setSmartHit(lanes.PERC,i,ghost+(i-start)*.06,false)end
  if fills>=4 then count=count+setSmartHit(lanes["HI-HAT"],i,soft,false,(i==steps)and 3 or 1)end
 end end
 if style=="LO-FI"and(pat.swing or 0)<.08 then pat.swing=.14 elseif style=="HIP-HOP"and(pat.swing or 0)<.04 then pat.swing=.08 end
 pat.smartDrummer=nil -- generated music is ordinary editable pattern data, not a hidden live generator.
 p.dirty=true;return count,{style=style,complexity=complexity,intensity=intensity,fills=fills}
end
function M.applyDrumVariation(p,trackId,patId,kind)
 local pat=patternById(trackById(p,trackId),patId);if not pat then return nil,"Pattern not found"end;local lanes=smartDrumLanes(pat);kind=tostring(kind or"B VARIATION"):upper();snapshot(p,"Drum Variation: "..kind);local steps=math.max(4,math.min(64,math.floor(tonumber(pat.steps)or 16)));local changed=0
 local function put(role,i,v,a,r,prob)if lanes[role]then changed=changed+setSmartHit(lanes[role],i,v,a,r,prob)end end
 local function remove(role,pred)local l=lanes[role];if not l then return end;for i,st in pairs(l.steps or{})do if st.on and pred(i,st)then l.steps[i]=nil;changed=changed+1 end end end
 if kind=="SIMPLIFY"then
  for role,_ in pairs(SMART_DRUM_ROLES)do remove(role,function(i,st)if role=="KICK"then return i%8~=1 and i%8~=5 elseif role=="SNARE"or role=="CLAP"then return not(i%16==5 or i%16==13)else return i%4~=3 end end)end
 elseif kind=="BUSIER"then
  for i=2,steps,4 do put("HI-HAT",i,.52,false,nil,.92)end;for i=4,steps,8 do put("PERC",i,.46,false,nil,.82)end;for i=steps-1,steps do if i>=1 then put("SNARE",i,.48,false,(i==steps)and 2 or 1,.88)end end
 elseif kind=="FILL"then
  for i=math.max(1,steps-3),steps do put("SNARE",i,.5+(i-(steps-3))*.08,false,(i==steps)and 3 or 1);put("PERC",i,.42+(i-(steps-3))*.06,false)end
 elseif kind=="HALF-TIME"then
  if lanes.SNARE then lanes.SNARE.steps={}end;if lanes.CLAP then lanes.CLAP.steps={}end;eachSmartBar(steps,function(base,span)if span>=9 then put("SNARE",base+9,.9,true);put("CLAP",base+9,.65,false)end end)
 elseif kind=="DOUBLE-TIME"then
  for i=1,steps do put("HI-HAT",i,(i%4==1)and.7 or.48,false,nil,(i%2==0)and.9 or 1)end
 elseif kind=="HUMANIZE"then
  pat.timingHumanize=math.max(tonumber(pat.timingHumanize)or 0,.12);pat.velocityHumanize=math.max(tonumber(pat.velocityHumanize)or 0,.16);changed=changed+2
 elseif kind=="BUILD"then
  local from=math.max(1,math.floor(steps*.5));for i=from,steps do local q=(i-from)/math.max(1,steps-from);put("HI-HAT",i,.42+q*.36,false,(i>steps-2)and 2 or 1);if i>=steps-3 then put("SNARE",i,.48+q*.38,false,(i==steps)and 4 or 1)end end
 elseif kind=="BREAKDOWN"then
  for _,role in ipairs{"OPEN HAT","PERC","CLAP"}do if lanes[role]then for i in pairs(lanes[role].steps or{})do lanes[role].steps[i]=nil;changed=changed+1 end end end
  if lanes.KICK then lanes.KICK.steps={}end;if lanes.SNARE then lanes.SNARE.steps={}end;eachSmartBar(steps,function(base,span)put("KICK",base+1,.72,true);if span>=9 then put("SNARE",base+9,.68,true)end end);for i=1,steps,4 do put("HI-HAT",i,.36,false,nil,.75)end
 else -- B VARIATION
  if steps>=4 then put("KICK",math.max(1,steps-1),.58,false);put("PERC",steps,.55,false);put("HI-HAT",steps,.62,false,2)end
 end
 p.dirty=true;return true,changed
end
M.SCENE_LAUNCH_QUANTIZE={"PROJECT","IMMEDIATE","BEAT","BAR","2 BARS"}
M.SCENE_FOLLOW_ACTIONS={"NONE","NEXT","PREVIOUS","FIRST","RANDOM","STOP","NAMED"}
M.SCENE_METERS={"PROJECT","4/4","3/4","6/8"}
local function normalizeScenePerformance(s)
 if type(s)~="table"then return s end;s.clipSettings=s.clipSettings or{};s.launchQuantize=tostring(s.launchQuantize or"PROJECT"):upper();local lq=false;for _,v in ipairs(M.SCENE_LAUNCH_QUANTIZE)do if s.launchQuantize==v then lq=true break end end;if not lq then s.launchQuantize="PROJECT"end;s.followAction=tostring(s.followAction or"NONE"):upper();local fa=false;for _,v in ipairs(M.SCENE_FOLLOW_ACTIONS)do if s.followAction==v then fa=true break end end;if not fa then s.followAction="NONE"end;s.followRepeats=math.max(1,math.min(16,math.floor(tonumber(s.followRepeats)or 1)));s.energy=clamp(tonumber(s.energy)or .5,0,1);if s.tempo~=nil then s.tempo=clamp(s.tempo,40,260)end;s.meter=tostring(s.meter or"PROJECT"):upper();if s.meter~="PROJECT"and s.meter~="4/4"and s.meter~="3/4"and s.meter~="6/8"then s.meter="PROJECT"end;return s
end
function M.scene(p,id)for _,s in ipairs(p.scenes or{})do if s.id==id then return s end end end
function M.addScene(p,name,bars) snapshot(p,"Add Scene");local s=normalizeScenePerformance({id=newId("scene"),name=name or "SCENE",bars=bars or 8,patterns={}});p.scenes[#p.scenes+1]=s;return s end
function M.editScenePerformance(p,id,vals)local s=M.scene(p,id);if not s then return nil,"Scene not found"end;snapshot(p,"Scene Performance");vals=vals or{};for _,k in ipairs{"launchQuantize","followAction","followRepeats","energy","tempo","meter"}do if vals[k]~=nil then s[k]=vals[k]end end;normalizeScenePerformance(s);p.dirty=true;return s end
function M.setSceneTransition(p,sourceId,toId,bridgeId,light)
 local src,dst=M.scene(p,sourceId),M.scene(p,toId)
 if not src or not dst or src==dst then return nil,"Choose two different scenes" end
 if bridgeId and (bridgeId==sourceId or bridgeId==toId or not M.scene(p,bridgeId)) then return nil,"Choose a distinct bridge scene" end
 if light and not ({laser_burst=true,strobe=true,blackout=true,fog_hit=true})[light] then return nil,"Unknown light pickup" end
 snapshot(p,"Scene transition")
 src.transitions=type(src.transitions)=="table" and src.transitions or{}
 src.transitions[toId]=(bridgeId or light) and {bridgeId=bridgeId,light=light} or nil
 p.dirty=true
 return true
end
function M.sceneTransition(p,from,to)
 local src=M.scene(p,from)
 local rule=src and type(src.transitions)=="table" and src.transitions[to]
 if type(rule)~="table" or not M.scene(p,to) then return nil end
 local bridge=rule.bridgeId and M.scene(p,rule.bridgeId)
 return {bridge=bridge and bridge.id~=from and bridge.id~=to and bridge or nil,light=rule.light}
end
function M.sceneFollowTarget(p,id,seed)local s=M.scene(p,id);if not s then return nil end;normalizeScenePerformance(s);local a=s.followAction;if a=="NAMED"then return s.followDestination and M.scene(p,s.followDestination) and s.followDestination end;if a=="NONE"or a=="STOP"then return nil end;local at;for i,q in ipairs(p.scenes or{})do if q.id==id then at=i break end end;if not at then return nil end;if a=="FIRST"then return p.scenes[1]and p.scenes[1].id elseif a=="NEXT"then return p.scenes[(at%#p.scenes)+1]and p.scenes[(at%#p.scenes)+1].id elseif a=="PREVIOUS"then return p.scenes[((at-2)%#p.scenes)+1]and p.scenes[((at-2)%#p.scenes)+1].id elseif a=="RANDOM"then local n=#p.scenes;if n<2 then return id end;local h=5381;local txt=tostring(seed or 0)..":"..tostring(id);for i=1,#txt do h=(h*33+txt:byte(i))%2147483647 end;local pick=(h%n)+1;if pick==at then pick=(pick%n)+1 end;return p.scenes[pick]and p.scenes[pick].id end end
M.CLIP_LAUNCH_QUANTIZE={"PROJECT","IMMEDIATE","BEAT","BAR","2 BARS"}
M.CLIP_FOLLOW_ACTIONS={"NONE","NEXT","PREVIOUS","FIRST","RANDOM","RESTART","STOP"}
local function normalizeClipSettings(cfg)
 cfg=type(cfg)=="table"and cfg or{};local q=tostring(cfg.launchQuantize or"PROJECT"):upper();local ok=false;for _,v in ipairs(M.CLIP_LAUNCH_QUANTIZE)do if q==v then ok=true break end end;cfg.launchQuantize=ok and q or"PROJECT";local a=tostring(cfg.followAction or"NONE"):upper();ok=false;for _,v in ipairs(M.CLIP_FOLLOW_ACTIONS)do if a==v then ok=true break end end;cfg.followAction=ok and a or"NONE";cfg.followRepeats=math.max(1,math.min(16,math.floor(tonumber(cfg.followRepeats)or 1)));return cfg
end
function M.sceneClipSettings(p,sceneId,trackId,create)
 local sc=M.scene(p,sceneId);if not sc then return nil end
 -- Non-edit reads must not instantiate clipSettings or normalize the stored
 -- source in place; only explicit create/edit may mutate project data.
 local cfg=sc.clipSettings and sc.clipSettings[trackId]
 if cfg==nil and create then
  sc.clipSettings=sc.clipSettings or{}
  cfg=normalizeClipSettings({});sc.clipSettings[trackId]=cfg
 end
 if not cfg then return normalizeClipSettings({})end
 return normalizeClipSettings(create and cfg or deepcopy(cfg))
end
function M.editSceneClipSettings(p,sceneId,trackId,vals)
 local sc=M.scene(p,sceneId);if not(sc and trackById(p,trackId))then return nil,"Scene or track not found"end;snapshot(p,"Clip Launch Settings");sc.clipSettings=sc.clipSettings or{};local cfg=normalizeClipSettings(sc.clipSettings[trackId]or{});vals=vals or{};for _,k in ipairs{"launchQuantize","followAction","followRepeats"}do if vals[k]~=nil then cfg[k]=vals[k]end end;sc.clipSettings[trackId]=normalizeClipSettings(cfg);p.dirty=true;return sc.clipSettings[trackId]
end
function M.clipFollowPatternId(p,trackId,currentPatternId,action,seed)
 local tr=trackById(p,trackId);local pats=tr and tr.patterns or{};if#pats==0 then return nil end;action=tostring(action or"NONE"):upper();local at=1;for i,q in ipairs(pats)do if q.id==currentPatternId then at=i break end end;if action=="NONE"or action=="STOP"then return nil elseif action=="RESTART"then return currentPatternId elseif action=="FIRST"then return pats[1]and pats[1].id elseif action=="NEXT"then return pats[(at%#pats)+1]and pats[(at%#pats)+1].id elseif action=="PREVIOUS"then return pats[((at-2)%#pats)+1]and pats[((at-2)%#pats)+1].id elseif action=="RANDOM"then if#pats<2 then return currentPatternId end;local h=5381;local txt=tostring(seed or 0)..":"..tostring(trackId)..":"..tostring(currentPatternId);for i=1,#txt do h=(h*33+txt:byte(i))%2147483647 end;local pick=(h%#pats)+1;if pick==at then pick=(pick%#pats)+1 end;return pats[pick]and pats[pick].id end;return currentPatternId
end
function M.duplicateScene(p,id) for _,s in ipairs(p.scenes) do if s.id==id then snapshot(p,"Duplicate Scene");local c=normalizeScenePerformance(deepcopy(s));c.id=newId("scene");c.name=c.name.." COPY";p.scenes[#p.scenes+1]=c;return c end end end
-- Pass218: create an independently editable Scene variation in one undo step.
-- The ordinary duplicateScene intentionally keeps pattern references linked;
-- duplicateSceneUnique clones only the patterns used by this Scene and rewires
-- the new Scene to those clones, preserving every other Scene/reference.
function M.duplicateSceneUnique(p,id)
 local src=M.scene(p,id);if not src then return nil,"Scene not found"end;snapshot(p,"Duplicate Scene Unique")
 local c=normalizeScenePerformance(deepcopy(src));c.id=newId("scene");c.name=(tostring(c.name or"SCENE").." VAR"):sub(1,48);c.patterns={}
 for _,tr in ipairs(p.tracks or{})do local pid=src.patterns and src.patterns[tr.id];if pid then local pat=patternById(tr,pid);if pat then local cp=newPatternIdentity(deepcopy(pat));cp.name=(tostring(cp.name or"PATTERN").." VAR"):sub(1,48);tr.patterns[#tr.patterns+1]=cp;c.patterns[tr.id]=cp.id end end end
 p.scenes[#p.scenes+1]=c;p.dirty=true;return c
end
function M.sceneClipPatternId(p,sceneId,trackId)
 local sc=M.scene(p,sceneId);if not sc then return nil end;local v=sc.patterns and sc.patterns[trackId];return type(v)=="string"and v or nil
end
function M.assignSceneClip(p,sceneId,trackId,patternId)
 local sc=M.scene(p,sceneId);local tr=trackById(p,trackId);if not(sc and tr)then return nil,"Scene or track not found"end
 if patternId~=nil and not patternById(tr,patternId)then return nil,"Pattern does not belong to track"end
 snapshot(p,"Assign Scene Clip");sc.patterns=sc.patterns or{};if patternId==nil then sc.patterns[trackId]=nil else sc.patterns[trackId]=patternId end;p.dirty=true;return true
end
function M.sectionPatternId(p,section,trackId)
 if not(section and trackId)then return nil end;local over=section.patternOverrides
 if type(over)=="table"and over[trackId]~=nil then local v=over[trackId];if v==false then return nil end;return type(v)=="string"and v or nil end
 return M.sceneClipPatternId(p,section.sceneId,trackId)
end
function M.setSectionClipOverride(p,sectionId,trackId,patternId)
 local tr=trackById(p,trackId);if not tr then return nil,"Track not found"end
 if patternId~=nil and patternId~=false and not patternById(tr,patternId)then return nil,"Pattern does not belong to track"end
 for _,a in ipairs(p.arrangement or{})do if a.id==sectionId then snapshot(p,"Section Clip Override");a.patternOverrides=a.patternOverrides or{};a.patternOverrides[trackId]=patternId;p.dirty=true;return true end end
 return nil,"Section not found"
end
function M.clearSectionClipOverride(p,sectionId,trackId)return M.setSectionClipOverride(p,sectionId,trackId,nil)end
function M.sectionToScene(p,sectionId,name,opts)
 opts=opts or{};local sec=nil;for _,a in ipairs(p.arrangement or{})do if a.id==sectionId then sec=a;break end end;if not sec then return nil,"Section not found"end
 local base=M.scene(p,sec.sceneId);if not base then return nil,"Section scene missing"end;snapshot(p,"Section To Idea");local sc=normalizeScenePerformance({id=newId("scene"),name=tostring(name or((base.name or"SECTION").." IDEA")):sub(1,48),bars=sec.bars or base.bars or 4,patterns={},launchQuantize=base.launchQuantize,followAction="NONE",followRepeats=1,energy=base.energy,tempo=base.tempo,meter=base.meter})
 for _,tr in ipairs(p.tracks or{})do local pid=M.sectionPatternId(p,sec,tr.id);if pid then sc.patterns[tr.id]=pid end end;p.scenes[#p.scenes+1]=sc;p.dirty=true;return sc
end
local function overrideCopy(t)local o={};for k,v in pairs(type(t)=="table"and t or{})do o[k]=v end;return o end
-- A launched source holds the tempo and meter used to render it, even when
-- project automation changes while it is playing. Copy that clock into the
-- recorded sections, then resume the original conductor at each take boundary.
function M.applyLauncherTiming(p,sections)
 if #sections==0 then return end
 local function overlay(points,field,baseValue,captureField,sceneField)
  local out,index,current={},1,baseValue
  local function keepOriginal()
   local point=points[index]
   out[#out+1]=point;current=point[field];index=index+1
  end
  local function change(bar,value)
   if value~=current then out[#out+1]={bar=bar,[field]=value};current=value end
  end
  local original=baseValue
  for i,section in ipairs(sections)do
   local first=section.startBar
   local last=first+section.bars
   while points[index] and points[index].bar<first do keepOriginal();original=current end
   local scene=M.scene(p,section.sceneId)
   local value=section[captureField]
   if field=="bpm" then
    value=tonumber(value)
    if not (value and value>=40 and value<=260)then value=nil end
   elseif value~="4/4" and value~="3/4" and value~="6/8" then value=nil end
   value=value or (scene and scene[sceneField])
   -- Legacy callers only supplied a scene identity. Preserve authored project
   -- points verbatim when no launched clock or scene override was recorded.
   if value==nil or value=="PROJECT" then
    if not points[index] or points[index].bar~=first then change(first,original)end
    while points[index] and points[index].bar<last do keepOriginal();original=current end
   else
    change(first,value)
    while points[index] and points[index].bar<last do original=points[index][field];index=index+1 end
   end
   local following=sections[i+1]
   if (not following or math.abs(following.startBar-last)>1e-9)
     and (not points[index] or points[index].bar~=last) then change(last,original)end
  end
  while points[index]do keepOriginal()end
  return out
 end
 p.tempoAutomation=overlay(p.tempoAutomation or{},"bpm",p.bpm,"captureBpm","tempo")
 p.meterAutomation=overlay(p.meterAutomation or{},"meter",p.meter or "4/4","captureMeter","meter")
 for _,section in ipairs(sections)do section.captureBpm=nil;section.captureMeter=nil end
end
function M.captureLauncherPerformance(p,events,opts)
 opts=opts or{}
 if type(events)~="table" or #events==0 then return 0 end
 local ordered={}
 for i,e in ipairs(events)do
  if type(e)=="table" then
   local at=tonumber(e.bar)or 0
   local isScene=e.kind=="scene" and M.scene(p,e.sceneId)
   local track=e.kind=="clip" and trackById(p,e.trackId)
   local isClip=track and (not e.sceneId or M.scene(p,e.sceneId)) and
    (e.stop or e.patternId==false or patternById(track,e.patternId))
   if at==at and math.abs(at)<math.huge and (isScene or isClip or e.kind=="stop") then
    ordered[#ordered+1]={bar=math.max(0,at),order=i,event=e}
   end
  end
 end
 if #ordered==0 then return 0 end
 table.sort(ordered,function(a,b)if a.bar==b.bar then return a.order<b.order end;return a.bar<b.bar end)
 local made,overrides={},{}
 local cursor=ordered[1].bar
 local currentScene,bpm,meter,sourceOffset,loopBars
 local function emit(toBar)
  if currentScene and toBar>cursor then
   -- Use the same timing values for live export and for the saved project.
   -- The serializer stores numbers using Lua's tostring precision.
   local startBar=tonumber(tostring(cursor))
   local bars=tonumber(tostring(toBar-cursor))
   made[#made+1]={id=newId("arr"),sceneId=currentScene,startBar=startBar,bars=bars,
    patternOverrides=overrideCopy(overrides),sourceOffsetBeats=sourceOffset,sourceLoopBars=loopBars,captureBpm=bpm,captureMeter=meter}
  end
  cursor=toBar
 end
 local function apply(e)
  if e.kind=="scene" or (e.sceneId and e.sceneId~=currentScene) then
   currentScene=e.sceneId
   overrides={};bpm=nil;meter=nil
  end
  if e.kind=="clip" then
   currentScene=currentScene or opts.sceneId or (p.scenes[1] and p.scenes[1].id)
   overrides[e.trackId]=e.patternId
   if e.stop then overrides[e.trackId]=false end
  end
  -- A successful Source handoff knows its complete audible override state.
  -- Legacy single-lane events still apply incrementally when it is absent.
  if type(e.patternOverrides)=="table" then overrides=overrideCopy(e.patternOverrides) end
  bpm=e.bpm or bpm;meter=e.meter or meter;sourceOffset=e.sourceOffsetBeats;loopBars=e.loopBars
 end
 local tail=tonumber(opts.endBar)
 local i=1
 while i<=#ordered do
  local at=ordered[i].bar
  if tail and at>=tail then break end
  emit(at)
  local first=i
  while i<=#ordered and ordered[i].bar==at do
   if ordered[i].event.kind=="stop" then
    first=i+1;currentScene=nil;overrides={};bpm=nil;meter=nil;sourceOffset=nil;loopBars=nil
   end
   i=i+1
  end
  -- Complete audible snapshots and explicit stops keep their actual order.
  -- Older event streams supply separate scene and clip gestures on one tick.
  local pending=first
  local function applyLegacy(last)
   for k=pending,last do if ordered[k].event.kind=="scene" then apply(ordered[k].event)end end
   for k=pending,last do if ordered[k].event.kind=="clip" then apply(ordered[k].event)end end
  end
  for k=first,i-1 do
   local e=ordered[k].event
   if e.patternOverrides then applyLegacy(k-1);apply(e);pending=k+1 end
  end
  applyLegacy(i-1)
 end
 if not tail then
  local scene=currentScene and M.scene(p,currentScene)
  tail=cursor+math.max(.25,tonumber(scene and scene.bars)or 4)
 end
 emit(tail)
 if #made==0 then return 0,made end
 snapshot(p,"Capture Launcher Performance")
 if opts.replace then p.arrangement={} end
 M.applyLauncherTiming(p,made)
 for _,a in ipairs(made)do p.arrangement[#p.arrangement+1]=a end
 table.sort(p.arrangement,function(a,b)return(a.startBar or 0)<(b.startBar or 0)end)
 p.dirty=true
 return #made,made
end
-- Pass189: track-lane Arrangement regions.  These regions are independent of
-- whole-Scene sections and let one track move/split/loop without dragging every
-- other part of the song.  The region references the SAME pattern object used
-- by Scenes/Launcher, so editing remains live-linked and non-destructive.
function M.listTrackRegions(p,trackId)
 local out={};for _,r in ipairs(p and p.trackRegions or{})do if not trackId or r.trackId==trackId then out[#out+1]=r end end;table.sort(out,function(a,b)if(a.startBar or 0)==(b.startBar or 0)then return tostring(a.id)<tostring(b.id)end;return(a.startBar or 0)<(b.startBar or 0)end);return out
end
function M.addTrackRegion(p,trackId,patternId,startBar,bars,opts)
 opts=opts or{};local tr=trackById(p,trackId);local pat=tr and patternById(tr,patternId);if not pat then return nil,"Track region pattern unavailable"end;snapshot(p,"Add Track Region");p.trackRegions=p.trackRegions or{};local r={id=newId("reg"),trackId=trackId,patternId=patternId,startBar=math.max(0,tonumber(startBar)or 0),bars=math.max(.25,tonumber(bars)or math.max(.25,(pat.steps or 16)/16)),loop=opts.loop~=false,muted=opts.muted==true,name=tostring(opts.name or pat.name or"REGION"):sub(1,48),sourceOffsetBeats=math.max(0,tonumber(opts.sourceOffsetBeats)or 0),gain=clamp(tonumber(opts.gain)or 1,0,2),fadeInBars=clamp(tonumber(opts.fadeInBars)or 0,0,64),fadeOutBars=clamp(tonumber(opts.fadeOutBars)or 0,0,64)};p.trackRegions[#p.trackRegions+1]=r;p.dirty=true;return r
end
function M.seedTrackRegionsFromArrangement(p,trackId)
 local tr=trackById(p,trackId);if not tr then return nil,"Track not found"end;if#M.listTrackRegions(p,trackId)>0 then return nil,"Track already has independent regions"end;snapshot(p,"Create Track Lane");p.trackRegions=p.trackRegions or{};local made={};for _,a in ipairs(p.arrangement or{})do local pid=M.sectionPatternId(p,a,trackId);if pid then local scene=M.scene(p,a.sceneId);local r={id=newId("reg"),trackId=trackId,patternId=pid,startBar=math.max(0,tonumber(a.startBar)or 0),bars=math.max(.25,tonumber(a.bars)or 1),loop=true,muted=false,name=tostring((scene and scene.name)or"REGION"):sub(1,48),sourceOffsetBeats=0,gain=1,fadeInBars=0,fadeOutBars=0};p.trackRegions[#p.trackRegions+1]=r;made[#made+1]=r end end;p.dirty=#made>0 or p.dirty;return made
end
local function findTrackRegion(p,id)for i,r in ipairs(p and p.trackRegions or{})do if r.id==id then return r,i end end end
function M.moveTrackRegion(p,id,startBar)local r=findTrackRegion(p,id);if not r then return nil,"Track region not found"end;snapshot(p,"Move Track Region");r.startBar=math.max(0,tonumber(startBar)or r.startBar or 0);p.dirty=true;return r end
function M.resizeTrackRegion(p,id,bars)local r=findTrackRegion(p,id);if not r then return nil,"Track region not found"end;snapshot(p,"Resize Track Region");r.bars=math.max(.25,tonumber(bars)or r.bars or 1);p.dirty=true;return r end
function M.slipTrackRegion(p,id,deltaBeats)local r=findTrackRegion(p,id);if not r then return nil,"Track region not found"end;snapshot(p,"Slip Track Region");r.sourceOffsetBeats=math.max(0,(tonumber(r.sourceOffsetBeats)or 0)+(tonumber(deltaBeats)or 0));p.dirty=true;return r end
function M.setTrackRegionMix(p,id,vals)local r=findTrackRegion(p,id);if not r then return nil,"Track region not found"end;vals=vals or{};snapshot(p,"Track Region Mix");if vals.gain~=nil then r.gain=clamp(tonumber(vals.gain)or r.gain or 1,0,2)end;if vals.fadeInBars~=nil then r.fadeInBars=clamp(tonumber(vals.fadeInBars)or 0,0,math.max(0,r.bars or 1));r.fadeInElapsedBars=0 end;if vals.fadeOutBars~=nil then r.fadeOutBars=clamp(tonumber(vals.fadeOutBars)or 0,0,math.max(0,r.bars or 1));r.fadeOutRemainingBars=0 end;p.dirty=true;return r end
function M.splitTrackRegion(p,id,atBars)
 local r=findTrackRegion(p,id);local delta=tonumber(atBars)
 if not(r and delta)then return nil,"Invalid track region split"end
 local halves,e=M.splitTrackRegionSelection(p,{id},(r.startBar or 0)+delta)
 if not halves then return nil,e end
 return halves[1]
end
function M.duplicateTrackRegion(p,id,startBar)local r=findTrackRegion(p,id);if not r then return nil,"Track region not found"end;snapshot(p,"Duplicate Track Region");local b=deepcopy(r);b.id=newId("reg");b.startBar=math.max(0,tonumber(startBar)or((r.startBar or 0)+(r.bars or 1)));p.trackRegions[#p.trackRegions+1]=b;p.dirty=true;return b end
function M.deleteTrackRegion(p,id)local _,idx=findTrackRegion(p,id);if not idx then return nil,"Track region not found"end;snapshot(p,"Delete Track Region");table.remove(p.trackRegions,idx);p.dirty=true;return true end
function M.setTrackRegionState(p,id,vals)local r=findTrackRegion(p,id);if not r then return nil,"Track region not found"end;snapshot(p,"Track Region State");vals=vals or{};if vals.loop~=nil then r.loop=vals.loop~=false end;if vals.muted~=nil then r.muted=vals.muted==true end;if vals.name~=nil then r.name=tostring(vals.name):sub(1,48)end;p.dirty=true;return r end


-- Pass912: actual independent track-lane regions finally have the same
-- transactional multi-clip editing contract as Arrangement sections/audio.
-- Selection is by stable region ID (never mutable row index), across tracks.
-- Fail closed on stale IDs/bad numbers before taking any snapshot or writing.
function M.editTrackRegionSelection(p,ids,op,amount)
 if type(p)~="table"or type(ids)~="table"then return nil,"Invalid region selection"end
 op=tostring(op or""):upper()
 if op~="MOVE"and op~="DUPLICATE"and op~="MUTE"and op~="DELETE"then return nil,"Unsupported region group edit"end
 local wanted,requested={},0
 for _,id in ipairs(ids)do
  if type(id)~="string"or id==""then return nil,"Invalid region ID"end
  if not wanted[id]then wanted[id]=true;requested=requested+1 end
  if requested>16384 then return nil,"Too many selected regions"end
 end
 if requested==0 then return nil,"Select at least one track region"end
 local matches,byId,lo,hi={}, {},math.huge,-math.huge
 for _,r in ipairs(p.trackRegions or{})do
  if type(r.id)~="string"or r.id==""or byId[r.id]then return nil,"Ambiguous region ID"end
  byId[r.id]=r
  if wanted[r.id]then
   local st,bars=tonumber(r.startBar),tonumber(r.bars)
   if not(st and bars)or st~=st or bars~=bars or st==math.huge or bars==math.huge or st<0 or bars<.25 then return nil,"Invalid region timing"end
   matches[#matches+1]=r;lo=math.min(lo,st);hi=math.max(hi,st+bars)
  end
 end
 if #matches~=requested then return nil,"Selection contains missing regions"end
 local function finite(n)return n and n==n and n~=math.huge and n~=-math.huge end
 if op=="MOVE"then
  local delta=tonumber(amount)
  if not finite(delta)or math.abs(delta)>131072 then return nil,"Invalid region move"end
  delta=math.max(-lo,delta)
  if delta==0 then return matches end
  if hi+delta>131072 then return nil,"Region position exceeds supported timeline"end
  snapshot(p,"Move Selected Track Regions")
  for _,r in ipairs(matches)do r.startBar=r.startBar+delta end
  p.dirty=true;return matches
 elseif op=="DUPLICATE"then
  local offset=amount==nil and math.max(.25,hi-lo)or tonumber(amount)
  if not finite(offset)or offset<=0 or offset>131072 or hi+offset>131072 then return nil,"Invalid region duplicate offset"end
  snapshot(p,"Duplicate Selected Track Regions")
  local copies={};for _,r in ipairs(matches)do
   local c=deepcopy(r);c.id=newId("reg");c.startBar=r.startBar+offset
   p.trackRegions[#p.trackRegions+1]=c;copies[#copies+1]=c
  end
  p.dirty=true;return copies
 elseif op=="MUTE"then
  local allMuted=true;for _,r in ipairs(matches)do if r.muted~=true then allMuted=false;break end end
  snapshot(p,allMuted and"Unmute Selected Track Regions"or"Mute Selected Track Regions")
  for _,r in ipairs(matches)do r.muted=not allMuted end
  p.dirty=true;return matches
 else -- DELETE: other sections, tracks, clips and source patterns untouched.
  snapshot(p,"Delete Selected Track Regions")
  for i=#p.trackRegions,1,-1 do if wanted[p.trackRegions[i].id]then table.remove(p.trackRegions,i)end end
  p.dirty=true;return requested
 end
end


-- Pass913: copy/paste selected independent track regions between song positions.
-- An actual clipboard stores a value snapshot rather than references to live
-- regions. COPY does not modify the song; PASTE preflights the entire group,
-- validates source track/pattern links, then takes exactly one undo snapshot.
-- The clipboard belongs to one in-memory project, never another imported song.
function M.copyTrackRegionSelection(p,ids)
 if type(p)~="table"or type(ids)~="table"then return nil,"Invalid region copy selection"end
 local wanted,count={},0
 for _,id in ipairs(ids)do
  if type(id)~="string"or id==""then return nil,"Invalid region ID"end
  if not wanted[id]then wanted[id]=true;count=count+1 end
  if count>16384 then return nil,"Too many selected regions"end
 end
 if count==0 then return nil,"Select regions before copying"end
 local seen,rows,lo={}, {},math.huge
 local function finite(v) return type(v)=="number"and v==v and v~=math.huge and v~=-math.huge end
 for _,r in ipairs(p.trackRegions or{})do
  if type(r.id)~="string"or r.id==""or seen[r.id]then return nil,"Ambiguous region ID"end
  seen[r.id]=true
  if wanted[r.id]then
   local a,b=tonumber(r.startBar),tonumber(r.bars)
   if not(finite(a)and finite(b))or a<0 or b<.25 or a+b>131072 then return nil,"Invalid region time"end
   local tr=trackById(p,r.trackId)
   if not(tr and patternById(tr,r.patternId))then return nil,"Region pattern link unavailable"end
   for _,k in ipairs{"sourceOffsetBeats","gain","fadeInBars","fadeOutBars","fadeInElapsedBars","fadeOutRemainingBars"}do
    if r[k]~=nil and not finite(r[k])then return nil,"Invalid copied region "..k end
   end
   if (r.sourceOffsetBeats or 0)<0 or (r.gain or 1)<0 or (r.gain or 1)>2 or
      (r.fadeInBars or 0)<0 or (r.fadeOutBars or 0)<0 or (r.fadeInElapsedBars or 0)<0 or (r.fadeOutRemainingBars or 0)<0 or (r.fadeInElapsedBars or 0)>131072 or (r.fadeOutRemainingBars or 0)>131072 then return nil,"Invalid copied region mix"end
   rows[#rows+1]=deepcopy(r);lo=math.min(lo,a)
  end
 end
 if #rows~=count then return nil,"Copy selection contains missing regions"end
 return{project=p,anchorBar=lo,regions=rows}
end
function M.pasteTrackRegionClipboard(p,clipboard,atBar)
 if type(p)~="table"or type(clipboard)~="table"or clipboard.project~=p then return nil,"Clipboard belongs to a different project"end
 local rows=clipboard.regions
 if type(rows)~="table"or #rows==0 or #rows>16384 then return nil,"Invalid region clipboard"end
 atBar=tonumber(atBar)
 local function finite(v)return type(v)=="number"and v==v and v~=math.huge and v~=-math.huge end
 if not finite(atBar)or atBar<0 or atBar>131072 then return nil,"Invalid paste bar"end
 local base=clipboard.anchorBar
 if not finite(base)or base<0 then return nil,"Invalid clipboard anchor"end
 if #(p.trackRegions or{})+#rows>32768 then return nil,"Too many song regions"end
 local seen,currentIds={},{}
 for _,r in ipairs(p.trackRegions or{})do
  if type(r.id)~="string"or r.id==""or currentIds[r.id]then return nil,"Ambiguous target region IDs"end
  currentIds[r.id]=true
 end
 local ready={}
 for _,r in ipairs(rows)do
  if type(r)~="table"or type(r.id)~="string"or r.id==""or seen[r.id]then return nil,"Invalid clipboard region IDs"end
  seen[r.id]=true
  local start,bars=tonumber(r.startBar),tonumber(r.bars)
  if not(finite(start)and finite(bars))or start<base or bars<.25 then return nil,"Invalid clipboard timing"end
  local dst=atBar+(start-base)
  if not finite(dst)or dst<0 or dst+bars>131072 then return nil,"Clipboard exceeds song timeline"end
  local tr=trackById(p,r.trackId)
  if not(tr and patternById(tr,r.patternId))then return nil,"Clipboard references a missing track or pattern"end
  for _,k in ipairs{"sourceOffsetBeats","gain","fadeInBars","fadeOutBars","fadeInElapsedBars","fadeOutRemainingBars"}do
   if r[k]~=nil and not finite(r[k])then return nil,"Invalid clipboard mix"end
  end
  if (r.sourceOffsetBeats or 0)<0 or (r.gain or 1)<0 or (r.gain or 1)>2 or
     (r.fadeInBars or 0)<0 or (r.fadeOutBars or 0)<0 or (r.fadeInElapsedBars or 0)<0 or (r.fadeOutRemainingBars or 0)<0 or (r.fadeInElapsedBars or 0)>131072 or (r.fadeOutRemainingBars or 0)>131072 then return nil,"Invalid clipboard mix"end
  local q=deepcopy(r);q.startBar=dst;ready[#ready+1]=q
 end
 snapshot(p,"Paste Selected Track Regions")
 for _,q in ipairs(ready)do
  q.id=newId("reg");p.trackRegions[#p.trackRegions+1]=q
 end
 p.dirty=true;return ready
end

-- Pass914: non-destructive multi-lane region split at the current song bar.
-- All selected region IDs and source links are checked before the one undo
-- snapshot. Regions outside the playhead remain selected/unchanged; if the
-- playhead falls within a clip, both resulting halves must be >= quarter bar.
-- The second half continues from its original source beat (including meter
-- changes), not the source's beginning. Invisible fade progress metadata keeps
-- the original envelope continuous across each split and further splits.
function M.splitTrackRegionSelection(p,ids,atBar)
 if type(p)~="table"or type(ids)~="table"then return nil,"Invalid split selection"end
 local function finite(n)return type(n)=="number"and n==n and n~=math.huge and n~=-math.huge end
 atBar=tonumber(atBar)
 if not finite(atBar)or atBar<0 or atBar>131072 then return nil,"Invalid split playhead"end
 local wanted,count={},0
 for _,id in ipairs(ids)do
  if type(id)~="string"or id==""then return nil,"Invalid region ID"end
  if not wanted[id]then wanted[id]=true;count=count+1 end
  if count>16384 then return nil,"Too many selected regions"end
 end
 if count==0 then return nil,"Select regions to split"end
 local existing,found,ready={},0,{}
 for _,r in ipairs(p.trackRegions or{})do
  if type(r)~="table"or type(r.id)~="string"or r.id==""or existing[r.id]then return nil,"Ambiguous target region IDs"end
  existing[r.id]=true
  if wanted[r.id]then
   found=found+1
   local st,bars=tonumber(r.startBar),tonumber(r.bars)
   if not(finite(st)and finite(bars))or st<0 or bars<.25 or st+bars>131072 then return nil,"Invalid region timing"end
   local tr=trackById(p,r.trackId)
   if not(tr and patternById(tr,r.patternId))then return nil,"Region source pattern unavailable"end
   for _,key in ipairs{"sourceOffsetBeats","gain","fadeInBars","fadeOutBars","fadeInElapsedBars","fadeOutRemainingBars"}do
    if r[key]~=nil and not finite(r[key])then return nil,"Invalid region "..key end
   end
   if (r.sourceOffsetBeats or 0)<0 or(r.gain or 1)<0 or(r.gain or 1)>2 or
       (r.fadeInBars or 0)<0 or(r.fadeOutBars or 0)<0 or
       (r.fadeInElapsedBars or 0)<0 or(r.fadeOutRemainingBars or 0)<0 or
       (r.fadeInElapsedBars or 0)>131072 or(r.fadeOutRemainingBars or 0)>131072 then return nil,"Invalid region envelope"end
   if r.loop~=nil and type(r.loop)~="boolean"then return nil,"Invalid region loop"end
   if r.muted~=nil and type(r.muted)~="boolean"then return nil,"Invalid region mute"end
   local en=st+bars
   if atBar>st and atBar<en then
    local left,right=atBar-st,en-atBar
    if left<.25-1e-8 or right<.25-1e-8 then return nil,"Playhead is too close to a region edge"end
    local q=M.quarterBeatsBetweenBars(p,st,atBar)
    local offset=(r.sourceOffsetBeats or 0)+q
    if not finite(q)or not finite(offset)or offset<0 or offset>1048576 then return nil,"Invalid source offset after split"end
    ready[r.id]={left=left,right=right,offset=offset}
   end
  end
 end
 if found~=count then return nil,"Selection contains missing regions"end
 local splits=0;for _ in pairs(ready)do splits=splits+1 end
 if splits==0 then return nil,"Playhead does not cross selected regions"end
 if #(p.trackRegions or{})+splits>32768 then return nil,"Too many song regions"end
 snapshot(p,"Split Selected Track Regions")
 local made,out={},{}
 for _,r in ipairs(p.trackRegions or{})do
  local op=ready[r.id]
  if op then
   local b=deepcopy(r)
   repeat b.id=newId("reg")until not existing[b.id]
   existing[b.id]=true
   b.startBar=atBar;b.bars=op.right;b.sourceOffsetBeats=op.offset
   if (r.fadeInBars or 0)>0 then
    local elapsed=r.fadeInElapsedBars or 0
    b.fadeInElapsedBars=elapsed+op.left
    r.fadeInElapsedBars=elapsed
   end
   if (r.fadeOutBars or 0)>0 then
    local remaining=r.fadeOutRemainingBars or 0
    r.fadeOutRemainingBars=remaining+op.right
    b.fadeOutRemainingBars=remaining
   end
   r.bars=op.left
   out[#out+1]=r;out[#out+1]=b;made[#made+1]=b
  else out[#out+1]=r end
 end
 p.trackRegions=out;p.dirty=true
 return made
end

-- Pass189: track folders/groups are presentation + routing objects.  Tracks
-- remain ordinary tracks; assigning a group can route them through the group's
-- bus without changing clips, automation, instruments or export semantics.
function M.trackGroup(p,id)for _,g in ipairs(p and p.trackGroups or{})do if g.id==id then return g end end end
function M.createTrackGroup(p,name,opts)
 opts=opts or{};name=tostring(name or"GROUP"):gsub("[%c]"," "):sub(1,48);if name==""then name="GROUP"end;snapshot(p,"Create Track Group");local raw=tostring(opts.bus or("GRP "..name)):upper():gsub("[^%w _%-]",""):sub(1,24);if raw==""then raw="GROUP"end;p.buses=p.buses or{};if not p.buses[raw]then p.buses[raw]={volume=1,pan=0,effects={},automation={},sends={reverb=0,delay=0}}end;local bus=raw;p.trackGroups=p.trackGroups or{};local g={id=newId("grp"),name=name,bus=bus,collapsed=opts.collapsed==true};p.trackGroups[#p.trackGroups+1]=g;p.dirty=true;return g
end
function M.assignTrackGroup(p,trackId,groupId,route)
 local tr=trackById(p,trackId);if not tr then return nil,"Track not found"end;local g=groupId and M.trackGroup(p,groupId)or nil;if groupId and not g then return nil,"Track group not found"end;snapshot(p,"Assign Track Group");tr.groupId=g and g.id or nil;if g and route~=false then tr.bus=g.bus end;p.dirty=true;return tr
end
function M.setTrackGroupCollapsed(p,groupId,collapsed)local g=M.trackGroup(p,groupId);if not g then return nil,"Track group not found"end;snapshot(p,"Track Group View");g.collapsed=collapsed==true;p.dirty=true;return g end
function M.deleteTrackGroup(p,groupId)local idx=nil;for i,g in ipairs(p.trackGroups or{})do if g.id==groupId then idx=i break end end;if not idx then return nil,"Track group not found"end;snapshot(p,"Delete Track Group");for _,tr in ipairs(p.tracks or{})do if tr.groupId==groupId then tr.groupId=nil end end;table.remove(p.trackGroups,idx);p.dirty=true;return true end

function M.placeScene(p,sceneId,startBar,bars) snapshot(p,"Arrange Scene");local clip={id=newId("arr"),sceneId=sceneId,startBar=math.max(0,tonumber(startBar) or 0),bars=math.max(.25,tonumber(bars) or 4),patternOverrides={},muted=false};p.arrangement[#p.arrangement+1]=clip;table.sort(p.arrangement,function(a,b) return a.startBar<b.startBar end);return clip end
-- Song-time editing follows the starts of authored objects. An item beginning
-- outside the selected span keeps its source and duration. Track and master
-- automation live in seconds, so project them through the *old* conductor and
-- resolve their new musical positions once tempo and meter points have moved.
function M.sectionTimePlan(p,rows,op,delta,ripple,dryRun)
 if not(p.projectSettings and p.projectSettings.arrangeSongTime) then return function()end,{} end
 local intervals={}
 for _,r in ipairs(rows)do intervals[#intervals+1]={r.startBar or 0,(r.startBar or 0)+(r.bars or 0)}end
 table.sort(intervals,function(a,b)return a[1]<b[1]end)
 local spans={}
 for _,r in ipairs(intervals)do
  local last=spans[#spans]
  if last and r[1]<=last[2] then last[2]=math.max(last[2],r[2]) else spans[#spans+1]=r end
 end
 if #spans==0 then return nil,"No section selected" end
 local edge=spans[#spans][2]
 local function map(bar)
  local removed=0
  for _,r in ipairs(spans)do
   if bar>=r[1] and bar<r[2] then
    if op=="MOVE" then return math.max(0,bar+delta)
    elseif op=="DELETE" then return nil
    elseif op=="DUPLICATE" then return bar,bar+delta end
   elseif bar>=r[2] then removed=removed+r[2]-r[1] end
  end
  if op=="DELETE" and ripple then return bar-removed end
  if (op=="DUPLICATE" and ripple or op=="GAP") and bar>=edge then return bar+delta end
  return bar
 end
 local orders,changes,counts,markCopies={},{},{},{}
 local function lane(name,list,field,prefix,seconds)
  if type(list)~="table" then return end
  local dest={}
  for _,row in ipairs(list)do
   local pos=tonumber(row[field])or 0
   local bar=seconds and M.barAtSeconds(p,pos) or pos
   local at,copyAt=map(bar)
   if row.timelinePinned then at,copyAt=bar,nil end
   if at~=bar or copyAt then counts[name]=(counts[name]or 0)+1 end
   if not dryRun then
   if at then dest[#dest+1]=row;changes[#changes+1]={row,field,at,seconds} end
   if copyAt then
    local copy=deepcopy(row)
    if prefix and (row.id or name~="Markers")then copy.id=newId(prefix) end
    if name=="Markers" and row.id then markCopies[row.id]=copy.id end
    dest[#dest+1]=copy
    changes[#changes+1]={copy,field,copyAt,seconds,copy.timingMarkerId}
   end
   end
  end
  orders[#orders+1]={list,dest,field}
  return #dest
 end
 lane("Markers",p.markers,"bar","mark")
 local cues=lane("Lights",p.lightshow and p.lightshow.cues,"bar","cue")
 if cues and cues>2048 then return nil,"Edit exceeds the light cue limit" end
 lane("Pattern regions",p.trackRegions,"startBar","reg")
 lane("Audio clips",p.audioClips,"startBar","audio")
 lane("Tempo",p.tempoAutomation,"bar");lane("Meter",p.meterAutomation,"bar")
 local function automation(owner)
  for _,points in pairs(owner and owner.automation or{})do lane("Automation",points,"time","auto",true) end
 end
 for _,tr in ipairs(p.tracks or{})do automation(tr) end
 for _,bus in pairs(p.buses or{})do automation(bus) end
 automation(p.master)
 local conductor={}
 if not dryRun and ripple and (op=="DELETE" or op=="DUPLICATE")then
  local removed=0
  local function remember(at,old)
   conductor[#conductor+1]={bar=at,bpm=M.bpmAtBar(p,old),meter=M.meterAtBar(p,old)}
  end
  if op=="DELETE"then
   for _,span in ipairs(spans)do remember(span[1]-removed,span[2]);removed=removed+span[2]-span[1] end
  else
   for _,span in ipairs(spans)do remember(span[1]+delta,span[1]) end
   remember(edge+delta,edge)
  end
 end
 local function commit()
  for _,change in ipairs(changes)do
   local row,field,bar,seconds,oldMark=change[1],change[2],change[3],change[4],change[5]
   if not seconds then row[field]=bar end
   if row.timelinePinned then row.timingMarkerId=nil end
   if oldMark then row.timingMarkerId=markCopies[oldMark] end
  end
  for _,entry in ipairs(orders)do
   local original,dest,field=unpack(entry)
   for i=#original,1,-1 do original[i]=nil end
   for i,row in ipairs(dest)do original[i]=row end
   if field~="time" then table.sort(original,function(a,b)return a[field]<b[field] end) end
  end
  for _,c in ipairs(conductor)do
   for _,lane in ipairs{{"bpm","tempoAutomation",M.bpmAtBar},{"meter","meterAutomation",M.meterAtBar}}do
    if lane[3](p,c.bar)~=c[lane[1]] then
     local list=p[lane[2]] or {};p[lane[2]]=list
     for i=#list,1,-1 do if math.abs(list[i].bar-c.bar)<1e-8 then table.remove(list,i) end end
     list[#list+1]={bar=c.bar,[lane[1]]=c[lane[1]]}
     table.sort(list,function(a,b)return a.bar<b.bar end)
    end
   end
  end
  for _,change in ipairs(changes)do
   if change[4] then change[1][change[2]]=M.secondsAtBar(p,change[3]) end
  end
  for _,entry in ipairs(orders)do
   if entry[3]=="time" then table.sort(entry[1],function(a,b)return a.time<b.time end) end
  end
  if M.syncLightTimingMarks then M.syncLightTimingMarks(p) end
 end
 return commit,counts
end
function M.sectionTimeSummary(p,row,operation)
 if not row then return "Select a section" end
 if not (p.projectSettings and p.projectSettings.arrangeSongTime) then return "Sections only" end
 local _,counts=M.sectionTimePlan(p,{row},operation or "DUPLICATE",row.bars,p.projectSettings.arrangeRipple,true)
 if type(counts)=="string" then return counts end
 local labels={}
 for _,key in ipairs{"Lights","Markers","Tempo","Meter","Pattern regions","Audio clips","Automation"}do
  if counts[key] then labels[#labels+1]=key.." "..counts[key] end
 end
 return #labels>0 and table.concat(labels," / ") or "Sections only in this span"
end

function M.moveSection(p,id,startBar) if type(id)~="string"or id==""then return false end;for _,a in ipairs(p.arrangement) do if a.id==id then local target=math.max(0,startBar or 0);local apply,e=M.sectionTimePlan(p,{a},"MOVE",target-a.startBar,false);if not apply then return nil,e end;snapshot(p,"Move Section");apply();a.startBar=target;table.sort(p.arrangement,function(x,y)return x.startBar<y.startBar end);return true end end end
function M.resizeSection(p,id,bars) if type(id)~="string"or id==""then return false end;for _,a in ipairs(p.arrangement) do if a.id==id then snapshot(p,"Resize Section");a.bars=math.max(.25,bars or a.bars);return true end end end
function M.splitSection(p,id,atBars)
 if type(id)~="string" or id=="" then return false end
 for i,a in ipairs(p.arrangement)do
  if a.id==id and atBars>0 and atBars<a.bars then
   snapshot(p,"Split Section")
   local offset=a.sourceOffsetBeats or 0
   local span=M.quarterBeatsBetweenBars(p,a.startBar,a.startBar+a.bars)
   a.gridSourceEndBeats=math.max(a.gridSourceEndBeats or 0,offset+span)
   a.gridSeedSectionId=a.gridSeedSectionId or a.id
   local b=deepcopy(a)
   b.id=newId("arr");b.startBar=a.startBar+atBars;b.bars=a.bars-atBars
   b.sourceOffsetBeats=offset+M.quarterBeatsBetweenBars(p,a.startBar,b.startBar)
   a.bars=atBars;table.insert(p.arrangement,i+1,b)
   return b
  end
 end
end
function M.deleteSection(p,id) if p.projectSettings and p.projectSettings.arrangeSongTime then return M.deleteSectionEdit(p,id,false) end;if type(id)~="string"or id==""then return false end;for i,a in ipairs(p.arrangement or {}) do if a.id==id then snapshot(p,"Delete Section");table.remove(p.arrangement,i);return true end end;return false end
M.ARRANGE_NUDGE_STEPS={.25,.5,1,2,4}
function M.arrangementEditSettings(p)
 p.projectSettings=p.projectSettings or{};p.projectSettings.arrangeRipple=p.projectSettings.arrangeRipple==true;local n=tonumber(p.projectSettings.arrangeNudge)or 1;local best,bestd=1,math.huge;for _,q in ipairs(M.ARRANGE_NUDGE_STEPS)do local d=math.abs(q-n);if d<bestd then best,bestd=q,d end end;p.projectSettings.arrangeNudge=best;return p.projectSettings
end
function M.cycleArrangementNudge(p,dir)
 local st=M.arrangementEditSettings(p);local at=1;for i,q in ipairs(M.ARRANGE_NUDGE_STEPS)do if q==st.arrangeNudge then at=i break end end;at=((at-1+(tonumber(dir)or 1))%#M.ARRANGE_NUDGE_STEPS)+1;snapshot(p,"Arrangement Nudge");st.arrangeNudge=M.ARRANGE_NUDGE_STEPS[at];p.dirty=true;return st.arrangeNudge
end
function M.setArrangementRipple(p,value)
 local st=M.arrangementEditSettings(p);local v=value==true;if st.arrangeRipple==v then return v end;snapshot(p,"Arrangement Ripple");st.arrangeRipple=v;p.dirty=true;return v
end
function M.resizeSectionEdit(p,id,bars,ripple)
 if type(id)~="string"or id==""then return false end;local a=nil;for _,q in ipairs(p.arrangement or{})do if q.id==id then a=q break end end;if not a then return false end;local old=math.max(.25,tonumber(a.bars)or.25);local new=math.max(.25,tonumber(bars)or old);if math.abs(new-old)<1e-9 then return true end;local apply
 if ripple then
  if new<old then apply=M.sectionTimePlan(p,{{startBar=a.startBar+new,bars=old-new}},"DELETE",0,true)
  else apply=M.sectionTimePlan(p,{a},"GAP",new-old,true) end
 end
 snapshot(p,"Resize Section");if apply then apply() end;local edge=(a.startBar or 0)+old;a.bars=new;if ripple==true then local d=new-old;for _,q in ipairs(p.arrangement or{})do if q~=a and (q.startBar or 0)>=edge-1e-9 then q.startBar=math.max(0,(q.startBar or 0)+d)end end;table.sort(p.arrangement,function(x,y)return(x.startBar or 0)<(y.startBar or 0)end)end;p.dirty=true;return true
end
function M.deleteSectionEdit(p,id,ripple)
 if type(id)~="string"or id==""then return false end;for i,a in ipairs(p.arrangement or{})do if a.id==id then local edge=(a.startBar or 0)+(a.bars or 0);local amount=math.max(.25,tonumber(a.bars)or.25);local apply,e=M.sectionTimePlan(p,{a},"DELETE",0,ripple);if not apply then return nil,e end;snapshot(p,ripple==true and"Ripple Delete Section"or"Delete Section");apply();table.remove(p.arrangement,i);if ripple==true then for _,q in ipairs(p.arrangement or{})do if(q.startBar or 0)>=edge-1e-9 then q.startBar=math.max(0,(q.startBar or 0)-amount)end end;table.sort(p.arrangement,function(x,y)return(x.startBar or 0)<(y.startBar or 0)end)end;p.dirty=true;return true end end;return false
end
function M.duplicateSectionEdit(p,id,ripple)
 if type(id)~="string"or id==""then return nil end;local src=nil;for _,a in ipairs(p.arrangement or{})do if a.id==id then src=a break end end;if not src then return nil end;local edge=(src.startBar or 0)+(src.bars or 1);local amount=math.max(.25,tonumber(src.bars)or 1);local apply,e=M.sectionTimePlan(p,{src},"DUPLICATE",amount,ripple);if not apply then return nil,e end;snapshot(p,ripple==true and"Ripple Duplicate Section"or"Duplicate Section");apply();if ripple==true then for _,q in ipairs(p.arrangement or{})do if q~=src and(q.startBar or 0)>=edge-1e-9 then q.startBar=(q.startBar or 0)+amount end end end;local q=deepcopy(src);q.id=newId("arr");q.startBar=edge;p.arrangement[#p.arrangement+1]=q;table.sort(p.arrangement,function(a,b)return(a.startBar or 0)<(b.startBar or 0)end);p.dirty=true;return q
end
function M.insertGapAfterSection(p,id,bars)
 local src=nil;for _,a in ipairs(p.arrangement or{})do if a.id==id then src=a break end end;if not src then return nil,"Section not found"end;bars=math.max(.25,tonumber(bars)or 1);local edge=(src.startBar or 0)+(src.bars or 0);local apply=M.sectionTimePlan(p,{src},"GAP",bars,true);snapshot(p,"Insert Arrangement Gap");apply();for _,q in ipairs(p.arrangement or{})do if q~=src and(q.startBar or 0)>=edge-1e-9 then q.startBar=(q.startBar or 0)+bars end end;table.sort(p.arrangement,function(a,b)return(a.startBar or 0)<(b.startBar or 0)end);p.dirty=true;return bars
end
function M.closeNextArrangementGap(p,id)
 local src=nil;for _,a in ipairs(p.arrangement or{})do if a.id==id then src=a break end end;if not src then return nil,"Section not found"end;local edge=(src.startBar or 0)+(src.bars or 0);local nextStart=nil;for _,q in ipairs(p.arrangement or{})do local st=q.startBar or 0;if q~=src and st>=edge-1e-9 and(not nextStart or st<nextStart)then nextStart=st end end;if not nextStart then return 0 end;local gap=math.max(0,nextStart-edge);if gap<=1e-9 then return 0 end;local apply=M.sectionTimePlan(p,{{startBar=edge,bars=gap}},"DELETE",0,true);snapshot(p,"Close Arrangement Gap");apply();for _,q in ipairs(p.arrangement or{})do if q~=src and(q.startBar or 0)>=nextStart-1e-9 then q.startBar=math.max(edge,(q.startBar or 0)-gap)end end;table.sort(p.arrangement,function(a,b)return(a.startBar or 0)<(b.startBar or 0)end);p.dirty=true;return gap
end
function M.editArrangementSelection(p,ids,op,amount,opts)
 p.arrangement=p.arrangement or{};op=tostring(op or""):upper();opts=opts or{};local set={};for _,id in ipairs(ids or{})do if type(id)=="string"and id~=""then set[id]=true end end;local rows={};for _,a in ipairs(p.arrangement)do if set[a.id]then rows[#rows+1]=a end end;if#rows==0 then return nil,"No selected sections"end
 if op=="MOVE"then local delta=tonumber(amount)or 0;local minStart=math.huge;for _,a in ipairs(rows)do minStart=math.min(minStart,tonumber(a.startBar)or 0)end;delta=math.max(delta,-minStart);if math.abs(delta)<1e-9 then return rows end;local apply,e=M.sectionTimePlan(p,rows,"MOVE",delta,false);if not apply then return nil,e end;snapshot(p,"Move Selected Sections");apply();for _,a in ipairs(rows)do a.startBar=math.max(0,(tonumber(a.startBar)or 0)+delta)end;table.sort(p.arrangement,function(a,b)if(a.startBar or 0)==(b.startBar or 0)then return tostring(a.id)<tostring(b.id)end;return(a.startBar or 0)<(b.startBar or 0)end);p.dirty=true;return rows
 elseif op=="MUTE"then local allMuted=true;for _,a in ipairs(rows)do if not a.muted then allMuted=false break end end;local target=not allMuted;snapshot(p,target and"Mute Selected Sections"or"Unmute Selected Sections");for _,a in ipairs(rows)do a.muted=target end;p.dirty=true;return rows,target
 elseif op=="DUPLICATE"then local lo,hi=math.huge,-math.huge;for _,a in ipairs(rows)do lo=math.min(lo,a.startBar or 0);hi=math.max(hi,(a.startBar or 0)+(a.bars or 0))end;local offset=tonumber(amount);if not offset or offset<=0 then offset=math.max(.25,hi-lo)end;local apply,e=M.sectionTimePlan(p,rows,"DUPLICATE",offset,opts.ripple);if not apply then return nil,e end;snapshot(p,"Duplicate Selected Sections");apply();if opts.ripple and p.projectSettings and p.projectSettings.arrangeSongTime then for _,r in ipairs(p.arrangement)do if r.startBar>=hi then r.startBar=r.startBar+offset end end end;local made={};for _,a in ipairs(rows)do local q=deepcopy(a);q.id=newId("arr");q.startBar=(a.startBar or 0)+offset;p.arrangement[#p.arrangement+1]=q;made[#made+1]=q end;table.sort(p.arrangement,function(a,b)if(a.startBar or 0)==(b.startBar or 0)then return tostring(a.id)<tostring(b.id)end;return(a.startBar or 0)<(b.startBar or 0)end);p.dirty=true;return made
 elseif op=="DELETE"then local apply,e=M.sectionTimePlan(p,rows,"DELETE",0,opts.ripple);if not apply then return nil,e end;snapshot(p,opts.ripple==true and"Ripple Delete Selected Sections"or"Delete Selected Sections");apply();local intervals={};for _,a in ipairs(rows)do intervals[#intervals+1]={a.startBar or 0,(a.startBar or 0)+(a.bars or 0)}end;table.sort(intervals,function(a,b)return a[1]<b[1]end);local merged={};for _,iv in ipairs(intervals)do local last=merged[#merged];if last and iv[1]<=last[2]+1e-9 then last[2]=math.max(last[2],iv[2])else merged[#merged+1]={iv[1],iv[2]}end end;for i=#p.arrangement,1,-1 do if set[p.arrangement[i].id]then table.remove(p.arrangement,i)end end;if opts.ripple==true then for _,a in ipairs(p.arrangement)do local st=a.startBar or 0;local shift=0;for _,iv in ipairs(merged)do if st>=iv[2]-1e-9 then shift=shift+(iv[2]-iv[1])elseif st>iv[1]then shift=shift+(st-iv[1]);break else break end end;a.startBar=math.max(0,st-shift)end;table.sort(p.arrangement,function(a,b)if(a.startBar or 0)==(b.startBar or 0)then return tostring(a.id)<tostring(b.id)end;return(a.startBar or 0)<(b.startBar or 0)end)end;p.dirty=true;return #rows
 end;return nil,"Unsupported section selection edit"
end
function M.setSectionScene(p,id,sceneId) if type(id)~="string"or id==""then return false end;local valid=false;for _,sc in ipairs(p.scenes or {})do if sc.id==sceneId then valid=true break end end;if not valid then return false end;for _,a in ipairs(p.arrangement or {})do if a.id==id then snapshot(p,"Change Section Scene");a.sceneId=sceneId;return true end end;return false end
function M.deleteScene(p,id) for i,sc in ipairs(p.scenes or {})do if sc.id==id then snapshot(p,"Delete Scene");table.remove(p.scenes,i);for _,other in ipairs(p.scenes)do
   if other.followDestination==id then other.followDestination=nil;if other.followAction=="NAMED"then other.followAction="NONE" end end
   if type(other.transitions)=="table"then other.transitions[id]=nil;for _,rule in pairs(other.transitions)do if type(rule)=="table" and rule.bridgeId==id then rule.bridgeId=nil end end end
  end;for j=#p.arrangement,1,-1 do if p.arrangement[j].sceneId==id then table.remove(p.arrangement,j) end end;return true end end;return false end
function M.addMarker(p,bar,name,kind) snapshot(p,"Song Marker");p.markers=p.markers or {};local q={bar=math.max(0,bar or 0),name=tostring(name or "MARKER"):sub(1,48),type=kind or "custom"};p.markers[#p.markers+1]=q;table.sort(p.markers,function(a,b)return a.bar<b.bar end);return q end
function M.renameMarker(p,index,name)
 p.markers=p.markers or {};index=math.floor(tonumber(index)or 0);local q=p.markers[index];name=tostring(name or ""):gsub("^%s+",""):gsub("%s+$",""):sub(1,48);if not q or name==""then return false,"Invalid marker"end;snapshot(p,"Rename Marker");q.name=name;p.dirty=true;return true
end
function M.moveMarker(p,index,bar)
 p.markers=p.markers or {};index=math.floor(tonumber(index)or 0);local q=p.markers[index];if not q then return false,"Marker not found"end;snapshot(p,"Move Marker");q.bar=math.max(0,tonumber(bar)or q.bar or 0);table.sort(p.markers,function(a,b)return(a.bar or 0)<(b.bar or 0)end);p.dirty=true;if M.syncLightTimingMarks then M.syncLightTimingMarks(p) end;return true
end
function M.deleteMarker(p,index)
 p.markers=p.markers or {};index=math.floor(tonumber(index)or 0);if index<1 or index>#p.markers then return false,"Marker not found"end;snapshot(p,"Delete Marker");table.remove(p.markers,index);M.syncLightTimingMarks(p);p.dirty=true;return true
end
function M.addTempoPoint(p,bar,bpm)snapshot(p,"Tempo Automation");bar=math.max(0,tonumber(bar)or 0);bpm=clamp(bpm,40,260);for _,q in ipairs(p.tempoAutomation or{})do if math.abs((q.bar or 0)-bar)<1e-6 then q.bpm=bpm;p.dirty=true;return q end end;local q={bar=bar,bpm=bpm};p.tempoAutomation[#p.tempoAutomation+1]=q;table.sort(p.tempoAutomation,function(a,b)return a.bar<b.bar end);p.dirty=true;return q end
local function meterQpb(m)local n,d=tostring(m or"4/4"):match("^(%d+)%/(%d+)$");n,d=tonumber(n)or 4,tonumber(d)or 4;return math.max(.25,n*(4/d))end
function M.addMeterPoint(p,bar,meter)meter=tostring(meter or"4/4");if meter~="4/4"and meter~="3/4"and meter~="6/8"then return nil,"Unsupported meter"end;snapshot(p,"Meter Automation");p.meterAutomation=p.meterAutomation or{};bar=math.max(0,tonumber(bar)or 0);for _,q in ipairs(p.meterAutomation)do if math.abs((q.bar or 0)-bar)<1e-6 then q.meter=meter;p.dirty=true;return q end end;local q={bar=bar,meter=meter};p.meterAutomation[#p.meterAutomation+1]=q;table.sort(p.meterAutomation,function(a,b)return a.bar<b.bar end);p.dirty=true;return q end
function M.quarterBeatsPerBar(p,bar)return meterQpb(M.meterAtBar(p,bar or 0))end
function M.bpmAtBar(p,bar)local bpm=p.bpm;for _,e in ipairs(p.tempoAutomation or{})do if(e.bar or 0)<=bar then bpm=e.bpm else break end end;return bpm end
function M.meterAtBar(p,bar)local meter=p.meter or"4/4";for _,e in ipairs(p.meterAutomation or{})do if(e.bar or 0)<=bar then meter=e.meter else break end end;return meter end
local function timelineBoundaries(p,maxBar)local out={0};for _,q in ipairs(p.tempoAutomation or{})do local b=math.max(0,tonumber(q.bar)or 0);if b>0 and(not maxBar or b<maxBar)then out[#out+1]=b end end;for _,q in ipairs(p.meterAutomation or{})do local b=math.max(0,tonumber(q.bar)or 0);if b>0 and(not maxBar or b<maxBar)then out[#out+1]=b end end;if maxBar then out[#out+1]=maxBar end;table.sort(out);local u={};for _,b in ipairs(out)do if not u[#u]or math.abs(u[#u]-b)>1e-7 then u[#u+1]=b end end;return u end
function M.quarterBeatsBetweenBars(p,a,b)a=math.max(0,tonumber(a)or 0);b=math.max(a,tonumber(b)or a);local bounds=timelineBoundaries(p,b);local q=0;local cur=a;for _,edge in ipairs(bounds)do if edge>cur and edge<b then q=q+(edge-cur)*meterQpb(M.meterAtBar(p,cur));cur=edge end end;if b>cur then q=q+(b-cur)*meterQpb(M.meterAtBar(p,cur))end;return q end
function M.barAfterQuarterBeats(p,startBar,q)startBar=math.max(0,tonumber(startBar)or 0);q=math.max(0,tonumber(q)or 0);local bar=startBar;local guard=0;while q>1e-9 and guard<4096 do guard=guard+1;local nextEdge=math.huge;for _,e in ipairs(p.meterAutomation or{})do if(e.bar or 0)>bar+1e-9 then nextEdge=math.min(nextEdge,e.bar)end end;local qpb=meterQpb(M.meterAtBar(p,bar));local avail=(nextEdge<math.huge)and(nextEdge-bar)*qpb or q;if q<=avail+1e-9 then return bar+q/qpb end;q=q-avail;bar=nextEdge end;return bar end
function M.secondsAtBar(p,bar)bar=math.max(0,tonumber(bar)or 0);local bounds=timelineBoundaries(p,bar);local t=0;for i=1,#bounds-1 do local a,b=bounds[i],bounds[i+1];local q=(b-a)*meterQpb(M.meterAtBar(p,a));t=t+q*60/M.bpmAtBar(p,a)end;return t end
function M.barAtSeconds(p,seconds)seconds=math.max(0,tonumber(seconds)or 0);local bar,t=0,0;local guard=0;while guard<4096 do guard=guard+1;local nextEdge=math.huge;for _,e in ipairs(p.tempoAutomation or{})do if(e.bar or 0)>bar+1e-9 then nextEdge=math.min(nextEdge,e.bar)end end;for _,e in ipairs(p.meterAutomation or{})do if(e.bar or 0)>bar+1e-9 then nextEdge=math.min(nextEdge,e.bar)end end;local qpb=meterQpb(M.meterAtBar(p,bar));local bpm=M.bpmAtBar(p,bar);if nextEdge==math.huge then return bar+(seconds-t)/(qpb*60/bpm)end;local seg=(nextEdge-bar)*qpb*60/bpm;if seconds<=t+seg then return bar+(seconds-t)/(qpb*60/bpm)end;t=t+seg;bar=nextEdge end;return bar end
function M.barDuration(p,bar)return M.secondsAtBar(p,(tonumber(bar)or 0)+1)-M.secondsAtBar(p,tonumber(bar)or 0)end
function M.duration(p) local last=0;for _,a in ipairs(p.arrangement or {}) do if not a.muted then last=math.max(last,(a.startBar or 0)+(a.bars or 0))end end;for _,r in ipairs(p.trackRegions or{})do if not r.muted then last=math.max(last,(r.startBar or 0)+(r.bars or 0))end end;for _,c in ipairs(p.audioClips or{})do if not c.muted then last=math.max(last,(c.startBar or 0)+(c.bars or 0))end end;return M.secondsAtBar(p,last) end
function M.generateBuild(p,startBar,bars) bars=bars or 8;local own=M.beginGesture(p,"Generate Build");M.addMarker(p,startBar,"BUILD","build");M.addMarker(p,startBar+bars-.25,"PRE-DROP","predrop");p.lightshow.cues[#p.lightshow.cues+1]={bar=startBar+bars-.25,type="blackout",amount=.8,duration=.22};normalizeLightshow(p.lightshow);p.lightshow.autoGenerated=false;p.lightshow.customized=true;if own then M.endGesture(p) end;return true end
function M.generateDrop(p,bar) local own=M.beginGesture(p,"Generate Drop");M.addMarker(p,bar,"DROP","drop");p.lightshow.cues[#p.lightshow.cues+1]={bar=bar,type="drop_flash",amount=1,duration=.2};p.lightshow.cues[#p.lightshow.cues+1]={bar=bar,type="laser_burst",amount=.9,duration=1};normalizeLightshow(p.lightshow);p.lightshow.autoGenerated=false;p.lightshow.customized=true;if own then M.endGesture(p) end;return true end
function M.generateTransition(p,bar,bars) local own=M.beginGesture(p,"Generate Transition");M.addMarker(p,bar,"TRANSITION","transition");p.lightshow.cues[#p.lightshow.cues+1]={bar=bar,type="sweep",amount=.72,duration=bars or 2};normalizeLightshow(p.lightshow);p.lightshow.autoGenerated=false;p.lightshow.customized=true;if own then M.endGesture(p) end;return true end
M.MASTER_TARGETS={STREAMING={rmsDb=-14,truePeakDb=-1,name="Streaming"},CLUB={rmsDb=-9,truePeakDb=-.5,name="Club"},GAME={rmsDb=-12,truePeakDb=-1,name="Game"},DYNAMIC={rmsDb=-17,truePeakDb=-1.5,name="Dynamic"}}
function M.setMasterTarget(p,target)target=tostring(target or"STREAMING"):upper();if not M.MASTER_TARGETS[target]then return nil,"Unknown mastering target"end;snapshot(p,"Master Target");p.master=p.master or{};p.master.target=target;p.dirty=true;return M.MASTER_TARGETS[target]end
function M.masterTarget(p)local key=tostring(p and p.master and p.master.target or"STREAMING"):upper();return M.MASTER_TARGETS[key]or M.MASTER_TARGETS.STREAMING,key end

function M.autoMaster(p,preset)
 snapshot(p,"Auto Master");preset=tostring(preset or "BALANCED"):upper();p.master.preset=preset
 if preset=="FESTIVAL" then p.master.gain=.96;p.master.compressor={threshold=-10,ratio=2.4,attack=.012,release=.16,makeup=1.2};p.master.limiter.ceiling=.91
 elseif preset=="BASS HEAVY" then p.master.gain=.92;p.master.eq.low=1.5;p.master.compressor.ratio=2.2;p.master.limiter.ceiling=.90
 elseif preset=="LOUD" then p.master.gain=.98;p.master.compressor={threshold=-12,ratio=3,attack=.008,release=.12,makeup=1.8};p.master.limiter.ceiling=.89
 else p.master.gain=.92;p.master.compressor={threshold=-8,ratio=2,attack=.02,release=.18,makeup=.6};p.master.limiter.ceiling=.92 end;return true
end
function M.analyze(p,opts)
 opts=opts or{};local yieldFn=opts.yieldFn
 local function checkpoint(stage,progress)if yieldFn then yieldFn(stage,clamp(tonumber(progress)or 0,0,1))end end
 local dur=M.duration(p);local rate=8;local count=math.max(1,math.ceil(dur*rate));local rows={}
 for i=1,count do rows[i]={0,0,0,0,0,0,0,0,0,0,.5,0,0};if i%128==0 then checkpoint("analysis_grid",.12*(i/count))end end
 checkpoint("analysis_events",.12)
 local events=M.projectEvents and M.projectEvents(p,{yieldFn=function(stage,progress)checkpoint(stage or"analysis_events",.12+.43*(tonumber(progress)or 0))end}) or {};local function addPulse(t,ch,amp,decay,pan,melody)
  local first=math.max(1,math.floor(t*rate)+1);local last=math.min(count,math.ceil((t+decay)*rate)+1)
  for i=first,last do local dt=(i-1)/rate-t;if dt>=0 then local w=math.exp(-dt/math.max(.02,decay*.42));rows[i][ch]=clamp(rows[i][ch]+amp*w,0,1);if pan then rows[i][11]=clamp(rows[i][11]*(1-w)+pan*w,0,1) end;if melody then rows[i][12]=clamp(rows[i][12]+melody*w,0,1) end;rows[i][13]=clamp(rows[i][13]+.12*w,0,1) end end
 end
 local function classify(e)
  local name=(tostring(e.track and e.track.name or "").." "..tostring(e.track and e.track.instrument or "").." "..tostring(e.sample or "")):lower()
  if name:find("kick") then return 1,1,.24 elseif name:find("bass") or name:find("sub") then return 2,.86,.38 elseif name:find("snare") or name:find("clap") then return 3,.9,.25 elseif name:find("hat") or name:find("cymbal") or name:find("perc") then return 4,.62,.16 elseif name:find("riser") or name:find("uplift") then return 7,.75,1.2 elseif name:find("impact") or name:find("crash") or name:find("subdrop") then return 8,.9,.65 elseif name:find("fill") then return 9,.72,.45 elseif e.kind=="note" then return 5,.72,.36 else return 5,.45,.28 end
 end
 local eventTotal=math.max(1,#events)
 for ei,e in ipairs(events) do local ch,amp,dec=classify(e);local pan=clamp(((e.track and e.track.pan) or 0)*.5+.5,0,1);local mel=e.kind=="note" and clamp(((e.pitch or 60)-24)/84,0,1) or nil;addPulse(e.time,ch,amp*clamp(e.velocity or .8,0,1),dec,pan,mel);if ei%64==0 then checkpoint("analysis_pulses",.55+.25*(ei/eventTotal))end end
 checkpoint("analysis_markers",.81)
 local markers=p.markers or {};local energy={}
 for mi,m in ipairs(markers) do local mt=M.secondsAtBar(p,m.bar);local e=.45;if m.type=="intro" then e=.2 elseif m.type=="build" then e=.72 elseif m.type=="drop" then e=1 elseif m.type=="breakdown" then e=.3 elseif m.type=="outro" then e=.32 end;energy[#energy+1]={bar=m.bar,time=mt,energy=e,label=m.name,type=m.type};if m.type=="drop" then addPulse(mt,10,1,.35,nil,nil);addPulse(mt,8,1,.5,nil,nil) elseif m.type=="build" then addPulse(mt,7,.55,2,nil,nil) end;if mi%32==0 then checkpoint("analysis_markers",.81+.05*(mi/math.max(1,#markers)))end end
 for i=1,count do local r=rows[i];r[13]=clamp(r[13]+.22*r[1]+.18*r[2]+.12*r[3]+.08*r[4]+.12*r[5]+.12*r[7]+.14*r[8],0,1);if r[12]==0 then r[12]=.15*r[5] end;if i%128==0 then checkpoint("analysis_finalize",.86+.13*(i/count))end end
 checkpoint("analysis_finalize",1)
 p.analysis={rate=rate,duration=dur,rows=rows,energy=energy,bpm=p.bpm,meter=p.meter,authoritative=true,eventCount=#events,source1178=M.lightshowSourceSignature(p,true)};p.dirty=true;return p.analysis
end
local SHOW_PRESETS={Festival={laser=.9,strobe=.65,fog=.75},Arena={laser=.72,strobe=.55,fog=.62},Club={laser=.64,strobe=.48,fog=.65},Trance={laser=.78,strobe=.42,fog=.72},Bass={laser=.82,strobe=.62,fog=.82},["Laser Heavy"]={laser=1,strobe=.60,fog=.70},["Hard Rave"]={laser=.95,strobe=.88,fog=.78},Atmospheric={laser=.38,strobe=.18,fog=.85},Minimal={laser=.25,strobe=.12,fog=.38},Custom={laser=.7,strobe=.5,fog=.6}}
function M.lightshowSourceSignature(p,musicOnly)
 local out={tostring(p.bpm or 0),tostring(p.meter or"4/4"),tostring(musicOnly and "analysis" or p.lightshow and p.lightshow.preset or"Festival")}
 if not musicOnly and p.lightshow and type(p.lightshow.director1178)=='string' then out[#out+1]='Director/'..p.lightshow.director1178 end
 for _,a in ipairs(p.arrangement or{})do out[#out+1]=table.concat({"A",tostring(a.sceneId),tostring(a.startBar or 0),tostring(a.bars or 0)},":");local keys={};for k in pairs(a.patternOverrides or{})do keys[#keys+1]=k end;table.sort(keys);for _,k in ipairs(keys)do out[#out+1]=table.concat({"C",tostring(a.id or""),tostring(k),tostring(a.patternOverrides[k])},":")end end
 for _,m in ipairs(p.markers or{})do out[#out+1]=table.concat({"M",tostring(m.bar or 0),tostring(m.type or""),tostring(m.name or"")},":")end
 for _,t in ipairs(p.tempoAutomation or{})do out[#out+1]=table.concat({"T",tostring(t.bar or 0),tostring(t.bpm or 0)},":")end
 for _,m in ipairs(p.meterAutomation or{})do out[#out+1]=table.concat({"S",tostring(m.bar or 0),tostring(m.meter or "4/4")},":")end
 return table.concat(out,"|")
end
function M.generateLightshow(p,preset,yieldFn)
 local a=p.analysis
 if not a or (a.source1178 and a.source1178~=M.lightshowSourceSignature(p,true)) then a=M.analyze(p) end
 preset=preset or p.lightshow.preset or "Festival"
 local preserved={}
 for _,q in ipairs(p.lightshow.cues or{})do
  if q.manualLock or q.muted or q.orphanedFixtureId or q.origin~='GENERATED' then preserved[#preserved+1]=deepcopy(q) end
 end
 local cues,why=V.require('DirectorProject1178').cues(M,p,a,preset,SHOW_PRESETS[preset] or SHOW_PRESETS.Festival,preserved,yieldFn)
 if not cues then return nil,why end
 if not yieldFn then snapshot(p,"Generate Lightshow") end
 p.lightshow.preset=preset
 p.lightshow.customPalette=p.lightshow.customPalette or{.86,.48}
 p.lightshow.cues=cues
 normalizeLightshow(p.lightshow)
 for _,q in ipairs(preserved)do p.lightshow.cues[#p.lightshow.cues+1]=normalizeLightCue(q)end
 table.sort(p.lightshow.cues,function(a,b)if a.bar==b.bar then return a.id<b.id end;return a.bar<b.bar end)
 p.lightshow.generated=true;p.lightshow.autoGenerated=true;p.lightshow.customized=#preserved>0;p.lightshow.generatedSignature=M.lightshowSourceSignature(p);return p.lightshow
end

-- Build an automatic show without blocking the host input frame. Analysis runs on
-- a detached project snapshot and yields through the same bounded checkpoints used
-- by publish preparation. The source project is mutated only at the final commit,
-- and only if its edit serial is unchanged.
function M.newLightshowJob(p,preset)
 if type(p)~="table" then return nil,"Project unavailable"end;local ok,e=M.validate(p);if not ok then return nil,e end
 local sourceSerial=tonumber(p._changeSerial)or 0;local q=M._copyLiveProject(p);q._autosaveClock=nil;preset=preset or(q.lightshow and q.lightshow.preset)or"Festival"
 -- An explicit regeneration must see instrument edits since the last
 -- analysis, including changes made inside an existing clip. Yield through
 -- the normal event scan and avoid retaining an obsolete row grid.
 q.analysis=nil
 local labels={analysis_grid="BUILDING ANALYSIS GRID",analysis_events="ANALYZING SONG EVENTS",analysis_sort="SORTING SONG EVENTS",analysis_chokes="RESOLVING CHOKE GROUPS",analysis_pulses="ANALYZING ENERGY",analysis_markers="ANALYZING SONG SECTIONS",analysis_finalize="FINALIZING ANALYSIS"}
 local J={progress=0,state="ready",result=nil,error=nil,cancelled=false,projectSerial=sourceSerial,stage="analysis",stageLabel="BUILDING ANALYSIS GRID"}
 J.co=coroutine.create(function()
  M.analyze(q,{yieldFn=function(stage,progress)J.stage=stage or"analysis";J.stageLabel=labels[stage]or"ANALYZING SONG";J.progress=.88*clamp(tonumber(progress)or 0,0,1);coroutine.yield(J.progress)end})
  if J.cancelled then return nil,"cancelled"end
  J.stage="lightshow";J.stageLabel="CHOREOGRAPHING LIGHTSHOW";J.progress=.92;coroutine.yield(J.progress);if J.cancelled then return nil,"cancelled"end
  local generated,err=M.generateLightshow(q,preset,function(fraction)
   J.progress=.92+.05*fraction;coroutine.yield(J.progress)
  end)
  if not generated then return nil,err end
  if(tonumber(p._changeSerial)or 0)~=sourceSerial then return nil,"Project changed during lightshow generation; generate again"end
  J.stage="commit";J.stageLabel="APPLYING LIGHTSHOW";J.progress=.98;coroutine.yield(J.progress);if J.cancelled then return nil,"cancelled"end
  if(tonumber(p._changeSerial)or 0)~=sourceSerial then return nil,"Project changed during lightshow generation; generate again"end
  snapshot(p,"Generate Lightshow");p.analysis=deepcopy(q.analysis);p.lightshow=deepcopy(q.lightshow);p.dirty=true;return p.lightshow
 end)
 function J:update(blocks)
  if self.state=="done"or self.state=="error"or self.state=="cancelled"then return self.state end;if self.cancelled then self.state="cancelled";return self.state end;self.state="preparing";blocks=math.max(1,math.floor(tonumber(blocks)or 1))
  for _=1,blocks do if coroutine.status(self.co)=="dead"then break end;local okx,a,b=coroutine.resume(self.co);if not okx then self.error=tostring(a);self.state="error";return self.state end;if coroutine.status(self.co)=="dead"then if a then self.result=a;self.progress=1;self.state="done"else self.error=tostring(b or"Lightshow generation failed");self.state=self.cancelled and"cancelled"or"error"end;return self.state else self.progress=math.max(self.progress or 0,tonumber(a)or 0)end end;return self.state
 end
 function J:cancel()if self.state=="done"or self.state=="error"then return self.state end;self.cancelled=true;self.state="cancelled";return self.state end
 return J
end
function M.ensureLightshowCurrent(p)
 p.lightshow=p.lightshow or{preset="Festival",palette="Rainbow",customPalette={.86,.48},cues={}};local sig=M.lightshowSourceSignature(p);if #(p.lightshow.cues or{})==0 then return M.generateLightshow(p,p.lightshow.preset),true end;if p.lightshow.autoGenerated and p.lightshow.generatedSignature~=sig then return M.generateLightshow(p,p.lightshow.preset),true end;return p.lightshow,false
end
local function markCustomLightshow(p)p.lightshow.generated=true;p.lightshow.autoGenerated=false;p.lightshow.customized=true;p.lightshow.generatedSignature=nil end
-- Pass 1178. All planning and validation precedes the single undo point.
-- Discard stale proposals after any project switch, edit or history move.
function M.captureDirector1178(p,view)
 if not p or not view or p~=view.project or p.lightshow~=view.show or
   p._changeSerial~=view.revision or SNAPSHOT_LOCK[p] then return nil,'Project changed / preview again' end
 local rows,order,seen={},{},{}
 for _,q in ipairs(p.lightshow.cues)do
  if not q.id or seen[q.id] then return nil,'Check cue identities' end
  seen[q.id]=true
 end
 for _,q in ipairs(view.keep)do rows[#rows+1]=q;order[q]=#rows end
 local selected
 for _,q in ipairs(view.add)do
  local c=deepcopy(q)
  if not M.LightCurve.validate(c.intensityKeys) or not M.FixtureMotion.validate(c.fixtureMotionKeys) then
   return nil,'Check curve keys'
  end
  if c.fixtureId then
   local f=M.lightFixtureById(p,c.fixtureId)
   if not f or not f.enabled or f.role~='laser_projector' then return nil,'Check laser patch' end
  end
  repeat c.id=newId('cue') until not seen[c.id]
  seen[c.id]=true
  rows[#rows+1]=normalizeLightCue(c);order[c]=#rows
  selected=selected or c
 end
 if not selected or #rows>2048 then return nil,'Check cue limit' end
 table.sort(rows,function(a,b)return a.bar<b.bar or a.bar==b.bar and order[a]<order[b] end)
 local check={}
 for k,v in pairs(p)do check[k]=v end
 check.lightshow={}
 for k,v in pairs(p.lightshow)do check.lightshow[k]=v end
 check.lightshow.cues=rows
 local ok,err=M.validate(check)
 if not ok then return nil,err end
 snapshot(p,'Capture Director Phrase')
 p.lightshow.cues=rows
 markCustomLightshow(p)
 return selected
end
function M.projectDirector1178(p,name)
 if not p or SNAPSHOT_LOCK[p] then return nil,'Finish the current edit' end
 if name and not V.require('DirectorConcert1175').styles[name] then return nil,'Check Director' end
 if p.lightshow.director1178==name then return true end
 snapshot(p,'Project Light FX Director')
 p.lightshow.director1178=name
 return true
end
-- A resize stretches the visible part of a previously trimmed gesture.
-- Only trimLightCue changes how much of the original curve is exposed.
function M._resizeLightCue589(c,duration)
 if c.curveSourceSeconds and duration~=c.duration then
  c.curveSourceSeconds=math.max(duration,c.curveSourceSeconds*(duration/c.duration))
 end
 c.duration=duration
end
function M.snapLightCueBar(p,bar,quarterGrid)
 local beats=M.quarterBeatsBetweenBars(p,0,bar)
 return M.barAfterQuarterBeats(p,0,math.floor(beats/quarterGrid+.5+1e-9)*quarterGrid)
end
function M.syncLightshowToMusic(p)
 p.lightshow=normalizeLightshow(p.lightshow or{preset="Festival",palette="Rainbow",customPalette={.86,.48},cues={}})
 local cues=p.lightshow.cues or{};if #cues==0 then return 0,0 end
 local q=tostring((p.projectSettings and p.projectSettings.quantize)or"1/16");local quarterGrid=({["1/4"]=1,["1/8"]=.5,["1/16"]=.25,["1/32"]=.125})[q]or.25
 local barGrid=quarterGrid/M.quarterBeatsPerBar(p);snapshot(p,"Sync Lightshow to Music")
 for _,c in ipairs(cues)do
  -- Quantize in musical time. The opening meter and the tempo of a
  -- single step may both be wrong by the end of this cue.
  local snapped=M.snapLightCueBar(p,c.bar,quarterGrid)
  if math.abs(snapped-c.bar)>1e-9 then c.timingMarkerId=nil end
  c.bar=snapped
  local st=M.secondsAtBar(p,c.bar)
  local endBar=M.barAtSeconds(p,st+c.duration)
  local beats=M.quarterBeatsBetweenBars(p,c.bar,endBar)
  local steps=math.max(1,math.floor(beats/quarterGrid+.5+1e-9))
  local finish=M.barAfterQuarterBeats(p,c.bar,steps*quarterGrid)
  M._resizeLightCue589(c,math.max(.02,M.secondsAtBar(p,finish)-st))
  c.beatSync=true;c.frequency=clamp(1/quarterGrid,.25,8);normalizeLightCue(c)
 end
 table.sort(cues,function(a,b)return a.bar<b.bar end);p.lightshow.syncMode="PROJECT_GRID";p.lightshow.syncQuantize=q;markCustomLightshow(p);return #cues,barGrid
end
function M.addLightCue(p,cue) snapshot(p,"Lightshow Cue");local c=normalizeLightCue(deepcopy(cue or {}));p.lightshow.cues[#p.lightshow.cues+1]=c;table.sort(p.lightshow.cues,function(a,b)return a.bar<b.bar end);markCustomLightshow(p);return c end
function M.editLightCue(p,id,values)
 for _,c in ipairs((p.lightshow and p.lightshow.cues) or {})do
  if c.id==id then
   snapshot(p,"Edit Light Cue")
   local oldBar=c.bar
   if values and values.bar~=nil then c.timingMarkerId=nil end
   if values and values.duration and c.curveSourceSeconds and c.duration>0 then c.curveSourceSeconds=c.curveSourceSeconds*values.duration/c.duration end
   for k,v in pairs(values or {})do c[k]=v end
   c.origin='MANUAL'
   normalizeLightCue(c)
   -- Lua's sort can permute equal keys. Editing a look, dimmer or motion
   -- must leave the authored stack and its selected row in place.
   if c.bar~=oldBar then table.sort(p.lightshow.cues,function(a,b)return a.bar<b.bar end)end
   markCustomLightshow(p);return c
  end
 end
 return nil
end
function M.deleteLightCue(p,id) for i,c in ipairs((p.lightshow and p.lightshow.cues) or {})do if c.id==id then snapshot(p,"Delete Light Cue");table.remove(p.lightshow.cues,i);markCustomLightshow(p);return true end end;return false end
-- Pass955: direct show programming, with immutable authoring identities and one
-- undo step for a group. These are project edits, not lighting hardware calls.
function M.lightCueById(p,id)
 for i,c in ipairs(p and p.lightshow and p.lightshow.cues or{})do if c.id==id then return c,i end end
 return nil
end
function M.setLightCueLock(p,id,locked)
 local c=M.lightCueById(p,id);if not c then return nil,"Cue not found"end
 if c.manualLock==(locked==true)then return c end
 snapshot(p,"Protect Authored Light Cue");c.manualLock=locked==true;c.origin="MANUAL";markCustomLightshow(p);return c
end
-- Muting is an undoable project operation, independent of generator lock.
-- Missing/disabled fixtures must never be reactivated at the avatar origin.
-- Pass961: persistent, undoable intensity keyframes shared by the Arranger,
-- Light FX editor, published My Beats sidecar and real World Tour events.
function M.lightCueIntensityAt(cue,phase)
 return (tonumber(cue and cue.amount)or 0)*M.LightCurve.evaluate(cue and cue.intensityKeys,phase)
end
function M.setLightCueIntensityKeys(p,id,keys)
 local c=M.lightCueById(p,id);if not c then return nil,'Cue not found' end
 local cloned,why=M.LightCurve.copy(keys)
 if keys~=nil and not cloned then return nil,why end
 snapshot(p,'Edit Light Cue Intensity Curve')
 c.intensityKeys=cloned;c.origin='MANUAL';c.manualLock=true
 markCustomLightshow(p);return c
end
function M.addLightCueIntensityKey(p,id,at,value)
 local c=M.lightCueById(p,id);if not c then return nil,'Cue not found' end
 if not M.LightCurve.validate(c.intensityKeys)then return nil,'Existing curve invalid' end
 local points=M.LightCurve.copy(c.intensityKeys)or M.LightCurve.defaults()
 if #points>=M.LightCurve.MAX_KEYS then return nil,'Intensity keyframe limit' end
 if type(at)~='number' or at~=at or at<=.01 or at>=.99 then return nil,'Key must be inside cue' end
 if type(value)~='number' or value~=value or value<0 or value>1 then return nil,'Intensity must be 0-100%' end
 for _,point in ipairs(points)do if math.abs(at-point.at)<M.LightCurve.MIN_SPACING-1e-8 then return nil,'Key too close to an existing point' end end
 -- Inherit the segment's outgoing interpolation. Inserting in a HOLD
 -- segment must not accidentally invent a bright ramp; LINEAR remains
 -- exactly shape-preserving when inserted at the interpolated value.
 local shape='LINEAR'
 for i=1,#points-1 do
  if at>points[i].at and at<points[i+1].at then shape=points[i].curve or'LINEAR';break end
 end
 local target={at=at,value=value,curve=shape}
 points[#points+1]=target;table.sort(points,function(a,b)return a.at<b.at end)
 local saved,why=M.setLightCueIntensityKeys(p,id,points)
 if saved then for i,v in ipairs(saved.intensityKeys)do if math.abs(v.at-at)<1e-8 then return saved,i end end end
 return nil,why
end
function M.editLightCueIntensityKey(p,id,index,changes)
 local c=M.lightCueById(p,id);if not c then return nil,'Cue not found' end
 local points=M.LightCurve.copy(c.intensityKeys)or(c.intensityKeys==nil and M.LightCurve.defaults())
 if not points then return nil,'Invalid intensity curve' end
 index=tonumber(index)
 if not index or index%1~=0 or index<1 or index>#points then return nil,'Keyframe not found' end
 if type(changes)~='table' then return nil,'Invalid keyframe edit' end
 for k in pairs(changes)do if k~='at' and k~='value' and k~='curve' then return nil,'Unknown keyframe edit' end end
 local key=points[index]
 if changes.at~=nil then
  local at=changes.at
  if type(at)~='number' or at~=at then return nil,'Invalid keyframe time' end
  if index==1 or index==#points then
   if math.abs(at-key.at)>1e-8 then return nil,'Endpoints are time locked' end
  elseif at<points[index-1].at+.01-1e-8 or at>points[index+1].at-.01+1e-8 then return nil,'Keyframe crosses neighbor' end
  key.at=at
 end
 if changes.value~=nil then key.value=changes.value end
 if changes.curve~=nil then key.curve=changes.curve end
 local saved,why=M.setLightCueIntensityKeys(p,id,points)
 return saved and saved.intensityKeys[index]or nil,why
end
function M.deleteLightCueIntensityKey(p,id,index)
 local c=M.lightCueById(p,id);if not c then return nil,'Cue not found' end
 local points=M.LightCurve.copy(c.intensityKeys)
 if not points then return nil,'No custom intensity curve' end
 index=tonumber(index)
 if not index or index%1~=0 or index<=1 or index>=#points then return nil,'Only interior keys can be removed' end
 table.remove(points,index)
 return M.setLightCueIntensityKeys(p,id,points)
end
-- Pass964: one deterministic world-target and color blend curve per cue.
-- The fixture's birth X/Y/Z NEVER moves, only the aim target and hue blend.
function M.setLightCueFixtureMotion(p,id,keys)
 local c=M.lightCueById(p,id);if not c then return nil,'Cue not found' end
 if keys~=nil then
  if c.anchorMode~='WORLD_FIXED' or not(c.fixtureId or c.fixtureGroupId) then return nil,'Patch a world fixture first' end
  local members=M.LightAuthor.expand(p.lightshow,c)
  if members then
   if #members==0 then return nil,'Active laser fixture required' end
   for _,row in ipairs(members) do if row.fixtureRole~='laser_projector' then return nil,'Group must contain only laser fixtures' end end
  else
   local f=M.lightFixtureById(p,c.fixtureId)
   if not f or f.enabled~=true or f.role~='laser_projector' then return nil,'Active laser fixture required' end
  end
 end
 local saved,why=M.FixtureMotion.copy(keys)
 if keys~=nil and not saved then return nil,why end
 snapshot(p,'Edit World Fixture Motion')
 c.fixtureMotionKeys=saved;c.origin='MANUAL';markCustomLightshow(p)
 return c
end
function M.addLightCueFixtureMotionKey(p,id,at)
 local c=M.lightCueById(p,id);if not c then return nil,'Cue not found' end
 local pts=M.FixtureMotion.copy(c.fixtureMotionKeys)or(c.fixtureMotionKeys==nil and M.FixtureMotion.defaults())
 if not pts then return nil,'Malformed fixture keys' end
 if #pts>=M.FixtureMotion.MAX_KEYS then return nil,'Fixture key limit' end
 if type(at)~='number' or at~=at or at<=.01 or at>=.99 then return nil,'Key must be inside cue' end
 local insertIndex
 for i=2,#pts do if at<pts[i].at then insertIndex=i;break end end
 if not insertIndex or at-pts[insertIndex-1].at<M.FixtureMotion.MIN_SPACING or
        pts[insertIndex].at-at<M.FixtureMotion.MIN_SPACING then return nil,'Keys too close' end
 local x,y,z,mix=M.FixtureMotion.evaluate(pts,at)
 if not x then return nil,y end
 -- New key inherits its segment curve so inserting inside a HOLD segment
 -- never accidentally invents a pan/tilt ramp or hue flash.
 table.insert(pts,insertIndex,{at=at,dx=x,dy=y,dz=z,mix=mix,curve=pts[insertIndex-1].curve})
 local saved,why=M.setLightCueFixtureMotion(p,id,pts)
 return saved and saved.fixtureMotionKeys[insertIndex]or nil,saved and insertIndex or why
end
function M.editLightCueFixtureMotionKey(p,id,index,changes)
 local c=M.lightCueById(p,id);if not c then return nil,'Cue not found' end
 local pts=M.FixtureMotion.copy(c.fixtureMotionKeys)or(c.fixtureMotionKeys==nil and M.FixtureMotion.defaults())
 if not pts then return nil,'Malformed fixture keys' end
 index=tonumber(index)
 if not index or index%1~=0 or index<1 or index>#pts or type(changes)~='table' then return nil,'Invalid fixture key edit' end
 local allowed={at=true,dx=true,dy=true,dz=true,mix=true,curve=true}
 for k in pairs(changes)do if not allowed[k]then return nil,'Unknown fixture key field' end end
 if changes.at~=nil then
  if type(changes.at)~='number' or changes.at~=changes.at then return nil,'Invalid fixture key time' end
  if index==1 or index==#pts then
   if math.abs(changes.at-pts[index].at)>1e-8 then return nil,'Endpoint timing locked' end
  elseif changes.at<pts[index-1].at+.01-1e-8 or changes.at>pts[index+1].at-.01+1e-8 then return nil,'Key crosses neighbor' end
 end
 for k,v in pairs(changes)do pts[index][k]=v end
 local saved,why=M.setLightCueFixtureMotion(p,id,pts)
 return saved and saved.fixtureMotionKeys[index]or nil,why
end
function M.deleteLightCueFixtureMotionKey(p,id,index)
 local c=M.lightCueById(p,id);if not c then return nil,'Cue not found' end
 local pts=M.FixtureMotion.copy(c.fixtureMotionKeys)
 if not pts then return nil,'No custom fixture automation' end
 index=tonumber(index)
 if not index or index%1~=0 or index<=1 or index>=#pts then return nil,'Only interior fixture keys can be removed' end
 table.remove(pts,index)
 return M.setLightCueFixtureMotion(p,id,pts)
end
function M.setLightCueMuted(p,id,muted)
 local c=M.lightCueById(p,id)
 if not c then return nil,'Cue not found' end
 if type(muted)~='boolean' then return nil,'Mute must be boolean' end
 if not muted then
  if c.orphanedFixtureId then return nil,'Repatch the deleted fixture first' end
  if c.fixtureId then
   local f=M.lightFixtureById(p,c.fixtureId)
   if not f or not f.enabled then return nil,'Fixture unavailable; repair before unmuting' end
  end
 end
 if c.muted==muted then return c end
 snapshot(p,muted and 'Mute Light Cue' or 'Unmute Light Cue')
 c.muted=muted;c.origin='MANUAL';markCustomLightshow(p)
 return c
end
function M.duplicateLightCue(p,id,offsetBars)
 local c=M.lightCueById(p,id);if not c then return nil,"Cue not found"end
 offsetBars=tonumber(offsetBars)or 1;if offsetBars~=offsetBars or offsetBars < -131072 or offsetBars > 131072 then return nil,"Invalid cue offset"end
 if #p.lightshow.cues>=2048 then return nil,"Cue limit reached"end
 local q=deepcopy(c);q.id=newId("cue");q.bar=math.max(0,(c.bar or 0)+offsetBars);if q.bar~=c.bar then q.timingMarkerId=nil end;q.manualLock=false;q.origin="MANUAL";normalizeLightCue(q)
 snapshot(p,"Duplicate Light Cue");p.lightshow.cues[#p.lightshow.cues+1]=q
 table.sort(p.lightshow.cues,function(a,b)if a.bar==b.bar then return a.id<b.id end;return a.bar<b.bar end)
 markCustomLightshow(p);return q
end
function M.batchLightCueEdit(p,ids,changes)
 if type(ids)~="table"or type(changes)~="table"then return nil,"Invalid cue edit"end
 local chosen,seen={},{};if #ids<1 or #ids>256 then return nil,"Select 1-256 cues"end
 for _,id in ipairs(ids)do
  if type(id)~="string"or seen[id]then return nil,"Duplicate or invalid selection"end
  local cue=M.lightCueById(p,id);if not cue then return nil,"Cue selection changed"end
  chosen[#chosen+1]=cue;seen[id]=true
 end
 local allowed={deltaBar=true,deltaAmount=true,deltaDuration=true,layer=true,manualLock=true}
 for k in pairs(changes)do if not allowed[k]then return nil,"Unknown edit parameter"end end
 local deltaBar=tonumber(changes.deltaBar or 0);local deltaAmount=tonumber(changes.deltaAmount or 0);local deltaDuration=tonumber(changes.deltaDuration or 0)
 local function validDelta(v)return v and v==v and math.abs(v)<=65536 end
 if not (validDelta(deltaBar) and validDelta(deltaAmount) and validDelta(deltaDuration)) then return nil,"Invalid cue edit value"end
 if changes.layer~=nil and (type(changes.layer)~="number"or changes.layer<1 or changes.layer>8 or changes.layer%1~=0)then return nil,"Layer must be 1-8"end
 if changes.manualLock~=nil and type(changes.manualLock)~="boolean"then return nil,"Lock must be boolean"end
 -- Reject invalid moves atomically before the undo entry is created. Normalized
 -- intensities and durations are still bounded by existing cue invariants.
 for _,cue in ipairs(chosen)do if (cue.bar or 0)+deltaBar < 0 or (cue.duration or .25)+deltaDuration < .02 then return nil,"Cue edit exceeds timeline bounds"end end
 snapshot(p,"Edit Selected Light Cues")
 for _,cue in ipairs(chosen)do
  cue.bar=(cue.bar or 0)+deltaBar;cue.amount=clamp((cue.amount or .75)+deltaAmount,0,1)
  if deltaBar~=0 then cue.timingMarkerId=nil end
  M._resizeLightCue589(cue,cue.duration+deltaDuration)
  if changes.layer then cue.layer=changes.layer end
  if changes.manualLock~=nil then cue.manualLock=changes.manualLock end
  cue.origin="MANUAL";normalizeLightCue(cue)
 end
 if deltaBar~=0 then
  table.sort(p.lightshow.cues,function(a,b)if a.bar==b.bar then return a.id<b.id end;return a.bar<b.bar end)
 end
 markCustomLightshow(p);return #chosen
end
-- Pass956: authorable world-fixed fixture rig. Coordinates use map-local game
-- units; WORLD_FIXED means an event is anchored at its birth map position,
-- never to the player/camera. mapId=AUTO binds to the actual birth map.
-- Geometry previews are planar diagnostics, NOT game framebuffer/raycasts.
M.LIGHT_FIXTURE_ROLES={laser_projector=true,moving_spot=true,wash=true,searchlight=true,strobe=true,accent=true,uplight=true}
function M._fixtureFinite(v,lo,hi)
 local n=tonumber(v)
 return n and n==n and n~=math.huge and n~=-math.huge and n>=lo and n<=hi and n or nil
end
function M._normalizeFixtureInput(f,id)
 if type(f)~="table"then return nil,"Fixture settings required"end
 local name=tostring(f.name or"NEW FIXTURE")
 if #name==0 or #name>48 then return nil,"Fixture name must be 1-48 characters"end
 local role=tostring(f.role or"laser_projector")
 if not M.LIGHT_FIXTURE_ROLES[role]then return nil,"Unknown fixture role"end
 if f.anchorMode~=nil and f.anchorMode~="WORLD_FIXED"then return nil,"Camera/player fixtures are prohibited"end
 local map=tostring(f.mapId or"AUTO")
 if #map==0 or #map>96 or not map:match("^[%w_%-]+$")then return nil,"Invalid fixture map ID"end
 local q={id=id,name=name,role=role,mapId=map,anchorMode="WORLD_FIXED",enabled=f.enabled~=false}
 local defaults={x=8,y=5,z=8,targetX=12,targetY=0,targetZ=12,beamAngle=12,range=64}
 for _,k in ipairs{"x","y","z","targetX","targetY","targetZ","beamAngle","range"}do
  local limit=(k=="beamAngle")and 80 or(k=="range"and 512 or 8192)
  local minimum=(k=="beamAngle"or k=="range")and 1 or -limit
  local n=M._fixtureFinite(f[k]~=nil and f[k]or defaults[k],minimum,limit)
  if not n then return nil,"Fixture "..k.." outside limits"end
  q[k]=n
 end
 return q
end
function M._fixtureList(p)
 if not p or type(p)~="table"then return nil end
 p.lightshow=normalizeLightshow(p.lightshow)
 return p.lightshow.fixtures
end
function M.lightFixtureById(p,id)
 for i,f in ipairs(p and p.lightshow and p.lightshow.fixtures or{})do if f.id==id then return f,i end end
 return nil
end
function M.addLightFixture(p,values)
 local list=M._fixtureList(p);if not list then return nil,"Project missing"end
 if #list>=64 then return nil,"64-fixture authoring limit"end
 local id=newId("lfix");while M.lightFixtureById(p,id)do id=newId("lfix")end
 local f,e=M._normalizeFixtureInput(values or{},id);if not f then return nil,e end
 snapshot(p,"Add World Fixture");list[#list+1]=f;markCustomLightshow(p);return f
end
function M.editLightFixture(p,id,changes)
 local prev=M.lightFixtureById(p,id);if not prev then return nil,"Fixture not found"end
 if type(changes)~="table"then return nil,"Invalid fixture changes"end
 local accepted={name=true,role=true,mapId=true,enabled=true,x=true,y=true,z=true,targetX=true,targetY=true,targetZ=true,beamAngle=true,range=true}
 for key in pairs(changes)do if not accepted[key]then return nil,"Unknown fixture parameter"end end
 local next=deepcopy(prev);for k,v in pairs(changes)do next[k]=v end
 local normalized,e=M._normalizeFixtureInput(next,id);if not normalized then return nil,e end
 if next.enabled~=nil and type(next.enabled)~="boolean"then return nil,"Enabled must be boolean"end
 snapshot(p,"Edit World Fixture")
 for k,v in pairs(normalized)do prev[k]=v end
 markCustomLightshow(p);return prev
end
-- Re-site the selected map's group as one edit, preserving its physical
-- layout and all cue links. A fixture on a different map keeps its own site.
function M.placeLightRig(p,selectedId,mapId,centerX,centerZ)
 local selected=M.lightFixtureById(p,selectedId)
 if not selected then return nil,'Select a fixture first' end
 if type(mapId)~='string' or mapId=='AUTO' or mapId=='' or #mapId>96 or not mapId:match('^[%w_%-]+$') then return nil,'Active map unavailable' end
 if not (M._fixtureFinite(centerX,-8192,8192) and M._fixtureFinite(centerZ,-8192,8192)) then return nil,'Invalid rig center' end
 local from=selected.mapId or 'AUTO'
 if from~='AUTO' and from~=mapId then return nil,'Select this map or an AUTO rig' end
 local group={};local x,z=0,0
 for _,f in ipairs(p.lightshow.fixtures) do
  if (f.mapId or 'AUTO')==from then
   if not (M._fixtureFinite(f.x,-8192,8192) and M._fixtureFinite(f.z,-8192,8192)
     and M._fixtureFinite(f.targetX,-8192,8192) and M._fixtureFinite(f.targetZ,-8192,8192)) then return nil,'Invalid fixture coordinates' end
   group[#group+1]=f;x=x+f.x;z=z+f.z
  end
 end
 local dx,dz=centerX-x/#group,centerZ-z/#group
 if from==mapId and math.abs(dx)<.000001 and math.abs(dz)<.000001 then return nil,'Rig is already here' end
 for _,f in ipairs(group) do
  if not (M._fixtureFinite(f.x+dx,-8192,8192) and M._fixtureFinite(f.z+dz,-8192,8192)
    and M._fixtureFinite(f.targetX+dx,-8192,8192) and M._fixtureFinite(f.targetZ+dz,-8192,8192)) then return nil,'Placement exceeds world bounds' end
 end
 snapshot(p,'Place World Fixture Rig')
 for _,f in ipairs(group) do
  f.x,f.z,f.targetX,f.targetZ,f.mapId=f.x+dx,f.z+dz,f.targetX+dx,f.targetZ+dz,mapId
 end
 markCustomLightshow(p);return #group
end
function M.deleteLightFixture(p,id)
 local f,i=M.lightFixtureById(p,id);if not f then return nil,"Fixture not found"end
 snapshot(p,"Delete World Fixture")
 table.remove(p.lightshow.fixtures,i)
 for _,group in ipairs(p.lightshow.fixtureGroups or {})do
  for j=#group.members,1,-1 do if group.members[j]==id then table.remove(group.members,j)end end
 end
 for _,c in ipairs(p.lightshow.cues or {})do if c.fixtureOverrides then c.fixtureOverrides[id]=nil end end
 for _,cue in ipairs(p.lightshow.cues or{})do if cue.fixtureId==id then
  cue.fixtureId=nil;cue.orphanedFixtureId=id;cue.muted=true;cue.manualLock=true;cue.origin='MANUAL'
 end end
 markCustomLightshow(p);return true
end
function M.assignLightCueFixture(p,cueId,fixtureId)
 local c=M.lightCueById(p,cueId);if not c then return nil,"Cue not found"end
 if fixtureId~=nil and not M.lightFixtureById(p,fixtureId)then return nil,"Fixture not found"end
 if c.fixtureId==fixtureId and not c.fixtureGroupId then return c end
 snapshot(p,"Patch Cue to Fixture");c.fixtureId=fixtureId;c.fixtureGroupId=nil;c.fixtureOverrides=nil;c.orphanedFixtureId=nil
 -- Explicitly unmute in the inspector only after a valid physical patch.
 if fixtureId==nil then c.muted=true end
 c.manualLock=true;c.origin="MANUAL";markCustomLightshow(p);return c
end
function M.lightFixtureGeometry(f)
 if not f then return nil end
 local dx,dy,dz=f.targetX-f.x,f.targetY-f.y,f.targetZ-f.z
 local length=math.sqrt(dx*dx+dy*dy+dz*dz)
 if length<.00001 then return {valid=false,issue="Fixture aim has zero length",floorHit=false}end
 local nx,ny,nz=dx/length,dy/length,dz/length
 -- Ground-plane witness is deliberately NOT actual map geometry collision.
 local ray=ny<-.00001 and(-f.y/ny)or nil
 local floorHit=ray and ray>=0 and ray<=f.range or false
 return {valid=true,origin={x=f.x,y=f.y,z=f.z},target={x=f.targetX,y=f.targetY,z=f.targetZ},
  direction={x=nx,y=ny,z=nz},range=f.range,beamAngle=f.beamAngle,
  floorHit=floorHit==true,hit=floorHit and{x=f.x+nx*ray,y=0,z=f.z+nz*ray}or nil,
  spotRadius=floorHit and ray*math.tan(f.beamAngle*math.pi/360)or nil,
  length=length,exactScenePreview=false,groundCollisionVerified=false}
end
function M.lightFixtureRehearsal(p,seconds)
 seconds=math.max(0,tonumber(seconds)or 0)
 local active=M.lightCueAt(p,seconds);local byFixture={}
 for _,c in ipairs(active)do if c.fixtureId then
  local t=math.max(0,seconds-(tonumber(c.startTime)or 0));local d=M.LightAuthor.span(c)
  local fadeIn=tonumber(c.fadeIn)or 0;local fadeOut=tonumber(c.fadeOut)or 0
  local rise=fadeIn>0 and math.min(1,t/fadeIn)or 1;local fall=fadeOut>0 and math.min(1,(d-t)/fadeOut)or 1
  local strength=clamp((c.effectiveAmount or c.amount or 0)*math.max(0,math.min(rise,fall)),0,1)
  local old=byFixture[c.fixtureId];if not old or old.amount<strength then byFixture[c.fixtureId]={cueId=c.id,amount=strength,type=c.type,locked=c.manualLock}end
 end end
 local out={fixtures={},activeCues=#active,unassignedCues=0,seconds=seconds,exactScenePreview=false,rendererVerified=false}
 for _,c in ipairs(active)do if not c.fixtureId then out.unassignedCues=out.unassignedCues+1 end end
 for _,f in ipairs(p and p.lightshow and p.lightshow.fixtures or{})do
  local q=M.lightFixtureGeometry(f);out.fixtures[#out.fixtures+1]={fixture=f,geometry=q,playing=f.enabled and byFixture[f.id]or nil}
 end
 return out
end

function M.isRapidFlashCue(c)
 local kind=tostring(c.type or ""):lower()
 return kind=="strobe" or kind=="cloud_flash"or kind=="drop_flash"or kind=="drop_hit"
end
-- Authoring diagnostics, NOT a claim to measure physical shutter count,
-- fixture participation or photosensitive safety. Native renderer proof remains mandatory.
function M.lightshowAuthoringAudit(p,fromBar,toBar)
 local cues=p and p.lightshow and p.lightshow.cues or{}
 fromBar=math.max(0,tonumber(fromBar)or 0);toBar=math.max(fromBar+.001,tonumber(toBar)or fromBar+16)
 local report={cues=0,locked=0,flashCues=0,laserCues=0,overlaps=0,issues={},firstBar=fromBar,lastBar=toBar,grade="EDITOR ONLY",hardwareSafetyCertified=false}
 local shown={}
 for _,c in ipairs(cues)do
  local start=tonumber(c.bar)or 0;local finish=M.barAtSeconds(p,M.secondsAtBar(p,start)+math.max(.02,tonumber(c.duration)or .25))
  if finish>=fromBar and start<=toBar then
   report.cues=report.cues+1;shown[#shown+1]={cue=c,start=start,finish=finish}
   if c.manualLock then report.locked=report.locked+1 end
   if M.isRapidFlashCue(c)then report.flashCues=report.flashCues+1 end
   if tostring(c.type):find("laser",1,true)then report.laserCues=report.laserCues+1 end
   if c.anchorMode~="WORLD_FIXED"then report.issues[#report.issues+1]={id=c.id,kind="ANCHOR",message="Cue is not world-fixed"}end
   if c.fixtureId then
    local fixture=M.lightFixtureById(p,c.fixtureId)
    if not fixture then report.issues[#report.issues+1]={id=c.id,kind="FIXTURE",message="Cue refers to missing fixture"}
    elseif not fixture.enabled then report.issues[#report.issues+1]={id=c.id,kind="MUTED_FIXTURE",message="Cue targets disabled fixture"}
    else
     local typ=tostring(c.type or ""):lower()
     local optical=typ:find("laser",1,true) or typ:find("beam",1,true) or typ:find("searchlight",1,true) or typ:find("spotlight",1,true)
     -- Pass957 laser-ribbon renderer accepts only genuine laser projectors.
     -- Moving spots/searchlights retain authored data but need dedicated cone
     -- shader before their optical previews can be considered faithful.
     local physical=fixture.role=="laser_projector"
     if optical and not physical then
      report.issues[#report.issues+1]={id=c.id,kind="RIG_ROLE",message="3D laser preview needs a laser projector; moving spot/searchlight preview still requires separate cone optics"}
     elseif optical then
      local g=M.lightFixtureGeometry(fixture)
      if not(g and g.floorHit) then
       report.issues[#report.issues+1]={id=c.id,kind="AIM",message="Source floor plane misses; native first-surface laser will be dark without real geometry contact"}
      end
     end
    end
   end
   if (tonumber(c.duration)or 0)>10 then report.issues[#report.issues+1]={id=c.id,kind="LENGTH",message="Cue exceeds ten-second choreography target"}end
   if M.isRapidFlashCue(c)and (tonumber(c.duration)or 0)>2 then report.issues[#report.issues+1]={id=c.id,kind="FLASH",message="Long rapid-flash cue: check runtime cap"}end
  end
 end
 for i=1,#shown do
  local a=shown[i]
  for j=i+1,#shown do
   local b=shown[j]
   if a.start<b.finish and b.start<a.finish and a.cue.layer==b.cue.layer and a.cue.fixtureRole==b.cue.fixtureRole then
    report.overlaps=report.overlaps+1
    if (M.isRapidFlashCue(a.cue)and M.isRapidFlashCue(b.cue))then report.issues[#report.issues+1]={id=a.cue.id,kind="FLASH_OVERLAP",message="Overlapping rapid flashes on same fixture/layer"}
    elseif a.cue.manualLock and b.cue.manualLock then report.issues[#report.issues+1]={id=a.cue.id,kind="LOCKED_OVERLAP",message="Protected cues compete for same fixture/layer"}end
   end
  end
 end
 report.issueCount=#report.issues
 report.limitations="Authoring warnings only; not fixture-head participation, full strobe safety, actual 3D beams or rendered camera proof"
 return report
end
function M.lightshowScore(p,startBar,spanBars,bins)
 startBar=math.max(0,tonumber(startBar)or 0);spanBars=clamp(tonumber(spanBars)or 16,1,256);bins=math.floor(clamp(tonumber(bins)or 32,4,128))
 local data={startBar=startBar,spanBars=spanBars,bins={},exactScenePreview=false,source="Actual saved cues and song tempo map"}
 for i=1,bins do
  local bar=startBar+(i-.5)/bins*spanBars;local t=M.secondsAtBar(p,bar);local active=M.lightCueAt(p,t)
  local q={bar=bar,seconds=t,count=#active,laser=0,fog=0,flash=0,locked=0,energy=nil}
  for _,c in ipairs(active)do
   local typ=tostring(c.type or ""):lower();local a=clamp(tonumber(c.amount)or 0,0,1)
   if typ:find("laser",1,true)or typ:find("beam",1,true)then q.laser=math.max(q.laser,a)end
   if typ:find("fog",1,true)then q.fog=math.max(q.fog,a)end
   if M.isRapidFlashCue(c)then q.flash=q.flash+1 end
   if c.manualLock then q.locked=q.locked+1 end
  end
  local analysis=p.analysis;local rows=analysis and analysis.rows
  if type(rows)=="table"and#rows>0 and(tonumber(analysis.rate)or 0)>0 then
   local ri=math.max(1,math.min(#rows,math.floor(t*analysis.rate)+1));local row=rows[ri]
   if type(row)=="table"then q.energy=clamp(tonumber(row[13])or 0,0,1)end
  end
  data.bins[#data.bins+1]=q
 end
 return data
end

function M.capturePerformance(p,events,replace)
 if type(events)~="table" or #events==0 then return 0 end;snapshot(p,"Capture Performance");local ev=deepcopy(events);table.sort(ev,function(a,b)return (a.bar or 0)<(b.bar or 0) end);if replace then p.arrangement={} end;local wrote=0
 for i,e in ipairs(ev)do if e.kind=="scene" and e.sceneId then local sc=nil;for _,x in ipairs(p.scenes or {})do if x.id==e.sceneId then sc=x break end end;if sc then local nxt=ev[i+1] and ev[i+1].bar or nil;local bars=nxt and math.max(.25,nxt-(e.bar or 0)) or (sc.bars or 4);p.arrangement[#p.arrangement+1]={id=newId("arr"),sceneId=e.sceneId,startBar=math.max(0,e.bar or 0),bars=bars};wrote=wrote+1 end elseif e.kind=="cue" and e.cueType then p.lightshow.cues[#p.lightshow.cues+1]=normalizeLightCue({id=newId("cue"),bar=math.max(0,e.bar or 0),type=e.cueType,amount=clamp(e.amount or .8,0,1),duration=math.max(.02,e.duration or .5)});wrote=wrote+1 end end
 if wrote>0 then p.lightshow.autoGenerated=false;p.lightshow.customized=true end;table.sort(p.arrangement,function(a,b)return a.startBar<b.startBar end);table.sort(p.lightshow.cues,function(a,b)return a.bar<b.bar end);return wrote
end
M.LightAuthor.install(M,snapshot,markCustomLightshow,newId)
function M.lightCueAt(p,t)
 local out={};for _,logical in ipairs((p.lightshow and p.lightshow.cues) or {}) do if not logical.muted and not logical.orphanedFixtureId then local st=M.secondsAtBar(p,logical.bar);if t>=st and t<=st+(logical.duration or .25) then local members=M.LightAuthor.expand(p.lightshow,logical);for i=1,members and #members or 1 do local c=members and members[i] or logical;local a,b,palette=M.LightAuthor.colors(p.lightshow,c);local span=M.LightAuthor.span(c);out[#out+1]={id=c.id,cueId=c._sourceId or c.id,bar=c.bar,type=c.type,lane=c.lane,fixtureRole=c.fixtureRole,fixtureId=c.fixtureId,anchorMode=c.anchorMode,priority=c.priority,startTime=st,startBeat=M.quarterBeatsBetweenBars(p,0,c.bar),duration=c.duration,durationSeconds=c.duration,amount=c.amount or .75,phase=clamp((t-st)/span,0,1),curveSourceSeconds=c.curveSourceSeconds,intensityKeys=c.intensityKeys,effectiveAmount=M.lightCueIntensityAt(c,(t-st)/span),palette=palette,colorA=a,colorB=b,fadeIn=c.fadeIn,fadeOut=c.fadeOut,beatSync=c.beatSync==true,frequency=c.frequency,movementPattern=c.movementPattern,movementSpeed=c.movementSpeed,spread=c.spread,layer=c.layer,manualLock=c.manualLock==true,origin=c.origin} end end end end;return out
end

-- Minimal WAV parser for bundled PCM assets used by offline render/freeze.
local function u16(s,i) local a,b=s:byte(i,i+1);return (a or 0)+(b or 0)*256 end
local function u32(s,i) local a,b,c,d=s:byte(i,i+3);return (a or 0)+(b or 0)*256+(c or 0)*65536+(d or 0)*16777216 end
local function assetBytes(rel)
 local path="assets/sounds/music_maker/"..tostring(rel or "");if mod and type(mod.read)=="function" then local ok,v=pcall(function() return mod:read(path) end);if ok and type(v)=="string" then return v end end;return nil
end
local function sourceBytes(rel)
 rel=tostring(rel or "")
 local key=rel:match("^mod_cache/rave_fx/(.+)$");if key then if key:match("^music_maker/user_samples/")then if not validUserSamplePath(rel) then return nil end;return userSampleReadAll(key)end;return cacheRead(key) end
 if rel:match("^music_maker/") and love and love.filesystem and type(love.filesystem.read)=="function" then local ok,v=pcall(love.filesystem.read,rel);if ok and type(v)=="string" then return v end end
 return assetBytes(rel)
end
local function audioClipTrack(p,id)
 if id then for _,tr in ipairs(p.tracks or{})do if tr.id==id then return tr end end end
 for _,tr in ipairs(p.tracks or{})do if tr.audioClipTrack==true then return tr end end
end
function M.ensureAudioClipTrack(p)
 local tr=audioClipTrack(p);if tr then return tr,false end
 tr=defaultTrack("AUDIO CLIPS","sample","Audio Clips");tr.audioClipTrack=true;tr.volume=.9;tr.bus="MASTER";tr.patterns={};p.tracks[#p.tracks+1]=tr;return tr,true
end
local function takePatternState(pat)
 return {steps=math.max(1,math.min(256,math.floor(tonumber(pat and pat.steps)or 16))),lanes=deepcopy(pat and pat.lanes or{}),notes=deepcopy(pat and pat.notes or{})}
end
local function takeTarget(p,trackId,patId)return patternById(trackById(p,trackId),patId)end
function M.takeRecordMode(p,kind,set)
 kind=tostring(kind or'PADS'):upper()
 if kind~='PADS' and kind~='SYNTH' then return nil end
 local current=p.takeSettings and p.takeSettings[kind] or 'OVERDUB'
 if set==nil then return current end
 local mode=tostring(set):upper()
 if mode~='OVERDUB' and mode~='NEW TAKE' then return nil end
 if current~=mode then
  snapshot(p,'Take Record Mode')
  p.takeSettings=p.takeSettings or{PADS='OVERDUB',SYNTH='OVERDUB'}
  p.takeSettings[kind]=mode;p.dirty=true
 end
 return mode
end
function M.listTakes(p,kind,trackId,patId)
 local out={};kind=kind and tostring(kind):upper()or nil
 for _,q in ipairs(p and p.takes or{})do if(not kind or q.kind==kind)and(not trackId or q.trackId==trackId)and(not patId or q.patternId==patId)then out[#out+1]=q end end
 return out
end
-- A fresh recording needs both its safety copy and its finished take. The
-- reservation is transient so arming and stopping without input cannot edit a song.
do
local newTakeReservations=setmetatable({},{__mode="k"})
function M.freeTakeSlots(p,owner)
 local free=M.TAKE_LIMIT-#(p.takes or{})
 for ticket in pairs(newTakeReservations[p] or{}) do
  if ticket~=owner then
   local baselinePresent=false
   if ticket.baselineId then
    for _,take in ipairs(p.takes or{}) do
     if take.id==ticket.baselineId then baselinePresent=true;break end
    end
   end
   free=free-(baselinePresent and 1 or 2)
  end
 end
 return free
end
function M.reserveNewTake(p)
 if M.freeTakeSlots(p)<2 then return nil,"NEW TAKE NEEDS 2 FREE TAKE SLOTS" end
 local tickets=newTakeReservations[p] or setmetatable({},{__mode="k"})
 newTakeReservations[p]=tickets
 local ticket={}
 tickets[ticket]=true
 return ticket
end
function M.releaseNewTake(p,ticket)
 if ticket and newTakeReservations[p] then newTakeReservations[p][ticket]=nil end
end
function M.deleteTake(p,id)
 for ticket in pairs(newTakeReservations[p] or{}) do
  if ticket.baselineId==id then return nil,"Stop recording before deleting its safety take" end
 end
 for i,q in ipairs(p and p.takes or{})do if q.id==id then snapshot(p,"Delete Take");table.remove(p.takes,i);for _,cr in ipairs(p.compRecipes or{})do for ri=#(cr.ranges or{}),1,-1 do if cr.ranges[ri].takeId==id then table.remove(cr.ranges,ri)end end end;p.dirty=true;return true end end;return nil,"Take not found"
end
end
function M.captureTake(p,trackId,patId,kind,name,opts,ticket)
 if not p then return nil,"Project unavailable"end;kind=tostring(kind or"PADS"):upper();if kind~="PADS"and kind~="SYNTH"then return nil,"Invalid take kind"end;local pat=takeTarget(p,trackId,patId);if not pat then return nil,"Take pattern unavailable"end
 p.takes=p.takes or{};if M.freeTakeSlots(p,ticket)<1 then return nil,"No free take slot (16 total)"end;snapshot(p,"Save "..kind.." Take");local count=#M.listTakes(p,kind,trackId,patId)+1;local label=tostring(name or(kind.." TAKE "..count)):gsub("[%c]"," "):sub(1,64);if label==""then label=kind.." TAKE "..count end
 local q={id=newId("take"),name=label,kind=kind,trackId=trackId,patternId=patId,created=now(),state=takePatternState(pat),meta=deepcopy(opts or{})};p.takes[#p.takes+1]=q;p.dirty=true;return q
end
function M.applyTake(p,id)
 local q=nil;for _,v in ipairs(p and p.takes or{})do if v.id==id then q=v break end end;if not q then return nil,"Take not found"end;local pat=takeTarget(p,q.trackId,q.patternId);if not pat then return nil,"Take target is missing"end;snapshot(p,"Apply Take");pat.steps=math.max(1,math.min(256,math.floor(tonumber(q.state.steps)or 16)));pat.lanes=deepcopy(q.state.lanes or{});pat.notes=deepcopy(q.state.notes or{});p.dirty=true;return pat
end
local function findTake(p,id)for _,q in ipairs(p and p.takes or{})do if q.id==id then return q end end end
local function compTakeRangeRaw(p,q,fromBeat,toBeat)
 local pat=takeTarget(p,q.trackId,q.patternId)
 if not pat then return nil,"Take target is missing" end
 fromBeat=math.max(0,tonumber(fromBeat)or 0)
 toBeat=math.max(fromBeat+.0625,tonumber(toBeat)or(fromBeat+1))
 local fromStep=math.floor(fromBeat*4)+1
 local toStep=math.max(fromStep,math.ceil(toBeat*4))
 local sourceLanes=q.state.lanes or{}
 local byId,byName,matched={},{},{}
 pat.lanes=pat.lanes or{}
 -- Use the original lane identity first. For older takes, a unique name on
 -- both sides can reconnect a lane whose ID changed when the song was saved.
 for _,lane in ipairs(pat.lanes) do
  if lane.id then byId[lane.id]=lane end
  if lane.name then
   if byName[lane.name]==nil then byName[lane.name]=lane else byName[lane.name]=false end
  end
 end
 local sourceNames={}
 for _,source in ipairs(sourceLanes) do
  if source.name then sourceNames[source.name]=(sourceNames[source.name] or 0)+1 end
  if byId[source.id] then matched[byId[source.id]]=true end
 end
 for _,source in ipairs(sourceLanes) do
  local lane=byId[source.id]
  if not lane and sourceNames[source.name]==1 then
   local older=byName[source.name]
   if older and not matched[older] then lane=older end
  end
  if lane then
   lane.steps=lane.steps or{}
   for step=fromStep,toStep do
    lane.steps[step]=source.steps and deepcopy(source.steps[step]) or nil
   end
  else
   -- A pad first recorded in this take may be missing from the active pattern.
   -- Bring its instrument and selected hits across, leaving other beats silent.
   local selected={}
   local audible=false
   for step=fromStep,toStep do
    local hit=source.steps and source.steps[step]
    if hit then selected[step]=deepcopy(hit);audible=audible or hit.on end
   end
   if audible then
    lane=deepcopy(source)
    lane.steps=selected
    pat.lanes[#pat.lanes+1]=lane
   end
  end
 end
 local kept={};for _,n in ipairs(pat.notes or{})do local st=tonumber(n.start)or 0;if st<fromBeat or st>=toBeat then kept[#kept+1]=n end end;for _,n in ipairs(q.state.notes or{})do local st=tonumber(n.start)or 0;if st>=fromBeat and st<toBeat then local c=deepcopy(n);c.id=newId("note");kept[#kept+1]=c end end;table.sort(kept,function(a,b)return(a.start or 0)<(b.start or 0)end);pat.notes=kept;return pat
end
function M.compTakeRange(p,id,fromBeat,toBeat)
 local q=findTake(p,id);if not q then return nil,"Take not found"end;snapshot(p,"Comp Take Range");local pat,e=compTakeRangeRaw(p,q,fromBeat,toBeat);if not pat then return nil,e end;p.dirty=true;return pat
end
function M.compTakeRanges(p,ranges)
 if type(ranges)~="table"or#ranges==0 then return nil,"No comp ranges"end;snapshot(p,"Comp Take Lanes");local applied=0;for _,r in ipairs(ranges)do local q=findTake(p,r.takeId or r.id);if q then local pat=compTakeRangeRaw(p,q,r.fromBeat or r.startBeat,r.toBeat or r.endBeat);if pat then applied=applied+1 end end end;if applied==0 then return nil,"No valid comp ranges"end;p.dirty=true;return applied
end
-- Persistent comp recipes keep the take choices editable.  Applying a recipe
-- rebuilds the target from its captured baseline and then lays the chosen take
-- ranges on top, so users can change decisions later instead of destructively
-- baking the first comp.
function M.listCompRecipes(p,trackId,patternId)local out={};for _,r in ipairs(p and p.compRecipes or{})do if(not trackId or r.trackId==trackId)and(not patternId or r.patternId==patternId)then out[#out+1]=r end end;return out end
function M.createCompRecipe(p,trackId,patternId,name)
 local pat=takeTarget(p,trackId,patternId);if not pat then return nil,"Comp target unavailable"end;snapshot(p,"Create Comp Recipe");p.compRecipes=p.compRecipes or{};local n=#M.listCompRecipes(p,trackId,patternId)+1;local r={id=newId("comp"),name=tostring(name or("COMP "..n)):sub(1,64),trackId=trackId,patternId=patternId,baseline=takePatternState(pat),ranges={}};p.compRecipes[#p.compRecipes+1]=r;p.dirty=true;return r
end
local function findCompRecipe(p,id)for i,r in ipairs(p and p.compRecipes or{})do if r.id==id then return r,i end end end
function M.addCompRecipeRange(p,recipeId,takeId,fromBeat,toBeat)
 local r=findCompRecipe(p,recipeId);local q=findTake(p,takeId);if not(r and q)then return nil,"Comp recipe or take missing"end;if q.trackId~=r.trackId or q.patternId~=r.patternId then return nil,"Take belongs to another target"end;fromBeat=math.max(0,tonumber(fromBeat)or 0);toBeat=math.max(fromBeat+.0625,tonumber(toBeat)or(fromBeat+1));snapshot(p,"Add Comp Range");r.ranges[#r.ranges+1]={takeId=takeId,fromBeat=fromBeat,toBeat=toBeat};table.sort(r.ranges,function(a,b)return a.fromBeat<b.fromBeat end);p.dirty=true;return r
end
function M.deleteCompRecipeRange(p,recipeId,index)local r=findCompRecipe(p,recipeId);index=math.floor(tonumber(index)or 0);if not r or index<1 or index>#r.ranges then return nil,"Comp range missing"end;snapshot(p,"Delete Comp Range");table.remove(r.ranges,index);p.dirty=true;return r end
function M.applyCompRecipe(p,recipeId)
 local r=findCompRecipe(p,recipeId);if not r then return nil,"Comp recipe not found"end;local pat=takeTarget(p,r.trackId,r.patternId);if not pat then return nil,"Comp target unavailable"end;snapshot(p,"Apply Comp Recipe");pat.steps=math.max(1,math.min(256,math.floor(tonumber(r.baseline.steps)or 16)));pat.lanes=deepcopy(r.baseline.lanes or{});pat.notes=deepcopy(r.baseline.notes or{});local applied=0;for _,rr in ipairs(r.ranges or{})do local q=findTake(p,rr.takeId);if q then local ok=compTakeRangeRaw(p,q,rr.fromBeat,rr.toBeat);if ok then applied=applied+1 end end end;p.dirty=true;return pat,applied
end
function M.deleteCompRecipe(p,id)local _,idx=findCompRecipe(p,id);if not idx then return nil,"Comp recipe not found"end;snapshot(p,"Delete Comp Recipe");table.remove(p.compRecipes,idx);p.dirty=true;return true end
function M.renameTake(p,id,name)
 name=tostring(name or""):gsub("[%c]"," "):sub(1,64);if name==""then return nil,"Take name is empty"end;for _,q in ipairs(p and p.takes or{})do if q.id==id then snapshot(p,"Rename Take");q.name=name;p.dirty=true;return q end end;return nil,"Take not found"
end
function M.duplicateTake(p,id)
 p.takes=p.takes or{};if M.freeTakeSlots(p)<1 then return nil,"No free take slot (16 total)"end;for _,q in ipairs(p.takes)do if q.id==id then snapshot(p,"Duplicate Take");local v=deepcopy(q);v.id=newId("take");v.name=(q.name.." COPY"):sub(1,64);v.created=now();p.takes[#p.takes+1]=v;p.dirty=true;return v end end;return nil,"Take not found"
end
function M.startFreshTake(p,trackId,patId,kind,ticket)
 kind=tostring(kind or"PADS"):upper();local pat=takeTarget(p,trackId,patId);if not pat then return nil,"Take pattern unavailable"end;p.takes=p.takes or{};if M.freeTakeSlots(p,ticket)<1 then return nil,"No free take slot (16 total)"end
 snapshot(p,"Start New Take");local count=#M.listTakes(p,kind,trackId,patId)+1;local baseline={id=newId("take"),name=("BEFORE TAKE "..count),kind=kind,trackId=trackId,patternId=patId,created=now(),state=takePatternState(pat),meta={baseline=true}};p.takes[#p.takes+1]=baseline
 if ticket then ticket.baselineId=baseline.id end
 if kind=="SYNTH"then pat.notes={}else for _,lane in ipairs(pat.lanes or{})do lane.steps={}end end;p.dirty=true;return baseline
end
function M.audioClip(p,idOrIndex)
 local clips=p and p.audioClips or{};if type(idOrIndex)=="number"then return clips[idOrIndex],idOrIndex end
 for i,c in ipairs(clips)do if c.id==idOrIndex then return c,i end end
end
local function audioClipName(sample)
 return tostring(sample or"AUDIO"):match("([^/]+)%.wav$")or tostring(sample or"AUDIO"):match("([^/]+)$")or"AUDIO CLIP"
end
function M.addAudioClip(p,sample,startBar,bars,trackId)
 if type(sample)~="string"or sample==""or not sourceBytes(sample)then return nil,"Audio source is unavailable"end
 p.audioClips=p.audioClips or{};snapshot(p,"Add Audio Clip");local tr=audioClipTrack(p,trackId);if not tr then tr=M.ensureAudioClipTrack(p)end
 local c={id=newId("audio"),trackId=tr.id,sample=sample,name=audioClipName(sample),startBar=math.max(0,tonumber(startBar)or 0),bars=math.max(.25,tonumber(bars)or 4),gain=.9,pitch=0,tune=0,pitchMode="RESAMPLE",pitchStrength=1,pitchSegments={},start=0,finish=1,normalize=false,reverse=false,loop=false,muted=false,fadeIn=.01,fadeOut=.03,tempoSync=false,sourceBpm=nil,warpEnabled=false,warpMode="AUTO",warpMarkers={}}
 if M.inferLoopBpm then c.sourceBpm=M.inferLoopBpm(sample,M.bpmAtBar(p,c.startBar),p)end
 p.audioClips[#p.audioClips+1]=c;table.sort(p.audioClips,function(a,b)if a.startBar==b.startBar then return a.id<b.id end;return a.startBar<b.startBar end);return c
end
function M.editAudioClip(p,id,values)
 local c=M.audioClip(p,id);if not c then return nil,"Audio clip not found"end;values=values or{};snapshot(p,"Edit Audio Clip")
 if values.startBar~=nil then c.startBar=math.max(0,tonumber(values.startBar)or c.startBar or 0)end
 if values.bars~=nil then c.bars=math.max(.25,tonumber(values.bars)or c.bars or 1)end
 if values.gain~=nil then c.gain=clamp(values.gain,0,1.5)end
 if values.pitch~=nil then c.pitch=clamp(math.floor((tonumber(values.pitch)or 0)+.5),-24,24)end
 if values.tune~=nil then c.tune=clamp(math.floor((tonumber(values.tune)or 0)+.5),-100,100)end
 if values.pitchMode~=nil then local pm=tostring(values.pitchMode):upper();if({RESAMPLE=true,PRESERVE=true,SCALE=true})[pm]then c.pitchMode=pm end end
 if values.pitchStrength~=nil then c.pitchStrength=clamp(tonumber(values.pitchStrength)or c.pitchStrength or 1,0,1)end
 local st=values.start~=nil and clamp(values.start,0,.999)or clamp(c.start or 0,0,.999);local fn=values.finish~=nil and clamp(values.finish,.001,1)or clamp(c.finish or 1,.001,1);if st>=fn then if values.start~=nil then st=math.max(0,fn-.01)else fn=math.min(1,st+.01)end end;c.start,c.finish=st,fn
 if values.fadeIn~=nil then c.fadeIn=clamp(values.fadeIn,0,5)end;if values.fadeOut~=nil then c.fadeOut=clamp(values.fadeOut,0,5)end
 if values.reverse~=nil then c.reverse=values.reverse==true end;if values.loop~=nil then c.loop=values.loop==true end;if values.normalize~=nil then c.normalize=values.normalize==true end
 if values.tempoSync~=nil then c.tempoSync=values.tempoSync==true end
 if values.warpEnabled~=nil then c.warpEnabled=values.warpEnabled==true end
 if values.warpMode~=nil then local m=tostring(values.warpMode):upper();if ({AUTO=true,BEATS=true,TONES=true,TEXTURE=true})[m]then c.warpMode=m end end
 if values.sourceBpm~=nil then c.sourceBpm=clamp(values.sourceBpm,30,300)end
 if values.name~=nil then c.name=tostring(values.name):sub(1,48)end
 table.sort(p.audioClips,function(a,b)if a.startBar==b.startBar then return a.id<b.id end;return a.startBar<b.startBar end);return c
end
function M.slipAudioClip(p,id,delta)
 local c=M.audioClip(p,id);if not c then return nil,"Audio clip not found"end;local span=clamp((c.finish or 1)-(c.start or 0),.001,1);local st=clamp((c.start or 0)+(tonumber(delta)or 0),0,1-span);return M.editAudioClip(p,id,{start=st,finish=st+span})
end
function M.crossfadeAudioClips(p,idA,idB)
 local a=M.audioClip(p,idA);local b=M.audioClip(p,idB);if not(a and b)then return nil,"Audio clip not found"end;if a.trackId~=b.trackId then return nil,"Crossfade requires clips on the same track"end;if (b.startBar or 0)<(a.startBar or 0)then a,b=b,a end;local overlap=(a.startBar or 0)+(a.bars or 0)-(b.startBar or 0);if overlap<=0 then return nil,"Clips do not overlap"end;local t0=M.secondsAtBar(p,b.startBar or 0);local t1=M.secondsAtBar(p,(b.startBar or 0)+overlap);local seconds=clamp(t1-t0,.001,5);snapshot(p,"Crossfade Audio Clips");a.fadeOut=seconds;b.fadeIn=seconds;p.dirty=true;return seconds,a,b
end
function M.crossfadeAudioClipWithNext(p,id)
 local a=M.audioClip(p,id);if not a then return nil,"Audio clip not found"end;local nextClip=nil;for _,c in ipairs(p.audioClips or{})do if c.id~=id and c.trackId==a.trackId and(c.startBar or 0)>=(a.startBar or 0)then if not nextClip or(c.startBar or 0)<(nextClip.startBar or 0)then nextClip=c end end end;if not nextClip then return nil,"No following clip on this track"end;return M.crossfadeAudioClips(p,id,nextClip.id)
end
local function normalizeWarpMarkers(markers)
 local out={};for _,m in ipairs(type(markers)=="table"and markers or{})do local a=clamp(tonumber(m.source)or 0,.001,.999);local b=clamp(tonumber(m.target)or 0,.001,.999);out[#out+1]={source=a,target=b}end;table.sort(out,function(a,b)return a.target<b.target end);local clean={};local ps,pt=0,0;for _,m in ipairs(out)do if m.source>ps+.001 and m.target>pt+.001 and#clean<M.WARP_MAX_MARKERS then clean[#clean+1]=m;ps,pt=m.source,m.target end end;return clean
end
function M.addAudioWarpMarker(p,id,source,target)
 local c=M.audioClip(p,id);if not c then return nil,"Audio clip not found"end;c.warpMarkers=normalizeWarpMarkers(c.warpMarkers);if#c.warpMarkers>=M.WARP_MAX_MARKERS then return nil,"Warp marker limit reached"end;snapshot(p,"Add Warp Marker");c.warpMarkers[#c.warpMarkers+1]={source=clamp(source or .5,.001,.999),target=clamp(target or .5,.001,.999)};c.warpMarkers=normalizeWarpMarkers(c.warpMarkers);c.warpEnabled=true;p.dirty=true;return c.warpMarkers[#c.warpMarkers],#c.warpMarkers
end
function M.editAudioWarpMarker(p,id,index,values)
 local c=M.audioClip(p,id);index=math.floor(tonumber(index)or 0);if not(c and c.warpMarkers and c.warpMarkers[index])then return nil,"Warp marker not found"end;snapshot(p,"Edit Warp Marker");local q=c.warpMarkers[index];values=values or{};if values.source~=nil then q.source=clamp(values.source,.001,.999)end;if values.target~=nil then q.target=clamp(values.target,.001,.999)end;c.warpMarkers=normalizeWarpMarkers(c.warpMarkers);c.warpEnabled=true;p.dirty=true;return c.warpMarkers[math.min(index,#c.warpMarkers)]
end
function M.deleteAudioWarpMarker(p,id,index)
 local c=M.audioClip(p,id);index=math.floor(tonumber(index)or 0);if not(c and c.warpMarkers and c.warpMarkers[index])then return nil,"Warp marker not found"end;snapshot(p,"Delete Warp Marker");table.remove(c.warpMarkers,index);p.dirty=true;return true
end
function M.replaceAudioClipSource(p,id,sample)
 if type(sample)~="string"or sample==""or not sourceBytes(sample)then return nil,"Replacement audio is unavailable"end;local c=M.audioClip(p,id);if not c then return nil,"Audio clip not found"end;snapshot(p,"Replace Audio Clip Source");c.sample=sample;c.name=audioClipName(sample);if M.inferLoopBpm then c.sourceBpm=M.inferLoopBpm(sample,M.bpmAtBar(p,c.startBar or 0),p)end;return c
end
function M.duplicateAudioClip(p,id)
 local c=M.audioClip(p,id);if not c then return nil,"Audio clip not found"end;snapshot(p,"Duplicate Audio Clip");local q=deepcopy(c);q.id=newId("audio");q.startBar=(c.startBar or 0)+(c.bars or 1);p.audioClips[#p.audioClips+1]=q;table.sort(p.audioClips,function(a,b)if a.startBar==b.startBar then return a.id<b.id end;return a.startBar<b.startBar end);return q
end
function M.deleteAudioClip(p,id)
 for i,c in ipairs(p.audioClips or{})do if c.id==id then snapshot(p,"Delete Audio Clip");table.remove(p.audioClips,i);return true end end;return nil,"Audio clip not found"
end
function M.editAudioClipSelection(p,ids,op,amount)
 p.audioClips=p.audioClips or{};op=tostring(op or""):upper();local set={};for _,id in ipairs(ids or{})do if type(id)=="string"and id~=""then set[id]=true end end;local rows={};for _,c in ipairs(p.audioClips)do if set[c.id]then rows[#rows+1]=c end end;if#rows==0 then return nil,"No selected audio clips"end
 if op=="MOVE"then local delta=tonumber(amount)or 0;local minStart=math.huge;for _,c in ipairs(rows)do minStart=math.min(minStart,c.startBar or 0)end;delta=math.max(delta,-minStart);if math.abs(delta)<1e-9 then return rows end;snapshot(p,"Move Selected Audio Clips");for _,c in ipairs(rows)do c.startBar=math.max(0,(c.startBar or 0)+delta)end
 elseif op=="GAIN"then local delta=tonumber(amount)or 0;snapshot(p,"Gain Selected Audio Clips");for _,c in ipairs(rows)do c.gain=clamp((tonumber(c.gain)or.9)+delta,0,1.5)end
 elseif op=="MUTE"then local allMuted=true;for _,c in ipairs(rows)do if not c.muted then allMuted=false break end end;local target=not allMuted;snapshot(p,target and"Mute Selected Audio Clips"or"Unmute Selected Audio Clips");for _,c in ipairs(rows)do c.muted=target end;p.dirty=true;return rows,target
 -- Pass945: batch envelopes, tuning and playback toggles. All selected
 -- clips change in one undoable project transaction; existing relative
 -- differences are preserved for continuous parameters.
 elseif op=="FADE_IN"or op=="FADE_OUT"or op=="PITCH"or op=="TUNE"then
  local d=tonumber(amount);if not d or d~=d or math.abs(d)>100 then return nil,"Invalid batch adjustment"end
  local field=({FADE_IN="fadeIn",FADE_OUT="fadeOut",PITCH="pitch",TUNE="tune"})[op]
  local minimum,maximum=0,5;if op=="PITCH"then minimum,maximum=-24,24 elseif op=="TUNE"then minimum,maximum=-100,100 end
  local changes={};for _,c in ipairs(rows)do
   local default=op=="PITCH"and 0 or op=="TUNE"and 0 or 0
   local v=clamp((tonumber(c[field])or default)+d,minimum,maximum)
   if op=="PITCH"or op=="TUNE"then v=math.floor(v+.5)end
   if v~=(tonumber(c[field])or default)then changes[#changes+1]={clip=c,value=v}end
  end
  if #changes==0 then return rows end
  snapshot(p,"Batch Audio "..op)
  for _,q in ipairs(changes)do q.clip[field]=q.value end
  p.dirty=true;return rows
 elseif op=="NORMALIZE"or op=="REVERSE"or op=="LOOP"or op=="TEMPO_SYNC"then
  local field=({NORMALIZE="normalize",REVERSE="reverse",LOOP="loop",TEMPO_SYNC="tempoSync"})[op]
  local allOn=true;for _,c in ipairs(rows)do if c[field]~=true then allOn=false;break end end
  local nextValue=not allOn;snapshot(p,"Batch Audio "..op)
  for _,c in ipairs(rows)do c[field]=nextValue end
  p.dirty=true;return rows,nextValue
 elseif op=="DUPLICATE"then local lo,hi=math.huge,-math.huge;for _,c in ipairs(rows)do lo=math.min(lo,c.startBar or 0);hi=math.max(hi,(c.startBar or 0)+(c.bars or 0))end;local offset=tonumber(amount);if not offset or offset<=0 then offset=math.max(.25,hi-lo)end;snapshot(p,"Duplicate Selected Audio Clips");local made={};for _,c in ipairs(rows)do local q=deepcopy(c);q.id=newId("audio");q.startBar=(c.startBar or 0)+offset;p.audioClips[#p.audioClips+1]=q;made[#made+1]=q end;table.sort(p.audioClips,function(a,b)if(a.startBar or 0)==(b.startBar or 0)then return tostring(a.id)<tostring(b.id)end;return(a.startBar or 0)<(b.startBar or 0)end);p.dirty=true;return made
 elseif op=="DELETE"then snapshot(p,"Delete Selected Audio Clips");for i=#p.audioClips,1,-1 do if set[p.audioClips[i].id]then table.remove(p.audioClips,i)end end;p.dirty=true;return #rows
 else return nil,"Unsupported audio selection edit"end
 table.sort(p.audioClips,function(a,b)if(a.startBar or 0)==(b.startBar or 0)then return tostring(a.id)<tostring(b.id)end;return(a.startBar or 0)<(b.startBar or 0)end);p.dirty=true;return rows
end
function M.missingAssets(p)
 local out,set={},{};local ref=p.master and p.master.referenceSample;if type(ref)=="string" and ref~="" and not sourceBytes(ref)then set[ref]=true;out[#out+1]=ref end;for _,tr in ipairs(p.tracks or {})do if tr.freezeCache and not sourceBytes(tr.freezeCache) and not set[tr.freezeCache]then set[tr.freezeCache]=true;out[#out+1]=tr.freezeCache end;for _,z in ipairs(tr.multisampler and tr.multisampler.zones or{})do local f=z.sample;if f and f~=""and not sourceBytes(f)and not set[f]then set[f]=true;out[#out+1]=f end end;for _,pat in ipairs(tr.patterns or {})do for _,lane in ipairs(pat.lanes or {})do local f=lane.sample;if f and f~="" and not sourceBytes(f) and not set[f]then set[f]=true;out[#out+1]=f end end end end;for _,clip in ipairs(p.audioClips or{})do local f=clip.sample;if f and f~=""and not sourceBytes(f)and not set[f]then set[f]=true;out[#out+1]=f end end;table.sort(out);return out
end
function M.replaceAsset(p,oldFile,newFile)
 if type(newFile)~="string" or not sourceBytes(newFile) then return false,"Replacement asset is unavailable" end;snapshot(p,"Replace Missing Asset");local n=0;if p.master and p.master.referenceSample==oldFile then p.master.referenceSample=newFile;p.master.referenceAnalysis=nil;n=n+1 end;for _,tr in ipairs(p.tracks or {})do if tr.freezeCache==oldFile then tr.freezeCache=newFile;n=n+1 end;for _,z in ipairs(tr.multisampler and tr.multisampler.zones or{})do if z.sample==oldFile then z.sample=newFile;z.name=(newFile:match("([^/]+)%.wav$")or z.name);n=n+1 end end;for _,pat in ipairs(tr.patterns or {})do for _,lane in ipairs(pat.lanes or {})do if lane.sample==oldFile then lane.sample=newFile;n=n+1 end end end end;for _,clip in ipairs(p.audioClips or{})do if clip.sample==oldFile then clip.sample=newFile;clip.name=audioClipName(newFile);n=n+1 end end;return n>0,n
end
-- Pass293/294: One authoritative RIFF/PCM layout for import, waveform, and
-- renderer. We intentionally do not claim support for RF64, float, extensible,
-- concatenated data chunks, or partial sample frames: accepting those as plain
-- integer PCM could produce silently truncated or channel-swapped playback.
function M._readPcmLayout(size,readAt)
 local head=readAt(1,12)
 if size<44 or not head or #head~=12 or head:sub(1,4)~="RIFF" or head:sub(9,12)~="WAVE" then return nil,"Invalid WAV header" end
 local declared=u32(head,5)
 local limit=declared>0 and declared+8 or size
 if limit<44 or limit>size then return nil,"Truncated WAV container" end
 local pos=13
 local fmt,channels,rate,bits,blockAlign,byteRate,dataSize,dataPos
 while pos<=limit do
  if pos+7>limit then return nil,"Truncated WAV chunk header" end
  local h=readAt(pos,8)
  if not h or #h~=8 then return nil,"Truncated WAV chunk header" end
  local id,n=h:sub(1,4),u32(h,5)
  local at=pos+8
  pos=at+n+(n%2)
  if at+n>limit+1 then return nil,"Truncated WAV chunk" end
  if pos>limit+1 then return nil,"Missing WAV chunk padding" end
  if id=="fmt " then
   if fmt~=nil then return nil,"Duplicate WAV format chunk" end
   if dataPos~=nil then return nil,"WAV format must precede audio data" end
   if n<16 then return nil,"Malformed WAV format chunk" end
   local d=readAt(at,16)
   if not d or #d~=16 then return nil,"Truncated WAV format chunk" end
   fmt,channels,rate=u16(d,1),u16(d,3),u32(d,5)
   byteRate,blockAlign,bits=u32(d,9),u16(d,13),u16(d,15)
  elseif id=="data" then
   if dataPos~=nil then return nil,"Multiple WAV audio data chunks are unsupported" end
   if fmt==nil then return nil,"WAV format must precede audio data" end
   dataSize,dataPos=n,at
  end
 end
 if fmt~=1 then return nil,"Only PCM WAV files are supported" end
 if bits~=16 and bits~=24 then return nil,"Only 16-bit or 24-bit PCM WAV files are supported" end
 if channels~=1 and channels~=2 then return nil,"Only mono or stereo WAV files are supported" end
 if rate<8000 or rate>192000 then return nil,"Unsupported WAV sample rate" end
 if blockAlign~=channels*(bits/8) then return nil,"Invalid WAV PCM block alignment" end
 if byteRate~=rate*blockAlign then return nil,"Invalid WAV PCM byte rate" end
 if not dataSize or dataSize<blockAlign then return nil,"WAV contains no audio frames" end
 if dataSize%blockAlign~=0 then return nil,"Incomplete WAV PCM sample frame" end
 return {channels=channels,rate=rate,bits=bits,frames=dataSize/blockAlign,dataPos=dataPos,dataSize=dataSize,blockAlign=blockAlign}
end
validateWavBytes=function(bytes)
 if type(bytes)~="string" then return nil,"Invalid WAV header" end
 return M._readPcmLayout(#bytes,function(pos,n)return bytes:sub(pos,pos+n-1)end)
end
local function signedPcm(bytes,pos,width)
 if width==3 then
  local a,b,c=bytes:byte(pos,pos+2)
  if c>=128 then c=c-256 end
  return (a+b*256+c*65536)/8388608
 end
 local a,b=bytes:byte(pos,pos+1)
 if b>=128 then b=b-256 end
 return (a+b*256)/32768
end
function M.validateUserWav(bytes) return validateWavBytes(bytes) end
function M.importUserSample(name,bytes,deferBackup)
 local meta,ve=validateWavBytes(bytes);if not meta then return nil,ve or "Only valid WAV files can be imported" end
 if #bytes>32*1024*1024 then return nil,"Sample exceeds 32 MB import limit"end
 local _,indexProblem,initialIndex=readUserSampleIndex();if indexProblem then return nil,indexProblem end
 local title=tostring(name or"USER SAMPLE"):gsub("%.wav$",""):sub(1,64);local safe=slug(title);local key="music_maker/user_samples/"..safe..".wav";local n=2
 while true do
  local existing,storageProblem=readUserSampleStorage(key)
  if storageProblem then return nil,storageProblem end
  if existing==nil then break end
  local old=userSampleReadAll(key)
  if old==bytes then local path="mod_cache/rave_fx/"..key;local indexed,ie=registerUserSample(path,title,#bytes,deferBackup);if not indexed then return nil,"Sample audio retained but library index failed: "..tostring(ie)end;return path,nil,false end
  key="music_maker/user_samples/"..safe.."_"..n..".wav";n=n+1
 end
 local ok,e=userSampleWriteChunked(key,bytes);if not ok then return nil,e end;local path="mod_cache/rave_fx/"..key
 local indexed,ie=registerUserSample(path,title,#bytes,deferBackup)
 if not indexed then
  local current,readProblem=readUserSampleIndexRaw()
  if readProblem or current~=initialIndex then
   -- Another writer may have indexed the audio we just created; deleting it
   -- now could destroy an asset their newer index already references.
   return nil,"Sample import index failed: "..tostring(ie).."; audio retained for recovery at "..path
  end
  local removed,cleanup=userSampleDeleteStored(key)
  if not removed or cleanup then return nil,"Sample import index failed: "..tostring(ie).."; sample cache cleanup incomplete at "..path..": "..tostring(cleanup or"storage failed")end
  return nil,"Sample import index failed: "..tostring(ie)
 end
 M._sampleCache=nil;return path,nil,true
end
-- The Gen1Recomp mod sandbox intentionally removes general love.filesystem
-- directory and file access.  Use the host's scoped mod:list/mod:read surface
-- for files placed under the *installed Poke Rave mod* (never another mod or
-- the playthrough save directory).  Older hosts retain the LÖVE fallback.
local function ownedImportPath(path)
 path=tostring(path or ""):gsub("\\","/")
 if path:sub(1,#M.USER_SAMPLE_IMPORT_DIR+1)~=M.USER_SAMPLE_IMPORT_DIR.."/"then return false end
 local name=path:sub(#M.USER_SAMPLE_IMPORT_DIR+2)
 return #name>4 and #name<200 and not name:find("/",1,true)
  and not name:find("..",1,true) and not name:find("%c")
  and (name:lower():match("%.wav$")~=nil or name:lower():match("%.ogg$")~=nil
       or name:lower():match("%.mp3$")~=nil or name:lower():match("%.flac$")~=nil)
end
function M.importUserSampleFile(path)
 -- Pass303: direct public API calls must obey the same scoped root as folder
 -- imports. Normalize DOS separators first and reject before any host read;
 -- legacy LÖVE/cached fallback must not bypass the owned-folder boundary.
 path=tostring(path or ""):gsub("\\","/")
 if not ownedImportPath(path)then return nil,"Invalid sample import path: only "..M.USER_SAMPLE_IMPORT_DIR.." audio files are allowed"end
 -- Pass937: the host has NO verified compressed-audio import decoder. Do not
 -- silently ignore MP3/OGG/FLAC in the Sound Browser or attempt to treat their
 -- compressed bytes as PCM. Conversion is an explicit desktop-only workflow;
 -- the safe script writes a verified WAV into this same owned import folder.
 if not path:lower():match("%.wav$")then
  return nil,"Compressed audio requires desktop conversion to PCM16 WAV with tools/prepare_pokerave_sample_import.py (--input-dir for a folder); direct in-game decoding is unavailable"
 end
 local bytes=nil
 if mod and type(mod.read)=="function"then
  local ok,v=pcall(mod.read,mod,path);if ok and type(v)=="string"then bytes=v end
 end
 if not bytes and love and love.filesystem and type(love.filesystem.read)=="function"then
  local ok,v=pcall(love.filesystem.read,path);if ok and type(v)=="string"then bytes=v end
 end
 if not bytes then bytes=cacheRead(path)end
 if not bytes then return nil,"Sample file not found under the installed Poke Rave mod"end
 return M.importUserSample(path:match("([^/]+)$")or"USER SAMPLE.wav",bytes)
end
function M.scanUserSampleFolder(dir)
 dir=tostring(dir or M.USER_SAMPLE_IMPORT_DIR)
 -- Do not let callers use the importer to enumerate another scoped directory.
 if dir~=M.USER_SAMPLE_IMPORT_DIR then return {},"Only the Poke Rave sample import folder is supported"end
 local out,items={},nil
 if mod and type(mod.list)=="function"then
  local ok,v=pcall(mod.list,mod,dir)
  if ok and type(v)=="table"then items=v end
 end
 if not items and love and love.filesystem and type(love.filesystem.getDirectoryItems)=="function"then
  if type(love.filesystem.createDirectory)=="function"then pcall(love.filesystem.createDirectory,dir)end
  local ok,v=pcall(love.filesystem.getDirectoryItems,dir)
  if ok and type(v)=="table"then items=v end
 end
 if not items then return out,"Host cannot list the mod sample folder"end
 -- Pass304: host directory results are not guaranteed homogeneous. Build
 -- a canonical allowlisted string-only set BEFORE sorting so malformed entries
 -- cannot crash the Sound Browser or cause duplicate imports.
 local names,seen={},{}
 for _,name in ipairs(items)do
  if type(name)=="string"and ownedImportPath(dir.."/"..name) and not seen[name]then
   seen[name]=true;names[#names+1]=name
  end
 end
 table.sort(names)
 for _,name in ipairs(names)do
  out[#out+1]={path=dir.."/"..name,title=name:gsub("%.[Ww][Aa][Vv]$","")}
 end
 return out
end
function M.importUserSamplesFromFolder(dir)
 local files,e=M.scanUserSampleFolder(dir);if e then return {},{e} end;if not files then return {},{"Sample import folder unavailable"} end;local made,errors={},{};for _,f in ipairs(files)do local path,why=M.importUserSampleFile(f.path);if path then made[#made+1]=path else errors[#errors+1]=f.title..": "..tostring(why)end end;return made,errors
end
function M.deleteUserSample(path,p,force)
 local key=userSampleKey(path);if not key then return false,"Not a user sample"end
 local _,storageProblem=readUserSampleStorage(key)
 if storageProblem then return false,storageProblem end
 if p and not force then for _,q in ipairs(referencedUserSamplePaths(p))do if q==path then return false,"Sample is used by this project"end end end
 local rows,indexProblem,snapshot=readUserSampleIndex()
 if indexProblem then return false,indexProblem end
 -- Pass61: make the library pointer update before removing audio. The old
 -- delete-first order could permanently erase audio when another writer
 -- changed the index before our subsequent write was accepted.
 for i=#rows,1,-1 do if rows[i].path==path then table.remove(rows,i)end end
 local indexed,indexError,ownedIndex=writeUserSampleIndex(rows,snapshot,true)
 M._sampleCache=nil
 if not indexed then return false,"Sample retained; sample list update failed: "..tostring(indexError)end
 local observed,readProblem=readUserSampleIndexRaw()
 if readProblem or observed~=ownedIndex then
  return false,"Sample retained; sample index changed before audio deletion; reopen the sample browser"
 end
 local removed,warning=userSampleDeleteStored(key)
 if removed then M._snapshotVerifiedSampleIndex(ownedIndex);return true,warning end
 -- A failed primary deletion leaves original audio intact. Restore discovery
 -- only if the index still contains our own removal, never foreign updates.
 local latest,latestProblem=readUserSampleIndexRaw()
 if not latestProblem and latest==ownedIndex then
  if snapshot==nil then cacheDelete(M.USER_SAMPLE_INDEX_KEY)
  else cacheWrite(M.USER_SAMPLE_INDEX_KEY,snapshot)end
 end
 local restored,restoreProblem=readUserSampleIndexRaw()
 if not restoreProblem and restored==snapshot then
  M._snapshotVerifiedSampleIndex(snapshot)
  return false,tostring(warning or"Sample could not be deleted").."; sample remains indexed"
 end
 return false,tostring(warning or"Sample could not be deleted").."; sample audio retained, sample index recovery incomplete"
end
-- Pass934: large, imported PCM cannot be expanded into two Lua arrays.
-- Three minutes of stereo 44.1 kHz WAV needs ~31.8 MB as PCM16 but millions
-- of Lua numeric slots once decoded. Keep the *validated, pinned original*
-- PCM bytes, and decode only the requested frame for long sources. This
-- retains exact sample addressing/peak logic, without a copy per stem.
-- Short samples continue through the original fast dense decoder.
M.PCM_DECODE_INLINE_FRAME_LIMIT=262144
local function decodeWav(rel,pinnedBytes,renderCache)
 -- Pass299: a decoded PCM cache belongs to one render, not the lifetime of
 -- the DAW. External asset replacements can otherwise replay yesterday's
 -- decoded samples even though a new render preflight saw different WAV bytes.
 local cache=renderCache
 if not cache then M._sampleCache=M._sampleCache or{};cache=M._sampleCache end
 if cache[rel] then return cache[rel] end
 -- Pass300: use the exact PCM bytes approved during this render's preflight,
 -- even if a host cache/file changes between opening the WAV sink and mixing.
 local s=pinnedBytes or sourceBytes(rel);if type(s)~="string" then return nil end
 -- Do not allocate decoded channel arrays from unchecked WAV header sizes:
 -- an invalid legacy/bundled WAV can otherwise claim billions of frames.
 local meta=validateWavBytes(s);if not meta then return nil end
 local count=meta.frames;local out={rate=meta.rate,channels=meta.channels,count=count,L={},R={}}
 local width,align,origin=meta.bits/8,meta.blockAlign,meta.dataPos
 if count>math.max(0,math.floor(tonumber(M.PCM_DECODE_INLINE_FRAME_LIMIT)or 262144))then
  -- Long sources retain one immutable byte string and decode requested frames.
  local function channel(offset)
   return setmetatable({}, {__index=function(_,i)
    if type(i)~="number" or i<1 or i>count or i%1~=0 then return nil end
    return signedPcm(s,origin+(i-1)*align+offset,width)
   end})
  end
  out.L=channel(0);out.R=meta.channels==2 and channel(width) or out.L
  local peak=0
  for pos=origin,origin+meta.dataSize-1,width do
   peak=math.max(peak,math.abs(signedPcm(s,pos,width)))
  end
  out.peak=peak;out.pcmOnDemand=true
 else
  local pos,peak=origin,0
  for i=1,count do
   local l=signedPcm(s,pos,width)
   local r=meta.channels==2 and signedPcm(s,pos+width,width) or l
   out.L[i],out.R[i]=l,r
   peak=math.max(peak,math.abs(l),math.abs(r))
   pos=pos+align
  end
  out.peak=peak
 end
 cache[rel]=out;return out
end
-- Pass297/298: A DAW overview must retain the extrema from BOTH channels.
-- Averaging L+R cancelled out-of-phase stereo and drew audible drums flat.
-- Read verified integer PCM directly into only 16..512 peak bins; decoding millions
-- of full-rate channel floats just to draw the overview could exhaust Lua RAM.
-- This is separate from the playback decoder, which still caches real samples.
function M.waveform(rel,bins)
 local bytes=sourceBytes(rel)
 if type(bytes)~="string" then return nil,"Sample unavailable"end
 local meta,err=validateWavBytes(bytes)
 if not meta then return nil,err or"Sample unavailable"end
 bins=math.max(16,math.min(512,math.floor(tonumber(bins) or 96)))
 local frames=meta.frames;local width=meta.bits/8;local align=meta.blockAlign;local stereo=meta.channels==2;local origin=meta.dataPos
 local out={};local peak=0
 for b=1,bins do
  local a=math.min(frames,math.floor((b-1)*frames/bins)+1)
  local z=math.min(frames,math.max(a,math.floor(b*frames/bins)))
  local lo,hi=0,0
  for i=a,z do
   local pos=origin+(i-1)*align
   local l=signedPcm(bytes,pos,width)
   lo=math.min(lo,l);hi=math.max(hi,l)
   if stereo then
    local r=signedPcm(bytes,pos+width,width)
    lo=math.min(lo,r);hi=math.max(hi,r)
   end
  end
  peak=math.max(peak,-lo,hi);out[b]={lo,hi}
 end
 return {bins=out,frames=frames,rate=meta.rate,channels=meta.channels,duration=frames/meta.rate,peak=peak}
end

-- PASS87: bounded offline Audio Intelligence. This is a deterministic built-in
-- fallback for monophonic/clear-source material, not a claim of ML stem-quality
-- transcription. It gives every install a useful local path while optional
-- external transcription backends can replace it later without changing the
-- project/Piano/Harmony contracts below.
local AUDIO_INTEL_MAX_SECONDS=20
local function audioMono(sm,i)return ((sm.L[i]or 0)+(sm.R[i]or 0))*.5 end
local function audioFrameRms(sm,a,z,step)local e,n=0,0;for i=a,z,step do local v=audioMono(sm,i);e=e+v*v;n=n+1 end;return n>0 and math.sqrt(e/n)or 0 end
local function audioPitchFrame(sm,a,z,step)
 local rate=sm.rate/math.max(1,step);local samples={};local mean=0;for i=a,z,step do local v=audioMono(sm,i);samples[#samples+1]=v;mean=mean+v end;local n=#samples;if n<64 then return nil,0 end;mean=mean/n;local energy=0;for i=1,n do local v=samples[i]-mean;samples[i]=v;energy=energy+v*v end;if energy/n<1e-6 then return nil,0 end
 local minLag=math.max(2,math.floor(rate/1200));local maxLag=math.min(n-4,math.ceil(rate/65));local bestLag,best=-1,-1;local scores={}
 for lag=minLag,maxLag do local c,e1,e2=0,0,0;for i=1,n-lag do local x,y=samples[i],samples[i+lag];c=c+x*y;e1=e1+x*x;e2=e2+y*y end;local score=(e1>1e-12 and e2>1e-12)and c/math.sqrt(e1*e2)or 0;scores[lag]=score;if score>best then best=score;bestLag=lag end end
 if bestLag<1 or best<.42 then return nil,math.max(0,best)end
 -- Periodic material also peaks at 2x/3x the true period. Prefer the first
 -- strong local peak close to the global maximum so a clean tone does not
 -- jump down an octave merely because a later multiple correlates slightly better.
 local threshold=math.max(.52,best*.90);for lag=minLag+1,maxLag-1 do local q=scores[lag]or-1;if q>=threshold and q>=(scores[lag-1]or-1) and q>=(scores[lag+1]or-1)then bestLag=lag;best=q;break end end
 local hz=rate/bestLag;local midi=69+12*math.log(hz/440)/math.log(2);if midi<24 or midi>108 then return nil,best end;return math.floor(midi+.5),clamp((best-.42)/.48,0,1)
end
local MAJOR_PC={0,2,4,5,7,9,11};local MINOR_PC={0,2,3,5,7,8,10}
local function audioKeyEstimate(hist)
 local best={score=-1,root=0,scale="Major"};for root=0,11 do for _,q in ipairs{{"Major",MAJOR_PC},{"Natural Minor",MINOR_PC}}do local allowed={};for _,iv in ipairs(q[2])do allowed[(root+iv)%12]=true end;local inside,outside=0,0;for pc=0,11 do local v=hist[pc]or 0;if allowed[pc]then inside=inside+v else outside=outside+v end end;local score=inside-outside*.35+(hist[root]or 0)*.38+(hist[(root+7)%12]or 0)*.10;if score>best.score then best={score=score,root=root,scale=q[1]}end end end;local total=0;for pc=0,11 do total=total+(hist[pc]or 0)end;best.confidence=total>1e-9 and clamp(best.score/total,0,1)or 0;best.key=M.KEYS[best.root+1]or"C";return best
end
local function chordFromHist(hist)
 local total=0;for pc=0,11 do total=total+(hist[pc]or 0)end;if total<1e-8 then return nil end;local best={score=-1,root=0,chordType="Major"};for root=0,11 do for typ,shape in pairs{Major={0,4,7},Minor={0,3,7}}do local hit=0;local allowed={};for _,iv in ipairs(shape)do allowed[(root+iv)%12]=true;hit=hit+(hist[(root+iv)%12]or 0)end;local spill=total-hit;local score=hit-spill*.22;if score>best.score then best={score=score,root=root,chordType=typ}end end end;best.confidence=clamp(best.score/math.max(total,1e-9),0,1);best.rootPitch=48+best.root;best.label=(M.KEYS[best.root+1]or"C").." "..best.chordType;return best
end
function M.audioIntelligence(rel,opts)
 opts=opts or{};local sm=decodeWav(rel,nil,{});if not sm then return nil,"Sample unavailable"end;local maxSeconds=clamp(tonumber(opts.maxSeconds)or AUDIO_INTEL_MAX_SECONDS,.25,AUDIO_INTEL_MAX_SECONDS);local frames=math.min(sm.count,math.floor(sm.rate*maxSeconds));if frames<sm.rate*.08 then return nil,"Sample is too short"end
 local frame=math.max(256,math.floor(sm.rate*.055));local hop=math.max(128,math.floor(frame*.5));local step=math.max(1,math.floor(sm.rate/11025));local rows={};local hist={};for pc=0,11 do hist[pc]=0 end;local peakRms=0
 for a=1,frames-frame+1,hop do local z=a+frame-1;local rms=audioFrameRms(sm,a,z,step);peakRms=math.max(peakRms,rms);if rms>.006 then local pitch,conf=audioPitchFrame(sm,a,z,step);if pitch then rows[#rows+1]={time=(a-1)/sm.rate,pitch=pitch,confidence=conf,rms=rms}end end end
 if #rows==0 then return nil,"No stable pitched material detected"end
 -- One analysis window can straddle two notes and report a low common
 -- period. Drop that frame only if its two halves independently identify
 -- the sustained pitches on either side. A real short low note stays intact.
 for i=#rows-2,3,-1 do
  local left,row,right=rows[i-1],rows[i],rows[i+1]
  if right.time-left.time<=2.1*hop/sm.rate and
     row.pitch<=math.min(left.pitch,right.pitch)-7 and
     math.abs(rows[i-2].pitch-left.pitch)<=1 and math.abs(rows[i+2].pitch-right.pitch)<=1 then
   local start=math.floor(row.time*sm.rate+.5)+1
   local middle=start+math.floor(frame/2)
   local early=audioPitchFrame(sm,start,middle-1,step)
   local late=audioPitchFrame(sm,middle,start+frame-1,step)
   if early and late and math.abs(early-left.pitch)<=1 and math.abs(late-right.pitch)<=1 then
    table.remove(rows,i)
   end
  end
 end
 for _,row in ipairs(rows) do
  local pc=row.pitch%12
  hist[pc]=hist[pc]+row.rms*(.35+.65*row.confidence)
 end
 -- Merge adjacent equal/near-equal pitch frames into ordinary note events.
 local notes={};local cur=nil;for _,r in ipairs(rows)do if cur and math.abs(r.pitch-cur.pitch)<=1 and r.time<=cur.last+hop/sm.rate*1.8 then cur.pitch=math.floor((cur.pitch*cur.count+r.pitch)/(cur.count+1)+.5);cur.last=r.time;cur.count=cur.count+1;cur.confidence=math.max(cur.confidence,r.confidence);cur.velocity=math.max(cur.velocity,clamp(r.rms/math.max(.02,peakRms),.12,1))else if cur then cur.duration=math.max(.06,cur.last-cur.start+hop/sm.rate);notes[#notes+1]=cur end;cur={start=r.time,last=r.time,pitch=r.pitch,count=1,confidence=r.confidence,velocity=clamp(r.rms/math.max(.02,peakRms),.12,1)}end end;if cur then cur.duration=math.max(.06,cur.last-cur.start+hop/sm.rate);notes[#notes+1]=cur end
 local key=audioKeyEstimate(hist);local chords={};local p=opts.project;local barHist={};for _,r in ipairs(rows)do local bar=p and math.floor(M.barAtSeconds(p,r.time))or math.floor(r.time/math.max(.25,tonumber(opts.secondsPerBar)or(60/(tonumber(opts.bpm)or 120)*4)));barHist[bar]=barHist[bar]or{};barHist[bar][r.pitch%12]=(barHist[bar][r.pitch%12]or 0)+r.rms*(.4+.6*r.confidence)end;local maxBar=-1;for b in pairs(barHist)do maxBar=math.max(maxBar,b)end;for b=0,maxBar do local c=chordFromHist(barHist[b]or{});if c then c.bar=b;chords[#chords+1]=c end end
 return{version=1,source=rel,duration=frames/sm.rate,truncated=frames<sm.count,notes=notes,key=key.key,scale=key.scale,keyConfidence=key.confidence,chords=chords,pitchClassHistogram=hist,analysisMode="BUILTIN_BOUNDED"}
end
local function quarterBeatsAtBar(p,bar)
 bar=math.max(0,tonumber(bar)or 0);local whole=math.floor(bar);local q=0;for b=0,whole-1 do q=q+M.quarterBeatsPerBar(p,b)end;q=q+(bar-whole)*M.quarterBeatsPerBar(p,whole);return q
end
function M.applyDetectedNotes(p,trackId,patId,analysis)
 local pat=patternById(trackById(p,trackId),patId)
 if not pat then return nil,"Piano pattern unavailable" end
 if not analysis or #(analysis.notes or{})==0 then return nil,"No detected notes" end
 snapshot(p,"Audio To MIDI")
 for _,note in ipairs(analysis.notes) do
  local first=quarterBeatsAtBar(p,M.barAtSeconds(p,note.start))
  local last=quarterBeatsAtBar(p,M.barAtSeconds(p,note.start+note.duration))
  pat.notes[#pat.notes+1]={id=newId("note"),start=first,length=math.max(.0625,last-first),
   pitch=math.max(0,math.min(127,note.pitch)),velocity=clamp(note.velocity or .75,0,1)}
 end
 p.dirty=true
 return #analysis.notes,analysis
end
function M.commitAudioNotes(p,rel,trackId,patId,opts)
 if not patternById(trackById(p,trackId),patId) then return nil,"Piano pattern unavailable" end
 opts=opts or{}
 opts.project=p
 local analysis,why=M.audioIntelligence(rel,opts)
 if not analysis then return nil,why end
 return M.applyDetectedNotes(p,trackId,patId,analysis)
end
function M.commitAudioHarmony(p,rel,opts)
 opts=opts or{};opts.project=p;local a,e=M.audioIntelligence(rel,opts);if not a then return nil,e end;if #(a.chords or{})==0 then return nil,"No stable harmony detected"end;snapshot(p,"Audio To Harmony");local lane={enabled=true,slots={},mood="DETECTED"};for _,c in ipairs(a.chords)do lane.slots[#lane.slots+1]={rootPitch=c.rootPitch,chordType=c.chordType,bars=1,label=c.label}end;p.harmonyLane=normalizeHarmonyLane(p,lane);if opts.adoptKey~=false and a.keyConfidence>=.35 then p.key=a.key;p.scale=a.scale end;p.dirty=true;return lane,a
end
function M.adoptAudioKey(p,rel,opts)
 opts=opts or{};opts.project=p;local a,e=M.audioIntelligence(rel,opts);if not a then return nil,e end;snapshot(p,"Detect Audio Key");p.key=a.key;p.scale=a.scale;p.dirty=true;return a
end
function M.sliceSample(rel,mode,count,manual)
 local sm=decodeWav(rel);if not sm then return nil,"Sample unavailable" end;mode=tostring(mode or "equal"):lower();count=math.max(2,math.min(16,math.floor(tonumber(count) or 8)));local cuts={0}
 if mode=="manual" and type(manual)=="table" then for _,v in ipairs(manual) do local q=clamp(v,0,1);if q>0 and q<1 then cuts[#cuts+1]=q end end
 elseif mode=="transient" then local candidates={};local win=math.max(32,math.floor(sm.rate*.015));local prev=0;for i=1,sm.count,win do local e=0;for j=i,math.min(sm.count,i+win-1) do local v=((sm.L[j] or 0)+(sm.R[j] or 0))*.5;e=e+math.abs(v) end;e=e/win;local rise=e-prev;if rise>.018 and i>sm.rate*.04 then candidates[#candidates+1]={p=(i-1)/sm.count,r=rise} end;prev=e end;table.sort(candidates,function(a,b)return a.r>b.r end);for i=1,math.min(count-1,#candidates) do cuts[#cuts+1]=candidates[i].p end
 else for i=1,count-1 do cuts[#cuts+1]=i/count end end
 cuts[#cuts+1]=1;table.sort(cuts);local out={};for i=1,#cuts-1 do if cuts[i+1]-cuts[i]>.002 then out[#out+1]={start=cuts[i],finish=cuts[i+1],label="SLICE "..i} end end;return out
end

-- Assign sampler slices to the 4x4 performance pad bank without duplicating audio.
-- Each pad lane references the same source WAV with its own non-destructive slice window.
function M.assignSlicesToPads(p,trackId,patId,rel,slices,maxPads)
 local tr=trackById(p,trackId);local pat=patternById(tr,patId)
 if not tr or not pat or type(rel)~="string" or not decodeWav(rel) then return nil,"Sample unavailable" end
 if type(slices)~="table" or #slices==0 then return nil,"No slices" end
 snapshot(p,"Assign Slices To Pads")
 local limit=math.max(1,math.min(16,math.floor(tonumber(maxPads) or 16)))
 local lanesByPad={}
 for _,lane in ipairs(pat.lanes or {}) do local n=tonumber(tostring(lane.name or ""):match("PAD (%d+)"));if n then lanesByPad[n]=lane end end
 local assigned={}
 for i=1,math.min(limit,#slices) do
  local sl=slices[i];local lane=lanesByPad[i]
  if not lane then lane=defaultLane(string.format("PAD %02d",i),rel);lane.length=pat.steps or 16;pat.lanes[#pat.lanes+1]=lane end
  lane.sample=rel;lane.sliceIndex=i;lane.sliceLabel=sl.label or ("SLICE "..i)
  lane.sampler=lane.sampler or {}
  lane.sampler.start=clamp(sl.start or 0,0,.999);lane.sampler.finish=clamp(sl.finish or 1,lane.sampler.start+.001,1)
  lane.sampler.normalize=lane.sampler.normalize==true;lane.sampler.reverse=lane.sampler.reverse==true;lane.sampler.fadeIn=lane.sampler.fadeIn or 0;lane.sampler.fadeOut=lane.sampler.fadeOut or 0;lane.sampler.pitch=lane.sampler.pitch or 0;lane.sampler.tune=lane.sampler.tune or 0;lane.sampler.mode=lane.sampler.mode or "ONE SHOT"
  assigned[i]={laneId=lane.id,sample=rel,start=lane.sampler.start,finish=lane.sampler.finish,label=lane.sliceLabel}
 end
 p.dirty=true;return assigned
end

function M.padAssignments(p,trackId,patId)
 local pat=patternById(trackById(p,trackId),patId);local out={}
 if not pat then return out end
 for _,lane in ipairs(pat.lanes or {}) do local n=tonumber(tostring(lane.name or ""):match("PAD (%d+)"));if n and n>=1 and n<=16 then out[n]={laneId=lane.id,sample=lane.sample,sampler=deepcopy(lane.sampler or {}),label=lane.sliceLabel or lane.name} end end
 return out
end

local function normalizePadKit(kit)
 if type(kit)~="table"then return nil end;local out={version=1,name=tostring(kit.name or"KIT"):sub(1,48),modified=tonumber(kit.modified)or now(),pads={}};local src=type(kit.pads)=="table"and kit.pads or{}
 for i=1,16 do local q=type(src[i])=="table"and src[i]or{};local sp=type(q.sampler)=="table"and deepcopy(q.sampler)or{};sp.start=clamp(sp.start or 0,0,.999);sp.finish=clamp(sp.finish or 1,sp.start+.001,1);sp.pitch=clamp(sp.pitch or 0,-24,24);sp.tune=clamp(sp.tune or 0,-100,100);sp.fadeIn=clamp(sp.fadeIn or 0,0,5);sp.fadeOut=clamp(sp.fadeOut or 0,0,5);local mode=tostring(sp.mode or"ONE SHOT"):upper();if mode~="ONE SHOT"and mode~="GATE"and mode~="LOOP"then mode="ONE SHOT"end;sp.mode=mode;out.pads[i]={sample=tostring(q.sample or""),sampler=sp,choke=q.choke and tostring(q.choke):sub(1,24)or nil,mute=q.mute==true,solo=q.solo==true,label=tostring(q.label or( "PAD "..i)):sub(1,48)}end
 return out
end
function M.capturePadKit(p,trackId,patId,name)
 local pat=patternById(trackById(p,trackId),patId);if not pat then return nil,"Pad pattern unavailable"end;local kit={version=1,name=tostring(name or"MY KIT"):sub(1,48),modified=now(),pads={}};local byPad={};for _,lane in ipairs(pat.lanes or{})do local n=tonumber(tostring(lane.name or""):match("PAD (%d+)"));if n and n>=1 and n<=16 then byPad[n]=lane end end;for i=1,16 do local lane=byPad[i]or{};kit.pads[i]={sample=tostring(lane.sample or""),sampler=deepcopy(lane.sampler or{}),choke=lane.choke,mute=lane.mute==true,solo=lane.solo==true,label=lane.sliceLabel or lane.name or("PAD "..i)}end;return normalizePadKit(kit)
end
function M.listPadKits()
 local raw=cacheRead(M.PAD_KIT_KEY);local doc=raw and deserialize(raw)or nil;local src=type(doc)=="table"and(type(doc.kits)=="table"and doc.kits or doc)or{};local out={};for _,kit in ipairs(src)do local q=normalizePadKit(kit);if q then out[#out+1]=q end end;table.sort(out,function(a,b)return (a.modified or 0)>(b.modified or 0)end);return out
end
function M.savePadKit(p,trackId,patId,name)
 name=tostring(name or""):gsub("^%s+",""):gsub("%s+$",""):sub(1,48);if name==""then return nil,"Kit name is empty"end;local kit,e=M.capturePadKit(p,trackId,patId,name);if not kit then return nil,e end;local kits=M.listPadKits();for i=#kits,1,-1 do if kits[i].name:lower()==name:lower()then table.remove(kits,i)end end;table.insert(kits,1,kit);while #kits>12 do table.remove(kits)end;local ok,why=verifiedCacheReplace(M.PAD_KIT_KEY,serialize({version=1,kits=kits}),"Pad kit save");if not ok then return nil,why end;return kit
end
function M.deletePadKit(name)
 name=tostring(name or"");local kits=M.listPadKits();local kept={};local removed=false;for _,kit in ipairs(kits)do if not removed and kit.name==name then removed=true else kept[#kept+1]=kit end end;if not removed then return nil,"Kit not found"end;local ok,why=verifiedCacheReplace(M.PAD_KIT_KEY,serialize({version=1,kits=kept}),"Pad kit delete");if not ok then return nil,why end;return true
end
function M.applyPadKit(p,trackId,patId,kit)
 local tr=trackById(p,trackId);local pat=patternById(tr,patId);kit=normalizePadKit(kit);if not(tr and pat and kit)then return nil,"Kit unavailable"end;snapshot(p,"Load Pad Kit");local byPad={};for _,lane in ipairs(pat.lanes or{})do local n=tonumber(tostring(lane.name or""):match("PAD (%d+)"));if n and n>=1 and n<=16 then byPad[n]=lane end end
 for i=1,16 do local src=kit.pads[i];local lane=byPad[i];if not lane then lane=defaultLane(string.format("PAD %02d",i),src.sample);lane.length=pat.steps or 16;pat.lanes[#pat.lanes+1]=lane;byPad[i]=lane end;lane.sample=src.sample;lane.sampler=deepcopy(src.sampler);lane.choke=src.choke;lane.mute=src.mute;lane.solo=src.solo;lane.sliceLabel=src.label end;p.dirty=true;return true
end

function M.deleteNotes(p,trackId,patId,ids)
 local pat=patternById(trackById(p,trackId),patId);if not pat then return 0 end
 local set={};for _,id in ipairs(ids or {})do set[id]=true end;local n=0;snapshot(p,"Delete Notes")
 for i=#(pat.notes or {}),1,-1 do if set[pat.notes[i].id] then table.remove(pat.notes,i);n=n+1 end end
 return n
end

function M.notesInRange(p,trackId,patId,startBeat,endBeat,lowPitch,highPitch)
 local pat=patternById(trackById(p,trackId),patId);local out={};if not pat then return out end
 startBeat=tonumber(startBeat) or 0;endBeat=tonumber(endBeat) or math.huge;lowPitch=tonumber(lowPitch) or 0;highPitch=tonumber(highPitch) or 127
 for _,n in ipairs(pat.notes or {})do if (n.start or 0)<endBeat and ((n.start or 0)+(n.length or .25))>startBeat and (n.pitch or 0)>=lowPitch and (n.pitch or 0)<=highPitch then out[#out+1]=n end end
 table.sort(out,function(a,b)if a.start==b.start then return a.pitch<b.pitch end;return a.start<b.start end);return out
end

function M.copyNotes(p,trackId,patId,ids)
 local pat=patternById(trackById(p,trackId),patId);if not pat then return {} end;local set={};for _,id in ipairs(ids or {})do set[id]=true end;local out={};local minStart=math.huge
 for _,n in ipairs(pat.notes or {})do if set[n.id] then local c=deepcopy(n);c.id=nil;out[#out+1]=c;minStart=math.min(minStart,c.start or 0) end end
 if minStart<math.huge then for _,n in ipairs(out)do n.start=(n.start or 0)-minStart end end;return out
end

function M.pasteNotes(p,trackId,patId,notes,atBeat)
 local pat=patternById(trackById(p,trackId),patId);if not pat or type(notes)~="table" then return {} end;snapshot(p,"Paste Notes");local made={}
 for _,src in ipairs(notes)do local n=deepcopy(src);n.id=newId("note");n.start=math.max(0,(tonumber(atBeat) or 0)+(tonumber(src.start) or 0));local rawPitch=tonumber(n.pitch)or 60;if p.projectSettings and p.projectSettings.scaleLock then n.pitch=M.lockPitch(p,rawPitch)else n.pitch=math.max(0,math.min(127,math.floor(rawPitch+.5)))end;n.velocity=clamp(n.velocity or .8,0,1);n.length=math.max(.0625,tonumber(n.length) or .25);pat.notes[#pat.notes+1]=n;made[#made+1]=n end
 return made
end
function M.transformNotes(p,trackId,patId,ids,op,amount)
 local pat=patternById(trackById(p,trackId),patId);if not pat then return 0 end;local set={};for _,id in ipairs(ids or{})do set[id]=true end;local notes={};for _,n in ipairs(pat.notes or{})do if set[n.id]then notes[#notes+1]=n end end;if #notes==0 then return 0 end;op=tostring(op or""):upper();snapshot(p,"Transform Notes")
 if op=="TRANSPOSE"then local semis=tonumber(amount)or 0;for _,n in ipairs(notes)do local pitch=n.pitch+semis;n.pitch=(p.projectSettings and p.projectSettings.scaleLock)and M.lockPitch(p,pitch)or math.max(0,math.min(127,pitch))end
 elseif op=="STRUM_UP"or op=="STRUM_DOWN"then table.sort(notes,function(a,b)if a.start==b.start then return op=="STRUM_UP"and a.pitch<b.pitch or a.pitch>b.pitch end;return a.start<b.start end);local lastStart=nil;local rank=0;for _,n in ipairs(notes)do if lastStart==nil or math.abs(n.start-lastStart)>.03 then lastStart=n.start;rank=0 end;n.start=math.max(0,n.start+rank*.03);rank=rank+1 end
 elseif op=="LEGATO"then local byPitch={};for _,n in ipairs(notes)do byPitch[n.pitch]=byPitch[n.pitch]or{};byPitch[n.pitch][#byPitch[n.pitch]+1]=n end;for _,row in pairs(byPitch)do table.sort(row,function(a,b)return a.start<b.start end);for i=1,#row-1 do row[i].length=math.max(.0625,row[i+1].start-row[i].start-.01)end end
 elseif op=="SPLIT"then local made={};for _,n in ipairs(notes)do local half=math.max(.0625,n.length*.5);local second=deepcopy(n);second.id=newId("note");second.start=n.start+half;second.length=half;n.length=half;made[#made+1]=second end;for _,n in ipairs(made)do pat.notes[#pat.notes+1]=n;notes[#notes+1]=n end
 elseif op=="VELOCITY_UP"or op=="VELOCITY_DOWN"then table.sort(notes,function(a,b)return a.start<b.start end);local n=#notes;for i,q in ipairs(notes)do local t=n==1 and .5 or(i-1)/(n-1);if op=="VELOCITY_DOWN"then t=1-t end;q.velocity=clamp(.52+t*.45,0,1)end
 elseif op=="HUMANIZE"then for _,n in ipairs(notes)do local h=0;for i=1,#tostring(n.id)do h=(h*33+tostring(n.id):byte(i))%997 end;local u=(h%101)/100;n.start=math.max(0,n.start+(u-.5)*.05);n.velocity=clamp(n.velocity+(u-.5)*.10,0,1)end end;p.dirty=true;return #notes
end
local function le16(n) n=math.floor(n)%65536;return string.char(n%256,math.floor(n/256)%256) end
local function le32(n) n=math.floor(n)%4294967296;return string.char(n%256,math.floor(n/256)%256,math.floor(n/65536)%256,math.floor(n/16777216)%256) end
local function wavHeader(frames,rate,bits) bits=tonumber(bits)==24 and 24 or 16;local frameBytes=2*bits/8;local data=frames*frameBytes;return "RIFF"..le32(36+data).."WAVEfmt "..le32(16)..le16(1)..le16(2)..le32(rate)..le32(rate*frameBytes)..le16(frameBytes)..le16(bits).."data"..le32(data) end
local function pcm16(v) v=clamp(v,-1,1);local n=math.floor(v*32767+(v>=0 and .5 or -.5));if n<0 then n=n+65536 end;return le16(n) end
function M._pcm24(v) v=clamp(v,-1,1);local n=math.floor(v*8388607+(v>=0 and .5 or -.5));if n<0 then n=n+16777216 end;return string.char(n%256,math.floor(n/256)%256,math.floor(n/65536)%256)end
function M.exportSampleRate(v) v=math.floor(tonumber(v)or M.RENDER_RATE);return v==48000 and 48000 or 44100 end

-- PASS85: bounded offline/cache tempo-sync for timeline audio clips.
-- Imported WAVs are never stretched continuously during playback. A pitch-
-- preserving overlap-add result is generated once for a source/tempo pair,
-- verified in mod.cache, then the normal sampler/mixer path consumes that WAV.
local function stableTempoHash(text)
 local h=5381;for i=1,#text do h=(h*131+text:byte(i))%2147483647 end;return string.format("%08x",h)
end
local function warpMarkerSignature(markers)
 local m=normalizeWarpMarkers(markers);local t={};for _,q in ipairs(m)do t[#t+1]=string.format("%.5f>%.5f",q.source,q.target)end;return table.concat(t,"|")
end
function M.audioWarpMode(mode)
 mode=tostring(mode or"AUTO"):upper();return ({AUTO=true,BEATS=true,TONES=true,TEXTURE=true})[mode]and mode or"AUTO"
end
function M.audioWarpCachePath(rel,markers,mode)
 mode=M.audioWarpMode(mode);local sig=tostring(M.WARP_CACHE_VERSION).."|"..tostring(rel or"").."|"..M.sourceAudioFingerprint(rel).."|"..mode.."|"..warpMarkerSignature(markers);local key="music_maker/warp/v"..tostring(M.WARP_CACHE_VERSION).."_"..stableTempoHash(sig)..".wav";return"mod_cache/rave_fx/"..key,key
end
function M.audioWarpInfo(c)
 if type(c)~="table"then return{enabled=false,needed=false,ready=true,mode="AUTO"}end;local markers=normalizeWarpMarkers(c.warpMarkers);local enabled=c.warpEnabled==true and#markers>0;local mode=M.audioWarpMode(c.warpMode);local path,key=M.audioWarpCachePath(c.sample,markers,mode);local raw=enabled and cacheRead(key)or nil;local ready=not enabled or(type(raw)=="string"and validateWavBytes(raw)~=nil);return{enabled=enabled,needed=enabled,ready=ready,path=enabled and path or c.sample,key=key,markers=markers,mode=mode,cacheMode=enabled and"PITCH-PRESERVING WARP"or"DIRECT"}
end
local function warpSourcePosition(markers,t)
 if#markers==0 then return t end;local prevS,prevT=0,0;for _,m in ipairs(markers)do if t<=m.target then local f=(t-prevT)/math.max(.000001,m.target-prevT);return prevS+(m.source-prevS)*clamp(f,0,1)end;prevS,prevT=m.source,m.target end;local f=(t-prevT)/math.max(.000001,1-prevT);return prevS+(1-prevS)*clamp(f,0,1)
end
function M.detectAudioWarpMarkers(rel,opts)
 opts=opts or{};local sm=decodeWav(rel);if not sm then return nil,"Warp source is unavailable"end;if sm.count<64 then return{}end
 local block=math.max(64,math.floor(sm.rate/172+.5));local hop=math.max(32,math.floor(block/2));local rows={};local prevE=0;local sum,sum2=0,0;local n=0
 for at=1,sm.count,hop do local e,peak,diff=0,0,0;local last=((sm.L[at]or 0)+(sm.R[at]or sm.L[at]or 0))*.5;local stop=math.min(sm.count,at+block-1);for i=at,stop do local v=((sm.L[i]or 0)+(sm.R[i]or sm.L[i]or 0))*.5;local a=math.abs(v);e=e+v*v;if a>peak then peak=a end;diff=diff+math.abs(v-last);last=v end;local len=math.max(1,stop-at+1);e=math.sqrt(e/len);local flux=math.max(0,e-prevE)*2.4+(diff/len)*.65+peak*.08;prevE=e;rows[#rows+1]={at=at,flux=flux};sum=sum+flux;sum2=sum2+flux*flux;n=n+1 end
 local mean=sum/math.max(1,n);local var=math.max(0,sum2/math.max(1,n)-mean*mean);local threshold=mean+math.sqrt(var)*(tonumber(opts.sensitivity)or .55);local minGap=math.max(hop,math.floor(sm.rate*(tonumber(opts.minSpacingSeconds)or .075)));local out={};local lastAt=-minGap
 for i=2,#rows-1 do local r=rows[i];if r.flux>=threshold and r.flux>=rows[i-1].flux and r.flux>=rows[i+1].flux and r.at-lastAt>=minGap then local pos=(r.at-1)/math.max(1,sm.count-1);if pos>.01 and pos<.99 then out[#out+1]=pos;lastAt=r.at;if#out>=math.min(M.WARP_MAX_MARKERS,tonumber(opts.maxMarkers)or 12)then break end end end end
 return out,{threshold=threshold,blocks=#rows,rate=sm.rate,frames=sm.count}
end
function M.autoAudioWarpMarkers(p,id,opts)
 opts=opts or{};local c=M.audioClip(p,id);if not c then return nil,"Audio clip not found"end;local found,e=M.detectAudioWarpMarkers(c.sample,opts);if not found then return nil,e end;if#found==0 then return nil,"No strong transients detected"end
 local qpb=M.quarterBeatsPerBar(p,c.startBar or 0);local beats=math.max(.25,(c.bars or 1)*qpb);local grid=tonumber(opts.gridBeats)or .25;local made={};local ps,pt=0,0
 for _,src in ipairs(found)do local target=clamp(math.floor((src*beats)/grid+.5)*grid/beats,.001,.999);if src>ps+.001 and target>pt+.001 then made[#made+1]={source=src,target=target};ps,pt=src,target;if#made>=M.WARP_MAX_MARKERS then break end end end
 made=normalizeWarpMarkers(made);if#made==0 then return nil,"Transient grid produced no usable markers"end;snapshot(p,"Auto Warp Transients");c.warpMarkers=made;c.warpEnabled=true;c.warpMode=M.audioWarpMode(c.warpMode);p.dirty=true;return made
end
function M.prepareAudioWarpSample(rel,markers,opts)
 opts=opts or{};markers=normalizeWarpMarkers(markers);if#markers==0 then return rel,{cached=false,bypass=true,pitchPreserving=true}end;local requested=M.audioWarpMode(opts.mode);local path,key=M.audioWarpCachePath(rel,markers,requested);local old=cacheRead(key);if type(old)=="string"and validateWavBytes(old)then return path,{cached=true,reused=true,bytes=#old,pitchPreserving=true,mode=requested}end
 local sm=decodeWav(rel);if not sm then return nil,"Warp source is unavailable"end;if sm.count/math.max(1,sm.rate)>M.TEMPO_STRETCH_MAX_SECONDS then return nil,"Warp source exceeds offline safety limit"end;local outBytes=44+sm.count*4;if outBytes>20*1024*1024 then return nil,"Warp cache would exceed 20 MB safety limit"end
 local resolved=requested;if resolved=="AUTO"then local peak,energy,z,prev=0,0,0,0;local step=math.max(1,math.floor(sm.count/24000));local nn=0;for i=1,sm.count,step do local v=((sm.L[i]or 0)+(sm.R[i]or sm.L[i]or 0))*.5;local a=math.abs(v);if a>peak then peak=a end;energy=energy+v*v;if(v>=0)~=(prev>=0)then z=z+1 end;prev=v;nn=nn+1 end;local rms=math.sqrt(energy/math.max(1,nn));local crest=peak/math.max(.00001,rms);local zcr=z/math.max(1,nn);if crest>=3.8 then resolved="BEATS"elseif zcr<.09 then resolved="TONES"else resolved="TEXTURE"end end
 local win=resolved=="BEATS"and 512 or(resolved=="TONES"and 2048 or 4096);if sm.rate<30000 then win=math.max(256,math.floor(win/2))elseif sm.rate>70000 then win=math.min(8192,win*2)end;local hop=math.max(64,math.floor(win/2));local search=resolved=="BEATS"and math.floor(hop*.38)or(resolved=="TONES"and math.floor(hop*.22)or math.floor(hop*.12));local window={};for j=0,win-1 do window[j+1]=.5-.5*math.cos((2*math.pi*j)/math.max(1,win-1))end
 local function sampleAt(pos)if pos<1 or pos>sm.count then return 0,0 end;local i=math.floor(pos);local f=pos-i;if i<1 then i,f=1,0 elseif i>=sm.count then i,f=sm.count,0 end;local j=math.min(sm.count,i+1);local l=(sm.L[i]or 0)+((sm.L[j]or 0)-(sm.L[i]or 0))*f;local r=(sm.R[i]or l)+((sm.R[j]or l)-(sm.R[i]or l))*f;return l,r end
 local prevL,prevR,prevW,prevRaw={},{},{},{};for i=1,hop do prevL[i],prevR[i],prevW[i],prevRaw[i]=0,0,0,0 end;local chunks={wavHeader(sm.count,sm.rate)};local emitted,grain=0,0;local totalGrains=math.ceil(sm.count/hop)+2
 while emitted<sm.count do grain=grain+1;local centerOut=math.min(sm.count,emitted+hop);local t=(centerOut-1)/math.max(1,sm.count-1);local predicted=1+warpSourcePosition(markers,t)*math.max(0,sm.count-1)-hop;local radius=search;for _,m in ipairs(markers)do local d=math.abs(centerOut-(1+m.target*(sm.count-1)));if d<hop*1.5 then radius=math.floor(radius*clamp(d/(hop*1.5),0,1))end end
  local chosen=predicted;if grain>1 and radius>0 then local best,bestScore=nil,-1e30;local stride=math.max(1,math.floor(radius/12));for off=-radius,radius,stride do local score=0;for k=1,hop,math.max(1,math.floor(hop/48))do local l=sampleAt(predicted+off+k-1);score=score+(prevRaw[k]or 0)*l end;if score>bestScore then bestScore=score;best=predicted+off end end;if best then chosen=best end end
  local curL,curR,curW,curRaw={},{},{},{};for j=0,win-1 do local l,r=sampleAt(chosen+j);local w=window[j+1];curL[j+1],curR[j+1],curW[j+1],curRaw[j+1]=l*w,r*w,w,l end
  local pcm={};local want=math.min(hop,sm.count-emitted);for i=1,want do local w=(prevW[i]or 0)+(curW[i]or 0);local l=((prevL[i]or 0)+(curL[i]or 0))/math.max(w,1e-9);local r=((prevR[i]or 0)+(curR[i]or 0))/math.max(w,1e-9);pcm[#pcm+1]=pcm16(l);pcm[#pcm+1]=pcm16(r)end;chunks[#chunks+1]=table.concat(pcm);emitted=emitted+want
  for i=1,hop do local at=hop+i;prevL[i],prevR[i],prevW[i],prevRaw[i]=curL[at]or 0,curR[at]or 0,curW[at]or 0,curRaw[at]or 0 end;if opts.yieldFn and(grain%2==0 or emitted>=sm.count)then if opts.yieldFn(clamp(emitted/sm.count,0,1))==false then return nil,"cancelled"end end;if grain>totalGrains+4 then break end
 end
 if emitted<sm.count then return nil,"Warp synthesis ended early"end;local bytes=table.concat(chunks);local meta,e=validateWavBytes(bytes);if not meta or meta.frames~=sm.count then return nil,e or"Warp cache verification failed"end;local ok,why=verifiedCacheReplace(key,bytes,"Pitch-preserving audio warp cache");if not ok then return nil,why end;M._sampleCache=M._sampleCache or{};M._sampleCache[path]=nil;return path,{cached=true,reused=false,bytes=#bytes,frames=sm.count,rate=sm.rate,pitchPreserving=true,algorithm="WSOLA-OLA-v2",mode=requested,resolvedMode=resolved,window=win,hop=hop}
end
function M.audioPitchMode(mode)
 mode=tostring(mode or"RESAMPLE"):upper();return({RESAMPLE=true,PRESERVE=true,SCALE=true})[mode]and mode or"RESAMPLE"
end
function M.normalizeAudioPitchSegments(segments)
 local out={};for _,q in ipairs(type(segments)=="table"and segments or{})do if type(q)=="table"then local a=math.max(0,tonumber(q.start)or 0);local b=math.max(a+.01,tonumber(q.finish)or(a+.08));local cents=tonumber(q.targetCents)or 0;cents=clamp(math.floor(cents+(cents>=0 and .5 or -.5)),-100,100);out[#out+1]={start=a,finish=b,sourcePitch=clamp(math.floor((tonumber(q.sourcePitch)or 60)+.5),0,127),targetPitch=clamp(math.floor((tonumber(q.targetPitch)or tonumber(q.sourcePitch)or 60)+.5),0,127),targetCents=cents,strength=clamp(tonumber(q.strength)or 1,0,1),transition=clamp(tonumber(q.transition)or .04,0,.25),enabled=q.enabled~=false,confidence=clamp(tonumber(q.confidence)or 1,0,1)}end end;table.sort(out,function(a,b)return a.start<b.start end);while#out>M.PITCH_MAX_SEGMENTS do table.remove(out)end;return out
end
local function pitchSegmentSignature(segments)
 local t={};for _,q in ipairs(M.normalizeAudioPitchSegments(segments))do t[#t+1]=string.format("%.4f>%.4f:%d>%d%+d:%0.3f:%0.3f:%s",q.start,q.finish,q.sourcePitch,q.targetPitch,q.targetCents or 0,q.strength or 1,q.transition or .04,q.enabled and"1"or"0")end;return#t>0 and table.concat(t,"|")or"AUTO"
end
function M.detectAudioPitchSegments(p,id,sourceOverride,opts)
 opts=opts or{};local c=M.audioClip(p,id);if not c then return nil,"Audio clip not found"end;local rel=(type(sourceOverride)=="string"and sourceOverride~="")and sourceOverride or c.sample;local a,e=M.audioIntelligence(rel,{project=p,maxSeconds=math.min(M.PITCH_MAX_SECONDS,tonumber(opts.maxSeconds)or M.PITCH_MAX_SECONDS)});if not a then return nil,e or"Monophonic pitch analysis failed"end;local rows={};for _,n in ipairs(a.notes or{})do if#rows>=M.PITCH_MAX_SEGMENTS then break end;local src=clamp(math.floor((tonumber(n.pitch)or 60)+.5),0,127);rows[#rows+1]={start=math.max(0,tonumber(n.start)or 0),finish=math.max((tonumber(n.start)or 0)+.01,(tonumber(n.start)or 0)+math.max(.04,tonumber(n.duration)or .08)),sourcePitch=src,targetPitch=M.lockPitch(p,src),targetCents=0,strength=1,transition=.04,enabled=true,confidence=clamp(tonumber(n.confidence)or 1,0,1)}end;if#rows==0 then return nil,"No stable monophonic pitch segments detected"end;snapshot(p,"Detect Pitch Notes");c.pitchSegments=M.normalizeAudioPitchSegments(rows);c.pitchMode="SCALE";p.dirty=true;return c.pitchSegments,a
end
function M.editAudioPitchSegment(p,id,index,values)
 local c=M.audioClip(p,id);if not c then return nil,"Audio clip not found"end;index=math.floor(tonumber(index)or 0);c.pitchSegments=M.normalizeAudioPitchSegments(c.pitchSegments);local q=c.pitchSegments[index];if not q then return nil,"Pitch segment not found"end;values=values or{};local prev=c.pitchSegments[index-1];local nxt=c.pitchSegments[index+1];local nextStart=nxt and nxt.start or M.PITCH_MAX_SECONDS;local prevFinish=prev and prev.finish or 0;snapshot(p,"Edit Pitch Note");local changed=false;local function setv(k,v)if q[k]~=v then q[k]=v;changed=true end end
 if values.start~=nil then setv("start",clamp(tonumber(values.start)or q.start,prevFinish,math.min(q.finish-.01,nextStart-.01)))end
 if values.finish~=nil then setv("finish",clamp(tonumber(values.finish)or q.finish,q.start+.01,nextStart))end
 if values.targetPitch~=nil then setv("targetPitch",clamp(math.floor((tonumber(values.targetPitch)or q.targetPitch)+.5),0,127))end
 if values.targetCents~=nil then local cents=tonumber(values.targetCents)or q.targetCents or 0;setv("targetCents",clamp(math.floor(cents+(cents>=0 and .5 or -.5)),-100,100))end
 if values.strength~=nil then setv("strength",clamp(tonumber(values.strength)or q.strength or 1,0,1))end
 if values.transition~=nil then setv("transition",clamp(tonumber(values.transition)or q.transition or .04,0,.25))end
 if values.enabled~=nil then setv("enabled",values.enabled==true)end
 if values.snapToScale then local target=M.lockPitch(p,values.snapSource and q.sourcePitch or q.targetPitch);setv("targetPitch",target);setv("targetCents",0)end
 if not changed then return c.pitchSegments[index]end;c.pitchSegments=M.normalizeAudioPitchSegments(c.pitchSegments);p.dirty=true;return c.pitchSegments[index]
end
function M.clearAudioPitchSegments(p,id)
 local c=M.audioClip(p,id);if not c then return nil,"Audio clip not found"end;if#(c.pitchSegments or{})==0 then return true end;snapshot(p,"Clear Pitch Notes");c.pitchSegments={};p.dirty=true;return true
end
function M.pitchSourceFingerprint(rel)
 local raw=sourceBytes(rel);if type(raw)~="string"then return"missing"end;local n=#raw;local parts={tostring(n)};local points=65;for j=0,points-1 do local i=n>0 and math.max(1,math.min(n,math.floor(1+(n-1)*j/math.max(1,points-1)+.5)))or 1;parts[#parts+1]="|"..tostring(raw:byte(i)or 0)end;return stableTempoHash(table.concat(parts))
end
function M.audioPitchCachePath(rel,pitch,tune,mode,strength,key,scale,segments)
 mode=M.audioPitchMode(mode);local semis=clamp(tonumber(pitch)or 0,-24,24);local cents=clamp(tonumber(tune)or 0,-100,100);strength=clamp(tonumber(strength)or 1,0,1);local segsig=mode=="SCALE"and pitchSegmentSignature(segments)or"-";local sig=table.concat({tostring(M.PITCH_CACHE_VERSION),tostring(rel or""),M.pitchSourceFingerprint(rel),mode,string.format("%.3f",semis+cents/100),string.format("%.3f",strength),tostring(key or"C"),tostring(scale or"Chromatic"),segsig},"|");local keyName="music_maker/pitch/v"..tostring(M.PITCH_CACHE_VERSION).."_"..stableTempoHash(sig)..".wav";return"mod_cache/rave_fx/"..keyName,keyName
end
function M.audioPitchInfo(p,c,sourceOverride)
 if type(c)~="table"then return{mode="RESAMPLE",enabled=false,needed=false,ready=true}end;local mode=M.audioPitchMode(c.pitchMode);local semis=clamp(tonumber(c.pitch)or 0,-24,24)+clamp(tonumber(c.tune)or 0,-100,100)/100;local strength=clamp(tonumber(c.pitchStrength)or 1,0,1);local enabled=mode~="RESAMPLE";local stored=M.normalizeAudioPitchSegments(c.pitchSegments);local active=false;for _,q in ipairs(stored)do if q.enabled then active=true;break end end;local scaleNeeds=mode=="SCALE"and strength>.001 and(#stored==0 or active);local needed=enabled and(scaleNeeds or math.abs(semis)>.001);local rel=(type(sourceOverride)=="string"and sourceOverride~="")and sourceOverride or c.sample;local path,key=M.audioPitchCachePath(rel,c.pitch,c.tune,mode,strength,p and p.key,p and p.scale,stored);local raw=needed and cacheRead(key)or nil;local ready=not needed or(type(raw)=="string"and validateWavBytes(raw)~=nil);return{mode=mode,enabled=enabled,needed=needed,ready=ready,path=needed and path or rel,key=key,semitones=semis,strength=strength,projectKey=p and p.key or"C",projectScale=p and p.scale or"Chromatic",source=rel,formantPreserving=false,monophonic=mode=="SCALE",pitchSegments=stored,pitchSegmentCount=#stored,manualSegments=#stored>0}
end
function M.prepareAudioPitchSample(p,c,rel,opts)
 opts=opts or{};rel=rel or(c and c.sample);local info=M.audioPitchInfo(p,c,rel);if not info.needed then return rel,{cached=false,bypass=true,mode=info.mode,formantPreserving=false}end;local old=cacheRead(info.key);if type(old)=="string"and validateWavBytes(old)then return info.path,{cached=true,reused=true,bytes=#old,mode=info.mode,formantPreserving=false}end
 local sm=decodeWav(rel);if not sm then return nil,"Pitch source is unavailable"end;if sm.count/math.max(1,sm.rate)>M.PITCH_MAX_SECONDS then return nil,"Pitch source exceeds offline safety limit"end;local outBytes=44+sm.count*4;if outBytes>20*1024*1024 then return nil,"Pitch cache would exceed 20 MB safety limit"end
 local segments={};local manualSegments=false;if info.mode=="SCALE"then local stored=M.normalizeAudioPitchSegments(c.pitchSegments);manualSegments=#stored>0;if manualSegments then for _,q in ipairs(stored)do if q.enabled then segments[#segments+1]={start=q.start,finish=q.finish,shift=((q.targetPitch+(q.targetCents or 0)/100)-q.sourcePitch)*info.strength*(q.strength or 1),sourcePitch=q.sourcePitch,targetPitch=q.targetPitch,targetCents=q.targetCents or 0,strength=q.strength or 1,transition=q.transition or .04,confidence=q.confidence,manual=true}end end else local analysis,e=M.audioIntelligence(rel,{project=p,maxSeconds=math.min(M.PITCH_MAX_SECONDS,sm.count/sm.rate)});if not analysis then return nil,e or"Monophonic pitch analysis failed"end;for _,n in ipairs(analysis.notes or{})do local target=M.lockPitch(p,tonumber(n.pitch)or 60);segments[#segments+1]={start=tonumber(n.start)or 0,finish=(tonumber(n.start)or 0)+math.max(.04,tonumber(n.duration)or .08),shift=(target-(tonumber(n.pitch)or target))*info.strength,sourcePitch=tonumber(n.pitch)or target,targetPitch=target,confidence=tonumber(n.confidence)or 1,manual=false}end;if#segments==0 then return nil,"No stable monophonic pitch segments detected"end end end
 local function smoothstep(x)x=clamp(x,0,1);return x*x*(3-2*x)end
 local function shiftAt(t)local s=info.semitones;if info.mode=="SCALE"then for _,q in ipairs(segments)do if t>=q.start and t<=q.finish then local tr=math.min(math.max(0,tonumber(q.transition)or 0),math.max(0,(q.finish-q.start)*.5));local w=1;if tr>.0005 then w=math.min(smoothstep((t-q.start)/tr),smoothstep((q.finish-t)/tr))end;s=s+q.shift*w;break end end end;return clamp(s,-24,24)end
 local win=2048;if sm.rate<30000 then win=1024 elseif sm.rate>70000 then win=4096 end;local hop=math.max(128,math.floor(win/2));local window={};for j=0,win-1 do window[j+1]=.5-.5*math.cos((2*math.pi*j)/math.max(1,win-1))end
 local function sampleAt(pos)if pos<1 or pos>sm.count then return 0,0 end;local i=math.floor(pos);local f=pos-i;if i<1 then i,f=1,0 elseif i>=sm.count then i,f=sm.count,0 end;local j=math.min(sm.count,i+1);local l=(sm.L[i]or 0)+((sm.L[j]or 0)-(sm.L[i]or 0))*f;local r=(sm.R[i]or l)+((sm.R[j]or l)-(sm.R[i]or l))*f;return l,r end
 local prevL,prevR,prevW={},{},{};for i=1,hop do prevL[i],prevR[i],prevW[i]=0,0,0 end;local chunks={wavHeader(sm.count,sm.rate)};local emitted,grain=0,0;local total=math.ceil(sm.count/hop)+2
 while emitted<sm.count do grain=grain+1;local center=math.min(sm.count,emitted+hop);local shift=shiftAt((center-1)/sm.rate);local ratio=2^(shift/12);local curL,curR,curW={},{},{};for j=0,win-1 do local pos=center+(j-hop)*ratio;local l,r=sampleAt(pos);local w=window[j+1];curL[j+1],curR[j+1],curW[j+1]=l*w,r*w,w end;local pcm={};local want=math.min(hop,sm.count-emitted);for i=1,want do local w=(prevW[i]or 0)+(curW[i]or 0);local l=((prevL[i]or 0)+(curL[i]or 0))/math.max(w,1e-9);local r=((prevR[i]or 0)+(curR[i]or 0))/math.max(w,1e-9);pcm[#pcm+1]=pcm16(l);pcm[#pcm+1]=pcm16(r)end;chunks[#chunks+1]=table.concat(pcm);emitted=emitted+want;for i=1,hop do local at=hop+i;prevL[i],prevR[i],prevW[i]=curL[at]or 0,curR[at]or 0,curW[at]or 0 end;if opts.yieldFn and(grain%2==0 or emitted>=sm.count)then if opts.yieldFn(clamp(emitted/sm.count,0,1))==false then return nil,"cancelled"end end;if grain>total+4 then break end end
 if emitted<sm.count then return nil,"Pitch synthesis ended early"end;local bytes=table.concat(chunks);local meta,e=validateWavBytes(bytes);if not meta or meta.frames~=sm.count then return nil,e or"Pitch cache verification failed"end;local ok,why=verifiedCacheReplace(info.key,bytes,"Time-preserving audio pitch cache");if not ok then return nil,why end;M._sampleCache=M._sampleCache or{};M._sampleCache[info.path]=nil;return info.path,{cached=true,reused=false,bytes=#bytes,frames=sm.count,rate=sm.rate,mode=info.mode,semitones=info.semitones,strength=info.strength,segments=#segments,manualSegments=manualSegments,timePreserving=true,algorithm="GRAIN-OLA-PITCH-v1",formantPreserving=false,monophonic=info.mode=="SCALE"}
end
local function tempoBpmText(v)return string.format("%.2f",clamp(v,30,300))end
function M.sourceAudioFingerprint(rel)
 local sm=decodeWav(rel);if not sm then return "missing"end;local parts={tostring(sm.rate or 0),":",tostring(sm.count or 0)};local points=33;for n=0,points-1 do local i=math.max(1,math.min(sm.count,math.floor(1+(sm.count-1)*n/math.max(1,points-1)+.5)));local l=math.floor(clamp(sm.L[i]or 0,-1,1)*32767+.5);local r=math.floor(clamp(sm.R[i]or sm.L[i]or 0,-1,1)*32767+.5);parts[#parts+1]="|"..l..","..r end;return stableTempoHash(table.concat(parts))
end
function M.inferLoopBpm(rel,targetBpm,p)
 local sm=decodeWav(rel);if not sm or not sm.rate or sm.rate<=0 or sm.count<=0 then return nil end
 local dur=sm.count/sm.rate;if dur<.12 then return nil end;targetBpm=clamp(targetBpm or(p and p.bpm)or 128,40,260);local qpb=p and M.quarterBeatsPerBar(p)or 4;local best,bestScore=nil,math.huge
 for _,bars in ipairs{.25,.5,1,2,4,8,16,32}do local bpm=bars*qpb*60/dur;if bpm>=40 and bpm<=260 then local score=math.abs(math.log(bpm/targetBpm));if score<bestScore then best,bestScore=bpm,score end end end
 if not best then return targetBpm end;return math.floor(best*10+.5)/10
end
function M.tempoStretchCachePath(rel,sourceBpm,targetBpm,sourceFingerprint)
 sourceBpm=clamp(sourceBpm,30,300);targetBpm=clamp(targetBpm,30,300);sourceFingerprint=sourceFingerprint or M.sourceAudioFingerprint(rel);local sig=tostring(M.TEMPO_STRETCH_VERSION).."|"..tostring(rel or"").."|"..tostring(sourceFingerprint or"missing").."|"..tempoBpmText(sourceBpm).."|"..tempoBpmText(targetBpm)
 local key="music_maker/tempo_stretch/v"..tostring(M.TEMPO_STRETCH_VERSION).."_"..stableTempoHash(sig).."_"..tempoBpmText(sourceBpm):gsub("%.","p").."_"..tempoBpmText(targetBpm):gsub("%.","p")..".wav"
 return "mod_cache/rave_fx/"..key,key
end
function M.tempoSyncInfo(p,c,sourceOverride)
 if type(c)~="table"then return{enabled=false,ready=false,needed=false}end
 local rel=sourceOverride or c.sample;local enabled=c.tempoSync==true;local target=clamp(M.bpmAtBar(p,math.max(0,tonumber(c.startBar)or 0)),30,300);local source=tonumber(c.sourceBpm)
 if not source then source=M.inferLoopBpm(rel,target,p)or target end;source=clamp(source,30,300);local ratio=source/target;local needed=enabled and math.abs(ratio-1)>.001
 local path,key=M.tempoStretchCachePath(rel,source,target);local ready=false
 if needed then local raw=cacheRead(key);ready=type(raw)=="string"and validateWavBytes(raw)~=nil end
 return{enabled=enabled,needed=needed,ready=not needed or ready,sourceBpm=source,targetBpm=target,ratio=ratio,path=needed and path or rel,key=key,mode=needed and"OFFLINE CACHE"or"DIRECT",source=rel}
end
local function stretchSampleAt(sm,pos)
 if pos<1 or pos>sm.count then return 0,0 end;local i=math.floor(pos);local f=pos-i;if i<1 then i,f=1,0 elseif i>=sm.count then i,f=sm.count,0 end;local j=math.min(sm.count,i+1);local l=(sm.L[i]or 0)+((sm.L[j]or 0)-(sm.L[i]or 0))*f;local r=(sm.R[i]or l)+((sm.R[j]or l)-(sm.R[i]or l))*f;return l,r
end
function M.prepareTempoStretchSample(rel,sourceBpm,targetBpm,opts)
 opts=opts or{};sourceBpm=clamp(sourceBpm,30,300);targetBpm=clamp(targetBpm,30,300);local stretch=sourceBpm/targetBpm
 if math.abs(stretch-1)<=.001 then return rel,{cached=false,bypass=true,ratio=stretch}end
 if stretch<M.TEMPO_STRETCH_MIN_RATIO or stretch>M.TEMPO_STRETCH_MAX_RATIO then return nil,string.format("Tempo stretch %.2fx exceeds safe %.2fx-%.2fx range",stretch,M.TEMPO_STRETCH_MIN_RATIO,M.TEMPO_STRETCH_MAX_RATIO)end
 local path,key=M.tempoStretchCachePath(rel,sourceBpm,targetBpm);local old=cacheRead(key);if type(old)=="string"and validateWavBytes(old)then return path,{cached=true,reused=true,ratio=stretch,bytes=#old}end
 local sm=decodeWav(rel);if not sm then return nil,"Tempo-sync source is unavailable"end;local srcDur=sm.count/math.max(1,sm.rate);if srcDur>M.TEMPO_STRETCH_MAX_SECONDS then return nil,string.format("Tempo-sync source exceeds %d second offline limit",M.TEMPO_STRETCH_MAX_SECONDS)end
 local outFrames=math.max(1,math.floor(sm.count*stretch+.5));local outBytes=44+outFrames*4;if outBytes>20*1024*1024 then return nil,"Tempo-sync cache would exceed 20 MB safety limit"end
 local win=1024;if sm.rate<24000 then win=512 elseif sm.rate>96000 then win=2048 end;local hop=math.floor(win/2);local analysisHop=hop/stretch;local window={};for j=0,win-1 do window[j+1]=.5-.5*math.cos((2*math.pi*j)/math.max(1,win-1))end
 local prevL,prevR,prevW={},{},{};for i=1,hop do prevL[i],prevR[i],prevW[i]=0,0,0 end;local chunks={wavHeader(outFrames,sm.rate)};local emitted=0;local grain=0;local inputStart=1;local totalGrains=math.max(1,math.ceil(outFrames/hop)+1)
 while emitted<outFrames do
  grain=grain+1;local curL,curR,curW={},{},{};for j=0,win-1 do local l,r=stretchSampleAt(sm,inputStart+j);local w=window[j+1];curL[j+1],curR[j+1],curW[j+1]=l*w,r*w,w end
  local pcm={};local want=math.min(hop,outFrames-emitted);for i=1,want do local w=(prevW[i]or 0)+(curW[i]or 0);local l=((prevL[i]or 0)+(curL[i]or 0))/math.max(w,1e-9);local r=((prevR[i]or 0)+(curR[i]or 0))/math.max(w,1e-9);pcm[#pcm+1]=pcm16(l);pcm[#pcm+1]=pcm16(r)end;chunks[#chunks+1]=table.concat(pcm);emitted=emitted+want
  for i=1,hop do local at=hop+i;prevL[i],prevR[i],prevW[i]=curL[at]or 0,curR[at]or 0,curW[at]or 0 end;inputStart=inputStart+analysisHop
  if opts.yieldFn and (grain%2==0 or emitted>=outFrames)then local keep=opts.yieldFn(clamp(emitted/outFrames,0,1));if keep==false then return nil,"cancelled"end end
  if grain>totalGrains+4 then break end
 end
 if emitted<outFrames then return nil,"Tempo-sync stretch ended early"end;local bytes=table.concat(chunks);local meta,e=validateWavBytes(bytes);if not meta or meta.frames~=outFrames then return nil,e or"Tempo-sync cache verification failed"end
 local ok,why=verifiedCacheReplace(key,bytes,"Tempo-sync offline cache");if not ok then return nil,why end;M._sampleCache=M._sampleCache or{};M._sampleCache[path]=nil;return path,{cached=true,reused=false,ratio=stretch,bytes=#bytes,frames=outFrames,rate=sm.rate}
end
function M.audioClipSourceInfo(p,c)
 local wi=M.audioWarpInfo(c);local source=(wi.enabled and wi.ready)and wi.path or c.sample;local pi=M.audioPitchInfo(p,c,source);local pitched=(pi.needed and pi.ready)and pi.path or source;local ti=M.tempoSyncInfo(p,c,pitched);local final=(ti.enabled and ti.needed and ti.ready)and ti.path or pitched;return{warp=wi,pitch=pi,tempo=ti,path=final}
end
function M.prepareAudioClipCaches(p,opts)
 opts=opts or{};local clips=p.audioClips or{};local report={required=0,prepared=0};for _,c in ipairs(clips)do local wi=M.audioWarpInfo(c);if wi.enabled and not wi.ready then report.required=report.required+1 end;local source=(wi.enabled and wi.ready)and wi.path or c.sample;if wi.enabled and not wi.ready then local path,e=M.prepareAudioWarpSample(c.sample,wi.markers,{mode=c.warpMode,yieldFn=opts.yieldFn});if not path then return nil,e end;source=path;report.prepared=report.prepared+1 end;local pi=M.audioPitchInfo(p,c,source);if pi.needed and not pi.ready then report.required=report.required+1;local path,e=M.prepareAudioPitchSample(p,c,source,{yieldFn=opts.yieldFn});if not path then return nil,e end;source=path;report.prepared=report.prepared+1;pi=M.audioPitchInfo(p,c,source)end;local ti=M.tempoSyncInfo(p,c,source);if ti.enabled and ti.needed and not ti.ready then report.required=report.required+1;local path,e=M.prepareTempoStretchSample(source,ti.sourceBpm,ti.targetBpm,{yieldFn=opts.yieldFn});if not path then return nil,e end;report.prepared=report.prepared+1 end end;return report
end
function M.prepareTempoSyncCaches(p,opts)
 opts=opts or{};local list={};for _,c in ipairs(p.audioClips or{})do local info=M.tempoSyncInfo(p,c);if info.enabled and info.needed and not info.ready then list[#list+1]={clip=c,info=info}end end
 local report={required=#list,prepared=0};if#list==0 then return report end
 for i,row in ipairs(list)do local path,e=M.prepareTempoStretchSample(row.clip.sample,row.info.sourceBpm,row.info.targetBpm,{yieldFn=opts.yieldFn and function(frac)return opts.yieldFn(((i-1)+clamp(frac,0,1))/#list)end or nil});if not path then return nil,e end;report.prepared=report.prepared+1 end;return report
end
local function resolveTempoSyncedEvents(p,events)
 for _,e in ipairs(events or{})do if e.audioClipId then local c=M.audioClip(p,e.audioClipId);if c then local src=M.audioClipSourceInfo(p,c);e.warp=deepcopy(src.warp);e.pitchEdit=deepcopy(src.pitch);e.tempoSync=deepcopy(src.tempo);e.sample=src.path end end end;return events
end
local function sceneById(p,id) for _,s in ipairs(p.scenes or {}) do if s.id==id then return s end end end
local function hash01(text)
 local h=5381;for i=1,#text do h=(h*33+text:byte(i))%4294967296 end;return (h%1000003)/1000003
end
local function buildEvents(p,duration,yieldFn,probeTrackMix)
 local events={};local anySolo=false;for _,tr in ipairs(p.tracks or {}) do if tr.solo and not tr.mute then anySolo=true break end end
 -- A pre-arm sample can contribute PCM without starting another note. Consult
 -- only its validated layout; the main renderer still verifies and pins its bytes.
 local sampleLayouts={}
 local function sampleStillPlaying(path,sp,pitch,elapsed,gate)
  local mode=tostring(sp.mode or "ONE SHOT"):upper()
  if mode=="GATE" and elapsed>gate then return false end
  if mode=="LOOP" then return true end
  if not path or path=="" then return false end
  if sampleLayouts[path]==nil then sampleLayouts[path]=validateWavBytes(sourceBytes(path)) or false end
  local meta=sampleLayouts[path]
  if not meta then return true end -- Let the normal render report the missing asset.
  local start=clamp(sp.start or sp.startNorm or 0,0,.999)
  local finish=clamp(sp.finish or sp["end"] or sp.endNorm or 1,start+.001,1)
  local first=math.max(1,math.floor(meta.frames*start))
  local last=math.max(first,math.min(meta.frames,math.floor(meta.frames*finish)))
  local semis=pitch+(sp.pitch or 0)+(sp.tune or sp.fine or 0)/100
  return elapsed<(last-first+1)/(meta.rate*2^(semis/12))
 end
 local arrangements={}
 for _,a in ipairs(p.arrangement or{})do
  if not a.muted then
   if a.sourceLoopBars then
    -- Live sources loop a rendered scene, even when a pattern is longer
    -- than the scene. Restart at those source edges during song export.
    local at,finish=a.startBar,a.startBar+a.bars
    local span=a.sourceLoopBars
    if duration then finish=math.min(finish,M.barAtSeconds(p,duration))end
    local phase=(a.sourceOffsetBeats or 0)/M.quarterBeatsPerBar(p,at)%span
    -- Anchor each repeat to the first edge so rounding does not accumulate
    -- across a long take. Allow only floating-point noise at its final edge.
    local firstEdge=at+(span-phase)
    local repeatIndex=0
    local edgeTolerance=8*2^-52*math.max(1,math.abs(at),math.abs(finish))
    while at<finish do
     local edge=firstEdge+repeatIndex*span
     local right=finish
     if edge<finish-edgeTolerance then right=edge end
     if right<=at then break end
     arrangements[#arrangements+1]={id=a.id,sceneId=a.sceneId,startBar=at,bars=right-at,
      patternOverrides=a.patternOverrides,sourceOffsetBeats=phase*M.quarterBeatsPerBar(p,at),_capturedSource=true}
     at=right;phase=0;repeatIndex=repeatIndex+1
    end
   else arrangements[#arrangements+1]=a end
  end
 end
 local tracksWithRegions={}
 local fallbackScene=(p.scenes or{})[1]
 local captureLimit=#arrangements
 for _,r in ipairs(p.trackRegions or{})do
  if not r.muted then
   local regions=tracksWithRegions[r.trackId] or {}
   tracksWithRegions[r.trackId]=regions;regions[#regions+1]=r
   arrangements[#arrangements+1]={id=r.id,sceneId=fallbackScene and fallbackScene.id,startBar=r.startBar,bars=r.bars,patternOverrides={[r.trackId]=r.patternId},_trackRegion=true,_onlyTrackId=r.trackId,_loop=r.loop~=false,_region=r}
  end
 end
 -- An independent lane takes precedence where its regions actually play.
 -- Fill its gaps from the captured source, keeping the live scene phase even
 -- when a region covers the beginning or middle of a take. Ordinary arranged
 -- scenes retain their existing lane-ownership semantics.
 for trackId,regions in pairs(tracksWithRegions)do
  table.sort(regions,function(x,y)return x.startBar<y.startBar end)
  for index=1,captureLimit do
   local a=arrangements[index]
   if a._capturedSource then
    local cursor,finish=a.startBar,a.startBar+a.bars
    local function addGap(right)
     if cursor<right then
      local offset=a.sourceOffsetBeats+M.quarterBeatsBetweenBars(p,a.startBar,cursor)
      arrangements[#arrangements+1]={id=a.id,sceneId=a.sceneId,startBar=cursor,bars=right-cursor,patternOverrides=a.patternOverrides,
       sourceOffsetBeats=offset,_capturedSource=true,_capturedLane=true,_onlyTrackId=trackId}
     end
    end
    for _,r in ipairs(regions)do
     if r.startBar>=finish then break end
     if r.startBar+r.bars>cursor then
      addGap(r.startBar)
      cursor=math.min(finish,r.startBar+r.bars)
      if cursor>=finish then break end
     end
    end
    addGap(finish)
   end
  end
 end
 table.sort(arrangements,function(a,b)if(a.startBar or 0)==(b.startBar or 0)then return tostring(a.id or"")<tostring(b.id or"")end;return(a.startBar or 0)<(b.startBar or 0)end);local arrangementTotal=math.max(1,#arrangements);local workUnits=0
 local function checkpoint(stage,progress)if not yieldFn then return true end;return yieldFn(stage,clamp(tonumber(progress)or 0,0,1))~=false end
 local function tick(ai)workUnits=workUnits+1;if yieldFn and workUnits>=64 then workUnits=0;return checkpoint("analysis_events",.75*clamp(((ai or 1)-.5)/arrangementTotal,0,1))end;return true end
 local frozenAdded={}
 for ai,a in ipairs(arrangements) do
  local scene=sceneById(p,a.sceneId);local sectionBars=a.bars or (scene and scene.bars) or 4;local sectionEndBar=(a.startBar or 0)+sectionBars;local sectionEnd=M.secondsAtBar(p,sectionEndBar)
  -- The short Play audition must not traverse notes in later scenes. Keep the
  -- full arrangement immutable; only limit preview event compilation.
  if (scene or a._trackRegion) and M.secondsAtBar(p,a.startBar or 0)<(duration or math.huge) then
   for _,tr in ipairs(p.tracks or {}) do
    local laneOwned=(not a._onlyTrackId)or tr.id==a._onlyTrackId;local baseBlocked=not a._trackRegion and not a._capturedLane and tracksWithRegions[tr.id]~=nil
    local audible=laneOwned and not baseBlocked and (probeTrackMix or (not tr.mute and (not anySolo or tr.solo)))
    if audible and tr.frozen and tr.freezeCache then
     if probeTrackMix then return true end
     if not frozenAdded[tr.id] then events[#events+1]={time=0,track=tr,kind="frozen",sample=tr.freezeCache,velocity=1,pitch=0};frozenAdded[tr.id]=true end
    elseif audible then
     local pat=patternById(tr,M.sectionPatternId(p,a,tr.id))
     if pat then
      local patQ=math.max(.25,(pat.steps or 16)/4);local totalQ=M.quarterBeatsBetweenBars(p,a.startBar or 0,sectionEndBar);local sourceOffsetQ=math.max(0,tonumber((a._region or a).sourceOffsetBeats)or 0)
      local loopStart=math.floor(sourceOffsetQ/patQ)
      local resume=a._capturedSource and sourceOffsetQ>0
      local beatSeconds=60/M.bpmAtBar(p,a.startBar or 0)
      local priorSamples,lastChoke={},{}
      local release=(tr.synth and tr.synth.env and tr.synth.env.release) or M.SYNTH_PRESETS.INIT.env.release
      if resume then
       -- Long one-shots and looping samples can survive multiple pattern
       -- iterations, but cannot predate the current rendered scene.
       local longest=0
       for _,note in ipairs(pat.notes or{})do longest=math.max(longest,(note.length or 1)+release/beatSeconds)end
       loopStart=math.max(0,math.floor((sourceOffsetQ-longest)/patQ))
       for _,lane in ipairs(pat.lanes or{})do if lane.sample and lane.sample~="" then loopStart=0;break end end
      end
      local loopEnd=math.max(loopStart,math.ceil((sourceOffsetQ+totalQ)/patQ)-1)
      -- A split can bisect a rolled hit or an early nudge from the next
      -- pattern. Visit the adjacent source iterations and keep only sub-hits
      -- inside this section. The original end prevents a new final pickup.
      if type(a.gridSourceEndBeats)=="number" then
       loopStart=math.max(0,loopStart-1)
       loopEnd=math.max(loopEnd,math.min(loopEnd+1,math.ceil(a.gridSourceEndBeats/patQ)-1))
      end
      if a._trackRegion and a._loop==false then loopStart,loopEnd=0,0 end
      for loop=loopStart,loopEnd do
       local baseQ=loop*patQ-sourceOffsetQ
       local anyLaneSolo=false;for _,lane in ipairs(pat.lanes or{})do if lane.solo and not lane.mute then anyLaneSolo=true break end end
       for _,lane in ipairs(pat.lanes or {}) do
        if not lane.mute and(not anyLaneSolo or lane.solo)then
        local len=math.max(1,math.min(64,lane.length or pat.steps or 16));local laneQ=len/4
        local laneLoops=math.max(1,math.ceil(patQ/laneQ))
        local carry=lane.cycleMode=="CONTINUE"
        local firstCycle=carry and math.floor(loop*patQ/laneQ) or 0
        local lastCycle=carry and math.ceil((loop+1)*patQ/laneQ)-1 or laneLoops-1
        for ll=firstCycle,lastCycle do
         local laneBaseQ=(carry and -sourceOffsetQ or baseQ)+ll*laneQ
         for si=1,len do
          if tick(ai)==false then return nil,"cancelled" end
          local step=lane.steps and lane.steps[si]
          -- Own the nominal grid position before applying groove, nudge or rolls.
          local position=laneBaseQ+(si-1)/4
          if position>=baseQ and position<baseQ+patQ and step and step.on and (step.probability or 1)>0 then
           local cycle=(carry and ll or loop*laneLoops+ll)+1;local ident=table.concat({p.id,tr.id,lane.id,loop,ll,si},":");local prob=clamp(step.probability or 1,0,1)
           if M.stepConditionAllows(step,cycle,p.projectSettings and p.projectSettings.fillMode==true) and (prob>=1 or hash01(ident)<=prob) then
            local swing=(si%2==0) and (pat.swing or 0)*.125 or 0;local groove=((si-1)%4==1 or (si-1)%4==3) and (pat.groove or 0)*.04 or 0
            local human=(hash01(ident..":t")*2-1)*clamp(pat.timingHumanize or 0,0,1)*.08;local qoff=laneBaseQ+(si-1)/4+swing+groove+(step.nudge or 0)/4+human
            if (qoff>=0 or ((resume or a.gridSourceEndBeats) and qoff+sourceOffsetQ>=0)) and qoff<totalQ then
             local reps=math.max(1,math.min(8,math.max(step.retrigger or 1,step.roll or 1)));local subQ=.25/reps
             for rr=1,reps do local qq=qoff+(rr-1)*subQ;if (qq>=0 or resume) and qq<totalQ then local bar=M.barAfterQuarterBeats(p,a.startBar or 0,math.max(qq,0));local et=M.secondsAtBar(p,bar);if et<sectionEnd and et<(duration or math.huge) then
              local age=qq<0 and -qq*beatSeconds or nil
              local gateQ=math.max(.0625,tonumber(step.length)or 1)*.25
              local group=lane.choke
              if resume and qq<=0 and group and group~="" then lastChoke[group]=math.max(lastChoke[group] or -math.huge,qq) end
              if not age or sampleStillPlaying(lane.sample,lane.sampler or{},(step.pitch or 0)+(tonumber(step.locks and step.locks.pitch)or 0),age,gateQ*beatSeconds) then
              if probeTrackMix and not age then return true end
              local vh=(hash01(ident..":v"..rr)*2-1)*clamp(pat.velocityHumanize or 0,0,1)*.15;local regionGain=1;if a._region then local elapsed=math.max(0,tonumber(a._region.fadeInElapsedBars)or 0);local beyond=math.max(0,tonumber(a._region.fadeOutRemainingBars)or 0);local relBar=elapsed+math.max(0,bar-(a.startBar or 0));local left=beyond+math.max(0,sectionEndBar-bar);regionGain=clamp(a._region.gain or 1,0,2);local originalSpan=sectionBars+elapsed+beyond;local fi=clamp(a._region.fadeInBars or 0,0,originalSpan);local fo=clamp(a._region.fadeOutBars or 0,0,originalSpan);if fi>0 then regionGain=regionGain*clamp(relBar/fi,0,1)end;if fo>0 then regionGain=regionGain*clamp(left/fo,0,1)end end;local vel=clamp(((step.velocity or .9)+(step.accent and .1 or 0)+vh)*regionGain,0,1.5)
              local endt=M.secondsAtBar(p,M.barAfterQuarterBeats(p,bar,gateQ))
              if a._capturedSource then endt=math.min(endt,sectionEnd)end
              local target=age and priorSamples or events
              target[#target+1]={time=et,track=tr,kind="sample",audioOnly=age~=nil,voiceOffsetSeconds=age,sourceNoteSeconds=age and gateQ*beatSeconds,stopAt=a._capturedSource and sectionEnd or nil,captureSectionId=a._capturedSource and a.id or nil,sample=lane.sample,velocity=vel,pitch=step.pitch or 0,choke=lane.choke,retrigger=reps,length=math.max(.01,endt-et),sampler=deepcopy(lane.sampler or {}),laneId=lane.id,step=si,locks=deepcopy(step.locks or{})}
              end
             end end end
            end
           end
          end
         end
        end
        end
       end
       for _,note in ipairs(pat.notes or {}) do
        if tick(ai)==false then return nil,"cancelled" end
        local qoff=baseQ+(note.start or 0)
        local lengthQ=note.length or 1
        local prior=resume and qoff<0 and qoff+sourceOffsetQ>=0
        local held=prior and qoff+lengthQ>1e-9
        local released=prior and not held and (qoff+lengthQ)*beatSeconds+release>1e-9
        if (qoff>=0 or held or released) and qoff<totalQ then
         local bar=M.barAfterQuarterBeats(p,a.startBar or 0,math.max(0,qoff))
         local et=M.secondsAtBar(p,bar)
         if et<sectionEnd and et<(duration or math.huge) then
         if probeTrackMix and not released then return true end
         local elapsed,originalLength
         if held or released then
          local secondsPerQuarter=60/M.bpmAtBar(p,bar)
          elapsed=-qoff*secondsPerQuarter
          originalLength=lengthQ*secondsPerQuarter
         end
         local en=M.secondsAtBar(p,M.barAfterQuarterBeats(p,bar,math.max(0,lengthQ+(prior and qoff or 0))))
         if a._capturedSource then en=math.min(en,sectionEnd)end;local ident=table.concat({p.id,tr.id,tostring(a.gridSeedSectionId or a.id or a.startBar or 0),loop,tostring(note.id or qoff)},":");local regionGain=1;if a._region then local elapsed=math.max(0,tonumber(a._region.fadeInElapsedBars)or 0);local beyond=math.max(0,tonumber(a._region.fadeOutRemainingBars)or 0);local relBar=elapsed+math.max(0,bar-(a.startBar or 0));local left=beyond+math.max(0,sectionEndBar-bar);regionGain=clamp(a._region.gain or 1,0,2);local originalSpan=sectionBars+elapsed+beyond;local fi=clamp(a._region.fadeInBars or 0,0,originalSpan);local fo=clamp(a._region.fadeOutBars or 0,0,originalSpan);if fi>0 then regionGain=regionGain*clamp(relBar/fi,0,1)end;if fo>0 then regionGain=regionGain*clamp(left/fo,0,1)end end;local noteVel=clamp((note.velocity or .8)*regionGain,0,1.5);local multisample=M.multisamplerEvent(tr,note.pitch or 60,noteVel,ident)
         if not released or not multisample then
          if probeTrackMix then return true end
          events[#events+1]={time=et,track=tr,kind=released and "release" or "note",audioOnly=released or nil,voiceOffsetSeconds=elapsed,sourceNoteSeconds=originalLength,stopAt=a._capturedSource and sectionEnd or nil,captureSectionId=a._capturedSource and a.id or nil,pitch=note.pitch or 60,velocity=noteVel,length=held and (en-et) or math.max(.01,en-et),noteId=note.id,expression=deepcopy(note.expression or{}),multisample=multisample} end end end
       end
      end
      for _,e in ipairs(priorSamples)do
       local latest=e.choke and lastChoke[e.choke]
       if not latest or e.voiceOffsetSeconds<=-latest*beatSeconds then
        if probeTrackMix then return true end
        events[#events+1]=e
       end
      end
     end
    end
   end
  end
  if yieldFn and not checkpoint("analysis_events",.75*clamp(ai/arrangementTotal,0,1))then return nil,"cancelled"end
 end
 -- Audio clips are timeline-native, non-destructive sample events. They use the
 -- same track/bus/effect path as sequenced samples but are bounded by their
 -- arrangement length even when LOOP is enabled.
 for ci,c in ipairs(p.audioClips or{})do
  local tr=trackById(p,c.trackId);local audible=not c.muted and tr and (probeTrackMix or (not tr.mute and (not anySolo or tr.solo)))
  if audible and c.sample and c.sample~=""then
   local st=M.secondsAtBar(p,math.max(0,tonumber(c.startBar)or 0));local en=M.secondsAtBar(p,math.max(0,(tonumber(c.startBar)or 0)+math.max(.25,tonumber(c.bars)or 1)))
   if st<(duration or math.huge)and en>st then
    if probeTrackMix then return true end
    local src=M.audioClipSourceInfo(p,c);local tsi=src.tempo;local pi=src.pitch or{};local clipSample=src.path;local bakedPitch=pi.needed and pi.ready
    events[#events+1]={time=st,track=tr,kind="sample",sample=clipSample,velocity=clamp(c.gain or .9,0,1.5),pitch=0,length=math.max(.01,en-st),chokeEnd=en,audioClipId=c.id,tempoSync=tsi,warp=src.warp,pitchEdit=pi,sampler={start=clamp(c.start or 0,0,.999),finish=clamp(c.finish or 1,.001,1),normalize=c.normalize==true,reverse=c.reverse==true,fadeIn=clamp(c.fadeIn or 0,0,5),fadeOut=clamp(c.fadeOut or 0,0,5),pitch=bakedPitch and 0 or clamp(c.pitch or 0,-24,24),tune=bakedPitch and 0 or clamp(c.tune or 0,-100,100),mode=c.loop and"LOOP"or"ONE SHOT"}}
   end
  end
  if yieldFn and ci%16==0 and not checkpoint("analysis_events",.75)then return nil,"cancelled"end
 end
 if probeTrackMix then return false end
 local function eventLess(x,y)if x.time==y.time then return tostring(x.track and x.track.id)<tostring(y.track and y.track.id)end;return x.time<y.time end
 if yieldFn and #events>1 then
  -- Bottom-up merge sort keeps large arrangements cancellable.  Native table.sort
  -- is intentionally retained for synchronous callers because it is faster when
  -- frame-budget yielding is not required.
  local src,dst=events,{};local width=1;local n=#events;local pass=0;local passes=math.max(1,math.ceil(math.log(n)/math.log(2)))
  while width<n do
   pass=pass+1;local writes=0
   for left=1,n,width*2 do
    local mid=math.min(left+width-1,n);local right=math.min(left+width*2-1,n);local i,j,k=left,mid+1,left
    while i<=mid or j<=right do
     if j>right or(i<=mid and eventLess(src[i],src[j]))then dst[k]=src[i];i=i+1 else dst[k]=src[j];j=j+1 end;k=k+1;writes=writes+1
     if writes>=128 then writes=0;local frac=((pass-1)+(k-1)/math.max(1,n))/passes;if not checkpoint("analysis_sort",.75+.20*clamp(frac,0,1))then return nil,"cancelled"end end
    end
   end
   src,dst=dst,src;width=width*2
   if not checkpoint("analysis_sort",.75+.20*clamp(pass/passes,0,1))then return nil,"cancelled"end
  end
  events=src
 else
  if yieldFn and not checkpoint("analysis_sort",.95)then return nil,"cancelled"end
  table.sort(events,eventLess)
 end
 local chokeLast={};for ei,e in ipairs(events)do if yieldFn and ei%128==0 and not checkpoint("analysis_chokes",.95+.05*clamp(ei/math.max(1,#events),0,1))then return nil,"cancelled"end;if e.kind=="sample" and e.choke and e.choke~="" then local key=tostring(e.track and e.track.id)..":"..tostring(e.choke);local prev=chokeLast[key];if prev and e.time>prev.time then prev.chokeEnd=e.time end;chokeLast[key]=e end end
 return events
end
function M.projectEvents(p,opts) opts=opts or{};return buildEvents(p,M.duration(p),opts.yieldFn) end

-- Fast, non-rendering project qualification used before export/publish and by the
-- studio diagnostics page.  This intentionally checks references and audible
-- content that the lightweight schema validator cannot prove on its own.
function M.preflight(p,opts)
 opts=opts or{};local report={ok=false,errors={},warnings={},stats={}}
 local function err(msg) report.errors[#report.errors+1]=tostring(msg) end
 local function warn(msg) report.warnings[#report.warnings+1]=tostring(msg) end
 local valid,why=M.validate(p);if not valid then err(why or "Project validation failed");return report end
 local tracks=p.tracks or {};local scenes=p.scenes or {};local arrangement=p.arrangement or {};local audioClips=p.audioClips or{}
 local duration=M.duration(p);local missing=M.missingAssets(p)
 report.stats.tracks=#tracks;report.stats.scenes=#scenes;report.stats.sections=#arrangement;report.stats.audioClips=#audioClips;report.stats.duration=duration;report.stats.missingAssets=#missing
 if #tracks==0 then err("Project has no tracks") end
 if #arrangement==0 and #audioClips==0 then err("Arrangement is empty") end
 if duration<=0 then err("Song duration is zero") end
 if #missing>0 then err("Missing asset: "..tostring(missing[1]));if #missing>1 then warn(tostring(#missing).." assets are missing") end end
 local sceneIds={};for _,sc in ipairs(scenes)do if sceneIds[sc.id]then err("Duplicate scene id: "..tostring(sc.id))end;sceneIds[sc.id]=true end
 for _,a in ipairs(arrangement)do if not sceneIds[a.sceneId]then err("Arrangement references a missing scene")break end;if (tonumber(a.bars)or 0)<=0 then err("Arrangement contains a zero-length section")break end end
 local ids={};local duplicate=nil;local function take(id,label)if not id or id==""then err("Missing "..label.." id");return end;if ids[id]then duplicate=duplicate or id else ids[id]=label end end
 for _,tr in ipairs(tracks)do take(tr.id,"track");for _,pat in ipairs(tr.patterns or{})do take(pat.id,"pattern");for _,lane in ipairs(pat.lanes or{})do take(lane.id,"lane")end;for _,n in ipairs(pat.notes or{})do take(n.id,"note")end end end
 if duplicate then err("Duplicate project id: "..tostring(duplicate)) end
 local eventCount=tonumber(opts.eventCount)
 if eventCount==nil and not opts.deferEvents then local events={};local okEvents,e=pcall(M.projectEvents,p);if okEvents and type(e)=="table"then events=e;eventCount=#events else err("Project event compilation failed");eventCount=0 end end
 report.stats.events=eventCount;report.stats.eventsDeferred=opts.deferEvents==true
 if (#arrangement>0 or #audioClips>0) and eventCount~=nil and eventCount==0 and not M._capturedDelayPlan(p,44100,nil,nil,true) then err("Timeline contains no audible events") end
 local audible=false;for _,tr in ipairs(tracks)do if not tr.mute then audible=true;break end end;if #tracks>0 and not audible then err("All tracks are muted") end
 if #(p.lightshow and p.lightshow.cues or{})==0 then warn("Lightshow has no authored cues; publishing will generate one") end
 if not p.analysis or p.analysis.authoritative~=true then warn("Analysis will be rebuilt before publishing") end
 report.ok=#report.errors==0;return report
end
function M.preflightSummary(p,opts)
 local r=M.preflight(p,opts);if r.ok then if r.stats.eventsDeferred then return string.format("READY TO CHECK: %d TRK / %d SEC",r.stats.tracks or 0,r.stats.sections or 0),r end;return string.format("READY: %d TRK / %d SEC / %d EVT",r.stats.tracks or 0,r.stats.sections or 0,r.stats.events or 0),r end
 return "BLOCKED: "..tostring(r.errors[1] or "unknown project error"),r
end
function M.newPreflightJob(p)
 if type(p)~="table"then return nil,"Project required"end
 local sourceSerial=tonumber(p._changeSerial)or 0;local q=M._copyLiveProject(p);q._autosaveClock=nil
 local labels={analysis_events="CHECKING ARRANGEMENT",analysis_sort="SORTING SONG EVENTS",analysis_chokes="CHECKING CHOKE GROUPS"}
 local J={state="ready",progress=0,stage="analysis_events",stageLabel=labels.analysis_events,result=nil,error=nil,cancelled=false,projectSerial=sourceSerial}
 J.co=coroutine.create(function()
  local events,e=buildEvents(q,M.duration(q),function(stage,progress)
   J.stage=stage or"analysis_events";J.stageLabel=labels[J.stage]or"CHECKING ARRANGEMENT";J.progress=.92*clamp(tonumber(progress)or 0,0,1);coroutine.yield(J.progress);return not J.cancelled
  end)
  if not events then return nil,e or"Project event compilation failed"end;if J.cancelled then return nil,"cancelled"end
  J.stage="checks";J.stageLabel="CHECKING PROJECT";J.progress=.96;coroutine.yield(J.progress);if J.cancelled then return nil,"cancelled"end
  local r=M.preflight(q,{eventCount=#events})
  if(tonumber(p._changeSerial)or 0)~=sourceSerial then return nil,"Project changed during preflight; check again"end
  J.stage="done";J.stageLabel=r.ok and"PROJECT READY"or"PROJECT BLOCKED";return r
 end)
 function J:update(blocks)
  if self.state=="done"or self.state=="error"or self.state=="cancelled"then return self.state end;if self.cancelled then self.state="cancelled";return self.state end;self.state="checking";blocks=math.max(1,math.floor(tonumber(blocks)or 1))
  for _=1,blocks do if coroutine.status(self.co)=="dead"then break end;local ok,a,b=coroutine.resume(self.co);if not ok then self.error=tostring(a);self.state="error";return self.state end;if coroutine.status(self.co)=="dead"then if a then self.result=a;self.progress=1;self.state="done"else self.error=tostring(b or"preflight failed");self.state=self.cancelled and"cancelled"or"error"end;return self.state else self.progress=tonumber(a)or self.progress end end;return self.state
 end
 function J:cancel()if self.state=="done"or self.state=="error"or self.state=="cancelled"then return self.state end;self.cancelled=true;if coroutine.status(self.co)=="suspended"then pcall(coroutine.resume,self.co)end;self.state="cancelled";return self.state end
 return J
end
local function baseOscillator(w,phase,shape)
 local cyc=(phase/(math.pi*2))%1
 if w=="square"then return cyc<.5 and 1 or-1 elseif w=="pulse"then return cyc<clamp(tonumber(shape)or.5,.05,.95)and 1 or-1 elseif w=="triangle"then return 2*math.abs(2*cyc-1)-1 elseif w=="sine"then return math.sin(phase)else return 2*cyc-1 end
end
local function oscillator(w,phase,shape)
 if w~="wavetable"then return baseOscillator(w,phase,shape)end
 local pos=clamp(tonumber(shape)or.5,0,1)*3;local at=math.min(2,math.floor(pos));local f=pos-at;local waves={"sine","triangle","saw","square"};local a=baseOscillator(waves[at+1],phase,.5);local b=baseOscillator(waves[at+2],phase,.5);return a+(b-a)*f
end
local function lfoOscillator(lfo,t)
 lfo=lfo or{};local shape=tostring(lfo.shape or"SINE"):upper();local ph=2*math.pi*((tonumber(lfo.rate)or 1)*t+(tonumber(lfo.phase)or 0))
 if shape=="TRIANGLE"then return baseOscillator("triangle",ph,.5)elseif shape=="SQUARE"then return baseOscillator("square",ph,.5)elseif shape=="SAW"then return baseOscillator("saw",ph,.5)end
 return math.sin(ph)
end
local function modEnvelopeValue(me,t,noteLen)
 me=me or{};t=math.max(0,tonumber(t)or 0);noteLen=math.max(0,tonumber(noteLen)or 0);local a=math.max(0,tonumber(me.attack)or.005);local d=math.max(.001,tonumber(me.decay)or.18);local s=clamp(tonumber(me.sustain)or 0,0,1);local r=math.max(.01,tonumber(me.release)or.22)
 if t<a then return t/math.max(.001,a)elseif t<a+d then return 1-(1-s)*((t-a)/d)elseif t>noteLen then return s*math.max(0,1-(t-noteLen)/r)end;return s
end
local function oscillatorInteraction(sy,a,b)
 local it=sy and sy.interaction or{};local amount=clamp(tonumber(it.amount)or 0,0,1);local mode=tostring(it.mode or"MIX"):upper();local normal=a+b;if amount<=0 or mode=="MIX"then return normal end;local cross=normal;if mode=="RING"then cross=2*a*b elseif mode=="AM"then cross=a*(1+b)+b*.25 end;return normal*(1-amount)+cross*amount
end
local METRO_CACHE={}
function M.metronomeSettings(p)
 p.metronome=p.metronome or{enabled=true,countIn=true};if p.metronome.enabled==nil then p.metronome.enabled=true end;if p.metronome.countIn==nil then p.metronome.countIn=true end;return p.metronome
end

M.RECORD_TARGETS={"AUTO","NOTES","PADS","PERFORMANCE","AUTOMATION","AUDIO"}
function M.recordSettings(p)
 if not p then return nil end
 p.recordSettings=p.recordSettings or{};local r=p.recordSettings;local allowed={AUTO=true,NOTES=true,PADS=true,PERFORMANCE=true,AUTOMATION=true,AUDIO=true};local target=tostring(r.target or"AUTO"):upper();r.target=allowed[target]and target or"AUTO"
 r.countInBars=clamp(math.floor(tonumber(r.countInBars)or 1),0,4);r.preRollBars=clamp(math.floor(tonumber(r.preRollBars)or 0),0,8);r.punchEnabled=r.punchEnabled==true;r.punchInBar=math.max(0,tonumber(r.punchInBar)or 0);r.punchOutBar=math.max(r.punchInBar+.25,tonumber(r.punchOutBar)or(r.punchInBar+4));r.loopTakes=r.loopTakes~=false;r.retrospective=r.retrospective~=false;return r
end
function M.setRecordTarget(p,target)
 local r=M.recordSettings(p);if not r then return nil end;target=tostring(target or"AUTO"):upper();local ok=false;for _,v in ipairs(M.RECORD_TARGETS)do if v==target then ok=true break end end;if not ok then return nil,"Unsupported record target"end;if r.target~=target then snapshot(p,"Record Target");r.target=target;p.dirty=true end;return target
end
function M.armedTracks(p)
 local out={};for _,tr in ipairs(p and p.tracks or{})do if tr.arm==true then out[#out+1]=tr end end;return out
end
function M.setTrackArm(p,trackId,on,exclusive)
 local target=trackById(p,trackId);if not target then return nil,"Track not found"end;on=on~=false;snapshot(p,"Track Arm")
 if exclusive then for _,tr in ipairs(p.tracks or{})do tr.arm=false end end;target.arm=on;p.dirty=true;return target.arm
end
function M.setTrackMonitor(p,trackId,mode)
 local target=trackById(p,trackId);if not target then return nil,"Track not found"end;mode=tostring(mode or"AUTO"):upper();if mode~="AUTO"and mode~="IN"and mode~="OFF"then return nil,"Invalid monitor mode"end;snapshot(p,"Track Monitor");target.monitor=mode;p.dirty=true;return mode
end
function M.setRecordRange(p,values)
 local r=M.recordSettings(p);if not r then return nil end;values=values or{};snapshot(p,"Record Setup")
 if values.countInBars~=nil then r.countInBars=clamp(math.floor(tonumber(values.countInBars)or r.countInBars),0,4)end
 if values.preRollBars~=nil then r.preRollBars=clamp(math.floor(tonumber(values.preRollBars)or r.preRollBars),0,8)end
 if values.punchEnabled~=nil then r.punchEnabled=values.punchEnabled==true end
 if values.punchInBar~=nil then r.punchInBar=math.max(0,tonumber(values.punchInBar)or r.punchInBar)end
 if values.punchOutBar~=nil then r.punchOutBar=math.max(r.punchInBar+.25,tonumber(values.punchOutBar)or r.punchOutBar)end
 if values.loopTakes~=nil then r.loopTakes=values.loopTakes~=false end
 if values.retrospective~=nil then r.retrospective=values.retrospective~=false end
 p.dirty=true;return r
end
M.AUTOMATION_MODES={"READ","TOUCH","LATCH","WRITE"}
function M.automationSettings(p)
 if not p then return nil end;p.automationSettings=p.automationSettings or{};local a=p.automationSettings;local mode=tostring(a.mode or"TOUCH"):upper();a.mode=({READ=true,TOUCH=true,LATCH=true,WRITE=true})[mode]and mode or"TOUCH";a.thinMs=clamp(math.floor(tonumber(a.thinMs)or 80),20,500);a.touchReturnMs=clamp(math.floor(tonumber(a.touchReturnMs)or 250),0,2000);return a
end
function M.setAutomationMode(p,mode)
 local a=M.automationSettings(p);if not a then return nil end;mode=tostring(mode or"TOUCH"):upper();local ok=false;for _,v in ipairs(M.AUTOMATION_MODES)do if v==mode then ok=true break end end;if not ok then return nil,"Unsupported automation mode"end;if a.mode~=mode then snapshot(p,"Automation Mode");a.mode=mode;p.dirty=true end;return mode
end
function M.setAutomationWriteOptions(p,values)
 local a=M.automationSettings(p);if not a then return nil end;values=values or{};snapshot(p,"Automation Setup");if values.thinMs~=nil then a.thinMs=clamp(math.floor(tonumber(values.thinMs)or a.thinMs),20,500)end;if values.touchReturnMs~=nil then a.touchReturnMs=clamp(math.floor(tonumber(values.touchReturnMs)or a.touchReturnMs),0,2000)end;p.dirty=true;return a
end
function M.metronomeSoundData(accent)
 if not(love and love.sound and love.sound.newSoundData)then return nil,"Audio runtime unavailable"end
 local key=accent and "accentPCM" or "beatPCM";if METRO_CACHE[key] then return METRO_CACHE[key] end
 local rate=44100;local dur=accent and .07 or .045;local frames=math.max(1,math.floor(rate*dur));local ok,sd=pcall(love.sound.newSoundData,frames,rate,16,1);if not ok or not sd then return nil,"Metronome SoundData creation failed"end
 local freq=accent and 1760 or 1175;for i=0,frames-1 do local t=i/rate;local env=math.exp(-t*(accent and 58 or 72));local body=math.sin(2*math.pi*freq*t)+.28*math.sin(2*math.pi*freq*2.01*t);local tick=(i<math.floor(rate*.0015))and(1-i/math.max(1,math.floor(rate*.0015)))or 0;local v=clamp((body*.34+tick*.55)*env,-1,1);pcall(sd.setSample,sd,i,v)end
 METRO_CACHE[key]=sd;return sd
end
function M.newMetronomeSource(accent)
 if not(love and love.audio and love.audio.newSource)then return nil,"Audio runtime unavailable"end
 local key=accent and"accent"or"beat";local cached=METRO_CACHE[key];if cached then if cached.clone then local ok,c=pcall(cached.clone,cached);if ok and c then return c end end;return cached end
 local sd,e=M.metronomeSoundData(accent);if not sd then return nil,e end
 local oks,src=pcall(love.audio.newSource,sd,"static");if not oks or not src then return nil,"Metronome source creation failed"end;METRO_CACHE[key]=src;if src.clone then local okc,c=pcall(src.clone,src);if okc and c then return c end end;return src
end
function M.playMetronome(accent,volume)
 local src,e=M.newMetronomeSource(accent);if not src then return nil,e end;if src.stop then pcall(src.stop,src)end;if src.setVolume then pcall(src.setVolume,src,clamp(volume==nil and .72 or volume,0,1))end;local ok,why=pcall(src.play,src);if not ok then return nil,why end;return true
end
function M.newSynthSource(track,pitch,duration)
 if not (love and love.sound and love.sound.newSoundData and love.audio and love.audio.newSource) then
  return nil,"Audio synthesis unavailable"
 end
 local sy=M.normalizeSynth(deepcopy((track and track.synth) or defaultSynth()))
 pitch=tonumber(pitch) or 60;duration=clamp(duration or .75,.1,3)
 local rate=44100;local release=sy.env.release or .2;local frames=math.floor((duration+release)*rate)
 local channels=2;local ok,sd=pcall(love.sound.newSoundData,frames,rate,16,channels);if not ok or not sd then channels=1;ok,sd=pcall(love.sound.newSoundData,frames,rate,16,channels) end;if not ok or not sd then return nil,"SoundData creation failed" end
 local fs={lLow=0,lBand=0,rLow=0,rBand=0}
 local function filt(x,prefix,cut)
  local resonance=clamp((sy.filter and sy.filter.resonance) or 0,0,.95);local ff=math.min(.99,2*math.sin(math.pi*cut/rate));local damp=math.max(.08,1-resonance*.92)
  local lk=prefix.."Low";local bk=prefix.."Band";local low=fs[lk] or 0;local band=fs[bk] or 0;low=low+ff*band;local high=x-low-damp*band;band=band+ff*high;fs[lk],fs[bk]=low,band
  local typ=tostring((sy.filter and sy.filter.type) or "lowpass"):lower();if typ=="highpass" then return high elseif typ=="bandpass" then return band else return low end
 end
 for i=0,frames-1 do
  local t=i/rate;local env
  if t<(sy.env.attack or .005) then env=t/math.max(.001,sy.env.attack or .005)
  elseif t<(sy.env.attack or .005)+(sy.env.decay or .12) then local f=(t-(sy.env.attack or .005))/math.max(.001,sy.env.decay or .12);env=1-(1-(sy.env.sustain or .68))*f
  elseif t>duration then env=(sy.env.sustain or .68)*math.max(0,1-(t-duration)/math.max(.01,release)) else env=sy.env.sustain or .68 end
  local lfo=sy.lfo or {};local lv=lfoOscillator(lfo,t);local me=sy.modEnv or{};local mv=modEnvelopeValue(me,t,duration);local pitchLfo=(tonumber(lfo.pitch)or 0)*12*lv;local pitchEnv=(tonumber(me.pitch)or 0)*12*mv;local freq=440*2^((pitch+pitchLfo+pitchEnv-69)/12);local ph=2*math.pi*freq*t;local o1,o2=sy.osc1 or{},sy.osc2 or{}
  local p1=ph*2^(((o1.octave or 0)*12+(o1.semitone or 0)+(o1.fine or 0)/100)/12);local p2=ph*2^(((o2.octave or 0)*12+(o2.semitone or 0)+(o2.fine or 0)/100)/12);local shape1=o1.wave=="pulse"and clamp((o1.pulseWidth or.5)+(tonumber(lfo.osc1)or 0)*.45*lv+(tonumber(me.osc1)or 0)*.45*mv,.05,.95)or clamp((o1.wavetable or.5)+(tonumber(lfo.osc1)or 0)*.5*lv+(tonumber(me.osc1)or 0)*.5*mv,0,1);local shape2=o2.wave=="pulse"and clamp((o2.pulseWidth or.5)+(tonumber(lfo.osc2)or 0)*.45*lv+(tonumber(me.osc2)or 0)*.45*mv,.05,.95)or clamp((o2.wavetable or.5)+(tonumber(lfo.osc2)or 0)*.5*lv+(tonumber(me.osc2)or 0)*.5*mv,0,1);local fm=sy.fm or{};local fmIndex=(fm.index or 0)*math.max(0,1+(tonumber(lfo.fm)or 0)*lv+(tonumber(me.fm)or 0)*mv);if fm.enabled and fmIndex>0 then p1=p1+oscillator(o2.wave or"sine",ph*(fm.ratio or 2),shape2)*fmIndex end
  local oa=oscillator(o1.wave or"saw",p1,shape1)*(o1.level or .8);local ob=oscillator(o2.wave or"saw",p2,shape2)*(o2.level or .55);local center=oscillatorInteraction(sy,oa,ob)
  local vl,vr=center,center
  if sy.supersaw and sy.supersaw.enabled then
   local sl,sr=0,0;local voices=math.max(1,math.min(9,sy.supersaw.voices or 7));local spread=clamp(sy.supersaw.spread or .72,0,1)
   for qv=1,voices do local frac=voices==1 and 0 or ((qv-1)/(voices-1)-.5)*2;local cents=frac*(sy.supersaw.detune or 16);local sv=oscillator("saw",ph*2^(cents/1200));local pan=frac*spread;sl=sl+sv*math.sqrt((1-pan)*.5);sr=sr+sv*math.sqrt((1+pan)*.5) end
   vl=(center+sl/math.max(1,voices))*.5;vr=(center+sr/math.max(1,voices))*.5
  end
  local ampDepth=tonumber(lfo.amp)or 0;if ampDepth~=0 then local ag=1-ampDepth+ampDepth*((lv+1)*.5);vl,vr=vl*ag,vr*ag end;local envAmp=tonumber(me.amp)or 0;if envAmp~=0 then local ag=clamp(1+envAmp*(mv-1),0,2);vl,vr=vl*ag,vr*ag end;local panDepth=tonumber(lfo.pan)or 0;if panDepth~=0 then local pn=clamp(panDepth*lv,-1,1);vl,vr=vl*math.sqrt(1-pn),vr*math.sqrt(1+pn)end
  local cut=tonumber((sy.filter and sy.filter.cutoff) or 9000);local mod=tonumber(lfo.filter)or 0;if mod~=0 then cut=cut*(1+mod*lv)end;cut=clamp(cut,30,rate*.44)
  vl=filt(vl,"l",cut)*env*.55;vr=filt(vr,"r",cut)*env*.55
  local l=clamp(vl,-1,1);local r=clamp(vr,-1,1);if channels==2 then local setStereo=pcall(sd.setSample,sd,i,0,l);if not setStereo then pcall(sd.setSample,sd,i,(l+r)*.5) else pcall(sd.setSample,sd,i,1,r) end else pcall(sd.setSample,sd,i,(l+r)*.5) end
 end
 local oks,src=pcall(love.audio.newSource,sd,"static");if oks and src then return src end;return nil,"Synth source creation failed"
end

do
local function newMultisamplerEventSource(ev,velocity)
 if not ev then return nil,"No multisampler zone matches this note"end
 local sp=deepcopy(ev.sampler or{});sp.pitch=clamp((tonumber(sp.pitch)or 0)+(tonumber(ev.pitchOffset)or 0),-96,96);if tostring(sp.mode or"GATE"):upper()=="GATE"then sp.mode="ONE SHOT"end;local src,e=M.newSamplerSource(ev.sample,sp);if not src then return nil,e end;if src.setVolume then pcall(src.setVolume,src,clamp((tonumber(velocity)or .8)*(tonumber(ev.gain)or 1),0,1))end;return src,ev
end
function M.newMultisamplerSource(track,pitch,velocity,duration,eventIdentity)
 return newMultisamplerEventSource(M.multisamplerEvent(track,pitch,velocity,eventIdentity or("preview:"..tostring(pitch))),velocity)
end
function M.newMultisamplerZoneSource(track,zoneId,velocity)
 for _,zone in ipairs(M.multisamplerZones(track))do
  if zone.id==zoneId then return newMultisamplerEventSource(M._multisamplerZoneEvent(zone,zone.rootKey),velocity)end
 end
 return nil,"Selected multisampler zone is unavailable"
end
end

local function sampleValue(sm,pos,reverse,startFrame,endFrame,looped)
 local span=math.max(1,endFrame-startFrame+1);local rel=pos
 if looped then rel=rel%span elseif rel>=span then return nil end
 local fp=reverse and (endFrame-rel) or (startFrame+rel);local ip=math.floor(fp);if ip<1 or ip>sm.count then return nil end;local f=fp-ip
 local a=sm.L[ip] or 0;local b=sm.L[math.min(sm.count,ip+1)] or a;local c=sm.R[ip] or a;local d=sm.R[math.min(sm.count,ip+1)] or c;return a+(b-a)*f,c+(d-c)*f,rel/span
end

function M.newSamplerSource(rel,sampler)
 if not(love and love.sound and love.sound.newSoundData and love.audio and love.audio.newSource) then return nil,"Audio runtime unavailable" end
 local sm=decodeWav(rel);if not sm then return nil,"Sample unavailable" end;local sp=sampler or {};local pfL,pfR=0,0;local startN=clamp(sp.start or 0,0,.999);local endN=clamp(sp.finish or 1,startN+.001,1);local sf=math.max(1,math.floor(sm.count*startN));local ef=math.max(sf,math.min(sm.count,math.floor(sm.count*endN)));local semis=(sp.pitch or 0)+(sp.tune or 0)/100;local ratio=(sm.rate/M.RENDER_RATE)*2^(semis/12);local frames=math.max(1,math.floor((ef-sf+1)/ratio));local ok,sd=pcall(love.sound.newSoundData,frames,M.RENDER_RATE,16,2);if not ok or not sd then return nil,"SoundData creation failed" end;local norm=(sp.normalize and sm.peak and sm.peak>0) and math.min(4,.98/sm.peak) or 1
 for i=0,frames-1 do local l,r=sampleValue(sm,i*ratio,sp.reverse==true,sf,ef,false);if not l then l,r=0,0 end;local t=i/M.RENDER_RATE;local total=frames/M.RENDER_RATE;local env=1;if (sp.fadeIn or 0)>0 then env=math.min(env,t/math.max(.001,sp.fadeIn)) end;if (sp.fadeOut or 0)>0 then env=math.min(env,math.max(0,(total-t)/math.max(.001,sp.fadeOut))) end;local at=tonumber(sp.attack)or 0;local de=tonumber(sp.decay)or 0;local su=sp.sustain==nil and 1 or clamp(sp.sustain,0,1);local re=tonumber(sp.release)or 0;if at>0 and t<at then env=env*clamp(t/at,0,1)elseif de>0 and t<at+de then env=env*(1-(1-su)*clamp((t-at)/de,0,1))else env=env*su end;if re>0 and total-t<re then env=env*clamp((total-t)/re,0,1)end;if sp.filterCutoff and sp.filterCutoff<M.RENDER_RATE*.44 then local a=1-math.exp(-2*math.pi*clamp(sp.filterCutoff,40,M.RENDER_RATE*.44)/M.RENDER_RATE);pfL=pfL+a*(l-pfL);pfR=pfR+a*(r-pfR);l,r=pfL,pfR end;l=clamp(l*norm*env,-1,1);r=clamp(r*norm*env,-1,1);sd:setSample(i*2,l);sd:setSample(i*2+1,r) end
 local oks,src=pcall(love.audio.newSource,sd,"static");if oks and src then if tostring(sp.mode or "ONE SHOT"):upper()=="LOOP" and src.setLooping then pcall(src.setLooping,src,true) end;return src end;return nil,"Source creation failed"
end
local function dbgain(db) return 10^((tonumber(db) or 0)/20) end
local function log10(x) return math.log(math.max(tonumber(x) or 0,1e-300))/math.log(10) end
local function effectType(fx) return tostring(fx and fx.type or ""):lower() end
local function stateFor(states,key) local st=states[key];if not st then st={};states[key]=st end;return st end
-- A static track/bus has no per-sample gain/pan/send automation. Resolve
-- its exact gain constants once per PCM block and keep the original dynamic
-- path when any curve is present.
local function staticGain(automation,volume,pan)
 local a=automation or {};local v=a.volume;local pn=a.pan
 if (type(v)=="table" and #v>0) or (type(pn)=="table" and #pn>0) then return nil,nil end
 volume=clamp(volume,0,2);pan=clamp(pan,-1,1)
 return volume*math.sqrt((1-pan)*.5),volume*math.sqrt((1+pan)*.5)
end
local function staticSend(automation,sends)
 local a=automation or {};local rv=a.reverb;local dv=a.delay
 return not(type(rv)=="table" and #rv>0) and ((sends and sends.reverb) or 0) or nil,
        not(type(dv)=="table" and #dv>0) and ((sends and sends.delay) or 0) or nil
end
local function lowpassSample(x,st,key,cutoff,rate)
 cutoff=clamp(cutoff or 8000,20,rate*.45);local a=1-math.exp(-2*math.pi*cutoff/rate);local y=(st[key] or 0)+a*(x-(st[key] or 0));st[key]=y;return y
end
-- RC14: Track and bus effect controls are immutable inside a render snapshot.
-- Prepare nonlinear/one-pole constants once per render; always leave effect
-- state itself per sample, and retain the original unprepared fallback.
local function prepareEffectPair(fx,rate)
 local typ=effectType(fx);local m={typ=typ}
 if typ=="lowpass" or typ=="highpass" then
  local c=tonumber(fx.cutoff) or (typ=="lowpass" and 6500 or 180)
  m.coef=1-math.exp(-2*math.pi*clamp(c,20,rate*.45)/rate)
 elseif typ=="eq" then
  m.loCoef=1-math.exp(-2*math.pi*clamp(220,20,rate*.45)/rate)
  m.hiCoef=1-math.exp(-2*math.pi*clamp(4200,20,rate*.45)/rate)
  m.loGain=dbgain(fx.low or 0);m.midGain=dbgain(fx.mid or 0);m.hiGain=dbgain(fx.high or 0)
 elseif typ=="compressor" then
  m.attack=math.exp(-1/(rate*math.max(.001,tonumber(fx.attack) or .02)))
  m.release=math.exp(-1/(rate*math.max(.01,tonumber(fx.release) or .15)))
  m.threshold=tonumber(fx.threshold) or -10;m.ratio=math.max(1,tonumber(fx.ratio) or 2)
  m.makeup=tonumber(fx.makeup) or 0
 elseif typ=="distortion" then
  m.drive=math.max(.1,tonumber(fx.drive) or 1.5);m.den=math.max(.001,math.tanh(m.drive))
 elseif typ=="saturation" then
  m.drive=1+math.max(0,tonumber(fx.amount) or .5)*2;m.den=math.tanh(m.drive)
 elseif typ=="bitcrusher" then
  local bits=math.max(4,math.min(16,math.floor(tonumber(fx.bits) or 10)));m.levels=2^(bits-1)
 elseif typ=="chorus" then
  m.maxd=math.max(8,math.floor(rate*.035));m.rateHz=tonumber(fx.rate) or .7
  m.depth=clamp(fx.depth or .55,0,1);m.mix=clamp(fx.mix or .28,0,1)
  m.phaseStep=2*math.pi*m.rateHz/rate
 end
 return m
end
local function onePolePrepared(x,st,key,coef)
 local y=(st[key] or 0)+coef*(x-(st[key] or 0));st[key]=y;return y
end
local function processEffectPair(l,r,fx,st,rate,idx,prepared)
 local typ=prepared and prepared.typ or effectType(fx);local k=tostring(idx or 1)
 if typ=="lowpass" then local c=tonumber(fx.cutoff) or 6500;l=prepared and onePolePrepared(l,st,"lpL"..k,prepared.coef) or lowpassSample(l,st,"lpL"..k,c,rate);r=prepared and onePolePrepared(r,st,"lpR"..k,prepared.coef) or lowpassSample(r,st,"lpR"..k,c,rate)
 elseif typ=="highpass" then local c=tonumber(fx.cutoff) or 180;local ll=prepared and onePolePrepared(l,st,"hpL"..k,prepared.coef) or lowpassSample(l,st,"hpL"..k,c,rate);local rr=prepared and onePolePrepared(r,st,"hpR"..k,prepared.coef) or lowpassSample(r,st,"hpR"..k,c,rate);l=l-ll;r=r-rr
 elseif typ=="eq" then
  local lowL=prepared and onePolePrepared(l,st,"eqLoL"..k,prepared.loCoef) or lowpassSample(l,st,"eqLoL"..k,220,rate)
  local lowR=prepared and onePolePrepared(r,st,"eqLoR"..k,prepared.loCoef) or lowpassSample(r,st,"eqLoR"..k,220,rate)
  local hiBaseL=prepared and onePolePrepared(l,st,"eqHiL"..k,prepared.hiCoef) or lowpassSample(l,st,"eqHiL"..k,4200,rate)
  local hiBaseR=prepared and onePolePrepared(r,st,"eqHiR"..k,prepared.hiCoef) or lowpassSample(r,st,"eqHiR"..k,4200,rate)
  local highL=l-hiBaseL;local highR=r-hiBaseR;local midL=l-lowL-highL;local midR=r-lowR-highR
  local lo,mid,hi=prepared and prepared.loGain or dbgain(fx.low or 0),prepared and prepared.midGain or dbgain(fx.mid or 0),prepared and prepared.hiGain or dbgain(fx.high or 0)
  l=lowL*lo+midL*mid+highL*hi;r=lowR*lo+midR*mid+highR*hi
 elseif typ=="compressor" then local env=math.max(math.abs(l),math.abs(r));local prev=st["comp"..k] or 0;local atk=prepared and prepared.attack or math.exp(-1/(rate*math.max(.001,tonumber(fx.attack) or .02)));local rel=prepared and prepared.release or math.exp(-1/(rate*math.max(.01,tonumber(fx.release) or .15)));local coef=env>prev and atk or rel;local e=coef*prev+(1-coef)*env;st["comp"..k]=e;local db=20*log10(math.max(e,1e-9));local th=prepared and prepared.threshold or tonumber(fx.threshold) or -10;local ratio=prepared and prepared.ratio or math.max(1,tonumber(fx.ratio) or 2);local gr=db>th and ((th+(db-th)/ratio)-db) or 0;local g=dbgain(gr+(prepared and prepared.makeup or tonumber(fx.makeup) or 0));l=l*g;r=r*g
 elseif typ=="distortion" then local d=prepared and prepared.drive or math.max(.1,tonumber(fx.drive) or 1.5);local den=prepared and prepared.den or math.max(.001,math.tanh(d));l=math.tanh(l*d)/den;r=math.tanh(r*d)/den
 elseif typ=="saturation" then local d=prepared and prepared.drive or 1+math.max(0,tonumber(fx.amount) or .5)*2;local den=prepared and prepared.den or math.tanh(d);l=math.tanh(l*d)/den;r=math.tanh(r*d)/den
 elseif typ=="bitcrusher" then local bits=math.max(4,math.min(16,math.floor(tonumber(fx.bits) or 10)));local levels=prepared and prepared.levels or 2^(bits-1);l=math.floor(l*levels+.5)/levels;r=math.floor(r*levels+.5)/levels
 elseif typ=="chorus" then local maxd=prepared and prepared.maxd or math.max(8,math.floor(rate*.035));st["chorL"..k]=st["chorL"..k] or {};st["chorR"..k]=st["chorR"..k] or {};local bl,br=st["chorL"..k],st["chorR"..k];local pos=(st["chorPos"..k] or 1);local ph=(st["chorPhase"..k] or 0);local rateHz=prepared and prepared.rateHz or tonumber(fx.rate) or .7;local depth=prepared and prepared.depth or clamp(fx.depth or .55,0,1);local mix=prepared and prepared.mix or clamp(fx.mix or .28,0,1);local delay=math.floor(rate*(.012+.008*depth*(.5+.5*math.sin(ph))));local rp=((pos-delay-1)%maxd)+1;local dl=bl[rp] or 0;local dr=br[rp] or 0;bl[pos]=l;br[pos]=r;pos=pos%maxd+1;ph=(ph+(prepared and prepared.phaseStep or 2*math.pi*rateHz/rate))%(2*math.pi);st["chorPos"..k]=pos;st["chorPhase"..k]=ph;l=l*(1-mix)+dl*mix;r=r*(1-mix)+dr*mix
 end
 return l,r
end
-- RC13: These master controls do not vary across PCM frames.  Resolve the
-- exact original cutoffs, filter coefficients and compressor envelope constants
-- once per render, rather than recalculating exp()/pow() up to 44,100 times per
-- second.  The per-sample filter, envelope and limiter state remain unchanged.
local function prepareMasterDSP(master,rate)
 local eq=master and master.eq or {};local c=master and master.compressor or {}
 return {
  loCoef=1-math.exp(-2*math.pi*clamp(180,20,rate*.45)/rate),
  hiCoef=1-math.exp(-2*math.pi*clamp(5000,20,rate*.45)/rate),
  loGain=dbgain(eq.low or 0),midGain=dbgain(eq.mid or 0),hiGain=dbgain(eq.high or 0),
  attack=math.exp(-1/(rate*math.max(.001,tonumber(c.attack) or .02))),
  release=math.exp(-1/(rate*math.max(.01,tonumber(c.release) or .18))),
  threshold=tonumber(c.threshold) or -8,ratio=math.max(1,tonumber(c.ratio) or 2),
  makeup=tonumber(c.makeup) or 0,
 }
end
local function processMasterEq(l,r,st,m)
 local lowL=(st.mLoL or 0)+m.loCoef*(l-(st.mLoL or 0));st.mLoL=lowL
 local lowR=(st.mLoR or 0)+m.loCoef*(r-(st.mLoR or 0));st.mLoR=lowR
 local hbL=(st.mHiL or 0)+m.hiCoef*(l-(st.mHiL or 0));st.mHiL=hbL
 local hbR=(st.mHiR or 0)+m.hiCoef*(r-(st.mHiR or 0));st.mHiR=hbR
 local hiL=l-hbL;local hiR=r-hbR;local midL=l-lowL-hiL;local midR=r-lowR-hiR
 return lowL*m.loGain+midL*m.midGain+hiL*m.hiGain,lowR*m.loGain+midR*m.midGain+hiR*m.hiGain
end
local function masterCompress(l,r,st,m)
 local env=math.max(math.abs(l),math.abs(r));local prev=st.comp or 0;local co=env>prev and m.attack or m.release
 local e=co*prev+(1-co)*env;st.comp=e;local db=20*log10(math.max(e,1e-9));local gr=db>m.threshold and ((m.threshold+(db-m.threshold)/m.ratio)-db) or 0
 local g=dbgain(gr+m.makeup);return l*g,r*g
end
local function prepareStaticSynthFilter(sy,cutoff,rate)
 if not (sy and sy.filter) or (tonumber(sy.lfo and sy.lfo.filter)or 0)~=0 then return nil end
 local f=sy.filter;local cut=clamp(tonumber(cutoff)or tonumber(f.cutoff)or 9000,30,rate*.44)
 return {typ=tostring(f.type or "lowpass"):lower(),ff=math.min(.99,2*math.sin(math.pi*cut/rate)),damp=math.max(.08,1-clamp(f.resonance or 0,0,.95)*.92)}
end
local function synthFilterPair(l,r,sy,st,rate,t,cutoffOverride,prepared)
 local typ,ff,damp
 if prepared then typ,ff,damp=prepared.typ,prepared.ff,prepared.damp else
  local f=sy and sy.filter or {};typ=tostring(f.type or "lowpass"):lower();local lfo=sy and sy.lfo or {};local cut=tonumber(cutoffOverride)or tonumber(f.cutoff)or 9000;local mod=tonumber(lfo.filter)or 0;if mod~=0 then cut=cut*(1+mod*lfoOscillator(lfo,t))end;cut=clamp(cut,30,rate*.44);local resonance=clamp(f.resonance or 0,0,.95);ff=math.min(.99,2*math.sin(math.pi*cut/rate));damp=math.max(.08,1-resonance*.92)
 end
 -- Unroll the two channels: avoid allocating a closure and constructing four
 -- string keys on every frame without changing the SVF update order.
 local lowL=st.sfLLow or 0;local bandL=st.sfLBand or 0;lowL=lowL+ff*bandL;local highL=l-lowL-damp*bandL;bandL=bandL+ff*highL;st.sfLLow,st.sfLBand=lowL,bandL
 local lowR=st.sfRLow or 0;local bandR=st.sfRBand or 0;lowR=lowR+ff*bandR;local highR=r-lowR-damp*bandR;bandR=bandR+ff*highR;st.sfRLow,st.sfRBand=lowR,bandR
 if typ=="highpass"then return highL,highR elseif typ=="bandpass"then return bandL,bandR else return lowL,lowR end
end
-- Pass301: per-emitted-block receipts permit an independent physical WAV
-- readback without caching the complete mix in Lua. Prefer native SHA-256;
-- the deterministic fallback detects ordinary partial/modified writes (it
-- is not a cryptographic signature and should not be described as one).
function M._renderWavBlockProof(data)
 if love and love.data and type(love.data.hash)=="function"then
  local ok,digest=pcall(love.data.hash,"sha256",data)
  if ok and type(digest)=="string"and #digest>0 then return "sha256:"..digest end
  if ok and type(digest)=="userdata"then
   local got,s=pcall(function()return digest:getString()end)
   if got and type(s)=="string"and#s>0 then return "sha256:"..s end
  end
 end
 local a,b,c,d=1,0,5381,7
 for i=1,#data do local n=data:byte(i);a=(a+n)%65521;b=(b+a)%65521;c=(c*33+n)%4294967291;d=(d*65599+n)%4294967291 end
 return string.format("adler-djb:%08x:%08x:%08x",b*65536+a,c,d)
end
-- Pass897: portable, explicitly labeled multipart PCM exports. The Gen1Recomp
-- adapter cannot stream a large WAV; each independent RIFF part is <=2 MiB,
-- written once, read back, and catalogued only after the uninterrupted DSP
-- render finishes. The manifest is NOT itself a playable WAV.
M.MULTIPART_WAV_PART_MAX=2*1024*1024
M.MULTIPART_WAV_MAX_PARTS=512
M._activeMultipartWavSinks={}
function M._multipartWavProof(bytes)
 local proof=M._renderWavBlockProof(bytes)
 if proof:sub(1,7)=="sha256:"then
  local digest=proof:sub(8)
  if #digest==64 and not digest:find("[^0-9a-fA-F]")then return "sha256:"..digest:lower()end
  local hex={};for i=1,#digest do hex[#hex+1]=string.format("%02x",digest:byte(i))end
  return "sha256:"..table.concat(hex)
 end
 return proof
end
function M._newMultipartWavSink(path,frames,rate,bits,opts)
 opts=opts or{}
 if type(path)~="string"or not path:match("^exports/[%w_/%-]+%.prparts$")or path:find("..",1,true)then
  return nil,"Multipart manifest must be a safe exports/*.prparts path"
 end
 local frameBytes=2*(bits==24 and 3 or 2)
 local maxBytes=math.floor(tonumber(opts.maxPartBytes)or M.MULTIPART_WAV_PART_MAX)
 maxBytes=math.min(M.MULTIPART_WAV_PART_MAX,math.max(256,maxBytes))
 local partFrames=math.floor((maxBytes-44)/frameBytes)
 if partFrames<1 then return nil,"Multipart part budget too small"end
 local count=math.ceil(frames/partFrames)
 if count<1 or count>M.MULTIPART_WAV_MAX_PARTS then return nil,"Multipart song exceeds safe maximum part count"end
 local base=path:sub(1,-9)
 local reserved={};local fs=love and love.filesystem
 local function release()for _,r in ipairs(reserved)do M._activeProjectExportPaths[r.key]=nil end end
 for i=1,count do
  local key=base..string.format("__part_%04d.wav",i)
  local candidate,_,diskSafe=M._safeProjectExportPath(key)
  if candidate~=key then release();return nil,"Multipart part pathname already occupied; choose a new export name"end
  M._activeProjectExportPaths[key]=true
  reserved[#reserved+1]={key=key,diskSafe=diskSafe}
 end
 local S={path=path,frames=frames,rate=rate,bits=bits,frameBytes=frameBytes,partFrames=partFrames,
    count=count,parts={},created={},reserved=reserved,index=1,frameOffset=0,totalFrames=0,
    buffer={},bufferFrames=0,partTarget=0,closed=false,error=nil}
 local function rollbackFiles(self)
  for i=#self.created,1,-1 do local item=self.created[i]
   if item.storage=="file"and fs and type(fs.remove)=="function"then pcall(fs.remove,item.key)
   elseif item.storage=="cache"then cacheDelete(item.key);local claim=M._exportCacheClaimKey(item.key);if claim then cacheDelete(claim)end end
  end
  self.created={}
 end
 function S:abort()
  if self.closed then return end
  rollbackFiles(self);release();M._activeMultipartWavSinks[self.path]=nil;self.closed=true;self.buffer={}
 end
 local function persist(self,key,bytes,diskSafe,context)
  -- All names were individually proved unoccupied and reserved before PCM.
  if diskSafe and fs and type(fs.write)=="function"and type(fs.read)=="function"then
   local dir=key:match("^(.*)/[^/]+$")
   if dir and fs.createDirectory then pcall(fs.createDirectory,dir)end
   local ok,wrote=pcall(fs.write,key,bytes)
   if ok and wrote==true then
    local readOk,observed=pcall(fs.read,key)
    if readOk and observed==bytes then
     self.created[#self.created+1]={key=key,storage="file"}
     return key,"file"
    end
   end
   -- A misbehaving backend could leave a truncated physical file behind.
   -- Never publish a cache manifest until absence of that failed file is
   -- independently established (otherwise the two copies disagree).
   if not fs.remove then return nil,nil,"Unverified physical part cannot be removed"end
   pcall(fs.remove,key)
   local okInfo,info=pcall(fs.getInfo,key)
   if not okInfo or info~=nil then return nil,nil,"Unverified physical part remains after failed write"end
  end
  local good,why=verifiedCacheReplace(key,bytes,context)
  if not good then return nil,nil,why end
  self.created[#self.created+1]={key=key,storage="cache"}
  return "mod_cache/rave_fx/"..key,"cache"
 end
 function S:beginPart()
  if self.index>self.count then return nil,"Multipart part count mismatch"end
  self.partTarget=math.min(self.partFrames,self.frames-self.frameOffset)
  self.buffer={wavHeader(self.partTarget,self.rate,self.bits)};self.bufferFrames=0
  return true
 end
 function S:finishPart()
  if self.bufferFrames~=self.partTarget then return nil,"Incomplete multipart PCM part"end
  local item=self.reserved[self.index];if not item then return nil,"Missing multipart reservation"end
  local wav=table.concat(self.buffer)
  if #wav~=44+self.partTarget*self.frameBytes or #wav>maxBytes then return nil,"Multipart WAV size mismatch"end
  local proof=M._multipartWavProof(wav)
  local stored,storage,why=persist(self,item.key,wav,item.diskSafe,"Multipart WAV part")
  if not stored then return nil,why end
  self.parts[#self.parts+1]={index=self.index,key=item.key,path=stored,storage=storage,
    startFrame=self.frameOffset,frames=self.partTarget,bytes=#wav,proof=proof}
  self.frameOffset=self.frameOffset+self.partTarget;self.index=self.index+1
  self.buffer={};self.bufferFrames=0;self.partTarget=0
  return true
 end
 function S:emitPCM(pcm)
  if self.closed then self.error="Multipart sink is closed";return false end
  if type(pcm)~="string"or #pcm%self.frameBytes~=0 then self.error="Unaligned multipart PCM";return false end
  local cursor=1
  while cursor<=#pcm do
   if self.partTarget==0 then local ok,why=self:beginPart();if not ok then self.error=why;return false end end
   local take=math.min(self.partTarget-self.bufferFrames,math.floor((#pcm-cursor+1)/self.frameBytes))
   if take<1 then self.error="Invalid multipart frame progress";return false end
   local stop=cursor+take*self.frameBytes-1
   self.buffer[#self.buffer+1]=pcm:sub(cursor,stop)
   self.bufferFrames=self.bufferFrames+take;self.totalFrames=self.totalFrames+take;cursor=stop+1
   if self.bufferFrames==self.partTarget then local ok,why=self:finishPart();if not ok then self.error=why;return false end end
  end
  return true
 end
 function S:finish()
  if self.closed then return nil,"Multipart sink already closed"end
  if self.totalFrames~=self.frames or #self.parts~=self.count or self.partTarget~=0 then
   self:abort();return nil,"Multipart PCM frame or part count mismatch"
  end
  local lines={"POKERAVE_MULTIPART_WAV_V1", "sample_rate\t"..self.rate,
    "channels\t2", "bits\t"..self.bits,"frames\t"..self.frames,"parts\t"..self.count}
  for _,item in ipairs(self.parts)do
   lines[#lines+1]=table.concat({"part",item.index,item.startFrame,item.frames,item.bytes,item.proof,item.storage,item.key},"\t")
  end
  local manifest=table.concat(lines,"\n").."\n"
  local stored,storage,why=persist(self,self.path,manifest,opts.diskSafe==true,"Multipart export manifest")
  if not stored then self:abort();return nil,why end
  self.manifestPath=stored;self.manifestStorage=storage
  release();M._activeMultipartWavSinks[self.path]=nil;self.closed=true;self.buffer={}
  return {path=stored,manifest=stored,parts=self.parts,partCount=self.count,frames=self.frames,
    sampleRate=self.rate,bitDepth=self.bits,manifestStorage=storage}
 end
 M._activeMultipartWavSinks[path]=S
 return S
end

-- Pass907: a bounded, opt-in *rendered PCM* meter trace. This is NOT
-- calibrated LUFS or oversampled true peak. Track taps are post-insert,
-- post-track-fader, pre-bus; master taps are after the master DSP chain.
-- A 20 Hz-approx. cap prevents meter buffers growing with multi-hour audio.
function M._newMixerPCMTrace(p,rate,frames,block)
 local totalBlocks=math.ceil(frames/block)
 local stride=math.max(1,math.ceil(totalBlocks/8192))
 local t={version=1,method="RENDERED_SAMPLE_PCM",trackTap="POST_TRACK_PRE_BUS",masterTap="POST_MASTER",rate=rate,frames=frames,binFrames=block*stride,strideBlocks=stride,tracks={},master={}}
 for _,tr in ipairs(p.tracks or {})do t.tracks[tr.id]={}end
 return t
end
function M._mixerTraceAdd(t,channel,frame,peak,sq,count)
 if not(t and channel)then return end
 local slot=math.floor(frame/t.binFrames)+1
 local q=channel[slot]
 if not q then channel[slot]={peak=peak,sq=sq,frames=count}
 else q.peak=math.max(q.peak,peak);q.sq=q.sq+sq;q.frames=q.frames+count end
end
function M._finishMixerPCMTrace(t)
 if not t then return nil end
 local function finish(ch)
  for _,q in ipairs(ch)do
   q.rms=q.frames>0 and math.sqrt(q.sq/(2*q.frames)) or 0
   q.sq=nil;q.frames=nil
  end
 end
 finish(t.master);for _,ch in pairs(t.tracks)do finish(ch)end
 return t
end
function M._mixerTraceAt(t,id,sec)
 if not(t and t.version==1 and type(t.rate)=="number" and type(t.frames)=="number" and type(t.binFrames)=="number" and t.rate>0 and t.binFrames>0)then return nil end
 if type(sec)~="number" or sec~=sec or sec<0 then return nil end
 local frame=math.floor(sec*t.rate)
 if frame>=t.frames then return {peak=0,rms=0}end
 local ch;if id~=nil then ch=t.tracks and t.tracks[id]else ch=t.master end
 local q=ch and ch[math.floor(frame/t.binFrames)+1]
 if not q then return{peak=0,rms=0}end
 return {peak=q.peak or 0,rms=q.rms or 0}
end

-- Advance the shared stereo feedback delay by one PCM frame. A resumed
-- return uses the same tap and cross-channel feedback with zero new input.
function M._delayReturn(ring,period,size,left,right)
 local write=ring.pos
 local read=((write-period-1)%size)+1
 local l,r=ring.L[read] or 0,ring.R[read] or 0
 ring.L[write]=left+r*.32;ring.R[write]=right+l*.32
 ring.pos=write%size+1
 return l,r
end

function M.render(p,opts)
 opts=opts or {};local includeTrackIds=type(opts.includeTrackIds)=="table"and opts.includeTrackIds or nil;local ok,err=M.validate(p);if not ok then return nil,err end;local songDuration=M.duration(p);if songDuration<=0 then return nil,"Timeline is empty" end;local effectTail=clamp(tonumber(opts.effectTail)or 0,0,8)
 local previewBars=tonumber(opts.previewBars)
 local previewDuration=previewBars and M.secondsAtBar(p,math.max(.25,previewBars)) or nil
 local duration=previewDuration and math.min(songDuration,previewDuration) or(songDuration+effectTail)
 if previewDuration then effectTail=0 end
 local rate=M.exportSampleRate(opts.sampleRate);local bitDepth=tonumber(opts.bitDepth)==24 and 24 or 16;local frames=math.floor(duration*rate+.5)
 if opts._delayPrefixFrames then
  frames=math.min(frames,opts._delayPrefixFrames)
  duration=frames/rate
 end
 local history=not opts._busTap and M._capturedDelayPlan(p,rate,frames,includeTrackIds)
 local multipart=opts.multipartExport==true
 -- Pass896: ordinary RIFF has a 32-bit byte count. Never wrap the header for
 -- extremely long projects, regardless of storage backend or preview mode.
 if 36+frames*2*(bitDepth==24 and 3 or 2)>4294967295 then
  return nil,"Standard RIFF WAV exceeds its 4 GiB size limit; shorten or split the export"
 end
 -- Pass895: enforce the Gen1Recomp buffered-filesystem ceiling even when an
 -- untrusted getInfo/read probe makes this render fall back to cacheOnly. An
 -- earlier check conditioned on `not opts.cacheOnly`, so large full-song
 -- exports could bypass the limit and materialize an unbounded WAV in Lua.
 local budgetOk,budgetError=M._legacyWavExportBudget(p,opts)
 if not budgetOk then return nil,budgetError end
 local cachePlan=0;for _,c in ipairs(p.audioClips or{})do local wi=M.audioWarpInfo(c);if wi.enabled and not wi.ready then cachePlan=cachePlan+1 end;local source=(wi.enabled and wi.ready)and wi.path or c.sample;local pi=M.audioPitchInfo(p,c,source);if pi.needed and not pi.ready then cachePlan=cachePlan+1 end;local pitched=(pi.needed and pi.ready)and pi.path or source;local ti=M.tempoSyncInfo(p,c,pitched);if ti.enabled and ti.needed and not ti.ready then cachePlan=cachePlan+1 end end
 local tempoSpan=cachePlan>0 and .14 or 0
 if cachePlan>0 then local prep,pe=M.prepareAudioClipCaches(p,{yieldFn=opts.yieldFn and function(progress)return opts.yieldFn(tempoSpan*clamp(progress,0,1))end or nil});if not prep then return nil,pe or"Audio clip cache preparation failed"end end
 local events,eventErr;local renderStart=tempoSpan
 if type(opts.events)=="table" then events=deepcopy(opts.events)
 elseif opts.yieldFn then local eventSpan=.005;renderStart=tempoSpan+eventSpan;events,eventErr=buildEvents(p,(previewDuration or opts._delayPrefixFrames) and duration or songDuration,function(_,progress)return opts.yieldFn(tempoSpan+eventSpan*clamp(tonumber(progress)or 0,0,1))end)
 else events,eventErr=buildEvents(p,(previewDuration or opts._delayPrefixFrames) and duration or songDuration)end
 if not events then return nil,eventErr or"Event compilation failed"end;resolveTempoSyncedEvents(p,events)
 if #events==0 then
  local masked=false
  -- A valid muted song can keep time in the transport. Check the original
  -- arrangement until its first track-masked event, preserving empty-song
  -- and export errors. The probe never changes tracks or renders their audio.
  if opts.transportTrackMix and not previewBars then
   for _,tr in ipairs(p.tracks or{})do
    if tr.mute or tr.solo then
     local checkpoint=opts.yieldFn and function()return opts.yieldFn(renderStart)end
     local found,why=buildEvents(p,songDuration,checkpoint,true)
     if found==nil then return nil,why end
     masked=found;break
    end
   end
  end
  -- Session playback can stop its last clip while its quantized clock keeps
  -- ticking. Whole-song exports still require audible events.
  if not masked and not opts.sceneLoop and not (history and M._capturedDelayPlan(p,rate,frames,includeTrackIds,true)) then return nil,"Timeline contains no audible events"end
 end
 -- Pass296: An audible source that cannot decode must fail before opening a
 -- render sink or touching the last completed WAV. Previously an unavailable
 -- WAV quietly contributed zeros but render() returned success. Only test
 -- events that are actually audible and selected for this render/bounce.
 -- Header validation is bounded to one source read per unique path and does
 -- NOT pre-build giant decoded-channel tables for the entire song.
 -- Store the actual checked bytes rather than a boolean: transient host
 -- rewrites must not alter the content of a render already in progress.
 -- Decoding remains lazy (one audio source at its first event), while raw
 -- captured bytes remain available until the single render finishes.
 local audioKeys={}
 local function keySources(target)
  for _,fx in ipairs(target.effects or {}) do
   if fx.enabled~=false and fx.type=="sidechain" and fx.detector=="AUDIO" and fx.sourceTrackId then audioKeys[fx.sourceTrackId]=true end
  end
 end
 for _,tr in ipairs(p.tracks)do keySources(tr)end
 for _,b in pairs(p.buses or {})do keySources(b)end
 if opts.auditionKey then audioKeys[opts.auditionKey.trackId]=true end
 local checkedPCM={};local renderDecodedPCM={}
 for _,ev in ipairs(events)do
  if (not includeTrackIds or includeTrackIds[ev.track and ev.track.id] or audioKeys[ev.track and ev.track.id]) and
     (ev.kind=="sample" or ev.kind=="frozen" or ev.multisample) then
   local f=(ev.multisample and ev.multisample.sample)or ev.sample
   if type(f)~="string" or f==""then
    return nil,"Missing WAV sample for an audible render event"
   end
   if not checkedPCM[f]then
    local bytes=sourceBytes(f)
    local meta,why=validateWavBytes(bytes)
    if not meta then
     return nil,"Missing or unsupported WAV sample: "..tostring(f).." ("..tostring(why or"not found")..")"
    end
    checkedPCM[f]=bytes
   end
  end
 end
 local path=opts.path or ("music_maker/renders/"..p.id..".wav")
 -- Player-facing WAV exports are durable deliverables, unlike internal preview
 -- and freeze caches. Never truncate an existing finished mix while preparing a
 -- replacement: LÖVE has no guaranteed atomic rename on every host.
 if opts.portableExport==true or path:match("^exports/") then
  if opts._reservedExport then
   -- newRenderJob has already reserved this destination and checked the host.
   if opts._exportDiskSafe==false then opts.cacheOnly=true end
  else
   local safe,problem,diskSafe=M._safeProjectExportPath(path)
   if not safe then return nil,problem end
   path=safe
   if not diskSafe then opts.cacheOnly=true end
  end
  opts.cacheKey=path
 end
 -- Gen1Recomp 0.3.20's /pokeport/ compat File rewrites an accumulated
 -- Lua string on every small WAV block. A 40 MB mix can cause quadratic
 -- memory/disk churn before verification even runs. Small player exports
 -- use verified cache storage; larger ones fail *before* rendering.
 if (opts.portableExport==true or (type(path)=="string"and path:match("^exports/"))) and
     M._isLegacyBufferedProjectFilesystem and M._isLegacyBufferedProjectFilesystem() then
  -- Small portable WAVs use the verified cache, regardless of whether the
  -- filesystem happens to report an apparently writable unused pathname.
  opts.cacheOnly=true
 end
 local multipartSink=nil
 if multipart then
  if not (type(path)=="string" and path:match("^exports/") and path:match("%.prparts$")) then
   return nil,"Multipart export must reserve an exports/*.prparts manifest"
  end
  multipartSink,err=M._newMultipartWavSink(path,frames,rate,bitDepth,
    {diskSafe=opts._exportDiskSafe==true,maxPartBytes=opts.maxPartBytes})
  if not multipartSink then return nil,err end
 end
 local file=nil;if not multipart and not opts.cacheOnly and love and love.filesystem and love.filesystem.newFile then
  local dir=path:match("^(.*)/[^/]+$");if dir and type(love.filesystem.createDirectory)=="function"then pcall(love.filesystem.createDirectory,dir)end
  local okf,f=pcall(love.filesystem.newFile,path,"w")
  if okf and f and type(f.write)=="function"and type(f.close)=="function"then file=f
  elseif okf and f and type(f.close)=="function"then pcall(f.close,f)end
 end
 -- A nominally writable host may refuse File:open or return an incomplete File
 -- even after a trustworthy absence probe. A long export MUST NOT silently
 -- fall back to assembling the whole WAV in memory in that case.
 if not multipart and not file and (opts.portableExport==true or (type(path)=="string"and path:match("^exports/")))then
  local safe,why=M._legacyWavExportBudget(p,{portableExport=true,path=path,cacheOnly=true,
    effectTail=effectTail,previewBars=opts.previewBars,bitDepth=bitDepth,sampleRate=rate})
  if not safe then return nil,why end
 end
 local chunks={};local sinkError=nil
 local mustVerifyDisk=file~=nil and (opts.portableExport==true or path:match("^exports/")~=nil)
 local diskReceipts,diskWritten={},0
 local function discardPartial()
  if multipartSink then multipartSink:abort()end
  if file and file.close then pcall(file.close,file) end
  if file and love and love.filesystem and love.filesystem.remove then pcall(love.filesystem.remove,path) end
 end
 local function emit(str)
  if opts._delayPrefixFrames then return true end
  if multipartSink then
   local ok=multipartSink:emitPCM(str)
   if not ok then sinkError=multipartSink.error or"Multipart PCM write failed"end
   return ok
  end
  if file and file.write then
   local okx,wrote,why=pcall(file.write,file,str)
   if okx and wrote~=false and wrote~=nil then
    if mustVerifyDisk then diskReceipts[#diskReceipts+1]={size=#str,proof=M._renderWavBlockProof(str)};diskWritten=diskWritten+#str end
    return true
   end
   sinkError=tostring((okx and why) or wrote or "render file write failed")
   return false
  end
  chunks[#chunks+1]=str;return true
 end
 if not multipart and not emit(wavHeader(frames,rate,bitDepth)) then discardPartial();return nil,"Render file write failed: "..tostring(sinkError) end
 local active={};local ei=1;local peak=0;local sumsq=0;local sampleCount=0;local block=M.RENDER_BLOCK;local pcmTrace=opts.captureMeterTrace==true and M._newMixerPCMTrace(p,rate,frames,block) or nil;local dspStates={};local busStates={};local masterState={};local rev={L={},R={},pos=1};local del={L={},R={},pos=1};local kickTimes={};local sidechainTimes={};for _,e in ipairs(events)do local tid=e.track and e.track.id;if tid and not e.audioOnly and(e.kind=="sample"or e.kind=="note"or e.kind=="frozen")then sidechainTimes[tid]=sidechainTimes[tid]or{};sidechainTimes[tid][#sidechainTimes[tid]+1]=e.time end;local nm=(tostring(e.track and e.track.name or "").." "..tostring(e.sample or "")):lower();if not e.audioOnly and e.kind=="sample" and nm:find("kick") then kickTimes[#kickTimes+1]=e.time end end;local sidechainState={}
 if history then
  events=M._capturedMixEvents(history,events,rate)
  M._planSharedCaptureBuses(history,p,events,includeTrackIds)
 end
 -- Pass940: record only the enabled per-parameter modulators once per render.
 -- Static mixer controls can otherwise spend millions of PCM frames traversing
 -- modulation tables and recomputing unchanged panning square roots.
 -- Keep the original dynamic path for active modulation and note locks.
 -- Pass942: route active render modulators to their intended track/bus and
 -- parameter once. The public M.modulationAt() remains unchanged for live UI.
 -- Ordered lists preserve its exact accumulation order for stacked LFOs.
 -- This index is render-local, so finished renders retain no project pointers.
 local renderModulators={track={},bus={}}
 for _,q in ipairs(p.modulators or{})do
  local kind=renderModulators[q.targetType]
  if kind and q.enabled~=false and q.targetId~=nil and q.param~=nil then
   local slot=kind[q.targetId]
   if not slot then slot={};kind[q.targetId]=slot end
   local lane=slot[q.param]
   if not lane then lane={};slot[q.param]=lane end
   lane[#lane+1]=q
  end
 end
 local function modulationLane(kind,id,param)
  local slots=renderModulators[kind]
  local slot=slots and slots[id]
  return slot and slot[param]
 end
 local function isModulated(kind,id,param)
  return modulationLane(kind,id,param)~=nil
 end
 local function modulationAtRender(kind,id,param,t,base)
  local spec=M.MOD_PARAMS[param]
  if not spec then return base end
  local v=tonumber(base)or 0
  local lane=modulationLane(kind,id,param)
  if lane then
   for _,q in ipairs(lane)do
    -- Preserve the original public modulation arithmetic and clamping.
    local span=spec.max-spec.min
    v=v+(tonumber(q.offset)or 0)+(tonumber(q.depth)or 0)*span*.5*modWave(q,t or 0)
   end
  end
  return clamp(v,spec.min,spec.max)
 end
 -- Pass941: large arrangement automation curves are already time ordered.
 -- The legacy automationAt scan starts at point 1 for *every* PCM frame,
 -- making a long, heavily automated mix proportional to points x frames.
 -- This strictly local render cursor skips prior points while reproducing
 -- exactly the same interpolation and boundary rules.  A backward seek
 -- (or small/invalid curve) uses the original public implementation.
 -- No cursor or reference to this project's automation escapes the render.
 local automationCursors={}
 local function automationAtForward(points,t,default)
  if type(points)~="table" or #points<6 then return M.automationAt(points,t,default) end
  local entry=automationCursors[points]
  if not entry then
   -- Defensive: a non-monotonic or nonnumeric curve must retain legacy
   -- behavior rather than silently changing its interpolation.
   for j=1,#points do
    if type(points[j])~="table" or type(points[j].time)~="number" or
       (j>1 and points[j].time<points[j-1].time) then
     automationCursors[points]={legacy=true};return M.automationAt(points,t,default)
    end
   end
   entry={index=1,last=-math.huge};automationCursors[points]=entry
  end
  if entry.legacy or type(t)~="number" or t<entry.last then
   return M.automationAt(points,t,default)
  end
  entry.last=t
  if t<=points[1].time then return points[1].value end
  local idx=entry.index
  while idx<#points-1 and t>points[idx+1].time do idx=idx+1 end
  entry.index=idx
  local a,b=points[idx],points[idx+1]
  if t>b.time then return points[#points].value end
  local f=M.automationCurveFraction(a.curve,(t-a.time)/math.max(.0001,b.time-a.time),a.tension)
  return a.value+(b.value-a.value)*f
 end
 local busOrder=M.busNames(p);local busCfg=p.buses or {};busCfg.MASTER=busCfg.MASTER or {volume=1,pan=0,effects={},automation={},sends={reverb=0,delay=0}}
 local master=p.master or {};local preparedMaster=prepareMasterDSP(p.master,rate)
 local gainPoints=master.automation and master.automation.gain
 local fixedMasterGain=nil
 if type(gainPoints)~="table" or #gainPoints==0 then fixedMasterGain=master.gain or .92
 elseif #gainPoints==1 then fixedMasterGain=gainPoints[1].value end
 local masterCeiling=master.limiter and master.limiter.ceiling or .92
 local staticSynthFilters={};local staticSynthCutoffs={}
 for _,tr in ipairs(p.tracks or {}) do
  if tr.synth and tr.synth.filter then
   local curve=tr.automation and tr.automation["filter.cutoff"]
   local cut=nil
   if type(curve)~="table" or #curve==0 then cut=tr.synth.filter.cutoff or 9000
   elseif #curve==1 then cut=curve[1].value end
   if cut~=nil then staticSynthCutoffs[tr.id]=cut;staticSynthFilters[tr.id]=prepareStaticSynthFilter(tr.synth,cut,rate) end
  end
 end
 -- A project with a fixed BPM has one unchanged delay tap for its entire PCM.
 local activeMaster
 local preparedTrackEffects={};local preparedBusEffects={};local dynamicTrackEffects={};local dynamicBusEffects={};local hasSidechain=false
 local function automatedEffectScratch(target,fx)
  if not(target and target.automation and fx and fx.id)then return nil end;local any=false;for _,param in ipairs(M.effectAutomationParams(fx))do local pts=target.automation[M.effectAutomationKey(fx.id,param)];if type(pts)=="table"and#pts>0 then any=true;break end end;if not any then return nil end;return deepcopy(fx)
 end
 local function applyAutomatedEffect(target,fx,scratch,tsec)
  if not scratch then return fx,nil end;for _,param in ipairs(M.effectAutomationParams(fx))do local pts=target.automation and target.automation[M.effectAutomationKey(fx.id,param)];if type(pts)=="table"and#pts>0 then scratch[param]=automationAtForward(pts,tsec,tonumber(fx[param])or 0)else scratch[param]=fx[param]end end;return scratch,nil
 end
 for _,tr in ipairs(p.tracks or {}) do local list,dyn={},{};for fi,fx in ipairs(tr.effects or {})do dyn[fi]=automatedEffectScratch(tr,fx);if not dyn[fi]then list[fi]=prepareEffectPair(fx,rate)end;if fx.enabled~=false and effectType(fx)=="sidechain" and clamp(fx.amount or .7,0,1)>0 then hasSidechain=true end end;preparedTrackEffects[tr.id]=list;dynamicTrackEffects[tr.id]=dyn end
 for name,cfg in pairs(busCfg) do local list,dyn={},{};for fi,fx in ipairs(cfg.effects or {})do dyn[fi]=automatedEffectScratch(cfg,fx);if not dyn[fi]then list[fi]=prepareEffectPair(fx,rate)end;if fx.enabled~=false and effectType(fx)=="sidechain" and clamp(fx.amount or .7,0,1)>0 then hasSidechain=true end end;preparedBusEffects[name]=list;dynamicBusEffects[name]=dyn end
 local function insertSignal(tr,tb,st,i,tsec)
  local l,r=tb.L[i],tb.R[i]
  if tr.synth and tr.synth.filter then local cut=tb.lockCutoff[i]or staticSynthCutoffs[tr.id] or automationAtForward(tr.automation and tr.automation["filter.cutoff"],tsec,tr.synth.filter.cutoff or 9000);cut=modulationAtRender("track",tr.id,"filter.cutoff",tsec,cut);l,r=synthFilterPair(l,r,tr.synth,st,rate,tsec,cut,(tb.lockCutoff[i]or#(p.modulators or{})>0)and nil or staticSynthFilters[tr.id]) end;for fi,fx in ipairs(tr.effects or {})do if fx.enabled~=false and effectType(fx)~="sidechain" then local use,prep=applyAutomatedEffect(tr,fx,dynamicTrackEffects[tr.id]and dynamicTrackEffects[tr.id][fi],tsec);if prep==nil then prep=preparedTrackEffects[tr.id]and preparedTrackEffects[tr.id][fi]end;l,r=processEffectPair(l,r,use,st,rate,fi,prep) end end
  return l,r
 end
 local function trackGains(tr,tb,i,tsec,fixedTrackGain,staticL,staticR)
  local lg,rg
    if fixedTrackGain and tb.lockPan[i]==nil then lg,rg=staticL,staticR
    else
     local vol=automationAtForward(tr.automation and tr.automation.volume,tsec,tr.volume or .8)
     local pan=tb.lockPan[i]or automationAtForward(tr.automation and tr.automation.pan,tsec,tr.pan or 0)
     vol=modulationAtRender("track",tr.id,"volume",tsec,vol);pan=modulationAtRender("track",tr.id,"pan",tsec,pan)
     lg=clamp(vol,0,2)*math.sqrt((1-clamp(pan,-1,1))*.5)
     rg=clamp(vol,0,2)*math.sqrt((1+clamp(pan,-1,1))*.5)
    end
  return lg,rg
 end
 local fixedBeatDelay=(not p.tempoAutomation or #p.tempoAutomation==0) and (60/(tonumber(p.bpm) or 128))*.75 or nil
 local fixedDelaySamples=fixedBeatDelay and math.max(1,math.floor(rate*fixedBeatDelay)) or nil
 for first=0,frames-1,block do local n=math.min(block,frames-first);local blockStart=first/rate;local blockEnd=(first+n)/rate;local tracks={};for _,tr in ipairs(p.tracks or {})do local L,R={},{};for i=1,n do L[i],R[i]=0,0 end;tracks[tr.id]={L=L,R=R,tr=tr,lockGain={},lockPan={},lockReverb={},lockDelay={},lockCutoff={},lockPitch={}} end
  local historyL,historyR,historyError,historyTaps,historyMix
  if history then
   local checkpoint=opts.yieldFn and function()return opts.yieldFn(renderStart+(1-renderStart)*first/math.max(1,frames))end
   historyL,historyR,historyError,historyTaps,historyMix=M._captureDelayBlock(history,p,first,n,rate,checkpoint,pcmTrace~=nil)
   if historyError then discardPartial();return nil,historyError end
  end
  while ei<=#events and events[ei].time<blockEnd do if events[ei].time>=blockStart-16 or events[ei].kind=="frozen" then active[#active+1]=events[ei] end;ei=ei+1 end
  for ai=#active,1,-1 do local e=active[ai];local tr=e.track;local tb=tracks[tr.id];local voiceStart=e.time-(e.voiceOffsetSeconds or 0);local ms=e.multisample;local gain=clamp((e.velocity or .8)*(ms and(ms.gain or 1)or 1),0,1.5);local done=true;local retireAt=nil
   if tb and (e.kind=="sample" or e.kind=="frozen" or ms) then local source=(ms and ms.sample or e.sample);local sm=decodeWav(source,checkedPCM[source],renderDecodedPCM);if sm then local sp=(ms and ms.sampler)or e.sampler or {};local startN=clamp(sp.start or sp.startNorm or 0,0,.999);local endN=clamp(sp.finish or sp["end"] or sp.endNorm or 1,startN+.001,1);local sf=math.max(1,math.floor(sm.count*startN));local ef=math.max(sf,math.min(sm.count,math.floor(sm.count*endN)));local semis=(ms and ms.pitchOffset or(e.pitch or 0))+(sp.pitch or 0)+(sp.tune or sp.fine or 0)/100+(tonumber(e.locks and e.locks.pitch)or 0);local ratio=(sm.rate/rate)*2^(semis/12);local looped=tostring(sp.mode or "ONE SHOT"):upper()=="LOOP";local reverse=sp.reverse==true;local norm=(sp.normalize and sm.peak and sm.peak>0) and math.min(4,.98/sm.peak) or 1;local gate=(tostring(sp.mode or "ONE SHOT"):upper()=="GATE") and (e.sourceNoteSeconds or e.length or 1e9) or 1e9;if e.chokeEnd then gate=math.min(gate,math.max(0,e.chokeEnd-voiceStart)) end;if e.stopAt then gate=math.min(gate,math.max(0,e.stopAt-voiceStart))end
     -- A note with a finite end no longer needs to be revisited for the old
     -- arbitrary 16-second grace period after its final playable PCM frame.
     -- Keep unbounded LOOP events alive; they may play until a choke or stop.
     if looped then
      if gate<1e9 then retireAt=voiceStart+gate end
     else
      retireAt=voiceStart+math.min(gate,(ef-sf+1)/(rate*ratio))
     end
     for i=1,n do local sampleTime=(first+i-1)/rate;local t=sampleTime-voiceStart;if sampleTime>=e.time and t<=gate then local a,c=sampleValue(sm,t*rate*ratio,reverse,sf,ef,looped);if a then done=false;local env=1;local fi=tonumber(sp.fadeIn) or 0;local fo=tonumber(sp.fadeOut) or 0;if fi>0 then env=math.min(env,t/fi) end;if fo>0 then local total=(ef-sf+1)/(sm.rate*2^(semis/12));if gate<1e9 then total=math.min(total,gate)end;if looped and gate<1e9 then total=gate end;env=math.min(env,math.max(0,(total-t)/fo)) end;local at=tonumber(sp.attack)or 0;local de=tonumber(sp.decay)or 0;local su=sp.sustain==nil and 1 or clamp(sp.sustain,0,1);local re=tonumber(sp.release)or 0;if at>0 and t<at then env=env*clamp(t/at,0,1)elseif de>0 and t<at+de then env=env*(1-(1-su)*clamp((t-at)/de,0,1))else env=env*su end;if re>0 then local total=(ef-sf+1)/(sm.rate*2^(semis/12));if gate<1e9 then total=math.min(total,gate)end;if looped and gate<1e9 then total=gate end;if total-t<re then env=env*clamp((total-t)/re,0,1)end end;if sp.filterCutoff and sp.filterCutoff<rate*.44 then e._samplerFilter=e._samplerFilter or{L=0,R=0};local fa=1-math.exp(-2*math.pi*clamp(sp.filterCutoff,40,rate*.44)/rate);e._samplerFilter.L=e._samplerFilter.L+fa*(a-e._samplerFilter.L);e._samplerFilter.R=e._samplerFilter.R+fa*(c-e._samplerFilter.R);a,c=e._samplerFilter.L,e._samplerFilter.R end;local vs=sp.velocitySensitivity==nil and 1 or clamp(sp.velocitySensitivity,0,1);local sampleGain=1+(gain-1)*vs;local eg=sampleGain*norm*env*(tonumber(e.locks and e.locks.gain)or 1);tb.L[i]=tb.L[i]+a*eg;tb.R[i]=tb.R[i]+c*eg;if e.locks then tb.lockPan[i]=e.locks.pan or tb.lockPan[i];tb.lockReverb[i]=e.locks.reverb or tb.lockReverb[i];tb.lockDelay[i]=e.locks.delay or tb.lockDelay[i];tb.lockCutoff[i]=e.locks["filter.cutoff"]or tb.lockCutoff[i] end end end end
    end
   elseif tb then local len=e.sourceNoteSeconds or e.length or .5;local sy=M.normalizeSynth(tr.synth or defaultSynth());local envt=sy.env or {};local rel=envt.release or .2
    local voiceLength=len+rel
    if e.stopAt then voiceLength=math.min(voiceLength,math.max(0,e.stopAt-voiceStart))end
    retireAt=voiceStart+voiceLength
    for i=1,n do local sampleTime=(first+i-1)/rate;local t=sampleTime-voiceStart;if sampleTime>=e.time and t<=voiceLength then done=false;local envv;if t<(envt.attack or .005) then envv=t/math.max(.001,envt.attack or .005) elseif t<(envt.attack or .005)+(envt.decay or .12) then local f=(t-(envt.attack or .005))/math.max(.001,envt.decay or .12);envv=1-(1-(envt.sustain or .68))*f elseif t>len then envv=(envt.sustain or .68)*math.max(0,1-(t-len)/math.max(.01,rel)) else envv=envt.sustain or .68 end
     local lfo=sy.lfo or {};local lv=lfoOscillator(lfo,t);local me=sy.modEnv or{};local mv=modEnvelopeValue(me,t,len);local expr=e.expression or{};local eu=M.expressionCurveProgress(expr.curve,t/math.max(.001,len));local ep0=clamp(tonumber(expr.pitch)or 0,-48,48);local ep1=clamp(tonumber(expr.pitchEnd~=nil and expr.pitchEnd or ep0)or ep0,-48,48);local epr0=clamp(tonumber(expr.pressure)or 0,0,1);local epr1=clamp(tonumber(expr.pressureEnd~=nil and expr.pressureEnd or epr0)or epr0,0,1);local et0=clamp(tonumber(expr.timbre)or 0,-1,1);local et1=clamp(tonumber(expr.timbreEnd~=nil and expr.timbreEnd or et0)or et0,-1,1);local exprPitch=ep0+(ep1-ep0)*eu;local exprPressure=epr0+(epr1-epr0)*eu;local exprTimbre=et0+(et1-et0)*eu;local pitchLfo=(tonumber(lfo.pitch)or 0)*12*lv;local pitchEnv=(tonumber(me.pitch)or 0)*12*mv;local freq=440*2^(((e.pitch or 60)+exprPitch+(tonumber(e.locks and e.locks.pitch)or 0)+pitchLfo+pitchEnv-69)/12);local ph=2*math.pi*freq*t;local o1=sy.osc1 or{};local o2=sy.osc2 or{};local p1=ph*2^(((o1.octave or 0)*12+(o1.semitone or 0)+(o1.fine or 0)/100)/12);local p2=ph*2^(((o2.octave or 0)*12+(o2.semitone or 0)+(o2.fine or 0)/100)/12);local shape1=o1.wave=="pulse"and clamp((o1.pulseWidth or.5)+(tonumber(lfo.osc1)or 0)*.45*lv+(tonumber(me.osc1)or 0)*.45*mv,.05,.95)or clamp((o1.wavetable or.5)+(tonumber(lfo.osc1)or 0)*.5*lv+(tonumber(me.osc1)or 0)*.5*mv,0,1);local shape2=o2.wave=="pulse"and clamp((o2.pulseWidth or.5)+(tonumber(lfo.osc2)or 0)*.45*lv+(tonumber(me.osc2)or 0)*.45*mv,.05,.95)or clamp((o2.wavetable or.5)+(tonumber(lfo.osc2)or 0)*.5*lv+(tonumber(me.osc2)or 0)*.5*mv,0,1);local fm=sy.fm or{};local fmIndex=(fm.index or 0)*math.max(0,1+(tonumber(lfo.fm)or 0)*lv+(tonumber(me.fm)or 0)*mv);if fm.enabled and fmIndex>0 then p1=p1+oscillator(o2.wave or"sine",ph*(fm.ratio or 2),shape2)*fmIndex end;local oa=oscillator(o1.wave or"saw",p1,shape1)*(o1.level or .8);local ob=oscillator(o2.wave or"saw",p2,shape2)*(o2.level or 0);local center=oscillatorInteraction(sy,oa,ob);if exprTimbre~=0 then center=center+oscillator(exprTimbre>0 and"square"or"sine",ph*2,.5)*math.abs(exprTimbre)*.14 end;local vl,vr=center,center
     if sy.supersaw and sy.supersaw.enabled then local sl,sr=0,0;local voices=math.max(1,math.min(9,sy.supersaw.voices or 7));local spread=clamp(sy.supersaw.spread or .72,0,1);for qv=1,voices do local frac=voices==1 and 0 or ((qv-1)/(voices-1)-.5)*2;local cents=frac*(sy.supersaw.detune or 16);local sv=oscillator("saw",ph*2^(cents/1200));local pan=frac*spread;sl=sl+sv*math.sqrt((1-pan)*.5);sr=sr+sv*math.sqrt((1+pan)*.5) end;vl=(center+sl/math.max(1,voices))*.5;vr=(center+sr/math.max(1,voices))*.5 end;local ampDepth=tonumber(lfo.amp)or 0;if ampDepth~=0 then local ag=1-ampDepth+ampDepth*((lv+1)*.5);vl,vr=vl*ag,vr*ag end;local envAmp=tonumber(me.amp)or 0;if envAmp~=0 then local ag=clamp(1+envAmp*(mv-1),0,2);vl,vr=vl*ag,vr*ag end;local panDepth=tonumber(lfo.pan)or 0;if panDepth~=0 then local pn=clamp(panDepth*lv,-1,1);vl,vr=vl*math.sqrt(1-pn),vr*math.sqrt(1+pn)end;local eg=gain*.5*(1+exprPressure*.35)*(tonumber(e.locks and e.locks.gain)or 1);tb.L[i]=tb.L[i]+vl*envv*eg;tb.R[i]=tb.R[i]+vr*envv*eg;if e.locks then tb.lockPan[i]=e.locks.pan or tb.lockPan[i];tb.lockReverb[i]=e.locks.reverb or tb.lockReverb[i];tb.lockDelay[i]=e.locks.delay or tb.lockDelay[i];tb.lockCutoff[i]=e.locks["filter.cutoff"]or tb.lockCutoff[i] end end end
   end
   -- Strictly past the end: an inclusive gate or synth release may still
   -- contribute at the exact boundary in the next PCM block.
   if (retireAt and blockEnd>retireAt) or (done and blockStart>e.time+16) then table.remove(active,ai) end
  end
  -- Sidechain sources are explicit when chosen; legacy projects without a
  -- source continue to use kick detection. Envelopes are cached per source for
  -- this render block so several consumers can share one detector cheaply.
  -- Resolve selected keys before consuming any target. Taps are after inserts
  -- and before external ducking, avoiding recursion even for mutual assignments.
  for id in pairs(audioKeys)do
   local tb=tracks[id]
   if tb then
    local tr=tb.tr;local st=stateFor(dspStates,id)
    local left,right=staticGain(tr.automation,tr.volume or .8,tr.pan or 0)
    local fixed=left~=nil and not isModulated("track",id,"volume") and not isModulated("track",id,"pan")
    tb.keyL,tb.keyR,tb.postKeyL,tb.postKeyR={},{},{},{}
    for i=1,n do
     local sec=(first+i-1)/rate
     local l,r=insertSignal(tr,tb,st,i,sec)
     local lg,rg=trackGains(tr,tb,i,sec,fixed,left,right)
     tb.keyL[i],tb.keyR[i]=l,r;tb.postKeyL[i],tb.postKeyR[i]=l*lg,r*rg
    end
   end
  end
  local duckCache={}
  local function sidechainDuck(fx)
   local sourceId=fx.sourceTrackId
   if fx.detector=="AUDIO" then
    if duckCache[fx] then return duckCache[fx] end
    local tb=sourceId and tracks[sourceId];if not(tb and tb.keyL)then return nil end
    local pre=fx.keyTap=="PRE"
    local left,right=pre and tb.keyL or tb.postKeyL,pre and tb.keyR or tb.postKeyR
    local level=sidechainState[fx] or 0
    local attack=math.exp(-1/(rate*clamp(fx.attack or .01,.0001,2)))
    local release=math.exp(-1/(rate*clamp(fx.release or .22,.001,8)))
    local threshold=10^(clamp(fx.threshold or -24,-72,0)/20)
    local slope=1/clamp(fx.ratio or 4,1,40)-1
    local out={};local peak=0
    for i=1,n do
     local val=math.max(math.abs(left[i]),math.abs(right[i]))
     local k=val>level and attack or release
     level=val+k*(level-val)
     local reduction=level>threshold and (1-(level/threshold)^slope) or 0
     out[i]=reduction;peak=math.max(peak,reduction)
    end
    if pcmTrace and fx.id then
     pcmTrace.reduction=pcmTrace.reduction or {};local bins=pcmTrace.reduction[fx.id] or {}
     local bin=math.floor(first/pcmTrace.binFrames)+1
     bins[bin]=math.max(bins[bin] or 0,-20*math.log(math.max(1e-8,1-peak*clamp(fx.amount or .7,0,1)))/math.log(10))
     pcmTrace.reduction[fx.id]=bins
    end
    sidechainState[fx]=level;duckCache[fx]=out;return out
   end
   if not hasSidechain then return nil end;local key=sourceId or"__KICK__";if duckCache[key]then return duckCache[key]end;local times=sourceId and(sidechainTimes[sourceId]or{})or kickTimes;local st=sidechainState[key]or{cursor=1,last=-999};local out={}
   for i=1,n do local t=(first+i-1)/rate;while st.cursor<=#times and times[st.cursor]<=t do st.last=times[st.cursor];st.cursor=st.cursor+1 end;out[i]=(st.last>-900)and math.exp(-(t-st.last)/.22)or 0 end;sidechainState[key]=st;duckCache[key]=out;return out
  end
  local busAudio={};for _,name in ipairs(busOrder)do local L,R={},{};for i=1,n do L[i],R[i]=0,0 end;busAudio[name]={L=L,R=R} end
  local sendRevL,sendRevR,sendDelL,sendDelR={},{},{},{};for i=1,n do sendRevL[i],sendRevR[i],sendDelL[i],sendDelR[i]=0,0,0,0 end
  for _,tr in ipairs(p.tracks or {})do local includeTrack=not includeTrackIds or includeTrackIds[tr.id]==true;if includeTrack then local tb=tracks[tr.id];local st=stateFor(dspStates,tr.id);local bname=tr.bus or "MASTER";if not busAudio[bname]then local L,R={},{};for i=1,n do L[i],R[i]=0,0 end;busAudio[bname]={L=L,R=R};busOrder[#busOrder+1]=bname;busCfg[bname]=busCfg[bname]or{volume=1,pan=0,effects={},automation={},sends={reverb=0,delay=0}} end;local ba=busAudio[bname]
   local aux=tr.sends and tr.sends.auxBus and busAudio[tr.sends.auxBus]
   local auxGain=clamp(tr.sends and tr.sends.auxAmount or 0,0,1)
   local auxOnly=tr._auxOnly482==true
   local scSpecs={};for _,fx in ipairs(tr.effects or {})do if fx.enabled~=false and effectType(fx)=="sidechain" then scSpecs[#scSpecs+1]=fx end end
   local staticL,staticR=staticGain(tr.automation,tr.volume or .8,tr.pan or 0);local staticRev,staticDel=staticSend(tr.automation,tr.sends)
   local fixedTrackGain=staticL~=nil and not isModulated("track",tr.id,"volume") and not isModulated("track",tr.id,"pan")
   local fixedTrackRev=staticRev~=nil and not isModulated("track",tr.id,"reverb") and clamp(staticRev,0,1) or nil
   local fixedTrackDel=staticDel~=nil and not isModulated("track",tr.id,"delay") and clamp(staticDel,0,1) or nil
   local meterChannel=pcmTrace and pcmTrace.tracks[tr.id];local capturedTap=historyTaps and historyTaps[tr.id];local meterPeak,meterEnergy=0,0
   local cycle=opts._captureCycle
   local coverage=cycle and cycle.coverage and cycle.coverage[tr.id]
   for i=1,n do local tsec=(first+i-1)/rate
    local l,r
    if tb.keyL then l,r=tb.keyL[i],tb.keyR[i] else l,r=insertSignal(tr,tb,st,i,tsec) end;if#scSpecs>0 then local depth=0;for _,spec in ipairs(scSpecs)do local env=sidechainDuck(spec);depth=math.max(depth,clamp(spec.amount or .7,0,1)*((env and env[i])or 0))end;local dg=math.max(0,1-depth);l,r=l*dg,r*dg end;local lg,rg
    lg,rg=trackGains(tr,tb,i,tsec,fixedTrackGain,staticL,staticR)
    l,r=l*lg,r*rg
    if coverage then
     local frame=cycle.origin+first+i-1
     if frame>=cycle.arm then
      local j=coverage.cursor or 1
      while coverage[j] and coverage[j].last<=frame do j=j+1 end
      coverage.cursor=j
      if not coverage[j] or frame<coverage[j].first then l,r=0,0 end
     end
    end
    if opts._captureTrackMeters then tb.L[i],tb.R[i]=l,r end
    if meterChannel then
     local ml=l+(capturedTap and capturedTap.L[i] or 0);local mr=r+(capturedTap and capturedTap.R[i] or 0)
     meterPeak=math.max(meterPeak,math.abs(ml),math.abs(mr));meterEnergy=meterEnergy+ml*ml+mr*mr
    end
    if aux and auxGain>0 then aux.L[i]=aux.L[i]+l*auxGain;aux.R[i]=aux.R[i]+r*auxGain end
    if auxOnly then l,r=0,0 end
    ba.L[i]=ba.L[i]+l;ba.R[i]=ba.R[i]+r;local rs,ds
    if fixedTrackRev~=nil and tb.lockReverb[i]==nil then rs=fixedTrackRev
    else rs=automationAtForward(tr.automation and tr.automation.reverb,tsec,(tr.sends and tr.sends.reverb)or 0);rs=tb.lockReverb[i]or rs;rs=modulationAtRender("track",tr.id,"reverb",tsec,rs)end
    if fixedTrackDel~=nil and tb.lockDelay[i]==nil then ds=fixedTrackDel
    else ds=automationAtForward(tr.automation and tr.automation.delay,tsec,(tr.sends and tr.sends.delay)or 0);ds=tb.lockDelay[i]or ds;ds=modulationAtRender("track",tr.id,"delay",tsec,ds)end
    sendRevL[i]=sendRevL[i]+l*rs;sendRevR[i]=sendRevR[i]+r*rs;sendDelL[i]=sendDelL[i]+l*ds;sendDelR[i]=sendDelR[i]+r*ds end
   if meterChannel then M._mixerTraceAdd(pcmTrace,meterChannel,first,meterPeak,meterEnergy,n)end
  end end
  local L,R={},{};for i=1,n do L[i],R[i]=0,0 end
  local peerBlock,peerMaster
  if opts._capturePeers then peerBlock,peerMaster=opts._capturePeers(first,n) end
  for _,name in ipairs(busOrder)do local ba=busAudio[name];local cfg=busCfg[name]or{};local st=stateFor(busStates,name);local scSpecs={};for _,fx in ipairs(cfg.effects or {})do if fx.enabled~=false and effectType(fx)=="sidechain"then scSpecs[#scSpecs+1]=fx end end
   local staticL,staticR=staticGain(cfg.automation,cfg.volume or 1,cfg.pan or 0);local staticRev,staticDel=staticSend(cfg.automation,cfg.sends)
   local fixedBusGain=staticL~=nil and not isModulated("bus",name,"volume") and not isModulated("bus",name,"pan")
   local fixedBusRev=staticRev~=nil and not isModulated("bus",name,"reverb") and clamp(staticRev,0,1) or nil
   local fixedBusDel=staticDel~=nil and not isModulated("bus",name,"delay") and clamp(staticDel,0,1) or nil
   local tap=opts._busTap and opts._busTap.buses[name]
   local peers=peerBlock and peerBlock[name]
   if peers and peers.initialState then st=peers.initialState;busStates[name]=st end
   if tap then ba.postL,ba.postR={},{} end
   for i=1,n do
    local frame=first+i-1
    if tap and opts._busTap.origins[frame] then
     ba.savedStates=ba.savedStates or {};ba.savedStates[frame]=deepcopy(st)
    end
    local tsec=(frame+(peers and peers.origin or 0))/rate
    local l,r=ba.L[i],ba.R[i]
    if peers then l=l+peers.L[i];r=r+peers.R[i] end
    for fi,fx in ipairs(cfg.effects or {})do if fx.enabled~=false and effectType(fx)~="sidechain"then local use,prep=applyAutomatedEffect(cfg,fx,dynamicBusEffects[name]and dynamicBusEffects[name][fi],tsec);if prep==nil then prep=preparedBusEffects[name]and preparedBusEffects[name][fi]end;l,r=processEffectPair(l,r,use,st,rate,fi,prep)end end;if#scSpecs>0 then local depth=0;for _,spec in ipairs(scSpecs)do local env=sidechainDuck(spec);depth=math.max(depth,clamp(spec.amount or .7,0,1)*((env and env[i])or 0))end;local dg=math.max(0,1-depth);l,r=l*dg,r*dg end;local lg,rg
    if fixedBusGain then lg,rg=staticL,staticR
    else
     local vol=automationAtForward(cfg.automation and cfg.automation.volume,tsec,cfg.volume or 1)
     local pan=automationAtForward(cfg.automation and cfg.automation.pan,tsec,cfg.pan or 0)
     vol=modulationAtRender("bus",name,"volume",tsec,vol);pan=modulationAtRender("bus",name,"pan",tsec,pan)
     lg=clamp(vol,0,2)*math.sqrt((1-clamp(pan,-1,1))*.5)
     rg=clamp(vol,0,2)*math.sqrt((1+clamp(pan,-1,1))*.5)
    end
    l,r=l*lg,r*rg
    if tap then ba.postL[i],ba.postR[i]=l,r end
    -- The destination already renders its independent music. Contribute the
    -- difference produced by adding the scene to that same nonlinear bus.
    if peers then l=l-peers.postL[i];r=r-peers.postR[i] end
    L[i]=L[i]+l;R[i]=R[i]+r;local rs,ds
    if fixedBusRev~=nil then rs=fixedBusRev
    else rs=automationAtForward(cfg.automation and cfg.automation.reverb,tsec,(cfg.sends and cfg.sends.reverb)or 0);rs=modulationAtRender("bus",name,"reverb",tsec,rs)end
    if fixedBusDel~=nil then ds=fixedBusDel
    else ds=automationAtForward(cfg.automation and cfg.automation.delay,tsec,(cfg.sends and cfg.sends.delay)or 0);ds=modulationAtRender("bus",name,"delay",tsec,ds)end
    sendRevL[i]=sendRevL[i]+l*rs;sendRevR[i]=sendRevR[i]+r*rs;sendDelL[i]=sendDelL[i]+l*ds;sendDelR[i]=sendDelR[i]+r*ds end
  end
  local masterInput=opts._busTap and opts._busTap.master and {L={},R={},origins={}}
  local masterCycle=opts._captureCycle and opts._captureCycle.captureMaster and opts._captureCycle
  if peerMaster and peerMaster.initial then masterState.comp=peerMaster.initial end
  -- A fixed-tempo song has one delay period for every PCM frame.  Computing
  -- barAtSeconds() here used to copy/sort tempo automation 44,100 times per
  -- rendered second, even when the automation list was empty. Keep the
  -- sample-exact dynamic path for projects with tempo points.
  local revLenL=math.max(1,math.floor(rate*.071));local revLenR=math.max(1,math.floor(rate*.097));local revSize=math.max(revLenL,revLenR);rev.L=rev.L or {};rev.R=rev.R or {};del.L=del.L or {};del.R=del.R or {};local delaySize=rate*2
  local out={};local masterMeterPeak,masterMeterEnergy=0,0;for i=1,n do local tsec=(first+i-1)/rate;local rp=rev.pos;local rpl=((rp-1)%revLenL)+1;local rpr=((rp-1)%revLenR)+1;local wetL=rev.L[rpl] or 0;local wetR=rev.R[rpr] or 0;rev.L[rpl]=sendRevL[i]+wetR*.34;rev.R[rpr]=sendRevR[i]+wetL*.34;rev.pos=rp%revSize+1
   local delSamp=fixedDelaySamples or math.max(1,math.floor(rate*(60/M.bpmAtBar(p,M.barAtSeconds(p,tsec)))*.75));local dL,dR=M._delayReturn(del,delSamp,delaySize,sendDelL[i],sendDelR[i])
   if masterInput then
    -- Supply destination audio before its final compressor. Remember the
    -- detector at each required start so later punch-ins retain earlier music.
    local frame=first+i-1
    if opts._busTap.origins[frame] then masterInput.origins[frame]=masterState.comp or 0 end
    local l,r=processMasterEq(L[i]+wetL*.45+dL*.5,R[i]+wetR*.45+dR*.5,masterState,preparedMaster)
    masterInput.L[i],masterInput.R[i]=l,r
    masterCompress(l,r,masterState,preparedMaster)
   elseif opts._captureMixBlock then
    L[i],R[i]=processMasterEq(L[i]+wetL*.45+dL*.5,R[i]+wetR*.45+dR*.5,masterState,preparedMaster)
    if masterCycle then
     local frame=first+i-1
     if frame<masterCycle.prefix then
      masterCompress(L[i]+(peerMaster and peerMaster.L[i] or 0),
       R[i]+(peerMaster and peerMaster.R[i] or 0),masterState,preparedMaster)
     elseif frame==masterCycle.prefix then masterCycle.detector=masterState.comp or 0 end
    end
   elseif not opts._delayPrefixFrames then
   local ml=L[i]+wetL*.45+dL*.5;local mr=R[i]+wetR*.45+dR*.5
   if historyL then ml=ml+(historyL[i] or 0);mr=mr+(historyR[i] or 0) end
   ml,mr=processMasterEq(ml,mr,masterState,preparedMaster)
   -- EQ is linear. Sum each live scene's EQ output here to retain its
   -- filter memory through silence. The song compressor sees the whole mix.
   local section=historyMix and historyMix.masterSections and historyMix.masterSections[i]
   if section~=nil then
    -- Use the unheard scene lead-in once, then carry one detector across
    -- the whole take, including loop boundaries and changes of lane owner.
    local initial=historyMix.detectors[i]
    if not activeMaster or (section and section~=activeMaster.section and initial~=nil) then
     activeMaster={comp=initial or masterState.comp}
    end
    activeMaster.section=section
    masterCompress(ml,mr,masterState,preparedMaster)
    ml,mr=masterCompress(ml+(historyMix.L[i] or 0),mr+(historyMix.R[i] or 0),activeMaster,preparedMaster)
   else
    activeMaster=nil
    if historyMix then ml=ml+(historyMix.L[i] or 0);mr=mr+(historyMix.R[i] or 0) end
    ml,mr=masterCompress(ml,mr,masterState,preparedMaster)
   end
   local mg=fixedMasterGain or automationAtForward(gainPoints,tsec,master.gain or .92);ml=math.tanh(ml*mg);mr=math.tanh(mr*mg);ml=clamp(ml,-masterCeiling,masterCeiling);mr=clamp(mr,-masterCeiling,masterCeiling)
   if opts.auditionKey then
    local key=tracks[opts.auditionKey.trackId];local pre=opts.auditionKey.tap=="PRE"
    local kl=key and (pre and key.keyL or key.postKeyL);local kr=key and (pre and key.keyR or key.postKeyR)
    ml=clamp(kl and kl[i] or 0,-1,1);mr=clamp(kr and kr[i] or 0,-1,1)
   end
   peak=math.max(peak,math.abs(ml),math.abs(mr));sumsq=sumsq+ml*ml+mr*mr;sampleCount=sampleCount+2;if pcmTrace then masterMeterPeak=math.max(masterMeterPeak,math.abs(ml),math.abs(mr));masterMeterEnergy=masterMeterEnergy+ml*ml+mr*mr end;out[#out+1]=bitDepth==24 and M._pcm24(ml)or pcm16(ml);out[#out+1]=bitDepth==24 and M._pcm24(mr)or pcm16(mr)
   end
  end
  if opts._busTap and first+n>math.max(0,opts._busTap.first) then
   opts._busTap.emit(first,n,busAudio,masterInput)
  end
  if opts._captureMixBlock then opts._captureMixBlock(first,n,L,R,opts._captureTrackMeters and tracks) end;if pcmTrace then M._mixerTraceAdd(pcmTrace,pcmTrace.master,first,masterMeterPeak,masterMeterEnergy,n)end;if not emit(table.concat(out)) then discardPartial();return nil,"Render file write failed: "..tostring(sinkError) end;if opts.yieldFn then local keep=opts.yieldFn(renderStart+(1-renderStart)*math.min(1,(first+n)/math.max(1,frames)));if keep==false then discardPartial();return nil,"cancelled" end end
 end
 if opts._delayPrefixFrames then return del end
 local multipartResult=nil
 if multipartSink then
  local finished,why=multipartSink:finish()
  if not finished then discardPartial();return nil,why or"Multipart manifest verification failed"end
  multipartResult=finished;path=finished.path
 end
 if not multipart and file then
  if file.flush then local okf,flushed,why=pcall(file.flush,file);if not okf or flushed==false or flushed==nil then discardPartial();return nil,"Render file flush failed: "..tostring((okf and why)or flushed) end end
  -- A completed PCM stream is not durable until the host confirms close.
  -- In particular, a backend may accept every write/flush and only fail at
  -- close (disk full, device removed, or write-behind I/O failure).
  if not file.close then discardPartial();return nil,"Render file close unavailable" end
  local okc,closed,why=pcall(file.close,file)
  if not okc or closed==false or closed==nil then
   discardPartial();return nil,"Render file close failed: "..tostring((okc and why)or closed or "close failed")
  end
  end
 -- Pass301: a disk writer may acknowledge write/flush/close but save altered,
 -- short, or extra WAV data. Only publish a physical export after independently
 -- reopening it and comparing every emitted block. The reader uses bounded
 -- chunks; no full WAV copy is allocated. The legacy /pokeport/ host instead
 -- uses the previously verified size-limited cache export path.
 if not multipart and mustVerifyDisk then
  local fs=love and love.filesystem
  local function verifyPhysicalWav()
   if not fs then return nil,"WAV disk readback unavailable"end
   if type(fs.getInfo)=="function"then
    local ok,info=pcall(fs.getInfo,path)
    if ok and type(info)=="table"and type(info.size)=="number"and info.size~=diskWritten then
     return nil,"WAV disk verification failed: byte count differs from completed render"
    end
   end
   local reader=nil
   for _,method in ipairs({"newFile","openFile"})do
    if type(fs[method])=="function"then
     local ok,r=pcall(fs[method],path,"r")
     if ok and r and type(r.read)=="function"then reader=r;break end
    end
   end
   if not reader then return nil,"WAV disk verification unavailable: host cannot reopen saved audio"end
   local function done(complete,err)
    if reader.close then pcall(reader.close,reader)end
    return complete,err
   end
   if type(reader.getSize)=="function"then
    local ok,size=pcall(reader.getSize,reader)
    if ok and type(size)=="number"and size~=diskWritten then return done(nil,"WAV disk verification failed: reader size mismatch")end
   end
   local verified=0
   for _,entry in ipairs(diskReceipts)do
    local parts,have={},0
    while have<entry.size do
     local ok,v=pcall(reader.read,reader,math.min(65536,entry.size-have))
     if ok and type(v)=="userdata"then
      local success,data=pcall(function()return v:getString()end)
      if success then v=data end
     end
     if not ok or type(v)~="string"or #v==0 or #v>entry.size-have then
      return done(nil,"WAV disk verification failed: missing or unreadable PCM bytes")
     end
     parts[#parts+1]=v;have=have+#v
    end
    if M._renderWavBlockProof(table.concat(parts))~=entry.proof then
     return done(nil,"WAV disk verification failed: audio content differs from emitted PCM")
    end
    verified=verified+have
    if opts.yieldFn then
     local keep=opts.yieldFn(.94+.06*verified/math.max(1,diskWritten))
     if keep==false then return done(nil,"cancelled")end
    end
   end
   local ok,extra=pcall(reader.read,reader,1)
   if not ok or (extra~=nil and extra~="" and (type(extra)~="string"or #extra>0))then
    return done(nil,"WAV disk verification failed: unexpected trailing bytes")
   end
   if verified~=diskWritten then return done(nil,"WAV disk verification failed: incomplete readback")end
   return done(true)
  end
  local verified,verifyError=verifyPhysicalWav()
  if not verified then discardPartial();return nil,verifyError end
 end
 local bytes;if not multipart and not file then
  bytes=table.concat(chunks);local key=opts.cacheKey or path
  -- A cache write can return success after silently truncating or replacing
  -- the WAV. Keep an earlier complete render until the new bytes are verified.
  local previous=cacheRead(key)
  local okw,why=cacheWrite(key,bytes)
  if not okw or cacheRead(key)~=bytes then
   local restored
   if previous~=nil then
    local rb=cacheWrite(key,previous);restored=rb and cacheRead(key)==previous
   else
    cacheDelete(key);restored=cacheRead(key)==nil
   end
   local detail=not okw and tostring(why or "cache write failed") or "cache read-back mismatch"
   if not restored then detail=detail.."; previous WAV restoration failed" end
   return nil,"Render cache write failed: "..detail
  end
  M._markVerifiedCacheExport(key)
  path="mod_cache/rave_fx/"..key
 end
 local result={path=path,duration=duration,songDuration=songDuration,effectTail=effectTail,preview=previewDuration~=nil and duration<songDuration,frames=frames,rate=rate,bitDepth=bitDepth,peak=peak,rms=sampleCount>0 and math.sqrt(sumsq/sampleCount) or 0,rendered=now(),eventCount=#events}
 if pcmTrace then result.meterTrace=M._finishMixerPCMTrace(pcmTrace)end
 if multipartResult then result.multipart=true;result.manifest=multipartResult.manifest;result.manifestStorage=multipartResult.manifestStorage;result.parts=multipartResult.parts;result.partCount=multipartResult.partCount end
 if not opts.noAttach and not multipart then p.render=result end;return result
end

-- Pass894: bounced/resampled audio must cover the same effective timeline as
-- the renderer and transport.  Independent track regions are first-class song
-- material, even when there are NO scene/arrangement clips at all.  A bounced
-- region-only project previously produced a 0.25-bar audio clip around a full
-- length WAV, silently trimming the arrangement when the result was replayed.
local function projectLastBar(p)
 local last=0
 for _,a in ipairs(p.arrangement or{})do
  if not a.muted then last=math.max(last,(a.startBar or 0)+(a.bars or 0))end
 end
 for _,r in ipairs(p.trackRegions or{})do
  if not r.muted then last=math.max(last,(r.startBar or 0)+(r.bars or 0))end
 end
 for _,c in ipairs(p.audioClips or{})do
  if not c.muted then last=math.max(last,(c.startBar or 0)+(c.bars or 0))end
 end
 return math.max(.25,last)
end
function M.bounceTrack(p,trackId,opts)
 opts=opts or{};local tr=trackById(p,trackId);if not tr then return nil,"Track not found"end;local tag=slug(tr.name or"TRACK").."_"..tostring(math.floor(now())).."_"..tostring(M._serial or 0);local key="music_maker/bounces/"..tag..".wav";local rr,e=M.render(p,{cacheKey=key,path=key,cacheOnly=true,noAttach=true,includeTrackIds={[trackId]=true},yieldFn=opts.yieldFn});if not rr then return nil,e end
 M.beginGesture(p,"Bounce Track");local bt=defaultTrack(("BOUNCE "..tostring(tr.name or"TRACK")):sub(1,48),"sample","Bounce");bt.audioClipTrack=true;bt.bounceTrack=true;bt.volume=1;bt.bus="MASTER";bt.patterns={};p.tracks[#p.tracks+1]=bt;local c,e2=M.addAudioClip(p,rr.path,tonumber(opts.startBar)or 0,tonumber(opts.bars)or projectLastBar(p),bt.id);if not c then table.remove(p.tracks,#p.tracks);M.endGesture(p);return nil,e2 end;c.name=("BOUNCE "..tostring(tr.name or"TRACK")):sub(1,48);c.bounceSourceTrackId=trackId;c.bounceRendered=rr.rendered;c.bounceProcessed=true;M.endGesture(p);p.dirty=true;return c,rr
end
function M.resampleMaster(p,opts)
 opts=opts or{};local tag="MASTER_"..tostring(math.floor(now())).."_"..tostring(M._serial or 0);local key="music_maker/bounces/"..tag..".wav";local rr,e=M.render(p,{cacheKey=key,path=key,cacheOnly=true,noAttach=true,yieldFn=opts.yieldFn});if not rr then return nil,e end;M.beginGesture(p,"Resample Master");local bt=defaultTrack("RESAMPLED MASTER","sample","Resample");bt.audioClipTrack=true;bt.bounceTrack=true;bt.volume=1;bt.bus="MASTER";bt.patterns={};p.tracks[#p.tracks+1]=bt;local c,e2=M.addAudioClip(p,rr.path,tonumber(opts.startBar)or 0,tonumber(opts.bars)or projectLastBar(p),bt.id);if not c then table.remove(p.tracks,#p.tracks);M.endGesture(p);return nil,e2 end;c.name="RESAMPLED MASTER";c.bounceProcessed=true;c.resampledMaster=true;M.endGesture(p);p.dirty=true;return c,rr
end

-- Render one scene as a standalone loop for the PERFORM workspace. Frozen tracks
-- are restored from their editable source in the temporary copy so the scene starts
-- at the correct musical phase instead of playing the beginning of a full-song freeze.
local function sceneRenderProject(p,sceneId,opts)
 opts=opts or {};local scene=sceneById(p,sceneId);if not scene then return nil,"Scene not found"end;local q=M._copyLiveProject(p);q.render=nil;q.masterAnalysis=nil;q.id=tostring(p.id).."_perform_"..tostring(sceneId);local bars=math.max(.25,tonumber(opts.bars)or tonumber(scene.bars)or 4);q.arrangement={{id="perform_section",sceneId=sceneId,startBar=0,bars=bars,patternOverrides={}}};q.markers={}
 -- Session slots supply the loop. Arrangement regions both suppress their
 -- track's scene pattern and add their own notes; audio clips also extend the
 -- render cursor. Neither timeline source belongs to a launched scene.
 q.trackRegions={};q.audioClips={}
 q.bpm=scene.tempo or(opts.atBar~=nil and M.bpmAtBar(p,opts.atBar))or q.bpm;q.meter=(scene.meter and scene.meter~="PROJECT")and scene.meter or(opts.atBar~=nil and M.meterAtBar(p,opts.atBar))or q.meter;q.tempoAutomation={};q.meterAutomation={}
 for _,tr in ipairs(q.tracks or{})do
  if tr.frozen then
   local source=tr.freezeSource
   if source then
    tr.patterns=source.patterns or{};tr.synth=source.synth;tr.effects=source.effects or{}
    tr.automation=source.automation or{};tr.sends=source.sends or tr.sends
   end
   -- Even an older freeze without editable source cannot play a full-song
   -- cache in a scene slot. Its remaining editable patterns, if any, still work.
   tr.frozen=false;tr.freezeCache=nil;tr.freezeSource=nil
  end
 end
 return q,scene,bars
end
-- Captured lanes with time-dependent inserts or reverb need their original
-- scene clock, including input before the punch. Delay alone is linear and
-- only needs the earlier feedback ring. Both paths use the live scene mixer.
do
local function hasSend(p,target,kind,id,param)
 if (target.sends and (target.sends[param] or 0)>0) or #(target.automation and target.automation[param] or {})>0 then return true end
 for _,m in ipairs(p.modulators or {})do
  if m.enabled~=false and m.targetType==kind and m.targetId==id and m.param==param then return true end
 end
 return false
end
local function needsSourceClock(target)
 for _,fx in ipairs(target.effects or {})do
  if fx.enabled~=false then
   local typ=effectType(fx)
   if typ=="chorus" or typ=="compressor" or typ=="lowpass" or typ=="highpass" or typ=="eq" then return true end
  end
 end
 return false
end
local function historyMode(p,tr,pattern)
 local bus=tr.bus or "MASTER"
 local cfg=(p.buses or {})[bus] or {}
 if needsSourceClock(tr) or needsSourceClock(cfg) or hasSend(p,tr,"track",tr.id,"reverb") or hasSend(p,cfg,"bus",bus,"reverb") then return "mix" end
 local delay=hasSend(p,tr,"track",tr.id,"delay") or hasSend(p,cfg,"bus",bus,"delay")
 for _,lane in ipairs(pattern.lanes or {})do
  for _,step in pairs(lane.steps or {})do
   if step.on and step.locks then
    if (step.locks.reverb or 0)>0 then return "mix" end
    if (step.locks.delay or 0)>0 then delay=true end
   end
  end
 end
 return delay and "delay" or nil
end
local function masterDetectorActive(p)
 local comp=p.master and p.master.compressor
 return (tonumber(comp and comp.ratio) or 2)>1
end
local function nonlinearBus(bus)
 for _,fx in ipairs(bus.effects or {})do
  local typ=effectType(fx)
  if fx.enabled~=false and (typ=="compressor" or typ=="saturation" or typ=="distortion" or typ=="bitcrusher") then return true end
 end
 return false
end
-- A live loop keeps ticking when an independent region takes over one lane.
-- Gate that track at the mixer input and keep the shared processors running
-- through the ownership change. The scene's pre-punch phase is audible to
-- the detector even though it is excluded from the recorded output.
local function groupCaptureCycles(p,groups)
 local cycles,result={},{}
 local master=masterDetectorActive(p)
 local nonlinear={}
 for _,tr in ipairs(p.tracks)do
  if nonlinearBus((p.buses or {})[tr.bus or "MASTER"] or {}) then nonlinear[tr.id]=true end
 end
 for _,row in pairs(groups)do
  local continuous,isolated={},{}
  for id in pairs(row.tracks)do
   if row.sceneMix and (master or nonlinear[id]) then continuous[id]=true
   else isolated[id]=true end
  end
  if next(isolated) then
   -- Independent linear returns belong to their source slots. Their mute
   -- silences the complete wet signal and handback resumes its running phase.
   row.tracks=isolated;result[#result+1]=row
  end
  if next(continuous) then
   local origin=row.origin
   local cycle=cycles[origin]
   if not cycle then
    -- Processor memory can still affect the authored destination after
    -- the last live slot gives up its lane. Keep it through explicit Stop.
    cycle={section=row.section,first=row.arm,last=row.edge,origin=origin,
     bpm=row.bpm,arm=row.arm,tracks={},coverage={},sceneMix=true}
    cycles[origin]=cycle;result[#result+1]=cycle
   end
   for id in pairs(continuous)do
    cycle.tracks[id]=true
    local spans=cycle.coverage[id] or {};cycle.coverage[id]=spans
    spans[#spans+1]={first=row.first,last=row.last}
   end
  end
 end
 for _,cycle in pairs(cycles)do
  cycle.prefix=cycle.first-cycle.origin
  for id,spans in pairs(cycle.coverage)do
   if #spans==1 and spans[1].first==cycle.arm and spans[1].last==cycle.last then
    cycle.coverage[id]=nil
   else table.sort(spans,function(a,b)return a.first<b.first end) end
  end
 end
 return result
end
local function delayPrefixProject(p,row)
 local q=sceneRenderProject(p,row.section.sceneId,{atBar=row.section.startBar,bars=row.section.sourceLoopBars})
 q.arrangement[1].patternOverrides=row.section.patternOverrides or {}
 q.bpm=row.bpm;q.meter=M.meterAtBar(p,row.section.startBar)
 return q
end
function M._capturedDelayPlan(p,rate,frames,includeTrackIds,probe)
 local pending,sections={},{}
 local endBar=frames and M.barAtSeconds(p,frames/rate) or math.huge
 local solo=false
 for _,tr in ipairs(p.tracks or {})do if tr.solo and not tr.mute then solo=true;break end end
 local regions={}
 for _,r in ipairs(p.trackRegions or {})do
  if not r.muted then
   regions[r.trackId]=regions[r.trackId] or {};table.insert(regions[r.trackId],r)
  end
 end
 for _,list in pairs(regions)do table.sort(list,function(x,y)return x.startBar<y.startBar end)end
 for _,a in ipairs(p.arrangement or {})do
  local span=a.sourceLoopBars
  if not a.muted and span and span>0 and a.startBar<endBar and sceneById(p,a.sceneId) then
   local start=a.startBar;local finish=math.min(start+a.bars,endBar)
   local quarters=M.quarterBeatsPerBar(p,start);local phase=((a.sourceOffsetBeats or 0)/quarters)%span
   local bpm=M.bpmAtBar(p,start);local firstEdge=start+(span-phase)
   local groups={}
   local function addInterval(tr,mode,left,right,sourcePhase,arm,origin,edge)
    if right<=left then return end
    local first=math.floor(M.secondsAtBar(p,left)*rate+.5);local last=math.floor(M.secondsAtBar(p,right)*rate+.5)
    if last<=first then return end
    local prefix=math.floor(sourcePhase*quarters*60/bpm*rate+.5)
    if mode=="delay" and prefix==0 then return end
    local key=first.."/"..last.."/"..prefix
    local row=groups[key]
    if not row then
     row={section=a,first=first,last=last,prefix=prefix,bpm=bpm,tracks={},arm=arm,origin=origin,edge=edge}
     groups[key]=row
    end
    row.tracks[tr.id]=true
    if mode=="mix" then row.sceneMix=true end
   end
   for _,tr in ipairs(p.tracks or {})do
    if not tr.mute and (not solo or tr.solo) and (not includeTrackIds or includeTrackIds[tr.id]) then
     local pattern=patternById(tr,M.sectionPatternId(p,a,tr.id));local mode=pattern and historyMode(p,tr,pattern)
     -- The final compressor listens to dry tracks and delay returns as well.
     -- Its hidden history alone cannot make an otherwise silent export valid.
     if pattern and not probe and masterDetectorActive(p) then mode="mix" end
     if mode then
      local loopStart,offset,index=start,phase,0
      local lane=regions[tr.id] or {};local nextRegion=1
      while loopStart<finish do
       local edge=math.min(finish,firstEdge+index*span)
       if edge<=loopStart then break end
       local cursor=loopStart
       local arm=math.floor(M.secondsAtBar(p,loopStart)*rate+.5)
       local last=math.floor(M.secondsAtBar(p,edge)*rate+.5)
       local origin=arm-math.floor(offset*quarters*60/bpm*rate+.5)
       while lane[nextRegion] and lane[nextRegion].startBar+lane[nextRegion].bars<=loopStart do nextRegion=nextRegion+1 end
       for k=nextRegion,#lane do
        local r=lane[k];if r.startBar>=edge then break end
        if cursor<r.startBar then addInterval(tr,mode,cursor,r.startBar,offset+cursor-loopStart,arm,origin,last) end
        cursor=math.max(cursor,r.startBar+r.bars)
        if cursor>=edge then break end
       end
       addInterval(tr,mode,cursor,edge,offset+cursor-loopStart,arm,origin,last)
       if mode=="delay" then break end
       loopStart=edge;offset=0;index=index+1
      end
     end
    end
   end
   if not probe then groups=groupCaptureCycles(p,groups) end
   for _,row in pairs(groups)do
    if probe then
     if row.prefix>0 then
      local q=delayPrefixProject(p,row)
      for _,ev in ipairs(buildEvents(q,row.prefix/rate))do if row.tracks[ev.track.id] then return true end end
     end
    else pending[#pending+1]=row end
   end
  end
 end
 if #pending==0 then return nil end
 table.sort(pending,function(a,b)return a.first<b.first end)
 for _,row in ipairs(pending)do
  if row.sceneMix and row.section.id then
   local id=row.section.id;sections[id]=sections[id] or {}
   for trackId in pairs(row.tracks)do
    local intervals=sections[id][trackId] or {};sections[id][trackId]=intervals
    intervals[#intervals+1]=row
   end
  end
 end
 return {pending=pending,next=1,active={},sections=sections}
end
function M._capturedMixEvents(plan,events,rate)
 if not next(plan.sections) then return events end
 local out={}
 for _,event in ipairs(events)do
  local tracks=plan.sections[event.captureSectionId]
  local intervals=tracks and tracks[event.track.id]
  local streamed=false
  if intervals then
   local frame=math.floor(event.time*rate+.5)
   local i=intervals.cursor or 1
   while intervals[i] and intervals[i].last<=frame do i=i+1 end
   intervals.cursor=i;streamed=intervals[i] and frame>=intervals[i].first
  end
  if not streamed then out[#out+1]=event end
 end
 return out
end
-- A track stem may contain no destination events at all. Only stream peers
-- for a bus where a nonlinear insert would respond to the sum differently.
function M._planSharedCaptureBuses(plan,p,events,includeTrackIds)
 local audible={}
 for _,event in ipairs(events)do
  local tr=event.track
  if tr and (not includeTrackIds or includeTrackIds[tr.id]) then audible[tr.bus or "MASTER"]=true end
 end
 local nonlinear={}
 for name,bus in pairs(p.buses or {})do
  if audible[name] and nonlinearBus(bus) then nonlinear[name]=true end
 end
 local masterActive=masterDetectorActive(p)
 local readers={}
 for _,row in ipairs(plan.pending)do
  if row.sceneMix then
   local buses={}
   for _,tr in ipairs(p.tracks)do
    local name=tr.bus or "MASTER"
    if row.tracks[tr.id] and nonlinear[name] then buses[name]=true end
   end
   row.captureMaster=masterActive
   if next(buses) or (masterActive and next(audible)) then
    row.peerBuses=buses
    -- Consecutive loops share a forward reader. Only overlapping warm-up
    -- windows require separate cursors through the ordinary destination mix.
    local origin=row.first-row.prefix
    local reader
    for _,candidate in ipairs(readers)do
     if candidate.last<=math.floor(origin/M.RENDER_BLOCK)*M.RENDER_BLOCK then reader=candidate;break end
    end
    if not reader then
     reader={first=origin,buses={},origins={},tracks={},events=events,master=masterActive}
     readers[#readers+1]=reader
    end
    row.peersThrough=next(buses) and row.last or math.max(origin+1,row.first)
    reader.last=row.peersThrough;reader.origins[origin]=true;row.peerReader=reader
    for name in pairs(buses)do reader.buses[name]=true end
   end
  end
 end
 for _,reader in ipairs(readers)do
  for _,tr in ipairs(p.tracks)do
   if (reader.master or reader.buses[tr.bus or "MASTER"]) and (not includeTrackIds or includeTrackIds[tr.id]) then reader.tracks[tr.id]=true end
  end
 end
end
local function destinationBusReader(p,row,rate)
 local origin=row.first-row.prefix;local reader=row.peerReader
 if not reader.stream then
  reader.emit=function(start,count,buses,master) coroutine.yield("bus",start,count,buses,master) end
  reader.stream=coroutine.create(function()
   return M.render(p,{events=reader.events,sampleRate=rate,sceneLoop=true,cacheOnly=true,noAttach=true,
    includeTrackIds=reader.tracks,_delayPrefixFrames=reader.last,_busTap=reader,
    yieldFn=function()coroutine.yield("checkpoint");return true end})
  end)
 end
 return function(first,count)
  local result={}
  count=math.min(count,row.peersThrough-(origin+first))
  if count<=0 then return end
  local detector=reader.master and {L={},R={}}
  for name in pairs(row.peerBuses)do result[name]={L={},R={},postL={},postR={},origin=origin} end
  for i=1,count do
   local frame=origin+first+i-1
   while frame>=0 and (not reader.finish or frame>=reader.finish) do
    local ok,tag,pos,n,block,master=coroutine.resume(reader.stream)
    if not ok then error(tag) end
    if tag=="bus" then reader.start,reader.finish,reader.buffer,reader.masterBlock=pos,pos+n,block,master
    elseif tag=="checkpoint" then coroutine.yield("checkpoint")
    else error(n or pos or "Destination bus stream ended early") end
   end
   if detector and frame>=0 then
    local src=reader.masterBlock;local j=frame-reader.start+1
    detector.L[i],detector.R[i]=src.L[j],src.R[j]
    if frame==origin then detector.initial=src.origins[frame] end
   end
   for name,dst in pairs(result)do
    if frame<0 then dst.L[i],dst.R[i],dst.postL[i],dst.postR[i]=0,0,0,0
    else
     local bus=reader.buffer[name];local j=frame-reader.start+1
     dst.L[i],dst.R[i],dst.postL[i],dst.postR[i]=bus.L[j],bus.R[j],bus.postL[j],bus.postR[j]
     if frame==origin then dst.initialState=bus.savedStates[origin] end
    end
   end
  end
  return result,detector
 end
end
local function startSceneStream(q,row,rate,trackMeters,p)
 -- Keep only one block per active source. Checkpoints return to the parent
 -- render job so cancellation never publishes an unfinished cache entry.
 return coroutine.create(function()
  return M.render(q,{sampleRate=rate,sceneLoop=true,cacheOnly=true,noAttach=true,
   includeTrackIds=row.tracks,_delayPrefixFrames=row.prefix+row.last-row.first,
   yieldFn=function()coroutine.yield("checkpoint");return true end,
   _captureTrackMeters=trackMeters,_captureCycle=row,
   _capturePeers=row.peerBuses and destinationBusReader(p,row,rate),
   _captureMixBlock=function(start,n,left,right,taps)
    if start+n>row.prefix then coroutine.yield("samples",start,n,left,right,taps) end
   end})
 end)
end
local function getSceneBlock(row,checkpoint)
 while coroutine.status(row.stream)~="dead" do
  local ok,tag,start,n,left,right,taps=coroutine.resume(row.stream)
  if not ok then return nil,tostring(tag) end
  if tag=="samples" then
   row.start,row.finish,row.left,row.right,row.taps=start,start+n,left,right,taps
   return true
  elseif tag=="checkpoint" then
   if checkpoint and checkpoint()==false then return nil,"cancelled" end
  elseif not tag then return nil,start or "Scene render failed" end
 end
 return false
end
function M._captureDelayBlock(plan,p,first,n,rate,checkpoint,trackMeters)
 local pending=plan.pending
 while pending[plan.next] and pending[plan.next].first<first+n do
  local row=pending[plan.next];plan.next=plan.next+1
  local q=delayPrefixProject(p,row)
  if row.sceneMix then
   row.stream=startSceneStream(q,row,rate,trackMeters,p)
  else
   local ring,err=M.render(q,{sampleRate=rate,sceneLoop=true,cacheOnly=true,noAttach=true,
    includeTrackIds=row.tracks,_delayPrefixFrames=row.prefix,yieldFn=checkpoint})
   if not ring then return nil,nil,err end
   row.ring=ring
   row.tap=math.max(1,math.floor(rate*(60/row.bpm)*.75))
  end
  plan.active[#plan.active+1]=row
 end
 local left,right,taps,mix
 for k=#plan.active,1,-1 do
  local row=plan.active[k]
  local outL,outR
  if row.stream then
   mix=mix or {L={},R={}};outL,outR=mix.L,mix.R
  else left=left or {};right=right or {};outL,outR=left,right end
  for f=math.max(first,row.first),math.min(first+n,row.last)-1 do
   local l,r
   if row.stream then
    local frame=row.prefix+f-row.first
    if not row.finish or frame>=row.finish then
     local ready,err=getSceneBlock(row,checkpoint)
     if err then return nil,nil,err end
     if not ready then break end
    end
    local sourceIndex=frame-row.start+1
    l,r=row.left[sourceIndex],row.right[sourceIndex]
    if row.captureMaster then
     local i=f-first+1
     if not mix.masterSections then mix.masterSections={};mix.detectors={} end
     if mix.masterSections[i]==nil then
      mix.masterSections[i]=row.section
      if f==row.first then mix.detectors[i]=row.detector end
     else
      mix.masterSections[i]=false;mix.detectors[i]=nil
     end
    end
    if row.taps then
     local i=f-first+1;taps=taps or {}
     for id in pairs(row.tracks)do
      local target=taps[id] or {L={},R={}};taps[id]=target
      local track=row.taps[id]
      target.L[i]=(target.L[i] or 0)+track.L[sourceIndex]
      target.R[i]=(target.R[i] or 0)+track.R[sourceIndex]
     end
    end
   else
    l,r=M._delayReturn(row.ring,row.tap,rate*2,0,0);l,r=l*.5,r*.5
   end
   local i=f-first+1;outL[i]=(outL[i] or 0)+l;outR[i]=(outR[i] or 0)+r
  end
  if first+n>=row.last then
   row.ring,row.stream,row.left,row.right,row.taps=nil,nil,nil,nil,nil;table.remove(plan.active,k)
  end
 end
 return left,right,nil,taps,mix
end
end
function M.renderScene(p,sceneId,opts)
 opts=deepcopy(opts or{});local q,scene,bars=sceneRenderProject(p,sceneId,opts);if not q then return nil,scene end;local key=opts.cacheKey or("music_maker/perform/"..slug(p.id).."_"..slug(sceneId).."_"..math.floor((opts.atBar or 0)*100)..".wav");return M.render(q,{path=key,cacheKey=key,noAttach=true,cacheOnly=true,sceneLoop=true,yieldFn=opts.yieldFn})
end
do
-- The live grid describes the rendered loop even if its authored slots or
-- patterns are edited while the render is queued or playing.
local function renderedPerformSlots(project)
 local section=project.arrangement[1]
 local overrides=section.patternOverrides or {}
 local slots={}
 local solo=false
 for _,track in ipairs(project.tracks)do
  if track.solo and not track.mute then solo=true;break end
 end
 for _,track in ipairs(project.tracks)do
  local pattern=patternById(track,M.sectionPatternId(project,section,track.id))
  if pattern then
   slots[track.id]={name=pattern.name or "PATTERN",muted=track.mute or (solo and not track.solo)}
  elseif overrides[track.id]==false then slots[track.id]=false end
 end
 return slots
end
function M.newSceneRenderJob(p,sceneId,opts)
 opts=deepcopy(opts or{});local q,e=sceneRenderProject(p,sceneId,opts);if not q then return nil,e end;local key=opts.cacheKey or("music_maker/perform/"..slug(p.id).."_"..slug(sceneId).."_"..math.floor((opts.atBar or 0)*100)..".wav");local job,why=M.newRenderJob(q,{path=key,cacheKey=key,noAttach=true,cacheOnly=true,sceneLoop=true});if not job then return nil,why end;job.sceneId=sceneId;job.atBar=opts.atBar;job.performBpm=q.bpm;job.performMeter=q.meter;job.performSlots=renderedPerformSlots(q);return job
end
function M.newLauncherRenderJob(p,sceneId,overrides,opts)
 opts=deepcopy(opts or{});local q,base,bars=sceneRenderProject(p,sceneId,opts);if not q then return nil,base end;local sec=q.arrangement and q.arrangement[1];if sec then sec.patternOverrides=overrideCopy(overrides)end;local key=opts.cacheKey or("music_maker/perform/"..slug(p.id).."_launcher_"..slug(sceneId).."_"..math.floor((opts.atBar or 0)*100)..".wav");local job,why=M.newRenderJob(q,{path=key,cacheKey=key,noAttach=true,cacheOnly=true,sceneLoop=true});if not job then return nil,why end;job.sceneId=sceneId;job.atBar=opts.atBar;job.performBpm=q.bpm;job.performMeter=q.meter;job.performSlots=renderedPerformSlots(q);job.launcherOverrides=overrideCopy(overrides);return job
end

end

-- Pass908: separate BS.1770-5 K-weighted analysis, never to be mistaken for
-- the legacy pre-weighted mastering estimate or a certified meter.
do local ok,m=pcall(function()return V.require('BeatMakerLoudness908')end)
 if ok and type(m)=='table' and type(m.new)=='function' then
  M._R128_908=m
  local okTP,tp=pcall(function()return V.require('BeatMakerTruePeak909')end)
  if okTP and type(tp)=='table' and type(m.useTruePeakEstimator)=='function' then m.useTruePeakEstimator(tp)end
 end
end
-- PASS88: bounded mastering diagnostics. These values are intentionally named
-- estimates: certified EBU R128 / ITU true-peak remains an optional libebur128
-- backend. The built-in path is deterministic and available on every host.
local function catmullSample(a,b,c,d,t)
 local t2,t3=t*t,t*t*t
 return .5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t2+(-a+3*b-3*c+d)*t3)
end
local function percentile(sorted,q)
 if #sorted==0 then return -120 end
 local i=clamp(1+(#sorted-1)*q,1,#sorted);local a=math.floor(i);local b=math.min(#sorted,a+1);local f=i-a
 return (sorted[a]or sorted[#sorted])*(1-f)+(sorted[b]or sorted[#sorted])*f
end
function M._masterMeterState(rate)
 local r=math.max(1,tonumber(rate)or M.RENDER_RATE)
 return{r128=M._R128_908 and M._R128_908.new(r) or nil,rate=r,frames=0,truePeak=0,tpL={},tpR={},momentN=math.max(1,math.floor(r*.4+.5)),momentHop=math.max(1,math.floor(r*.1+.5)),momentBuf={},momentPos=1,momentFill=0,momentSum=0,shortN=math.max(1,math.floor(r*3+.5)),shortHop=math.max(1,math.floor(r*1+.5)),shortBuf={},shortPos=1,shortFill=0,shortSum=0,blocks={},shorts={}}
end
function M._masterMeterPush(s,e,l,r)
 e=math.max(0,tonumber(e)or 0);l=tonumber(l)or 0;r=tonumber(r)or l;s.frames=(s.frames or 0)+1;if s.r128 then M._R128_908.push(s.r128,l,r)end
 s.truePeak=math.max(tonumber(s.truePeak)or 0,math.abs(l),math.abs(r));local hl,hr=s.tpL,s.tpR;hl[#hl+1]=l;hr[#hr+1]=r;if#hl>4 then table.remove(hl,1);table.remove(hr,1)end
 if#hl==4 then for k=1,7 do local t=k/8;s.truePeak=math.max(s.truePeak,math.abs(catmullSample(hl[1],hl[2],hl[3],hl[4],t)),math.abs(catmullSample(hr[1],hr[2],hr[3],hr[4],t)))end end
 local mp=s.momentPos;if s.momentFill<s.momentN then s.momentFill=s.momentFill+1;s.momentSum=s.momentSum+e else s.momentSum=s.momentSum-(s.momentBuf[mp]or 0)+e end;s.momentBuf[mp]=e;s.momentPos=mp%s.momentN+1
 if s.momentFill==s.momentN and((s.frames-s.momentN)%s.momentHop==0)then s.blocks[#s.blocks+1]=-0.691+10*log10(math.max(1e-12,s.momentSum/s.momentN))end
 local sp=s.shortPos;if s.shortFill<s.shortN then s.shortFill=s.shortFill+1;s.shortSum=s.shortSum+e else s.shortSum=s.shortSum-(s.shortBuf[sp]or 0)+e end;s.shortBuf[sp]=e;s.shortPos=sp%s.shortN+1
 if s.shortFill==s.shortN and((s.frames-s.shortN)%s.shortHop==0)then s.shorts[#s.shorts+1]=-0.691+10*log10(math.max(1e-12,s.shortSum/s.shortN))end
end
function M._masterMeterSummary(s)
 local blocks,shorts=s.blocks or{},s.shorts or{}
 if#blocks==0 and(s.momentFill or 0)>0 then blocks[1]=-0.691+10*log10(math.max(1e-12,s.momentSum/s.momentFill))end
 if#shorts==0 and(s.shortFill or 0)>0 then shorts[1]=-0.691+10*log10(math.max(1e-12,s.shortSum/s.shortFill))end
 local gated={};for _,db in ipairs(blocks)do if db>-70 then gated[#gated+1]=db end end
 local prelimEnergy=0;for _,db in ipairs(gated)do prelimEnergy=prelimEnergy+10^((db+0.691)/10)end;local prelim=#gated>0 and(-0.691+10*log10(math.max(1e-12,prelimEnergy/#gated)))or-120
 local gate=prelim-10;local finalEnergy,finalN=0,0;for _,db in ipairs(gated)do if db>=gate then finalEnergy=finalEnergy+10^((db+0.691)/10);finalN=finalN+1 end end
 local integrated=finalN>0 and(-0.691+10*log10(math.max(1e-12,finalEnergy/finalN)))or prelim
 local sorted={};for _,db in ipairs(blocks)do sorted[#sorted+1]=db end;table.sort(sorted)
 local lra={};local lraGate=integrated-20;for _,db in ipairs(shorts)do if db>-70 and db>=lraGate then lra[#lra+1]=db end end;table.sort(lra)
 local momentaryMax=-120;for _,db in ipairs(blocks)do momentaryMax=math.max(momentaryMax,db)end;local shortMax=-120;for _,db in ipairs(shorts)do shortMax=math.max(shortMax,db)end
 local momentaryCurrent=blocks[#blocks]or-120;local shortCurrent=shorts[#shorts]or-120;local tp=clamp(tonumber(s.truePeak)or 0,0,4);local tpDb=tp>1e-12 and 20*log10(tp)or-120;local duration=(tonumber(s.frames)or 0)/math.max(1,tonumber(s.rate)or 1)
 return{loudnessEstimateDb=integrated,momentaryCurrentDb=momentaryCurrent,momentaryMaxDb=momentaryMax,shortTermCurrentDb=shortCurrent,shortTermMaxDb=shortMax,truePeakEstimate=tp,truePeakEstimateDb=tpDb,truePeakHeadroomDb=-tpDb,peakToLoudnessRatioDb=tpDb-integrated,dynamicRangeEstimateDb=math.max(0,percentile(sorted,.95)-percentile(sorted,.10)),loudnessRangeEstimateDb=#lra>1 and math.max(0,percentile(lra,.95)-percentile(lra,.10))or 0,meterMomentaryBlocks=#blocks,meterShortTermBlocks=#shorts,meterGatedBlocks=finalN,meterConfidence=duration>=10 and"HIGH"or(duration>=3 and"MEDIUM"or"LOW"),meterMethod="BUILT-IN ESTIMATE / 400ms@100ms / 3s@1s / 8x TP",meterCertified=false,r128Standard=M._R128_908 and s.r128 and M._R128_908.summary(s.r128) or nil}
end
local function masteringAdvancedDecoded(sm)
 if not sm or not sm.count or sm.count<1 then return{}end
 local rate=math.max(1,tonumber(sm.rate)or M.RENDER_RATE);local count=sm.count
 local sumLL,sumRR,sumLR,sumL,sumR,monoSq,stereoSq=0,0,0,0,0,0,0;local clips,pcmPeak=0,0;local meter=M._masterMeterState(rate)
 for i=1,count do
  local l,r=sm.L[i]or 0,sm.R[i]or 0;local e=(l*l+r*r)*.5;local m=(l+r)*.5
  pcmPeak=math.max(pcmPeak,math.abs(l),math.abs(r))
  sumLL=sumLL+l*l;sumRR=sumRR+r*r;sumLR=sumLR+l*r;sumL=sumL+l;sumR=sumR+r;monoSq=monoSq+m*m;stereoSq=stereoSq+e;if math.abs(l)>=.999 or math.abs(r)>=.999 then clips=clips+1 end;M._masterMeterPush(meter,e,l,r)
 end
 local rmsStereo=math.sqrt(stereoSq/math.max(1,count));local rmsMono=math.sqrt(monoSq/math.max(1,count));local monoLoss=rmsStereo>1e-12 and 20*log10(math.max(1e-12,rmsMono/rmsStereo))or 0
 local out=M._masterMeterSummary(meter);out.peak=pcmPeak;out.rms=rmsStereo;out.monoLossDb=monoLoss;out.dcLeft=sumL/count;out.dcRight=sumR/count;out.clippedFramePercent=clips/count*100;return out
end
function M.masterRecommendations(p,a)
 a=a or(p and p.masterAnalysis)or{};local target,targetKey=M.masterTarget(p or{});local out={}
 local loud=tonumber((a.r128Standard or{}).integratedLUFS or a.loudnessEstimateDb or a.rmsDb)or-120;local tp=tonumber((a.r128Standard or{}).truePeakDbTPHi or (a.r128Standard or{}).truePeakDbTP4x or a.truePeakEstimateDb or a.peakDb)or-120;local gain=clamp((tonumber(target.rmsDb)or-14)-loud,-18,18)
 out[#out+1]=string.format('TARGET %s / %+0.1f dB LOUDNESS MOVE',targetKey,gain)
 if tp>(tonumber(target.truePeakDb)or-1)+.2 then out[#out+1]=string.format('LOWER PEAKS %.1f dB TO TARGET',tp-(tonumber(target.truePeakDb)or-1))else out[#out+1]=string.format('PEAK HEADROOM %.1f dB',-(tp))end
 if (tonumber(a.correlation)or 1)<0 then out[#out+1]='PHASE RISK: CHECK MONO / WIDTH'elseif (tonumber(a.monoLossDb)or 0)<-3 then out[#out+1]='MONO LOSES >3 dB: NARROW LOW/DIFFUSE ELEMENTS'end
 if math.abs(tonumber(a.balance)or 0)>.12 then out[#out+1]='LEFT/RIGHT BALANCE NEEDS REVIEW'end
 if (tonumber(a.clippedFramePercent)or 0)>.01 then out[#out+1]=string.format('CLIPPING %.2f%% OF FRAMES',a.clippedFramePercent)end
 if math.abs(tonumber(a.dcLeft)or 0)>.01 or math.abs(tonumber(a.dcRight)or 0)>.01 then out[#out+1]='DC OFFSET DETECTED'end
 return out
end

-- Analyze the actual mastered render for the MASTER workspace. This deliberately
-- uses rendered PCM rather than project metadata, so meters reflect DSP and limiting.
-- Pass1069-1072: a measured result belongs to exactly one project
-- revision. Older saved analyses without provenance are still readable but
-- cannot drive a new mastering decision until re-rendered.
function M.masterAnalysisStatus(p)
 if not(p and type(p.masterAnalysis)=='table')then return false,'NO ANALYSIS' end
 local a=p.masterAnalysis
 if type(a.sourceProjectSerial)~='number' or type(a.sourceProjectId)~='string' then
  return false,'UNVERIFIED LEGACY ANALYSIS / RE-ANALYZE'
 end
 if a.sourceProjectId~=p.id then return false,'WRONG PROJECT / RE-ANALYZE' end
 if a.sourceProjectSerial~=(tonumber(p._changeSerial)or 0)then
  return false,'SOURCE CHANGED / RE-ANALYZE'
 end
 return true,'CURRENT RENDER REVISION'
end
function M.inspectMaster(p,force)
 local r=p.render
 if force or not r or not r.path or not sourceBytes(r.path) then local rr,e=M.render(p);if not rr then return nil,e end;r=rr end
 local sm=decodeWav(r.path);if not sm then return nil,"Rendered PCM unavailable" end
 local bins=96;local wave={};local span=math.max(1,sm.count/bins)
 for b=1,bins do local a=math.floor((b-1)*span)+1;local z=math.min(sm.count,math.floor(b*span));local lo,hi=0,0;for i=a,z do local v=((sm.L[i] or 0)+(sm.R[i] or 0))*.5;lo=math.min(lo,v);hi=math.max(hi,v) end;wave[b]={lo,hi} end
 local N=math.min(2048,sm.count);local start=math.max(1,math.floor((sm.count-N)/2));local spectrum={};local bands=24;local minF,maxF=50,16000
 for b=1,bands do local frac=(b-1)/(bands-1);local freq=minF*(maxF/minF)^frac;local re,im=0,0
  for j=0,N-1 do local x=((sm.L[start+j] or 0)+(sm.R[start+j] or 0))*.5;local w=.5-.5*math.cos(2*math.pi*j/math.max(1,N-1));local ph=2*math.pi*freq*j/sm.rate;re=re+x*w*math.cos(ph);im=im-x*w*math.sin(ph) end
  spectrum[b]=clamp(math.sqrt(re*re+im*im)/math.max(1,N)*4,0,1)
 end
 local adv=masteringAdvancedDecoded(sm)
 local rms,peak=adv.rms,adv.peak;local crest=(rms>1e-9 and peak>1e-9) and (20*log10(peak/rms)) or 0
 local sumL,sumR,sumLL,sumRR,sumLR=0,0,0,0,0;for i=1,sm.count do local l,r=sm.L[i]or 0,sm.R[i]or 0;sumL=sumL+l;sumR=sumR+r;sumLL=sumLL+l*l;sumRR=sumRR+r*r;sumLR=sumLR+l*r end;local den=math.sqrt(math.max(1e-12,sumLL*sumRR));local corr=clamp(sumLR/den,-1,1);local lrms=math.sqrt(sumLL/math.max(1,sm.count));local rrms=math.sqrt(sumRR/math.max(1,sm.count));local width=clamp((1-corr)*.5,0,1);local balance=(lrms+rrms)>1e-9 and clamp((rrms-lrms)/(lrms+rrms),-1,1)or 0;local low,mid,high=0,0,0;for i,v in ipairs(spectrum)do if i<=8 then low=low+v elseif i<=16 then mid=mid+v else high=high+v end end;low,mid,high=low/8,mid/8,high/8
 local target,targetKey=M.masterTarget(p);local rmsDb=rms>1e-9 and 20*log10(rms)or-120;local peakDb=peak>1e-9 and 20*log10(peak)or-120
 local out={peak=peak,rms=rms,peakDb=peakDb,rmsDb=rmsDb,loudnessDb=rmsDb,crestDb=crest,duration=sm.count/sm.rate,waveform=wave,spectrum=spectrum,rate=sm.rate,frames=sm.count,correlation=corr,width=width,balance=balance,spectral={low=low,mid=mid,high=high},target=targetKey,targetGainDb=clamp((target.rmsDb or-14)-rmsDb,-18,18),targetPeakDb=target.truePeakDb}
 for k,v in pairs(adv)do out[k]=v end;out.recommendations=M.masterRecommendations(p,out)
 out.sourceProjectSerial=tonumber(p._changeSerial)or 0;out.sourceProjectId=tostring(p.id or'')
 p.masterAnalysis=out;return out
end
local function analyzeReferenceDecoded(sm)
 if not sm or sm.count<1 then return nil,"Reference PCM unavailable"end;local sumsq,peak,sumLL,sumRR,sumLR=0,0,0,0,0;for i=1,sm.count do local l,r=sm.L[i]or 0,sm.R[i]or 0;peak=math.max(peak,math.abs(l),math.abs(r));sumsq=sumsq+l*l+r*r;sumLL=sumLL+l*l;sumRR=sumRR+r*r;sumLR=sumLR+l*r end;local rms=math.sqrt(sumsq/math.max(1,sm.count*2));local den=math.sqrt(math.max(1e-12,sumLL*sumRR));local corr=clamp(sumLR/den,-1,1);local lrms=math.sqrt(sumLL/math.max(1,sm.count));local rrms=math.sqrt(sumRR/math.max(1,sm.count));local N=math.min(2048,sm.count);local start=math.max(1,math.floor((sm.count-N)/2));local bands={0,0,0};local freqs={120,1000,8000};for bi,freq in ipairs(freqs)do local re,im=0,0;for j=0,N-1 do local x=((sm.L[start+j]or 0)+(sm.R[start+j]or 0))*.5;local w=.5-.5*math.cos(2*math.pi*j/math.max(1,N-1));local ph=2*math.pi*freq*j/sm.rate;re=re+x*w*math.cos(ph);im=im-x*w*math.sin(ph)end;bands[bi]=clamp(math.sqrt(re*re+im*im)/math.max(1,N)*4,0,1)end;local out={peak=peak,peakDb=peak>1e-9 and 20*log10(peak)or-120,rms=rms,rmsDb=rms>1e-9 and 20*log10(rms)or-120,correlation=corr,width=clamp((1-corr)*.5,0,1),balance=(lrms+rrms)>1e-9 and clamp((rrms-lrms)/(lrms+rrms),-1,1)or 0,spectral={low=bands[1],mid=bands[2],high=bands[3]},duration=sm.count/sm.rate,rate=sm.rate,frames=sm.count};for k,v in pairs(masteringAdvancedDecoded(sm))do out[k]=v end;return out end
function M.analyzeReferenceSample(rel)local sm=decodeWav(rel);if not sm then return nil,"Reference sample unavailable"end;return analyzeReferenceDecoded(sm)end
function M.setMasterReference(p,rel)
 local reference,err
 if rel~=nil and rel~="" then
  reference,err=M.analyzeReferenceSample(rel)
  if not reference then return nil,err end
 end
 -- A reference affects comparison only. Existing PCM measurements still describe
 -- the same mix, provided they were current before the reference changed.
 local current=M.masterAnalysisStatus(p)
 snapshot(p,reference and "Master Reference" or "Clear Master Reference")
 p.master.referenceSample=reference and rel or nil
 p.master.referenceAnalysis=reference
 if current then p.masterAnalysis.sourceProjectSerial=p._changeSerial end
 return reference or true
end
function M.masterComparison(p)
 local current,why=M.masterAnalysisStatus(p);if not current then return nil,why end
 local mine=p.masterAnalysis;local ref=p.master and p.master.referenceAnalysis;if not ref and p.master and p.master.referenceSample then ref=M.analyzeReferenceSample(p.master.referenceSample);p.master.referenceAnalysis=ref end;if not ref then return nil,"Choose a reference track"end;local function d(k)return(tonumber(mine[k])or 0)-(tonumber(ref[k])or 0)end;return{measuredLoudnessDb=(mine.r128Standard and ref.r128Standard and mine.r128Standard.integratedLUFS and ref.r128Standard.integratedLUFS)and(mine.r128Standard.integratedLUFS-ref.r128Standard.integratedLUFS)or nil,measuredTruePeakDb=(mine.r128Standard and ref.r128Standard and (mine.r128Standard.truePeakDbTPHi or mine.r128Standard.truePeakDbTP4x) and (ref.r128Standard.truePeakDbTPHi or ref.r128Standard.truePeakDbTP4x))and((mine.r128Standard.truePeakDbTPHi or mine.r128Standard.truePeakDbTP4x)-(ref.r128Standard.truePeakDbTPHi or ref.r128Standard.truePeakDbTP4x))or nil,levelDb=d("rmsDb"),loudnessDb=d("loudnessEstimateDb"),peakDb=d("peakDb"),truePeakDb=d("truePeakEstimateDb"),dynamicRangeDb=d("dynamicRangeEstimateDb"),loudnessRangeDb=d("loudnessRangeEstimateDb"),peakToLoudnessDb=d("peakToLoudnessRatioDb"),monoLossDb=d("monoLossDb"),width=d("width"),correlation=d("correlation"),balance=d("balance"),spectral={low=(mine.spectral and mine.spectral.low or 0)-(ref.spectral and ref.spectral.low or 0),mid=(mine.spectral and mine.spectral.mid or 0)-(ref.spectral and ref.spectral.mid or 0),high=(mine.spectral and mine.spectral.high or 0)-(ref.spectral and ref.spectral.high or 0)},reference=ref,master=mine}
end

-- Deterministic mastering assistant. This is intentionally analysis-driven, not AI.
-- It produces a bounded, inspectable plan from the latest rendered Master analysis.
function M.analysisMasterPlan(p)
 local current,why=M.masterAnalysisStatus(p);if not current then return nil,why end
 local m=p.master or{};local meq=m.eq or{}
 local a=p.masterAnalysis;local target,targetKey=M.masterTarget(p)
 local loud=tonumber((a.r128Standard or{}).integratedLUFS or a.loudnessEstimateDb or a.rmsDb)or-120
 local tp=tonumber((a.r128Standard or{}).truePeakDbTPHi or (a.r128Standard or{}).truePeakDbTP4x or a.truePeakEstimateDb or a.peakDb)or-120
 local desired=clamp((tonumber(target.rmsDb)or-14)-loud,-6,6)
 -- Allow the limiter to absorb at most 1.5 dB beyond measured peak headroom.
 local limiterAllowance=1.5;local headroom=(tonumber(target.truePeakDb)or-1)-tp
 local maxPositive=clamp(headroom+limiterAllowance,0,6)
 local gainMove=desired>0 and math.min(desired,maxPositive)or desired
 local spectral=a.spectral or{};local ref=m.referenceAnalysis
 local referenceAssisted=type(ref)=="table"and type(ref.spectral)=="table"
 local lowMove,highMove
 if referenceAssisted then
  lowMove=clamp(((tonumber(ref.spectral.low)or 0)-(tonumber(spectral.low)or 0))*6,-2.5,2.5)
  highMove=clamp(((tonumber(ref.spectral.high)or 0)-(tonumber(spectral.high)or 0))*6,-2.5,2.5)
 else
  local mid=tonumber(spectral.mid)or 0
  lowMove=clamp((mid-(tonumber(spectral.low)or 0))*6,-2.5,2.5)
  highMove=clamp((mid-(tonumber(spectral.high)or 0))*6,-2.5,2.5)
 end
 local dr=tonumber(a.dynamicRangeEstimateDb or a.crestDb)or 0
 local comp
 if dr>=14 then comp={threshold=-10,ratio=2.2,attack=.018,release=.20,makeup=.6,profile="GENTLE CONTROL"}
 elseif dr>=10 then comp={threshold=-8,ratio=1.8,attack=.022,release=.22,makeup=.4,profile="LIGHT CONTROL"}
 elseif dr>=7 then comp={threshold=-6,ratio=1.5,attack=.028,release=.24,makeup=.2,profile="LIGHT GLUE"}
 else comp={threshold=-4,ratio=1.2,attack=.035,release=.26,makeup=0,profile="MINIMAL GLUE"}end
 local currentGain=clamp(tonumber(m.gain)or 1,0,2)
 local targetGain=clamp(currentGain*(10^(gainMove/20)),0,2)
 local currentLow=tonumber(meq.low)or 0;local currentMid=tonumber(meq.mid)or 0;local currentHigh=tonumber(meq.high)or 0
 local ceilingDb=tonumber(target.truePeakDb)or-1;local ceiling=clamp(10^(ceilingDb/20),.5,1)
 return{
  source="ANALYSIS",target=targetKey,referenceAssisted=referenceAssisted,
  analysisSerial=tonumber(p._changeSerial)or 0,analysisProjectId=tostring(p.id or''),
  loudnessEstimateDb=loud,truePeakEstimateDb=tp,dynamicRangeEstimateDb=dr,
  gainMoveDb=gainMove,gain=targetGain,
  eq={low=clamp(currentLow+lowMove,-12,12),mid=clamp(currentMid,-12,12),high=clamp(currentHigh+highMove,-12,12)},
  eqMove={low=lowMove,high=highMove},
  compressor=comp,limiter={ceiling=ceiling,ceilingDb=ceilingDb},
  bounded={gainDb=6,eqDb=2.5,limiterAllowanceDb=limiterAllowance},
 }
end
function M.masterPlanSummary(plan)
 if type(plan)~="table"then return"NO MASTER PLAN"end
 return string.format("%s %+0.1f dB / EQ L%+0.1f H%+0.1f / %s%s",tostring(plan.target or"TARGET"),tonumber(plan.gainMoveDb)or 0,tonumber(plan.eqMove and plan.eqMove.low)or 0,tonumber(plan.eqMove and plan.eqMove.high)or 0,tostring(plan.compressor and plan.compressor.profile or"CONTROL"),plan.referenceAssisted and" / REF"or"")
end
function M.applyAnalysisMasterPlan(p,plan)
 if not p then return nil,"Project unavailable"end
 local current,why=M.masterAnalysisStatus(p);if not current then return nil,why end
 if not plan then local generated,err=M.analysisMasterPlan(p);plan=generated;if not plan then return nil,err end end
 if tostring(plan.source or'')~='ANALYSIS' then return nil,'Invalid mastering plan' end
 if tonumber(plan.analysisSerial)~=(tonumber(p._changeSerial)or 0) or
    tostring(plan.analysisProjectId or'')~=tostring(p.id or'')then
  return nil,'PREVIEW SOURCE CHANGED / PREVIEW AGAIN'
 end
 snapshot(p,"Apply Analysis Master Plan")
 p.master=p.master or{};p.master.eq=p.master.eq or{};p.master.compressor=p.master.compressor or{};p.master.limiter=p.master.limiter or{}
 p.master.gain=clamp(tonumber(plan.gain)or p.master.gain or 1,0,2)
 p.master.eq.low=clamp(tonumber(plan.eq and plan.eq.low)or p.master.eq.low or 0,-12,12)
 p.master.eq.mid=clamp(tonumber(plan.eq and plan.eq.mid)or p.master.eq.mid or 0,-12,12)
 p.master.eq.high=clamp(tonumber(plan.eq and plan.eq.high)or p.master.eq.high or 0,-12,12)
 p.master.compressor={threshold=clamp(tonumber(plan.compressor and plan.compressor.threshold)or-8,-40,0),ratio=clamp(tonumber(plan.compressor and plan.compressor.ratio)or 2,1,12),attack=clamp(tonumber(plan.compressor and plan.compressor.attack)or.02,.001,1),release=clamp(tonumber(plan.compressor and plan.compressor.release)or.18,.01,3),makeup=clamp(tonumber(plan.compressor and plan.compressor.makeup)or 0,-12,12)}
 p.master.limiter.ceiling=clamp(tonumber(plan.limiter and plan.limiter.ceiling)or p.master.limiter.ceiling or.92,.5,1)
 p.master.preset="ANALYSIS";p.masterAnalysis=nil;p.dirty=true
 return true
end

-- Incremental mastered-PCM analysis for the MASTER workspace.  Unlike inspectMaster(),
-- this path never decodes the entire WAV into L/R Lua arrays.  The live filesystem
-- path is read in bounded PCM blocks; cache-only/headless hosts fall back to an
-- immutable byte string while keeping the expensive waveform/FFT work staged.
local function openMasterPcm(rel)
 rel=tostring(rel or "")
 local bytes,file,size
 if not rel:match("^mod_cache/rave_fx/") and love and love.filesystem and type(love.filesystem.newFile)=="function" then
  local ok,f=pcall(love.filesystem.newFile,rel,"r")
  if ok and f and type(f.read)=="function" and type(f.seek)=="function" then
   file=f
   if type(f.getSize)=="function" then local oks,n=pcall(f.getSize,f);if oks then size=tonumber(n)end end
  end
 end
 if file and not size then if file.close then pcall(file.close,file) end;file=nil end
 if not file then bytes=sourceBytes(rel);if type(bytes)~="string" then return nil,"Rendered PCM unavailable"end;size=#bytes end
 local R={file=file,bytes=bytes,size=size or 0,path=rel,closed=false}
 function R:readAt(pos,n)
  pos=math.max(1,math.floor(tonumber(pos)or 1));n=math.max(0,math.floor(tonumber(n)or 0));if n==0 then return""end
  if self.bytes then return self.bytes:sub(pos,pos+n-1)end
  local ok=pcall(self.file.seek,self.file,pos-1);if not ok then return nil end
  local okr,d=pcall(self.file.read,self.file,n);if okr and type(d)=="string"then return d end;return nil
 end
 function R:close()if self.closed then return end;self.closed=true;if self.file and type(self.file.close)=="function"then pcall(self.file.close,self.file)end end
 local meta,why=M._readPcmLayout(R.size,function(pos,n)return R:readAt(pos,n)end)
 if not meta then R:close();return nil,why end
 R.channels,R.rate,R.bits,R.dataPos,R.dataSize=meta.channels,meta.rate,meta.bits,meta.dataPos,meta.dataSize
 R.frameBytes,R.count=meta.blockAlign,meta.frames
 return R
end

function M.newMasterAnalysisJob(p,opts)
 opts=deepcopy(opts or{});local ok,e=M.validate(p);if not ok then return nil,e end
 local serial=tonumber(p._changeSerial)or 0;local force=opts.force~=false;local renderSpan=.68;local scanSpan=.22;local spectrumSpan=.08
 local J={state="ready",progress=0,stage="render",stageLabel="RENDERING MASTER",result=nil,error=nil,cancelled=false,projectSerial=serial,renderJob=nil,reader=nil}
 J.co=coroutine.create(function()
  local r=nil
  if not force and p.render and p.render.path then r=deepcopy(p.render)end
  if not r then
   local path=opts.path or("music_maker/renders/"..slug(p.id)..".wav")
   local rj,re=M.newRenderJob(p,{path=path,cacheKey=path,noAttach=true,effectTail=clamp(tonumber(opts.effectTail)or 0,0,8)})
   if not rj then return nil,re or"Master render could not start"end;J.renderJob=rj
   while rj.state~="done"and rj.state~="error"and rj.state~="cancelled"do
    if J.cancelled then rj:cancel();return nil,"cancelled"end
    local st=rj:update(1);J.stage="render";J.stageLabel=tostring(rj.stageLabel or"RENDERING MASTER");J.progress=renderSpan*clamp(rj.progress or 0,0,1);coroutine.yield(J.progress)
    if st=="error"then return nil,rj.error or"Master render failed"end
   end
   if rj.state~="done"or not rj.result then return nil,rj.error or"Master render cancelled"end;r=rj.result
  end
  if J.cancelled then return nil,"cancelled"end
  J.stage="pcm_open";J.stageLabel="OPENING MASTER PCM";J.progress=renderSpan;coroutine.yield(J.progress)
  local rd,why=openMasterPcm(r.path);if not rd then return nil,why end;J.reader=rd
  local bins=96;local wave={};for i=1,bins do wave[i]={0,0}end
  local count=math.max(1,rd.count or 0);local N=math.min(2048,count);local centerStart=math.max(1,math.floor((count-N)/2)+1);local centerEnd=centerStart+N-1;local center={};local block=8192;local frame=1
  local sumLL,sumRR,sumLR,sumL,sumR,monoSq,stereoSq,clips=0,0,0,0,0,0,0,0
  local sampleWidth=rd.bits/8
  local pcmPeak=0
  local meter=M._masterMeterState(rd.rate)
  J.stage="pcm_scan";J.stageLabel="SCANNING MASTER WAVEFORM"
  while frame<=count do
   if J.cancelled then rd:close();J.reader=nil;return nil,"cancelled"end
   local n=math.min(block,count-frame+1);local raw=rd:readAt(rd.dataPos+(frame-1)*rd.frameBytes,n*rd.frameBytes);if not raw or #raw<n*rd.frameBytes then rd:close();J.reader=nil;return nil,"Master PCM read failed"end
   local at=1
   for k=0,n-1 do
    local l=signedPcm(raw,at,sampleWidth);local rr=l;if rd.channels==2 then rr=signedPcm(raw,at+sampleWidth,sampleWidth)end;at=at+rd.frameBytes;local mono=(l+rr)*.5;local fi=frame+k;local bi=math.min(bins,math.floor((fi-1)*bins/count)+1);if mono<wave[bi][1]then wave[bi][1]=mono end;if mono>wave[bi][2]then wave[bi][2]=mono end;if fi>=centerStart and fi<=centerEnd then center[fi-centerStart+1]=mono end
    pcmPeak=math.max(pcmPeak,math.abs(l),math.abs(rr))
    local en=(l*l+rr*rr)*.5;sumLL=sumLL+l*l;sumRR=sumRR+rr*rr;sumLR=sumLR+l*rr;sumL=sumL+l;sumR=sumR+rr;monoSq=monoSq+mono*mono;stereoSq=stereoSq+en;if math.abs(l)>=.999 or math.abs(rr)>=.999 then clips=clips+1 end;M._masterMeterPush(meter,en,l,rr)
   end
   frame=frame+n;J.progress=renderSpan+scanSpan*clamp((frame-1)/count,0,1);coroutine.yield(J.progress)
  end
  rd:close();J.reader=nil
  J.stage="spectrum";J.stageLabel="ANALYZING MASTER SPECTRUM";local spectrum={};local bands=24;local minF,maxF=50,16000
  for b=1,bands do
   if J.cancelled then return nil,"cancelled"end
   local frac=(b-1)/(bands-1);local freq=minF*(maxF/minF)^frac;local re,im=0,0
   for j=0,N-1 do local x=center[j+1]or 0;local w=.5-.5*math.cos(2*math.pi*j/math.max(1,N-1));local ph=2*math.pi*freq*j/rd.rate;re=re+x*w*math.cos(ph);im=im-x*w*math.sin(ph)end
   spectrum[b]=clamp(math.sqrt(re*re+im*im)/math.max(1,N)*4,0,1);J.progress=renderSpan+scanSpan+spectrumSpan*(b/bands);coroutine.yield(J.progress)
  end
  if(tonumber(p._changeSerial)or 0)~=serial then return nil,"Project changed during master analysis; analyze again"end
  J.stage="commit";J.stageLabel="APPLYING MASTER ANALYSIS";J.progress=.99;coroutine.yield(J.progress);if J.cancelled then return nil,"cancelled"end
  if(tonumber(p._changeSerial)or 0)~=serial then return nil,"Project changed during master analysis; analyze again"end
  local rms=math.sqrt(stereoSq/count);local peak=pcmPeak;local crest=(rms>1e-9 and peak>1e-9)and(20*log10(peak/rms))or 0
  local den=math.sqrt(math.max(1e-12,sumLL*sumRR));local corr=clamp(sumLR/den,-1,1);local lrms=math.sqrt(sumLL/math.max(1,count));local rrms=math.sqrt(sumRR/math.max(1,count));local balance=(lrms+rrms)>1e-9 and clamp((rrms-lrms)/(lrms+rrms),-1,1)or 0;local width=clamp((1-corr)*.5,0,1)
  local stereoR=rms;local monoR=math.sqrt(monoSq/math.max(1,count));local monoLoss=stereoR>1e-12 and 20*log10(math.max(1e-12,monoR/stereoR))or 0
  local out=M._masterMeterSummary(meter);out.peak=peak;out.rms=rms;out.peakDb=peak>1e-9 and 20*log10(peak)or-120;out.rmsDb=rms>1e-9 and 20*log10(rms)or-120;out.crestDb=crest;out.duration=count/rd.rate;out.waveform=wave;out.spectrum=spectrum;out.rate=rd.rate;out.frames=count;out.correlation=corr;out.width=width;out.balance=balance;out.monoLossDb=monoLoss;out.dcLeft=sumL/count;out.dcRight=sumR/count;out.clippedFramePercent=clips/count*100
  local loud=(out.r128Standard and out.r128Standard.integratedLUFS)or out.loudnessEstimateDb
  local low,mid,high=0,0,0;for i,v in ipairs(spectrum)do if i<=8 then low=low+v elseif i<=16 then mid=mid+v else high=high+v end end;out.spectral={low=low/8,mid=mid/8,high=high/8};local target,targetKey=M.masterTarget(p);out.target=targetKey;out.targetGainDb=clamp((target.rmsDb or-14)-loud,-18,18);out.targetPeakDb=target.truePeakDb;out.recommendations=M.masterRecommendations(p,out)
  out.sourceProjectSerial=serial;out.sourceProjectId=tostring(p.id or'')
  p.render=r;p.masterAnalysis=out;return out
 end)
 function J:update(blocks)
  if self.state=="done"or self.state=="error"or self.state=="cancelled"then return self.state end;if self.cancelled then self.state="cancelled";return self.state end;blocks=math.max(1,math.floor(tonumber(blocks)or 1));self.state=self.stage=="render"and"rendering"or"analyzing"
  for _=1,blocks do if coroutine.status(self.co)=="dead"then break end;local okr,a,b=coroutine.resume(self.co);if not okr then if self.reader then self.reader:close();self.reader=nil end;self.error=tostring(a);self.state="error";return self.state end;if coroutine.status(self.co)=="dead"then if a then self.result=a;self.progress=1;self.state="done"else self.error=tostring(b or"master analysis failed");self.state=self.cancelled and"cancelled"or"error"end;return self.state else self.progress=tonumber(a)or self.progress;self.state=self.stage=="render"and"rendering"or"analyzing"end end;return self.state
 end
 function J:cancel()
  if self.state=="done"or self.state=="error"or self.state=="cancelled"then return self.state end;self.cancelled=true;if self.renderJob and self.renderJob.cancel then self.renderJob:cancel()end;if self.reader then self.reader:close();self.reader=nil end;if coroutine.status(self.co)=="suspended"then pcall(coroutine.resume,self.co)end;self.state="cancelled";return self.state
 end
 return J
end

function M.newRenderJob(p,opts)
 opts=deepcopy(opts or {})
 local budgetOk,budgetError=M._legacyWavExportBudget(p,opts)
 if not budgetOk then return nil,budgetError end
 local reservedPath=nil
 if opts.portableExport==true or (type(opts.path)=="string" and opts.path:match("^exports/")) then
  local safe,problem,diskSafe=M._safeProjectExportPath(opts.path)
  if not safe then return nil,problem end
  reservedPath=safe;M._activeProjectExportPaths[safe]=true
  opts.path=safe;opts.cacheKey=safe;opts._reservedExport=true;opts._exportDiskSafe=diskSafe
 end
 local serial=tonumber(p and p._changeSerial) or 0;local renderProject=M._copyLiveProject(p);renderProject._autosaveClock=nil
 local stagedPreflight=opts.preflight==true;local preflightSpan=stagedPreflight and clamp(tonumber(opts.preflightProgress)or .05,.01,.25)or 0
 opts.preflight=nil;opts.preflightProgress=nil
 local J={progress=0,state="ready",result=nil,error=nil,cancelled=false,projectSerial=serial,stage=stagedPreflight and"preflight"or"render",stageLabel=stagedPreflight and"CHECKING ARRANGEMENT"or"RENDERING AUDIO",preflight=nil,exportPath=reservedPath}
 local function releaseExportName()if reservedPath then M._activeProjectExportPaths[reservedPath]=nil;reservedPath=nil end end
 J.co=coroutine.create(function()
  local renderOpts=deepcopy(opts)
  if stagedPreflight then
   local songDuration=M.duration(renderProject);local events,eventErr=buildEvents(renderProject,songDuration,function(stage,progress)
    J.stage="preflight";J.stageLabel=stage=="analysis_sort"and"SORTING SONG EVENTS"or(stage=="analysis_chokes"and"CHECKING CHOKE GROUPS"or"CHECKING ARRANGEMENT")
    J.progress=preflightSpan*clamp(tonumber(progress)or 0,0,1);coroutine.yield(J.progress);return not J.cancelled
   end)
   if not events then return nil,eventErr or"Event compilation failed"end
   local pf=M.preflight(renderProject,{eventCount=#events});J.preflight=pf
   if not pf.ok then return nil,"Preflight failed: "..tostring(pf.errors[1]or"unknown project error")end
   renderOpts.events=events;J.stage="render";J.stageLabel="RENDERING AUDIO";J.progress=preflightSpan;coroutine.yield(J.progress);if J.cancelled then return nil,"cancelled"end
  end
  renderOpts.yieldFn=function(progress)
   if stagedPreflight then J.progress=preflightSpan+(1-preflightSpan)*clamp(progress,0,1)else J.progress=clamp(progress,0,1)end
   coroutine.yield(J.progress);return not J.cancelled
  end
  local r,e=M.render(renderProject,renderOpts);if J.cancelled then return nil,"cancelled"end;return r,e
 end)
 function J:update(blocks)
  if self.state=="done" or self.state=="error" or self.state=="cancelled" then return self.state end;if self.cancelled then self.state="cancelled";return self.state end;self.state=self.stage=="preflight"and"preparing"or"rendering";blocks=math.max(1,math.floor(tonumber(blocks) or 1))
  for _=1,blocks do if coroutine.status(self.co)=="dead" then break end;local ok,a,b=coroutine.resume(self.co);if not ok then local sink=reservedPath and M._activeMultipartWavSinks[reservedPath];if sink then sink:abort()end;releaseExportName();self.error=tostring(a);self.state="error";return self.state end;if coroutine.status(self.co)=="dead" then releaseExportName();if a then self.result=a;self.progress=1;self.state="done" else self.error=tostring(b or "render failed");self.state=self.cancelled and"cancelled"or"error" end;return self.state else self.progress=tonumber(a) or self.progress;self.state=self.stage=="preflight"and"preparing"or"rendering" end end;return self.state
 end
 function J:cancel()
  if self.state=="done" or self.state=="error" or self.state=="cancelled" then return self.state end
  self.cancelled=true
  -- Resume one suspended quantum so either event preparation exits before file
  -- creation or M.render closes/removes an already-open partial streaming sink.
  if coroutine.status(self.co)=="suspended" and(self.state=="preparing"or self.state=="rendering")then pcall(coroutine.resume,self.co)end
  local sink=reservedPath and M._activeMultipartWavSinks[reservedPath];if sink then sink:abort()end
  releaseExportName();self.state="cancelled";return self.state
 end
 return J
end

-- A second freeze must never overwrite the PCM retained by a saved
-- project, an Undo state, or another in-flight render. Claim separate
-- cache paths even when two requests share the same clock second.
function M._freezeRenderKey(p)
 for attempt=1,1024 do
  local key="music_maker/freeze/"..slug(p.id).."_"..newId("freeze")..".wav"
  if cacheRead(key)==nil then return key end
 end
 return nil,"No unused track freeze destination"
end
function M.newFreezeTrackJob(p,trackId)
 local tr=trackById(p,trackId);if not tr then return nil,"Track not found"end;if tr.frozen then return nil,"Track is already frozen"end
 local serial=tonumber(p._changeSerial)or 0;local source=deepcopy({patterns=tr.patterns,synth=tr.synth,effects=tr.effects,automation=tr.automation,sends=tr.sends});local temp=M._copyLiveProject(p);temp.render=nil;temp.master={gain=1,eq={low=0,mid=0,high=0},compressor={threshold=0,ratio=1,attack=.02,release=.1,makeup=0},limiter={ceiling=1}}
 for _,t in ipairs(temp.tracks or{})do if t.id~=trackId then t.mute=true;t.solo=false else t.mute=false;t.solo=false;t.volume=1;t.pan=0;t.frozen=false;t.freezeCache=nil;t.freezeSource=nil end end
 local key,problem=M._freezeRenderKey(p);if not key then return nil,problem end;local render,e=M.newRenderJob(temp,{path=key,cacheKey=key,noAttach=true});if not render then return nil,e end
 local J={state="ready",progress=0,stage="render",stageLabel="RENDERING TRACK FREEZE",result=nil,error=nil,cancelled=false,projectSerial=serial,trackId=trackId,renderJob=render}
 function J:update(blocks)
  if self.state=="done"or self.state=="error"or self.state=="cancelled"then return self.state end;if self.cancelled then self.state="cancelled";return self.state end;blocks=math.max(1,math.floor(tonumber(blocks)or 1));self.state="rendering"
  local st=render:update(blocks);self.progress=clamp(render.progress or 0,0,1);self.stage=render.stage or"render";self.stageLabel=tostring(render.stageLabel or"RENDERING TRACK FREEZE")
  if st=="error"then self.error=render.error or"Track freeze render failed";self.state="error";return self.state elseif st=="cancelled"then self.state="cancelled";return self.state elseif st~="done"then return self.state end
  if(tonumber(p._changeSerial)or 0)~=serial then self.error="Project changed during track freeze; freeze again";self.state="error";return self.state end
  local live=trackById(p,trackId);if not live or live.frozen then self.error="Track changed during track freeze; freeze again";self.state="error";return self.state end
  snapshot(p,"Freeze Track");live=trackById(p,trackId);live.freezeSource=deepcopy(source);live.frozen=true;live.freezeCache=render.result.path;live.patterns={};live.synth=nil;live.effects={};live.automation={};p.dirty=true;self.result=live.freezeCache;self.progress=1;self.stage="commit";self.stageLabel="TRACK FREEZE READY";self.state="done";return self.state
 end
 function J:cancel()if self.state=="done"or self.state=="error"or self.state=="cancelled"then return self.state end;self.cancelled=true;if render and render.cancel then render:cancel()end;self.state="cancelled";return self.state end
 return J
end

function M.freezeTrack(p,trackId)
 local tr=trackById(p,trackId);if not tr then return nil,"Track not found" end;if tr.frozen then return true,tr.freezeCache end
 local source=deepcopy({patterns=tr.patterns,synth=tr.synth,effects=tr.effects,automation=tr.automation,sends=tr.sends})
 local temp=M._copyLiveProject(p);temp.render=nil;temp.master={gain=1,eq={low=0,mid=0,high=0},compressor={threshold=0,ratio=1,attack=.02,release=.1,makeup=0},limiter={ceiling=1}}
 for _,t in ipairs(temp.tracks or {}) do if t.id~=trackId then t.mute=true;t.solo=false else t.mute=false;t.solo=false;t.volume=1;t.pan=0;t.frozen=false;t.freezeCache=nil;t.freezeSource=nil end end
 local key,problem=M._freezeRenderKey(p);if not key then return nil,problem end;local r,e=M.render(temp,{path=key,cacheKey=key,noAttach=true});if not r then return nil,e end
 snapshot(p,"Freeze Track");tr.freezeSource=source;tr.frozen=true;tr.freezeCache=r.path;tr.patterns={};tr.synth=nil;tr.effects={};tr.automation={};p.dirty=true;return true,r.path
end
function M.unfreezeTrack(p,trackId) local tr=trackById(p,trackId);if not tr or not tr.frozen then return false end;snapshot(p,"Unfreeze Track");if tr.freezeSource then tr.patterns=tr.freezeSource.patterns;tr.synth=tr.freezeSource.synth;tr.effects=tr.freezeSource.effects;tr.automation=tr.freezeSource.automation;tr.sends=tr.freezeSource.sends or tr.sends end;tr.freezeSource=nil;tr.freezeCache=nil;tr.frozen=false;p.dirty=true;return true end
local function renderedSource(path)
 if not(love and love.audio and love.audio.newSource) then return nil,"Audio runtime unavailable" end;local ok,src=pcall(love.audio.newSource,path,"stream");if ok and src then return src end
 local key=tostring(path or ""):match("^mod_cache/rave_fx/(.+)$");local bytes=key and cacheRead(key) or nil;if bytes and love.filesystem and love.filesystem.newFileData then local okd,fd=pcall(love.filesystem.newFileData,bytes,"music-maker-preview.wav");if okd and fd then ok,src=pcall(love.audio.newSource,fd,"static");if ok and src then return src end end end;return nil,"Rendered audio could not be opened"
end
function M.sourceFromRender(path) return renderedSource(path) end
function M.newTransport(p,transportOptions)
 transportOptions=transportOptions or{}
 -- Saved loop regions are part of a song, not disposable transport state. A
 -- reopened project must play the SAME bar range without a second UI toggle.
 local duration=M.duration(p);local saved=type(p.loop)=="table"and p.loop or{}
 local a=clamp(tonumber(saved.startBar)or 0,0,100000)
 local b=clamp(tonumber(saved.endBar)or(a+4),0,100000)
 local start=clamp(M.secondsAtBar(p,a),0,duration)
 local finish=clamp(M.secondsAtBar(p,b),0,duration)
 local enabled=saved.enabled==true and finish>start+.001
 local T={project=p,source=nil,render=nil,state="stopped",fastPreview=transportOptions.fastPreview==true,previewActive=false,loopEnabled=enabled,loopStart=enabled and start or 0,loopEnd=enabled and finish or duration,job=nil,prepareProgress=0,pendingPlay=false,refreshJob=nil,refreshRequestedSerial=nil,refreshDebounce=0,refreshProgress=0,prepareRestartSerial=nil,prepareRestartRevision=nil,prepareDebounce=0,audioRevision=0,preparedAudioRevision=nil,refreshRequestedRevision=nil}
 local function serialNow(self) return tonumber(self.project and self.project._changeSerial) or 0 end
 local function releaseSource(src,stopFirst)
  if not src then return end;if stopFirst and src.stop then pcall(src.stop,src) end;if src.release then pcall(src.release,src) end
 end
 -- Source:play may throw or return false on a device that cannot start audio.
 -- Do not describe that as PLAYING, and never discard the old audition until
 -- the replacement has actually started.
 local function rawPosition(src)
  local ok,position=pcall(src.tell,src,"seconds")
  if ok and type(position)=="number" and position>=0 and position<math.huge then return position end
 end
 local function playSource(src,target)
  if not src or type(src.play)~="function" then return nil,"Audio source has no Play method" end
  local clock=love and love.timer and love.timer.getTime
  local before
  if clock and src.isPlaying and src.tell and src.seek then
   local ok,running=pcall(src.isPlaying,src)
   if ok and running==false then
    before=target or rawPosition(src)
   end
  end
  local started=before and before>0 and clock()
  local ok,result,reason=pcall(src.play,src)
  if not ok then return nil,"Audio playback failed: "..tostring(result) end
  if result==false then return nil,"Audio playback failed: "..tostring(reason or "source rejected Play") end
  if started then
   -- A non-running LÖVE stream can apply its queued seek twice on Play.
   -- Allow elapsed wall time plus one audio buffer before correcting a jump.
   local actual=rawPosition(src)
   local elapsed=math.max(0,clock()-started)
   if actual and actual>before+elapsed+.025 then
    local corrected,accepted=pcall(src.seek,src,before,"seconds")
    if not corrected or accepted==false then
     local paused,done=pcall(src.pause,src)
     if not paused or done==false then pcall(src.stop,src) end
     return nil,"Audio playback could not restore the requested position",before
    end
   end
  end
  return true
 end
 -- LÖVE stream sources can rewind to zero when they reach EOF. Require a
 -- previously advancing source near the rendered end and sustained stopped
 -- reports before changing transport state or restarting an end-of-song loop.
 local heldSource,heldPosition
 local function clearHeldPosition() heldSource,heldPosition=nil,nil end
 local observedSource,observedRender,lastPlayingPosition,stoppedSeconds
 local function resetEndObservation()
  observedSource,observedRender,lastPlayingPosition,stoppedSeconds=nil,nil,nil,0
 end
 local function reachedSourceEnd(self,dt)
  local src=self.source
  if heldSource and heldSource~=src then clearHeldPosition() end
  if self.state~="playing" or self.previewActive or self.job or self.refreshJob or self.refreshRequestedRevision
    or self.pendingPlay or self.pendingSeekTarget or self.pendingSeekPlay or not src or not self.render or self.render.preview
    or type(src.tell)~="function" or type(src.isPlaying)~="function" then
   if self.state=="playing" then clearHeldPosition() end
   resetEndObservation();return false
  end
  if observedSource~=src or observedRender~=self.render then
   clearHeldPosition();resetEndObservation();observedSource,observedRender=src,self.render
  end
  local okPos,pos=pcall(src.tell,src,"seconds")
  local okPlaying,playing=pcall(src.isPlaying,src)
  local duration=tonumber(self.render.duration)
  if not okPos or type(pos)~="number" or pos~=pos or pos<0 or not okPlaying or type(playing)~="boolean"
    or pos==math.huge or not duration or duration<=0 or duration~=duration or duration==math.huge then
   clearHeldPosition();resetEndObservation();return false
  end
  if playing then clearHeldPosition();lastPlayingPosition=pos;stoppedSeconds=0;return false end
  local window=math.min(duration*.5,math.max(.15,math.min(.5,dt*2)))
  -- A stopped mid-song stream can rewind to zero even though no command
  -- moved the playhead. Hold the last confirmed native position, and allow
  -- brief backend stalls to recover without seeking or starting the source.
  if heldSource==src or (stoppedSeconds==0 and lastPlayingPosition and lastPlayingPosition>.02
    and lastPlayingPosition<duration-window and pos<duration-.02) then
   heldSource,heldPosition=src,lastPlayingPosition
   stoppedSeconds=stoppedSeconds+math.min(dt,.06)
   if stoppedSeconds>=.60 then self.state="paused" end
   return false
  end
  if not lastPlayingPosition or (stoppedSeconds==0 and pos<duration-.02 and lastPlayingPosition<duration-window) or
    (pos>.02 and pos<duration-.02) then
   stoppedSeconds=0;return false
  end
  stoppedSeconds=stoppedSeconds+math.min(dt,.06)
  return stoppedSeconds>=.12
 end
 local function startPlayback(self,src)
  resetEndObservation()
  src=src or self.source
  if heldSource and heldSource==src then
   local ok,accepted=pcall(src.seek,src,heldPosition,"seconds")
   if not ok or accepted==false then
    self.pendingPlay=false;self.state="paused";self.error="Cannot resume interrupted audio at the held position"
    return nil,self.error
   end
  end
  local ok,why,retry=playSource(src,heldSource==src and heldPosition or nil)
  if not ok then
   self.pendingPlay=false;self.error=why
   if retry then heldSource,heldPosition=src,retry;self.state="paused" else self.state="error" end
   return nil,why
  end
  clearHeldPosition()
  self.state="playing";self.error=nil;if self.previewActive and not self.refreshJob and not self.refreshRequestedRevision then self.refreshRequestedSerial=serialNow(self);self.refreshRequestedRevision=self.audioRevision or 0;self.refreshDebounce=0 end;return true
 end
 local function attach(self,r,serial,state,audioRevision)
  local src,why=renderedSource(r.path);if not src then return nil,why end
  if heldPosition and not heldSource then
   heldSource,heldPosition=src,clamp(heldPosition,0,tonumber(r.duration) or heldPosition)
   self._resumePosition=nil
  end
  self.render=r;self.source=src;if not r.preview then if not self.loopEnabled then self.loopEnd=r.duration else self.loopEnd=clamp(self.loopEnd or r.duration,self.loopStart or 0,r.duration) end end;self.preparedSerial=tonumber(serial) or serialNow(self);self.preparedAudioRevision=tonumber(audioRevision)or(self.audioRevision or 0);self.prepareProgress=1;self.state=state or"stopped";return true
 end
 local function refreshPath(self,serial)
  local id=slug((self.project and self.project.id)or"project");local current=tostring(self.render and self.render.path or"");local slot=current:find("_live_a%.wav$")and"b"or"a";return "music_maker/renders/"..id.."_live_"..slot..".wav"
 end
 local function beginRefresh(self,serial,revision)
  if self.refreshJob then self.refreshJob:cancel();self.refreshJob=nil end;local path=refreshPath(self,serial);self.refreshProgress=0;self.refreshJob=M.newRenderJob(self.project,{path=path,cacheKey=path,noAttach=true,cacheOnly=true,captureMeterTrace=true,transportTrackMix=true});self.refreshJob.projectSerial=tonumber(serial)or serialNow(self);self.refreshJob.audioRevision=tonumber(revision)or(self.audioRevision or 0);return true
 end
 -- Both prepare APIs may explicitly replace the paused render. Keep the
 -- intent through a failed prepare too, until a new source actually attaches.
 local function detachForPrepare(self)
  if heldSource and heldSource==self.source then
   self._resumePosition=heldPosition;heldSource=nil
  end
  releaseSource(self.source,false);self.source=nil
 end
 function T:prepare(force)
  local serial=serialNow(self);local revision=self.audioRevision or 0;if self.source and not force and self.preparedAudioRevision==revision then self.preparedSerial=serial;return true end;detachForPrepare(self);if self.job then self.job:cancel()end;self.job=nil;if self.refreshJob then self.refreshJob:cancel()end;self.refreshJob=nil;self.refreshRequestedSerial=nil;self.refreshRequestedRevision=nil;self.prepareRestartSerial=nil;self.prepareRestartRevision=nil;local r,e=M.render(self.project,{cacheOnly=true,noAttach=true,captureMeterTrace=true,transportTrackMix=true});if not r then return nil,e end;return attach(self,r,serial,"stopped",revision)
 end
 function T:beginPrepare(force)
  local serial=serialNow(self);local revision=self.audioRevision or 0;if self.source and not force and self.preparedAudioRevision==revision then self.preparedSerial=serial;return true end;detachForPrepare(self);if self.job then self.job:cancel() end;if self.refreshJob then self.refreshJob:cancel();self.refreshJob=nil end;self.refreshRequestedSerial=nil;self.refreshRequestedRevision=nil;self.prepareRestartSerial=nil;self.prepareRestartRevision=nil;self.prepareProgress=0;self.state="preparing";local previewBars=2
  local first=(self.project.arrangement or{})[1]
  local quick=self.fastPreview and self.pendingPlay and not self.pendingSeekTarget and first and (tonumber(first.startBar)or 0)<.001 and M.duration(self.project)>M.secondsAtBar(self.project,previewBars)+.01
  local renderOptions={cacheOnly=true,captureMeterTrace=true,transportTrackMix=true}
  if quick then renderOptions.previewBars=previewBars;renderOptions.path="music_maker/renders/"..slug(self.project.id).."_audition.wav" end
  self.job=M.newRenderJob(self.project,renderOptions);self.job.previewMode=quick==true;self.job.projectSerial=serial;self.job.audioRevision=revision;return true
 end
 function T:play()
  local ok,e=self:prepare(false);if not ok then return nil,e end;if self._resumePosition and self.source and self.source.seek then pcall(self.source.seek,self.source,clamp(self._resumePosition,0,(self.render and self.render.duration)or 0),"seconds");self._resumePosition=nil end;return startPlayback(self)
 end
 function T:playAsync()
  local serial=serialNow(self);if self.source and self.preparedAudioRevision==(self.audioRevision or 0) then local ok,why=startPlayback(self);if not ok then return nil,why end;self.preparedSerial=serial;return true elseif self.source then local ok,why=startPlayback(self);if not ok then return nil,why end;self:projectChanged(true);return true end;self.pendingPlay=true;return self:beginPrepare(false)
 end
 function T:pause() if self.state=="preparing" then self.pendingPlay=false;return true end;if self.source and self.source.pause then pcall(self.source.pause,self.source) end;self.state="paused";return true end
 function T:toggleAsync() if self.state=="playing" then return self:pause() elseif self.state=="preparing" then self.pendingPlay=not self.pendingPlay;if not self.pendingPlay and self.job and self.job.previewMode then return self:beginPrepare(false)end;return true elseif self.state=="paused" and self.source then return startPlayback(self) else return self:playAsync() end end
 function T:toggle() if self.state=="playing" then return self:pause() elseif self.state=="paused" and self.source then return startPlayback(self) else return self:play() end end
 function T:stop() clearHeldPosition();self._resumePosition=nil;resetEndObservation();if self.previewActive then releaseSource(self.source,true);self.source=nil;self.render=nil;self.preparedAudioRevision=nil end;self.previewActive=false;self.pendingPlay=false;self.pendingSeekTarget=nil;self.pendingSeekPlay=false;if self.job then self.job:cancel();self.job=nil end;if self.refreshJob then self.refreshJob:cancel();self.refreshJob=nil end;self.refreshRequestedSerial=nil;self.refreshRequestedRevision=nil;self.prepareRestartSerial=nil;self.prepareRestartRevision=nil;self.refreshProgress=0;if self.source and self.source.stop then pcall(self.source.stop,self.source) end;self.state="stopped";return true end
 function T:seek(sec) clearHeldPosition();resetEndObservation();if not self.source then local ok,e=self:prepare(false);if not ok then return nil,e end end;sec=clamp(sec or 0,0,(self.render and self.render.duration) or M.duration(self.project));if self.source.seek then pcall(self.source.seek,self.source,sec,"seconds") end;self._resumePosition=nil;self.pendingSeekTarget=nil;self.pendingSeekPlay=false;return sec end
 -- Handing a live scene to the arrangement requires a successful seek and
 -- start on the prepared source. A rejected seek must leave the scene audible.
 function T:playAt(sec)
  local src=self.source
  if not src or type(src.seek)~="function" then return nil,"Arrangement source cannot seek" end
  if sec<0 or sec>=(self.render and self.render.duration or M.duration(self.project)) then
   return nil,"Playhead is outside the rendered arrangement"
  end
  local positioned,accepted=pcall(src.seek,src,sec,"seconds")
  if not positioned or accepted==false then return nil,"Arrangement source rejected seek" end
  clearHeldPosition()
  self._resumePosition=nil;self.pendingSeekTarget=nil;self.pendingSeekPlay=false;self.pendingPlay=false
  local ok,why=startPlayback(self)
  if not ok and src.stop then pcall(src.stop,src)end
  return ok,why
 end
 function T:seekAsync(sec,playAfter)
  clearHeldPosition();resetEndObservation()
  sec=clamp(sec or 0,0,(self.render and self.render.duration)or M.duration(self.project));self.pendingSeekTarget=sec;self._resumePosition=sec;self.pendingSeekPlay=playAfter==true
  if self.source and not(self.previewActive and self.render and sec>=(self.render.duration or 0)-.001) then
   if self.source.seek then pcall(self.source.seek,self.source,sec,"seconds")end;self._resumePosition=nil;self.pendingSeekTarget=nil
   if playAfter then local ok,why=startPlayback(self);if not ok then self.pendingSeekPlay=false;return nil,why end end
   self.pendingSeekPlay=false;return sec
  end
  if self.previewActive then self.refreshRequestedSerial=serialNow(self);self.refreshRequestedRevision=self.audioRevision or 0;self.refreshDebounce=0;return sec end
  if self.state=="preparing" and self.job then self.pendingPlay=self.pendingPlay or(playAfter==true);return sec end
  self.pendingPlay=playAfter==true;local ok,e=self:beginPrepare(false);if not ok then self.pendingSeekTarget=nil;self.pendingSeekPlay=false;self._resumePosition=nil;return nil,e end;return sec
 end
 function T:tell() if heldSource and heldSource==self.source then return heldPosition end;if self.source and self.source.tell then local ok,v=pcall(self.source.tell,self.source,"seconds");if ok and tonumber(v) then return v end end;return tonumber(self._resumePosition)or 0 end
 function T:setLoop(a,b,enabled)
  local duration=M.duration(self.project)
  if enabled==false then self.loopEnabled=false;return true end
  local start=clamp(tonumber(a)or 0,0,duration)
  local finish=clamp(tonumber(b)or duration,0,duration)
  if finish<=start+.001 then return nil,"Loop end must follow loop start within the song"end
  self.loopStart,self.loopEnd,self.loopEnabled=start,finish,true
  return true
 end
 -- A loop is authored in musical bars. Recompute its actual seconds whenever
 -- an edit changes the tempo grid or the arrangement duration; otherwise a
 -- still-playing preview repeats the WRONG beats after changing BPM.
 function T:syncSavedLoop()
  local saved=self.project and self.project.loop
  if type(saved)~="table" then return false end
  local duration=M.duration(self.project)
  -- Undo/redo, project reload, and the approved loop switch may disable the
  -- song's persisted region without calling setLoop on this transport.
  if saved.enabled~=true then
   self.loopEnabled=false;self.loopEnd=duration;self.loopError=nil
   return false
  end
  local a=clamp(M.secondsAtBar(self.project,tonumber(saved.startBar)or 0),0,duration)
  local b=clamp(M.secondsAtBar(self.project,tonumber(saved.endBar)or 0),0,duration)
  if b<=a+.001 then
   self.loopEnabled=false;self.loopStart=0;self.loopEnd=duration
   self.loopError="Saved loop is outside the current song"
   return nil,self.loopError
  end
  self.loopStart,self.loopEnd,self.loopEnabled=a,b,true;self.loopError=nil
  return true
 end
 function T:projectChanged(audioChanged)
  self:syncSavedLoop()
  local serial=serialNow(self);self.error=nil;self.refreshError=nil
  if audioChanged==false then
   if self.refreshRequestedRevision or self.refreshJob then self.refreshRequestedSerial=serial elseif self.source and self.preparedAudioRevision==(self.audioRevision or 0) then self.preparedSerial=serial end
   return true
  end
  self.audioRevision=(self.audioRevision or 0)+1;local revision=self.audioRevision
  if self.state=="playing" or self.state=="paused" then
   if self.source then self.refreshRequestedSerial=serial;self.refreshRequestedRevision=revision;self.refreshDebounce=.16;if self.refreshJob and self.refreshJob.audioRevision~=revision then self.refreshJob:cancel();self.refreshJob=nil;self.refreshProgress=0 end;return true end
  elseif self.state=="preparing" then
   if self.job then self.job:cancel();self.job=nil end;self.prepareRestartSerial=serial;self.prepareRestartRevision=revision;self.prepareDebounce=.12;self.prepareProgress=0;return true
  end
  if self.job then self.job:cancel();self.job=nil end;if self.refreshJob then self.refreshJob:cancel();self.refreshJob=nil end;self.refreshRequestedSerial=nil;self.refreshRequestedRevision=nil;self.prepareRestartSerial=nil;self.prepareRestartRevision=nil;self.refreshProgress=0;local pos=self:tell();releaseSource(self.source,false);self.source=nil;self.render=nil;self.prepareProgress=0;self._resumePosition=pos;self.state="stopped";return true
 end
 function T:update(dt)
  dt=math.max(0,tonumber(dt)or 0);local previewAttached=false
  if self.state=="preparing" and not self.job and self.prepareRestartSerial then self.prepareDebounce=math.max(0,(self.prepareDebounce or 0)-dt);if self.prepareDebounce<=0 then local serial=self.prepareRestartSerial;local revision=self.prepareRestartRevision or(self.audioRevision or 0);self.prepareRestartSerial=nil;self.prepareRestartRevision=nil;local previewBars=2;local first=(self.project.arrangement or{})[1]
   local quick=self.fastPreview and self.pendingPlay and not self.pendingSeekTarget and first and (tonumber(first.startBar)or 0)<.001 and M.duration(self.project)>M.secondsAtBar(self.project,previewBars)+.01
   local opts={cacheOnly=true,captureMeterTrace=true,transportTrackMix=true};if quick then opts.previewBars=previewBars;opts.path="music_maker/renders/"..slug(self.project.id).."_audition.wav"end
   self.job=M.newRenderJob(self.project,opts);self.job.previewMode=quick==true;self.job.projectSerial=serial;self.job.audioRevision=revision;self.prepareProgress=0 end end
  if self.job then local st=self.job:update(3);self.prepareProgress=self.job.progress or self.prepareProgress;if st=="done" then local job=self.job;local r=job.result;self.job=nil;local ok,e=attach(self,r,serialNow(self),"stopped",job.audioRevision);if not ok then self.state="error";self.error=e;return end;if self._resumePosition and self.source and self.source.seek then pcall(self.source.seek,self.source,clamp(self._resumePosition,0,r.duration or 0),"seconds");self._resumePosition=nil end;self.pendingSeekTarget=nil;self.pendingSeekPlay=false;if self.pendingPlay then self.pendingPlay=false;local played,why=startPlayback(self);if not played then self.previewActive=job.previewMode==true and r.preview==true;return end end
   self.previewActive=job.previewMode==true and r.preview==true
   previewAttached=self.previewActive
   if self.previewActive and self.source then
    if self.source.setLooping then pcall(self.source.setLooping,self.source,true) end
    self.refreshRequestedSerial=serialNow(self);self.refreshRequestedRevision=self.audioRevision or 0;self.refreshDebounce=0
   end
   if (self.audioRevision or 0)~=self.preparedAudioRevision then self:projectChanged(true) else self.preparedSerial=serialNow(self) end elseif st=="error" then
   local failed=self.job;local why=failed.error;self.job=nil
   -- An empty opening section should not turn Play into an error just because
   -- the two-bar audition has no notes. Prepare the actual full song instead.
   if failed.previewMode and (why=="Timeline contains no audible events" or why=="Arrangement contains no audible events") then
    self.job=M.newRenderJob(self.project,{cacheOnly=true,captureMeterTrace=true,transportTrackMix=true});self.job.previewMode=false;self.job.projectSerial=serialNow(self);self.job.audioRevision=self.audioRevision or 0;self.prepareProgress=0;self.state="preparing";self.error=nil
   else self.error=why;self.pendingSeekTarget=nil;self.pendingSeekPlay=false;self._resumePosition=nil;self.state="error" end
  elseif st=="cancelled" then self.job=nil;if self.state=="preparing" and not self.prepareRestartSerial then self.pendingSeekTarget=nil;self.pendingSeekPlay=false;self._resumePosition=nil;self.state="stopped" end end end
  if not previewAttached and self.refreshRequestedRevision and self.source and (self.state=="playing" or self.state=="paused") and not self.refreshJob then self.refreshDebounce=math.max(0,(self.refreshDebounce or 0)-dt);if self.refreshDebounce<=0 then beginRefresh(self,self.refreshRequestedSerial,self.refreshRequestedRevision) end end
  if self.refreshJob then
   local st=self.refreshJob:update(3);self.refreshProgress=self.refreshJob.progress or self.refreshProgress
   if st=="done" then
    local job=self.refreshJob;local r=job.result;self.refreshJob=nil;local requestedRevision=self.refreshRequestedRevision;local currentSerial=serialNow(self)
    if requestedRevision and job.audioRevision~=requestedRevision then self.refreshProgress=0;self.refreshDebounce=.08
    else
     local src,why=renderedSource(r.path)
     if not src then self.refreshError=why;self.refreshProgress=0;self.refreshRequestedSerial=nil;self.refreshRequestedRevision=nil
     else
      local pos=self.pendingSeekTarget or self:tell();local wasState=self.pendingSeekPlay and"playing"or self.state;local old=self.source;local duration=tonumber(r.duration)or M.duration(self.project);local target=clamp(pos,0,math.max(0,duration-.001));if self.loopEnabled and self.loopEnd then target=clamp(target,self.loopStart or 0,math.min(self.loopEnd,duration)) end;local seekOk=true;if src.seek then local okSeek,seekResult=pcall(src.seek,src,target,"seconds");seekOk=okSeek and seekResult~=false end
      local playOk,playWhy=true,nil;if seekOk and wasState=="playing" then playOk,playWhy=playSource(src,target) end
      if not seekOk or not playOk then
       releaseSource(src,true);self.refreshError=playWhy or "Replacement audio could not seek";self.refreshProgress=0;self.refreshRequestedSerial=nil;self.refreshRequestedRevision=nil
      else
       if heldSource and heldSource==old then
        if wasState=="paused" then heldSource,heldPosition=src,target else clearHeldPosition() end
       end
       releaseSource(old,true);self.source=src;self.render=r;self.previewActive=false;if not self.loopEnabled then self.loopEnd=duration else self.loopEnd=clamp(self.loopEnd or duration,self.loopStart or 0,duration)end;self.preparedSerial=currentSerial;self.preparedAudioRevision=job.audioRevision;self.refreshProgress=1;self.pendingSeekTarget=nil;self.pendingSeekPlay=false;self._resumePosition=nil;self.refreshRequestedSerial=nil;self.refreshRequestedRevision=nil;self.state=wasState;self.refreshError=nil;if (self.audioRevision or 0)~=self.preparedAudioRevision then self.refreshRequestedSerial=currentSerial;self.refreshRequestedRevision=self.audioRevision;self.refreshDebounce=.08;self.refreshProgress=0 end
      end
     end
    end
   elseif st=="error" then self.refreshError=self.refreshJob.error;self.refreshJob=nil;self.refreshProgress=0;self.refreshRequestedSerial=nil;self.refreshRequestedRevision=nil elseif st=="cancelled" then self.refreshJob=nil;self.refreshProgress=0 end
  end
  local ended=reachedSourceEnd(self,dt)
  if self.loopEnabled and self.state=="playing" and (ended or self:tell()>=(self.loopEnd or M.duration(self.project))) then
   clearHeldPosition() -- an authored loop boundary owns its explicit seek
   if self.source and self.source.seek then pcall(self.source.seek,self.source,self.loopStart or 0,"seconds") end
   if self.source then startPlayback(self) end
  elseif ended then
   self:stop()
  end
 end
 function T:invalidate() self.previewActive=false;local pos=self:tell();clearHeldPosition();self.pendingPlay=false;self.pendingSeekTarget=nil;self.pendingSeekPlay=false;if self.job then self.job:cancel();self.job=nil end;if self.refreshJob then self.refreshJob:cancel();self.refreshJob=nil end;self.refreshRequestedSerial=nil;self.refreshRequestedRevision=nil;self.prepareRestartSerial=nil;self.prepareRestartRevision=nil;self.refreshProgress=0;releaseSource(self.source,true);self.source=nil;self.render=nil;self.prepareProgress=0;self._resumePosition=pos;self.state="stopped" end
 function T:position() local sec=self:tell();local bar=M.barAtSeconds(self.project,sec);local beats=tonumber(M.meterAtBar(self.project,bar):match("^(%d+)"))or 4;local whole=math.floor(bar);local beat=(bar-whole)*beats+1;return {seconds=sec,bar=whole+1,beat=beat,bpm=M.bpmAtBar(self.project,bar),state=self.state,duration=M.duration(self.project),prepareProgress=self.prepareProgress or 0,refreshing=self.refreshJob~=nil or self.refreshRequestedRevision~=nil,refreshProgress=self.refreshProgress or 0,preparedSerial=self.preparedSerial,audioRevision=self.audioRevision or 0,preparedAudioRevision=self.preparedAudioRevision,pendingSeek=self.pendingSeekTarget,previewActive=self.previewActive==true} end
 return T
end
-- PASS84: deterministic multi-stem export. Stems render through the same
-- sequencer, routing, sends, bus DSP, master DSP and tail code as the full mix.
-- includeTrackIds gates audible contribution only after event compilation, so
-- an external kick can still drive sidechain envelopes without leaking into a
-- selected track/bus stem.
M.STEM_MODES={"PROCESSED","PREMASTER","DRY"}
local function neutralMasterChain()return{gain=1,eq={low=0,mid=0,high=0},compressor={threshold=0,ratio=1,attack=.02,release=.1,makeup=0},limiter={ceiling=1},preset="NEUTRAL"}end
local function stemMode(mode)mode=tostring(mode or"PROCESSED"):upper();for _,v in ipairs(M.STEM_MODES)do if mode==v then return v end end;return"PROCESSED"end

function M.stemExportTargets(p)
 local out={{key="mix",kind="mix",id="MIX",name="FULL MIX",index=0,default=true}}
 for i,tr in ipairs(p and p.tracks or{})do out[#out+1]={key="track:"..tostring(tr.id),kind="track",id=tr.id,name=tostring(tr.name or("TRACK "..i)),index=i,default=true}end
 local routed={};for _,tr in ipairs(p and p.tracks or{})do local b=tostring(tr.bus or"MASTER");if b~="MASTER"then routed[b]=true end;if tr.sends and tr.sends.auxBus and (tr.sends.auxAmount or 0)>0 then routed[tr.sends.auxBus]=true end end
 local bi=0;for _,name in ipairs(M.busNames(p or{}))do if name~="MASTER"and routed[name]then bi=bi+1;out[#out+1]={key="bus:"..name,kind="bus",id=name,name=name,index=bi,default=false}end end
 return out
end
function M.stemExportPath(p,target,baseDir,mode)
 target=target or{kind="mix",name="FULL MIX",index=0};local base=baseDir or("exports/PokeRaveStems/"..slug(p and p.title or"UNTITLED"));mode=stemMode(mode);local suffix=mode=="PROCESSED"and""or("_"..mode);local stem
 if target.kind=="track"then stem=string.format("%02d_TRACK_%s%s.wav",math.max(1,tonumber(target.index)or 1),slug(target.name or target.id or"TRACK"),suffix)
 elseif target.kind=="bus"then stem=string.format("%02d_BUS_%s%s.wav",50+math.max(1,tonumber(target.index)or 1),slug(target.name or target.id or"BUS"),suffix)
 else stem="00_FULL_MIX"..suffix..".wav"end
 return base.."/"..stem
end
local function stemRenderProject(source,target,mode)
 local q=deepcopy(source);q.undo={};q.redo={};q.render=nil;q.masterAnalysis=nil;mode=stemMode(mode)
 if mode=="PREMASTER"or mode=="DRY"then q.master=neutralMasterChain()end
 if mode=="DRY"then
  for _,tr in ipairs(q.tracks or{})do tr.effects={};tr.sends={reverb=0,delay=0}end
  for _,b in pairs(q.buses or{})do b.effects={};b.sends={reverb=0,delay=0}end
 end
 if not target or target.kind=="mix"then return q,nil,mode end
 local include={};for _,tr in ipairs(q.tracks or{})do tr.solo=false end
 if target.kind=="track"then
  for _,tr in ipairs(q.tracks or{})do if tr.id==target.id then tr.mute=false;include[tr.id]=true end end
 elseif target.kind=="bus"then
  for _,tr in ipairs(q.tracks or{})do
   local direct=(tr.bus or "MASTER")==target.id
   local sends=tr.sends or {}
   local feeds=sends.auxBus==target.id and (sends.auxAmount or 0)>0
   if direct or feeds then tr.mute=false;include[tr.id]=true;tr._auxOnly482=not direct end
   if not feeds then sends.auxBus=nil;sends.auxAmount=nil end
  end
 end
 return q,include,mode
end
-- Pass902: a stem set is not a verified deliverable until every selected
-- source artifact can be read back and a complete batch receipt is committed.
-- The current host's mod cache is NOT a player-visible folder; the batch
-- receipt records provenance only, never claims external transfer.
M.STEM_BATCH_MAX_BUFFERED_BYTES=256*1024*1024
M.STEM_BATCH_MAX_TOTAL_PARTS=1024
function M._readableStemArtifact(path)
 if type(path)~="string"then return nil end
 local prefix="mod_cache/rave_fx/"
 if path:sub(1,#prefix)==prefix then return cacheRead(path:sub(#prefix+1)) end
 local fs=love and love.filesystem
 if fs and type(fs.read)=="function" then
  local ok,data=pcall(fs.read,path)
  if ok and type(data)=="string" then return data end
 end
 return cacheRead(path)
end
-- Pass935: a RIFF magic string alone does not prove a usable stem.
-- A finished batch must contain exact canonical PCM frames at the advertised
-- rate/bit depth, including every independent SAFE PARTS WAV. The renderer
-- writes a fixed 44-byte stereo header, so a truncation or misreported rate
-- must fail before a completed batch receipt can be published.
function M._verifiedStemWav(data,expectedFrames,rate,bits)
 if type(data)~="string" or #data<44 then return nil,"Truncated stem WAV"end
 if data:sub(1,4)~="RIFF" or data:sub(9,16)~="WAVEfmt " or
    data:sub(37,40)~="data" then return nil,"Invalid stem WAV header"end
 if u32(data,5)~=#data-8 or u32(data,17)~=16 or u16(data,21)~=1 or
    u16(data,23)~=2 then return nil,"Stem WAV RIFF/PCM layout mismatch"end
 local declaredRate,declaredBits=u32(data,25),u16(data,35)
 if declaredRate~=rate or declaredBits~=bits then return nil,"Stem WAV sample format mismatch"end
 local frameBytes=2*(bits==24 and 3 or 2)
 if u16(data,33)~=frameBytes or u32(data,29)~=rate*frameBytes then
  return nil,"Stem WAV frame alignment mismatch"end
 local pcmSize=u32(data,41)
 if pcmSize~=#data-44 or pcmSize%frameBytes~=0 then
  return nil,"Stem WAV payload length mismatch"end
 local frames=pcmSize/frameBytes
 if expectedFrames~=nil and frames~=expectedFrames then
  return nil,"Stem WAV frame count mismatch"end
 return frames
end
function M._stemBatchReceipt(p,files,opts,folder)
 local lines={"POKERAVE_STEM_BATCH_V1", "project_id\t"..tostring(p.id),
  "stems\t"..#files,"rate\t"..tostring(opts.sampleRate),
  "bits\t"..tostring(opts.bitDepth),"mode\t"..tostring(opts.stemMode),
  "format\t"..(opts.multipartExport and"MULTIPART"or"WAV")}
 for i,row in ipairs(files)do
  local stored=tostring(row.path or"")
  local key=stored:gsub("^mod_cache/rave_fx/","")
  if not key:match("^exports/[%w_/%-]+%.[%w]+$") or key:find("..",1,true)then
   return nil,"Unsafe stem artifact path for batch receipt"
  end
  local data=M._readableStemArtifact(stored)
  if type(data)~="string"then return nil,"Stem source not readable for batch verification: "..key end
  if row.multipart then
   if data:sub(1,#"POKERAVE_MULTIPART_WAV_V1")~="POKERAVE_MULTIPART_WAV_V1"then
    return nil,"Missing or damaged WAV part manifest: "..key
   end
   local parts=row.parts
   if type(parts)~="table" or #parts~=(row.partCount or 0) or #parts<1 then
    return nil,"Missing verified source part list: "..key
   end
   if not data:find("\nparts\t"..#parts.."\n",1,true)then
    return nil,"Multipart manifest count does not match source: "..key
   end
   local offset=0
   for j,part in ipairs(parts)do
    local line=table.concat({"part",j,part.startFrame,part.frames,part.bytes,part.proof,part.storage,part.key},"\t")
    if not data:find("\n"..line.."\n",1,true) or part.startFrame~=offset then
     return nil,"Multipart manifest source order mismatch: "..key
    end
    local blob=M._readableStemArtifact(part.path)
    if type(blob)~="string" or #blob~=part.bytes or M._multipartWavProof(blob)~=part.proof then
     return nil,"Multipart source part unreadable or damaged: "..tostring(part.key)
    end
    local valid,invalidWhy=M._verifiedStemWav(blob,part.frames,opts.sampleRate,opts.bitDepth)
    if not valid then return nil,"Multipart source WAV invalid: "..tostring(invalidWhy)end
    offset=offset+part.frames
   end
   if row.frames~=nil and offset~=row.frames then
    return nil,"Multipart stem total frame count mismatch: "..key
   end
  else
   local valid,invalidWhy=M._verifiedStemWav(data,row.frames,opts.sampleRate,opts.bitDepth)
   if not valid then return nil,"Stem WAV integrity failed: "..key.." ("..invalidWhy..")"end
  end
  lines[#lines+1]=table.concat({"stem",i,row.key,key,row.multipart and"PARTS"or"WAV",row.partCount or 0,#data,M._multipartWavProof(data)},"\t")
 end
 local name=folder.."/00_STEM_BATCH.prstems"
 if not name:match("^exports/[%w_/%-]+%.prstems$") or name:find("..",1,true)then
  return nil,"Unsafe stem batch receipt path"
 end
 local safe,why=M._safeProjectExportPath(name)
 if not safe then return nil,why end
 local receipt=table.concat(lines,"\n").."\n"
 local ok,e=verifiedCacheReplace(safe,receipt,"Stem batch receipt")
 if not ok then return nil,e end
 return "mod_cache/rave_fx/"..safe,nil,#receipt
end
-- Pass936: a completed stem set must remain independently verifiable after
-- Beat Maker restarts. Never trust an in-memory job object or a previously
-- displayed VERIFIED badge. Walk the persisted V1 batch ledger and every
-- WAV/part/part-manifest, with bounded strict parsing and path ownership.
-- This is integrity checking, not an authenticated digital signature; the
-- fallback block proof used by older Gen1Recomp hosts is non-cryptographic.
function M.verifyStemBatchReceipt(path)
local function strictStemLines(raw,maxBytes,maxLines)
 if type(raw)~="string" or #raw<2 or #raw>maxBytes or raw:sub(-1)~="\n" or raw:find("\r",1,true)then
  return nil,"Missing, oversized or incomplete stem manifest"
 end
 local out={}
 for line in raw:gmatch("([^\n]*)\n")do
  if line=="" or #line>2048 or #out>=maxLines then return nil,"Invalid stem manifest line"end
  out[#out+1]=line
 end
 if table.concat(out,"\n").."\n"~=raw then return nil,"Stem manifest trailing data"end
 return out
end
local function stemFields(line,count)
 local fields={}
 for field in (line.."\t"):gmatch("([^\t]*)\t")do fields[#fields+1]=field end
 return #fields==count and fields or nil
end
local function stemInteger(x,lo,hi)
 if type(x)~="string" or not x:match("^%d+$") or #x>12 then return nil end
 local n=tonumber(x)
 return n and n>=lo and n<=hi and math.floor(n)==n and n or nil
end
local function safeStemKey(k,extension)
 return type(k)=="string" and #k<512 and k:match("^exports/[%w_/%-]+%."..extension.."$")~=nil
    and not k:find("..",1,true) and not k:find("//",1,true)
end
 local prefix="mod_cache/rave_fx/"
 if type(path)~="string"then return nil,"Invalid stem batch receipt location"end
 local key=path:sub(1,#prefix)==prefix and path:sub(#prefix+1)or path
 if not safeStemKey(key,"prstems")then return nil,"Unsafe stem batch receipt location"end
 local raw=M._readableStemArtifact(path)
 local rows,problem=strictStemLines(raw,1024*1024,1031)
 if not rows then return nil,problem end
 if rows[1]~="POKERAVE_STEM_BATCH_V1"then return nil,"Unrecognized stem receipt format"end
 local id=rows[2] and rows[2]:match("^project_id\t([%w_%-]+)$")
 local counts=rows[3] and rows[3]:match("^stems\t(.+)$")
 local rateStr=rows[4] and rows[4]:match("^rate\t(.+)$")
 local bitsStr=rows[5] and rows[5]:match("^bits\t(.+)$")
 local mode=rows[6] and rows[6]:match("^mode\t([%u]+)$")
 local format=rows[7] and rows[7]:match("^format\t([%u]+)$")
 local count=stemInteger(counts,1,1024)
 local rate=stemInteger(rateStr,44100,48000)
 local bits=stemInteger(bitsStr,16,24)
 if not id or not count or not rate or (rate~=44100 and rate~=48000) or
   (bits~=16 and bits~=24) or not mode or stemMode(mode)~=mode or
   (format~="WAV" and format~="MULTIPART") or #rows~=count+7 then
  return nil,"Stem receipt header or stem count mismatch"
 end
 local seenKeys,seenArtifacts,seenParts={},{},{}
 local files,frames,totalParts={},nil,0
 for i=1,count do
  local fields=stemFields(rows[i+7],8)
  if not fields or fields[1]~="stem" or stemInteger(fields[2],1,count)~=i then
   return nil,"Stem receipt row order mismatch"
  end
  local trackKey,sourceKey,kind,partStr,sizeStr,proof=fields[3],fields[4],fields[5],fields[6],fields[7],fields[8]
  local partCount=stemInteger(partStr,0,M.MULTIPART_WAV_MAX_PARTS)
  local size=stemInteger(sizeStr,1,M.STEM_BATCH_MAX_BUFFERED_BYTES)
  local multipart=format=="MULTIPART"
  -- Bus labels allow spaces. The independent artifact paths remain restricted to safe export keys.
  local busLabel=trackKey:match("^bus:([%w _%-]+)$")
  local validTarget=trackKey:match("^[%w_:%-]+$") or (busLabel and #busLabel<=24)
  if not validTarget or seenKeys[trackKey] or seenArtifacts[sourceKey] or
    not safeStemKey(sourceKey,multipart and"prparts"or"wav") or
    kind~=(multipart and"PARTS"or"WAV") or not partCount or not size or
    (multipart and partCount<1) or (not multipart and partCount~=0)then
   return nil,"Unsafe, duplicated or inconsistent stem receipt row"
  end
  seenKeys[trackKey]=true;seenArtifacts[sourceKey]=true
  local blob=M._readableStemArtifact(sourceKey)
  if type(blob)~="string" or #blob~=size or M._multipartWavProof(blob)~=proof then
   return nil,"Missing, modified or truncated stem artifact: "..sourceKey
  end
  local stemFrames=0
  if multipart then
   local lines,why=strictStemLines(blob,1024*1024,M.MULTIPART_WAV_MAX_PARTS+6)
   if not lines then return nil,why end
   if lines[1]~="POKERAVE_MULTIPART_WAV_V1" or
    lines[2]~="sample_rate\t"..rate or lines[3]~="channels\t2" or
    lines[4]~="bits\t"..bits or
    lines[6]~="parts\t"..partCount or #lines~=partCount+6 then
    return nil,"Stem part manifest metadata mismatch: "..sourceKey
   end
   local expectedFrames=lines[5] and lines[5]:match("^frames\t(.+)$")
   expectedFrames=stemInteger(expectedFrames,1,4294967295)
   if not expectedFrames then return nil,"Stem part manifest frame count invalid"end
   local basename=sourceKey:sub(1,-9)
   local offset=0
   for j=1,partCount do
    local part=stemFields(lines[j+6],8)
    if not part or part[1]~="part" or stemInteger(part[2],1,partCount)~=j or
      stemInteger(part[3],0,4294967295)~=offset then
     return nil,"Stem part sequence or offset mismatch"
    end
    local partFrames=stemInteger(part[4],1,4294967295)
    local partBytes=stemInteger(part[5],45,M.MULTIPART_WAV_PART_MAX)
    local partProof,storage,partKey=part[6],part[7],part[8]
    if not partFrames or not partBytes or (storage~="cache" and storage~="file") or
      partKey~=basename..string.format("__part_%04d.wav",j) or seenParts[partKey]then
     return nil,"Stem part metadata or path mismatch"
    end
    seenParts[partKey]=true
    local wav=M._readableStemArtifact(partKey)
    if type(wav)~="string" or #wav~=partBytes or M._multipartWavProof(wav)~=partProof then
     return nil,"Missing or corrupted stem WAV part: "..partKey
    end
    local verified,why=M._verifiedStemWav(wav,partFrames,rate,bits)
    if not verified then return nil,"Invalid stem PCM part: "..tostring(why)end
    offset=offset+partFrames;totalParts=totalParts+1
    if totalParts>M.STEM_BATCH_MAX_TOTAL_PARTS then return nil,"Too many stem batch parts"end
   end
   if offset~=expectedFrames then return nil,"Stem part manifest total frames mismatch"end
   stemFrames=offset
  else
   local verified,why=M._verifiedStemWav(blob,nil,rate,bits)
   if not verified then return nil,"Invalid stem WAV: "..tostring(why)end
   stemFrames=verified
  end
  if frames~=nil and stemFrames~=frames then
   return nil,"Stem batch contains inconsistent audio durations"
  end
  frames=stemFrames
  files[#files+1]={key=trackKey,path=sourceKey,frames=stemFrames,multipart=multipart,partCount=partCount}
 end
 return {projectId=id,count=count,frames=frames,sampleRate=rate,bitDepth=bits,
  stemMode=mode,multipart=format=="MULTIPART",partCount=totalParts,files=files,verified=true}
end

function M.newStemExportJob(p,opts)
 opts=deepcopy(opts or{});local ok,why=M.validate(p);if not ok then return nil,"Preflight failed: "..tostring(why or"Project validation failed")end
 local snapshotProject=M._copyLiveProject(p);local targets=M.stemExportTargets(snapshotProject);local selected=type(opts.selected)=="table"and opts.selected or nil;local queue={}
 for _,t in ipairs(targets)do local take=selected and selected[t.key]==true or(not selected and t.default==true);if take then queue[#queue+1]=t end end
 if#queue==0 then return nil,"Select at least one stem"end
 local tail=clamp(tonumber(opts.effectTail)or 0,0,8);local bitDepth=tonumber(opts.bitDepth)==24 and 24 or 16;local sampleRate=M.exportSampleRate(opts.sampleRate);local mode=stemMode(opts.stemMode);local folder=opts.folder or("exports/PokeRaveStems/"..slug(snapshotProject.title));local allowed,limitError,singleBytes=M._legacyWavExportBudget(snapshotProject,{path=folder..(opts.multipartExport==true and "/00_FULL_MIX.prparts"or"/00_FULL_MIX.wav"),portableExport=true,multipartExport=opts.multipartExport==true,maxPartBytes=opts.maxPartBytes,effectTail=tail,bitDepth=bitDepth,sampleRate=sampleRate});if not allowed then return nil,limitError end
 -- Cache-only multipart stem batches must fit a bounded aggregate budget.
 -- A selection is rejected BEFORE any PCM work rather than running out of
 -- memory after writing several complete stems.
 local bytes=singleBytes or 0;local totalParts=0
 if opts.multipartExport==true then
  local partBytes=math.min(M.MULTIPART_WAV_PART_MAX,math.max(256,math.floor(tonumber(opts.maxPartBytes)or M.MULTIPART_WAV_PART_MAX)))
  local frameBytes=2*(bitDepth==24 and 3 or 2);local usable=math.floor((partBytes-44)/frameBytes)
  if usable<1 then return nil,"Stem part size cannot fit PCM frames"end
  local frames=math.floor((bytes-44)/frameBytes)
  totalParts=math.ceil(frames/usable)*#queue
  local totalBytes=bytes*#queue+totalParts*44+4096*#queue
  if totalBytes>M.STEM_BATCH_MAX_BUFFERED_BYTES or totalParts>M.STEM_BATCH_MAX_TOTAL_PARTS then
   return nil,string.format("Selected SAFE PARTS stems need %.1f MiB and %d parts; this host limits one batch to %.0f MiB and %d parts. Select fewer stems or reduce audio quality.",totalBytes/1048576,totalParts,M.STEM_BATCH_MAX_BUFFERED_BYTES/1048576,M.STEM_BATCH_MAX_TOTAL_PARTS)
  end
 end
 local J={state="ready",progress=0,stage="stems",stageLabel="PREPARING STEMS",result=nil,error=nil,cancelled=false,index=0,count=#queue,current=nil,files={},folder=folder,targets=queue,stemMode=mode,bitDepth=bitDepth,sampleRate=sampleRate,expectedBytes=bytes*#queue,expectedParts=totalParts,batchStatus="PENDING"}
 local function beginNext(self)
  self.index=self.index+1;if self.index>#queue then
   local receipt,receiptError=M._stemBatchReceipt(snapshotProject,self.files,{sampleRate=sampleRate,bitDepth=bitDepth,stemMode=mode,multipartExport=opts.multipartExport==true},folder)
   -- Pass936: re-read the durable receipt without using the render-job file
   -- list before presenting VERIFIED. An interrupted or inconsistent ledger
   -- must never be trusted just because its last cache write returned true.
   if receipt then
    local checked,why=M.verifyStemBatchReceipt(receipt)
    if not checked or checked.count~=#self.files or checked.projectId~=tostring(snapshotProject.id) then
     receiptError="Stem ledger cold verification failed: "..tostring(why or"wrong project/selection")
     receipt=nil
    end
   end
   local verified=receipt~=nil
   -- A mock renderer or unsupported read API may report completion without
   -- durable source bytes. Preserve prior behavior but NEVER call it verified.
   self.batchStatus=verified and"VERIFIED"or"UNVERIFIED"
   self.result={path=folder,folder=folder,files=self.files,count=#self.files,effectTail=tail,stemMode=mode,
    bitDepth=bitDepth,sampleRate=sampleRate,batchManifest=receipt,batchVerified=verified,batchStatus=self.batchStatus,
    batchError=receiptError,expectedBytes=self.expectedBytes,expectedParts=self.expectedParts,multipart=opts.multipartExport==true}
   self.progress=1;self.state="done";self.stageLabel=verified and"STEMS VERIFIED"or"STEMS NEED VERIFICATION";return false
  end
  local target=queue[self.index];local q,include,appliedMode=stemRenderProject(snapshotProject,target,mode);local path=M.stemExportPath(snapshotProject,target,folder,appliedMode);if opts.multipartExport==true then path=path:gsub("%.wav$",".prparts")end
  local job,e=M.newRenderJob(q,{path=path,cacheKey=path,noAttach=true,portableExport=true,multipartExport=opts.multipartExport==true,maxPartBytes=opts.maxPartBytes,effectTail=tail,bitDepth=bitDepth,sampleRate=sampleRate,preflight=self.index==1,preflightProgress=.03,includeTrackIds=include});if not job then self.error=e or"Stem render could not start";self.state="error";return false end
  self.current={target=target,job=job,requestedPath=path,stemMode=appliedMode};self.stageLabel=string.format("STEM %d/%d  %s",self.index,#queue,tostring(target.name));return true
 end
 function J:update(blocks)
  if self.state=="done"or self.state=="error"or self.state=="cancelled"then return self.state end;if self.cancelled then self.state="cancelled";return self.state end;self.state="rendering";if not self.current and not beginNext(self)then return self.state end
  local c=self.current;local st=c.job:update(blocks or 1);self.progress=clamp(((self.index-1)+(c.job.progress or 0))/#queue,0,1);self.stage=c.job.stage or"stems";self.stageLabel=string.format("STEM %d/%d  %s",self.index,#queue,tostring(c.target.name))
  if st=="error"then self.error=c.job.error or"Stem render failed";self.batchStatus="INCOMPLETE";self.state="error";return self.state elseif st=="cancelled"then self.batchStatus="INCOMPLETE";self.state="cancelled";return self.state elseif st=="done"then self.files[#self.files+1]={key=c.target.key,kind=c.target.kind,id=c.target.id,name=c.target.name,path=c.job.result.path,requestedPath=c.requestedPath,duration=c.job.result.duration,frames=c.job.result.frames,effectTail=c.job.result.effectTail,stemMode=c.stemMode,bitDepth=c.job.result.bitDepth or bitDepth,sampleRate=c.job.result.rate or sampleRate,multipart=c.job.result.multipart==true,parts=c.job.result.parts,partCount=c.job.result.partCount};self.current=nil;if self.index>=#queue then beginNext(self)end end
  return self.state
 end
 function J:cancel()if self.state=="done"or self.state=="error"or self.state=="cancelled"then return self.state end;self.cancelled=true;if self.current and self.current.job and self.current.job.cancel then self.current.job:cancel()end;self.batchStatus="INCOMPLETE";self.state="cancelled";return self.state end
 return J
end
function M.export(p,opts)
 opts=deepcopy(opts or{});local pf=M.preflight(p);if not pf.ok then return nil,"Preflight failed: "..tostring(pf.errors[1]) end
 local path=opts.path or("exports/PokeRave/"..slug(p.title)..".wav");local bitDepth=tonumber(opts.bitDepth)==24 and 24 or 16;local sampleRate=M.exportSampleRate(opts.sampleRate);local r,e=M.render(p,{path=path,cacheKey=path,portableExport=true,effectTail=clamp(tonumber(opts.effectTail)or 0,0,8),bitDepth=bitDepth,sampleRate=sampleRate,noAttach=opts.noAttach==true or bitDepth==24 or sampleRate~=M.RENDER_RATE});if not r then return nil,e end;return r.path
end
function M.newExportJob(p,opts)
 opts=deepcopy(opts or{});local ok,why=M.validate(p);if not ok then return nil,"Preflight failed: "..tostring(why or"Project validation failed")end
 local multipart=opts.multipartExport==true
 local path=opts.path or("exports/PokeRave/"..slug(p.title)..(multipart and ".prparts"or".wav"));local bitDepth=tonumber(opts.bitDepth)==24 and 24 or 16;local sampleRate=M.exportSampleRate(opts.sampleRate);local job,jobError=M.newRenderJob(p,{path=path,cacheKey=path,noAttach=true,portableExport=true,multipartExport=multipart,maxPartBytes=opts.maxPartBytes,effectTail=clamp(tonumber(opts.effectTail)or 0,0,8),bitDepth=bitDepth,sampleRate=sampleRate,preflight=true,preflightProgress=.05});if not job then return nil,jobError or"Unable to reserve safe master export path" end;job.exportPath=job.exportPath or path;job.effectTail=clamp(tonumber(opts.effectTail)or 0,0,8);job.bitDepth=bitDepth;job.sampleRate=sampleRate;return job
end
local function be16(n)n=math.floor(tonumber(n)or 0)%65536;return string.char(math.floor(n/256)%256,n%256)end
local function be32(n)n=math.floor(tonumber(n)or 0)%4294967296;return string.char(math.floor(n/16777216)%256,math.floor(n/65536)%256,math.floor(n/256)%256,n%256)end
local function midiVarLen(n)
 n=math.max(0,math.floor(tonumber(n)or 0));local bytes={n%128};n=math.floor(n/128)
 while n>0 do table.insert(bytes,1,(n%128)+128);n=math.floor(n/128)end
 local out={};for i,v in ipairs(bytes)do out[i]=string.char(v)end;return table.concat(out)
end
local function midiMeta(kind,data)data=tostring(data or"");return string.char(0xFF,kind)..midiVarLen(#data)..data end
local function midiTickAtSeconds(p,seconds,ppq)
 local bar=M.barAtSeconds(p,math.max(0,tonumber(seconds)or 0));return math.max(0,math.floor(M.quarterBeatsBetweenBars(p,0,bar)*ppq+.5))
end
local function midiTickAtBar(p,bar,ppq)return math.max(0,math.floor(M.quarterBeatsBetweenBars(p,0,math.max(0,tonumber(bar)or 0))*ppq+.5))end
local function midiTrackChunk(entries)
 -- Preserve RPN controller order and curve sample order on tied ticks.
 for i,e in ipairs(entries)do e.order=i end
 table.sort(entries,function(a,b)
  if a.tick~=b.tick then return a.tick<b.tick end
  local x,y=a.priority or 5,b.priority or 5
  if x~=y then return x<y end
  return a.order<b.order
 end)
 local out,last={},0;for _,e in ipairs(entries)do local tick=math.max(last,math.floor(e.tick or 0));out[#out+1]=midiVarLen(tick-last)..e.bytes;last=tick end
 out[#out+1]=midiVarLen(0)..midiMeta(0x2F,"");local data=table.concat(out);return"MTrk"..be32(#data)..data
end
function M.exportMidiData(p,opts)
 opts=opts or{};local ok,why=M.validate(p);if not ok then return nil,"Preflight failed: "..tostring(why or"Project validation failed")end
 local PPQ=math.max(96,math.min(960,math.floor(tonumber(opts.ppq)or 480)));local events,e=M.projectEvents(p);if not events then return nil,e or"MIDI event compilation failed"end
 local conductor={{tick=0,priority=0,bytes=midiMeta(0x03,"POKE RAVE TEMPO")}}
 local function tempoBytes(bpm)local mpqn=math.max(1,math.floor(60000000/clamp(tonumber(bpm)or 120,40,260)+.5));return string.char(math.floor(mpqn/65536)%256,math.floor(mpqn/256)%256,mpqn%256)end
 conductor[#conductor+1]={tick=0,priority=1,bytes=midiMeta(0x51,tempoBytes(M.bpmAtBar(p,0)))}
 for _,q in ipairs(p.tempoAutomation or{})do if q.bar>0 then conductor[#conductor+1]={tick=midiTickAtBar(p,q.bar,PPQ),priority=1,bytes=midiMeta(0x51,tempoBytes(q.bpm))}end end
 local function meterBytes(m)local n,d=tostring(m or"4/4"):match("^(%d+)/(%d+)$");n,d=tonumber(n)or 4,tonumber(d)or 4;local pow=0;while 2^pow<d and pow<8 do pow=pow+1 end;return string.char(clamp(n,1,255),pow,24,8)end
 conductor[#conductor+1]={tick=0,priority=2,bytes=midiMeta(0x58,meterBytes(M.meterAtBar(p,0)))}
 for _,q in ipairs(p.meterAutomation or{})do if q.bar>0 then conductor[#conductor+1]={tick=midiTickAtBar(p,q.bar,PPQ),priority=2,bytes=midiMeta(0x58,meterBytes(q.meter))}end end
 -- Assign percussion pitches from authored lane order. Equal-time events can
 -- be interleaved differently after editing one step; that must never change
 -- the MIDI instrument played by an untouched lane.
 local function assignLane(bucket,key)
  if not bucket.laneMap[key] then
   bucket.laneNext=bucket.laneNext+1
   bucket.laneMap[key]=36+(bucket.laneNext-1)%47
  end
  return bucket.laneMap[key]
 end
 local byTrack,trackOrder={},{}
 local expressive=opts.expressive==true and {} or nil
 for i,track in ipairs(p.tracks or{}) do
  local bucket={track=track,index=i,events={},laneMap={},laneNext=0}
  byTrack[track.id]=bucket
  trackOrder[#trackOrder+1]=bucket
  for _,pattern in ipairs(track.patterns or{}) do
   for _,lane in ipairs(pattern.lanes or{}) do
    if lane.id then assignLane(bucket,tostring(lane.id)) end
   end
  end
 end
 for _,ev in ipairs(events)do
  local tr=ev.track;local bucket=tr and byTrack[tr.id]
  if bucket and not ev.audioOnly and(ev.kind=="note"or(ev.kind=="sample"and not ev.audioClipId and ev.sample~=""))then
   local ch=(ev.kind=="sample")and 9 or((bucket.index-1)%15);if ch>=9 and ev.kind~="sample"then ch=ch+1 end;ch=ch%16
   local note;if ev.kind=="note"then note=clamp(math.floor((tonumber(ev.pitch)or 60)+.5),0,127)else note=assignLane(bucket,tostring(ev.laneId or ev.sample or "SAMPLE")) end
   local start=midiTickAtSeconds(p,ev.time,PPQ);local noteEnd=(ev.time or 0)+(ev.voiceOffsetSeconds and ev.length or math.max(.01,tonumber(ev.length)or .1));local stop=math.max(start+1,midiTickAtSeconds(p,math.min(noteEnd,ev.stopAt or noteEnd),PPQ));local vel=clamp(math.floor(clamp(ev.velocity or .8,0,1)*127+.5),1,127)
   if expressive then
    expressive[#expressive+1]={ev=ev,index=bucket.index,start=start,stop=stop,note=note,vel=vel}
   else
   if ev.kind=="note"then
    local ex=ev.expression or{};local b0=clamp(tonumber(ex.pitch)or 0,-48,48);local b1=clamp(tonumber(ex.pitchEnd~=nil and ex.pitchEnd or b0)or b0,-48,48);local p0=clamp(tonumber(ex.pressure)or 0,0,1);local p1=clamp(tonumber(ex.pressureEnd~=nil and ex.pressureEnd or p0)or p0,0,1);local t0=clamp(tonumber(ex.timbre)or 0,-1,1);local t1=clamp(tonumber(ex.timbreEnd~=nil and ex.timbreEnd or t0)or t0,-1,1);local curved=(math.abs(b1-b0)>.0001)or(math.abs(p1-p0)>.0001)or(math.abs(t1-t0)>.0001);local steps=curved and 4 or 1;for qi=0,steps do local u=steps==0 and 0 or qi/steps;local progress=u
     if ev.voiceOffsetSeconds and ev.sourceNoteSeconds then
      progress=(ev.voiceOffsetSeconds+u*ev.length)/ev.sourceNoteSeconds
     end
     local eu=M.expressionCurveProgress(ex.curve,progress)
     local tick=math.floor(start+(stop-start)*u+.5)
     -- Final curve sample, note off and reset must all precede the
     -- incoming gesture on a reused channel, even on adjacent notes.
     local phase=tick==stop and 0 or 3
     if math.abs(b0)>.0001 or math.abs(b1)>.0001 then
      local bend=b0+(b1-b0)*eu
      local v=clamp(math.floor(8192+(bend/48)*(bend<0 and 8192 or 8191)+.5),0,16383)
      bucket.events[#bucket.events+1]={tick=tick,priority=phase,bytes=string.char(0xE0+ch,v%128,math.floor(v/128)%128)}
     end
     if ex.pressure~=nil or ex.pressureEnd~=nil then
      local pv=clamp(math.floor((p0+(p1-p0)*eu)*127+.5),0,127)
      bucket.events[#bucket.events+1]={tick=tick,priority=tick==start and 5 or phase,bytes=string.char(0xA0+ch,note,pv)}
     end
     if ex.timbre~=nil or ex.timbreEnd~=nil then
      local tv=t0+(t1-t0)*eu
      bucket.events[#bucket.events+1]={tick=tick,priority=phase,bytes=string.char(0xB0+ch,74,clamp(math.floor((tv+1)*63.5+.5),0,127))}
     end
    end
    if math.abs(b0)>.0001 or math.abs(b1)>.0001 then bucket.events[#bucket.events+1]={tick=stop,priority=2,bytes=string.char(0xE0+ch,0,64)}end
    if ex.pressure~=nil or ex.pressureEnd~=nil then bucket.events[#bucket.events+1]={tick=stop,priority=2,bytes=string.char(0xA0+ch,note,0)}end
    if ex.timbre~=nil or ex.timbreEnd~=nil then bucket.events[#bucket.events+1]={tick=stop,priority=2,bytes=string.char(0xB0+ch,74,64)}end
   end
   bucket.events[#bucket.events+1]={tick=start,priority=4,bytes=string.char(0x90+ch,note,vel)}
   local relvel=ev.kind=="note"and clamp(math.floor(clamp(tonumber((ev.expression or{}).release)or 0,0,1)*127+.5),0,127)or 0;bucket.events[#bucket.events+1]={tick=stop,priority=1,bytes=string.char(0x80+ch,note,relvel)}
   end
  end
 end
 if expressive then return V.require("ExpressiveMidi482").export(M,expressive,conductor,PPQ) end
 local chunks={midiTrackChunk(conductor)};local trackCount=0
 for _,bucket in ipairs(trackOrder)do if#bucket.events>0 then
  local name=tostring(bucket.track.name or"TRACK"):gsub("[%c]"," "):sub(1,96);table.insert(bucket.events,1,{tick=0,priority=0,bytes=midiMeta(0x03,name)})
  local ch=(bucket.index-1)%15;if ch>=9 then ch=ch+1 end;ch=ch%16
  -- Declare a ±48-semitone pitch-bend range so exported per-note pitch expression
  -- is interpreted consistently by MIDI instruments that honor the standard RPN.
  local rpn={{101,0},{100,0},{6,48},{38,0},{101,127},{100,127}};for _,cc in ipairs(rpn)do bucket.events[#bucket.events+1]={tick=0,priority=1,bytes=string.char(0xB0+ch,cc[1],cc[2])}end
  chunks[#chunks+1]=midiTrackChunk(bucket.events);trackCount=trackCount+1
 end end
 local header="MThd"..be32(6)..be16(1)..be16(#chunks)..be16(PPQ)
 return header..table.concat(chunks),{ppq=PPQ,tracks=trackCount,events=#events}
end
local function writePortableBytes(path,raw,label)
 path=tostring(path or"")
 -- Pass279: validate *all* explicit destinations, not just default exports/.
 -- Never let MIDI render options write outside the mod's relative save scope.
 if path=="" or path:find("..",1,true) or path:sub(1,1)=="/" or path:find("\\",1,true) or path:match("^[A-Za-z]:") then
  return nil,"Unsafe export path"
 end
 -- Custom relative destinations must preserve prior versions too.
 local safe,problem,diskSafe=M._safeProjectExportPath(path)
 if not safe then return nil,problem end
 path=safe
 if diskSafe and love and love.filesystem and love.filesystem.write then
  local fs=love.filesystem
  local dir=path:match("^(.*)/[^/]+$");if dir and fs.createDirectory then pcall(fs.createDirectory,dir)end
  local ok,wrote=pcall(fs.write,path,raw)
  if ok and wrote==true and type(fs.read)=="function" then
   -- LÖVE documents write() as a boolean, not a durable byte count. A broken
   -- host/shim may claim success after truncating the MIDI. Read back before
   -- declaring success; if unavailable, publish a verified cache copy instead.
   local readOk,observed=pcall(fs.read,path)
   if readOk and type(observed)=="string" and observed==raw then return path end
  end
  -- This filename was proved absent before the write. Only remove this
  -- unverified output, never an older completed revision/name.
  if type(fs.remove)=="function" then pcall(fs.remove,path)end
 end
 local ok,why=verifiedCacheReplace(path,raw,label or"Portable export")
 if not ok then return nil,why end
 return"mod_cache/rave_fx/"..path
end
function M.exportMidiFile(p,opts)
 opts=deepcopy(opts or{});local raw,info=M.exportMidiData(p,opts);if not raw then return nil,info end
 local path=opts.path or("exports/PokeRaveMIDI/"..slug(p.title)..(opts.expressive and "_MPE.mid" or ".mid"));local wrote,why=writePortableBytes(path,raw,"MIDI export");if not wrote then return nil,why end;info=info or{};info.path=wrote;return wrote,info
end
function M.newMidiExportJob(p,opts)
 opts=deepcopy(opts or{});local valid,why=M.validate(p);if not valid then return nil,why end
 -- Pass280: MIDI jobs are deferred. Reject stale jobs before any filesystem
 -- writes instead of silently exporting a different arrangement after an edit.
 local sourceSerial=tonumber(p._changeSerial)or 0;local sourceId=p.id
 local J={state="ready",stage="midi",stageLabel="PREPARING MIDI",progress=0,result=nil,error=nil,cancelled=false}
 function J:update()
  if self.state=="done"or self.state=="error"or self.state=="cancelled"then return self.state end
  if self.cancelled then self.state="cancelled";return self.state end
  if (tonumber(p._changeSerial)or 0)~=sourceSerial or p.id~=sourceId then
   self.error="Project changed during MIDI export; retry";self.stageLabel="RETRY MIDI EXPORT";self.state="error";return self.state
  end
  self.state="writing";self.stageLabel="WRITING MIDI";self.progress=.35
  local path,info=M.exportMidiFile(p,opts)
  if not path then self.error=info or"MIDI export failed";self.state="error";return self.state end
  self.result=info or{};self.result.path=path;self.progress=1;self.stageLabel="MIDI EXPORTED";self.state="done";return self.state
 end
 function J:cancel()if self.state=="done"or self.state=="error"then return self.state end;self.cancelled=true;self.state="cancelled";return self.state end
 return J
end
local function rememberProjectExport(path,title)
 local raw=cacheRead(M.PROJECT_EXPORT_INDEX_KEY)or"";local rows={};local found=false;for line in raw:gmatch("[^\r\n]+")do local a,b=line:match("^([^\t]+)\t(.*)$");if a then a,b=unesc(a),unesc(b);if a==path then rows[#rows+1]={path=path,title=title or b};found=true else rows[#rows+1]={path=a,title=b}end end end;if not found then rows[#rows+1]={path=path,title=title or path}end;local out={};for _,r in ipairs(rows)do out[#out+1]=esc(r.path).."\t"..esc(r.title)end;local wrote,why=verifiedCacheReplace(M.PROJECT_EXPORT_INDEX_KEY,table.concat(out,"\n").."\n","Portable export library index")
 if not wrote then return nil,"Project exported, but export library update failed: "..tostring(why)end
 return true
end
-- Pass1173. Only a plain file directly inside the project import
-- directory may reach mod:read. Keep private export and overlay routes.
function M._projectBrowserKind(path)
 if type(path)~="string" or #path>240 or path:find("..",1,true)
  or path:find("\\",1,true) or path:find("[%c:]") then return nil end
 local dir,name=path:match("^(.+)/([^/]+)$")
 if not name or name:sub(1,1)=="." then return nil end
 local ext=name:lower():match("%.([a-z]+)$")
 if dir==M.PROJECT_IMPORT_DIR then
  if ext=="prbeat" or ext=="mid" or ext=="midi" then return "import",name end
 elseif (dir=="exports/PokeRaveProjects" or dir=="mod_cache/rave_fx/exports/PokeRaveProjects") and ext=="prbeat" then
  return "export",name
 end
end
function M.listProjectFiles()
 local out,seen={},{}
 local function add(path,title)
  local kind,name=M._projectBrowserKind(path)
  if not kind or seen[path] then return end
  seen[path]=true
  if not title or title=="" then title=name:gsub("%.[a-zA-Z]+$","") end
  out[#out+1]={path=path,title=title:gsub("%c"," "),source=kind}
 end
 local raw=cacheRead(M.PROJECT_EXPORT_INDEX_KEY)
 if type(raw)=="string" then
  for line in raw:gmatch("[^\r\n]+")do
   local a,b=line:match("^([^\t]+)\t(.*)$")
   if a and M._projectBrowserKind(unesc(a))=="export" then add(unesc(a),unesc(b)) end
  end
 end
 local function collect(dir,ok,items)
  if ok and type(items)=="table" then
   for k,name in pairs(items) do
    if type(k)=="number" and type(name)=="string" then add(dir.."/"..name) end
   end
  end
 end
 local dir=M.PROJECT_IMPORT_DIR
 local assets=mod and mod.assets
 if assets and type(assets.list)=="function" then collect(dir,pcall(assets.list,assets,dir)) end
 if mod and type(mod.list)=="function" and (not assets or mod.list~=assets.list) then
  collect(dir,pcall(mod.list,mod,dir))
 end
 local fs=love and love.filesystem
 if fs and type(fs.getDirectoryItems)=="function" then
  for _,folder in ipairs({"exports/PokeRaveProjects",dir})do
   if fs.createDirectory then pcall(fs.createDirectory,folder) end
   collect(folder,pcall(fs.getDirectoryItems,folder))
  end
 end
 table.sort(out,function(a,b)
  if a.source~=b.source then return a.source<b.source end
  if a.title~=b.title then return a.title<b.title end
  return a.path<b.path
 end)
 return out
end
function M._readSingleProjectFile(path)
 if type(path)~="string" or path:find("..",1,true) or path:find("\\",1,true)
  or path:find("[%c:]") or path:sub(1,1)=="/" then return nil end
 local key=path:match("^mod_cache/rave_fx/(.+)$")
 if key then
  local raw=cacheRead(key)
  if type(raw)=="string" then return raw end
 else
  -- LegacyCompat owns overlay precedence over packaged reads. On a
  -- current scoped host without that shim, mod:read opens owned files.
  local fs=love and love.filesystem
  if fs and type(fs.read)=="function" then
   local ok,raw=pcall(fs.read,path)
   if ok and type(raw)=="string" then return raw end
  end
  local base=path:gsub("%.part%d%d%d%d$","")
  if M._projectBrowserKind(base)=="import" and mod and type(mod.read)=="function" then
   local ok,raw=pcall(mod.read,mod,path)
   if ok and type(raw)=="string" then return raw end
  end
 end
 local raw=cacheRead(path)
 if type(raw)=="string" then return raw end
end
local function readProjectFileRaw(path)
 if type(path)~="string" or (path:match("^imports/") and M._projectBrowserKind(path)~="import")then
  return nil,"Invalid project import path"
 end
 local raw=M._readSingleProjectFile(path)
 if not raw then return nil,"Project file not found" end
 if raw:sub(1,22)=="POKERAVE_PROJECT_PARTS" then
  return V.require("ProjectCollection482").read(raw,path,M._readSingleProjectFile,userSampleChunkChecksum)
 end
 return raw
end
function M.importMidiData(raw,title)
 return V.require("StandardMidiImport482").import(M,raw,title)
end
function M.inspectProjectFile(path)local raw,why=readProjectFileRaw(path);if not raw then return nil,why end;if tostring(path):lower():match("%.midi?$") then
 local p,why,report=M.importMidiData(raw,tostring(path):match("([^/]+)$"))
 if not p then return nil,why end
 return {kind="midi",formatVersion=p.formatVersion,title=p.title,id=p.id,embeddedAssets=0,unsupported=report.unsupported,notes=report.notes}
 end;return M.inspectProjectData(raw)end
function M.importProjectFile(path,opts)
 local raw,problem=readProjectFileRaw(path);if not raw then return nil,problem end;if tostring(path):lower():match("%.midi?$") then
 return M.importMidiData(raw,tostring(path):match("([^/]+)$"))
 end;return M.importProjectData(raw,opts)
end
-- A readable song title is not a unique project identity. Two imported or
-- duplicated songs can share the same title. Protect a completed .PRBEAT from
-- being silently overwritten by a *different* project in both export paths.
-- Explicit caller-supplied filenames keep their existing overwrite semantics.
function M._defaultProjectExportPath(p)
 local stem="exports/PokeRaveProjects/"..slug(p.title)
 local path=stem..".prbeat"
 -- A verified cache receipt contains the project identity, avoiding a second
 -- full PRBEAT read just to decide the human-readable filename.
 local claimedId=M._cachedProjectExportClaimId(path)
 local existing=claimedId and{id=claimedId} or M.inspectProjectFile(path)
 if not existing or existing.id==p.id then return path end
 local suffix=slug(p.id):sub(1,48)
 for i=1,99 do
  local candidate=stem.."_"..suffix..(i==1 and "" or "_"..i)..".prbeat"
  local prior=M.inspectProjectFile(candidate)
  if not prior or prior.id==p.id then return candidate end
 end
 return nil,"No available safe project export filename; choose a new title"
end
-- Existing portable projects are user data, not disposable intermediate files.
-- LÖVE provides no guaranteed transactional rename. A filesystem export into an
-- existing filename can truncate the last good .PRBEAT before flush/close fails.
-- Version completed filesystem exports rather than overwrite them in place.
-- mod.cache writes already use verified rollback and keep the existing identity.
-- A cache fallback is mandatory when the host cannot prove that a filesystem
-- destination is unused. Both LOVE write() and File('w') can destroy an older
-- valid export immediately. A nil getInfo result is documented as absent, but
-- a thrown/missing getInfo and an unreadable file are NOT evidence of absence.
M._activeProjectExportPaths={}
function M._filesystemExportState(path)
 local fs=love and love.filesystem
 if not fs then return "unavailable" end
 local infoAbsent=false
 if type(fs.getInfo)=="function"then
  local ok,info=pcall(fs.getInfo,path)
  if ok and type(info)=="table"then return "exists" end
  if ok and info==nil then infoAbsent=true end
 end
 -- Only inspect a single byte as a secondary consistency check. Reading a
 -- completed 100 MB WAV just to choose its next filename stalls the game.
 if type(fs.read)=="function"then
  local ok,raw=pcall(fs.read,path,1)
  if ok and type(raw)=="string"then return "exists" end
 end
 return infoAbsent and "absent" or "unknown"
end
function M._filesystemExportExists(path)
 return M._filesystemExportState(path)=="exists"
end
function M._safeProjectExportPath(wanted)
 wanted=tostring(wanted or"")
 if wanted=="" or wanted:find("..",1,true) or wanted:sub(1,1)=="/" or wanted:find("\\",1,true) or wanted:match("^[A-Za-z]:") then
  return nil,"Unsafe export path"
 end
 local fs=love and love.filesystem
 local diskWrite=fs and (type(fs.write)=="function"or type(fs.newFile)=="function")
 local function candidateState(path)
  if M._activeProjectExportPaths[path] then return "occupied",false end
  -- A verified cache transaction protects against partial writes; it does not
  -- preserve the *previous successful version* when a later cache-only export
  -- commits to the same key. Always reserve an unused key, including on hosts
  -- with no LÖVE filesystem, an unreliable getInfo, or forced cacheOnly mode.
  -- This reads the existing object only for a filename probe, never for WAV
  -- rendering, and handles exports made by an earlier process after restart.
  if M._cacheExportOccupied(path) then return "occupied",false end
  if not diskWrite then return "free",false end
  local state=M._filesystemExportState(path)
  if state=="exists"then return "occupied",false end
  if state=="absent"then return "free",true end
  -- No trustworthy getInfo/read probe: NEVER write a physical export to this
  -- path, even if a platform-specific file picker or save shim suggests it.
  return "free",false
 end
 local state,diskSafe=candidateState(wanted)
 if state=="free"then return wanted,false,diskSafe end
 local stem,ext=wanted:match("^(.-)(%.[^./]+)$")
 stem=stem or wanted;ext=ext or".prbeat"
 for i=2,999 do
  local revised=stem.."_revision_"..i..ext
  local s,physicalSafe=candidateState(revised)
  if s=="free"then return revised,true,physicalSafe end
 end
 return nil,"All safe export revision names are taken"
end
-- Gen1Recomp 0.3.20's legacy love.filesystem uses a virtual /pokeport/ root.
-- Its File object stores the whole output in a Lua string and rewrites that
-- growing buffer at *every* File:write. The small read API looks streaming,
-- but the backing implementation is not. Avoid a quadratic, unbounded save.
-- This signature comes from the published 0.3.20 LegacyCompat.lua; it is
-- deliberately absent from genuine LÖVE streaming filesystems.
M.LEGACY_COMPAT_EXPORT_MAX=4*1024*1024
function M._isLegacyBufferedProjectFilesystem()
 local fs=love and love.filesystem
 if not fs or type(fs.getSaveDirectory)~="function" then return false end
 local ok,root=pcall(fs.getSaveDirectory)
 return ok and type(root)=="string" and root:match("^/pokeport/[%w_%-]+/?$")~=nil
end
-- Pass896: budget a portable WAV by the sink it can ACTUALLY reach, not
-- merely by the host's save-directory label. Gen1Recomp's /pokeport/ adapter
-- is always buffered. On other platforms, an unknown existence probe,
-- cacheOnly, absent newFile or a refused File:open can also force buffering.
-- The real LÖVE File writer remains capable of bounded, verified streaming.
-- This keeps the original public helper name for existing integration tests.
function M._legacyWavExportBudget(p,opts)
 opts=opts or {}
 local path=opts.path
 if not (opts.portableExport==true or (type(path)=="string"and path:match("^exports/"))) then return true end
 local seconds=M.duration(p)
 local previewBars=tonumber(opts.previewBars)
 if previewBars then seconds=math.min(seconds,M.secondsAtBar(p,math.max(.25,previewBars)))
 else seconds=seconds+clamp(tonumber(opts.effectTail)or 0,0,8)end
 local bits=tonumber(opts.bitDepth)==24 and 24 or 16
 local rate=M.exportSampleRate(opts.sampleRate)
 local payload=math.floor(seconds*rate+.5)*2*(bits==24 and 3 or 2)
 if 36+payload>4294967295 then
  return nil,"Standard RIFF WAV exceeds its 4 GiB size limit; shorten or split the export"
 end
 local bytes=44+payload
 if opts.multipartExport==true then
  if type(path)~="string"or not path:match("^exports/")or not path:match("%.prparts$")then
   return nil,"Multipart WAV exports require an exports/*.prparts manifest"
  end
  local frameBytes=2*(bits==24 and 3 or 2)
  local partBytes=math.min(M.MULTIPART_WAV_PART_MAX,math.max(256,math.floor(tonumber(opts.maxPartBytes)or M.MULTIPART_WAV_PART_MAX)))
  local maxFrames=math.floor((partBytes-44)/frameBytes)
  if maxFrames<1 or math.ceil(math.floor(seconds*rate+.5)/maxFrames)>M.MULTIPART_WAV_MAX_PARTS then
   return nil,"Multipart WAV needs more parts than the safe export limit"
  end
  return true,nil,bytes
 end
 local limit=M.LEGACY_COMPAT_EXPORT_MAX or 4*1024*1024
 local legacy=M._isLegacyBufferedProjectFilesystem()
 local verifiedStream=false
 if not legacy and opts.cacheOnly~=true and love and love.filesystem and
    type(love.filesystem.newFile)=="function"then
  if opts._reservedExport==true then
   verifiedStream=opts._exportDiskSafe==true
  elseif type(path)=="string" and path~="" then
   local safe,_,diskSafe=M._safeProjectExportPath(path)
   verifiedStream=safe~=nil and diskSafe==true
  end
 end
 if bytes>limit and not verifiedStream then
  local reason=legacy and "Gen1Recomp legacy buffered filesystem" or
    "No verified true-streaming WAV destination"
  return nil,string.format("%s: WAV/stem export needs %.1f MB, exceeding the safe %.1f MB verified-cache limit. No previous export was changed. Use a true streaming filesystem for a single full-song WAV, or export a shorter selection.",reason,bytes/1048576,limit/1048576)
 end
 return true,nil,bytes
end
function M._legacyProjectExportLimitError()
 return "Gen1Recomp legacy buffered filesystem: a portable project exceeds the safe 4 MB verified-cache limit. "..
        "No earlier export was changed. Larger .prbeat files require a true streaming filesystem backend."
end
function M.projectCollectionPlan(p)
 local missing={}
 local paths=referencedUserSamplePaths(p)
 local bytes,encoded=0,0
 for _,path in ipairs(paths)do
  local key=userSampleKey(path)
  local reader
  if key then reader=openUserSampleCacheReader(key) end
  local size=reader and reader.size
  if reader then reader.close() end
  if not size or size<1 then missing[#missing+1]=path
  else bytes=bytes+size;encoded=encoded+4*math.ceil(size/3) end
 end
 return {assets=#paths,bytes=bytes,encodedBytes=encoded,missing=missing}
end
function M.exportProjectFile(p,opts)
 if opts and opts.collect then
  local job,e=M.newProjectExportJob(p,opts);if not job then return nil,e end
  while job:update(32)~="done" do if job.state=="error" or job.state=="cancelled" then return nil,job.error or job.state end end
  return job.result.path,job.result.indexWarning
 end
 local bufferedCompat=M._isLegacyBufferedProjectFilesystem()
 if bufferedCompat then
  -- Avoid first allocating the entire WAV and its Base64 copy only to
  -- discover the compat host cannot safely persist this portable package.
  local paths=referencedUserSamplePaths(p)
  if #paths>0 then
   local rows,problem=readUserSampleIndex();if problem then return nil,problem end
   local indexed={};for _,row in ipairs(rows or{})do indexed[row.path]=row.size end
   local estimated=0
   for _,samplePath in ipairs(paths)do
    local size=indexed[samplePath]
    if type(size)=="number" then estimated=estimated+4*math.floor((size+2)/3)+#samplePath+128 end
    if estimated>M.LEGACY_COMPAT_EXPORT_MAX-64*1024 then
     return nil,M._legacyProjectExportLimitError()
    end
   end
  end
 end
 local raw,e=M.exportProjectPackage(p);if not raw then return nil,e end
 -- Synchronous portable exports already hold a whole package. On this host,
 -- permit only a verified small cache copy, never a legacy buffered disk write.
 if bufferedCompat and #raw>M.LEGACY_COMPAT_EXPORT_MAX then return nil,M._legacyProjectExportLimitError()end
 local path,pe=M._defaultProjectExportPath(p);if not path then return nil,pe end
 local versioned,revOrProblem,diskSafe=M._safeProjectExportPath(path);if not versioned then return nil,revOrProblem end
 path=versioned
 if diskSafe and not bufferedCompat and love and love.filesystem and love.filesystem.write then
  if love.filesystem.createDirectory then pcall(love.filesystem.createDirectory,"exports/PokeRaveProjects")end
  local fs=love.filesystem
  local ok,wrote=pcall(fs.write,path,raw)
  if ok and wrote==true and type(fs.read)=="function" then
   -- Pass281: direct .prbeat writes may also falsely report success after a
   -- partial write. Verify exact bytes before registering the disk pathname.
   local readOk,observed=pcall(fs.read,path)
   if readOk and type(observed)=="string" and observed==raw then
    local _,warning=rememberProjectExport(path,p.title);return path,warning
   end
  end
  -- Never index an unverified path as a completed project. The reserved
  -- destination was absent at selection; clean only our attempted new file.
  if type(fs.remove)=="function" then pcall(fs.remove,path)end
 end
 local ok,why=verifiedCacheReplace(path,raw,"Portable project cache export");if not ok then return nil,why end;M._markVerifiedCacheExport(path,p.id);local full="mod_cache/rave_fx/"..path;local _,warning=rememberProjectExport(full,p.title);return full,warning
end
function M.newProjectExportJob(p,opts)
 opts=deepcopy(opts or{});local valid,ve=M.validate(p);if not valid then return nil,ve end
 local sourceSerial=tonumber(p._changeSerial)or 0;local path,pe=opts.path,nil;if not path then path,pe=M._defaultProjectExportPath(p)end;if not path then return nil,pe end
 local reserved,revOrProblem,diskSafe=M._safeProjectExportPath(path);if not reserved then return nil,revOrProblem end
 path=reserved;M._activeProjectExportPaths[path]=true
 local CHUNK=48*1024;local LIMIT=96*1024*1024;local PARSER_LIMIT=190*1024*1024
 local bufferedCompat=M._isLegacyBufferedProjectFilesystem()
 local J={state="ready",stage="snapshot",stageLabel="PREPARING PROJECT",progress=0,result=nil,error=nil,cancelled=false,projectSerial=sourceSerial,path=path,sink=nil,reader=nil,assetReadMode=nil,embeddedAssets=0,rawAssetBytes=0}
 local labels={snapshot="PREPARING PROJECT",project="WRITING PROJECT",asset_open="OPENING USER SAMPLE",asset="EMBEDDING USER SAMPLES",finalize="FINALIZING PROJECT FILE",verify="VERIFYING PROJECT FILE",done="PROJECT EXPORTED"}
 local function cleanup(self)
  M._activeProjectExportPaths[path]=nil
  if self.collection then self.collection:abort() end
  if self.reader and self.reader.close then pcall(self.reader.close)end;self.reader=nil
  local sink=self.sink;if not sink then return end
  if sink.verifyReader and sink.verifyReader.close then pcall(sink.verifyReader.close,sink.verifyReader)end
  sink.verifyReader=nil
  if sink.file and sink.file.close then pcall(sink.file.close,sink.file)end
  -- A cache-backed export holds its bytes privately until finishSink. On
  -- cancellation/failure there is NOTHING provisional to delete in mod.cache;
  -- deleting sink.path would erase the previous successful .PRBEAT export.
  if sink.diskAttempt and love and love.filesystem and love.filesystem.remove then pcall(love.filesystem.remove,sink.path)end
  self.sink=nil
 end
 local function fail(self,msg)cleanup(self);self.error=tostring(msg or"Project export failed");self.state="error";return self.state end
 local function openSink()
  -- In /pokeport/ legacy compat, even File:write(48 KB) allocates and
  -- persists the *entire* accumulated output on each call. Use a small,
  -- verified mod.cache export rather than a misleading streaming File.
  if diskSafe and not bufferedCompat and love and love.filesystem and love.filesystem.newFile then
   local dir=path:match("^(.*)/[^/]+$");if dir and love.filesystem.createDirectory then pcall(love.filesystem.createDirectory,dir)end
   local ok,f=pcall(love.filesystem.newFile,path,"w");if ok and f then return {file=f,diskAttempt=true,path=path,written=0,pending={},pendingBytes=0,checks={}}end
  end
  return {file=nil,path=path,written=0,pending={},pendingBytes=0,legacyBuffered=bufferedCompat}
 end
 -- Pass282: keep only small, fixed-size fingerprints of emitted blocks.
 -- Prefer LÖVE's native SHA-256 when provided; the portable two-prime
 -- checksum fallback detects normal truncation and accidental corruption.
 -- Crucially, neither mode retains the 190 MB package in Lua memory.
 local function blockFingerprint(data)
  if love and love.data and type(love.data.hash)=="function" then
   local ok,digest=pcall(love.data.hash,"sha256",data)
   if ok and type(digest)=="string" and #digest>0 then return "sha256:"..digest end
   if ok and type(digest)=="userdata" then
    local got,v=pcall(function()return digest:getString()end)
    if got and type(v)=="string" and #v>0 then return "sha256:"..v end
   end
  end
  local a,b=1,0;local c,d=5381,7
  for i=1,#data do
   local n=data:byte(i);a=(a+n)%65521;b=(b+a)%65521
   c=(c*33+n)%4294967291;d=(d*65599+n)%4294967291
  end
  return string.format("checksum:%08x:%08x:%08x",b*65536+a,c,d)
 end
 local function collectChunk(sink,data)
  if not J.collection then
   J.collection=V.require("ProjectCollection482").writer(path,cacheRead,verifiedCacheReplace,cacheDelete,userSampleChunkChecksum)
   for _,chunk in ipairs(sink.chunks or{})do local ok,e=J.collection:append(chunk);if not ok then return nil,e end end
   sink.chunks={}
  end
  return J.collection:append(data)
 end
 local function sinkFlush(sink)
  if #sink.pending==0 then return true end;local data=table.concat(sink.pending);sink.pending={};sink.pendingBytes=0
  if sink.written+#data>PARSER_LIMIT then return nil,"Project package exceeds safe 190 MB import limit"end
  if not sink.file and opts.collect and (J.collection or sink.written+#data>M.LEGACY_COMPAT_EXPORT_MAX) then
   local ok,e=collectChunk(sink,data);if not ok then return nil,e end
   sink.written=sink.written+#data;return true
  end
  if sink.legacyBuffered and sink.written+#data>M.LEGACY_COMPAT_EXPORT_MAX then
   return nil,M._legacyProjectExportLimitError()
  end
  if sink.file and sink.file.write then
   local ok,a,b=pcall(sink.file.write,sink.file,data)
   if not ok or a==false or a==nil then return nil,tostring((ok and b)or a or"Project file write failed")end
   sink.checks[#sink.checks+1]={size=#data,proof=blockFingerprint(data)}
  else sink.chunks=sink.chunks or{};sink.chunks[#sink.chunks+1]=data end
  sink.written=sink.written+#data;return true
 end
 local function verifyDiskSink(sink)
  local fs=love and love.filesystem
  if not fs then return nil,"Project disk verification unavailable" end
  if type(fs.getInfo)=="function" then
   local ok,info=pcall(fs.getInfo,sink.path)
   if ok and type(info)=="table" and type(info.size)=="number" and info.size~=sink.written then
    return nil,"Project disk verification failed: saved byte count mismatch"
   end
  end
  local reader=nil
  for _,factory in ipairs({"newFile","openFile"}) do
   if type(fs[factory])=="function" then
    local ok,f=pcall(fs[factory],sink.path,"r")
    if ok and f and type(f.read)=="function" then reader=f;break end
   end
  end
  if reader then
   sink.verifyReader=reader
   if type(reader.getSize)=="function" then
    local ok,n=pcall(reader.getSize,reader)
    if ok and type(n)=="number" and n~=sink.written then return nil,"Project disk verification failed: reader size mismatch"end
   end
   local verified=0
   for _,entry in ipairs(sink.checks) do
    local needed=entry.size;local chunks={};local length=0
    while length<needed do
     local ok,data=pcall(reader.read,reader,needed-length)
     if not ok or type(data)~="string" or #data==0 or #data>needed-length then
      return nil,"Project disk verification failed: missing or unreadable bytes"
     end
     chunks[#chunks+1]=data;length=length+#data
    end
    if blockFingerprint(table.concat(chunks))~=entry.proof then
     return nil,"Project disk verification failed: content checksum mismatch"
    end
    verified=verified+length
    -- Verification is spread across frames, including the ~190 MB limit;
    -- cancellation during this stage still removes the unverified output.
    coroutine.yield({stage="verify",progress=.96+.035*math.min(1,verified/math.max(1,sink.written))})
   end
   local ok,extra=pcall(reader.read,reader,1)
   if not ok or (type(extra)=="string" and #extra>0) then
    return nil,"Project disk verification failed: unexpected trailing data"
   end
   if reader.close then
    local okClose,closed=pcall(reader.close,reader)
    if not okClose or closed==false or closed==nil then return nil,"Project disk verification failed: reader close"end
   end
   sink.verifyReader=nil
   return true
  end
  -- Older Gen1Recomp adapters may implement only filesystem.read(), which
  -- returns the *entire* file. Permit bounded small projects, never a 190 MB
  -- allocation merely to assert that a disk export completed successfully.
  if sink.written<=1024*1024 and type(fs.read)=="function" then
   local ok,raw=pcall(fs.read,sink.path)
   if not ok or type(raw)~="string" or #raw~=sink.written then
    return nil,"Project disk verification failed: no readable output"
   end
   local pos=1
   for _,entry in ipairs(sink.checks) do
    local data=raw:sub(pos,pos+entry.size-1)
    if #data~=entry.size or blockFingerprint(data)~=entry.proof then
     return nil,"Project disk verification failed: content checksum mismatch"
    end
    pos=pos+entry.size
   end
   return true
  end
  return nil,"Project disk verification unavailable: streaming read required for large export"
 end
 local function sinkEmit(sink,text)
  text=tostring(text or"")
  -- A single project field can exceed the normal 64 KB flush threshold.
  -- Never hand a multi-megabyte buffer to the disk writer in one frame.
  for pos=1,#text,48*1024 do
   local part=text:sub(pos,pos+48*1024-1)
   if sink.pendingBytes+#part>64*1024 then
    local ok,e=sinkFlush(sink);if not ok then return nil,e end
    coroutine.yield({stage=J.stage,progress=J.progress})
   end
   sink.pending[#sink.pending+1]=part;sink.pendingBytes=sink.pendingBytes+#part
   if sink.pendingBytes>=64*1024 then
    local ok,e=sinkFlush(sink);if not ok then return nil,e end
    if pos+48*1024<=#text then coroutine.yield({stage=J.stage,progress=J.progress})end
   end
  end
  return true
 end
 local function finishSink(sink)
  local ok,e=sinkFlush(sink);if not ok then return nil,e end
  if sink.file then
   if sink.file.flush then
    local called,wrote,why=pcall(sink.file.flush,sink.file)
    if not called or wrote~=true then return nil,"Project file flush failed: "..tostring((called and why) or wrote or "unknown I/O error")end
   end
   if sink.file.close then
    local called,closed,why=pcall(sink.file.close,sink.file)
    if not called or closed~=true then return nil,"Project file close failed: "..tostring((called and why) or closed or "unknown I/O error")end
   end
   local verified,ve=verifyDiskSink(sink)
   if not verified then return nil,ve end
   return sink.path
  end
  if J.collection then
   local ok,why=J.collection:finish();if not ok then return nil,why end
   M._markVerifiedCacheExport(sink.path,p.id)
   return "mod_cache/rave_fx/"..sink.path
  end
  local raw=table.concat(sink.chunks or{})
  -- A false-success cache write can truncate an otherwise complete export.
  -- Verify exact bytes and roll back to any previous successful export.
  local wrote,why=verifiedCacheReplace(sink.path,raw,"Async portable project cache export")
  if not wrote then return nil,why end
  M._markVerifiedCacheExport(sink.path,p.id)
  return "mod_cache/rave_fx/"..sink.path
 end
 local function openAssetReader(assetPath)
  -- User samples live in mod.cache.  Gen1Recomp's compatibility love.filesystem.newFile()
  -- can return a handle for a mod_cache/... path even when that handle is backed by a
  -- different private compat store, so probing it first can silently read zero bytes.
  -- Prefer the authoritative cache for mod_cache user samples; the expensive Base64
  -- work is still chunked/yielded below.  Ordinary filesystem imports keep true file
  -- streaming when the host exposes it.
  local key=userSampleKey(assetPath)
  if key then local r,e=openUserSampleCacheReader(key);if not r then return nil,(e or"User sample unavailable")..": "..tostring(assetPath)end;return r end
  if love and love.filesystem and love.filesystem.newFile then
   local ok,f=pcall(love.filesystem.newFile,assetPath,"r");if ok and f then
    local size=nil;if f.getSize then local oks,v=pcall(f.getSize,f);if oks then size=tonumber(v)end end
    return {mode="stream",size=size or 0,read=function(n)local okr,v,why=pcall(f.read,f,n);if okr then return v,why end;return nil,v end,close=function()if f.close then pcall(f.close,f)end end}
   end
  end
  return nil,"User sample unavailable: "..tostring(assetPath)
 end
 local function prepYield(stage,progress,extra)extra=extra or{};extra.stage=stage;extra.progress=clamp(tonumber(progress)or 0,0,1);coroutine.yield(extra)end
 J.thread=coroutine.create(function()
  prepYield("snapshot",.01);local copy=M._copyLiveProject(M._editableProjectView(p));copy._autosaveClock=nil;copy._autosavedAt=nil;copy._autosaveGeneration=nil
  local sampleRows={};local indexedRows,indexProblem,indexSnapshot=readUserSampleIndex();if indexProblem then return {ok=false,error=indexProblem}end;for _,r in ipairs(indexedRows)do sampleRows[r.path]=r end;local paths=referencedUserSamplePaths(copy);local estimate=0;
  -- Guard only referenced *indexed* samples. A legacy sample can already
  -- be held by a snapshot reader while an independent delete/migration occurs;
  -- unrelated My Samples changes must not invalidate those captured bytes.
  local indexedPlan={}
  local function indexedFingerprint(row)
   return table.concat({tostring(row.title),tostring(row.size),tostring(row.modified)},"\0")
  end
  for _,ap in ipairs(paths)do if sampleRows[ap]then indexedPlan[ap]=indexedFingerprint(sampleRows[ap])end end
  local function assertSampleCatalogStable()
   if not next(indexedPlan)then return end
   local actual,problem=readUserSampleIndexRaw()
   if problem then error("Sample library changed during export; retry with current recordings")end
   if actual==indexSnapshot then return end
   local currentRows,readProblem=readUserSampleIndex()
   if readProblem then error("Sample library changed during export; retry with current recordings")end
   local matches={}
   for _,row in ipairs(currentRows)do
    if indexedPlan[row.path]then matches[row.path]=indexedFingerprint(row)end
   end
   for ap,old in pairs(indexedPlan)do
    if matches[ap]~=old then error("Sample library changed during export; retry with current recordings")end
   end
   -- The changed catalog belongs to *unrelated* samples; adopt its raw bytes
   -- as the next cheap check without altering the captured project snapshot.
   indexSnapshot=actual
  end
  for _,ap in ipairs(paths)do estimate=estimate+math.max(0,tonumber(sampleRows[ap]and sampleRows[ap].size)or 0)end;if estimate>LIMIT then return {ok=false,error="Embedded user samples exceed 96 MB project limit"}end
  -- Pass289: the legacy buffered host cannot efficiently serialize 4 MB of
  -- portable data. Indexed WAV sizes give a conservative Base64 lower bound;
  -- refuse clearly oversized work BEFORE opening/reading a sample or writing
  -- any file. The existing sink limit still catches unknown project fields or
  -- inaccurate metadata, without ever touching an earlier completed export.
  if not opts.collect and bufferedCompat and 4*math.floor((estimate+2)/3)+#paths*128>M.LEGACY_COMPAT_EXPORT_MAX-64*1024 then
   return {ok=false,error=M._legacyProjectExportLimitError()}
  end
  if opts.collect then
   local plan,why=M.projectCollectionPlan(copy)
   if not plan or #plan.missing>0 then return {ok=false,error=why or ("Missing media: "..table.concat(plan.missing,", "))} end
  end
  local sink=openSink();J.sink=sink
  local function emit(v)local ok,e=sinkEmit(sink,v);if not ok then error(e)end end
  local nodeCount=0;local function writeValue(v,depth,seen)
   depth=depth or 0;if depth>32 then error("project nesting too deep")end;local tv=type(v)
   if tv=="nil"then emit("nil")elseif tv=="boolean"or tv=="number"then emit(tostring(v))elseif tv=="string"then emit(q(v))elseif tv=="table"then
    seen=seen or{};if seen[v]then error("project contains cyclic table")end;seen[v]=true;emit("{");local ks={};for k in pairs(v)do if type(k)=="string"or type(k)=="number"then ks[#ks+1]=k end end;table.sort(ks,function(a,b)return tostring(a)<tostring(b)end)
    for _,k in ipairs(ks)do local key=type(k)=="number"and("["..k.."]")or("["..q(k).."]");emit(key.."=");writeValue(v[k],depth+1,seen);emit(",");nodeCount=nodeCount+1;if nodeCount%128==0 then prepYield("project",.03+math.min(.12,nodeCount/8192*.12))end end;emit("}");seen[v]=nil
   else emit("nil")end
  end
  prepYield("project",.03);emit('{["kind"]="POKE_RAVE_PRBEAT",["embedsMasterReferenceAndZones"]=true,["embedsTakeSources"]=true,["packageVersion"]='..tostring(M.PROJECT_PACKAGE_VERSION)..',["project"]=');writeValue(copy,0,{});emit(',["embeddedAssets"]={');prepYield("project",.15)
  local totalRead=0;local denom=math.max(1,estimate);local embedded=0
  for ai,ap in ipairs(paths)do
   assertSampleCatalogStable()
   prepYield("asset_open",.15+.78*math.min(1,totalRead/denom),{asset=ai,assetCount=#paths})
   local reader,re=openAssetReader(ap);if not reader then error(re)end;J.reader=reader;J.assetReadMode=reader.mode;local row=sampleRows[ap];local title=tostring(row and row.title or ap:match("([^/]+)%.wav$")or"USER SAMPLE")
   emit("["..ai.."]={['path']="..q(ap)..",['title']="..q(title)..",['encoding']='base64',['data']=\"")
   local assetBytes=0
   while true do
    assertSampleCatalogStable()
    local chunk,why=reader.read(CHUNK);if chunk==nil then if why then reader.close();error(why)end;break end;if #chunk==0 then break end;assetBytes=assetBytes+#chunk;totalRead=totalRead+#chunk;if totalRead>LIMIT then reader.close();error("Embedded user samples exceed 96 MB project limit")end
    emit(base64Encode(chunk));local actualDenom=math.max(denom,totalRead+(#paths-ai)*math.max(reader.size or 0,0));prepYield("asset",.15+.78*math.min(1,totalRead/math.max(1,actualDenom)),{asset=ai,assetCount=#paths,assetBytes=assetBytes,totalAssetBytes=totalRead,readMode=reader.mode})
   end
   reader.close();J.reader=nil;assertSampleCatalogStable();emit("\",['size']="..assetBytes.."},");embedded=embedded+1;J.embeddedAssets=embedded;J.rawAssetBytes=totalRead
  end
  emit("}}");assertSampleCatalogStable();prepYield("finalize",.96);assertSampleCatalogStable();local finalPath,fe=finishSink(sink);if not finalPath then error(fe or"Project export write failed")end;assertSampleCatalogStable();J.sink=nil
  return {ok=true,path=finalPath,embeddedAssets=embedded,rawAssetBytes=totalRead,packageVersion=M.PROJECT_PACKAGE_VERSION}
 end)
 function J:update(quanta)
  if self.state=="done"or self.state=="error"or self.state=="cancelled"then return self.state end
  if self.cancelled then cleanup(self);self.thread=nil;self.state="cancelled";return self.state end
  if (tonumber(p._changeSerial)or 0)~=self.projectSerial then self.thread=nil;return fail(self,"Project changed during export; export again")end
  self.state="working";for _=1,math.max(1,math.floor(tonumber(quanta)or 2))do
   if self.cancelled then cleanup(self);self.thread=nil;self.state="cancelled";return self.state end
   local ok,payload=coroutine.resume(self.thread);if not ok then self.thread=nil;return fail(self,payload)end
   if coroutine.status(self.thread)=="dead"then self.thread=nil;if type(payload)~="table"or payload.ok~=true then return fail(self,type(payload)=="table"and payload.error or"Project export failed")end
    if (tonumber(p._changeSerial)or 0)~=self.projectSerial then return fail(self,"Project changed during export; export again")end
    M._activeProjectExportPaths[path]=nil
    local _,indexWarning=rememberProjectExport(payload.path,p.title);self.result={path=payload.path,projectParts=self.collection and #self.collection.parts,indexWarning=indexWarning,packageVersion=payload.packageVersion,embeddedAssets=payload.embeddedAssets,rawAssetBytes=payload.rawAssetBytes};self.progress=1;self.stage="done";self.stageLabel=labels.done;self.state="done";return self.state
   elseif type(payload)=="table"then self.stage=payload.stage or self.stage;self.stageLabel=labels[self.stage]or"EXPORTING PROJECT";self.progress=clamp(payload.progress or self.progress or 0,0,1);if payload.readMode then self.assetReadMode=payload.readMode end end
  end;return self.state
 end
 function J:cancel()if self.state=="done"or self.state=="error"or self.state=="cancelled"then return self.state end;self.cancelled=true;cleanup(self);self.thread=nil;self.state="cancelled";return self.state end
 return J
end
function M.newDawDeliveryJob(p,opts)
 return V.require("DawDelivery482").job(M,p,opts,deepcopy,writePortableBytes,M._readSingleProjectFile)
end
function M.newPublishJob(p,opts)
 opts=deepcopy(opts or{});local valid,ve=M.validate(p);if not valid then return nil,ve end
 local sourceSerial=tonumber(p._changeSerial)or 0
 local J={state="ready",stage="snapshot",stageLabel="PREPARING PROJECT",progress=0,prepProgress=0,result=nil,error=nil,cancelled=false,renderJob=nil,projectSerial=sourceSerial,snapshot=nil}
 local PREP_WEIGHT=.15;local RENDER_WEIGHT=.80
 local function prepYield(stage,prep)
  coroutine.yield({stage=stage,prep=clamp(tonumber(prep)or 0,0,1)})
 end
 J.prepThread=coroutine.create(function()
  prepYield("snapshot",.01)
  local q=M._copyLiveProject(p);q._autosaveClock=nil
  prepYield("validate",.04)
  local qValid,qWhy=M.validate(q);if not qValid then return {ok=false,error=qWhy or"Project validation failed"}end
  M.analyze(q,{yieldFn=function(stage,progress)prepYield(stage,.05+.72*clamp(tonumber(progress)or 0,0,1))end})
  prepYield("lightshow",.81)
  M.ensureLightshowCurrent(q)
  prepYield("preflight",.90)
  local pf=M.preflight(q,{eventCount=q.analysis and q.analysis.eventCount});if not pf.ok then return {ok=false,error="Preflight failed: "..tostring(pf.errors[1])}end
  prepYield("render_setup",.97)
  local path=opts.path or("music_maker/renders/"..tostring(q.id)..".wav");local render,e=M.newRenderJob(q,{path=path,cacheKey=path,noAttach=true,effectTail=clamp(tonumber(opts.effectTail)or 0,0,8)});if not render then return {ok=false,error=e}end
  return {ok=true,project=q,render=render,path=path}
 end)
 local stageLabels={snapshot="PREPARING PROJECT",validate="VALIDATING PROJECT",analysis_grid="BUILDING ANALYSIS GRID",analysis_events="ANALYZING SONG EVENTS",analysis_sort="SORTING SONG EVENTS",analysis_chokes="RESOLVING CHOKE GROUPS",analysis_pulses="ANALYZING ENERGY",analysis_markers="ANALYZING SONG SECTIONS",analysis_finalize="FINALIZING ANALYSIS",lightshow="PREPARING LIGHTSHOW",preflight="CHECKING PROJECT",render_setup="PREPARING MASTER",render="RENDERING MASTER AUDIO",save="SAVING PROJECT",catalog="UPDATING MY BEATS",done="PUBLISHED"}
 local function fail(self,msg)self.error=tostring(msg or"Publish failed");self.state="error";return self.state end
 local function updateStage(self,stage,prep)
  self.stage=stage or self.stage;self.stageLabel=stageLabels[self.stage]or"PREPARING PUBLISH";self.prepProgress=clamp(tonumber(prep)or self.prepProgress or 0,0,1);self.progress=PREP_WEIGHT*self.prepProgress
 end
 function J:update(blocks)
  if self.state=="done"or self.state=="error"or self.state=="cancelled"then return self.state end
  if self.cancelled then if self.renderJob and self.renderJob.cancel then self.renderJob:cancel()end;self.state="cancelled";return self.state end
  if (tonumber(p._changeSerial)or 0)~=self.projectSerial then if self.renderJob and self.renderJob.cancel then self.renderJob:cancel()end;return fail(self,"Project changed during publish; publish again")end
  if self.prepThread then
   self.state="preparing";local quanta=math.max(1,math.floor(tonumber(blocks)or 2))
   for _=1,quanta do
    if self.cancelled then self.state="cancelled";return self.state end
    local ok,payload=coroutine.resume(self.prepThread)
    if not ok then self.prepThread=nil;return fail(self,payload)end
    if coroutine.status(self.prepThread)=="dead"then
     self.prepThread=nil
     if type(payload)~="table"or payload.ok~=true then return fail(self,type(payload)=="table"and payload.error or"Publish preparation failed")end
     self.snapshot=payload.project;self.renderJob=payload.render;self.stage="render";self.stageLabel=stageLabels.render;self.prepProgress=1;self.progress=PREP_WEIGHT
     break
    elseif type(payload)=="table"then updateStage(self,payload.stage,payload.prep)end
   end
   if self.prepThread or not self.renderJob then return self.state end
  end
  self.state="rendering";self.stage="render";self.stageLabel=stageLabels.render;local st=self.renderJob:update(blocks or 2);self.progress=PREP_WEIGHT+RENDER_WEIGHT*clamp(self.renderJob.progress or 0,0,1)
  if st=="error"then return fail(self,self.renderJob.error)elseif st=="cancelled"then self.state="cancelled";return self.state elseif st~="done"then return self.state end
  if (tonumber(p._changeSerial)or 0)~=self.projectSerial then return fail(self,"Project changed during publish; publish again")end
  local q=self.snapshot;if not q then return fail(self,"Publish snapshot unavailable")end
  self.stage="save";self.stageLabel=stageLabels.save;self.progress=.97;p.analysis=deepcopy(q.analysis);p.lightshow=deepcopy(q.lightshow);p.render=deepcopy(self.renderJob.result);local saved,why=M.save(p,true);if not saved then return fail(self,why or"Project save failed")end
  self.stage="catalog";self.stageLabel=stageLabels.catalog;self.progress=.99;local MB=V.require("MyBeats");local row,me=MB.publish(p,p.render);if not row then return fail(self,me or"My Beats publish failed")end
  self.result=row;self.warning=me;self.progress=1;self.stage="done";self.stageLabel=stageLabels.done;self.state="done";return self.state
 end
 function J:cancel()
  if self.state=="done"or self.state=="error"or self.state=="cancelled"then return self.state end
  self.cancelled=true;if self.renderJob and self.renderJob.cancel then self.renderJob:cancel()end;self.prepThread=nil;self.state="cancelled";return self.state
 end
 return J
end
function M.publish(p)
 local pf=M.preflight(p);if not pf.ok then return nil,"Preflight failed: "..tostring(pf.errors[1]) end
 M.analyze(p);M.ensureLightshowCurrent(p);local r,e=M.render(p);if not r then return nil,e end;local saved,why=M.save(p,true);if not saved then return nil,why end;local MB=V.require("MyBeats");return MB.publish(p,r)
end
return M
