-- A score is prepared once per performance plan. No extra lights, notes,
-- exposure, hit, strobe, hardware clock or changes to the song grid.
local V=...
local C={revision=0}
local Compose=V and V.require and V.require('DirectorComposition1177')
local max,min,abs,floor=math.max,math.min,math.abs,math.floor
local function ease(x)
 if x<=0 then return 0 elseif x>=1 then return 1 end
 return x*x*(3-2*x)
end
-- Beat offsets per rank, travel in beats, secondary travel, anticipation,
-- reply, atmospheric tail, order of depth. Lead movement always starts at 0.
C.styles={
 headliner={'Crown reveal','Wings answer the central V',{0,.05,.46,.46},.97,1.22,.12,.50,1.6,1},
 laser_architect={'Sliding planes','Open a window then turn the rear plane',{0,.34,.83,1.09},1.16,1.34,.24,.84,1.3,2},
 cinematic={'Horizon slit','Far layer rises before the foreground',{0,.68,1.12,1.42},1.65,1.77,.36,1.53,2.5,3},
 bass_destroyer={'Low recoil','Answer the low attack from the other shelf',{0,.02,.21,.65},.77,.91,.08,.26,1.1,4},
 trance_dream={'Ribbon tide','Lift one continuous arc from bank to bank',{0,.40,.80,1.20},1.51,1.68,.20,1.16,2.3,5},
 underground={'Negative space','Keep the middle open until the offbeat',{0,.51,1.49,1.54},1.12,1.12,.30,1.44,1.5,6},
 chaos={'Fracture and fold','Break the axis once then restore symmetry',{0,.91,.13,1.07},.88,1.24,.17,.93,1.8,7}
}
C.order={'headliner','laser_architect','cinematic','bass_destroyer','trance_dream','underground','chaos'}
local bookKey,bookEdits
local function key(b)
 return b.sha..'/'..floor(b.duration*1000+.5)
end
local kinds={["false"]=true,soft=true,full=true,hold=true,solo=true,mirror=true}
local function path(s)
 local h=5381
 for i=1,#s do h=(33*h+s:byte(i))%4294967296 end
 return 'poke_rave/concert1175/'..string.format('%08x',h)..'.data'
end
local function read(s)
 local cache=V.mod and V.mod.cache
 if cache then local ok,v=pcall(cache.read,cache,path(s));if ok then return v end end
