-- PASS488: source-identified production treatment, committed before playback.
-- One relative-composition consumer, NO new attacks, hard-dark, flash, structure,
-- tempo or source-time authority. Existing dev487 optical hit release wins.
local V=...
local M={VERSION='dev499-source-event-performance-1',SCHEMA=1}
local Phaser=V.require('DirectorPhaser488')
local Craft=V.require('DirectorSceneCraft489')
local Spatial=V.require('DirectorSpatialScore490')
local Supplementary510=V.require('DirectorSupplementaryScore510')
local Formation=V.require('DirectorFormation491')
local Sequence=V.require('DirectorSequence493')
local Phrase=V.require('DirectorPhraseContinuity494')
local Landmark=V.require('DirectorLandmarkHierarchy495')
local ReturnVariation=V.require('DirectorReturnVariation496')
local Anticipation=V.require('DirectorAnticipation497')
local Sentence=V.require('DirectorMusicalSentence498')
local Laser499=V.require('DirectorLaserPerformance499')
local SettingsAuthority=V.require('SettingsAuthority882')
local ColorStory534=V.require('DirectorColorStory534')
local Dialogue537=V.require('DirectorSupportDialogue537')
local BeamSupport545=V.require('DirectorBeamSupport545')
local FixtureReservation549=V.require('DirectorFixtureReservation549')
local MotifTreatment555=V.require('DirectorMotifTreatment555')
local Concert=V.require('DirectorConcert1175')
local LaserStory556=V.require('DirectorLaserStory556')
local atlas=nil
local min,max,abs,floor=math.min,math.max,math.abs,math.floor
local function valid(n)return type(n)=='number' and n==n and abs(n)<1e8 end
local function num(n,default)n=tonumber(n);return valid(n) and n or default end
local function clamp(n,a,b)return min(b,max(a,num(n,a)))end
local function hash(s)
 local h=1733;s=tostring(s or '')
 for i=1,#s do h=(h*131+s:byte(i))%2147483647 end
 return h
end
local profiles={
 headliner={gestures={'reveal','exchange','recall'},contrast=.34,stagger=.065,motion=.10,spread=.14,lead='beam',support='floor',texture='environment',reserve=.18},
 laser_architect={gestures={'exchange','wave','recall'},contrast=.42,stagger=.095,motion=.20,spread=.18,lead='beam',support='fixture',texture='environment',reserve=.22},
 cinematic={gestures={'arc','reveal','resolve'},contrast=.48,stagger=.035,motion=.28,spread=.12,lead='environment',support='beam',texture='floor',reserve=.35},
 bass_destroyer={gestures={'pressure','exchange','reveal'},contrast=.38,stagger=.045,motion=.13,spread=.16,lead='floor',support='beam',texture='fixture',reserve=.20},
 trance_dream={gestures={'wave','arc','recall'},contrast=.31,stagger=.075,motion=.21,spread=.20,lead='beam',support='environment',texture='fixture',reserve=.25},
 underground={gestures={'still','reserve','exchange'},contrast=.56,stagger=.12,motion=.33,spread=.06,lead='fixture',support='floor',texture='beam',reserve=.40},
 chaos={gestures={'fracture','exchange','pressure'},contrast=.44,stagger=.085,motion=.17,spread=.17,lead='beam',support='fixture',texture='floor',reserve=.24}}
M.PROFILES=profiles
-- Identity is the actual bundled digest or runtime-verified imported identity.
-- A filename alone, an old cache key or an unverified stream cannot use the atlas.
function M.recording(path,digest)
 if type(digest)~='string' or #digest~=64 then return nil end
 if atlas==nil then atlas=V.require('DirectorRecordingEvidence488') end
 local x=atlas.tracks[path]
 if x and x.sha==digest then return x end
end
local function find(rows,t)
 local a,b=1,#rows
 while a<=b do
  local mid=floor((a+b)/2);local r=rows[mid]
  if t<r[1] then b=mid-1 elseif t>=r[2] then a=mid+1 else return r,mid end
 end
end
local function featureDistance(a,b)
 local d=0;for i=3,7 do d=d+abs(a[i]-b[i]) end;return d/5
