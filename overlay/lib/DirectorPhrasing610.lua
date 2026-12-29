-- An accompaniment in the committed formation's local plane. Rank zero
-- remains the original lead, even on frames where no solo is sounding.
-- Each row holds the first and second control marks (across, depth,
-- elevation) for ranks 1, 2 and 3. Units are hundredths of stage radius
-- and Director height. The rest of the motion still comes from the score.
local M={}
local abs,min,max,sqrt=math.abs,math.min,math.max,math.sqrt
local marks={
 headliner={
  -- Outer sails open before the centre standard climbs through them.
  {name='banner rise', 22,-6,13, 7,12,4,  -22,-6,13,-7,12,4,  0,-16,-4, 0,17,23},
  -- Back pair climbs in tiers, passing the first wing on the way out.
  {name='terrace relay', 18,14,14, 21,-3,-6, -11,-7,-3,-23,14,18,  3,-15,9, 5,22,12}},
 laser_architect={
  -- Two diagonal rails pass a horizontal crossbar on different levels.
  {name='cantilever', 20,-10,16,-12,-13,15, -20,10,-12,12,13,-11, 0,-18,2,0,20,-2},
  -- Twist opposite corners around the unmoved leading edge.
  {name='hinged prism', -17,14,5,-9,-16,-9, 15,-16,7,12,17,16, 18,4,-12,-18,6,12}},
 cinematic={
  -- Hold the horizon; open near wings below a distant high centre.
  {name='receding horizon', 4,-14,-4,22,-8,-8, -4,-14,-4,-22,-8,-8, 0,15,16,0,24,8},
  -- Foreground clears diagonally before the far bank rises behind it.
  {name='backlight reveal', -19,-15,-8,-13,3,0, -10,2,9,18,10,19, 12,-6,-3,0,22,21}},
 bass_destroyer={
  -- Two compressed shelves give way to one broad upward recoil.
  {name='piston rake',  5,-24,-17,19,8,11, -5,-24,-17,-19,8,11, 0,9,8,0,-22,-14},
  -- A lateral cut travels from the first shoulder to a counter-sweep.
  {name='shoulder cut', -24,-4,-10,6,20,8, 15,15,5,23,-9,-15, 0,9,5,-18,-8,-12}},
 trance_dream={
  -- Progress in depth with each adjacent crest taking the last one's place.
  {name='crest passage', 17,-16,18,-4,14,5, -11,-9,6,19,7,19, -8,19,-6,-18,-5,10},
  -- Two upper strands weave above a lower moving seam.
  {name='silk braid', -15,-15,16,18,-1,9, 15,15,8,-18,1,18, 6,15,-9,-6,-15,-6}},
 underground={
  -- Leave one accompaniment row entirely in its original pose.
  {name='single aperture', 0,0,0,0,0,0, -16,0,1,-12,13,1, 5,12,-4,15,-2,-4},
  {name='late parallel', 12,-5,-3,11,10,-3, 0,0,0,0,0,0, -4,-10,5,12,-8,3}},
 chaos={
  -- The leading diagonal splits into two replies on opposite levels.
  {name='forked diagonal', 22,6,17,-7,-15,9, 2,12,-8,-18,14,15, -16,4,8,16,12,-12},
  -- Pass a missing corner across the shape without reseeding the rig.
  {name='displaced corner', -11,4,-8,16,13,13, 18,-18,14,4,-6,0, 0,0,0,-25,-6,11}}
}
-- The controls are baked against immutable scene evidence. Per-head calls
-- only evaluate one existing stroke with three marks rather than two.
local V=...
local library,Intent
local function choose(s,r,prior)
 local delta=prior and s.energy-prior.energy or 0
 if s.energy<.45 then return 1 end
 if s.action=='open' then return 7 end
 if r.press606>=.61 and r.press606>=r.air606 then return 5 end
 if r.air606>=.59 or r.air606>r.drive606+.09 then return 2 end
 if s.novelty>=.29 then return 9 end
 if s.energy>=.79 and not (s.reserveFor and s.reserveFor>=s.finish) then return 8 end
 if r.drive606>=.83 and r.drive606>r.air606+.22 then return 3 end
 if delta<-.048 or r.reply606<0 then return 4 end
 if s.gesture=='exchange' or delta>.05 then return 6 end
 return 10
