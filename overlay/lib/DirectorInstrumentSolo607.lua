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
function M.at(book,t,focal)
 if type(book)~='table' or type(t)~='number' or t~=t or t<0 then return end
 if not book.import612 and not atlas then atlas=V.require('DirectorSoloAtlas607').tracks end
 local r=book.import612 and book.import612.solos or atlas[book.path]
 if not r or r.sha256~=book.sha or type(book.duration)~='number' or type(book.bar)~='number' or
    not(abs(book.duration-r.duration)<.06 and abs(book.bar-240/r.bpm)<.01 and t<r.duration) then return end
 for i=1,#r.events do
  local e=r.events[i]
  if t<e.start then return end
  if t<e.finish then
   local dt=t-e.start
   local breath=book.bar*.25
   local gap=min(dt,e.finish-t)
   if book.breaks then gap=clearance(book.breaks,t,gap,false) end
   if focal and book.cues then gap=clearance(book.cues,t,gap,true) end
   local weight=ease(gap/min(.85,1.35*breath))
   if weight==0 and dt>0 then return end
   local s=e.shape
   local u=dt*10
   local p=sample(s,u)
   local lag=sample(s,u-10*breath)
   local drift=sample(s,u-20*breath)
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
   return e,x,y,weight,clearance,response*clearance
  end
 end
end
return M
