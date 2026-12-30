-- Reassign existing, permitted response lanes before a phrase begins.
-- The renderer owns all geometry and light. One live route and one bounded
-- observation, with no references to a scene, song, audio stream or map.
local V=...
local M={}
local Set=V.require('DirectorSetPlanner')
local max,min,abs=math.max,math.min,math.abs
local function valid(x)return type(x)=='number' and x==x and abs(x)<1e8 end
local empty={}
local hall={'gobo','environment','floor'}
local room={'floor','environment','gobo'}
local skyline={'environment','gobo','floor','cloud'}
local field={'floor','cloud','environment','gobo'}
local lake={'environment','cloud','gobo','floor'}
local wood={'environment','floor','gobo','cloud'}
local routes={
 cave=hall, gym=hall, generic_indoor=room,pokemon_center=room,
 dense_town=skyline,town_plaza=skyline,stadium=skyline,
 forest=wood, water=lake,shoreline=lake,bridge=lake,
 open_field=field,open_route=field,mountain=skyline
}
-- Frame a returning contour in the surroundings appropriate to the room.
-- The lead family keeps the Director's identity throughout the phrase.
local backdrop={forest='environment',dense_town='gobo',town_plaza='environment',
 shoreline='floor',water='environment',bridge='floor',open_route='cloud',
 mountain='cloud',stadium='environment',cave='gobo',gym='gobo',
 generic_indoor='environment',pokemon_center='floor'}
local function on(v)return v~=false and v~='off' and v~='0' and v~=0 end
local function allowed(s,k,get,craft)
 if not k then return false end
 if k=='cloud' then
  local r=routes[s.venueType]
  if r==hall or r==room then return false end
  if get then
   if not on(get('clouds')) then return false end
   if on(get('cloudBank2Enabled')) then
    local light=get('cloudBank2Light')
    if light and light~='director' and light~='authored' then return false end
   elseif not on(get('cloudBank1Enabled')) then return false end
  end
 end
 return not craft or craft.admitted(s,k,get)
end
local function replace(s,order,other,get,craft)
 for i=1,#order do
  local k=order[i]
  if k~=other and allowed(s,k,get,craft) then return k end
 end
end
-- For the offline schematic or a live route at the start of its lease.
-- Optional context can be a festival snapshot plus get/craft. A rehearsal
-- query must never consume the running show's postponed correction.
function M.pair(book,c,context,get,craft,a,b,advice)
 local s=context or empty
 if not a then
  local style=V.require('DirectorStage608').styles[book.director]
  if not style then return end
  a,b=style[1],style[2]
  if c and c.invert1175 and a~='cloud' then a,b=b,a end
 end
 get=get or s.get
 craft=craft or s.craft
 if not craft and get then craft=V.require('DirectorSceneCraft489') end
 local order=routes[s.venueType] or field
 local roof=(order==hall or order==room) and (a=='cloud' or b=='cloud')
 local reason=roof and 'roof' or 'schedule'
 -- Keep the programmed reply. Give the weaker depth layer a place to
 -- frame the next phrase if the preceding release was hard to read.
 if not advice and c and (c.invert1175 or c.dramaticRole=='climax') then
  local framing=backdrop[s.venueType]
  if framing and framing~=a and framing~=b and allowed(s,framing,get,craft) then
   b=framing;reason='landscape'
  end
 end
 if advice then
  reason=advice
  local preferred=advice=='narrow' and 'environment' or order[1]
  if preferred==a then a,b=b,a else b=preferred end
 end
 if not allowed(s,a,get,craft) then
  a=replace(s,order,b,get,craft)
  if reason=='schedule' then reason='alternate' end
 end
 if not allowed(s,b,get,craft) then
  b=replace(s,order,a,get,craft)
  if reason=='schedule' then reason='alternate' end
 end
 return a,b,reason
end
local live,obs={},{}
local function same(p,b,s)
 return p.sha==b.sha and p.director==b.director and p.serial==s.serial
    and p.epoch==s.transport1177 and p.map==s.roomMap1177 and p.room==s.venueType
end
local function stamp(p,b,s)
 p.sha=b.sha;p.director=b.director;p.serial=s.serial
 p.epoch=s.transport1177;p.map=s.roomMap1177;p.room=s.venueType
end
-- Use only real, clipped, lit head counts, already gathered by audit 569.
-- A head near the focal point after the last bank opens suggests that the
-- release stayed narrow. Frustum coverage is not framebuffer contrast.
function M.observe(q,s,motion)
 local b=q.book
 local c=q.gentle607 or q.cue
 if not c or c.phase~='drop' or not c.rhythm1175 or not b or not b.sha or
    not s.roomMap1177 or not valid(s.transport1177) or not valid(s.serial)
    or not motion or motion.heads<4 or not valid(q.t) or q.t>=c.finish then return end
 local t=q.t
 local clock=c.rhythm1175
 local opened=c.arrival+max(clock[2],clock[4],clock[6],clock[8])
 if t<opened or t>opened+min(c.bar,1.75) then return end
 if not same(obs,b,s) or obs.id~=c.id or t<obs.time or t-obs.time>.40 then
  stamp(obs,b,s)
  obs.id=c.id;obs.first=t;obs.time=t;obs.count=0;obs.hidden=0;obs.narrow=0
  obs.finish=c.finish;obs.result=nil;obs.spent=false
 elseif t-obs.time<.07 then return end
 obs.time=t;obs.count=obs.count+1
 if motion.visible/motion.heads<.33 then obs.hidden=obs.hidden+1
 elseif motion.near/motion.visible>.67 then obs.narrow=obs.narrow+1 end
 if obs.count>=3 and t-obs.first>=.15 then
  obs.result=obs.hidden*4>=obs.count*3 and 'obstructed' or
             obs.narrow*4>=obs.count*3 and 'narrow' or nil
 end
end
function M.assign(book,c,s,f,get,craft,a,b,source,start,ordinary)
 local t=f.time
 -- The current pair survives motion, changes of camera and the release.
 -- Recheck permissions every use. A withdrawn permission goes quiet until
 -- the next lease instead of handing a half-finished fade to another lane.
 if not live.time or not same(live,book,s) or live.id~=source or not source or live.start~=start or t<live.time then
  local advice
  if obs.result and not obs.spent and same(obs,book,s) and valid(start) and
      start>=obs.finish and start-obs.finish<=8*book.bar and t-start<=min(.35,.2*book.bar) then
   advice=obs.result;obs.spent=true
  end
  stamp(live,book,s)
  live.id=source;live.start=start
  live.a,live.b,live.reason=M.pair(book,c,s,get,craft,a,b,advice)
  if ordinary and not advice and s.directorSetPlanner then
   local tail=Set.recall1177(s,book,source,start,t)
   if tail and allowed(s,tail,get,craft) then
    if live.a==tail then live.a=live.b end
    live.b=tail;live.reason='segue'
   end
  end
 else
  if not allowed(s,live.a,get,craft) then live.a=nil end
  if not allowed(s,live.b,get,craft) then live.b=nil end
 end
 if s.directorSetPlanner and valid(book.duration) and t>=book.duration-8*book.bar then
  f.exitSha1177=book.sha
 end
 live.time=t
 f.roleReason1177=live.reason;f.room1177=live.room
 return live.a,live.b
end
return M
