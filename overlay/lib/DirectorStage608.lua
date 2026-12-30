-- Pass1160. A single source-timed decision per existing production frame.
-- Gains only shape already-admitted responses. No emitters or flash authority.
local V=...
local Concert=V and V.require and V.require('DirectorConcert1175')
local Venue=V and V.require and V.require('DirectorVenue1177')
local M={}
local min,max,abs=math.min,math.max,math.abs
local function ease(x)
 if x<=0 then return 0 elseif x>=1 then return 1 end
 return x*x*(3-2*x)
end
-- reply, framing family, amount of space for a lead, answering bank, tilt, lag
local styles={
 headliner={'floor','environment',.16,2,.11,.14},
 laser_architect={'gobo','floor',.19,3,.16,.10},
 cinematic={'cloud','environment',.17,1,.09,.29},
 bass_destroyer={'floor','gobo',.21,2,-.13,.06},
 trance_dream={'cloud','floor',.14,3,.13,.25},
 underground={'gobo','environment',.22,1,-.08,.21},
 chaos={'environment','floor',.18,3,-.16,.11}}
M.styles=styles
function M.support(q,rank,x,z,y)
 local style=styles[q.book.director]
 local w=q.clear608
 local side=rank%2==0 and -1 or 1
 local reply=rank==style[4] and q.reply608 or 0
 local amount=side*(style[3]*w+.13*reply)
 -- Separate in the phrase's fixed local plane. Keep the world radius bounded.
 local c=q.motionScore.cos608
 local s=q.motionScore.sin608
 if not c then return x,z,y end
 -- Pull the outer two planes apart along the phrase axis. Preserve the
 -- existing side when it is already clear. The third voice sits farther
 -- back, leaving a distinct corridor for the solo through the reply.
 local radial=x*c+z*s
 local gap=style[3]*(rank==3 and 1.38 or 1)
 local pan=(radial*side>=0 and side or -side)
 -- Smoothly choose an edge near a crossing, never flip a moving beam.
 local lean=radial/min(.24,gap)
 if abs(lean)<1 then
  local u=.5+.5*lean
  pan=2*u*u*(3-2*u)-1
 end
 local depth=(rank==3 and .16 or rank==1 and -.10 or -.04)*w
 local a=1-.16*w
 local drift=.56*amount+.44*gap*pan*w
 return a*x+drift*c-depth*s,a*z+drift*s+depth*c,min(1.30,max(.19,y+style[5]*reply-.053*w+.28*depth))
end
function M.assign(book,r,s,f,get,level,craft,dynamics,solo)
 local style=styles[book.director]
 if not style or not f.craft489 or f.supportApplied537 or f.recallApplied555 or
    f.creativeApplied530 or f.blocked or f.scene.reserveFor or s.directorSparseSolo617 or
    s.directorMelodicCue528 or s.directorPublishedCueOwns485 or s.djTransition or
    s.transitionChoreography or s.battleShowSuppressLasers or s.authoredOwnsBrightness or
    (s.executionSafetyPriority or 0)>=100 or s.manualBridgeTransition504 or s.manualBridgeDark504 then return end
 local t=f.time
 local focal=get('raveFocalSpectacles')~='off'
 local c=focal and dynamics.at(book,t)
 local a,b=style[1],style[2]
 local x,y,intent,source,start
 if not c and focal then
  for i=1,#book.cues do
   local k=book.cues[i]
   if k.start>t then break end
   if t<k.finish then
    if k.phase~='drop' then return end
    c=k;break
   end
  end
 end
 if c then
  -- Release one family, leave the other as a steady horizon, then reply.
  -- No late triggers. A seek samples the same bounded value immediately.
  if c.role1175 and Concert then
   if c.invert1175 and a~='cloud' then a,b=b,a end
   x,y=Concert.response(c,t)
  else
   local bar=c.bar
   local dt=t-c.arrival
   local pickup=ease((t-c.start)/max(.01,c.arrival-c.start))
   local tail=1-ease((t-c.finish+.42*bar)/(.42*bar))
   local delay,fade=style[6],.45
   local response=ease((dt/bar-delay)/fade)
   local open=ease(dt/(.34*bar))
   x=pickup*(1-response)*tail
   y=pickup*(1-open*.55-response*.45)*tail
  end
  intent=c.delivery608;source=c.id;start=c.start
 elseif book.breaks then
  for i=1,#book.breaks do
   local w=book.breaks[i]
   if t<w.start then break end
   if t<w.finish then
    -- Fade the framing bank after the lead pulls back, then let the
    -- scenery settle first. Neither envelope crosses the musical window.
    local before=(t-w.start)/max(.01,w.arrival-w.start)
    local after=(t-w.arrival)/max(.01,w.finish-w.arrival)
    local lag=style[6]
    x=ease(before)*(1-ease(after))
    y=.28*ease((before-lag)/(1-lag))*(1-ease(after/(1-lag)))
    intent=w.delivery608;source=w.arrival;start=w.start;break
   end
  end
 end
 if not x then
  local e,_,_,_,space,reply=solo.at(book,t,focal)
  if e and space and space>0 then
   x=space-.5*abs(reply)
   local lag=style[6]*book.bar
   y=.42*space*ease((t-e.start)/lag)*ease((e.finish-t)/lag)
   intent=e.kind;source=e.id;start=e.start
  elseif get('raveSupportDialogue537')=='on' and not f.sentence498 and not f.phrase494 then
   local u=f.progress
   if f.scene.recursFrom then a,b=b,a end
   x=.55*ease(u/.32)*(1-ease((u-.37)/.25))
   local answer=.33+.44*style[6]
   y=.45*ease((u-answer)/(.70-answer))*(1-ease((u-.70)/.30))
   intent='exchange';source=r.index;start=r.start
  else return end
 end
 if not x or x+y<.0001 then return end
 if Venue then
  a,b=Venue.assign(book,c,s,f,get,craft,a,b,source,start,intent=='exchange')
 else
  if not craft.admitted(s,a,get) then a=nil end
  if not craft.admitted(s,b,get) then b=nil end
 end
 if not a and not b then return end
 f.replyBus608=a;f.bedBus608=b
 f.replyGain608=1-level*style[3]*min(1,max(0,x))
 local depth=f.roleReason1177=='obstructed' and .185 or f.roleReason1177=='narrow' and .165 or .13
 f.bedGain608=1-level*depth*min(1,max(0,y))
 f.intent608=intent;f.event608=source
end
return M
