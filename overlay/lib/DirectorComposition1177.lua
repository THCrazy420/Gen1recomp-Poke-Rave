-- A score layer, in the existing music clock. Decide once at book load.
-- The seven directors share the evidence, never another director's choice.
-- Numeric tables are shared and read-only. No per-head music analysis.
local V=...
local Cues=V.require('DirectorLaserCues1180')
local M={}
local abs,min,max=math.abs,math.min,math.max
local function unit(x)return min(1,max(0,x)) end
-- Phrases. The columns are restraint, low voice, melody, syncopation,
-- gathering, expansive answer, recall, cadence. Values choose a trajectory.
local vocabulary={
 {13, 1, 3, 4, 5, 6, 7,14}, -- Headliner: frame the hook, open the house
 { 2, 8, 9,10,11,12,15,13}, -- Architect: planes, crossings and retraces
 {14,13,16, 3, 2,17,18, 1}, -- Cinematic: depth before width
 { 1,19, 8,20,21,22, 4, 2}, -- Bass: low compression, rebound and space
 {16, 9,23, 7,24, 3,25,14}, -- Trance: sustain a single braided line
 { 8,13, 2,26, 1,27,10,18}, -- Underground: offbeats, slots, withheld centre
 {18,28,15,29,30,31,32, 8}  -- Chaos: controlled loss and recovery of symmetry
}
-- X,Z,Y control points at entrance, middle, cadence. The surrounding
-- envelope returns exactly to the authored phrase at both boundaries.
local paths={
 {'skirt the floor', 6,-4,-3, 12,2,-8, 8,6,-3},
 {'slide the horizon',-7,4,0, 2,8,1, 12,4,2},
 {'lift the melody', 3,-7,-4, 10,0,12, 6,8,16},
 {'trade the wings',-11,5,3, 0,-7,6, 14,5,-3},
 {'close the canopy',14,2,10, 9,6,7, 1,-5,2},
 {'unfold the crown', 4,-7,2, 16,0,9, 13,12,15},
 {'trace the outer rim',13,-6,7, 15,4,2, 10,9,-3},
 {'leave a narrow slot',6,-8,0, 10,-3,3, 8,3,0},
 {'braid two rails',-8,-7,-4, 0,12,11, 11,-5,3},
 {'cross the diagonals',12,8,-6, 0,4,2,-13,-6,9},
 {'rotate into the seam',-11,4,8,-3,13,4, 5,3,-2},
 {'open a depth tunnel', 7,-12,8, 14,-2,1, 9,14,6},
 {'frame the empty centre',9,5,0, 12,4,0, 10,3,2},
 {'fade into depth',6,1,3, 3,7,6, 0,13,1},
 {'invert the arch',-9,-5,9, 4,5,-8, 11,9,4},
 {'carry the skyline',0,11,4, 6,10,13, 10,3,9},
 {'reveal far to near',2,14,12, 9,2,7, 14,-10,-1},
 {'echo behind the lead',-4,12,6, 0,8,2, 7,4,7},
 {'press the low shelf',13,5,0, 7,-5,-12, 5,5,-6},
 {'answer the kick',3,4,-8, 14,0,3, 5,-6,-4},
 {'compress the rails',13,-6,-2,8,1,-7, 0,6,-9},
 {'recoil from the floor',4,5,-11, 16,-7,2, 9,9,5},
 {'ribbon spiral',-8,7,-8, 1,11,11, 10,-4,8},
 {'rise through the axis',-7,8,-4,4,2,4, 1,-4,14},
 {'return on the underpass',9,-4,10, 3,10,-4,-8,6,-6},
 {'delay the far pair',2,1,-3, 3,3,-2, 11,-6,4},
 {'open one side',2,-7,0, 10,-4,6, 15,2,-3},
 {'split the low plane',-11,-7,-9, 9,8,-1, 12,5,4},
 {'offset the diagonals',8,-9,11,-12,0,-4, 9,11,-6},
 {'fold the fracture',14,8,-7, -7,4,12, 2,-6,3},
 {'break and reassemble',-14,9,10, 15,-8,-7, 6,10,4},
 {'retrace a broken arc',9,10,-4, -11,1,13, 9,-7,4}
}
M.paths=paths
local function choose(s,previous,nextScene,idx,part,style,unverified)
 local drive,air=s.drive606 or .5,s.air606 or .5
 local returning=s.action=='reprise' or s.root~=s.index
 local lift=nextScene and nextScene.energy-s.energy or 0
 local score=s.energy
 if s.action=='resolve' then return 8 end
 if s.action=='hold' or s.action=='thin' or score<.19 then return 1 end
 -- The first and final gestures stay protected. These preferences
 -- influence the body only. Weak grids favour a single uninterrupted line.
 if not s.fold604 then
  if part=='lead' or part=='voice' then return returning and 7 or 3 end
  if part=='bass' then return 2 end
  if part=='drums' and not unverified then return 4 end
  if style==2 and air>.29 then return returning and 7 or 3 end
  if style==3 and drive>.34 then return 2 end
  if style==4 and score<.63 then return 1 end
  if style==5 and abs(lift)>.06 then return lift>0 and 5 or 6 end
  if unverified then return air>=drive and 3 or 1 end
 end
 if returning and (not previous or previous.action~='reprise' or s.reply606==-1) then return 7 end
 if lift>.14 and score<.75 then return 5 end
 if (idx==4 and drive>.53) or drive>.73 and air<.4 then return 2 end
 if (idx==5 and air>.32) or air>drive+.12 then return 3 end
 if idx==6 and drive>.43 and s.action~='open' then return 4 end
 if s.action=='open' or score>.76 then return 6 end
 if s.reply606==-1 or idx==2 and returning then return 4 end
 if idx==3 and score<.46 or idx==6 and lift<-.06 then return 1 end
 if idx==7 and previous and previous.energy>score+.08 then return 7 end
 return drive>air and 2 or 3
