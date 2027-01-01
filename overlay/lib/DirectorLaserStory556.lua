-- Pass1104: an absolute, source-timed laser formation sentence. This module
-- chooses aim only, from the existing authenticated recording/commitment.
-- No new light, attack, flash, fixture, ray, clock or post-motor endpoint.
local V=...
local M={VERSION='575-evidence-shaped-buildup-1'}
local min,max,abs,floor,sqrt,sin,cos,pi=math.min,math.max,math.abs,math.floor,math.sqrt,math.sin,math.cos,math.pi
local function finite(v)return type(v)=='number' and v==v and abs(v)<1e8 end
local function n(v,d)return finite(v) and v or d end
local function cap(v,a,b)return min(b,max(a,n(v,a)))end
local function smooth(v)v=cap(v,0,1);return v*v*v*(10+v*(-15+6*v))end
local function mix(a,b,u)return a+(b-a)*u end
-- The recording SHA prefix is invariant across stations. Keep one numeric
-- accumulator and the last SHA only. The ix:iz suffix and all modular
-- arithmetic are identical to hashing the complete station identifier.
local stationSha592,stationHash592
local offsetX1178,offsetZ1178={},{}
for j=0,7 do
 local angle=j*pi/4
 offsetX1178[j],offsetZ1178[j]=cos(angle)*.22,sin(angle)*.22
end
local function hash(s,initial)local h=initial or 1733;for i=1,#s do h=(h*131+s:byte(i))%2147483647 end;return h end
-- Each Director has a distinct structural vocabulary and a rare payoff
-- cohort. Underground remains sparse; no universal full-rig collapse.
local styles={
 headliner={look='fan',width=1,high=38,prep=4.2,release=1.65,cohort=3},
 laser_architect={look='cross',width=.91,high=45,prep=4.4,release=1.90,cohort=3},
 cinematic={look='arch',width=.82,high=49,prep=5.0,release=2.25,cohort=2},
 bass_destroyer={look='rake',width=1,high=27,prep=3.6,release=1.35,cohort=3},
 trance_dream={look='corridor',width=.96,high=45,prep=4.6,release=2.05,cohort=3},
 underground={look='answer',width=.58,high=25,prep=3.8,release=1.80,cohort=2},
 chaos={look='cross',width=1,high=42,prep=4.0,release=1.60,cohort=3}}
-- Pass1166. Rank order for pan (1..4), tilt (5..8), then the three reply arcs.
-- The clock, focus and landmark coordinates stay with the score.
local contours611={
 -- Outer pair opens, inner pair crowns the stage.
 headliner={.88,-.76,-.76,.88,  -.74,.98,.98,-.74,  1,-.86,.68},
 -- Opposing rails, then opposite corners.
 laser_architect={.95,-.90,.80,-.76,  .94,-.94,-.94,.94, -.98,.90,-1},
 -- Foreground clears into a high rear reveal.
 cinematic={-.93,-.46,.24,.96,  .96,.58,-.46,-.85, 1,.55,-.76},
 -- Downstroke, paired recoil, low answer.
 bass_destroyer={1,-.60,-.38,-.91,  1,-.75,-.75,.53, 1,-1,.48},
 -- A crest passes through the ranks, then returns through depth.
 trance_dream={.93,.34,-.37,-.92,  -.43,.72,.91,-.77, .81,-1,-.56},
 -- Two lines stay at written time.
 underground={0,-.81,0,.44,    0,.66,0,-.88,   -.80,1,.48},
 -- An off-centre split and delayed diagonal.
 chaos={-.62,.91,-.98,.39,  .88,.37,-.74,-.96,  -.94,-.53,1}}
local motionGain611={soft_return=.84,restrained=.76,delayed=.54,hard_release=.62,
 bass_release=.69,percussive=.58,euphoric=.76,secondary_drop=.71,climax=.79,finale=.80}
function M.score611(q,c)
 if not c or not c.timing609 or not c.move607 or not c.profile608 or
    q.amount~=1 or q.withdrawal or not q.focuses or #q.focuses==0 or
    c.phase~='drop' or not c.settle or c.settle-c.start<1.25 then return end
 q.contour611=contours611[q.book.director]
 q.gain611=motionGain611[c.delivery608] or .64
end
local function lead611(u,k) return u+k*u*(1-u) end
local function softEdge611(u,k)
 if u<=0 or u>=.90 then return u end
 local s=1-u/.90
 return u+k*u*s*s
end
function M.voice611(q,c,rank)
 local a=q.contour611
 local i=(c.echo608 and (rank+2)%4 or rank)+1
 return a[i]*q.gain611,a[i+4]*q.gain611
end
-- Protect the final tenth and the hold. Last to gather opens first.
function M.close611(x,pan,tilt)
 return softEdge611(x,-pan*.77),softEdge611(x,tilt*.80)
end
function M.launch611(x,pan)
 return x-pan*x*(1-x)
end
function M.arc611(q,c,rank,phase,u,seconds)
 if u<=0 or u>=1 or (c.last609 and phase>c.last609) then return u,u end
 local _,tilt=M.voice611(q,c,rank)
 local k=q.contour611[8+phase]*tilt*min(1,seconds/.84)
 return lead611(u,k),lead611(u,-k*.72)
end
local Programme606=V.require('DirectorProgramme606')
local LightDirection=V.require('DirectorLightDirection1181')
local Chapters=V.require('DirectorChapterStory558')
local Ensemble=V.require('DirectorEnsemble559')
local Lead606
local Concert=V.require('DirectorConcert1175')
local Dynamics607=V.require('DirectorDynamics607')
local Solo607=V.require('DirectorInstrumentSolo607')
local Phrasing610=V.require('DirectorPhrasing610')
local Form608=V.require('DirectorFormations608')
M.fanMask1180=V.require('DirectorLaserCues1180').fanMask
local Stage608=V.require('DirectorStage608')
local Performance=V.require('DirectorLaserPerformance499')
local registered=setmetatable({},{__mode='k'})
local originalPaths
local function pathFor(sha)
 if not originalPaths then originalPaths={};for path,r in pairs(V.require('DirectorRecordingEvidence488').tracks)do originalPaths[r.sha]=path end end
 return originalPaths[sha]
end
local function corrected(path,t)
 local a=V.require('DirectorRecordedLandings486')[path]
 for _,v in pairs(a or {})do if abs(v-t)<=.08 then return true end end
 return false
end
local function shape(scene,cfg)
 local g=scene.gesture
 if g=='exchange' then return 'answer' elseif g=='wave' then return 'corridor' elseif g=='arc' then return 'arch' elseif g=='pressure' then return 'rake' elseif g=='fracture' then return 'cross' end
 return cfg.look
end
-- SHA-locked structural subphases. Bar averages are descriptive: they
-- may support a measured arrival or flag an approximate withdrawal, never
-- authorize new flashes, attacks, silence or a new beat grid.
local pcm,phrases
-- Pass1156. A run of identical measured reprises used to request the
-- closed pose again at each boundary. Keep the first statement. Pair
-- consecutive returns into a fold and answer on the same physical path.
-- Different ranks take the lead for each half. The signed depth is the
-- only extra state and lives in the compiled scene, never on the motor.
local phrasing604={
 headliner={.80,.18},laser_architect={.86,-.25},cinematic={.55,.11},
 bass_destroyer={.72,-.21},trance_dream={.67,.24},underground={.43,-.10},chaos={.87,.28}}
local function scoreReprises604(plan,book)
 local ch=book.chapters
 if not ch or not ch.rows then return end
 local profile=phrasing604[book.director]
 local j,run,priorMotion=1,0
 for i,s in ipairs(book.sceneScores)do
  while ch.rows[j] and ch.rows[j].finish<=s.start+.00001 do j=j+1 end
  local r=ch.rows[j]
  local motion=r and book.sceneScores[r.rootScene]
  -- Long throws through the mount (arch and rake) keep their original score.
  local ok=motion and motion.look~='arch' and motion.look~='rake' and r.source=='sha_matched_recording_phrase'
    and r.phase=='groove' and r.rootScene==i
    and (r.action=='reprise' or r.action=='sustain') and s.action=='reprise'
    and s.energy>=.22 and s.confidence>=.55 and s.finish-s.start>=4
    and abs(r.start-s.start)<.00001 and abs(r.finish-s.finish)<.00001
  if ok then
   for _,v in ipairs(book.cues)do
    if s.start<(v.followFinish or v.finish)+2*book.bar and s.finish>v.start-1.5*book.bar then ok=false;break end
   end
   if ok then for _,v in ipairs(book.breaks)do
    if s.start<v.finish+2*book.bar and s.finish>v.start then ok=false;break end
   end end
  end
  if ok then
   local a=book.sceneScores[i-1]
   local same=run>0 and abs(a.finish-s.start)<.00001 and priorMotion.axis==motion.axis
      and priorMotion.look==motion.look and priorMotion.lead==motion.lead
     and plan.scenes[i-1].motif==plan.scenes[i].motif
   run=same and run+1 or 1;priorMotion=motion
   if run>=3 and run%2==1 then
    -- The measured energy of both phrases and the Director set travel.
    -- Preserve both end poses and the exact original duration of the pair.
    local depth=profile[1]*(.65+.35*cap((a.energy+s.energy)*.5,0,1))
    a.fold604=-depth;s.fold604=depth
   end
  else run=0 end
 end
end
local function reprise604(depth,director,rank,u)
 local skew=phrasing604[director][2]
 -- Outside and inside pairs answer in mirror. The derivative remains
 -- positive in path space even at the largest configured offset.
 if (rank==1 or rank==2) then skew=-skew end
 if depth<0 then return 1+depth*(u+skew*u*(1-u)) end
 return 1-depth*(1-u+skew*u*(1-u))
