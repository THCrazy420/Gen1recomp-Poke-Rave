-- Pass1159. Recording-time lead intent only. No new owner, fixture, gate or gain.
local V=...
local M={}
local atlas
local floor,min,max,abs=math.floor,math.min,math.max,math.abs
local function ease(u)
 u=min(1,max(0,u))
 return u*u*(3-2*u)
end
local function sample(s,u)
 local i=floor(u)
 local a=string.byte(s,min(#s,max(1,i+1)))
 local b=string.byte(s,min(#s,max(1,i+2)))
 return (a+(b-a)*ease(u-i)-79)/30
end
-- Crossfade to the previous aim before a protected interval. Story556
-- retains final authority on denied frames, follow-through and manual inputs.
local function clearance(list,t,d,after)
 for i=1,#list do
  local c=list[i]
  local stop=after and c.followFinish or c.finish
  if t<c.start then d=min(d,c.start-t)
  elseif t>=stop then d=min(d,t-stop)
  else return 0 end
 end
 return d
end
-- Each director has two answers to a held line and two to a run. The
-- contour travels through three written offsets in the established lead
-- plane. Select once for the entire line, never at a beat boundary.
local takes={
 headliner={{'high banner',-8,0,0,10,9,5},{'torch lift',1,-4,6,8,-4,10},{'centre parade',-9,-3,6,5,8,0},{'encore turn',7,4,2,9,-10,1}},
 laser_architect={{'open elbow',-6,6,8,6,8,-5},{'sliding plane',8,-6,0,1,-7,8},{'box diagonal',-6,-6,-5,7,9,8},{'mirror joint',8,8,-8,0,7,-5}},
 cinematic={{'moonrise',-2,-6,0,8,4,11},{'long dissolve',-7,8,0,6,8,-2},{'valley pan',-9,6,-2,-4,8,2},{'backlight arc',6,-1,-3,9,-8,4}},
 bass_destroyer={{'low skid',-8,-3,-4,-8,8,-4},{'slow piston',0,-9,5,4,0,-7},{'kick hook',-7,3,7,-7,4,4},{'floor cut',7,-6,-8,-5,-3,6}},
 trance_dream={{'open petal',-6,3,5,10,7,5},{'rising silk',7,-4,-6,3,2,10},{'dual current',-8,6,-2,-3,8,7},{'return tide',9,1,-2,9,-7,-2}},
 underground={{'low pocket',-3,-3,0,-5,5,-2},{'upper slot',4,3,0,5,-3,1},{'one side',-4,4,-5,-2,2,-3},{'late switch',5,-4,4,-2,-5,3}},
 chaos={{'tilt relay',7,-6,-7,3,-2,9},{'off axis',-8,2,6,7,4,-6},{'reverse cut',-8,8,9,-5,-3,-6},{'fracture line',7,4,-7,-7,-6,8}}}
local function counterline(d,e,index,u,x,y,trust)
 local lane=takes[d]
 if not lane or trust<.07 then return x,y end
 local reg=e.register or 2
 local id=(e.kind=='sustain' and 0 or 2)+1+(index+reg+floor((e.finish-e.start)*.5))%2
 local v=lane[id]
 local j=u<.5 and 2 or 4
 local w=ease(2*u-(j==4 and 1 or 0))
 local pan=v[j]+(v[j+2]-v[j])*w
 local rise=v[j+1]+(v[j+3]-v[j+1])*w
 -- A bounded blend leaves the soloist's original gesture audible in motion.
 local m=trust*.42
 return x+m*(.015*pan-x),y+m*(.013*rise-y),v[1]
end

-- Read the previous one and two pulses in source time. Integrate back
-- across tempo changes. No scans of other tracks or allocation per sample.
local function delays(book,t)
 local a=book.import612
 local map=a and a.verified and a.map
 if not (map and map[1] and map[1].bpm and map[1].bpm>0) then return book.bar*.25,book.bar*.5 end
 local i,hi=1,#map
 while i<hi do
  local j=floor((i+hi+1)*.5)
  if map[j].time<=t then i=j else hi=j-1 end
 end
 local cursor,left,one=t,2
 while true do
  local span=60/map[i].bpm
  local room=i==1 and math.huge or (cursor-map[i].time)/span
  if not one and room>=left-1 then one=t-cursor+(left-1)*span end
  if room>=left then return one,t-cursor+left*span end
  cursor,left,i=map[i].time,left-room,i-1
 end
end
function M.at(book,t,focal)
 if type(book)~='table' or type(t)~='number' or t~=t or t<0 then return end
 if not book.import612 and not atlas then atlas=V.require('DirectorSoloAtlas607').tracks end
 local r=book.import612 and book.import612.solos or (atlas and atlas[book.path])
 local marked=book.lines1175
 if marked then
  for i=1,#marked do local v=marked[i]
   if t>=v.start and t<v.finish then
    if not v.marked and r then
     for j=1,#r.events do local prev=r.events[j]
      if t>=prev.start and t<prev.finish then marked=nil;break end
     end
    end
    if marked then r=book.supplement1175 end
    break
   end
  end
 end
 if not r or r.sha256~=book.sha or type(book.duration)~='number' or type(book.bar)~='number' or
    not(abs(book.duration-r.duration)<.06 and abs(book.bar-240/r.bpm)<.01 and t<r.duration) then return end
 for i=1,#r.events do
  local e=r.events[i]
  if t<e.start then return end
  if t<e.finish then
   local dt=t-e.start
   local breath,two=delays(book,t)
   local gap=min(dt,e.finish-t)
   if book.breaks then gap=clearance(book.breaks,t,gap,false) end
   if focal and book.cues then gap=clearance(book.cues,t,gap,true) end
   local weight=ease(gap/min(.85,1.35*breath))
   if weight==0 and dt>0 then return end
   local s=e.shape
   local u=dt*10
   local p=sample(s,u)
   local lag=sample(s,u-10*breath)
   local drift=sample(s,u-10*two)
   local long=.33*p+.42*lag+.25*drift
   local arc=ease(dt/(e.finish-e.start))
   local arch=4*arc*(1-arc)
   local turn=2*arc-1
   local d=book.director
   local x,y
   if d=='headliner' then
    -- One pass across the entire stage, crest with the soloist.
    x=.134*turn+.079*p; y=.091*arch+.070*long
   elseif d=='laser_architect' then
    -- Crossing: oppose the delayed line, then answer on the perpendicular.
    x=.148*p-.052*lag; y=.046+.066*lag-.024*drift
   elseif d=='cinematic' then
    -- Follow the previous breath, opening vertically over the phrase.
    x=-.081*long; y=.110*arch+.046*drift
   elseif d=='bass_destroyer' then
    -- Sweep the floor and recoil on falling notes without a flash.
    x=-.112*p+.052*turn; y=-.056*arch+.058*(p-lag)
   elseif d=='trance_dream' then
    -- Smooth two-beat ribbon, late vertical answer.
    x=.112*long-.070*turn; y=.082*arch+.064*drift
   elseif d=='underground' then
    -- Hold the centre on a sustained tone. Catch a change at the edge.
    x=.074*(p-long); y=.030*long-.024*arch
   elseif d=='chaos' then
    -- One deterministic inversion at the phrase midpoint.
    x=.139*p*turn-.060*lag; y=.065*arch+.060*(lag-drift)
   else return end
   -- A measured contour can be an instrumental line or a vocal. Lower
   -- confidence keeps the original movement without taking more space.
   local trust=ease(((e.score or 0)-.53)/.14)
   local clearance=weight*trust
   local height=((e.register or 2)-2)*.025
   local response
   if e.kind=='sustain' then
    -- A single lift after the crest. The delayed bank must never race
    -- a held note back and forth.
    response=ease((arc-.28)/.52)*arch
    y=y+trust*(height+.034*arch)
   else
    -- Answer a moving contour only as it settles. Lag and drift already
    -- use the recorded pulse. Silence itself never acquires a new attack.
    local rest=1-ease(abs(p-lag)/.37)
    response=rest*(lag-drift)*.5
    y=y+trust*height
   end
   -- Ease the last .015 of vertical travel, keeping a moving crest
   -- inside the original solo envelope even for a high sustain.
   if y>.175 then y=.190-.000225/(y-.160)
   elseif y<-.175 then y=-.190+.000225/(-y-.160) end
   -- A long solo has a single question, handoff and cadence. The
   -- accompaniment yields through its body and answers in the breath.
   local passing=ease((arc-.49)/.22)*(1-ease((arc-.78)/.22))
   local side=(i+(e.register or 2))%2==0 and 1 or -1
   if e.kind=='run' then
    response=.65*response+.35*side*passing*(1-ease(abs(p-lag)/.37))
   else response=response*(1-.34*passing)+.28*passing end
   clearance=min(1,clearance*(1+.23*arch))
   local name
   x,y,name=counterline(d,e,i,arc,x,y,trust)
   return e,x,y,weight,clearance,response*clearance,name
  end
 end
end
return M
