-- User selected presentation alignment. The engine's audio transport,
-- analysis cache and authenticated hit timestamps remain in source seconds.
local V=...
local M={revision=0}
local names={'Speaker','Wired','Bluetooth','HDMI'}
local values={0,0,0,0}
local index,offset=1,0
local path='poke_rave/concert1177/sync.txt'
local cache=V and V.mod and V.mod.cache
local function valid(v)return type(v)=='number' and v>=-250 and v<=250 and v%1==0 end
local function read()
 if not cache then return end
 local ok,v=pcall(cache.read,cache,path)
 if ok then return v end
end
local original=read()
if type(original)=='string' and #original<80 then
 local i,a,b,c,d=original:match('^S1 ([1-4]) (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+)$')
 a,b,c,d=tonumber(a),tonumber(b),tonumber(c),tonumber(d)
 if i and valid(a) and valid(b) and valid(c) and valid(d) then
  index=tonumber(i);values={a,b,c,d};offset=values[index]*.001
 end
end
local function set(i,v)
 if not cache or not valid(v) then return false end
 local previous=values[i]
 values[i]=v
 local bytes='S1 '..i..' '..table.concat(values,' ')
 local ok,written=pcall(cache.write,cache,path,bytes)
 if not ok or not written or read()~=bytes then values[i]=previous;return false end
 index=i;offset=v*.001;M.revision=M.revision+1
 return true
end
function M.current()return names[index],values[index] end
function M.profile(delta)
 if not valid(delta) then return false end
 local i=1+(index-1+delta)%4
 return set(i,values[i])
end
function M.adjust(ms)
 if type(ms)~='number' or ms~=ms or math.abs(ms)>500 then return false end
 return set(index,math.max(-250,math.min(250,values[index]+math.floor(ms+.5))))
end
function M.reset()return set(index,0) end
function M.time(t,tr)
 if offset==0 or type(t)~='number' or t~=t or t<0 or t==math.huge then return t end
 local v=t-offset
 if v<0 then return 0 end
 local finish=tr and tr.duration
 if type(finish)=='number' and finish>0 and v>=finish then return math.max(0,finish-.000001) end
 return v
end
return M