end
function M.scenes(book,idx)
 local v=vocabulary[idx]
 for i,s in ipairs(book.sceneScores)do
  local last=book.sceneScores[i-1]
  local a=book.import612
  local phrase=a and a.phrases and a.phrases[i]
  local k=choose(s,last,book.sceneScores[i+1],idx,phrase and phrase.part1178,
                 book.style1178,a and not a.verified)
  local p=paths[v[k]]
  if last and last.staging1177==p and k~=1 and k~=8 and not s.fold604 then
   -- Hold a motif through its first answer. Develop the next occurrence
   -- in another plane only if there is actual contrast in this bar.
   if abs(last.energy-s.energy)>.08 then
    p=paths[v[s.energy>last.energy and 5 or 7]]
   end
  end
  s.staging1177=Cues.phrase(book,idx,s,k,last,p,phrase and phrase.part1178)
 end
end
function M.sample(p,u)
 local i=2
 if u>.5 then i=5;u=u*2-1 else u=2*u end
 local h=u*u*(3-2*u)
 return (p[i]+(p[i+3]-p[i])*h)*.01,(p[i+1]+(p[i+4]-p[i+1])*h)*.01,(p[i+2]+(p[i+5]-p[i+2])*h)*.01
end
-- Release vocabulary. A row encodes a sustained journey through four
-- *existing* projected targets. Slots 3..6 control pickup, reply, tail and
-- travel. 7..10 sequence the four ranks. The last three triples steer
-- turn, rise and horizontal destination of the three following legs.
local releases={
 {'melodic bloom','ascending ribbon',.08,1.08,1.18,1.04, 0,.12,.23,.33,  .12,.14,.10, .05,.10,.18, -.12,.05,.09},
 {'curtain reveal','side compression',-.14,.78,.9,.95, 0,.02,.20,.20, .08,.03,.19, .17,-.04,.14, -.12,.05,-.17},
 {'receding tunnel','successive gates',.19,1.23,1.12,1.02, 0,.22,.11,.38, -.08,.15,-.16, .16,.05,.18, .05,-.07,-.12},
 {'twin helix','opposing coils',.08,1.12,1.26,1.08, 0,.26,.03,.27, .22,-.10,.12, -.18,.12,-.20, -.12,.16,.09},
 {'low recoil','descending pressure',-.32,.68,.70,.83, 0,.01,.05,.14, -.19,-.14,.12, .21,.08,.11, -.10,-.08,-.06},
 {'radial break','late lock',-.35,.55,.76,.85, 0,0,.03,.03, .23,.12,.18, .04,-.11,.12, -.21,.06,-.14},
 {'horizon peel','rising horizon',.15,1.28,1.38,1.11, 0,.14,.31,.43, -.06,.16,.05, .11,.14,.17, .14,-.06,.12},
 {'open centre','suspended outer pair',-.15,1.18,.83,1.00, 0,.29,.07,.36, .14,.02,.18, -.15,-.05,.16, .12,.13,.10},
 {'diagonal fracture','staggered fold',-.24,.84,.86,.94, 0,.31,.06,.23, .19,.14,-.15, -.16,-.10,.20, .04,.09,-.05},
 {'travelling fan','rolling compression',.22,.95,1.06,1.02, 0,.14,.28,.42, .09,.08,.13, .11,-.05,.11, .15,.09,-.09},
 {'inverted cascade','overhead suspension',-.09,1.35,1.18,1.09, 0,.33,.21,.09, -.09,-.12,.12, .16,-.09,-.06, -.04,.15,.16},
 {'echo arch','two-stage gather',.11,1.20,1.20,1.01, 0,.05,.28,.14, .04,.13,-.06, -.15,.09,.13, .18,.10,.08}
}
-- Pass 1178. Identify what changed and evaluate more than one possible
-- arrangement at that point. Rows describe musical opportunities rather
-- than a rotation through a fixed list. No random draw, scene history or
-- camera input is consulted on seek. All choices happen in the book.
-- Columns are bass return, pulse, lead, held space, motif, contrast, peak.
local cast={
 {2,10,1,8,12,3,6}, -- Headliner
 {4,9,3,8,10,2,11}, -- Architect
 {8,3,7,12,11,1,7}, -- Cinematic
 {5,9,10,2,8,6,5},  -- Bass
 {10,3,4,7,1,12,4}, -- Trance
 {12,5,8,2,10,8,9},  -- Underground
 {11,6,9,3,4,2,6}} -- Chaos
