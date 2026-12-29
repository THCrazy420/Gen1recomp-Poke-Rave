-- Pass1160. Ordinary automatic four-bank gestures. Compilation is upstream
-- of the existing bank offsets, floor rules, world bounds and fixture motor.
-- No cue timing, activation, shutter, luminance, view or transport authority.
local V=...
local M={}
local cos,sin=math.cos,math.sin
-- A row is start, control, finish in hundredths of local X, depth, height.
-- The two moving couples share a reflection unless an explicit partner is
-- written. Compile quadratic Beziers once. No tables or trig per fixture.
local function path(name,left,rear,right,other)
 local p={name=name}
 for rank=0,3 do
  local row=rank==0 and left or rank==1 and (right or left) or rank==2 and rear or other or rear
  for d=1,3 do
   local k=rank*9+3*d
   local flip=d==1 and ((rank==1 and not right) or (rank==3 and not other))
   local scale=flip and -.01 or .01
   local a,b,c=row[d],row[d+3],row[d+6]
   p[k-2]=a*scale
   p[k-1]=2*(b-a)*scale
   p[k]=(a-2*b+c)*scale
  end
 end
 return p
end
-- Columns have musical functions: signature, space, dialogue, reveal, peak.
-- No path converges the whole stage. Shared points belong to the drop cue.
local library={
 headliner={
  path('stadium fan',{-42,49,54,-73,36,63,-93,18,69},{-20,32,64,-31,59,72,-40,74,84}),
  path('horizon sweep',{-78,-32,47,-75,12,46,-68,53,56},{-30,-28,52,-36,32,55,-25,72,58}),
  path('stepped terraces',{-33,-44,40,-66,-34,59,-84,-16,76},{-54,48,64,-43,66,56,-25,76,49}),
  path('festival wings',{-23,-43,47,-86,-36,52,-89,26,87},{-18,41,51,-63,12,81,-51,61,73}),
  path('tiered crown',{-54,-52,49,-74,18,75,-81,42,91},{-24,68,59,-38,44,92,-24,22,70})},
 laser_architect={
  path('nested gates',{-24,-60,65,-67,-18,70,-76,16,76},{-64,49,44,-42,60,55,-24,74,66}),
  path('depth tunnel',{-78,-38,48,-70,-16,49,-54,20,56},{-32,29,70,-25,63,72,-15,83,81}),
  path('interlock',{-73,-38,36,-36,-43,79,36,-37,85},{-32,46,86,-68,53,72,-70,30,37},
   {73,-16,77,44,-10,50,-36,-15,38}),
  path('hollow diamond',{-32,-36,51,-58,-15,63,-81,8,64},{-28,45,80,-16,72,90,0,68,95},
   {32,-36,51,58,-15,63,81,8,64},{28,45,40,16,72,27,0,68,28}),
  path('turning prism',{-72,-30,41,-45,-74,55,30,-72,73},{-35,70,82,-79,42,64,-72,-30,41},
   {35,-70,80,80,-40,65,72,30,42},{72,30,42,45,74,55,-30,72,73})},
 cinematic={
  path('proscenium',{-50,26,53,-76,26,62,-85,37,65},{-17,34,73,-25,45,88,-32,66,92}),
  path('distant skyline',{-63,50,51,-68,56,51,-60,71,42},{-22,51,65,-19,72,62,-17,87,56}),
  path('eclipse',{-58,-16,67,-60,-35,94,-23,-55,89},{-22,47,41,-64,63,42,-71,50,72}),
  path('parted curtains',{-14,-49,80,-74,-33,85,-87,-16,43},{-38,56,45,-35,69,68,-25,81,84}),
  path('ascending vault',{-79,-39,44,-83,18,51,-57,61,75},{-35,47,47,-47,65,86,-17,78,96})},
 bass_destroyer={
  path('low rake',{-77,-45,32,-74,12,40,-64,58,36},{-28,-72,40,-24,6,34,-29,68,47}),
  path('bass shelf',{-53,-45,36,-72,-49,31,-88,-28,35},{-26,52,44,-32,45,39,-38,28,37}),
  path('split recoil',{-27,-60,32,-85,-11,35,-73,41,52},{-73,42,62,-38,51,36,-28,38,32}),
  path('pressure front',{-55,61,69,-68,19,31,-88,-19,32},{-37,73,72,-29,37,37,-20,-48,28}),
  path('scissor strike',{-84,-30,71,-18,-68,56,64,-52,30},{-44,47,34,-24,74,47,-79,25,71},
   {84,-17,34,34,-26,44,-64,-21,61})},
 trance_dream={
  path('sky ribbons',{-29,-53,48,-85,-12,95,-64,58,65},{-49,54,71,-19,16,42,-29,-61,78}),
  path('floating rails',{-44,-71,54,-64,-10,63,-48,32,59},{-22,47,68,-33,56,78,-20,83,76}),
  path('woven current',{-70,-33,47,-27,-52,95,57,-34,78},{-49,41,54,-66,63,46,-31,74,73},
   {70,-17,77,27,-22,39,-57,-12,53}),
  path('rising corridor',{-42,-48,48,-77,-33,65,-86,13,82},{-26,34,59,-52,50,82,-38,73,91}),
  path('twin spiral',{-63,-54,33,3,-86,62,68,-39,92},{-54,53,78,-82,-6,56,-32,-66,39},
   {63,54,33,-3,86,62,-68,39,92},{54,-53,78,82,6,56,32,66,39})},
 underground={
  path('offset strips',{-61,-31,46,-62,-17,53,-54,22,56},{-18,66,38,-32,34,47,-24,-34,52}),
  path('negative slit',{-18,-62,36,-21,-35,34,-14,-31,39},{-16,45,47,-14,55,48,-20,68,49}),
  path('delayed answer',{-65,-40,56,-68,28,53,-52,56,47},{-29,43,44,-30,28,45,-34,-48,48}),
  path('uneven passage',{-26,-42,37,-51,-26,46,-73,-11,58},{-31,43,62,-37,51,59,-36,63,52},
   {23,-62,37,30,-58,50,39,-43,64}),
  path('sliding shutters',{-16,-48,41,-62,-60,41,-78,-16,44},{-64,46,68,-44,51,68,-17,39,61})},
 chaos={
  path('broken diagonal',{-72,-42,33,-68,34,38,-45,64,42},{-27,67,77,-27,46,56,-70,-13,60},
   {41,-57,69,65,-12,77,80,17,82},{18,42,48,29,66,65,21,80,92}),
  path('missing corner',{-47,-43,47,-59,-39,47,-61,-36,44},{-32,44,71,-44,52,62,-55,39,55},
   {47,-43,47,59,-39,47,61,-36,44},{13,65,36,16,67,48,13,49,76}),
  path('opposing seams',{-62,-38,66,-70,-14,60,-24,60,41},{-28,51,81,-45,25,63,-65,-30,39},
   {44,-37,40,63,-15,57,73,32,70},{70,42,41,22,73,44,26,38,82}),
  path('fractured plane',{-26,46,81,-25,-45,56,-64,-53,33},{-35,-29,54,-69,23,78,-68,45,89},
   {28,-38,58,74,12,57,68,45,51},{17,35,43,36,58,59,23,84,83}),
  path('inverted relay',{-82,-34,30,-76,17,82,-26,47,91},{-48,52,78,-35,63,44,35,66,42},
   {73,38,83,89,-34,46,54,-72,39},{27,-46,66,-41,-60,52,-78,-25,38})}}

