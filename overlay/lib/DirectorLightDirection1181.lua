-- One production decision shared by the light receivers. No fixture, palette,
-- clock, level or safety authority. Compiled on the registered score only.
local M={}
local abs=math.abs
-- Columns match DirectorLightFields1180.library. Pair an optical answer and
-- a floor mask to the geometry of each field. These are reference numbers
-- into the existing look and lens libraries, never new passes.
local score={}
local function row(role,why,looks,lenses)
 local r={}
 for i=1,8 do
  r[i]={role=role,column=i,look=looks[i],lens=lenses[i],why=why}
 end
 score[role]=r
end
row('open','Introduce the depth of the room before the foreground fills.',
 {6,15,19,1,22,12,14,9},{2,9,10,1,3,12,5,11})
row('groove','Trace a pulse and leave room for the reply.',
 {3,15,16,11,8,24,22,18},{12,6,7,2,8,1,4,5})
row('flow','Carry the upper line without cutting it into beats.',
 {2,9,19,12,22,21,13,24},{3,5,10,1,12,9,7,3})
row('pressure','Narrow the lit area while tension rises. Save the opening.',
 {6,17,23,11,20,15,14,3},{11,6,10,1,8,2,9,4})
row('space','Leave a moving gap so the next entrance reads.',
 {5,15,13,12,19,17,21,24},{10,2,1,7,10,6,9,8})
row('dialogue','Move the reply into another plane after the first statement.',
 {14,7,4,18,16,3,9,10},{11,6,7,4,12,2,5,1})
row('recall','Recover the earlier optical motif on a new plane.',
 {14,7,24,11,2,10,20,8},{11,9,10,1,3,2,6,8})
row('answer','Close the last shape without spending another arrival.',
 {14,17,13,12,24,3,18,21},{11,6,10,1,5,12,9,2})
row('solo','Keep the contour clear and let the surrounding light answer it.',
 {4,17,13,23,9,16,18,21},{7,6,1,4,5,10,9,2})
row('break','Withdraw the foreground and let the remaining light linger.',
 {5,15,13,12,19,23,8,24},{2,6,10,1,5,9,8,7})
row('gentle','Unfold the footprint across the return without a hard accent.',
 {1,17,19,11,2,21,14,22},{1,6,10,3,3,2,9,11})
row('release','Open the restrained shape at the recorded arrival.',
 {6,17,19,11,12,7,20,14},{11,6,10,1,3,2,4,9})
M.score=score

-- Each Director has a first statement, a response to a rise, a rhythmic
-- emphasis, a sustained line, a withdrawal, a conversation, a compressed
-- build and a cadence. Columns refer to shapes within the selected role.
local styles={
 headliner=      {1,8,1,1,8,1,1,1},
 laser_architect={2,2,2,2,6,2,2,2},
 cinematic=      {3,3,3,3,5,3,3,3},
 bass_destroyer= {4,4,4,4,4,4,4,4},
 trance_dream=   {5,5,5,5,3,5,5,5},
 underground=    {6,6,6,6,2,6,6,6},
 chaos=          {7,7,7,7,7,7,7,7}}
-- Counterfigures use another part of the same spatial vocabulary.
-- Expose a different side on a register change, then recover the figure.
local partners={
 headliner=      {8,1,4,3,1,3,8,8},
 laser_architect={7,7,8,7,2,4,7,7},
 cinematic=      {8,1,6,8,3,8,6,5},
 bass_destroyer= {1,8,6,2,8,6,8,6},
 trance_dream=   {3,8,3,1,5,8,2,3},
 underground=    {2,2,1,8,6,4,6,8},
 chaos=          {8,5,8,2,4,2,4,2}}