end
-- For imports only: conservative *texture* recurrence over four ordered
-- subwindows, never a claim of matching melody or actual meter. The raw
-- samples are cache reads, not decoder work. At most 384*16 probes/song.
function M.importEvidence(track,read)
 if type(track)~='table' or track.recordingSilent or not valid(track.duration) or track.duration<=0 then return nil end
 local duration=track.duration;local trusted=track.tempoVerified==true
 local secondsAt=read.secondsAtBeat;local positionAt=read.positionAtSeconds
 local meter=track._meter1177 or 4 -- listener override or assumed grouping, never a meter detector
 local _,endBeat=0,nil
 if trusted and positionAt then _,endBeat=positionAt(track,duration) end
 local step=meter*4
 if valid(endBeat) then step=max(step,step*math.ceil(endBeat/(step*384))) end
 local stride=max(6,duration/384)
 local rows,fp,variation={},{},{};local start=0;local i=0
 while start<duration-.001 and i<384 do
  i=i+1
  local finish=trusted and secondsAt and min(duration,num(secondsAt(track,i*step),duration)) or min(duration,i*stride)
  if finish<=start then finish=min(duration,start+stride) end
  local accum={0,0,0,0,0};local fingerprint={};local active=0;local samples=0
  for part=1,4 do
   local group={0,0,0,0,0};local count=0
   for k=1,4 do
    local t=start+(finish-start)*((part-1)*4+k-.5)/16
    local vector=read.features(track,t)
    if vector and not (read.silence and read.silence(track,t)) then
     count=count+1;active=active+1
     for j=1,5 do group[j]=group[j]+clamp(vector[j],0,1) end
    end
    samples=samples+1
   end
   for j=1,5 do accum[j]=accum[j]+group[j];fingerprint[#fingerprint+1]=group[j]/4 end
  end
  if active>0 then for j=1,5 do accum[j]=accum[j]/active end end
  local sum=accum[2]+accum[3]+accum[4]
  if sum>0 then for j=2,4 do accum[j]=accum[j]/sum end end
  local confidence=active/samples*(trusted and .70 or .44)
  local r={start,finish,accum[1],accum[2],accum[3],accum[4],accum[5],0,0,0,confidence,active>0 and -20 or -120}
  local old=rows[#rows]
  if old then r[8]=clamp(featureDistance(r,old)*2.6,0,1) end
  local range=0
  for j=1,5 do local a,b=1,0;for k=0,3 do local x=fingerprint[k*5+j];a=min(a,x);b=max(b,x) end;range=range+b-a end
  if trusted and confidence>=.55 and range>.16 and finish-start>=3 then
   for j=1,#rows-1 do
    if rows[j][11]>=.55 and variation[j]>.16 and abs(rows[j][3]-r[3])<.18 and (finish-start)/(rows[j][2]-rows[j][1])>=.80 and (finish-start)/(rows[j][2]-rows[j][1])<=1.25 then
     local d=0;for k=1,#fingerprint do d=d+abs(fingerprint[k]-fp[j][k]) end
     local sim=1-d/#fingerprint
     if sim>=.945 and sim>r[10] then r[9],r[10]=j,sim end
    end
   end
  end
  rows[#rows+1]=r;fp[#fp+1]=fingerprint;variation[#variation+1]=range;start=finish
 end
 if #rows==0 or start<duration-.001 then return nil end
 return {sha=track.contentHash or track._streamIdentity,duration=duration,rows=rows,source='cached_import_spectral_texture',assumedMeter=meter,gridVerified=trusted,step=step}
end
-- Convert one bounded whole-song evidence book into a committed treatment.
-- A verified attack is read from the existing dev487 clock only: never move,
-- manufacture or repeat it, never infer "drop" from a novelty peak.
local function compileTreatment(evidence,style,clock,identity,windows,legacy495)
 if type(evidence)~='table' or type(evidence.rows)~='table' or #evidence.rows<1 or #evidence.rows>384 then return nil end
 local prof=profiles[style];if not prof then return nil end
 local rows=evidence.rows;local prevEnd=0
 for i,r in ipairs(rows) do
  if type(r)~='table' or not valid(r[1]) or not valid(r[2]) or abs(r[1]-prevEnd)>.002 or r[2]<=r[1] then return nil end
  for k=3,11 do if not valid(r[k]) then return nil end end
  if r[9]~=floor(r[9]) or r[9]<0 or r[9]>max(0,i-2) then return nil end
  prevEnd=r[2]
 end
 if abs(prevEnd-num(evidence.duration,0))>.002 then return nil end
 local plan={version=M.VERSION,director=style,source=evidence.source or 'original_stereo_pcm',
  identity=tostring(identity or evidence.sha or 'unknown'),duration=evidence.duration,scenes={},acts={},blocks={},
  sourceClock='original_song_seconds',grid=evidence.gridVerified==false and 'source_seconds_only' or 'existing_grid',
  authorizesHit=false,authorizesBlackout=false,authorizesFlash=false,authorizesStructure=false}
 local hits={};local previous=-1
 -- Every reservation (including finale) requires the same recording identity.
 -- Unmatched analysis must not borrow an accent from a different recording.
 if clock and type(clock.sha)=='string' and #clock.sha==64 and clock.sha==evidence.sha then
  for _,h in ipairs(clock.rows or {}) do
   if valid(h[1]) and h[1]>=previous and h[1]>=0 and h[1]<plan.duration and valid(h[3]) and h[3]>=0 and h[3]<=1 and (h[2]=='lift' or h[2]=='hit' or h[2]=='return') then
    hits[#hits+1]=h;previous=h[1]
   end
  end
  plan.recordedHits489=hits
 end
 -- Compare the strongest attack with independently corroborated sustained
 -- lifts. This changes only relative show reservations, never hit execution.
 local hierarchy=Landmark.build(rows,windows,legacy495 and {} or hits,style,plan.grid)
 local stride=max(1,floor((evidence.step or 16)/16));local perBlock=max(1,floor(8/stride));local perAct=max(1,floor(32/stride))
 local bi,ai=0,0;local hitIndex=1
 local seed=hash(plan.identity..'|'..style)
 local sceneHit={}
 for i,r in ipairs(rows) do
  if (i-1)%perBlock==0 then
   bi=bi+1;local last=min(#rows,i+perBlock-1)
   local block={index=bi,first=i,last=last,start=r[1],finish=rows[last][2],reserve=prof.reserve,peak=nil,lead=(seed+bi*3)%4+1}
   while hitIndex<=#hits and hits[hitIndex][1]<block.start do hitIndex=hitIndex+1 end
   local j=hitIndex;local candidates={}
   while j<=#hits and hits[j][1]<block.finish do
    local h=hits[j];candidates[#candidates+1]=h
    if not block.peak or h[3]>block.peak[3] then block.peak=h end
    j=j+1
   end
   block.peak=Landmark.select(hierarchy,candidates,block.peak,style,false)
   hitIndex=j;plan.blocks[bi]=block
  end
  if (i-1)%perAct==0 then
   ai=ai+1;local last=min(#rows,i+perAct-1)
   plan.acts[ai]={index=ai,first=i,last=last,start=r[1],finish=rows[last][2],
     intent=i==1 and (last==#rows and 'exposition_to_resolution' or 'establish') or (last==#rows and 'return_and_resolve' or 'develop')}
  end
  local block=plan.blocks[bi]
  if block.peak and block.peak[1]>=r[1] and block.peak[1]<r[2] then sceneHit[i]=block.peak end
  local conf=clamp(r[11],0,1);local energy=clamp(r[3],0,1)
  local prior=rows[i-1];local delta=prior and energy-clamp(prior[3],0,1) or 0
  local root=r[9]>0 and plan.scenes[r[9]] or nil
  local action='develop'
  if conf<.50 then action='hold'
  elseif i==1 then action='establish'
  elseif i==#rows then action='resolve'
  elseif delta<-.17 then action='thin'
  elseif root and r[10]>=.88 then action='reprise'
  elseif delta>.16 or r[8]>.48 then action='open'
  elseif energy<.22 then action='hold' end
  local lead=root and root.lead or block.lead
  if not root and action=='open' then lead=(lead+i)%4+1 end
  local motif=root and root.motif or ('visual_'..i)
  -- Review several options using musical purpose, continuity and restraint;
  -- don't choose every scene from a random bank of complete shows.
  local allowed={unpack(prof.gestures)}
  allowed[#allowed+1]='reserve';allowed[#allowed+1]='still'
  if action=='reprise' then allowed[#allowed+1]='recall' end
  if action=='resolve' then allowed={'resolve'} elseif action=='hold' then allowed={'still','reserve'} end
  local old=plan.scenes[i-1];local earlier=plan.scenes[i-2];local best=nil
  for k,g in ipairs(allowed) do
   local value=(#allowed-k)*.04
   if action=='reprise' and g=='recall' then value=value+.5 end
   if action=='thin' and (g=='reserve' or g=='still') then value=value+.45 end
   if action=='open' and (g=='reveal' or g=='exchange' or g=='wave') then value=value+.24 end
   if old and old.gesture==g then value=value-.20 end
   if earlier and old and earlier.gesture==g and old.gesture==g and action~='hold' then value=value-.9 end
   if block.peak and not sceneHit[i] and g=='pressure' then value=value-.25 end
   if sceneHit[i] and (g=='pressure' or g=='reveal' or g=='fracture') then value=value+.20 end
   value=value+((seed+i*17+k*37)%71)*.0001
   if not best or value>best.score then best={gesture=g,score=value} end
  end
  local isReserve=block.peak and block.peak[1]>=r[2] and action~='reprise'
  local contrast=prof.contrast*(action=='hold' and .25 or action=='thin' and .80 or 1)
  if conf<.50 then contrast=contrast*.35 end
  if isReserve then contrast=contrast*(1-prof.reserve) end
  local role=prof.lead;local support=prof.support
  -- Register is a descriptive acoustic band, NOT a source-separated instrument.
  if conf>=.55 and r[4]>r[5]+.20 and style=='bass_destroyer' then role,support='floor','beam'
  elseif conf>=.55 and r[6]>r[4]+.08 and style=='cinematic' then role,support='environment','beam' end
  local scene={index=i,start=r[1],finish=r[2],block=bi,act=ai,action=action,gesture=best.gesture,
   motif=motif,recursFrom=root and r[9] or nil,recurrenceSimilarity=root and r[10] or nil,
   lead=lead,reverse=(style=='chaos' and (seed+i)%2==0) or style=='trance_dream' and i%2==0,
   contrast=contrast,confidence=conf,stagger=prof.stagger,motionRestraint=prof.motion,spread=prof.spread,
   leadBus=role,supportBus=support,textureBus=prof.texture,energy=energy,novelty=r[8],
   candidateScore=best.score,reviewedOptions=#allowed,reserveFor=block.peak and block.peak[1] or nil,
   payoff=sceneHit[i] and sceneHit[i][1] or nil,peakStrength=sceneHit[i] and sceneHit[i][3] or nil,
   sourceProof=plan.source,reason=action..': '..best.gesture..' on '..plan.source}
  plan.scenes[i]=scene
 end
 local finalAct=plan.acts[#plan.acts];local finaleCandidates={}
 for _,block in ipairs(plan.blocks) do
  if block.last>=finalAct.first and block.peak then
   finaleCandidates[#finaleCandidates+1]=block.peak
   if not plan.finale or block.peak[3]>plan.finale[3] then plan.finale=block.peak end
  end
 end
 plan.finale=Landmark.select(hierarchy,finaleCandidates,plan.finale,style,true)
 plan.landmarkHierarchy495=Landmark.seal(hierarchy)
 if plan.finale then for _,scene in ipairs(plan.scenes) do
  if plan.finale[1]>=scene.start and plan.finale[1]<scene.finish then scene.finalPayoff=plan.finale[1] end
 end end
 -- Rehearse the relative gesture sequence as a whole before role and spatial
 -- decoration. Source actions, motif identity, bank, peaks and times stay fixed.
 plan.sequence493=Sequence.rehearse(plan,prof,windows)
 Craft.decorate(plan,evidence,windows)
 plan.phraseRehearsal494=Phrase.decorate(plan,windows,Phaser,Craft)
 plan.returnVariation496=ReturnVariation.decorate(plan,windows)
 plan.anticipation497=Anticipation.decorate(plan,windows)
 plan.sentence498=Sentence.decorate(plan,windows)
 local priorDialogue=Dialogue537.prepare(plan,windows)
 BeamSupport545.prepare(plan,windows,priorDialogue)
 FixtureReservation549.prepare(plan)
 Spatial.decorate(plan,windows)
 plan.spatialStory509=Spatial.prepareStory509(plan,windows)
 plan.supplementary510=Supplementary510.decorate(plan,windows)
 local result=Formation.decorate(plan)
 MotifTreatment555.register(result,windows)
 LaserStory556.register(result,evidence,clock)
 return result
end
-- Independent full-plan comparison protects the previous committed treatment.
-- Only pay for a second compile when landmark priorities actually changed.
function M.compile(evidence,style,clock,identity,windows)
 local candidate=compileTreatment(evidence,style,clock,identity,windows,false)
 if not candidate then return nil end
 local h=candidate.landmarkHierarchy495
 if h.changed==0 and not h.finaleChanged then h.accepted=true;return candidate end
 local baseline=compileTreatment(evidence,style,clock,identity,windows,true)
 if not baseline then return nil end
 local x=candidate.sequence493 and candidate.sequence493.selected
 local y=baseline.sequence493 and baseline.sequence493.selected
 local a,b=candidate.phraseRehearsal494,baseline.phraseRehearsal494
 local reason
 if not x or not y or not a or not b then reason='missing_rehearsal'
 elseif x.unjustifiedRuns>y.unjustifiedRuns then reason='new_unjustified_repetition'
 elseif x.preparationContrast<y.preparationContrast then reason='lost_preparation_contrast'
 elseif x.anchorMatches<y.anchorMatches then reason='lost_motif_anchor'
 elseif x.sustainedContinuity<y.sustainedContinuity or a.sustained<b.sustained then reason='lost_sustained_continuity'
 elseif a.replies<b.replies then reason='lost_support_reply' end
 if reason then
  local old=baseline.landmarkHierarchy495;old.accepted=false;old.rejection=reason;old.proposed={changed=h.changed,finaleChanged=h.finaleChanged,qualified=h.qualified,blocks=h.blocks,finale=h.finale};old.qualified=h.qualified;old.reviewed=h.reviewed
  return baseline
 end
 h.accepted=true;h.comparedBaseline=true
 return candidate
end
local cache=setmetatable({},{__mode='k'})
local music,custom,audio
-- Pass1126: built-in track objects live for the entire process. Weak keys
-- alone therefore never evict their compiled graphs. Bound both levels.
local trackLRU576,planLRU576={},{}
local maxTracks576,maxPlans576=4,8
local stats576={hits=0,compiles=0,evictions=0,trackEvictions=0}
local function forgetPlans576(owner)
 for i=#planLRU576,1,-1 do if planLRU576[i].owner==owner then table.remove(planLRU576,i) end end
end
local function touchTrack576(track)
 if trackLRU576[#trackLRU576]==track then return end
 for i=1,#trackLRU576 do if trackLRU576[i]==track then table.remove(trackLRU576,i);break end end
 trackLRU576[#trackLRU576+1]=track
 if #trackLRU576>maxTracks576 then
  local old=table.remove(trackLRU576,1);forgetPlans576(cache[old]);cache[old]=nil;stats576.trackEvictions=stats576.trackEvictions+1
 end
end
local function touchPlan576(owner,style,plan)
 local last=planLRU576[#planLRU576]
 if last and last.plan==plan then return end
 for i=1,#planLRU576 do if planLRU576[i].plan==plan then local row=table.remove(planLRU576,i);planLRU576[#planLRU576+1]=row;return end end
 planLRU576[#planLRU576+1]={owner=owner,style=style,plan=plan}
 if #planLRU576>maxPlans576 then
  local old=table.remove(planLRU576,1)
  if old.owner.plans[old.style]==old.plan then old.owner.plans[old.style]=nil end
  -- Do not mutate a graph that a currently rendering frame may still own.
  stats576.evictions=stats576.evictions+1
 end
end
function M.cacheAudit576()
 return {tracks=#trackLRU576,plans=#planLRU576,maxTracks=maxTracks576,maxPlans=maxPlans576,hits=stats576.hits,compiles=stats576.compiles,evictions=stats576.evictions,trackEvictions=stats576.trackEvictions}
end
function M.forTrack(track,a,style)
 if type(track)~='table' or type(a)~='table' or track.myBeat or not profiles[style] then return nil end
 music=music or V.require('RaveMusic');custom=custom or V.require('CustomMusic');audio=audio or V.require('DirectorAudioEvidence483')
 local current=cache[track]
 -- Invalidate before any motion or supporting effects can see the old proof.
 if track.custom and current and current.evidence and current.import612 and
    not V.require('DirectorImportPerformance612').matches(current.import612,track) then
  forgetPlans576(current);cache[track]=nil;current=nil
 end
 local clock=a.recordingImpactClock486
 local hashKey=tostring(track.contentHash or track._streamIdentity or '')
 if not current or current.revision1175~=Concert.revision or current.analysis~=a or current.revision~=a.correctionRevision or current.clock~=clock or current.hash~=hashKey or current.duration~=track.duration or current.key~=track.spectrumKey or current.tempoMap~=track.tempoMap or current.analysisKey~=track.analysisKey or current.tempoVerified~=track.tempoVerified then
  if current then forgetPlans576(current) end
  current={analysis=a,revision1175=Concert.revision,revision=a.correctionRevision,clock=clock,hash=hashKey,duration=track.duration,key=track.spectrumKey,tempoMap=track.tempoMap,analysisKey=track.analysisKey,tempoVerified=track.tempoVerified,plans={}}
  cache[track]=current
  local evidence
  if music.canonicalOriginal801(track) then
   local pcm=audio.match(track,a)
   if pcm then evidence=M.recording(track.file,pcm.audioSha256) end
  elseif track.custom and custom.productionEvidence488 then
   evidence=custom.productionEvidence488(track,M)
  end
  if evidence and math.abs(evidence.duration-num(a.duration,evidence.duration))<=.85 then
   current.evidence=evidence
   if evidence.source=='cached_import_spectral_texture' then
    current.windows=evidence.windows489
    current.import612=V.require('DirectorImportPerformance612').get(evidence)
   else
    local path=track.file
    if track.custom then for id,rec in pairs(atlas.tracks)do if rec==evidence then path=id;break end end end
    current.windows=Craft.stockEvidence(path,evidence)
    current.eventPath499=path
   end
  end
 end
 touchTrack576(track)
 if not current.evidence then return nil end
 -- Preserve retry behavior on a failed compilation. Only successful plans
 -- enter the bounded cache; false is not a permanent negative result.
 if not current.plans[style] then
  stats576.compiles=stats576.compiles+1
  local plan=M.compile(current.evidence,style,clock,current.evidence.sha,current.windows)
  current.plans[style]=plan or false
 else stats576.hits=stats576.hits+1 end
 local plan=current.plans[style]
 if plan then touchPlan576(current,style,plan) end
 if plan and current.import612 and plan.eventScore499==nil then
  local a=current.import612
  plan.eventScore499=Laser499.compile(a.file,a.sha,plan,nil,a) or false
  if plan.eventScore499 then Formation.prepare507(plan,plan.eventScore499) end
 end
 if plan and current.eventPath499 and plan.eventScore499==nil then
  plan.eventScore499=Laser499.compile(current.eventPath499,current.evidence.sha,plan) or false
  if plan.eventScore499 then Formation.prepare507(plan,plan.eventScore499) end
 end
 return plan or nil
end
function M.attach(s,track,a,style,t,get)
 s.directorProduction488=nil
 local plan=M.forTrack(track,a,style)
 if plan then s.directorProduction488=M.at(plan,t,get) end
 -- Second return is read-only source provenance for the settings readout.
 return s,plan and plan.source or nil
end
function M.at(plan,t,get)
 if type(plan)~='table' or not valid(t) then return nil end
 local scenes=plan.scenes;local lo,hi=1,#scenes;local scene=nil
 while lo<=hi do local mid=floor((lo+hi)/2);local q=scenes[mid]
  if t<q.start then hi=mid-1 elseif t>=q.finish then lo=mid+1 else scene=q;break end end
 if not scene then return nil end
 local u=(t-scene.start)/(scene.finish-scene.start)
 local bank={Phaser.attributes(scene,u,1),Phaser.attributes(scene,u,2),Phaser.attributes(scene,u,3),Phaser.attributes(scene,u,4)}
 -- Preparation is advice for the existing physical motion system only.
 -- No change to aim, aperture or attack priority from a guessed section.
 local p=scene.reserveFor;local leadTime=clamp((scene.finish-scene.start)*.22,.25,2.5)
 local prep=p and t<p and t>=p-leadTime and (t-(p-leadTime))/leadTime or nil
 local preparation=nil
 local attacks=plan.recordedHits489
 if attacks then
  local a,b=1,#attacks
  while a<=b do local m=floor((a+b)/2);if attacks[m][1]<=t+.12 then a=m+1 else b=m-1 end end
  local h=attacks[a]
  if h and h[1]-t<=2.5 and h[3]>=.65 and (h[2]=='hit' or h[2]=='lift') then
   local target=scene
   for j=scene.index,min(scene.index+2,#scenes)do if h[1]>=scenes[j].start and h[1]<scenes[j].finish then target=scenes[j];break end end
   preparation={time=h[1],confidence=h[3],bank=target.lead-1,source='authenticated_recorded_attack',allowLight=false,allowFlash=false,allowFixtureBirth=false}
  end
 end
 local frame={scene=scene,bank=bank,time=t,progress=u,preparing=prep,preparation489=preparation,
  sourceClock=plan.sourceClock,planId=plan.identity..':'..plan.director,grid=plan.grid,eventScore499=plan.eventScore499,
  authorizesHit=false,authorizesFlash=false,authorizesBlackout=false,authorizesStructure=false}
 if type(get)=='function' and get('raveColorStory534')=='on' and get('raveFamilyColor531')=='on' then
  frame.colorStory534=ColorStory534.forScene(plan,scene,get,Craft.prepareCreative530)
 end
 if type(get)=='function' and get('raveSupportDialogue537')=='on' then
  frame.fixtureReservation549=FixtureReservation549.next(plan,scene)
  frame.supportDialogue537=Dialogue537.forScene(plan,scene)
  if not frame.supportDialogue537 then frame.beamSupport545=BeamSupport545.forScene(plan,scene) end
  if not frame.supportDialogue537 and not frame.beamSupport545 then frame.recallTreatment555=MotifTreatment555.forScene(plan,scene) end
 end
 if type(get)=='function' and get('raveCreativeEmphasis530')=='on' then
  frame.creativeRole530=Craft.prepareCreative530(plan,scene,get)
 end
 return frame
end
local owned={manual=true,user=true,authored=true,safety=true}
local function on(x)return x==true or x=='on' end
local function setting(get,k)if get then return get(k) end end
function M.musicalLevel523(value)
 local requested=clamp(num(value,100)/100,0,5)
 return min(1,requested),max(1,requested)
end
function M.veto(s,get)
 if s.raveEnabled==false or setting(get,'raveEnabled')=='off' or on(s.manualLaserOff) or on(s.livingHardOff) or on(s.fakeDrop) or on(s.raveBlackout) or num(s.raveBlackout,0)>=.20 or on(s.playerMusicSilence) or
  on(s.livingAuthoredPriority) or on(s.livingAuthoredProfile) or on(s.authoredOwnsBlackout) or on(s.authoredOwnsMovement) or on(s.authoredOwnsLaserBrightness) or on(s.authoredOwnsIntensity) or
  on(s.manualLaserPatternLock) or on(s.manualMovementLock) or on(s.manualFixtureMovementLock) or on(s.lightingManualMovementLock) or
  owned[s.executionOwnerIntensity] or owned[s.executionOwnerMovement] or owned[s.executionOwnerPalette] or
  num(s.authoredCuePulse,0)>.001 or num(s.laserBusGate,0)<=.001 or num(s.blackout,0)>=.20 or num(s.lightingPreDropBlackout,0)>=.20 or
  s.executionPrepositionState=='dark_move' or s.directorSharedStage=='pre_drop' or s.directorSharedStage=='blackout' or s.directorSharedStage=='fake_drop' then return 'protected_owner_or_dark_state' end
 local mode=setting(get,'raveLaserPattern');local lasers=setting(get,'raveLasers')
 if mode and mode~='mixed' and mode~='auto' or lasers=='off' or lasers=='0' or setting(get,'raveShowType') and setting(get,'raveShowType')~='director' then return 'manual_settings' end
 if num(s.lightingDropRelease,0)>.001 or num(s.sourceImpactEnvelope486,0)>.001 or (s.directorEventImpact804 and s.directorEventImpact804~=0) or (s.directorEventPrepare804 and s.directorEventPrepare804~=0) then return 'existing_source_hit_authority' end
 return nil
end
-- Single final consumption point: modify admitted macro-bank levels and movement
-- speed only. Never multiply the bus gate, global shutter, palette, drop envelope,
-- NPC, fog settings, or user-authored channels. Positive values stay positive.
function M.apply(s,plan,t,get)
 s.directorProduction488=nil
 if not plan or not valid(t) then return s end
 local frame=M.at(plan,t,get);if not frame then return s end
 s.directorProduction488=frame;return M.consume(s,get)
end
function M.consume(s,get)
 local frame=s.directorProduction488
 if not frame or frame.applied then return s end
 local why=M.veto(s,get);frame.blocked=why
 frame.motionOnly504=nil;frame.motionOnly506=nil
 -- Keep legacy broad/optical veto exactly as-is. The movement-only route is
 -- independent, sampled at the same source second and consumed ONLY by the
 -- existing world target composer. Never mark the broad frame as applied.
 if why then
  local reason=Spatial.partialReason504(s,frame.time,frame)
  local mode=setting(get,'raveLaserPattern');local lasers=setting(get,'raveLasers')
  local show=setting(get,'raveShowType');local master=setting(get,'raveEnabled')
  local motion=setting(get,'raveMovementEnergy')
  local story=M.musicalLevel523(setting(get,'raveMusicalStorytelling'))
  local movement=M.musicalLevel523(setting(get,'raveLaserChoreography'))
  if master==false or master=='off' or (mode~='mixed' and mode~='auto') or lasers=='off' or lasers=='0' or lasers==false or show~='director' or (motion and motion~='authored') then reason='manual_settings' end
  if story<=0 or movement<=0 then reason='creative_motion_off' end
  if reason and why=='protected_owner_or_dark_state' and reason~='manual_settings' and reason~='creative_motion_off' and not Spatial.partialReason504(s,frame.time,frame,true) then
   frame.motionOnly506=Laser499.sample(frame.eventScore499,frame.time,story*movement)
   frame.motionDecision504=frame.motionOnly506 and 'admitted_optical_lock_motion_only' or 'no_active_source_gesture'
   return s
  end
  if not reason and why=='protected_owner_or_dark_state' then
   frame.motionOnly504=Laser499.sample(frame.eventScore499,frame.time,story*movement)
   reason=frame.motionOnly504 and 'admitted_partial_motion_only' or 'no_active_source_gesture'
  end
  frame.motionDecision504=reason or why
  if why=='manual_settings' and SettingsAuthority.atmosphereSettings526(get) then
   Craft.attachAtmosphere526(s,frame,get,story)
  end
  return s
 end
 frame.motionDecision504='ordinary_composition'
 local story,storyScale=M.musicalLevel523(setting(get,'raveMusicalStorytelling'))
 frame.story=story
 local movement,motionScale=M.musicalLevel523(setting(get,'raveLaserChoreography'))
 -- Extra strength is an ordinary source-owned creative treatment only.
 -- Do not expand protected attack preparation, manual/dark/optical-only paths.
 local qualified=s.decoderQualified577==true and s.decoderAuthority576=='source'
 local mode=setting(get,'raveLaserPattern');local lasers=setting(get,'raveLasers')
 local automatic=(mode=='mixed' or mode=='auto') and setting(get,'raveShowType')=='director' and lasers~='off' and lasers~='0' and lasers~=false
 if qualified and automatic and not frame.preparation489 and not frame.scene.payoff and not frame.scene.finalPayoff and not s.manualDimmerLock and not s.manualFixtureDimmerLock then
  frame.storyContrast523=storyScale>1 and storyScale or nil
 end
 if story<=0 then frame.blocked='storytelling_off';return s end
 -- Only the existing decoder-qualified automatic treatment may use a
 -- cross-chapter lease. It has no authority outside the shared consumer.
 local arc=Phrase.at(frame.scene,frame.time)
 if arc and arc.kind~='sustain' and not Craft.replyAdmitted(s,arc.leadTo,get) then arc=nil end
 local phrase=arc and s.decoderQualified577==true and s.decoderAuthority576=='source' and Phrase.sample(arc,frame.scene,frame.time,frame.bank,frame.progress,story,Craft) or nil
 frame.phrase494=phrase
 local keys={'groupA','groupB','groupC','groupD'}
 for i,k in ipairs(keys) do
  if valid(s[k]) then
   local gain=1-story*.65*(1-(phrase and phrase.dimmers[i] or frame.bank[i].dimmer))
   -- Existing .4 minimum bank dimmer implies .61 minimum relative gain.
   s[k]=s[k]*Craft.contrast523(gain,.61,frame.storyContrast523)
  end
 end
 -- Do not change user-selected movement energy, width or pattern. Speed is
 -- bounded and independently eased for automatic mode only.
 local motion=setting(get,'raveMovementEnergy')
 if (not motion or motion=='authored') and movement>0 and valid(s.lightingMotionSpeed) then
  s.lightingMotionSpeed=s.lightingMotionSpeed*(1-movement*.6*(1-(phrase and phrase.motion or frame.bank[frame.scene.lead%4+1].motion)))
 end
 frame.applied=true
 Craft.attach(s,frame,get)
 local automaticMotion=not motion or motion=='authored'
 local combined=not automaticMotion and movement>0 and qualified and automatic and SettingsAuthority.combinedCoreSettings525(get) and not Spatial.partialReason504(s,frame.time,frame,false,true)
 if (automaticMotion or combined) and movement>0 then
  -- The approval trial restores ordinary core target composition only.
  -- Keep the user's legacy speed multiplier, all optical routes, supplementary
  -- admission, dark preparation and other experimental features unchanged.
  if automaticMotion then frame.supplementaryGain510=story*movement end
  if combined then frame.combinedMotion525=true;frame.motionDecision504='combined_ordinary_core_trial' end
  frame.spatial490=Spatial.sampleStory509(frame.scene,frame.time,story*movement,frame.eventScore499,frame.planId)
  if s.decoderQualified577==true and s.decoderAuthority576=='source' then
   local mode=setting(get,'raveLaserPattern');local lasers=setting(get,'raveLasers')
   local dynamic=(mode=='mixed' or mode=='auto') and setting(get,'raveShowType')=='director' and lasers~='off' and lasers~='0' and lasers~=false
   frame.laser499=Laser499.sample(frame.eventScore499,frame.time,story*movement,dynamic,dynamic)
   frame.reconcile509=dynamic and frame.laser499~=nil
   local book=frame.eventScore499
   if dynamic and motionScale>1 and not frame.preparation489 and not frame.scene.payoff and not frame.scene.finalPayoff and
      frame.sourceClock=='original_song_seconds' and frame.grid=='existing_grid' and type(book)=='table' and
      book.source=='recording_spectral_events_499' and book.allowHit==false and book.allowFlash==false and
      type(book.sha)=='string' and type(book.director)=='string' and frame.planId==book.sha..':'..book.director then
    frame.motionScale523=motionScale
   end
  end
  if automaticMotion and qualified and automatic and type(get)=='function' and
     s.directorSharedConductor and s.laserDirectorAuthority and not frame.preparation489 and
     not s.manualDimmerLock and not s.manualFixtureDimmerLock and not s.userEventOverride then
   LaserStory556.stage608(s,frame,get,story*movement,Craft)
  end
  if automaticMotion and setting(get,'raveEnsembleFormation491')=='on' then frame.formation491=Formation.sample507(frame.scene,frame.eventScore499,frame.time,story*movement) end
 end
 return s
end
-- Read-only rehearsal for the compiled treatment, separate from native optical
-- QA. It cannot certify actual screen visibility or perceived flash safety.
function M.review(plan)
 local out={scenes=#plan.scenes,recalls=0,holds=0,repeatRuns=0,peakReservations=0,errors={},gestures={},blocks=#plan.blocks,acts=#plan.acts}
 local old,run=nil,0
 for i,s in ipairs(plan.scenes) do
  out.gestures[s.gesture]=(out.gestures[s.gesture]or 0)+1
  if s.recursFrom then out.recalls=out.recalls+1 end
  if s.action=='hold' then out.holds=out.holds+1 end
  if s.payoff then out.peakReservations=out.peakReservations+1 end
  if old==s.gesture then run=run+1 else run=1 end;old=s.gesture
  if run==3 and s.action~='hold' and s.action~='thin' then out.repeatRuns=out.repeatRuns+1 end
  if s.recursFrom and plan.scenes[s.recursFrom].motif~=s.motif then out.errors[#out.errors+1]='motif continuity '..i end
  if s.payoff and (s.payoff<s.start or s.payoff>=s.finish) then out.errors[#out.errors+1]='payoff outside source window '..i end
  for b=1,4 do for k=0,16 do
   local a=Phaser.attributes(s,k/16,b)
   if a.dimmer<.4 or a.dimmer>1 or a.motion<.5 or a.motion>1 or a.spread<.8 or a.spread>1.2 then out.errors[#out.errors+1]='attribute bounds '..i end
  end end
 end
 out.landmarkHierarchy495=plan.landmarkHierarchy495
 out.sequence493=plan.sequence493
 out.phraseRehearsal494=plan.phraseRehearsal494
 out.returnVariation496=plan.returnVariation496
 out.sentence498=plan.sentence498
 out.spatial490=Spatial.review(plan)
 out.formation491=Formation.review(plan)
 return out
end
return M