-- Reprises retain both silhouette and axis. Recast the near and far pairs
-- and retrace the path when the music answers its prior statement.
local function response(p)
 if p.response then return p.response end
 local q={name=p.name,response=p}
 for r=0,3 do
  for j=1,7,3 do
   local k=((r+2)%4)*9+j
   local a,b,c=p[k],p[k+1],p[k+2]
   local n=r*9+j
   q[n],q[n+1],q[n+2]=a+b+c,-b-2*c,c
  end
 end
 p.response=q
 return q
end

local function choose(r,s,style,last)
 local a,g=s.action,s.gesture
 if a=='thin' or a=='hold' or a=='resolve' then return style[2] end
 if a=='establish' then return style[1] end
 local drive=r.drive606 or s.energy
 local air=r.air606 or 0
 -- Only stage a peak from an existing score. A strong ordinary figure has
 -- no impact authority, even if it occurs immediately before an attack.
 if s.finalPayoff or (s.peakStrength or 0)>=.76 or
    (s.energy>=.72 and drive>=.54 and not s.reserveFor) then
  return style[5]
 end
 if a=='open' or g=='reveal' then
  -- Two successive lifts frequently supply the two themes of a repeated
  -- chorus. Give the second its own answer before memorizing either root.
  if last and last.name==style[4].name then
   if s.energy>=.72 and not s.reserveFor then return style[5] end
   return style[3]
  end
  return style[4]
 end
 if g=='exchange' or s.supportBus=='fixture' or (r.reply606 or 0)<0 then return style[3] end
 if g=='still' or g=='reserve' or s.energy<.24 then return style[2] end
 if air>drive+.18 and s.novelty>.25 then return style[4] end
 if last and last.name==style[1].name and s.novelty>.065 and s.energy>=.32 then return style[3] end
 return style[1]
end
local Arrangements=V.require('DirectorArrangements616')
local repertoire=Arrangements.build(path)
function M.attach(book,plan)
 local style=library[book.director]
 if not style or (not book.import612 and (plan.source~='original_stereo_pcm' or plan.grid~='existing_grid')) or
    book.sha~=plan.identity or #book.sceneScores~=#plan.scenes then return false end
 local last,prior
 for i,s in ipairs(plan.scenes)do
  local r=book.sceneScores[i]
  local root=s.recursFrom and book.sceneScores[s.recursFrom]
  local p
  if r.fold604 and last then
   -- Both halves of an already-scored fold need the same path and seats.
   p=last
  elseif s.action=='reprise' and root and root.curve608 then
   p=root.curve608
   if s.returnVariation496 or s.energy<root.energy or p==last then p=response(p) end
  else
   p=choose(r,s,style,last)
   p=Arrangements.choose(repertoire[book.director],style,p,r,s,last,prior)
  end
  r.figure608=p.name
  r.curve608=p
  r.cos608=cos(r.axis)
  r.sin608=sin(r.axis)
  prior=last and last.name
  last=p
 end
 return true
end

function M.pose(motion,rank,u,width)
 local p=motion.curve608
 local i=9*rank
 local x=p[i+1]+u*(p[i+2]+u*p[i+3])
 local z=p[i+4]+u*(p[i+5]+u*p[i+6])
 local y=p[i+7]+u*(p[i+8]+u*p[i+9])
 local c,s=motion.cos608,motion.sin608
 return (x*c-z*s)*width,(x*s+z*c)*width,y
end
return M
