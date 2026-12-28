-- Exact full decoded PCM identity, NOT a perceptual fingerprint. All channels,
-- sample order, depth, sample rate and frame count are part of the proof.
-- Fixed-size blocks make the result independent of decoder chunk boundaries.
-- No memory of an import, filename, duration, or cached metadata can attest it.
local V=...
local M={VERSION='pcm495-block-sha256-v1',BLOCK=1048576,MAX_BYTES=536870912}
local function integer(x)return type(x)=='number' and x==math.floor(x) and x>0 and x<1e9 end
local function hash(data)return love.data.hash('sha256',data)end
local function hex(raw)return love.data.encode('string','hex',raw)end
local function format(dec)
 local sr,ch,depth=dec:getSampleRate(),dec:getChannelCount(),dec:getBitDepth()
 if not(integer(sr) and integer(ch) and integer(depth)) or sr>192000 or ch>8 or (depth~=8 and depth~=16) then return nil end
 return sr,ch,depth
end
local function compute(dec)
 local sr,ch,depth=format(dec);if not sr then return nil,'format' end
 local stride=ch*depth/8;local blocks,parts={},{};local total,used=0,0
 while true do
  local data=dec:decode();if not data then break end
  local count=data:getSampleCount();if count==0 then break end
  if not integer(count) or data:getSampleRate()~=sr or data:getChannelCount()~=ch or data:getBitDepth()~=depth then return nil,'format_change' end
  local bytes=data:getString()
  if type(data)=='userdata' and data.release then data:release() end
  if type(bytes)~='string' or #bytes~=count*stride then return nil,'bytes' end
  total=total+#bytes;if total>M.MAX_BYTES then return nil,'budget' end
  -- Concatenating the entire growing tail on every decoder read used
  -- hundreds of MiB. Keep fragments until one complete block is ready.
  local i=1
  while i<=#bytes do
   local take=math.min(M.BLOCK-used,#bytes-i+1)
   parts[#parts+1]=take==#bytes and bytes or bytes:sub(i,i+take-1)
   used=used+take;i=i+take
   if used==M.BLOCK then
    blocks[#blocks+1]=hash(table.concat(parts))
    parts={};used=0
   end
  end
 end
 if total==0 or total%stride~=0 then return nil,'empty' end
 if used>0 then blocks[#blocks+1]=hash(table.concat(parts)) end
 local frames=total/stride
 local d=hex(hash(M.VERSION..'|'..sr..'|'..ch..'|'..depth..'|'..frames..'|'..table.concat(blocks)))
 return {digest=d,rate=sr,channels=ch,depth=depth,frames=frames}
end
function M.compute(dec)
 if not (dec and love and love.data and love.data.hash and love.data.encode) then return nil,'unavailable' end
 local ok,result,why=pcall(compute,dec);if not ok then return nil,'decode_or_hash_failure' end;return result,why
end
local atlas
function M.identify(dec)
 if not dec then return nil end
 if not atlas then atlas=V.require('DirectorPCMIdentityAtlas495') end
 if type(atlas)~='table' or atlas.version~=M.VERSION then return nil end
 -- Format and duration are cost filters only, never positive proof. Missing
 -- duration may still be decoded, but nonmatching metadata saves a full pass.
 local ok,sr,ch,depth=pcall(format,dec);if not ok or not sr then return nil end
 local durOK,duration=pcall(function()return dec:getDuration()end)
 local eligible=false
 for _,r in pairs(atlas.tracks)do
  if sr==r.rate and ch==r.channels and depth==r.depth and (not durOK or type(duration)~='number' or duration<=0 or math.abs(duration-r.frames/r.rate)<=.5)then eligible=true;break end
 end
 if not eligible then return nil end
 local proof=M.compute(dec);if not proof then return nil end
 local match=nil
 for file,r in pairs(atlas.tracks)do
  if proof.digest==r.digest and proof.frames==r.frames and proof.rate==r.rate and proof.channels==r.channels and proof.depth==r.depth then
   if match then return nil end -- duplicate PCM identities must not choose conflicting scores
   match={file=file,sha256=r.sha256,digest=proof.digest,frames=proof.frames,rate=proof.rate}
  end
 end
 return match
end
return M