end
-- Decode a complete slot before editing it. A truncated file may still
-- contain playable marks. Never overwrite it with just the readable prefix.
local function decode(id,duration,v)
 local a={}
 if v==nil then return a end
 if type(v)~='string' or #v>=8192 then return a,'Check saved marks' end
 if v:sub(1,#id+1)~=id..'\n' then return a,'Different recording in save slot' end
 local pos,previous=#id+2,nil
 while pos<=#v do
  local first,last,digits,k=v:find('(%d+) ([a-z]+)\n',pos)
  if first~=pos or #a>=64 or not kinds[k] then return a,'Check saved marks' end
  local ms=tonumber(digits)
  if not ms or ms<=0 or ms*.001>=duration or previous and ms-previous<700 then
   return a,'Check saved marks'
  end
  a[#a+1]={t=ms*.001,k=k}
  previous=ms;pos=last+1
 end
 return a
end
function C.edits(b)
 local id=key(b)
 if bookKey==id then return bookEdits end
 bookEdits=decode(id,b.duration,read(id));bookKey=id
 return bookEdits
end
local function nearestDrop(b,t)
 local target,nearest=nil,.750001
 for _,list in ipairs({b.cues or {},b.gentle607 or {}}) do
  for _,v in ipairs(list)do
   local distance=abs(t-v.arrival)
   if v.phase=='drop' and distance<nearest then target,nearest=v,distance end
  end
 end
 return target
end
function C.save(b,t,k)
 if not b or type(b.sha)~='string' or #b.sha<1 or #b.sha>1024 or not (kinds[k] or k=='clear') or
    type(t)~='number' or not(t>0 and t<b.duration) then return false,'Choose a point inside the recording' end
 local cache=V.mod and V.mod.cache
 if not cache then return false,'Storage unavailable' end
 local a={};local id=key(b)
 -- Keep storage keys backward compatible. A collision must never replace
 -- another track's file. All distance checks use stored milliseconds.
 local name=path(id)
 local readable,before,errRead=pcall(cache.read,cache,name)
 if not readable then return false,'Cannot read saved marks' end
 -- This host returns nil plus an error for both a missing slot and a
 -- failed read. Only create a new file if storage confirms it is absent.
 if before==nil then
  if cache.exists then
   local checked,exists=pcall(cache.exists,cache,name)
   if not checked or exists~=false then return false,'Cannot read saved marks' end
  elseif errRead~=nil then return false,'Cannot read saved marks' end
 end
 local saved,err=decode(id,b.duration,before)
 if err then return false,err end
 t=floor(t*1000+.5)*.001
 if t<=0 or t>=b.duration then return false,'Choose a point inside the recording' end
 local matched=false
 for _,e in ipairs(saved)do
  if abs(e.t-t)>.750001 then a[#a+1]=e
  elseif matched then return false,'Two marks nearby / move closer'
  else matched=true end
 end
 if k~='clear' then
  local target=k~='solo' and nearestDrop(b,t)
  if target then
   for _,e in ipairs(a)do
    if e.k~='solo' and nearestDrop(b,e.t)==target then return false,'Cue already marked / clear first' end
   end
  end
  a[#a+1]={t=t,k=k}
 end
 if #a>64 then return false,'64 marks used' end
 table.sort(a,function(x,y)return x.t<y.t end)
 local buf={id..'\n'}
 for _,e in ipairs(a)do buf[#buf+1]=floor(e.t*1000+.5)..' '..e.k..'\n' end
 local bytes=table.concat(buf)
 local ok,r=pcall(cache.write,cache,path(id),bytes)
 if not ok or r==false or read(id)~=bytes then return false,'Save failed' end
 bookKey=nil;C.revision=C.revision+1
 return true
end
local function scene(b,t)
 for _,s in ipairs(b.sceneScores)do if s.start<=t and t<s.finish then return s end end
end
local function clash(b,t,z,list,merge)
 if not list then return end
 for _,v in ipairs(list)do
  if v.start<z and t<(v.followFinish or v.finish) and v~=merge then return true end
 end
end
local function reserve(b,t,z,v)
 return clash(b,t,z,b.breaks) or clash(b,t,z,b.cues,v) or clash(b,t,z,b.gentle607)
end
-- Regions have independent files. A correction can be removed without
-- discarding any other track, downbeat, or existing single-point marks.
local rangesID,ranges
local tag1177={solo=true,['break']=true,build=true}
local function readRanges(b,id)
 local cache=V.mod and V.mod.cache
 if not cache then return {},'Storage unavailable' end
 local name=path(id)
 local ok,v,err=pcall(cache.read,cache,name)
 if ok and v==nil then
  if cache.exists then
   local checked,exists=pcall(cache.exists,cache,name)
   if checked and exists==false then return {} end
  elseif not err then return {} end
 end
 if not ok or type(v)~='string' or #v>8192 or v:sub(1,#id+1)~=id..'\n' then
  return {},'Cannot read regions'
 end
 local a,pos,last={},#id+2,0
 while pos<=#v do
  local first,stop,x,y,kind=v:find('(%d+) (%d+) ([a-z]+)\n',pos)
  x,y=tonumber(x),tonumber(y)
  if first~=pos or not tag1177[kind] or #a>=64 or not x or not y or x<last or y-x<350 or y>b.duration*1000+.5 then
   return {},'Check region file'
  end
  a[#a+1]={start=x*.001,finish=y*.001,kind=kind}
  pos=stop+1;last=y
 end
 return a
end
function C.regions(b)
 local id=key(b)..'/regions'
 if id~=rangesID then
  ranges=readRanges(b,id);rangesID=id
 end
 return ranges
end
function C.region(b,x,y,kind)
 if not b or type(b.sha)~='string' or #b.sha<1 or #b.sha>1024 or type(x)~='number' or type(y)~='number'
  or not (x>=0 and y>=x and y<=b.duration) or not (tag1177[kind] or kind=='clear') then return false,'Check In and Out' end
 local id=key(b)..'/regions'
 local a,err=readRanges(b,id)
 if err then return false,err end
 local ms,stop=floor(x*1000+.5),floor(y*1000+.5)
 x,y=ms*.001,stop*.001
 if kind=='clear' then
  local index
  for i,r in ipairs(a)do
   if x>=r.start and x<=r.finish then
    if index then return false,'Select inside one region' end
    index=i
   end
  end
  if not index then return false,'No region here' end
  table.remove(a,index)
 else
  if stop-ms<350 then return false,'At least 350 ms' end
  if #a>=64 then return false,'64 regions used' end
  if clash(b,x,y,a) then return false,'Overlapping region' end
  if reserve(b,x,y) then return false,'Protected cue / choose a gap' end
  a[#a+1]={start=x,finish=y,kind=kind}
  table.sort(a,function(p,q)return p.start<q.start end)
 end
 local buf={id..'\n'}
 for _,r in ipairs(a)do buf[#buf+1]=floor(r.start*1000+.5)..' '..floor(r.finish*1000+.5)..' '..r.kind..'\n' end
 local bytes=table.concat(buf)
 local cache=V.mod.cache
 local ok,status=pcall(cache.write,cache,path(id),bytes)
 if not ok or status==false or read(id)~=bytes then return false,'Region write failed' end
 rangesID=nil;C.revision=C.revision+1
 return true,kind=='clear' and 'Region cleared' or 'Saved '..kind..' region'
end
local function applyRanges(b,held)
 local a=C.regions(b)
 if #a==0 then return end
 for _,r in ipairs(a)do
  local x,z=r.start,r.finish
  if reserve(b,x,z) or clash(b,x,z,b.lines1175) then held(x)
  elseif r.kind=='solo' then
   b.lines1175=b.lines1175 or {}
   b.lines1175[#b.lines1175+1]={start=x,finish=z,kind='sustain',score=.8,register=2,shape='O',
     id='region-lead-'..x,marked=true}
  elseif r.kind=='break' then
   -- Isolate the published plan. Never insert user edits into a shared
   -- import analysis, which also backs the other six performances.
   if not b.hasBreak1177 then
    local copy={};for i,e in ipairs(b.breaks or {})do copy[i]=e end
    b.breaks=copy;b.hasBreak1177=true
   end
   b.breaks[#b.breaks+1]={start=x,arrival=x+min((z-x)*.35,b.bar*.75),finish=z,
    kind='breakdown',delivery608='suspension',spread608=.38,delay608=.15,manual1177=true}
  else
   b.builds1177=b.builds1177 or {};b.builds1177[#b.builds1177+1]=r
  end
 end
 if b.hasBreak1177 then table.sort(b.breaks,function(x,y)return x.start<y.start end) end
end
-- Only one motor owner. Coincident accents keep their original optical
-- event on the original list. They may lend the motion to a gentle return.
function C.pair(c,t)
 return c.phase=='accent' and abs(c.arrival-t)<=.030001
end
function C.prepare(b)
 local extra=not b.import612 and V.require('DirectorEvidence1175')[b.path]
 if extra and extra.sha~=b.sha then extra=nil end
 local marks=C.edits(b)
 local bar=b.bar
 local function add(t,kind,score)
  local s=scene(b,t)
  if not s or t<bar*1.5 or t+bar>b.duration then return end
  local start,finish=max(0,t-bar*2),min(b.duration,t+bar*2)
  if b.chapters then
   for _,r in ipairs(b.chapters.rows) do
    if r.start<=t and t<r.finish and (r.phase=='outro' or r.phase=='pre_finale') then return end
   end
  end
  if kind=='solo' then
   start=t;finish=min(t+bar*4,b.duration)
   if reserve(b,start,finish) or clash(b,start,finish,b.lines1175) then return end
   b.lines1175=b.lines1175 or {}
   b.lines1175[#b.lines1175+1]={start=t,finish=finish,kind='sustain',score=.75,register=2,
      shape='O',id='manual-lead-'..t,marked=true}
   return true
  end
  local pair
  for _,v in ipairs(b.cues)do
   if C.pair(v,t) and start<=v.start and finish>=v.finish then pair=v;t=v.arrival;break end
  end
  if reserve(b,start,finish,pair) or clash(b,start,finish,b.lines1175) then return end
  b.gentle607=b.gentle607 or {}
  b.gentle607[#b.gentle607+1]={start=start,finish=finish,arrival=t,bar=bar,settle=t-.09,
    axis=s.axis,look=b.cfg.look,lead=s.lead,strength=score,score=score,phase='drop',block=s.block,
    gentle607=true,kind='gentle_return',id='motion-'..t,manual1175=kind~='measured',bold1175=kind=='full'}
  if pair then
   pair.return1175=b.gentle607[#b.gentle607]
   pair.return1175.pair1175=pair.id
  end
  return true
 end
 -- Compile automatic returns before resolving local corrections. An
 -- existing return is an addressable movement, even when it was added by
 -- the supplemental scan and shares a scene with another cue.
 if extra then
  for _,r in ipairs(extra.returns)do
   local t=r[1];local s=scene(b,t)
   if s and s.energy>=.26 and s.action~='resolve' and s.action~='thin' and
     t>4*bar and t<b.duration-3*bar then add(t,'measured',r[2]) end
  end
 end
 local function held(t)
  b.held1175=b.held1175 or {};b.held1175[t]=true
 end
 for _,m in ipairs(marks)do
  local target=nearestDrop(b,m.t)
  if m.k=='false' then
   -- Veto a soft movement without erasing the original optical accent.
   -- A structural drop may have a protected attack and cannot be erased.
   if target and target.gentle607 then
    for _,v in ipairs(b.cues)do if v.return1175==target then v.return1175=nil end end
    for j,v in ipairs(b.gentle607)do if v==target then table.remove(b.gentle607,j);break end end
   elseif target then held(m.t) end
   -- False is local to the matching return. Never silence its siblings.
  elseif m.k=='solo' then
   if not add(m.t,m.k) then held(m.t) end
  elseif target then
   target.take1175=m.k
   -- Retiming a free soft gesture changes only its own motor clock.
   -- Paired accents and impact cues keep their protected attack.
   if target.gentle607 and not target.pair1175 and (m.k=='soft' or m.k=='full')
       and m.t-target.start>=1.65 and target.finish-m.t>=.82 then
    target.arrival=m.t;target.settle=m.t-.09
   end
   if m.k=='soft' or m.k=='full' then target.bold1175=m.k=='full' end
  elseif m.k=='soft' or m.k=='full' then
   if not add(m.t,m.k,.7) then held(m.t) end
  else
   local s=scene(b,m.t);if s then s.take1175=m.k end
  end
 end
 applyRanges(b,held)
 if extra then
  for _,r in ipairs(extra.leads)do
   if not reserve(b,r[1],r[2]) and not clash(b,r[1],r[2],b.lines1175) then
    b.lines1175=b.lines1175 or {}
    b.lines1175[#b.lines1175+1]={start=r[1],finish=r[2],kind='run',register=r[3],score=r[4],shape=r[5] or 'O',id='foreground-'..r[1]}
   end
  end
 end
 if b.lines1175 then
  -- Solo607 stops at the first future row. A later manual mark must not
  -- shadow an earlier measured foreground line.
  table.sort(b.lines1175,function(a,b)return a.start<b.start end)
  b.supplement1175={sha256=b.sha,bpm=240/b.bar,duration=b.duration,events=b.lines1175}
 end
 if b.gentle607 then table.sort(b.gentle607,function(a,b)return a.arrival<b.arrival end) end
end
-- Two independent automation lanes follow the assigned roles through
-- room substitutions. The destination, gain ceiling and attack stay protected.
C.envelopes={'Auto','Snap','Lift','Late','Glide','Echo'}
-- Entries are delay and recovery in beats. A role can resume only its
-- already admitted level. There is no new trigger, flash or light.
local shapes={{0,0},{0,.50},{.25,1},{1.5,.75},{.5,3},{2,1.5}}
local function mixKey(b)return 'mix1177/'..key(b)..'/'..b.director end
local function unpackMix(id,raw,duration)
 if raw==nil then return {} end
 if type(raw)~='string' or #raw>4096 or raw:sub(1,#id+1)~=id..'\n' then return end
 local rows={}
 local pos,previous,n=#id+2,0,0
 while pos<=#raw do
  local first,last,time,indices=raw:find('(%d+) ([1-6][1-6])\n',pos)
  if first~=pos or n==64 then return end
  local ms=tonumber(time)
  if not ms or ms<=previous or ms*.001>=duration then return end
  rows[ms]=tonumber(indices);pos=last+1;previous=ms;n=n+1
 end
 return rows
end
local function mixTime(c)return floor(c.arrival*1000+.5) end
function C.mix(b,c,x,y)
 if not(b and c and c.rhythm1175 and shapes[x] and shapes[y] and C.styles[b.director] and type(b.sha)=='string' and #b.sha>0 and #b.sha<=1024) then return false,'Choose a scored drop' end
 if nearestDrop(b,c.arrival)~=c then return false,'Check selected cue' end
 local id=mixKey(b)
 local cache=V.mod and V.mod.cache
 if not cache then return false,'Storage unavailable' end
 local name=path(id)
 local ok,raw,err=pcall(cache.read,cache,name)
 if not ok then return false,'Cannot read mix' end
 if raw==nil then
  if cache.exists then
   local checked,exists=pcall(cache.exists,cache,name)
   if not checked or exists~=false then return false,'Cannot read mix' end
  elseif err~=nil then return false,'Cannot read mix' end
 end
 local rows=unpackMix(id,raw,b.duration)
 if not rows then return false,'Check saved mix' end
 rows[mixTime(c)]=(x+y>2) and (10*x+y) or nil
 local times={}
 for ms in pairs(rows)do times[#times+1]=ms end
 if #times>64 then return false,'64 mixes used' end
 table.sort(times)
 local buf={id..'\n'}
 for _,ms in ipairs(times)do buf[#buf+1]=ms..' '..rows[ms]..'\n' end
 local bytes=table.concat(buf)
 local written,result=pcall(cache.write,cache,name,bytes)
 if not written or result==false or read(id)~=bytes then return false,'Save failed' end
 C.revision=C.revision+1
 return true,'Mix saved'
end
-- The listening grid is editable. Only beat lengths are tempo mapped.
-- A bar-relative tail, a protected source attack and a release's two-bar
-- final pose keep their own original clocks. Compile any tempo boundaries
-- once so neither an emitter nor a playback frame scans a song's grid.
local function mapClock(c,a)
 c.clock1178=nil
 if not(a and a.verified and a.map and a.map[1]) then
  c.pulse1178=c.bar*.25
  return
 end
 local map=a.map
 local i,last=1,#map
 while i<last do
  local j=floor((i+last+1)/2)
  if map[j].time<=c.arrival then i=j else last=j-1 end
 end
 local length=60/map[i].bpm
 c.pulse1178=length
 local at,beat=0,0
 -- Preserve the canonical fractional pulse across a boundary. Store
 -- only *local* changes and cover the longest preset even near the tail.
 for j=i+1,#map do
  local nextTime=map[j].time-c.arrival
  local nextBeat=beat+(nextTime-at)/length
  if nextBeat>6 and nextTime>c.finish-c.arrival then break end
  local w=c.clock1178 or {}
  local n=#w
  length=60/map[j].bpm
  w[n+1],w[n+2],w[n+3]=nextTime,nextBeat,length
  c.clock1178=w
  at,beat=nextTime,nextBeat
 end
end
local function seconds(c,beat)
 local w=c.clock1178
 if w then for j=#w-2,1,-3 do
  if beat>=w[j+1] then return w[j]+(beat-w[j+1])*w[j+2] end
 end end
 return beat*(c.pulse1178 or c.bar*.25)
end
local function pulses(c,elapsed)
 local w=c.clock1178
 if w then for j=#w-2,1,-3 do
  if elapsed>=w[j] then return w[j+1]+(elapsed-w[j])/w[j+2] end
 end end
 return elapsed/(c.pulse1178 or c.bar*.25)
end
function C.mixPoints(c,idx)
 local shape=shapes[idx]
 if not shape or not c or not c.role1175 then return end
 local delay,fade=shape[1],shape[2]
 if idx==1 then
  delay=c.replyBeats1177 or c.role1175[7]
  fade=c.fadeBeats1177 or c.role1175[8]
 end
 local start=seconds(c,delay)
 return start,seconds(c,delay+fade)-start
end
-- An artistic preference belongs to one interpretation of the identified
-- recording. It never grants an effect or overrules a handwritten mark.
C.personalities={'Auto','Melody','Low end','Space','Contrast'}
local function styleKey(b)return 'style1178/'..key(b)..'/'..b.director end
local function unpackStyle(id,data)
 if type(data)~='string' or #data~=#id+3 or data:sub(1,#id+1)~=id..'\n' or data:sub(-1)~='\n' then return end
 local n=tonumber(data:sub(-2,-2))
 if C.personalities[n] then return n end
end
function C.style(b,n)
 if not (b and C.personalities[n] and C.styles[b.director] and type(b.sha)=='string'
   and #b.sha>0 and #b.sha<=1024 and type(b.duration)=='number' and b.duration>0) then
  return false,'Choose a scored recording'
 end
 local cache=V.mod and V.mod.cache
 if not cache then return false,'Storage unavailable' end
 local id=styleKey(b)
 local name=path(id)
 local ok,raw,err=pcall(cache.read,cache,name)
 if not ok then return false,'Cannot read style' end
 if raw==nil then
  if cache.exists then
   local checked,exists=pcall(cache.exists,cache,name)
   if not checked or exists~=false then return false,'Cannot read style' end
  elseif err~=nil then return false,'Cannot read style' end
 elseif not unpackStyle(id,raw) then return false,'Check saved style' end
 local bytes=id..'\n'..n..'\n'
 local written,result=pcall(cache.write,cache,name,bytes)
 if not written or result==false or read(id)~=bytes then return false,'Style save failed' end
 C.revision=C.revision+1
 return true,'Saved '..C.personalities[n]
end
function C.compile(b,rows)
 local profile=C.styles[b.director]
 if not profile then return end
 local sid=styleKey(b)
 b.style1178=unpackStyle(sid,read(sid)) or 1
 Compose.scenes(b,profile[9])
 local id=mixKey(b)
 local raw=read(id)
 local mixes=raw and unpackMix(id,raw,b.duration)
 -- Read both lists in time order. A gentle return remembers the earlier
 -- large opening as well as the soft ones. Keep the old per-kind ordinal
 -- for reversing wings and for the user's mirror correction.
 local hard,soft=b.cues,b.gentle607
 local h,g,hCount,gCount,si=1,1,0,0,1
 local previous,older
 while true do
  while hard[h] and hard[h].phase~='drop' do h=h+1 end
  local c=hard[h]
  local statement
  if soft and soft[g] and (not c or soft[g].arrival<c.arrival) then
   c=soft[g];g=g+1;gCount=gCount+1;statement=gCount
  elseif c then
   h=h+1;hCount=hCount+1;statement=hCount
  else break end
  while b.sceneScores[si+1] and b.sceneScores[si+1].start<=c.arrival do si=si+1 end
  c.mix1177=mixes and mixes[mixTime(c)] or nil
  local gentle=c.gentle607
  if c.bold1175~=nil then gentle=not c.bold1175 end
  mapClock(c,b.import612)
  local power=gentle and 1 or c.aggressive607 and .55 or .69
  -- exchange608 is authored in eighths of the two-bar movement, unlike
  -- the onset offsets that use the listener's measured pulse.
  local cap=min(c.finish-c.arrival-.035,c.bar*.25*((c.exchange608 or 3)-.20))
  local mirror=(statement%2==0)~=(c.take1175=='mirror')
  local times={};c.rhythm1175=times
  c.role1175=profile;c.invert1175=mirror
  local room=pulses(c,c.finish-c.arrival)
  local sequence=Compose.arrival(c,profile[9],statement,gentle,b,si,rows,previous,older,room)
  local layout=c.ensemble1178
  for rank=0,3 do
   local part=mirror and rank>0 and 4-rank or rank
   local wait=(profile[3][part+1]*.80+sequence[7+part]+layout[10+part])*power
   if c.take1175=='hold' then wait=wait+(rank==0 and .65 or .95) end
   local travel=(rank==0 and profile[4] or profile[5])*power*sequence[6]
   local after=seconds(c,wait)
   local finish=seconds(c,wait+travel)
   if not gentle then finish=max(after+.34,finish) end
   local scale=min(1,max(.01,cap)/finish)
   times[rank*2+1]=after*scale;times[rank*2+2]=max(.01,finish*scale)
  end
  older,previous=previous,c
 end
end
-- Once per rank per frame, including all shared fan rays. Time is taken
-- exclusively from the verified source. No accumulating clocks on seeks.
local function position(c,i,dt)
 local a=c.rhythm1175
 local u=(dt-a[i])/(a[i+1]-a[i])
 if u<=0 then return 1 elseif u>=1 then return 0 end
 if c.take1175=='hold' then return 1-ease(u*u) end
 if c.bold1175 or (not c.gentle607 and c.bold1175==nil) then return (1-u)*(1-u) end
 return 1-ease(u)
end
function C.frame(q,c)
 if not c or not c.rhythm1175 or q.amount~=1 or not q.contour611 then return end
 local dt=q.t-c.arrival
 if dt>=0 then
  q[1]=position(c,1,dt);q[2]=position(c,3,dt);q[3]=position(c,5,dt);q[4]=position(c,7,dt)
 end
end
function C.open(q,r)
 return q[r+1]
end
function C.gather(c,rank,x)
 if not c.role1175 or x<=0 or x>=.92 then return x end
 local f=c.role1175
 local d=f[3][rank+1]-.45
 -- Accelerate the last approach, settle before the attack. A false
 -- arrival suspends the supporting ranks instead of firing a new effect.
 local r=c.sequence1177
 local k=f[6]+d*.24
 if r then k=k+r[3]*(.85+.35*r[7+rank])-.24*r[7+rank] end
 if c.bold1175 or (c.aggressive607 and c.bold1175==nil) then k=k+.17 end
 if c.take1175=='hold' then k=-.52 end
 return x+min(.89,max(-.89,k))*x*(.92-x)
end
function C.response(c,t)
 local p=c.role1175
 local dt=(t-c.arrival)/c.bar
 local pickup=ease((t-c.start)/max(.01,c.arrival-c.start))
 local tail=1-ease((t-c.finish+.42*c.bar)/(.42*c.bar))
 local beat=pulses(c,t-c.arrival)
 local reply=ease((beat-(c.replyBeats1177 or p[7]))/(c.fadeBeats1177 or p[8]))
 local open=ease(dt/.34)
 local bed=reply
 local mix=c.mix1177
 if mix and dt>0 then
  local a,b=shapes[floor(mix*.1)],shapes[mix%10]
  if a[2]>0 then reply=ease((beat-a[1])/a[2]) end
  if b[2]>0 then bed=ease((beat-b[1])/b[2]) end
 end
 return pickup*(1-reply)*tail,pickup*(1-open*.55-bed*.45)*tail
end
-- First destination in the existing frustum. Responding planes inherit
-- the same world-space commitment, including the mirrored callback.
C.leg=Compose and Compose.leg
function C.pose(c,r,u,v)
 local i=c.role1175[9]
 local sign=u<0 and -1 or 1
 local k=c.invert1175 and -1 or 1
 local pair=r<2 and 1 or -1
 if i==1 then u=sign*(r<2 and .65 or .84);v=v+.13*pair
 elseif i==2 then u=pair*k*(.46+.14*(r%2));v=v+(r%2==0 and .14 or -.12)
 elseif i==3 then u=u*(r==0 and .66 or 1);v=v+.18*(1-r/3)
 elseif i==4 then u=u*1.05;v=v-.19+.05*r
 elseif i==5 then v=v+.12*(r-1.5)*k
 elseif i==6 then u=pair*k*(.54+.045*r);v=v-.12*(r%2)
 else u=sign*(.42+.15*r);v=v+sign*.22*k end
 if c.ensemble1178 then u,v=Compose.ensemble(c,r,u,v) end
 return min(.91,max(-.91,u)),min(.5,max(-.34,v))
end
-- Intro and cadence are reserved. A short phrase loses its central
-- exchange. Each score keeps the same motif through replays and seeks.
-- Ending gestures for a long passage. Each shape makes a single,
-- continuous approach to the next section. The lead stays on its motif.
-- Distances are normalized to the same stage as Compose.sample.
local fills={
 headliner={.10,.05,.04},laser_architect={-.08,.12,-.03},
 cinematic={.02,.13,.07},bass_destroyer={.08,-.06,-.09},
 trance_dream={-.06,.05,.11},underground={.09,.02,0},chaos={-.11,-.08,.07}}
function C.phrase(q)
 local s=q.score
 if q.book.builds1177 and s and s.take1175~='hold' then
  for _,r in ipairs(q.book.builds1177)do
   if r.start>q.t then break end
   if q.t<r.finish then
    -- A hand-marked build does not infer a drop. Draw the support ranks
    -- inward and upwards, then hand them back before the next cue.
    local u=(q.t-r.start)/(r.finish-r.start)
    q.exchange1175=ease(3*u)*ease(6*(1-u))
    q[1],q[2],q[3]=.18*(1-u),-.14*u,.15*u*u
    return
   end
  end
 end
 if not s or not s.figure608 or s.action=='resolve' or s.action=='thin' or s.action=='hold' or
    s.take1175=='hold' or q.chapterPhase=='outro' or q.chapterPhase=='pre_finale' then return end
 local span=s.finish-s.start
 local bar=q.book.bar
 if span<bar*.85 then return end
 local force=s.drive606 or .5
 local air=s.air606 or .5
 local head=min((.72-.32*force)*bar,span*.32)
 local tail=min((.54+.45*air)*bar,span*.36)
 local dt=q.t-s.start
 local body=ease(dt/head)*ease((span-dt)/tail)
 if body<=0 then return end
 local u=ease((dt-head)/(span-head-tail))
 -- Preserve the ending through an extended phrase. A melodic reply
 -- can cross the plane earlier on a returning theme without an extra cue.
 if s.reply606==-1 then u=u*(1.55-.55*u) end
 local sign=(s.root~=s.index or s.action=='reprise') and -1 or 1
 if s.take1175=='mirror' then sign=-sign end
 local path=s.staging1177
 if not path then return end
 local x,z,y=Compose.sample(path,u)
 -- Finish the long movement before advancing to the next scene. A
 -- pickup sweeps inward, while a retreat clears the foreground. Avoid
 -- filling short/uncertain sections or an authored turnaround.
 local nextScene=q.book.sceneScores[s.index+1]
 if nextScene and span>=2.5*bar and dt>span-tail-bar and
    not s.fold604 and not s.take1175 and not nextScene.take1175 and
    not(q.book.import612 and not q.book.import612.verified) then
  local contrast=nextScene.energy-s.energy
  local v=fills[q.book.director]
  if v and abs(contrast)>.085 then
   local h=ease((dt-span+tail+bar)/bar)*min(1,.43+2*abs(contrast))
   if contrast>0 then
    x=x*(1-.38*h)-v[1]*h;z=z+v[2]*h;y=y+v[3]*h
   else
    x=x+v[1]*h;z=z+abs(v[2])*h;y=y-abs(v[3])*h
   end
  end
 end
 if q.book.import612 and not q.book.import612.verified then body=body*.69 end
 q.exchange1175=body*sign;q[1]=x*(.7+.5*force);q[2]=z;q[3]=y*(.72+.5*air)
end
function C.pass(q,rank,x,z,y)
 local w=q.exchange1175
 if rank==0 then return x,z,y end
 if rank==2 then w=-w elseif rank==3 then w=.48*w end
 return x+w*q[1],z+w*q[2],max(.17,min(1.3,y+w*q[3]))
end
-- The rehearsal display shares the opening clock and the same family
-- weights as Stage608. Values are motion/response guides before safety,
-- world occlusion, real motor speed, fades and authored overrides.
local families={headliner={2,5},laser_architect={4,2},cinematic={3,5},
 bass_destroyer={2,4},trance_dream={3,2},underground={4,5},chaos={5,2}}
C.families1178=families
function C.preview(b,t,c,r,mode,scene)
 if c and c.rhythm1175 and t>=c.start and t<c.finish then
  local dt=t-c.arrival
  if mode==1 then
   if dt<0 then return 1-ease((t-c.start)/(c.arrival-c.start))*.94 end
   return 1-position(c,2*r+1,dt)*.94
  end
  local pair=families[b.director]
  local first,second=pair[1],pair[2]
  if first~=3 and c.invert1175 then first,second=second,first end
  if mode~=first and mode~=second then return .12 end
  local x,y=C.response(c,t)
  return 1-(mode==first and x or y)
 end
 if scene and t>=scene.start and t<scene.finish then
  local u=(t-scene.start)/(scene.finish-scene.start)
  return (mode==1 and (.78-.13*r) or .34)*scene.energy*(.45+2.2*u*(1-u))
 end
 return .08
end
return C