local goals={
 'Low end returns','Pulse comes forward','Frame the upper line',
 'Leave breathing room','Answer an earlier motif','Stage the contrast','Save the widest reveal'}
-- X and height of each rank, four delays (pulses), cross on reply.
-- Pair the near and far wings before selecting any individual head.
-- Columns deliberately include empty space. The actual world candidates
-- are filtered for reach, projected separation from focus and clipping.
local lines={
 {'Rising wings',  -.37,.34, .37,.34, -.85,.09, .85,.09,  0,.01,.17,.17,false},
 {'Low shelves',   -.76,-.27,.76,-.27,-.48,.04, .48,.04,  0,.02,.06,.12,false},
 {'Counter rails', -.83,.27,-.49,-.19,.49,.27, .83,-.19, 0,.15,.02,.17,true},
 {'Clear centre',  -.88,.31, .88,.31,-.64,-.17,.64,-.17, 0,.02,.21,.23,false},
 {'High curtain',  -.83,.33, .83,.33,-.34,.12, .34,.12,  0,.08,.14,.24,false},
 {'Passing crest', -.80,-.14,-.32,.22,.32,.40,.80,.13,  0,.07,.16,.27,true},
 {'Broken axis',   -.38,-.24,.85,.38,-.87,.10,.39,-.04, 0,.20,.07,.25,true},
 {'Outer echo',    -.83,.14,.46,-.21,-.46,.36,.83,.14, 0,.12,.20,.02,false},
 {'Crown',         -.86,.02,.86,.02,-.36,.42,.36,.42, 0,.01,.08,.08,false}}
local plots={
 {2,8,1,4,5,6,9},{3,7,4,8,6,3,1},{5,8,5,4,1,6,9},{2,3,6,8,4,7,2},
 {8,3,6,5,1,4,9},{4,2,8,4,3,2,7},{7,3,7,8,6,1,9}}