end
function M.attach(book,plan)
 if not marks[book.director] or not book.sha or book.sha~=plan.identity or not V then return end
 if not library then library=V.require('DirectorGesturePalette616') end
 local options=library[book.director]
 local last,prev
 for i,r in ipairs(book.sceneScores)do
  local s=plan.scenes[i]
  -- This style frequently asks for still accompaniment on an active
  -- lead. Its sparse variants leave one or two supporting ranks parked.
  local spare=s and s.gesture=='still' and book.director=='underground'
  if r.drive606 and r.cos608 and s and not r.fold604 and s.energy>=.24 and
     s.gesture~='reserve' and (s.gesture~='still' or spare) then
   local parent=s.action=='reprise' and s.recursFrom and book.sceneScores[s.recursFrom]
   local fig=parent and parent.gesture616
   if not fig and spare then
    -- Reprises keep their parent. Otherwise use only a low rail,
    -- narrow high pair or offset lanes for the sparse accompaniment.
    fig=options[r.air606>r.drive606 and 2 or r.reply606<0 and 1 or 10]
   elseif not fig then
    local k=choose(s,r,plan.scenes[i-1])
    -- Counter a repeated order with an answering part. Preserve a scored
    -- reprise instead: its caller and reply will exchange marks below.
    if options[k]==last then
     local alternate=(r.reply606<0 and 4 or 6)
     if options[alternate]==last or options[alternate]==prev then
      alternate=r.air606>r.drive606 and 2 or 10
      if options[alternate]==last then alternate=4 end
     end
     k=alternate
    end
    fig=options[k]
   end
   r.gesture616=fig
   prev,last=last,fig
  end
 end
 if not Intent then Intent=V.require('DirectorLaserIntent617') end
 if Intent and Intent.attach then Intent.attach(book,plan,options) end
end

local function unit(v)
 if type(v)=='number' and v>0 and v<=1 then return v end
 return 0
end
local function trim(list,lo,hi,t)
 if list then
  for i=1,#list do
   local v=list[i]
   if v.start>=hi then break end
   if v.start>t then hi=v.start;break end
   if v.finish>t then return t,t end
   if v.finish>lo then lo=v.finish end
  end
 end
 return lo,hi
end
-- Called on a fresh, already authorized Story frame. All time is the
-- qualified recording clock. No transport state survives a call.
-- A phrase exchange is a relay. The outside pair can move together
-- around a slower centre, trade corners, or pass across three ranks.
local relay611={
 headliner={.84,-.90,.84},laser_architect={.96,-.84,-.37},
 cinematic={-.93,-.24,.85},bass_destroyer={1,-.60,-.86},
 trance_dream={.91,.12,-.91},underground={-.64,0,.69},chaos={-.81,.93,-.32}}