-- Release and phrase families each have eight options. These preferences
-- select an actual movement, not a speed or color variation.
local function subject(d,s,q,prev,nextOne,part)
 local a,e=s.action,s.energy
 local lift=nextOne and nextOne.energy-e or 0
 local delta=prev and e-prev.energy or 0
 local air,drive,tension=q.air606 or 0,q.drive606 or 0,q.press606 or 0
 local talk=s.craft and s.craft.dialogue
 if a=='resolve' then return 'answer',8,'cadence' end
 if a=='establish' then return 'open',1,'first statement' end
 if a=='thin' or a=='hold' or e<.19 then return 'space',5,'reduction' end
 if a=='reprise' and q.root and q.root<q.index then return 'recall',1,'return' end
 -- No unconfirmed impact. This is an ordinary narrowing wash even if
 -- the music turns away from the predicted rise.
 if lift>.15 and e<.78 or tension>.60 and lift>.045 then
  return 'pressure',7,'next phrase rises'
 end
 if part=='voice' or part=='lead' then return 'flow',4,'measured upper part' end
 if part=='bass' or part=='drums' then return 'groove',3,'measured rhythm part' end
 if a=='open' and delta>.06 then return 'open',2,'lift' end
 if talk or q.reply606==-1 and (s.gesture=='exchange' or d=='chaos' or d=='laser_architect') then
  return 'dialogue',6,'answering voice'
 end
 if lift<-.19 and e>.53 then return 'answer',8,'before reduction' end
 if air>.54 or (d=='trance_dream' and air>.40) or d=='cinematic' and e<.58 then
  return 'flow',4,'sustained register'
 end
 if drive>.78 or d=='bass_destroyer' and drive>.45 or d=='underground' and drive>.5 then
  return 'groove',3,'rhythmic weight'
 end
 if e<.4 then return 'space',5,'quiet phrase' end
 if q.reply606==-1 then return 'dialogue',6,'answering voice' end
 if a=='open' then return 'open',2,'new statement' end
 return 'flow',4,'continuing line'
end

-- An unusually clear musical cue can borrow another shape. When the
-- evidence is close stay in the Director's own vocabulary. All thresholds
-- operate on the existing normalized register, tension and energy scores.
local function accent(role,s,q,prev,nextOne)
 local e=q.energy
 local rise=e-prev.energy
 local future=nextOne and nextOne.energy-e or 0
 local air,drive=q.air606 or 0,q.drive606 or 0
 local pressure,novelty=q.press606 or 0,s.novelty or 0
 local reply=q.reply606==-1
 if role=='open' then
  if rise>.35 then return 8,'open in three planes'
  elseif e<.34 then return 6,'trace a quiet edge'
  elseif air>.55 then return 5,'bring up the high register'
  elseif drive>.86 then return 4,'give the pulse a point'
  elseif novelty>.38 then return 7,'fold into new material'
  elseif reply then return 2,'answer on a diagonal'
  elseif future<-.08 then return 3,'leave the horizon open'
  elseif future>.12 then return 1,'lift the curtain' end
 elseif role=='pressure' then
  if pressure>.625 then return 2,'close the iris'
  elseif drive>.88 then return 8,'stack the pulses'
  elseif future>.32 then return 1,'prepare the upward lift'
  elseif e<.29 then return 3,'move the shadow first'
  elseif air>.53 then return 5,'gather the upper shimmer'
  elseif novelty>.3 then return 7,'fold the crossing'
  elseif reply then return 6,'hold a single line'
  elseif drive>.76 then return 4,'compress from below' end
 elseif role=='flow' then
  if air>.62 then return 5,'sustain the spiral'
  elseif rise>.16 then return 3,'hand the color to haze'
  elseif future<-.11 then return 8,'trail a fading line'
  elseif drive>.86 then return 4,'carry weight under the melody'
  elseif novelty>.30 then return 7,'bend with the new phrase'
  elseif reply then return 2,'parallel the returning voice'
  elseif e<.42 then return 6,'soften the refraction'
  elseif air>.53 then return 1,'follow the upper line' end
 elseif role=='groove' then
  if drive>.94 then return 4,'stagger the low register'
  elseif rise<-.09 then return 1,'let the missed pulse answer'
  elseif future>.08 then return 7,'widen the groove'
  elseif air>.49 then return 5,'carry the upper ticks'
  elseif novelty>.28 then return 8,'counter the new accent'
  elseif reply then return 6,'answer behind the pulse'
  elseif e<.59 then return 3,'leave a rhythmic pocket'
  elseif pressure>.56 then return 2,'interlock the steps' end
 elseif role=='space' then
  if e<.06 then return 8,'leave distant points'
  elseif rise<-.32 then return 1,'sweep the shadow across'
  elseif future>.25 then return 7,'frame the next entrance'
  elseif e<.15 then return 5,'hold the distant haze'
  elseif rise<-.19 then return 3,'eclipse the foreground'
  elseif novelty>.29 then return 6,'isolate the new outline'
  elseif e>.48 then return 4,'retain an underlying pulse'
  elseif s.gesture=='still' then return 2,'leave one narrow opening' end
 elseif role=='dialogue' then
  if novelty>.38 then return 8,'echo the change'
  elseif air>.54 then return 5,'pass the upper phrase around'
  elseif rise>.115 then return 1,'open two wings'
  elseif rise<-.1 then return 6,'clear one side'
  elseif drive>.89 then return 4,'alternate the strong peaks'
  elseif pressure>.57 then return 7,'cross the answers'
  elseif future<-.08 then return 3,'retreat into depth'
  elseif e<.55 then return 2,'reflect the quiet answer' end
 elseif role=='answer' then
  if rise<-.25 then return 3,'fade the final point'
  elseif e<.12 then return 5,'stretch the last tail'
  elseif drive>.9 then return 4,'recoil from the last pulse'
  elseif pressure>.61 then return 1,'close the broad fan'
  elseif air>.51 then return 8,'restore the melodic line'
  elseif future<-.35 then return 6,'skip into the rest'
  elseif novelty>.24 then return 7,'reply on another axis'
  elseif e>.73 then return 2,'close the overlapping cells' end
 end
