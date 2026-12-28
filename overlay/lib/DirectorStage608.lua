-- Pass1160. A single source-timed decision per existing production frame.
-- Gains only shape already-admitted responses. No emitters or flash authority.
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
 local a=1-.16*w
 return a*x+amount*c,a*z+amount*s,min(1.30,max(.19,y+style[5]*reply-.053*w))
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
 local x,y,intent,source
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
  local bar=c.bar
  local dt=t-c.arrival
  local pickup=ease((t-c.start)/max(.01,c.arrival-c.start))
  local tail=1-ease((t-c.finish+.42*bar)/(.42*bar))
  local response=ease((dt/bar-style[6])/.45)
  local open=ease(dt/(.34*bar))
  x=pickup*(1-response)*tail
  y=pickup*(1-open*.55-response*.45)*tail
  intent=c.delivery608;source=c.id
 elseif book.breaks then
  for i=1,#book.breaks do
   local w=book.breaks[i]
   if t<w.start then break end
   if t<w.finish then
    x=ease((t-w.start)/max(.01,w.arrival-w.start))*(1-ease((t-w.arrival)/max(.01,w.finish-w.arrival)))
    y=x*.28;intent=w.delivery608;source=w.arrival;break
   end
  end
 end
 if not x then
  local e,_,_,_,space,reply=solo.at(book,t,focal)
  if e and space and space>0 then
   x=space-.5*abs(reply);y=.42*space
   intent=e.kind;source=e.id
  elseif get('raveSupportDialogue537')=='on' and not f.sentence498 and not f.phrase494 then
   local u=f.progress
   if f.scene.recursFrom then a,b=b,a end
   x=.55*ease(u/.32)*(1-ease((u-.37)/.25))
   y=.45*ease((u-.39)/.28)*(1-ease((u-.70)/.30))
   intent='exchange';source=r.index
  else return end
 end
 if not x or x+y<.0001 then return end
 if not craft.admitted(s,a,get) then a=nil end
 if not craft.admitted(s,b,get) then b=nil end
 if not a and not b then return end
 -- A cloud light setting may be independent for the second bank.
 if a=='cloud' and get('cloudBank2Enabled')~='off' then
  local v=get('cloudBank2Light')
  if v and v~='director' and v~='authored' then a=nil end
 end
 f.replyBus608=a;f.bedBus608=b
 f.replyGain608=1-level*style[3]*min(1,max(0,x))
 f.bedGain608=1-level*.13*min(1,max(0,y))
 f.intent608=intent;f.event608=source
end
return M