end
local function sourcePhases(path,sha,duration)
 pcm=pcm or V.require('DirectorPCMEvidence483');phrases=phrases or V.require('DirectorRecordingPhrases485')
 local a=pcm.tracks[path];local p=phrases[path]
 if not a or not p or a.sha256~=sha or p.sha~=sha or abs(a.duration-duration)>.06 or abs(p.duration-duration)>.06 then return nil end
 local bar=a.barSeconds;local breaks={};local last=-1
 local function mean(i,j,k)
  local sum,count=0,0;for x=i,j do local r=a.rows[x];if r then sum=sum+r[k];count=count+1 end end
  return count>0 and sum/count or nil
 end
 for i=3,#a.rows-2 do
  local t=(i-1)*bar
  local before,after=mean(i-2,i-1,1),mean(i,i+1,1)
  local rate0,rate1=mean(i-2,i-1,7),mean(i,i+1,7)
  local flux0,flux1=mean(i-2,i-1,5),mean(i,i+1,5)
  -- Require a sustained change, and independent rhythmic or quiet evidence.
  -- Both subsequent bars must be quiet relative to the prior mean.
  if before and after and before>=.28 and before-after>=.13 and after<=before*.66 and a.rows[i][1]<=before*.78 and a.rows[i+1][1]<=before*.78 and
    (rate1<=rate0*.73 or flux1<=flux0*.68 or mean(i,i+1,8)>=.20) and t>=last+bar*3 and t+bar*4<duration then
   local finish=min(duration,t+bar*2);local j=i+2
   while j<=#a.rows and a.rows[j][1]<before*.78 and (j-i)<12 do finish=min(duration,j*bar);j=j+1 end
   -- A terminal fade/outro must not become a breakdown. Require later
   -- sustained recovery to distinguish an internal withdrawal from the end.
   local recovery=false
   for k=j,min(#a.rows-2,i+16)do if mean(k,k+1,1)>=max(after+.10,before*.75) and a.rows[k][1]>=after+.05 and a.rows[k+1][1]>=after+.05 then recovery=true;break end end
   if recovery then
    breaks[#breaks+1]={start=max(0,t-min(bar*1.5,3.0)),arrival=t,finish=finish,kind='breakdown',source='sha_matched_sustained_bar_reduction_and_recovery',before=before,after=after};last=finish
   end
  end
 end
 -- Reconcile only the already qualified internal rests. Use the same
 -- boundaries in chapter planning, recovery handoff and physical withdrawal.
 local ok,index=pcall(V.require,'DirectorPCMTransitions606')
 local edit=ok and type(index)=='table' and index[sha]
 if edit and edit.path==path and type(edit.breaks)=='table' then
  for _,br in ipairs(breaks)do
   local pair=edit.breaks[floor(br.arrival*1000+.5)]
   if type(pair)=='table' then
    local on,off=pair[1],pair[2]
    if type(on)=='number' and type(off)=='number' and on>=0 and off<=duration and off-on>=bar*1.5 and
       abs(on-br.arrival)<=bar*.5+.00001 and abs(off-br.finish)<=bar*.5+.00001 then
     br.originalArrival606=br.arrival;br.originalFinish606=br.finish
     br.arrival=on;br.finish=off;br.start=max(0,on-min(bar*1.5,3));br.refined606=true
    end
   end
  end
 end
 local function lift(t)
  local i=floor(t/bar)+1
  if i<3 or i+2>#a.rows then return false end
  local low=min(mean(i-2,i-1,1),mean(i-1,i,1))
  local high=max(mean(i,i+1,1),mean(i+1,i+2,1))
  local sustained=max(min(a.rows[i][1],a.rows[i+1][1]),min(a.rows[i+1][1],a.rows[i+2][1]))
  return low>=.06 and high-low>=.12 and high>=low*1.30 and sustained>=low*1.15 and high>=.30
 end
 local function expand(t)
  for _,r in ipairs(p.rows)do if (r[1]=='expand' or r[1]=='reprise') and abs(r[4]-t)<=.08 and r[5]>=.55 then return true end end
  return false
 end
 return {bar=bar,breaks=breaks,lift=lift,expand=expand,pcm=a,phrase=p}
end
-- Registry stays separate from immutable production plan. Only source-owned aim.
function M.register(plan,evidence,clock)
 local cfg=plan and styles[plan.director]
 if not cfg or type(evidence)~='table' then return false end
 local import,ph,path,cues
 if plan.source=='cached_import_spectral_texture' then
  local reader=V.require('DirectorImportPerformance612')
  import=reader.get(evidence)
  if not import or plan.identity~=import.sha or plan.duration~=import.duration then return false end
  plan.import612=import
  ph=reader.phases(plan,import,cfg);path=import.file;cues=ph.main
 else
  if type(clock)~='table' or type(plan.identity)~='string' or #plan.identity~=64 or
    plan.identity~=evidence.sha or clock.sha~=plan.identity or plan.source~='original_stereo_pcm'
    or plan.grid~='existing_grid' or not pathFor(plan.identity) then return false end
  path=pathFor(plan.identity);ph=sourcePhases(path,plan.identity,plan.duration)
  if not ph then return false end
  local major,accents={},{}
  cues={}
 -- Two-pass scheduling: low-priority accents cannot occupy the approach to
 -- an already measured, corroborated drop. All arrivals keep original time.
 for _,b in ipairs(plan.blocks)do
  for _,h in ipairs(plan.recordedHits489 or {})do
   local t,strength=h[1],h[3]
   if t>=b.start and t<b.finish and (h[2]=='hit' or h[2]=='lift') and
     (corrected(path,t) or strength>=.72 or h==b.peak and strength>=.48) then
    local drop=h[2]=='lift' and ph.lift(t) and (corrected(path,t) or ph.expand(t) or strength>=.80)
    local prep=drop and min(cfg.prep+2.4,ph.bar*4) or min(1.4,ph.bar*.8)
    local finish=min(plan.duration,t+(drop and cfg.release or min(.95,ph.bar*.55)))
    if finish>=t+.35 then
     local c={id='arrival:'..b.index..':'..string.format('%.6f',t),start=max(0,t-prep),arrival=t,settle=t-min(.18,ph.bar*.10),holdUntil=t+.001,finish=finish,block=b.index,strength=strength,kind=h[2],corrected=corrected(path,t),lead=b.lead-1,phase=drop and 'drop' or 'accent',bar=ph.bar}
     local list=drop and major or accents;list[#list+1]=c
    end
   end
  end
 end
 local function earlier(a,b)return a.arrival<b.arrival end
 table.sort(major,earlier);table.sort(accents,earlier)
 local prevEnd=-1
 for _,c in ipairs(major)do
  c.start=max(c.start,prevEnd)
  if c.arrival-c.start>=1.25 then cues[#cues+1]=c;prevEnd=c.finish end
 end
 -- Accents are subordinate: no truncation of a major's committed lead or
 -- follow-through. Preserve an accent only if its complete window fits.
 local lastAccent=-1
 for _,c in ipairs(accents)do
  local overlaps=false
  for _,d in ipairs(cues)do if d.phase=='drop' and c.start<d.finish and c.finish>d.start then overlaps=true;break end end
  c.start=max(c.start,lastAccent)
  if not overlaps and c.arrival-c.start>=.45 then cues[#cues+1]=c;lastAccent=c.finish end
 end
 table.sort(cues,earlier)
 end
 -- Resolve the entire payoff geometry from its arrival scene, not the scene
 -- crossed by the release envelope. One spatial sentence survives every boundary.
 local function place(c)
  for _,s in ipairs(plan.scenes)do if c.arrival>=s.start and c.arrival<s.finish then
   local root=s.recursFrom and plan.scenes[s.recursFrom] or s
   c.axis=(hash(plan.identity..':'..plan.director..':'..root.motif)%8)*pi/4;c.look=cfg.look;c.root=root.index;break
  end end
 end
 for _,c in ipairs(cues)do place(c) end
 local chapters
 local drops={}
 if import then
  for _,c in ipairs(ph.soft)do place(c);c.build575=Chapters.importBuild612(c,plan.director) end
  for _,c in ipairs(cues)do c.build575=Chapters.importBuild612(c,plan.director) end
  chapters=V.require('DirectorImportPerformance612').chapters(plan,ph)
 else
 chapters=Chapters.compile(plan,ph.pcm,ph.phrase,cues,ph.breaks)
 -- Compile once, not per-render/per-fixture. Use only matching evidence.
 local spectral=V.require('DirectorParallelSpectralAtlas528')
 local waves=V.require('DirectorWaveformAtlas808')
 local band=spectral and spectral.tracks and spectral.tracks[path]
 local wave=waves and waves.tracks and waves.tracks[path]
 for _,c in ipairs(cues)do if c.phase=='drop' then
  c.build575=Chapters.compileBuild575(c,ph.pcm,band,wave,waves and waves.binsPerSecond,plan.director)
 end end

 -- The drop is a complete movement sentence, not just the first hit.
 -- Keep the original cue finish for all optical / special-effect consumers.
 -- The extra motion lease yields to the next major buildup or withdrawal.
 for _,c in ipairs(cues)do if c.phase=='drop' then drops[#drops+1]=c end end
 for i,c in ipairs(drops)do
  local finish=min(plan.duration,c.arrival+c.bar*2,drops[i+1] and drops[i+1].start or plan.duration)
  for _,v in ipairs(ph.breaks)do if v.start>c.arrival and v.start<finish then finish=v.start end end
  c.followFinish=max(c.finish,finish)
 end
 end
 local function earlier(a,b)return a.arrival<b.arrival end
 -- Choose a non-overlapping flash reservation score from the actual drops.
 -- The 330ms maximum display lag is included in the 24s conflict distance.
 -- Stronger corrected arrivals win; ties prefer earlier source time.
 local priority={};for _,c in ipairs(drops)do priority[#priority+1]=c end
 table.sort(priority,function(a,b)if a.strength==b.strength then return a.arrival<b.arrival end;return a.strength>b.strength end)
 local reserved={}
 for _,c in ipairs(priority)do
  local conflict=false;for _,v in ipairs(reserved)do if abs(c.arrival-v.arrival)<24.33 then conflict=true;break end end
  if not conflict then reserved[#reserved+1]=c end
 end
 table.sort(reserved,earlier)
 local book={import612=import,gentle607=ph.soft,flashReserved571=reserved,chapters=chapters,sceneScores={},sha=plan.identity,path=path,director=plan.director,duration=plan.duration,cues=cues,breaks=ph.breaks,bar=ph.bar,cfg=cfg}
 for _,s in ipairs(plan.scenes)do
  local root=s.recursFrom and plan.scenes[s.recursFrom] or s
  local axis=(hash(plan.identity..':'..plan.director..':'..root.motif)%8)*pi/4
  registered[s]={book=book,index=s.index,block=s.block,start=s.start,finish=s.finish,axis=axis,look=shape(root,cfg),lead=s.lead-1,action=s.action,energy=s.energy,confidence=s.confidence,root=root.index}
  book.sceneScores[s.index]=registered[s]
 end
 if not import then scoreReprises604(plan,book) end
 Programme606.attach(book)
 Dynamics607.attach(book,plan)
 Form608.attach(book,plan)
 if Phrasing610.attach then Phrasing610.attach(book,plan) end
 Programme606.link609(book)
 LightDirection.attach(book,plan)
 return true
end
function M.buildReview575(c,t,rank)return Chapters.buildAt575(c,t,rank) end
-- Share the compiled event identity with the existing optical mixer only.
local function belongs612(b,tr)
 if type(tr)~='table' then return false end
 if b.import612 then return V.require('DirectorImportPerformance612').matches(b.import612,tr) end
 if tr.custom then
  local C=V.require('CustomMusic')
  if not C.match612 then return false end
  local file,sha=C.match612(tr)
  return file==b.path and sha==b.sha
 end
 return tr.file==b.path
end
local function source612(b,f,e,tr)
 if type(e)~='table' or e.sha~=b.sha or e.director~=b.director or not belongs612(b,tr) then return false end
 if b.import612 then
  return e.source=='measured_import_events_612' and e.import612==b.import612 and e.path==b.path and
   f.grid==(b.import612.verified and 'existing_grid' or 'source_seconds_only')
 end
 return e.source=='recording_spectral_events_499' and f.grid=='existing_grid'
end
-- Read timing only. Never open a laser bus to let existing washes follow a cue.
function M.lightBook1180(f,s)
 local r=registered[f.scene]
 if r and source612(r.book,f,f.eventScore499,s.track) then return r.book end
end
function M.stage608(s,frame,get,amount,craft)
 local r=registered[frame.scene]
 if r and belongs612(r.book,s.track) then
  Stage608.assign(r.book,r,s,frame,get,amount,craft,Dynamics607,Solo607)
 end
end
function M.review(plan)
 local r=plan and plan.scenes and registered[plan.scenes[1]]
 return r and r.book.cues or nil
end
function M.concertBook(plan)
 local r=plan and plan.scenes and registered[plan.scenes[1]]
 return r and r.book
end
function M.phaseReview(plan)
 local r=plan and plan.scenes and registered[plan.scenes[1]]
 return r and r.book.breaks or nil
end
function M.chapterReview(plan)
 local r=plan and plan.scenes and registered[plan.scenes[1]]
 return r and r.book.chapters or nil
end
-- Commands are wide until the final preparation window, then start opening
-- at the actual arrival. Zero common-focus dwell after the hit.
function M.envelope(c,t,rank)
 if not c or c.phase~='drop' then return 0 end
 if t<c.arrival then
  if c.gentle607 then
   local u=cap((t-c.start)/(c.settle-c.start),0,1)
   return smooth(u)^1.15
  end
  local compression=Chapters.sample589(c,t,rank,true)
  if compression then return compression end
  local u=cap((t-c.start)/max(.01,(c.settle or c.arrival)-c.start),0,1)
  -- Gradual approach; the near-focus portion is short, not a multi-bar hold.
  return smooth(u)^1.35
 end
 local opening=min(c.finish-c.arrival,cap((c.bar or 2)*.34,.44,.72))
 if c.gentle607 then
  local u=cap((t-c.arrival)/opening,0,1)
  return 1-smooth(u)
 end
 local u=cap((t-c.arrival)/max(.01,opening),0,1)
 -- Fast attack and decelerating expansion. Hold the opened silhouette
 -- for the remaining payoff rather than spending its entire duration opening.
 return (1-u)^2
end
local flags={'manualLaserOff','livingHardOff','fakeDrop','playerMusicSilence','raveBlackout','livingAuthoredPriority','livingAuthoredProfile','authoredOwnsMovement','authoredOwnsLaserStructures','authoredOwnsBlackout','manualMovementLock','manualFixtureMovementLock','lightingManualMovementLock','manualLaserPatternLock','battleShowSuppressLasers','manualBridgeDark504','manualBridgeTransition504','transitionChoreography','djTransition','userEventOverride','directorPublishedCueOwns485'}
local function permit(f,t,get,pattern)
 if type(f)~='table' or type(get)~='function' or pattern~='auto' or f.decoderQualified577~=true or f.decoderAuthority576~='source' or f.directorSharedConductor~=true or f.laserDirectorAuthority~=true then return false,'source' end
 if get('raveEnabled')~='on' or get('raveShowType')~='director' or get('raveMovementEnergy')~='authored' or (get('raveLaserPattern')~='mixed' and get('raveLaserPattern')~='auto') or (tonumber(get('raveLasers'))or 0)<=0 then return false,'settings' end
 if (tonumber(get('raveMusicalStorytelling'))or 0)<=0 or (tonumber(get('raveLaserChoreography'))or 0)<=0 then return false,'motion_off' end
 for _,k in ipairs(flags)do if f[k]==true then return false,k end end
 local own=f.executionOwnerMovement
 if own=='manual' or own=='user' or own=='authored' or own=='safety' then return false,'movement_owner' end
 local stage=f.directorSharedStage;local intent=f.lightingIntent
 if f.raveEnabled==false or n(f.laserBusGate,0)<=.001 or n(f.blackout,0)>=.68 or n(f.lightingPreDropBlackout,0)>=.82 or n(f.executionSafetyPriority,0)>=100 or n(f.authoredCuePulse,0)>.001 or f.executionPrepositionState=='dark_move' or stage=='blackout' or stage=='finale_blackout' or stage=='fake_drop' or intent=='blackout' or intent=='finale_blackout' then return false,'dark_or_protected' end
 local solo=f.directorMelodicCue528
 if type(solo)=='table' and t>=n(solo.start,1e9) and t<n(solo.finish,-1) then return false,'authored_solo' end
 return true
end
-- Reserve a known future major arrival before a lesser legacy accent can
-- spend its existing cooldown. This is a veto only, never flash proof.
function M.flashReservation571(f,t,get,pattern)
 if type(f)~='table' or not finite(t) or type(get)~='function' or pattern~='auto' or f.decoderQualified577~=true or f.decoderAuthority576~='source' or f.directorSharedConductor~=true or f.laserDirectorAuthority~=true then return nil end
 if get('raveEnabled')~='on' or get('raveShowType')~='director' or get('raveMovementEnergy')~='authored' or get('raveFocalSpectacles')=='off' or get('raveProMaster')=='off' or get('ravePro_audience_blinders')=='off' or get('raveStrobe')=='off' or get('raveFlashSafety')~='standard' or (tonumber(get('raveLasers'))or 0)<=0 or (tonumber(get('raveMusicalStorytelling'))or 0)<=0 or (tonumber(get('raveLaserChoreography'))or 0)<=0 then return nil end
 if f.manualLaserOff or f.livingAuthoredPriority or f.authoredOwnsMovement or f.userEventOverride or f.manualMovementLock or f.manualFixtureMovementLock or f.lightingManualMovementLock or f.manualLaserPatternLock then return nil end
 local owner=f.executionOwnerMovement
 if owner=='manual' or owner=='user' or owner=='authored' or owner=='safety' then return nil end
 local frame=f.directorProduction488;local s=frame and registered[frame.scene];local b=s and s.book;local eb=frame and frame.eventScore499
 if not b or frame.planId~=b.sha..':'..b.director or frame.sourceClock~='original_song_seconds' or frame.grid~='existing_grid' or abs(n(frame.time,-100)-t)>.08 or t<s.start or t>=s.finish or type(eb)~='table' or eb.sha~=b.sha or eb.director~=b.director or eb.source~='recording_spectral_events_499' or type(f.track)~='table' or f.track.file~=b.path or f.serial==nil then return nil end
 for _,c in ipairs(b.flashReserved571 or {})do
  if c.arrival>=t-.33 and c.arrival<=t+24.33 then
   return {proof='registered_drop_reservation_571',sourceClock='original_song_seconds',time=t,arrival=c.arrival,recording=b.path,serial=f.serial,id=c.id}
  end
 end
end
-- Current map dimensions and the already installed physical rig anchor are
-- read once per map/song. Stage origin never samples camera or current eye.
local stage,heads,lastSerial,nextReap=nil,{},nil,0
local focusLock
local tailReason571
function M.tailAudit571()return tailReason571 end
local WS
local generation,lastTime,active=0,nil,false
local function deny(why)
 if active then generation=generation+1;heads={};active=false end
 if focusLock then focusLock.followSeen=nil;focusLock.approachSeen=nil;focusLock.followWitness=nil;focusLock.tailInvalid=true;tailReason571="deny:"..tostring(why) end
 return nil,why
end
-- Select a SINGLE shared group of one to three points from the unpadded
-- native camera view. Camera is used only at cue admission. The returned
-- coordinates are ordinary world points, never eye-relative motor targets.
local terrain1175
local sample1175={}
-- Sample only at commitment, never in the head loop. Preserve an original
-- fallback when the world column provider is absent or all paths are busy.
local function clear1175(p,v,ox,oz)
 if not terrain1175 then return true end
 for j=1,5 do
  local u=j*.18
  local ok,a=pcall(terrain1175,v.ex+ox+(p.x-v.ex)*u,v.ez+oz+(p.z-v.ez)*u,sample1175)
  if ok and a and a.valid and (a.solid or a.roof or a.canopy) and
    (a.groundY or 0)+2>v.ey+(p.y-v.ey)*u then return false end
 end
 return true
end
function M.selectFocuses(st,c,view,cfg,ox,oz,cloud)
 local fallback,probes=nil,0
 if ox and oz and terrain1175==nil then
  local ok,F=pcall(V.require,'FlatWorldInteraction')
  terrain1175=ok and F and F.visualSurfaceAt or false
 end
 if not (st and c and view and view.valid and finite(view.halfX) and finite(view.halfY)) then return {} end
 for _,k in ipairs({'ex','ey','ez','fx','fy','fz','rx','ry','rz','ux','uy','uz'})do if not finite(view[k]) then return {} end end
 if view.halfX<=0 or view.halfY<=0 or view.halfX>=pi/2 or view.halfY>=pi/2 then return {} end
 local hx,hy=math.tan(view.halfX),math.tan(view.halfY)
 if hx<=0 or hy<=0 then return {} end
 local role=c.dramaticRole or 'drop'
 local wanted=1
 if role=='climax' or role=='finale' then wanted=3
 elseif role=='secondary_drop' or (c.strength or 0)>=.90 then wanted=2 end
 -- Sparse styles deliberately retain one/two spots even for a major moment.
 if cfg.cohort<=2 then wanted=min(wanted,2) end
 local function point(depth,screenX,screenY)
  local u,v=depth*hx*screenX,depth*hy*screenY
  local x=view.ex+view.fx*depth+view.rx*u+view.ux*v
  local y=cap(view.ey+view.fy*depth+view.ry*u+view.uy*v,st.y+4,st.y+min(42,cfg.high))
  local z=view.ez+view.fz*depth+view.rz*u+view.uz*v
  if x<8 or z<8 or x>st.maxX or z>st.maxZ then return nil end
  local dx,dy,dz=x-view.ex,y-view.ey,z-view.ez
  local d=dx*view.fx+dy*view.fy+dz*view.fz
  local px=dx*view.rx+dy*view.ry+dz*view.rz
  local py=dx*view.ux+dy*view.uy+dz*view.uz
  -- Deliberately tighter than the visible frustum; never use the 15deg
  -- rendering guard band to qualify a focal point as visible.
  if d<20 or abs(px)>d*hx*.72 or abs(py)>d*hy*.70 then return nil end
  return {x=x,y=y,z=z}
 end
 local depths={104,144,72,184,48,224,32,264}
 for count=wanted,1,-1 do
  for _,depth in ipairs(depths)do
   -- Prefer a clear upper-middle silhouette in a near-horizontal view;
   -- overhead views retain their original centered placement.
   local vertical=abs(view.fy)<.55 and (cloud and {.12,.26,0,-.12} or {.26,.12,0,-.12}) or {0}
   for _,v in ipairs(vertical)do
   local points={};local good=true
   for i=1,count do
    local u=count==1 and 0 or ((i-1)/(count-1)-.5)*.76
    local p=point(depth,u,v)
    if not p then good=false;break end
    for _,other in ipairs(points)do if (p.x-other.x)^2+(p.z-other.z)^2+(p.y-other.y)^2<24^2 then good=false;break end end
    if not good then break end;points[#points+1]=p
   end
   if good and #points==count then
    if not (ox and oz and terrain1175) then return points end
    fallback=fallback or points
    local clear=true
    for j=1,count do if not clear1175(points[j],view,ox,oz) then clear=false;break end end
    if clear then return points end
    probes=probes+1;if probes>=4 then return fallback end
   end
   end
  end
 end
 return fallback or {} -- no proven visible location, no convergence
end
-- Stable deterministic selection: only existing shared points qualify; no
-- reach-clamped substitute is permitted to become a fourth focal point.
-- Approximate concurrent pan/reach/tilt travel in source seconds. This
-- ranks available sites, never overrides the existing real motor limits.
local function travelTo(p,sx,sy,sz,bx,by,bz)
 local dx,dz=p.x-sx,p.z-sz;local ox,oz=bx-sx,bz-sz
 local r,base=sqrt(dx*dx+dz*dz),sqrt(ox*ox+oz*oz)
 local ang=base>3 and math.acos(cap((dx*ox+dz*oz)/max(.01,r*base),-1,1)) or 0
 return max(ang/2.0,abs(r-base)/45,abs(p.y-by)/14)+.22
end
function M.pickFocus(points,sx,sy,sz,ground,rank,ix,iz,bx,by,bz)
 local count=#points;if count==0 then return nil end
 local first=(hash(tostring(ix)..':'..tostring(iz)..':'..rank)%count)+1
 local best,score,bestTravel
 for j=0,count-1 do
  local i=(first+j-1)%count+1;local p=points[i]
  local d=(p.x-sx)^2+(p.z-sz)^2
  if d>=12^2 and d<=320^2 and sy-p.y>=12 and p.y>=ground+.5 then
   if not (finite(bx) and finite(by) and finite(bz)) then return i end
   local travel=travelTo(p,sx,sy,sz,bx,by,bz)
   local cost=travel+j*.08 -- distribute near-ties, prefer feasible paths
   if not score or cost<score then best,score,bestTravel=i,cost,travel end
  end
 end
 return best,bestTravel
end
-- Motor-lag compensation for the preparation command only. The actual
-- musical arrival and release clock are never shifted. A finite lead
-- reduces late settling, without requesting a long parked convergence.
function M.approachCompression(c,t,travel,rank)
 if t>=c.arrival then return M.envelope(c,t) end
 local lead=cap(.22+.24*n(travel,0),.22,.96)
 local entry=smooth((t-c.start)/.65)
 return M.envelope(c,min(c.settle,t+lead*entry),rank)
end

local function witnessValid569(w,f,t,serial)
 return type(w)=='table' and w.source~=nil and w.serial==serial and type(f.track)=='table' and
   w.recording==(f.track.show or f.track.file or f.track.id) and finite(w.epoch) and finite(w.wall) and
   finite(w.t) and abs(w.t-t)<=.08
end
local function witnessLink569(a,b)
 if not a or not b or a.source~=b.source or a.serial~=b.serial or a.recording~=b.recording or a.epoch~=b.epoch then return false end
 local dt,dw=b.t-a.t,b.wall-a.wall
 -- Same-clock repeated render passes are legal; actual source/wall continuity
 -- must also hold when the source has advanced. A 750ms gap is a hard limit.
 return dt>=-.001 and dt<=.75 and dw>=0 and dw<=.75 and abs(dt-dw)<=.12
end
-- For movement only, use the coherent source snapshot sampled alongside
-- the festival frame. Require current live transport continuity. Never use
-- this older snapshot to authorize a flash or new effect.
function M.movementWitness571(f,t,fresh,serial)
 local snap=type(f)=='table' and f.dropMovementWitness571
 if not witnessValid569(snap,f,t,serial) or type(fresh)~='table' or not finite(fresh.t) or not finite(fresh.wall) or not witnessLink569(snap,fresh) or fresh.wall-snap.wall>.25 then return fresh end
 return snap
end
-- A recorded attack already owns the light. It can also coincide with the
-- opening of an existing movement. Keep the motion key and opening clocks
-- only for that precise attack. Never clear a production veto or write a
-- new source event, gate, release, flash, or optical lease.
local Attacks1176
local function concurrentMotion1176(f,frame,b,t,cue)
 local clock=f.sourceImpactPlan487
 if not clock or type(clock)~='table' or clock.sha~=b.sha or type(clock.rows)~='table'
    or f.sourceImpactDigest486 and f.sourceImpactDigest486~=b.sha
    or f.directorEventImpact804 or f.directorEventPrepare804 or f.paused
    or f.manualFixtureLock or f.authoredOwnsFixture or f.manualDimmerLock or f.manualFixtureDimmerLock
    or f.authoredOwnsBrightness or f.directorDarkPrepositionIntent717
    or not finite(f.sourceImpactTime486) or not finite(f.sourceImpactEnvelope486)
    or f.sourceImpactEnvelope486<=.001 or n(f.lightingDropRelease,0)>f.sourceImpactEnvelope486+.000001 then return end
 local c=cue or Dynamics607.at(b,t)
 if not c or not c.rhythm1175 and not c.return1175 then return end
 local movement=c.return1175 or c
 if movement.phase~='drop' or movement.manual1175 or t<movement.start or t>=movement.finish
    or c.return1175 and (movement.pair1175~=c.id or movement.arrival~=c.arrival) then return end
 local kind=f.sourceImpactKind486
 if kind~='lift' and kind~='hit' or not c.gentle607 and c.kind~=kind then return end
 -- Compiled accents are exact. A measured, unpaired soft gesture or an
 -- imported analysis can quantize the same onset up to 30 ms apart.
 local tolerance=(b.import612 or c.gentle607) and .030001 or .000001
 if abs(c.arrival-f.sourceImpactTime486)>tolerance then return end
 Attacks1176=Attacks1176 or V.require('DirectorRecordedAttacks486')
 local row,env=Attacks1176.at(clock,frame.time)
 if row and row[1]==f.sourceImpactTime486 and row[2]==kind and abs(env-f.sourceImpactEnvelope486)<.000001 then
  return movement
 end
end
local clock1178=0
function M.prepare(f,t,get,pattern,map,mapId,rigX,rigZ,ground,serial,rigId,view,witness)
 if type(f)=='table' then f.directorLead606=nil;f.importMove612=nil end
 local ok,why=permit(f,t,get,pattern);if not ok then return deny(why) end
 local frame=f.directorProduction488;local s=frame and registered[frame.scene];local b=s and s.book;local eb=frame and frame.eventScore499
 if not b or frame.planId~=b.sha..':'..b.director or frame.sourceClock~='original_song_seconds' or not finite(t) or abs(n(frame.time,-100)-t)>.08 or t<s.start or t>=s.finish or not source612(b,frame,eb,f.track) then return deny('recording') end
 -- A previous call may leave the *inferred* sparse count on the festival
 -- scratch. Only a verified, active replacement gesture can displace it.
 local legacy612=b.import612 and f.directorSharedSectionProof799=='legacy_timeline_unverified'
   and not frame.blocked and not f.paused and frame.applied and f.serial==serial
   and not f.manualDimmerLock and not f.manualFixtureDimmerLock and not f.authoredOwnsBrightness
   and not f.directorDarkPrepositionIntent717 and not f.userEventOverride
 if f.directorSparseSolo617 and not legacy612 then return deny('sparse_solo') end
 if type(map)~='table' or tostring(map.id or '')~=tostring(mapId or '') or tostring(mapId or '')=='' then return deny('map') end
 local w,h=tonumber(map.widthCells),tonumber(map.heightCells)
 if (not w or w<=0) and type(map.def)=='table' then w=(tonumber(map.def.width)or 0)*2 end
 if (not h or h<=0) and type(map.def)=='table' then h=(tonumber(map.def.height)or 0)*2 end
 if not w or not h or w<3 or h<3 or not finite(ground) then return deny('map_dimensions') end
 local key=tostring(serial)..':'..tostring(mapId)..':'..b.sha..':'..b.director
 if lastSerial~=key then stage=nil;heads={};lastSerial=key;nextReap=0;lastTime=nil;generation=generation+1;active=false end
 if not stage then
  -- Use the existing fixed rig site only when it has an event identity;
  -- otherwise use actual map dimensions, never a player-based fallback.
  local X,Z=w*8,h*8
  if rigId and finite(rigX) and finite(rigZ) then X,Z=rigX,rigZ end
  X,Z=cap(X,24,w*16-24),cap(Z,24,h*16-24)
  stage={x=X,z=Z,y=ground,rx=max(8,min(240,w*16*.43)),rz=max(8,min(240,h*16*.43)),maxX=w*16-8,maxZ=h*16-8}
 end
 if t>=nextReap then nextReap=t+8;for x,col in pairs(heads)do for z,p in pairs(col)do if t-p.seen>30 then col[z]=nil end end;if not next(col)then heads[x]=nil end end end
 -- Canonical origin only; never assume an unknown map is connected.
 if not WS then local ok,v=pcall(V.require,'WeatherWorldSpace');if ok then WS=v end end
 local ox,oz
 if WS and WS.knownOrigin then ox,oz=WS.knownOrigin(mapId) end
 local cue,follow
 local witnessOk=witnessValid569(witness,f,t,serial)
 if focusLock and focusLock.followWitness and (not witnessOk or not witnessLink569(focusLock.followWitness,witness)) then
  tailReason571=not witnessOk and "witness_invalid" or string.format("witness_link dt=%.4f dw=%.4f epoch=%s",witness.t-focusLock.followWitness.t,witness.wall-focusLock.followWitness.wall,tostring(witness.epoch==focusLock.followWitness.epoch))
  focusLock.followSeen=nil;focusLock.approachSeen=nil;focusLock.followWitness=nil;focusLock.tailInvalid=true
 end
 if get('raveFocalSpectacles')~='off' then for _,c in ipairs(b.cues)do if t>=c.start and t<c.finish then cue=c;break end end end
 if (not cue or cue.phase~='drop') and (n(f.blackout,0)>=.20 or n(f.lightingPreDropBlackout,0)>=.20) then return deny('dark_or_protected') end
 -- Require a continuous, observed preparation AND release. A seek into a
 -- later bar, a new recording/map, or a denied frame cannot start a tail.
 local scope=tostring(serial)..':'..b.sha..':'..b.director
 if (not cue or cue.phase~='drop') and get('raveFocalSpectacles')~='off' and active and
    focusLock and focusLock.scope==scope and focusLock.map==tostring(mapId) and
    not focusLock.tailInvalid and witnessOk and focusLock.followSeen and lastTime and t>=lastTime-.001 and t-lastTime<=.75 and
    t>=focusLock.followSeen-.001 and t-focusLock.followSeen<=.75 then
  for _,d in ipairs(b.cues)do
   if d.phase=='drop' and d.id==focusLock.id and t>=d.finish and t<(d.followFinish or d.finish) then follow=d;cue=nil;break end
  end
 end
 local withdrawal
 if not follow and (not cue or cue.phase~='drop') then for _,v in ipairs(b.breaks)do if t>=v.start and t<v.finish then withdrawal=v;break end end end
 local concurrent
 if frame.blocked=='existing_source_hit_authority' and not follow and not withdrawal
    and get('raveFocalSpectacles')~='off' then
  concurrent=concurrentMotion1176(f,frame,b,t,cue)
 end
 if not follow and not cue and not withdrawal and (s.confidence<.55 or s.energy<.12 or not concurrent and (n(f.sourceImpactEnvelope486,0)>.001 or n(f.directorEventImpact804,0)>.001 or n(f.lightingDropRelease,0)>.001)) then return deny('ordinary_reserve') end
 local phase=follow and 'drop_followthrough' or cue and cue.phase=='drop' and (t<cue.arrival and 'pre_drop' or 'drop_release') or withdrawal and (t<withdrawal.arrival and 'pre_breakdown' or 'breakdown') or cue and 'accent' or (s.action=='establish' and 'intro' or s.action=='resolve' and 'outro' or s.action=='open' and 'build' or s.action=='reprise' and 'reprise' or 'groove')
 if not follow and not cue and not withdrawal and phase~='intro' and phase~='outro' then
  local lastDrop,lastBreak
  for _,v in ipairs(b.cues)do if v.phase=='drop' and v.finish<=t then lastDrop=v.finish end end
  for _,v in ipairs(b.breaks)do if v.finish<=t then lastBreak=v.finish end end
  if lastDrop and t-lastDrop<b.bar*2 and (not lastBreak or lastDrop>lastBreak) then phase='post_drop'
  elseif lastBreak and t-lastBreak<b.bar*2 and (not lastDrop or lastBreak>lastDrop) and s.energy>=.22 then phase='rebuild' end
 end
 if lastTime and (t<lastTime-.001 or t-lastTime>1.5) then
  heads={};generation=generation+1
  if focusLock then focusLock.followSeen=nil;focusLock.approachSeen=nil end
  -- A forward frame stall must not choose a different set of focal points.
  -- A backwards seek may start a new performance of the cue.
  if t<lastTime-.001 then focusLock=nil end
 end
 lastTime=t;active=true
 local level=min(tonumber(get('raveMusicalStorytelling')),tonumber(get('raveLaserChoreography')))/100
 local chapter=Chapters.at(b.chapters,t,follow and 'post_drop' or phase,cue,withdrawal)
 -- One qualified spectral-gesture sample per frame, subordinate to the
 -- committed chapter. No note/brightness/flash authority, and never during
 -- a drop, withdrawal, protected impact or unqualified low-energy passage.
 -- A soft return borrows only the movement plan. Never put a synthetic
 -- hit on the effects bus, reserve a flash or override a score owner.
 local gentle607
 if b.gentle607 and not cue and not follow and not withdrawal and (not frame.blocked or concurrent)
    and chapter and chapter.phase~='outro' and chapter.phase~='pre_finale'
    and not f.directorEventImpact804 and eb.path==b.path and level>0
    and get('raveFocalSpectacles')~='off' then
  gentle607=concurrent or Dynamics607.at(b,t)
 end
 if concurrent and not cue and not gentle607 then return deny('ordinary_reserve') end
 -- A paired accent retains its independent optical owner. No extra hit.
 if cue and cue.return1175 and not withdrawal and not follow and (not frame.blocked or concurrent==cue.return1175)
    and level>0 and chapter and chapter.phase~='outro' and chapter.phase~='pre_finale'
    and not f.directorEventImpact804 and eb.path==b.path and get('raveFocalSpectacles')~='off' then
  gentle607=cue.return1175;cue=nil
 end
 local ensemble,lead606,yaw606,lift606,solo607,clear608,reply608,soloName616
 if not follow and not cue and not withdrawal and chapter and chapter.phase~='outro' and
    chapter.phase~='pre_finale' and chapter.phase~='pre_build' and
    type(eb.parts)=='table' and type(eb.roles)=='table' and type(eb.phrasing500)=='table' then
  -- The gentle motor owns every aim on this lease. Its target path
  -- cannot read the ordinary ensemble, even during a late handover.
  if not gentle607 then ensemble=Performance.sample(eb,t,1,false,false,true) end
  if not gentle607 and (phase=='groove' or phase=='rebuild' or phase=='reprise' or phase=='build')
     and eb.path==b.path and not frame.blocked then
   if not b.import612 then
    Lead606=Lead606 or V.require('DirectorVoicePhraseScore532')
    lead606,yaw606,lift606=Lead606.lead606(b.path,b.sha,t,b.director)
   end
   -- Long-form voice takes over only the existing lead. Blend the older
   -- line at both ends so the melodic handoff survives a seek or a restart.
   local pan,lift,blend
   solo607,pan,lift,blend,clear608,reply608,soloName616=Solo607.at(b,t,get('raveFocalSpectacles')~='off')
   if solo607 then
    yaw606=mix(yaw606 or 0,pan,blend)
    lift606=mix(lift606 or 0,lift,blend)
    lead606=solo607
   end
   if lead606 then
    -- Sparse allocation follows prepare() in CinematicAtmos. Offer that
    -- existing owner the same contour without nominating or lighting a head.
    f.directorLead606=lead606
    f.leadTime606=t
    f.leadYaw606=yaw606*cap(level,0,1)
    f.leadLift606=lift606*cap(level,0,1)
   end
  end
 end
 -- Keep the world-space points for the full cue across render calls, scene
 -- boundaries and camera rotations. No late camera chase or region fallback.
 local focuses
 local movementCue=follow or (cue and cue.phase=='drop' and cue) or gentle607
 if movementCue then
  local scope=tostring(serial)..':'..b.sha..':'..b.director
  if not focusLock or focusLock.id~=movementCue.id or focusLock.scope~=scope then
   tailReason571="new_cue";focusLock={id=movementCue.id,scope=scope,map=tostring(mapId),ox=ox,oz=oz,points={}}
  end
  -- An invalid early view is not an actual commitment. Retry only before
  -- the final approach, never move an already committed focal group.
  if #focusLock.points==0 and t<=movementCue.arrival-1.25 then
   local points=M.selectFocuses(stage,movementCue,view,b.cfg,ox,oz,(tonumber(get('cloudBank1Amount')) or 0)>115 and get('cloudBank1Enabled')~='off')
   if #points>0 then focusLock.map=tostring(mapId);focusLock.ox=ox;focusLock.oz=oz;focusLock.points=points;focusLock.right={x=view.rx,z=view.rz};focusLock.view={valid=true,ex=view.ex,ey=view.ey,ez=view.ez,fx=view.fx,fy=view.fy,fz=view.fz,rx=view.rx,ry=view.ry,rz=view.rz,ux=view.ux,uy=view.uy,uz=view.uz,halfX=view.halfX,halfY=view.halfY} end
  end
  if #focusLock.points>0 and witnessOk and not focusLock.tailInvalid and not follow and t<movementCue.arrival and t>=movementCue.arrival-1.4 then
   focusLock.followWitness=witness
   focusLock.approachSeen=t
  elseif #focusLock.points>0 and witnessOk and not focusLock.tailInvalid and not follow and t>=movementCue.arrival and t<=movementCue.arrival+.75 and
      focusLock.approachSeen and movementCue.arrival-focusLock.approachSeen<=1.4 and t-focusLock.approachSeen<=.75 then
   focusLock.followSeen=t;focusLock.followWitness=witness;tailReason571="release_witnessed"
  elseif witnessOk and not focusLock.tailInvalid and focusLock.followSeen and t>=focusLock.followSeen and t-focusLock.followSeen<=.75 then
   focusLock.followSeen=t;focusLock.followWitness=witness
  end
  if focusLock.map==tostring(mapId) then focuses=focusLock.points
  elseif finite(focusLock.ox) and finite(focusLock.oz) and finite(ox) and finite(oz) then
   focuses={};for i,p in ipairs(focusLock.points)do focuses[i]={x=p.x+focusLock.ox-ox,y=p.y,z=p.z+focusLock.oz-oz}end
  else focuses={} end -- unknown seam: never invent a second group mid-cue
 end
 local releaseView=focuses and focusLock and focusLock.view
 if releaseView and focusLock.map~=tostring(mapId) then
  if finite(ox) and finite(oz) and finite(focusLock.ox) and finite(focusLock.oz) then
   local r={};for k,v in pairs(releaseView)do r[k]=v end;r.ex=r.ex+focusLock.ox-ox;r.ez=r.ez+focusLock.oz-oz;releaseView=r
  else releaseView=nil end
 end
 local motionScore=s
 if chapter and (b.import612 or chapter.row.source=='sha_matched_recording_phrase') and not follow and not cue and not withdrawal then
  local root=b.sceneScores[chapter.row.rootScene]
  if root then motionScore=root end
 end
 -- A neutral phrase gap can span several independently scored scenes.
 -- Its pose comes from the current scene, so begin the usual handover
 -- from the real head pose on each such change. Matched phrase roots
 -- and the keys of all event-owned movements keep their commitments.
 local gapScene=chapter and chapter.row.source=='unclassified_phrase_gap' and chapter.row.scene~=s.index
 local travel606=s.handover606 and Programme606.handover(b,t) or 1
 -- The contour rides this continuous base. Removing it at solo edges would snap every bank.
 local phrasing606=s.drive606 and travel606>0 and not follow and not cue and not withdrawal and not frame.blocked
     and (phase=='groove' or phase=='reprise' or phase=='build') and chapter
     and chapter.phase~='pre_build' and chapter.phase~='pre_finale' and chapter.phase~='outro'
     and not f.directorMelodicCue528 and eb.path==b.path
 -- The first four array slots are mutually exclusive. They carry the
 -- opening clocks on a release or XYZ displacement in a regular phrase.
 clock1178=clock1178+1
 local q={false,false,false,false,turn1178=clock1178,soloName616=soloName616,clear608=clear608,reply608=reply608,gentle607=gentle607,travel606=travel606,phrasing606=phrasing606,solo607=solo607,lead606=lead606,yaw606=yaw606,lift606=lift606,score=s,motionScore=motionScore,book=b,stage=stage,t=t,cue=cue,followCue=follow,focuses=focuses,releaseView=releaseView,focusRight=focuses and focusLock and focusLock.right or nil,phase=phase,chapter=chapter,ensemble=ensemble,chapterPhase=chapter and chapter.phase or phase,withdrawal=withdrawal,key=key..':'..generation..':'..(movementCue and movementCue.id or withdrawal and 'withdraw:'..withdrawal.arrival or cue and cue.id or chapter and 'chapter:'..chapter.row.id..':'..chapter.phase..(gapScene and ':'..s.index or '') or 'scene:'..s.index),worldX=finite(ox) and ox or nil,worldZ=finite(oz) and oz or nil,amount=cap(level,0,1),extent=1+.12*cap((level-1)/4,0,1),map=tostring(mapId)}
 if phrasing606 then
  Phrasing610.prepare(q,f)
  if not movementCue and not cue and not withdrawal and not solo607 and q.amount==1 then Concert.phrase(q) end
 end
 if movementCue and (not frame.blocked or concurrent==movementCue) then M.score611(q,movementCue);Concert.frame(q,movementCue) end
 if legacy612 and (q.contour611 or q.solo607 or q.stroke610 or q.withdrawal or
   (q.score.drive606 and q.phrasing606)) then
  f.importMove612=t
 elseif f.directorSparseSolo617 then return deny('sparse_solo') end
 return q,nil
end
local function pose(s,g,rank,u,wide)
 local r=(rank-1.5)/1.5;local a=s.axis;local x,z,y=0,0,.5
 if g=='fan' then x=r*(.42+.53*u);z=.68-.22*abs(r)+.15*u;y=.70-.18*abs(r)
 elseif g=='cross' then x=r*(.82-.40*u);z=(rank%2==0 and -.64 or .64);y=.62+.19*u
 elseif g=='arch' then x=r*(.65+.27*u);z=.27+.42*u;y=.95-.33*abs(r)
 elseif g=='rake' then x=r*.68;z=-.64+1.28*u;y=.38+.12*(rank%2)
 elseif g=='corridor' then x=(rank%2==0 and -1 or 1)*(.30+.28*u);z=r*.85;y=.58+.22*u
 else x=(rank%2==0 and -1 or 1)*(.50+.25*u);z=(rank<2 and -.40 or .40);y=.40+.20*(rank%2) end
 -- Retain a strong, coherent silhouette: no per-head oscillators. Ellipse
 -- scaling keeps every planned target in the known map footprint.
 local wx,wz=(x*cos(a)-z*sin(a))*wide,(x*sin(a)+z*cos(a))*wide
 return wx,wz,y
end
-- Regional staging is for DISTRIBUTED ordinary choreography only.
-- Genuine drop convergence must use the shared visible points selected above.
function M.regionalFocus(q,sx,sz)
 local st=q.stage
 if not finite(q.worldX) or not finite(q.worldZ) then return st.x,st.z,st.rx,st.rz,false end
 local size=320
 local wx,wz=sx+q.worldX,sz+q.worldZ
 local x=(floor(wx/size)+.5)*size-q.worldX
 local z=(floor(wz/size)+.5)*size-q.worldZ
 return x,z,192,192,true
end
-- Compare the two already authored outward directions against the *locked*
-- admission view. Score sampled portions of the physical aim ray, never
-- move the fixture or focus to the camera. The chosen side is cached once.
function M.releaseSide569(view,director,c,rank,preferred,sx,sy,sz,point,radius,y)
 if not view or not view.valid then return preferred end
 local dx,dz=point.x-sx,point.z-sz;local length=sqrt(dx*dx+dz*dz)
 if length<12 then return preferred end;dx,dz=dx/length,dz/length
 local hx,hy=math.tan(view.halfX),math.tan(view.halfY)
 -- Score both sides without allocating a closure for every fixture.
 local other
 for pass=1,2 do
  local side=pass==1 and -preferred or preferred
  local a=Ensemble.focusRelease(director,c,rank,side);local ca,sa=cos(a),sin(a)
  local x,z=(dx*ca-dz*sa)*radius,(dx*sa+dz*ca)*radius
  local value=0
  for i=1,5 do
   local u=i/5;local xx,yy,zz=sx+x*u-view.ex,mix(sy,y,u)-view.ey,sz+z*u-view.ez
   local d=xx*view.fx+yy*view.fy+zz*view.fz
   if d>12 then
    local px=(xx*view.rx+yy*view.ry+zz*view.rz)/(d*hx);local py=(xx*view.ux+yy*view.uy+zz*view.uz)/(d*hy)
    if abs(px)<=1 and abs(py)<=1 then value=value+1+.24*u+.15*abs(px) end
   end
  end
  if pass==1 then other=value elseif other>value+.35 then return -preferred end
 end
 return preferred
end
-- The opening is followed by a two-bar, beat-relative movement sentence.
-- This is movement only: no inferred attacks, extra flashes, or new event clock.
-- Values are additional angular travel (radians) and vertical lift fractions.
local followProfiles={
 headliner={{.52,.18},{-.28,-.14},{.38,.26}},
 laser_architect={{.46,-.12},{-.42,.20},{.48,.08}},
 cinematic={{.36,.25},{.52,.05},{-.16,.24}},
 bass_destroyer={{.64,-.18},{-.34,.12},{.58,-.12}},
 trance_dream={{.38,.26},{.50,-.12},{-.22,.24}},
 underground={{.28,-.08},{-.20,.10},{.26,0}},
 chaos={{.60,.16},{-.40,-.12},{.56,.24}}}
-- Both the unconstrained path and the locked-view plan use these same
-- bank and dramatic-role transformations. The latter used to lose the
-- mirror, use the same lift for all ranks and ignore support pan.
local function followTransform597(c,rank)
 local role=c.dramaticRole
 local mirror=role=='secondary_drop' and -1 or 1
 local strength=(role=='climax' or role=='finale') and 1.12 or 1
 return (rank%2==0 and 1 or -1)*mirror*strength,rank<2 and 1 or -.65
end
function M.followPose569(director,c,rank,t,score)
 local p=c and c.profile608 or followProfiles[director]
 if not p or not c or c.phase~='drop' or not finite(t) or not finite(c.bar) or c.bar<=0 then return 0,0,'none' end
 local elapsed=t-c.arrival;local opening=score and c.rhythm1175 and c.rhythm1175[2*rank+2] or min(c.finish-c.arrival,cap(c.bar*.34,.44,.72))
 if elapsed<=opening then return 0,0,'opening' end
 local beat=cap(elapsed/(c.bar/4),0,8)
 local phase,lo,hi=Dynamics607.reply(c,beat,opening/(c.bar/4))
 local panScale,liftScale=followTransform597(c,rank)
 -- Bank responses have different directions but shared phase boundaries.
 -- Smooth between explicit landmarks, never re-trigger a convergence.
 local u=(beat-lo)/max(.01,hi-lo)
 if c.timing609 then u=Programme606.leg609(c,rank,phase,u,hi-lo) end
 u=smooth(u)
 local height=u
 if score then height=M.arc611(score,c,rank,phase,u,(hi-lo)*c.bar*.25) end
 local prev=p[phase-1];local next=p[phase]
 return cap(mix(prev and prev[1] or 0,next[1],u)*panScale,-.65,.65),
  mix(prev and prev[2] or 0,next[2],height)*liftScale,
  phase==1 and 'fan_sweep' or phase==2 and 'bank_exchange' or 'wide_reply'
end
-- A finite set of world-space destinations chosen at cue admission for
-- each existing physical head. Unlike a rotated ray alone, a destination
-- inside the locked frustum has a chance to stay readable at FPV. Nothing
-- samples the live player/camera after the cue locks. No shared exit points.
local atan2=math.atan2 or function(y,x)return math.atan(y,x)end
local function angleDelta(a,b)return (a-b+pi)%(2*pi)-pi end
local function rayDistanceSquared1176(p,sx,sy,sz,x,y,z)
 local dx,dy,dz=x-sx,y-sy,z-sz
 local den=dx*dx+dy*dy+dz*dz
 local u=cap(((p.x-sx)*dx+(p.y-sy)*dy+(p.z-sz)*dz)/max(.001,den),0,1)
 return (p.x-sx-dx*u)^2+(p.y-sy-dy*u)^2+(p.z-sz-dz*u)^2
end
-- A synchronous search used to allocate as many as 432 records per head.
-- Retain a bounded set of scalar records. Only selected endpoints escape.
local exitScratch608={}
local function endpoint608(a)
 -- Projection-only coordinates stay in the bounded candidate buffer.
 return {x=a.x,y=a.y,z=a.z,ang=a.ang,reach=a.reach,turn=a.turn}
end
-- Pass1169. Share grids and scorer, keeping exact candidate ordering,
-- angular tests, reach and clipping. A candidate already has its turn.
local signs569, signs570={-.83,-.60,-.36,-.12,.12,.36,.60,.83},{-.90,-.72,-.48,-.24,0,.24,.48,.72,.90}
local depths569, depths570={55,86,122,168,220,272},{32,45,64,94,126,168,220,272}
local heights569, heights570={-.19,.14,.45,.69},{-.48,-.19,.14,.45,.69,.79}
local function choose617(candidates,nc,point,prev,goalAngle,goalLift,goalX)
 local best,bestScore
 for j=1,nc do local a=candidates[j]
  if not point or not prev or a.turn*prev.turn>0 then
   -- Prefer useful pan/lift travel over a parked view. Initial focus departure
   -- retains a large angular change; replies share the same outward half-plane.
   local score=abs(a.px-goalX)*.72+abs(a.py-goalLift)*.44
      + (point and abs(a.turn-goalAngle)*.80 or
         (prev and abs(angleDelta(a.ang,goalAngle))*.80 or 0))
      + abs(a.depth-135)*.0015
   -- Remaining movement penalties cannot lower this bound. Keep the
   -- original strict comparison, so a tie always goes to the earlier point.
   if not bestScore or score<bestScore then
    if prev then
     local yaw=abs(angleDelta(a.ang,prev.ang))
     local change=yaw+.005*abs(a.reach-prev.reach)+.018*abs(a.y-prev.y)
     score=score+max(0,.32-change)*2.6+max(0,yaw-1.02)*1.1
    else score=score+(point and max(0,.92-abs(a.turn))*.65 or abs(a.turn)*.10) end
    if not bestScore or score<bestScore then bestScore=score;best=a end
   end
  end
 end
 return best
end
function M.visibleReleasePlan569(q,c,rank,ix,iz,sx,sy,sz,ground,point,baseTurn,baseX,baseY,baseZ,adaptive570,packed1179)
 local v=q.releaseView;local st=q.stage
 if not v or not v.valid or not st or sy-ground<17 then return nil end
 local hx,hy=math.tan(v.halfX),math.tan(v.halfY)
 if hx<=0 or hy<=0 then return nil end
 local seed=hash(tostring(ix)..':'..tostring(iz)..':'..c.id)
 local jx=((seed%101)/100-.5)*.11;local jy=((floor(seed/101)%101)/100-.5)*.12
 local jd=((floor(seed/10201)%101)/100-.5)*10
 local base=point and atan2(point.z-sz,point.x-sx) or atan2(baseZ-sz,baseX-sx)
 local candidates,nc=exitScratch608,0
 local signs=adaptive570 and signs570 or signs569
 local depths=adaptive570 and depths570 or depths569
 local heights=adaptive570 and heights570 or heights569
 local px0,py0,pz0,plen
 if point then px0,py0,pz0=point.x-sx,point.y-sy,point.z-sz;plen=sqrt(px0*px0+py0*py0+pz0*pz0)end
 for _,depth0 in ipairs(depths)do
  local depth=depth0+jd
  local ax,ay,az=v.ex+v.fx*depth,v.ey+v.fy*depth,v.ez+v.fz*depth
  local horizontal,vertical=depth*hx,depth*hy
  for _,u0 in ipairs(signs)do
   local u=horizontal*(u0+jx)
   local bx,by,bz=ax+v.rx*u,ay+v.ry*u,az+v.rz*u
   for _,vv in ipairs(heights)do
    local w=vertical*(vv+jy)
    local x,y,z=bx+v.ux*w,cap(by+v.uy*w,ground+1,sy-12),bz+v.uz*w
    if x>=8 and x<=st.maxX and z>=8 and z<=st.maxZ then
     local dx,dy,dz=x-v.ex,y-v.ey,z-v.ez
     local d=dx*v.fx+dy*v.fy+dz*v.fz
     local px=(dx*v.rx+dy*v.ry+dz*v.rz)/max(.01,d*hx)
     local py=(dx*v.ux+dy*v.uy+dz*v.uz)/max(.01,d*hy)
     if d>=20 and abs(px)<=.94 and abs(py)<=.84 then
      local reach=sqrt((x-sx)^2+(z-sz)^2)
      local ang=atan2(z-sz,x-sx);local turn=angleDelta(ang,base)
      local directionOK=not point or abs(turn)>=.72 and abs(turn)<=2.15
      if adaptive570 and point and plen>.01 and abs(turn)>=.28 and abs(turn)<=2.15 then
       local ax,ay,az=x-sx,y-sy,z-sz;local al=sqrt(ax*ax+ay*ay+az*az)
       -- At least 24 degrees of true optical-axis change, not a tiny reach adjustment.
       directionOK=al>.01 and (ax*px0+ay*py0+az*pz0)/(al*plen)<=cos(.42)
      end
      if reach>=14 and reach<=320 and directionOK then
       local clear=true
       for _,p in ipairs(q.focuses or {})do if rayDistanceSquared1176(p,sx,sy,sz,x,y,z)<529 then clear=false;break end end
       if clear then
        nc=nc+1
        local a=candidates[nc]
        if not a then a={};candidates[nc]=a end
        a.x,a.y,a.z,a.ang,a.reach,a.turn,a.px,a.py,a.depth=x,y,z,ang,reach,turn,px,py,d
       end
      end
     end
    end
   end
  end
 end
 if nc==0 then return nil end
 local side=(seed%2==0 and -1 or 1)
 local lane=rank%4
 local preferred=side*(.58+.22*((floor(seed/17)%17)/16))
 if lane==1 or lane==3 then preferred=-preferred end
 preferred,jy=Dynamics607.frame(c,rank,preferred,jy)
 if c.role1175 then preferred,jy=Concert.pose(c,rank,preferred,jy) end
 local aim=baseTurn or angleDelta(atan2(baseZ-sz,baseX-sx),base)
 local first=choose617(candidates,nc,point,nil,aim,.15+jy,preferred);if not first then return nil end
 -- The private motor needs four immutable stops, not four independent
 -- tables. Store XYZ, bearing and reach consecutively, followed by the
 -- origin. Keep the named diagnostic API for independent callers.
 local plan
 if packed1179 then
  plan={first.x,first.y,first.z,first.ang,first.reach,
        0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, sx,sz}
 else
  plan={endpoint608(first),ox1175=sx,oz1175=sz}
 end
 local prev=first
 local turnSign=point and (first.turn>=0 and 1 or -1) or 1
 local profile=c.profile608 or followProfiles[q.book.director]
 if not profile then return nil end
 -- Keep the admitted opening. The response is relative to that first
 -- bearing, never to a moving camera or the previous sampled pose.
 local panScale,liftScale=followTransform597(c,rank)
 for i=1,3 do
  local delta=cap(profile[i][1]*panScale,-.65,.65)
  local lift=profile[i][2]*liftScale
  local targetX=preferred+(i==2 and -.24 or .18)*panScale
  if c.sequence1177 then
   delta,lift,targetX=Concert.leg(c,rank,i,delta,lift,targetX)
   delta=cap(delta,-.65,.65)
  end
  local targetAngle=point and turnSign*cap(abs(first.turn)+delta,.72,2.15) or first.ang+delta
  targetX=cap(targetX,-.88,.88)
  local a=choose617(candidates,nc,point,prev,targetAngle,cap(.26+lift*1.7+jy,-.15,.74),targetX)
  if packed1179 then
   -- Scratch stays valid for this search only. Copy just the winning
   -- numbers. A missed leg keeps the previous stop.
   prev=a or prev
   local j=i*5
   plan[j+1],plan[j+2],plan[j+3],plan[j+4],plan[j+5]=prev.x,prev.y,prev.z,prev.ang,prev.reach
  else
   plan[#plan+1]=a and endpoint608(a) or plan[#plan];prev=plan[#plan]
  end
 end
 return plan
end
-- A hundred fixtures can enter the same build together. The approach uses
-- its original pose immediately, but an exit is never sampled before release.
-- Spread that search over the approach. Pin the actual admission geometry
-- (including the locked frustum) so a turn, seam or missed frame cannot
-- silently select a different endpoint. Never carry a job past its lease.
local function resolveExit(p,q,c,rank,ix,iz,sx,sy,sz,ground,point,turn,x,y,z)
 local plan=M.visibleReleasePlan569(q,c,rank,ix,iz,sx,sy,sz,ground,point,turn,x,y,z,false,true)
 if not plan then
  plan=M.visibleReleasePlan569(q,c,rank,ix,iz,sx,sy,sz,ground,point,turn,x,y,z,true,true)
  p.adaptiveExit570=plan~=nil
 end
 p.exitPlan569=plan
end
local function admitExit(p,q,c,rank,ix,iz,sx,sy,sz,ground,point,turn,x,y,z)
 local span=min(1.24,c.arrival-q.t-.42)
 if span>.28 and q.amount==1 and q.releaseView and q.focuses and #q.focuses>0 and p.start<=c.settle then
  local slot=(ix*37+iz*17+rank*3)%19
  if slot~=0 then
   p.due1178=q.t+span*slot/19
   -- Share one small projection snapshot, never retain a production
   -- frame, music plan or scene through an offscreen head.
   local locked=q.exitView1178
   if not locked then
    locked={releaseView=q.releaseView,stage=q.stage,focuses=q.focuses,book={director=q.book.director}}
    q.exitView1178=locked
   end
   p.search1178={locked,rank,sx,sy,sz,ground,point,turn,x,y,z}
   return
  end
 end
 resolveExit(p,q,c,rank,ix,iz,sx,sy,sz,ground,point,turn,x,y,z)
end
local function finishExit(p,c,ix,iz)
 local v=p.search1178
 resolveExit(p,v[1],c,v[2],ix,iz,v[3],v[4],v[5],v[6],v[7],v[8],v[9],v[10],v[11])
 p.search1178=nil;p.due1178=nil
end
-- Rank clocks depend on the prepared score, not the world mount. Keep
-- shaped, late and partial paths independent. No reference to a book,
-- fixture or frame survives in the scratch slots.
local clocks1179={}
for i=0,7 do clocks1179[i]={} end
local function sampleLeg1179(c,t,rank,score)
 local elapsed=t-c.arrival;local opening=score and c.rhythm1175 and c.rhythm1175[2*rank+2] or min(c.finish-c.arrival,cap(c.bar*.34,.44,.72))
 if elapsed<=opening then return 0 end
 local beat=cap(elapsed/(c.bar/4),0,8)
 local phase,lo,hi=Dynamics607.reply(c,beat,opening/(c.bar/4))
 local u=(beat-lo)/max(.01,hi-lo)
 if c.timing609 then u=Programme606.leg609(c,rank,phase,u,hi-lo) end
 u=smooth(u)
 local height,depth=u,u
 if score then height,depth=M.arc611(score,c,rank,phase,u,(hi-lo)*c.bar*.25) end
 return phase,u,height,depth
end
local function visiblePlanTarget569(plan,c,t,sx,sz,rank,score,q)
 local r=clocks1179[rank+(score and 4 or 0)]
 local phase,u,height,depth
 if r and q.turn1178 and r.tick==q.turn1178 and r.t==t then
  phase,u,height,depth=r.phase,r.u,r.height,r.depth
 else
  phase,u,height,depth=sampleLeg1179(c,t,rank,score)
  if r then r.tick,r.t,r.phase,r.u,r.height,r.depth=q.turn1178,t,phase,u,height,depth end
 end
 if phase==0 then return plan[1],plan[2],plan[3] end
 local j=(phase-1)*5
 local aa,bb,radius
 if plan[21]==sx and plan[22]==sz then
  aa,bb=plan[j+4],plan[j+9]
  radius=mix(plan[j+5],plan[j+10],depth)
 else
  local dx,dz=plan[j+1]-sx,plan[j+3]-sz
  local ex,ez=plan[j+6]-sx,plan[j+8]-sz
  aa,bb=atan2(dz,dx),atan2(ez,ex)
  radius=mix(sqrt(dx^2+dz^2),sqrt(ex^2+ez^2),depth)
 end
 local ang=aa+angleDelta(bb,aa)*u
 return sx+cos(ang)*radius,mix(plan[j+2],plan[j+7],height),sz+sin(ang)*radius
end
-- One target command for existing core heads. The motor is still the final
-- speed/acceleration authority; subsequent world-ray collision stays final.
-- Pass1157. The opening of every bank used to follow the same launch.
-- On an established full-strength lift, gather the answering banks first
-- and let the last bank lead the break. Preserve the original horizontal path,
-- focal point, settle interval, opening duration and final destination.
-- Ordinary accents, partial settings and late entries keep the old clock.
local phrasing605={
 headliner={.75,1.20},laser_architect={.84,1.35},cinematic={.56,.88},
 bass_destroyer={.70,.78},trance_dream={.83,1.20},underground={.43,.68},chaos={.85,1.38}}
function M.phrase605(c,style,rank,t,compression)
 local a=c and c.build575
 local profile=phrasing605[style]
 if not profile or not a or (a.source~='sha_matched_prearrival_spectral_rms' and not (c.source612 and a.source=='measured_import_preparation'))
    or c.phase~='drop' or c.kind~='lift' or c.settle-c.start<2*c.bar
    or compression<=0 or compression>=1 then return compression end
 local bank=a.style.order[rank%4+1]
 if c.dramaticRole=='secondary_drop' then bank=3-bank end
 local answer=(3-bank)/3
 if t<c.arrival then
  -- Fade with distance, not elapsed time. d[x + k*x*(1-x/.94)^2]/dx
  -- stays positive for k < 3. An advancing ramp can only add to this.
  -- Keep the final six percent of the approach exactly on the old path.
  local u=(t-c.start)/(c.settle-c.start)
  if compression>=.94 or u<=0 then return compression end
  local ramp=smooth((u-a.gather*.58)/(.34*a.intensify))
  local k=profile[1]*answer*ramp*(1.12+.46*a.early)
  local remaining=1-compression/.94
  return compression+k*compression*remaining*remaining
 end
 -- Let the late gatherers break first. In this
 -- range the derivative remains negative until all four banks arrive.
 local u=(t-c.arrival)/min(c.finish-c.arrival,cap(c.bar*.34,.44,.72))
 if u<=0 or u>=1 then return compression end
 return compression*(1-profile[2]*(1-answer)*(.41+.14*a.late)*u*4*u*(1-u))
end
-- The unfocused banks counter the gathering lead with a short, low
-- backswing. End the pickup before the final squeeze with no extra
-- travel in the closed pose, and leave the original support landing.
function M.pickup605(c,rank,t,turn,lift)
 local a=c.build575
 if not a or (a.source~='sha_matched_prearrival_spectral_rms' and not (c.source612 and a.source=='measured_import_preparation')) or c.kind~='lift'
    or c.phase~='drop' or t>=c.settle or t<=c.start or c.settle-c.start<2*c.bar then return turn,lift end
 local u=(t-c.start)/(c.settle-c.start)
 local bank=a.style.order[rank%4+1]
 local peak=a.gather+.13*bank/3
 local stop=a.intensify+.06*bank/3
 if u>=stop then return turn,lift end
 local h=smooth(u/peak)*(1-smooth((u-peak)/(stop-peak)))
 local side=(bank%2==0 and 1 or -1)*(c.dramaticRole=='secondary_drop' and -1 or 1)
 return turn-side*a.style.turn*(.27+.15*a.early)*h,lift*(1-.36*h)
end
-- Let alternating banks lead with tilt or pan. Blend between the same
-- two heights, keeping a monotone arch on each side of the focal point.
function M.height605(c,style,rank,t,u)
 local a=c.build575
 local profile=phrasing605[style]
 if not profile or not a or (a.source~='sha_matched_prearrival_spectral_rms' and not (c.source612 and a.source=='measured_import_preparation'))
    or c.phase~='drop' or c.kind~='lift' or c.settle-c.start<2*c.bar or u<=0 or u>=1 then return u end
 local bank=a.style.order[rank%4+1]
 local sign=bank%2==0 and 1 or -1
 if c.dramaticRole=='secondary_drop' then sign=-sign end
 if t<c.arrival then
  -- Meet the original late motor approach without extending the hold.
  if u>=.94 then return u end
  return u+sign*profile[1]*u*(1-u/.94)^2
 end
 return u-sign*profile[1]*u*(1-u)
end
-- One preparation is immutable while heads are sampled. Only the local
-- movement is shared. Keep station offsets, regional placement, admission,
-- projection, fan ownership and motor travel per head. These slots hold
-- numbers only. A different preparation always invalidates its old entries.
local ordinarySlots1178,openingSlots1178={},{}
for i=0,44 do ordinarySlots1178[i]={} end
for i=0,3 do openingSlots1178[i]={} end
local function ordinary1178(q,s,motion,c,cfg,rank,t,ix,iz,lane)
  local bank=(q.ensemble and not c and not q.withdrawal) and Performance.bank(ix,iz,lane) or 0
  -- Keep the rank-zero lead separate from its unmodulated reference
  -- during same-frame comparisons. Only the foreground uses this offset.
  local slot=ordinarySlots1178[(rank==0 and q.lead606 and 36 or rank*9)+bank]
  if slot and q.turn1178 and slot.tick==q.turn1178 and slot.t==t then return slot.x,slot.z,slot.y end
  local u=smooth((t-s.start)/(s.finish-s.start))
  -- One gesture per phrase, not a cycle. Let true holds breathe; resolution
  -- contracts the same geometry rather than jumping to a different aim.
  local progress=s.action=='hold' and .45 or s.action=='thin' and .25 or s.action=='resolve' and (1-u) or smooth((u-.24)/.58)
  local width=cfg.width*q.extent
  if q.phase=='post_drop' then width=width*1.22 elseif q.phase=='rebuild' then width=width*(.8+.2*progress) end
  local ch=q.chapter
  local multiplier,height,sweep=1,1,0
  if ch and not c and not q.withdrawal then
   multiplier,height,progress,sweep=Chapters.distributed(ch,q.book.director,rank,progress,s.action)
   if s.fold604 and q.phase=='reprise' and ch.phase=='groove' and motion==s then
    progress=reprise604(s.fold604,q.book.director,rank,progress)
   end
   -- Post-drop and rebuild already have a width treatment above; avoid double scaling.
   if q.phase=='post_drop' or q.phase=='rebuild' then multiplier=1 end
  end
  if q.phrasing606 then progress=mix(progress,Programme606.rubato(s,q.book.director,rank,progress),q.travel606) end
  local x,z,y
  if motion.figure608 and not c and not q.withdrawal then
   x,z,y=Form608.pose(motion,rank,progress,width*multiplier)
  else
   x,z,y=pose(motion,motion.look,rank,progress,width*multiplier)
  end
  -- Sweep complete distributed formations instead of adding tiny oscillations.
  local cs,ss=cos(sweep),sin(sweep);x,z=x*cs-z*ss,x*ss+z*cs;y=y*height
  -- Interpret the admitted spectral role as a spatial gesture WITHIN the
  -- established chapter formation. Use the existing stable eight-bank map;
  -- never replace all heads with a single endpoint or invent instruments.
  if q.ensemble and not c and not q.withdrawal then
   x,z,y=Ensemble.gesture(q.book.director,rank,x,z,y,q.ensemble.banks[bank],motion.axis)
  end
  if q.lead606 and rank==0 and not c and not q.withdrawal then
   local ca,sa=cos(q.yaw606),sin(q.yaw606)
   x,z,y=x*ca-z*sa,x*sa+z*ca,y+cap(q.lift606,min(0,.25-y),max(0,1.30-y))
  end
  -- The soloist keeps its bank. Separate the other three voices in depth
  -- and return one measured answer through the existing physical motor.
  if q.clear608 and rank~=0 and not c and not q.withdrawal then
   x,z,y=Stage608.support(q,rank,x,z,y)
  end
  if q.exchange1175 and not c and not q.withdrawal then
   x,z,y=Concert.pass(q,rank,x,z,y)
  end
  if slot then slot.tick,slot.t,slot.x,slot.z,slot.y=q.turn1178,t,x,z,y end
  return x,z,y
end
local function chapter1179(q,c,t,rank)
 local r=clocks1179[rank]
 if r and q.turn1178 and r.sample==q.turn1178 and r.when==t then return r.turn,r.lift end
 local _,turn,lift=Chapters.sample589(c,t,rank)
 if r then r.sample,r.when,r.turn,r.lift=q.turn1178,t,turn,lift end
 return turn,lift
end
local function opening1178(q,c,cfg,rank)
   local slot=openingSlots1178[rank]
   if slot and q.turn1178 and slot.tick==q.turn1178 then return slot.x,slot.z,slot.y end
   local a,b,d
   a,b,d=pose(c,c.look,rank,1,cfg.width*q.extent)
   if c.phase=='drop' then a,b,d=Ensemble.payoff(q.book.director,c,rank,a,b,d) end
   -- Expansion is a spatial spectacle: spread across the largest valid
   -- footprint, preserving different destinations within each cohort.
   local mag=sqrt(a*a+b*b)
   if mag>.001 then a,b=a/mag,b/mag end
   if slot then slot.tick,slot.x,slot.z,slot.y=q.turn1178,a,b,d end
   return a,b,d
end
function M.target(q,ix,iz,lane,sx,sy,sz,ground,tx,ty,tz,physical,solo,family,fanRay)
 if not q or solo or not finite(sx) or not finite(sy) or not finite(sz) or not finite(ground) then return tx,ty,tz,false end
 local s,cfg,st,c,t=q.score,q.book.cfg,q.stage,q.cue or q.followCue or q.gentle607,q.t
 local motion=q.motionScore or s
 local rank=(lane-(c and c.lead or motion.lead)+4)%4
 local cx,cz,rx,rz,regional=M.regionalFocus(q,sx,sz)
 local floorHead=not family and ((ix*17+iz*13+lane*7)%4)<2
 local col=heads[ix];if not col then col={};heads[ix]=col end
 local p=col[iz]
 if p and p.gap604 then p.gap604=nil end
 if p then p.claimTime563=nil;p.claimFocus563=nil;p.dropMotion569=nil end
 if not p or p.key~=q.key or t<p.seen-.001 or t-p.seen>1.5 then
  local pc=type(physical)=='table' and physical[ix];local old=pc and pc[iz]
  local bx,by,bz=tx,ty,tz
  if old and finite(old.ang) and finite(old.reach) and finite(old.y) then bx,by,bz=sx+cos(old.ang)*old.reach,old.y,sz+sin(old.ang)*old.reach end
  -- On seek/late entry do not manufacture a settled motor. Rebase to actual
  -- pose, and allow its normal travel time even if the musical cue was missed.
  local arrival=c and min(c.settle,t+1.0) or min(s.finish,t+1.3)
  p={key=q.key,seen=t,start=t,finish=max(t+1.0,arrival),x=bx,y=by,z=bz};col[iz]=p
 end
 local focal=false
 local drop=c and c.phase=='drop'
 local dropSupport=drop and q.focuses and #q.focuses>0 and q.amount>=.999
 -- An admitted exit plan already has its world-space path. Do not hash
 -- the station and calculate a second discarded payoff every frame.
 if p.due1178 and drop and t>=p.due1178 then finishExit(p,c,ix,iz) end
 local planned=dropSupport and p.exitPlan569
 local jx,jz
 if not planned then
  -- Separate stations by WORLD identity, even within the same musical lane.
  -- Normal looks aim across the map and away from the rig centre. Never
  -- funnel an entire lane to one of only four tiny world-space endpoints.
  local sha=q.book.sha
  if sha~=stationSha592 then
   stationHash592=hash(sha..':');stationSha592=sha
  end
  local j=hash(ix..':'..iz,stationHash592)%8
  jx,jz=offsetX1178[j],offsetZ1178[j]
 end
 -- Each drop writes all three coordinates before the handover,
 -- including for missed focal seats. The ordinary pose would be discarded.
 local wantX,wantZ,wantY
 if not (c and c.phase=='drop') then
  local x,z,y=ordinary1178(q,s,motion,c,cfg,rank,t,ix,iz,lane)
  wantX,wantZ,wantY=cx+(x+jx)*rx,cz+(z+jz)*rz,st.y+cfg.high*y
 end
 local focused,arcGain,fanArc=false,false,false
 local lateRadius,fanRelease611
 if q.withdrawal and not (c and c.phase=='drop') then
  local v=q.withdrawal
  local rest=Dynamics607.withdraw(v,rank,t)
  -- Withdrawal opens negative space between separate stations. It is a
  -- restrained plane/sideward departure, never another common focal pose.
  local a,b,d=pose(s,'corridor',rank,v.spread608 or .3,cfg.width*q.extent)
  wantX=mix(wantX,cx+(a+jx)*rx,rest);wantZ=mix(wantZ,cz+(b+jz)*rz,rest)
  wantY=mix(wantY,st.y+cfg.high*(.30+.18*d),rest)
 elseif c then
  local a,b,d,expandX,expandY,expandZ
  if not planned then
   a,b,d=opening1178(q,c,cfg,rank)
   expandX,expandZ=cx+(a+jx)*rx,cz+(b+jz)*rz
   expandY=st.y+cfg.high*d
  end
  if c.phase=='drop' then
   local compression
   local dynamic607=c.move607 and q.amount==1 and p.start<=c.start+.35*(c.settle-c.start)
   if dynamic607 and q[1] and dropSupport and q.contour611 then
    compression=q[rank+1]
   else compression=t>=c.arrival and M.envelope(c,t) or 0 end
   if dynamic607 and c.aggressive607 and t>=c.arrival then
    compression=Dynamics607.open(c,rank,compression)
   end
   local shape=dynamic607 and dropSupport and q.contour611 and q or nil
   local pan,tilt
   if shape then
    pan,tilt=M.voice611(q,c,rank)
    if t>=c.arrival then
     compression=M.launch611(compression,pan)
     fanRelease611=1-compression
    end
   end
   -- The visible plan supplies all three coordinates.
   local followAngle,followLift=0,0
   if t>c.arrival and not planned then
    followAngle,followLift=M.followPose569(q.book.director,c,rank,t,shape)
   end
   -- All reachable AUTO heads participate. A fan assigns at most one existing
   -- ray per shared point, leaving the other rays in distinct support roles.
   local points=q.focuses
   if not p.focusChecked and points and #points>0 then
    p.focusChecked=true
    if t<c.settle then
     if family~='cloudfan' then
      p.focus,p.travel=M.pickFocus(points,sx,sy,sz,ground,rank,ix,iz,p.x,p.y,p.z)
     else
      local seat=#points==1 and (fanRay==3 and 1 or nil) or #points==2 and (fanRay==2 and 1 or fanRay==4 and 2 or nil) or #points==3 and fanRay and fanRay>=2 and fanRay<=4 and fanRay-1 or nil
      if seat then
       local chosen,travel=M.pickFocus({points[seat]},sx,sy,sz,ground,rank,ix,iz,p.x,p.y,p.z)
       if chosen then p.focus,p.travel=seat,travel end
      end
     end
    end
   end
   local point=p.focus and points and points[p.focus]
   if point then
    local dist=(point.x-sx)^2+(point.z-sz)^2
    if dist<12^2 or dist>330^2 or sy-point.y<12 or point.y<ground+.5 then point=nil end
   end
   if point then
    if t<c.arrival then compression=M.approachCompression(c,t,p.travel,rank) end
    local conductor605=q.amount==1 and c.build575 and p.start<=c.start+.35*(c.settle-c.start)
    if conductor605 then
     compression=M.phrase605(c,q.book.director,rank,t,compression)
    end
    if dynamic607 and t<c.arrival then compression=Dynamics607.gather(c,rank,compression) end
    focused=true;focal=compression>=.90 and t<=c.arrival
    -- Spread the focal cohort into different outward directions from the
    -- common point, with station-specific azimuth. Favor a visible angular
    -- sweep rather than merely increasing length along the original ray.
    local vx,vz=point.x-sx,point.z-sz
    local len=sqrt(vx*vx+vz*vz);vx,vz=vx/len,vz/len
    if not planned then
     local radius=min(305,max(125,len*1.12))
     if not p.releaseSide569 then
      local side=(hash(tostring(ix)..':'..iz..':'..lane)%2==0) and -1 or 1
      p.releaseSide569=M.releaseSide569(q.releaseView,q.book.director,c,rank,side,sx,sy,sz,point,radius,cap(st.y+cfg.high*d,ground+.5,sy-12))
     end
     local side=p.releaseSide569
     local turn=Ensemble.focusRelease(q.book.director,c,rank,side)
     if dynamic607 then turn=Dynamics607.turn(c,rank,turn) end
     -- Never point back into the original convergence after opening.
     local sign=turn>=0 and 1 or -1
     turn=sign*cap(abs(turn)+followAngle,.72,2.15)
     local ca,sa=cos(turn),sin(turn)
     local dx,dz=vx*ca-vz*sa,vx*sa+vz*ca
     expandX,expandZ=sx+dx*radius,sz+dz*radius
     expandY=cap(st.y+cfg.high*(d+followLift),ground+.5,sy-12)
     if not p.exitPlanChecked569 and t<c.arrival then
      p.exitPlanChecked569=true
      -- A straight approach between opposite bearings can cross the 12-unit
      -- exclusion under this mount. Losing the claim there hands the motor
      -- back to another formation mid-phrase. Commit a pan arc only when
      -- the chord would cross that boundary and both endpoints are valid.
      local ax,az=p.x-sx,p.z-sz
      local dx,dz=point.x-p.x,point.z-p.z
      local d2=dx*dx+dz*dz
      if d2>0 and ax*ax+az*az>=12^2 then
       local u=-(ax*dx+az*dz)/d2
       if u>0 and u<1 then
        -- Some crossings clear the exclusion but require the reach motor
        -- to retract and extend farther than it can travel before settle.
        -- Use the same planning rate as travelTo, never increase servo speed.
        local nearest=sqrt((ax+u*dx)^2+(az+u*dz)^2)
        local travel=sqrt(ax*ax+az*az)+len-2*nearest
        if nearest<12 or travel>45*max(0,c.settle-t) then
         p.approachTurn=angleDelta(atan2(vz,vx),atan2(az,ax))
        end
       end
      end
      admitExit(p,q,c,rank,ix,iz,sx,sy,sz,ground,point,turn,expandX,expandY,expandZ)
     end
    end
    if p.exitPlan569 and t>=c.arrival then
     expandX,expandY,expandZ=visiblePlanTarget569(p.exitPlan569,c,t,sx,sz,rank,shape,q)
    end
    local pitch=conductor605 and M.height605(c,q.book.director,rank,t,compression) or compression
    if shape then
     if t<c.arrival then
      compression,pitch=M.close611(compression,pan,tilt)
      if conductor605 then pitch=M.height605(c,q.book.director,rank,t,pitch) end
     else
      pitch=lead611(pitch,-tilt*.74)
     end
    end
    if t<c.arrival then
     wantX=mix(p.x,point.x,compression);wantZ=mix(p.z,point.z,compression);wantY=mix(p.y,point.y,pitch)
    else
     wantX=mix(expandX,point.x,compression);wantZ=mix(expandZ,point.z,compression);wantY=mix(expandY,point.y,pitch)
    end
    if p.approachTurn and compression>0 and (t<c.arrival or q.amount<1) then
     -- Apply the user's gain to the angular journey itself. A second
     -- straight blend at 50% would put opposing aims under the mount again.
     local ax,az=p.x-sx,p.z-sz
     local start=atan2(az,ax)
     local sweep=p.approachTurn+angleDelta(atan2(vz,vx)-start,p.approachTurn)
     local u=q.amount*(t<c.arrival and compression or 1)
     local bearing=start+sweep*u
     local reach=mix(sqrt(ax*ax+az*az),len,u)
     if t>=c.arrival then
      -- Partial approaches leave from the partial pose. Meet the original
      -- gain-scaled release destination by the end of the opening.
      local ex,ez=mix(p.x,expandX,q.amount)-sx,mix(p.z,expandZ,q.amount)-sz
      bearing=bearing+angleDelta(atan2(ez,ex),bearing)*(1-compression)
      reach=mix(reach,sqrt(ex*ex+ez*ez),1-compression)
     end
     wantX,wantZ=sx+cos(bearing)*reach,sz+sin(bearing)*reach
     arcGain=true
    end
   else
    -- No hidden regional focal targets. Nonparticipating stations hold a
    -- distributed preparation pose, then join the expansion ON the hit.
    -- This uses mount-relative directions, not a regional shared endpoint.
    if planned then
     expandX,expandY,expandZ=visiblePlanTarget569(planned,c,t,sx,sz,rank,shape,q)
    else
     local length=min(260,max(85,145*cfg.width*q.extent))
     local ca,sa=cos(followAngle),sin(followAngle)
     local ex,ez=a+jx,b+jz
     expandX,expandZ=sx+(ex*ca-ez*sa)*length,sz+(ex*sa+ez*ca)*length
     if dropSupport then
      expandY=cap(st.y+cfg.high*(d+followLift),ground+.5,sy-12)
      if not p.exitPlanChecked569 and t<c.arrival then
       p.exitPlanChecked569=true
       admitExit(p,q,c,rank,ix,iz,sx,sy,sz,ground,nil,nil,expandX,expandY,expandZ)
      end
      if p.exitPlan569 then expandX,expandY,expandZ=visiblePlanTarget569(p.exitPlan569,c,t,sx,sz,rank,shape,q) end
     end
    end
    local release=t>=c.arrival and 1-compression or 0

    local dx,dz=p.x-sx,p.z-sz
    local turn,lift=chapter1179(q,c,t,rank)
    if turn and lift and q.amount==1 and dropSupport and p.start<=c.start+.18*(c.settle-c.start) then
     turn,lift=M.pickup605(c,rank,t,turn,lift)
    end
    if not turn then
     local side=(hash(tostring(ix)..':'..iz)%2==0) and -1 or 1
     turn=side*.18*smooth((t-c.start)/max(.01,c.arrival-c.start))
    end
    if dynamic607 and t<c.arrival then
     local when=t
     if shape and t>c.start and t<c.settle then
      local span=c.settle-c.start
      local u=(t-c.start)/span
      -- Bend the supporting sweep before the settle. Zero extra
      -- displacement and velocity at both ends of this interval.
      when=t-.94*pan*span*(u*(1-u))^2
     end
     turn,lift=Dynamics607.answer(c,rank,when,turn,lift,cfg.high)
    end
    local prepY=lift and cap(p.y+lift,ground+.5,sy-12) or p.y
    local prepX=sx+dx*cos(turn)-dz*sin(turn)
    local prepZ=sz+dx*sin(turn)+dz*cos(turn)
    wantX=mix(prepX,expandX,release);wantZ=mix(prepZ,expandZ,release);wantY=mix(prepY,expandY,shape and lead611(release,tilt*.74) or release)
    -- Pass1153. A late wide support has no settled preparation pose.
    -- On first sight, test only the remaining opening chord. It may
    -- start inside the exclusion. Keep the original motor origin.
    if family=='wide' and q.cue and dropSupport and q.amount==1 and regional and
       p.start>c.settle and p.y>=ground+.5 and sy-p.y>=12 then
     if t==p.start and release<1 and max(c.arrival,t)+cap((c.bar or 2)*.34,.44,.72)<=c.finish then
      local ax,az=wantX-sx,wantZ-sz
      local bx,bz=expandX-sx,expandZ-sz
      local a2,b2=ax*ax+az*az,bx*bx+bz*bz
      local dot=ax*bx+az*bz
      local parked=dx*dx+dz*dz
      if parked>=144 and parked<=330^2 and b2>=144 and (a2<144 or
         (dot<min(a2,b2) and (ax*bz-az*bx)^2<144*(a2+b2-2*dot))) then
       p.wideRadius=sqrt(parked)
       -- Pass1154. During a late turn, let the bearing lead the
       -- expansion. Commit the profile once. Long throws need the
       -- entire opening for range alone, so leave them untouched.
       -- Use nominal unit-motor reach rate with a quarter release
       -- allowance as a layout budget, never a new motor limit.
       local opening=cap((c.bar or 2)*.34,.44,.72)
       local extension=min(330,sqrt(b2))-p.wideRadius
       p.wideEase602=extension>0 and extension<=60*1.25*opening
      end
     end
     lateRadius=p.wideRadius
     if lateRadius then wantX,wantY,wantZ=expandX,expandY,expandZ end
    end
    -- A supporting station may open almost opposite its held bearing. If
    -- the chord would pass below this mount it drops the story mid-release.
    -- Keep both scored endpoints and the existing opening envelope. Only
    -- pan around the exclusion at full gain on an established world head.
    -- Cloud fans add an axis offset multiplied by this same release.
    -- Test the chord to the final spread endpoint for each actual ray.
    if dropSupport and q.amount==1 and regional and
        p.start<=c.settle and release>0 and release<1 then
     local ax,az=prepX-sx,prepZ-sz
     local bx,bz=expandX-sx,expandZ-sz
     if family=='cloudfan' and fanRay then
      local offset=(fanRay-3)*min(16,rx*.12,rz*.12)
      bx,bz=bx+cos(c.axis)*offset,bz+sin(c.axis)*offset
     end
     local a2,b2=ax*ax+az*az,bx*bx+bz*bz
     local dot=ax*bx+az*bz
     if a2>=144 and b2>=144 and dot<min(a2,b2) and
         (ax*bz-az*bx)^2<144*(a2+b2-2*dot) then
      local start=atan2(az,ax)
      local turn=angleDelta(atan2(bz,bx),start)
      local angle=start+turn*release
      local radius=mix(sqrt(a2),sqrt(b2),release)
      wantX,wantZ=sx+cos(angle)*radius,sz+sin(angle)*radius
      fanArc=family=='cloudfan' -- already includes this ray's spread
     end
    end
   end
  else
   -- Accents retain distributed geometry and never gain convergence.
   local accent=smooth((t-c.start)/max(.01,c.arrival-c.start))*(1-smooth((t-c.arrival)/max(.01,c.finish-c.arrival)))
   wantX=mix(wantX,expandX,accent);wantZ=mix(wantZ,expandZ,accent);wantY=mix(wantY,expandY,accent)
  end
 end
 -- Keep each cloud fan's five existing emitters geometrically distinct.
 -- One ray per distinct shared point can converge; remaining rays bracket it.
 -- No five coincident rays from one station or new brightness authority.
 if family=='cloudfan' and fanRay and not focused and not fanArc and not (drop and t<=c.arrival) then
  local angle=c and c.axis or s.axis
  local spread=(fanRay-3)*min(16,rx*.12,rz*.12)*(fanRelease611 or (drop and (1-M.envelope(c,t)) or 1))
  wantX=wantX+cos(angle)*spread;wantZ=wantZ+sin(angle)*spread
  if not focused then focal=false end
 end
 if not regional then wantX=cap(wantX,8,st.maxX);wantZ=cap(wantZ,8,st.maxZ) end
 if q.stroke610 and rank~=0 then
  wantX,wantY,wantZ=Phrasing610.target(q,rank,sx,sy,sz,ground,wantX,wantY,wantZ,rx,rz,regional)
 end
 -- Pass1154. A late fan can reappear mid-opening on an excluded ray.
 -- Retain its legal held pose only while the fallback remains parked.
 -- No new timebase, shifted spread, focus or settled pose.
 if family=='cloudfan' and fanRay and q.cue and dropSupport and q.amount==1 and
    regional and not focused and p.start>c.settle and t>=c.arrival and
    (t==p.start or p.fanEntry602) then
  -- Pass1155. The phrase can be travelling even on first sight.
  -- Don't park a moving fallback or take the hold back after it moves.
  -- A command can coincide with a moving head for one frame. Its
  -- velocity and filtered aim still belong to the previous phrase.
  local pc=type(physical)=='table' and physical[ix]
  local motor=pc and pc[iz]
  if (not motor or ((motor.panVelocity or 0)==0 and (motor.reachVelocity or 0)==0 and
      (motor.tiltVelocity or 0)==0 and (not motor.smoothPanTarget805 or
       motor.smoothPanTarget805==motor.ang))) and
     (tx-p.x)^2+(ty-p.y)^2+(tz-p.z)^2<1e-12 and
     (wantX-sx)^2+(wantZ-sz)^2<144 and M.envelope(c,t)>0 and
     wantY>=ground+.5 and sy-wantY>=12 and p.y>=ground+.5 and sy-p.y>=12 then
   local r2=(p.x-sx)^2+(p.z-sz)^2
   if r2>=144 and r2<=330^2 then
    p.fanEntry602=true
    wantX,wantY,wantZ=p.x,p.y,p.z
   end
  else p.fanEntry602=nil end
 end
 -- Bound distance from each actual mount instead of shrinking the entire
 -- stage. Never discard a wide distributed target merely for being beyond
 -- this motor's usable reach; clamp along its commanded direction.
 local dx,dz=wantX-sx,wantZ-sz;local reach=sqrt(dx*dx+dz*dz)
 if reach>330 then wantX=sx+dx*330/reach;wantZ=sz+dz*330/reach end
 if floorHead and not (focused or dropSupport) then wantY=ground-.22 elseif sy-wantY<12 or (family and wantY<ground+.5) then return tx,ty,tz,false end
 local dist=reach>330 and sqrt((wantX-sx)^2+(wantZ-sz)^2) or reach
 -- Pass1156. The future dispersed aim can pass beneath this head
 -- before it has left its post-drop starting pose. Continue to reject
 -- the illegal aim. Mark this sample only for the core motor handoff.
 if dist<12 and dist>.001 and not family and q.phase=='post_drop' and regional and not c and not q.withdrawal and
    q.amount==1 and t>p.start and t-p.start<=min(.25,q.book.bar/8) and sy-wantY>=12 then
  p.gap604=t;p.bearing604=atan2(dz,dx)
 end
 if dist<12 or dist>340 or sy-wantY<1 then return tx,ty,tz,false end
 p.seen=t
 local a,horizontal
 if drop then
  local entry=smooth((t-p.start)/max(.01,min(.35, max(.01,c.settle-p.start))))
  if lateRadius then
   -- Keep the scored opening curve. Late arrivals get its full duration.
   local elapsed=max(0,t-max(c.arrival,p.start))
   entry=1-M.envelope(c,c.arrival+elapsed)
  end
  a=q.amount*entry
  horizontal=arcGain and entry or a
 else
  a=smooth((t-p.start)/max(.01,p.finish-p.start))*q.amount
  horizontal=a
 end
 local X,Y,Z=mix(p.x,wantX,horizontal),mix(p.y,wantY,a),mix(p.z,wantZ,horizontal)
 -- One bearing and range interpolation. Track the continuous target
 -- bearing through the seam without choosing a new side mid-turn.
 if lateRadius and horizontal<1 then
  local start=atan2(p.z-sz,p.x-sx)
  local old=p.wideHeading or start
  local goal=old+angleDelta(atan2(wantZ-sz,wantX-sx),old)
  p.wideHeading=goal
  if horizontal>0 then
   local bearing=start+(goal-start)*horizontal
   -- Preserve the endpoints, keep a quarter of the initial radial
   -- attack and spend the rest as the scored pan starts to brake.
   local radial=horizontal
   if p.wideEase602 and dist>lateRadius then radial=horizontal*(.25+.75*horizontal) end
   local radius=mix(lateRadius,dist,radial)
   X,Z=sx+radius*cos(bearing),sz+radius*sin(bearing)
  end
 -- A short late handover can also cut inside the minimum reach
 -- between two legal commands. Preserve its bearing, height and owner.
 elseif horizontal>0 and horizontal<1 and t>p.start and family=='wide' and
    q.cue and dropSupport and q.amount==1 and regional and p.start>c.settle and
    p.y>=ground+.5 and sy-p.y>=12 then
  local dx,dz=X-sx,Z-sz
  local r2=dx*dx+dz*dz
  if r2>=9 and r2<144 then
   local parked=(p.x-sx)^2+(p.z-sz)^2
   if parked>=144 and parked<=330^2 then
    local gain=12/sqrt(r2)
    X,Z=sx+dx*gain,sz+dz*gain
   end
  end
 end
 -- Ordinary floor membership resumes outside the admitted drop lease.
 if floorHead and not (focused or dropSupport) then Y=ground-.22 end
 if (X-sx)^2+(Z-sz)^2<9 then return tx,ty,tz,false end
 p.claimTime563=t;p.claimFocus563=focused and p.focus or nil;p.dropMotion569=dropSupport and true or nil
 return X,Y,Z,true,focal and q.amount>=.999 and c.arrival or nil,focused and p.focus or nil
end
-- The phrase keeps this rejected sample, its reach, vertical aim and
-- optics. Only defer an opposing pan during the first eighth note of
-- the return. An existing motor and a recent successful handover are
-- required. Any other fallback, owner change or new cue ends the bridge.
function M.returnPan604(q,ix,iz,physical,owner,ang,reach)
 if not q or q.phase~='post_drop' or q.cue or q.followCue or q.withdrawal or q.amount~=1 or
    (owner~='phrase' and owner~='measured') or
    not finite(reach) or reach<12 or reach>330 or not finite(ang) then return ang end
 local col=heads[ix];local p=col and col[iz]
 if not p or p.key~=q.key or p.gap604~=q.t then return ang end
 local pc=type(physical)=='table' and physical[ix]
 local st=pc and pc[iz]
 if not st or not finite(st.t) or st.t>q.t or not finite(st.poseAng) or
    not finite(st.reach) or st.reach<12 or st.reach>330 or
    not finite(st.poseReach) or st.poseReach<12 or st.poseReach>330 then return ang end
 if not (st.aimOwner803=='story556' and st.t==p.seen or
         st.aimOwner803==owner and p.lastGap604==st.t) then return ang end
 local turn=angleDelta(ang,st.poseAng)
 if abs(turn)<=pi*2/3 or reach>=st.reach then return ang end
 -- Keep the pan if it travels with the score. The rejected aim is
 -- used only to distinguish opposite motion, never sent to the motor.
 if st.aimOwner803=='story556' and angleDelta(p.bearing604,st.poseAng)*turn>=0 then return ang end
 p.lastGap604=q.t
 return st.poseAng
end

-- Exact successful command identity, not camera proximity or an inferred region.
-- Reserve existing eligible AUTO heads through the build and release.
-- Stable world membership, not a beat gate; the core lease ramps brightness.
function M.reserve568(q,ix,iz,ring)
 local c=q and (q.cue or q.followCue)
 if not c or c.phase~='drop' or not q.focuses or #q.focuses==0 or q.amount<.999 then return false end
 if q.phase~='pre_drop' and q.phase~='drop_release' and q.phase~='drop_followthrough' then return false end
 return ring<=2 or hash(tostring(ix)..':'..tostring(iz)..':'..c.id)%100<76
end
function M.focused563(q,ix,iz)
 local col=heads[ix];local p=col and col[iz]
 return p~=nil and p.key==q.key and p.claimTime563==q.t and p.claimFocus563~=nil and q.focuses and q.focuses[p.claimFocus563]~=nil
end
function M.ownsDropMotion569(q,ix,iz)
 local col=heads[ix];local p=col and col[iz]
 return p~=nil and p.key==q.key and p.claimTime563==q.t and p.dropMotion569==true
end
function M.hasVisibleExit569(q,ix,iz)
 local col=heads[ix];local p=col and col[iz]
 return p~=nil and p.key==q.key and p.claimTime563==q.t and p.exitPlan569~=nil
end
-- One bounded reservation per drop; stable station IDs, no camera-ranked churn.
-- Never allocate a new station, ray, or optical permission. Ordinary selection
-- resumes outside the movement lease; unavailable mounts simply stay absent.
function M.cloudCohort570(q,candidates,quota,ground,identity,state)
 local c=q and (q.cue or q.followCue)
 if not c or c.phase~='drop' or not q.focuses or #q.focuses==0 or q.amount<.999 or type(identity)~='function' then return nil,nil end
 if state and state.key==q.key then return state,state end
 if q.phase~='pre_drop' or q.t>=c.arrival-.60 then return nil,nil end
 local options,count={{},{}},0
 for _,v in ipairs(candidates or {})do
  local x,z=identity(v)
  if x and z and (v.bank==1 or v.bank==2) and finite(v.x) and finite(v.y) and finite(v.z) then
   local focus,travel=M.pickFocus(q.focuses,v.x,v.y,v.z,ground,0,x,z,v.x+95,ground+18,v.z)
   if focus then
    local id=tostring(x)..':'..tostring(z)
    options[v.bank][#options[v.bank]+1]={id=id,cost=(travel or 0)+.18*(hash(id..c.id)%100)/100}
    count=count+1
   end
  end
 end
 if count==0 then return nil,nil end
 local chosen={key=q.key,ids={},count=0,start=q.t}
 for bank=1,2 do
  table.sort(options[bank],function(a,b)if a.cost==b.cost then return a.id<b.id end;return a.cost<b.cost end)
  for i=1,min(max(0,floor(quota)),#options[bank])do local id=options[bank][i].id;chosen.ids[id]=true;chosen.count=chosen.count+1 end
 end
 return chosen,chosen
end
function M.cloudReserved570(q,state,x,z)
 return q and state and state.key==q.key and x and z and state.ids[tostring(x)..':'..tostring(z)]==true or false
end
function M.adaptiveExit570(q,ix,iz)
 local col=heads[ix];local p=col and col[iz]
 return p~=nil and p.key==q.key and p.claimTime563==q.t and p.adaptiveExit570==true
end
-- Explicit short mechanical performance allowance, not optical authority.
-- Caller must still own the current authenticated story and normal motor.
function M.releaseBoost(q,t)
 if not q or not q.cue or q.phase~='drop_release' or not finite(t) then return 1 end
 local elapsed=t-q.cue.arrival
 if elapsed<0 or elapsed>=.85 then return 1 end
 return 1+.65*(1-smooth((elapsed-.20)/.65))
end
-- Studio-only simulation. A private desk must never invalidate the
-- paused game’s focus lock, motor leases, release history or sweep timers.
-- Immutable registered score data and scratch rows remain shared.
function M.rehearse1177(s,fn,...)
 local a,b,c,d,e,f,g,h,i=stage,heads,lastSerial,nextReap,focusLock,tailReason571,generation,lastTime,active
 stage,heads,lastSerial,nextReap=s.stage,s.heads or {},s.serial,s.reap or 0
 focusLock,tailReason571,generation,lastTime,active=s.lock,s.reason,s.gen or 0,s.time,s.active or false
 local ok,r,why=pcall(fn,...)
 s.stage,s.heads,s.serial,s.reap=stage,heads,lastSerial,nextReap
 s.lock,s.reason,s.gen,s.time,s.active=focusLock,tailReason571,generation,lastTime,active
 stage,heads,lastSerial,nextReap,focusLock,tailReason571,generation,lastTime,active=a,b,c,d,e,f,g,h,i
 return ok,r,why
end
return M