end

-- Store references to immutable recipes in the existing per-book rows.
-- The source analysis, including shared atlas entries, is never modified.
function M.attach(book,plan)
 local d=book.director
 local prefs,reply=styles[d],partners[d]
 if not prefs then return end
 local rows=book.sceneScores
 local a=book.import612
 for i,q in ipairs(rows)do
  local s=plan.scenes[i]
  local prev=rows[i-1]
  local last=prev and prev.light1181
  local ph=a and a.phrases and a.phrases[i]
  local role,k,reason=subject(d,s,q,prev,rows[i+1],ph and ph.part1178)
  local c=prefs[k]
  local root=role=='recall' and rows[q.root]
  if root and root.light1181 then
   -- Keep the original lens as a visual rhyme. Follow the written return
   -- chain, never the last visited frame. Late seeks see the same callback.
   c=root.light1181.column
   q.echoLens1181=root.echoLens1181 or root.light1181.lens
   if last and last.role=='recall' then
    local swing=q.energy-prev.energy
    if q.reply606==-1 then
     -- Let a repeated call become an exchange. The original ground
     -- lens stays visible even when a different group starts to answer.
     role='dialogue'
     local v,note=accent(role,s,q,prev,rows[i+1])
     c,reason=v or reply[6],note or 'answer the returning theme'
    elseif swing<-.12 then c,reason=3,'trail the return'
    elseif swing>.12 then c,reason=1,'reopen the crown'
    elseif (q.drive606 or 0)>.91 then c,reason=4,'repeat the low accent'
    elseif (q.air606 or 0)>.53 then c,reason=5,'repeat the petal contour'
    end
   end
  elseif prev then
   local rise=q.energy-prev.energy
   local change=(q.reply606==-1 and k~=5) or abs(rise)>.18 or (s.novelty or 0)>.30
   if change then c=reply[k] end
   local accentColumn,accentReason=accent(role,s,q,prev,rows[i+1])
   if accentColumn then c,reason=accentColumn,accentReason end
   if last and last.role==role and last.column==c and change then
    c=c==prefs[k] and reply[k] or prefs[k]
    reason='vary the repeated gesture'
   end
  end
  -- Keep the old statements as anchors on the same stable schedule.
  if type(book.sha)=='string' and #book.sha==64 then
   local h=book.sha
   local n=s.recursFrom or i
   q.signature1181=(h:byte(1)+3*h:byte(9)+h:byte(31)+n*5+math.floor(n/4)*3)%5==0 or nil
  end
  q.light1181=score[role][c]
  q.motive1181=reason
 end
end

-- Director order is the same as styles above, starting with Headliner.
-- A softer reprise keeps a new axis for each interpretation. A large
-- arrival can put the low end in the foreground or throw the upper plane.
local soft={
 ['Low end returns']={4,2,6,1,3,8,7},
 ['Pulse comes forward']={8,7,4,6,1,2,5},
 ['Frame the upper line']={5,8,1,3,7,2,6},
 ['Answer an earlier motif']={8,6,5,7,3,1,2},
 ['Leave breathing room']={3,6,8,2,1,5,4}}