function M.prepare(q,f)
 local s,b,ch=q.score,q.book,q.chapter
 if not q.phrasing606 or q.gentle607 or q.cue or q.followCue or q.withdrawal
    or not ch or not ch.row or not q.motionScore.cos608 or not s.drive606
    or s.fold604 or q.motionScore.fold604 or q.amount<=0 then return end
 local style=marks[b.director]
 if not style then return end
 local t=q.t
 local lo=max(s.start,ch.row.start)
 local hi=min(s.finish,ch.row.finish)
 if ch.nextDrop then hi=min(hi,ch.nextDrop.start-b.bar*1.5) end
 if hi-lo<2.6 then return end
 -- Rejoin the existing path before an accent, breakdown or soft lift.
 lo,hi=trim(b.cues,lo,hi,t)
 lo,hi=trim(b.breaks,lo,hi,t)
 lo,hi=trim(b.gentle607,lo,hi,t)
 local span=hi-lo
 if span<2.6 or t<=lo or t>=hi then return end
 local u=(t-lo)/span
 local bell=4*u*(1-u)
 local hand=max(0,min(1,(u-.23)/.54))
 hand=hand*hand*(3-2*hand)
 -- Choose from recorded evidence once per passage. A reprise inverts
 -- the handoff; no live transient can recast the performers or the path.
 local reply=s.reply606<0
 local wide=s.air606+.16*s.press606>s.drive606
 local figure=style[(wide~=reply) and 2 or 1]
 local gain=1
 if span>=3.5 and s.intent617 and q.amount==1 and not q.motionScore.fold604 and Intent then
  hand,gain=Intent.phrase(q,s,hand)
  -- The already trimmed stroke owns both ends, including soft arrivals.
  local edge=min(1,(t-lo)/1.1,(hi-t)/1.1)
  q.window618=edge*edge*(3-2*edge)
 end
 if s.action=='reprise' then hand=1-hand end
 local weight=gain*.01*bell*bell*q.travel606*min(1,span/5.4)*(.64+.22*s.drive606+.14*s.press606)
 -- The optional live read can lean the phrase toward its call (bass)
 -- or response (upper voice). Bounded, additive influence on amplitude
 -- only. A hard cut between extreme signals cannot reverse either mark.
 local trust=unit(f.liveConfidence12)
 local tilt=0
 if trust>0 and type(f.liveBalance12)=='number' and abs(f.liveBalance12)<=1 then
  tilt=.038*f.liveBalance12
 elseif trust>0 then
  tilt=.038*trust*(.74*(unit(f.liveBass12)-unit(f.liveLead12))
                         +.26*(unit(f.liveDrums12)-unit(f.liveAir12)))
 end
 q.stroke610=figure
 -- Very short links and holds retain the established two-mark movement.
 if span>=3.5 then q.gesture616=(not q.intent617 and s.original617) or s.gesture616 end
 q.call610=weight*(1-hand)*(1+tilt)
 q.reply610=weight*hand*(1-tilt)
 -- Offset the blend inside its existing endpoints. The displacement
 -- vanishes at the original marks. Short phrases have less separation.
 -- No time or strength adjustment to the soloist, and no new clock.
 if q.amount==1 and hand>0 and hand<1 then
  local spacing=(.46+.18*unit(s.press606)+.12*unit(s.air606))*min(1,span/5.4)
  local k=weight*hand*(1-hand)*spacing
  if s.action=='reprise' then k=-k end
  if q.intent617 then
   k=k*s.relay617
   q.relay611=Intent.relay(b.director)
  else
   q.relay611=relay611[b.director]
  end
  q.take611=k*(1+tilt)
  q.give611=k*(1-tilt)
 end
end
-- Upstream of the existing reach limits, floor membership, smoothing,
-- physical motor and world clip. No new ownership or optical decisions.
function M.target(q,rank,sx,sy,sz,ground,x,y,z,rx,rz,regional)
 local r=q.stroke610
 if not r or rank==0 then return x,y,z end
 local i=6*rank
 local a,b=q.call610,q.reply610
 if q.relay611 then
  local v=q.relay611[rank]
  a,b=a-q.take611*v,b+q.give611*v
 end
 local across,depth,height
 local p=q.gesture616
 if p and a+b>0 then
  -- Positive Bernstein weights sum to the original stroke amplitude,
  -- including the rank relay and bounded live lean. Reversing the two
  -- outer weights traverses the same curve in the opposite direction.
  local h=a*b/(a+b)
  local j=9*rank
  a,b=a-h,b-h
  local k=h+h
  across=a*p[j-8]+k*p[j-5]+b*p[j-2]
  depth=a*p[j-7]+k*p[j-4]+b*p[j-1]
  height=a*p[j-6]+k*p[j-3]+b*p[j]
 else
  across=a*r[i-5]+b*r[i-2]
  depth=a*r[i-4]+b*r[i-1]
  height=a*r[i-3]+b*r[i]
 end
 local m=q.motionScore
 local dx=(across*m.cos608-depth*m.sin608)*rx
 local dz=(across*m.sin608+depth*m.cos608)*rz
 local dist2=(x-sx)^2+(z-sz)^2
 if dist2<=144 or y>sy-12 or y<ground+.5 then return x,y,z end
 -- Never steer a legal aim into the central exclusion zone. The L1
 -- displacement is a conservative upper bound, even at map boundaries.
 local maxShift=1.05*(abs(dx)+abs(dz))
 if dist2<(12+maxShift)^2 then
  local margin=(sqrt(dist2)-12)/maxShift
  dx,dz=dx*margin,dz*margin
 end
 local X,Z=x+dx,z+dz
 if not regional then
  X=min(q.stage.maxX,max(8,X))
  Z=min(q.stage.maxZ,max(8,Z))
 end
 return X,min(sy-12,max(ground+.5,y+height*q.book.cfg.high)),Z
end
return M