-- Directors may hear different voices in the same recording. The number
-- selects a favoured voice in a close contest. It never creates evidence.
local prefers={6,2,4,1,3,4,5}
local function arrangement(c,i,soft,b,si,rows,prev,older)
 local s=b.sceneScores[si]
 local first=math.floor(c.arrival/b.bar)
 local x,z=rows and rows[first],rows and rows[first+2]
 if c.source612 then x,z=c.source612.pre,c.source612.post end
 local low,pulse,line,lift=.23,.26,.29,.25
 if x and z then
  -- Keep the high register audible even in a mix dominated by lows.
  low=unit(.13+1.06*(z[2]-x[2]))
  pulse=unit(.73*z[7]+.56*z[5]+.24*(z[7]-x[7]))
  line=unit(.09+1.58*z[3]+3.8*z[4]+.14*(1-z[7]))
  lift=unit((z[1]-x[1])/max(.14,z[1]))
 elseif s.drive606 then
  low,pulse,line=s.drive606,s.press606,s.air606
 end
 local a=b.import612 and b.import612.phrases and b.import612.phrases[si]
 local part=a and a.part1178
 if part=='lead' or part=='voice' then line=line+.47
 elseif part=='drums' then pulse=pulse+.47
 elseif part=='bass' then low=low+.47 end
 local returning=s.root~=s.index or s.action=='reprise'
 local role=c.delivery608
 local withheld=role=='delayed' or role=='restrained' or c.take1175=='hold'
 local peak=role=='climax' or role=='finale'
 local left=(b.duration-c.arrival)/b.bar
 local space=withheld and 1.25 or .56-.31*lift+.18*(1-pulse)
 if b.import612 and not b.import612.verified then
  space=space+.19
  pulse=pulse*.68
 end
 local callback=returning and (.54+.10*(s.energy or .5)+(prev and .14 or 0)) or .12
 local contrast=.11+.86*lift+(c.aggressive607 and .16 or 0)
 local payoff=peak and 1.18 or (left<=16 and .44 or .05)+.38*lift
 if soft then
  -- A soft return can have a broad floor without a hard launch.
  payoff=.08;contrast=contrast*.68
  if line>.55 and low>.50 then line=line+.17 end
 end
 local style=b.style1178
 if style==2 then line=line+.43 elseif style==3 then low=low+.43
 elseif style==4 then space=space+.43 elseif style==5 then contrast=contrast+.49 end
 local winner,high=1,-10
 for j=1,7 do
  local score=j==1 and low or j==2 and pulse or j==3 and line or j==4 and space or
              j==5 and callback or j==6 and contrast or payoff
  local sequence=releases[cast[i][j]]
  if j==prefers[i] then score=score+.115 end
  if prev and prev.sequence1177==sequence then score=score-.65 end
  if older and older.sequence1177==sequence and not returning then score=score-.19 end
  if score>high then winner,high=j,score end
 end
 c.why1178=goals[winner]
 c.ensemble1178=Cues.release(c,b,i,soft,prev,lines[plots[i][winner]])
 return releases[cast[i][winner]],winner
end
function M.arrival(c,i,n,soft,b,si,rows,prev,older,room)
 local r,voice=arrangement(c,i,soft,b,si,rows,prev,older)
 local air=unit(((c.answer608 or 5.5)-4.74)*.5)
 local tension=unit((4.45-(c.exchange608 or 3.4))/2.2)
 local p=c.role1175
 -- Give the lead its own space. A bass answer travels earlier than a
 -- melodic one, and a recalled motif can speak after a longer breath.
 local lag=voice==4 and .33 or voice==3 and .21 or voice==5 and .14 or 0
 local delay=min(room*.47,p[7]*r[4]*(1.12-.29*tension)+lag+.045*((n-1)%3))
 c.replyBeats1177=delay
 c.fadeBeats1177=min(room-delay,p[8]*r[5]*(.86+.22*air+.035*((n-1)%3)))
 c.sequence1177=r
 return r
end
function M.ensemble(c,rank,u,v)
 local a=c.ensemble1178
 local at=2+2*rank
 local side=a[at]*(c.invert1175 and -1 or 1)
 -- Preserve the silhouette of the selected Director. The pair owns the
 -- side of the window. Existing per-station spread stays inside that side.
 return side*.68+(side<0 and -.32 or .32)*abs(u),a[at+1]*.56+.44*v
end
-- Shift the goals, never the selected world points. The existing frustum,
-- reach and focus-clearance filters still decide all four destinations.
function M.leg(c,rank,leg,delta,lift,x)
 local r=c.sequence1177
 if not r then return delta,lift,x end
 local k=8+3*leg
 local hand=(rank%2==0 and 1 or -1)*(c.invert1175 and -1 or 1)
 local depth=rank<2 and 1 or -1
 local a=c.ensemble1178
 if a then
  -- Cross only on a written counterline and return to the assigned
  -- wing in the cadence. No camera retargeting during the phrase.
  local at=2+rank*2
  local sign=c.invert1175 and -1 or 1
  local turn=a[14] and leg==2
  local width=turn and -.63 or leg==3 and .48 or .27
  x=x*(1-abs(width))+width*sign*a[at]
  lift=lift+a[at+1]*(turn and -.22 or .16)
 end
 return delta+hand*r[k],lift+depth*r[k+1],x+hand*r[k+2]
end
return M