local arrival={
 delayed={3,6,8,1,5,2,7},restrained={8,6,3,4,1,2,5},
 percussive={7,2,6,4,5,8,1},bass_release={4,6,1,2,7,3,8},
 hard_release={1,2,3,4,5,6,7},secondary_drop={8,7,5,1,3,2,4},
 euphoric={5,7,3,4,1,8,2},climax={1,2,3,4,5,6,7},finale={7,1,5,2,3,6,8}}
local deep={8,6,5,4,3,2,7}
local sustain={3,2,8,4,5,6,1}
local low={1,4,3,6,5,2,7}
-- Solo and break entries can be shared across Directors. Read the event
-- itself only, so a surrounding change of scene cannot change the choice.
function M.event(book,c,role)
 local d=book.director
 local prefs=styles[d]
 local idx=prefs[1]
 local why
 if role=='gentle' then
  if book.gentle607 and book.gentle607[1]==c then why='first gentle return'
  else
   local route=soft[c.why1178] or soft['Answer an earlier motif']
   idx=route[idx]
   if idx==prefs[1] then idx=partners[d][1] end
   why=c.why1178 or 'later gentle return'
   local bar=c.bar or book.bar
   local bars=(c.arrival-c.start)/bar
   local tail=(c.finish-c.arrival)/bar
   if c.echo608 then idx,why=7,'invert the returning prism'
   elseif tail>2.5 then idx,why=8,'allow the fan a full tail'
   elseif tail<1.15 then idx,why=6,'short soft opening'
   elseif bars>4.5 then idx,why=3,'open a long horizon'
   elseif bars<2.15 then idx,why=1,'short preparation'
   elseif (c.score or 0)>.9 and c.why1178=='Frame the upper line' then idx,why=5,'open around the upper line'
   elseif (c.score or 0)>.8 and c.why1178=='Low end returns' then idx,why=4,'round the bass return'
   elseif c.why1178=='Pulse comes forward' and bars>3.2 then idx,why=2,'soft rhythmic fold' end
  end
 elseif role=='release' then
  local kind=c.delivery608
  local route=arrival[kind]
  if route then idx=route[idx]
  elseif c.aggressive607 then idx=partners[d][7] end
  why=kind or 'confirmed release'
  -- Express the particular shape of a strong arrival before applying
  -- Director preferences to less certain ones. Never create an arrival.
  if (c.strength or 0)>.8 then
   if kind=='bass_release' then idx=4
   elseif kind=='euphoric' then idx=5
   elseif kind=='delayed' then idx=3
   elseif kind=='percussive' then idx=7
   elseif kind=='climax' then idx=1
   elseif kind=='secondary_drop' then idx=6
   elseif kind=='restrained' then idx=8
   elseif kind=='hard_release' then idx=2 end
  end
 elseif role=='solo' then
  local duration=c.finish-c.start
  local reg=c.register or 2
  local trust=c.score or 0
  -- Preserve the moving pocket from the solo contour, even for a
  -- measured run without an instrument name. No stem identity is assumed.
  if c.kind=='sustain' then
   if reg>=3 then idx,why=8,'suspend the high register'
   elseif duration>9 then idx,why=5,'trail a long sustain'
   elseif trust>.67 then idx,why=3,'hold the centre'
   else idx,why=sustain[idx],'sustained contour' end
  elseif duration>9 then idx,why=1,'let a long run take a reply'
  elseif reg==1 and trust>.68 then idx,why=4,'trace the lower run'
  elseif reg>=3 and trust>.68 then idx,why=7,'turn on the high run'
  elseif trust<.60 then idx,why=2,'frame an uncertain lead'
  elseif duration<4.5 then idx,why=6,'isolate a short passage'
  elseif reg==1 then idx,why=low[idx],'low contour'
  else why='moving contour' end
 else
  local depth=(c.before or .5)-(c.after or .5)
  local span=(c.finish-(c.arrival or c.start))/book.bar
  if depth>.49 then idx,why=8,'leave one point of light'
  elseif span>=8 then idx,why=5,'leave the haze breathing'
  elseif (c.after or 1)<.14 then idx,why=6,'let the floor recede'
  elseif depth>.35 then idx,why=4,'clear the low end'
  elseif c.refined606 and span<3 then idx,why=2,'close the grid'
  elseif span>=5 then idx,why=3,'fade through a long reduction'
  elseif depth<.19 then idx,why=1,'withdraw a short distance'
  elseif (c.before or 0)>.59 then idx,why=7,'break up the reflection'
  else idx,why=deep[idx],'withdrawal' end
 end
 return score[role][idx],why
end
return M
