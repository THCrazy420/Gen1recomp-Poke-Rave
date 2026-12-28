-- Poké Rave private Pass619. Production AUTO-only choreography compiler.
-- One source clock, existing real emitters, no second audio analysis/renderer.
-- Plans are song/section/4-bar cached; the high-frequency sampler is pure math.
-- Actual supported behaviors are declared in CAPABILITIES, not inferred from names.
local M={VERSION='638.1-world-fixture-light-array',SCHEMA=3}
-- Resolve through the owning Poké Rave mod sandbox, not the current BA/camera
-- working directory. Standalone source tests intentionally use the fallback.
local V = ...
local Musical485=nil
if type(V)=='table' and type(V.require)=='function' then
 local ok,score=pcall(V.require,'DirectorMusicalScore485')
 if ok and type(score)=='table' and type(score.recording)=='function' then Musical485=score end
end
local function child(name)
 if type(V)=='table' and type(V.require)=='function' then
  return V.require(name)
 end
 return assert(loadfile('lib/'..name..'.lua'))()
end
local Section=child('DirectorSectionComposition627')
M.Section=Section
local Voices=child('DirectorSoloVoices628')
M.Voices=Voices
local Story=child('DirectorStoryArc631')
M.Story=Story
local Matrix=child('DirectorLightArray638')
M.Matrix=Matrix
-- Pass830-834: musical intent is composed into the EXISTING phrase aim owner.
-- Never install a second motor or a per-fixture source/planning pass.
local Movement830=child('DirectorMotionSentence830')
local Groups831=child('DirectorGroupCounterpoint831')
local Groove832=child('DirectorAutoGroove832')
local Grammar833=child('DirectorMotionGrammar833')
local Critic834=child('DirectorMotionCritic834')
-- Pass835-839: source-qualified texture, 128-bar movement development,
-- geometric target safety and bounded planning-time diagnostics.
local Texture835=child('DirectorPCMTexture835')
local Longform836=child('DirectorLongformMovement836')
local WorldSafety837=child('DirectorWorldMotionSafety837')
local Quality838=child('DirectorMotionQuality838')
-- Pass841: causal two-window movement dynamics and evidence-aware caching.
local Dynamics841=child('DirectorCausalGrooveDynamics841')
local Historic842=child('DirectorHistoricalPhrasing842')
-- Pass849: measured full-recording phrase restraint, not a second motor.
local Deep849=child('DirectorDeepMusicScore849')
-- Pass850 measured four-bar chapter motifs / intentional hold-arrive targets.
local Score850=child('DirectorArrangementScore850')
-- Pass852: precomputed 80-original-source multi-pass context, no extra motor.
local Cognition852=child('DirectorCognitionScore852')
-- Pass853: manually auditioned phrase-bank dialogue; inert by default.
local Phrase853=child('DirectorPhraseDialogue853')
-- Pass857: original source-supported 80x7 song-to-world-bank conversation.
local Source857=child('DirectorSourceConversations857')
-- Pass871: genuine existing-world-aim target travel, not a second motor.
local MotionStory871=child('DirectorMotionStory871')
M.Movement830=Movement830
M.Groups831=Groups831
M.Groove832=Groove832
M.Grammar833=Grammar833
M.Critic834=Critic834
M.Texture835=Texture835
M.Longform836=Longform836
M.WorldSafety837=WorldSafety837
M.Quality838=Quality838
M.Dynamics841=Dynamics841
M.Historic842=Historic842
M.Deep849=Deep849
M.Score850=Score850
M.Cognition852=Cognition852
M.Phrase853=Phrase853
M.Source857=Source857
M.MotionStory871=MotionStory871
local sin,cos,sqrt,abs,floor,min,max,pi=math.sin,math.cos,math.sqrt,math.abs,math.floor,math.min,math.max,math.pi
local tau=2*pi
local function finite(x,d) local v=tonumber(x);if not v or v~=v or v==math.huge or v==-math.huge or abs(v)>1e8 then return d end;return v end
local function clamp(x,a,b)return max(a,min(b,finite(x,a)))end
local function smooth(x)x=clamp(x,0,1);return x*x*(3-2*x)end
local function hash(s)
 s=tostring(s or '');local h=18371
 for i=1,min(256,#s) do h=(h*131+s:byte(i)*17)%2147483647 end
 return h
end
M.hash=hash
local profiles={
 headliner={pace=.95,density=.74,motion={4,12,14,17,20},group={2,3,12,15},palette={2,3,5,18},light={1,8,12},geometry={1,4,8,17}},
 laser_architect={pace=.71,density=.64,motion={3,4,5,6,8,14,17,20},group={6,7,8,12,14,20},palette={1,2,14,15},light={3,4,9},geometry={3,4,11,14,19}},
 cinematic={pace=.38,density=.34,motion={1,2,10,13,19},group={6,9,17},palette={1,6,8,17},light={1,2,4,7},geometry={1,7,10,18}},
 bass_destroyer={pace=.93,density=.59,motion={1,3,5,17},group={1,2,5,8,11,15},palette={2,4,7,16},light={3,7,8,12},geometry={1,3,9,17}},
 trance_dream={pace=.43,density=.58,motion={4,5,6,14,15,19},group={7,9,13,17,20},palette={3,5,8,12,15},light={2,5,7},geometry={7,11,12,15,16}},
 underground={pace=.34,density=.23,motion={1,2,13,19},group={5,11,16,17},palette={1,8,17},light={2,4,6},geometry={1,2,9}},
 chaos={pace=.88,density=.65,motion={4,6,7,8,11,16,18},group={3,7,8,10,13,14,20},palette={4,11,14,18},light={3,6,8,11},geometry={5,9,14,15,19}}
}
M.DIRECTORS=profiles
local function choose(pool,seed,offset) return pool[1+((seed+offset)%#pool)] end
local function song(f) return tostring(f.songId or f.trackId or f.signatureName or f.showProfileSongId or f.serial or 'unspecified-song') end
local function director(f) local d=tostring(f.directorPersonality or f.owningDirector or f.director or 'headliner'):lower();return profiles[d] and d or 'headliner' end
local cache,order={},{}
local lastVerifiedScene826={}
local function safeBridgeStage826(stage)
 return stage~='blackout' and stage~='finale_blackout' and
  stage~='fake_drop' and stage~='pre_drop'
end
local function bridgeSeconds826(bar)
 return min(3.0,max(1.6,bar*1.25))
end
-- Canonical PCM movement uses eight bars from track time zero. A single
-- conductor-relative phrase may straddle that independent source boundary.
local function sourceSentenceToken(canonical,t,bar)
 if not canonical then return '' end
 return '|pcmSentence='..floor(t/(8*bar))
end
local function cacheput(key,p)
 cache[key]=p;order[#order+1]=key
 if #order>96 then local old=table.remove(order,1);cache[old]=nil end
end
local function qualified(f,t)
 if type(f)~='table' or f.directorSharedConductor~=true then return nil end
 if f.raveEnabled==false or f.livingHardOff==true or f.livingAuthoredPriority==true then return nil end
 local a=finite(f.directorSharedSectionStart,nil)
 local b=finite(f.directorSharedSectionFinish,nil)
 if not a or not b or b<=a or t<a or t>=b then return nil end
 return a,b
end
M.qualified=qualified
local function compile(f,t,forcePhrase,skipPrevious)
 t=max(0,finite(t,0));local first,last=qualified(f,t);if not first then return nil end
 local d=director(f);local role=profiles[d]
 local stage=tostring(f.directorSharedStage or f.musicSection or f.phase or 'verse'):lower()
 -- The measured chapter has artistic authority over the existing groove executor only.
 if Musical485 and Musical485.textureStage(stage) and f.directorPCMGroove801 then stage='groove' end
 -- Pass826: a verified source chapter owns the stage of its FOUR-BAR
 -- movement score. Transient FFT/detector guesses are not permission to
 -- regenerate the entire geometry, movement and palette halfway through a
 -- confirmed musical section. Authentic source chapter boundaries still
 -- reset the phrase clock and recompile with the newly verified family.
 if f.directorSharedSectionProof799=='verified_timecoded_form' and
    f.fakeDrop~=true and stage~='blackout' and stage~='fake_drop' and
    (finite(f.blackout,0)<.68) and (finite(f.lightingPreDropBlackout,0)<.82) then
  local family=tostring(f.directorSharedSectionKind or ''):lower()
  if family=='ambient_breakdown' or family=='percussion_break' then family='breakdown' end
  if family~='' and family~='blackout' and family~='fake_drop' then
   stage=family
  end
 end
 -- Pass845: a canonical ORIGINAL recording's measured bar length already
 -- owns its eight-bar physical sentences. Using a separate, possibly noisy
 -- festival BPM for the four-bar phrase/macro would desynchronize the two.
 -- Admit this timebase only on the existing Pass801 provisional GROOVE proof;
 -- never trust an imported track's self-declared SHA or override authored form.
 local bpm=clamp(f.bpm or f.tempo,60,220)
 local bar=240/bpm
 local pcm=f.directorPCMGrooveSource801
 local originalPCMClock845= f.directorSharedConductor==true and
   f.decoderQualified577==true and f.directorProvisionalForm745==true and
   f.directorPCMGroove801==true and
   f.directorPCMGrooveProof801=='canonical_bundled_track_package_sha256_NOT_runtime_hash' and
   f.directorSharedSectionProof799~='verified_timecoded_form' and
   stage=='groove' and type(pcm)=='table' and type(pcm.rows)=='table' and
   #pcm.rows>=8 and type(pcm.audioSha256)=='string' and #pcm.audioSha256==64 and
   finite(pcm.barSeconds,0)>=.3 and finite(pcm.barSeconds,0)<=4 and
   finite(pcm.duration,0)>8*finite(pcm.barSeconds,0) and
   240/finite(pcm.barSeconds,1)>=60 and 240/finite(pcm.barSeconds,1)<=220
 if originalPCMClock845 then
  bar=pcm.barSeconds
  bpm=240/bar
 end
 -- Only qualified PCM tempo is canonical; other playlists keep the exact
 -- preexisting authored/legacy BPM handling, avoiding a new replan loop.
 local phrase=forcePhrase or floor(max(0,t-first)/(4*bar))
 local clockProof845=originalPCMClock845 and 'canonical_original_pcm_bar_NO_semantic_event' or 'existing_bpm_source'
 local sig=song(f);local venue=tostring(f.venueId or f.worldTourVenue or f.raveVenue or 'world')
 local songLength=finite(f.songDuration or f.trackDurationSeconds or f.trackDuration,0)
 if songLength<max(last,16) or songLength>21600 then songLength=0 end
 local durationKey=string.format('%.2f',songLength)
 local key=table.concat({sig,venue,d,stage,string.format('%.2f',first),string.format('%.2f',last),durationKey,phrase},'|')
 -- Pass841: the artistic seed/identity remains EXACTLY the same, but cache
 -- membership also depends on the qualified proof and PCM package identity.
 -- Without this, a same-named track or a provisional-to-verified transition
 -- can reuse an incompatible previous composition on repeat/seek.
 local pcmToken=(f.directorPCMGroove801==true and
  f.directorPCMGrooveProof801=='canonical_bundled_track_package_sha256_NOT_runtime_hash' and
  type(pcm)=='table' and type(pcm.audioSha256)=='string' and
  #pcm.audioSha256==64 and pcm.audioSha256) or '-'
 local evidence=tostring(f.directorSharedSectionProof799 or 'unverified')..'|'..pcmToken
 -- Timing proof is cache membership, NOT the artistic hash: changing
 -- source evidence can never resurrect a stale tempo plan or reshuffle the
 -- song's deterministic identity. Live BPM jitter on canonical PCM is ignored.
 local clockToken845=originalPCMClock845 and ('pcm_bar_'..string.format('%.8f',bar)) or '-'
 local dialogueToken853=Phrase853.cacheIdentity(f)
 local dialogueToken857=f.directorSourceConversations857==false and 'off' or 'source-verified'
 local cacheKey=key..'|evidence='..evidence..'|clock='..clockToken845..'|phrase853='..dialogueToken853..'|source857='..dialogueToken857..sourceSentenceToken(originalPCMClock845,t,bar)
 if cache[cacheKey] then
  -- Update the observed source clock without re-running any choreography.
  -- The last frame of an outgoing chapter is needed for a seamless bridge.
  if not skipPrevious and not forcePhrase and
      f.directorSharedSectionProof799=='verified_timecoded_form' and
      safeBridgeStage826(stage) and f.fakeDrop~=true and t>=first and t<last then
   lastVerifiedScene826[venue..'|'..d]={song=sig,plan=cache[cacheKey],time=t}
  end
  return cache[cacheKey]
 end
 local identity=hash(sig..'|'..venue..'|'..d)
 local motif=hash(sig..'|motif|'..d)
 local seed=hash(key)
 -- Four phrases carry one recurring visual theme. The other layers develop;
 -- the return of a motif is recognisable and not a new effect roulette roll.
 -- Pass826: a visual motif is a PROMISE, not five unrelated random
 -- recipe picks every four bars. Across each 32-bar chapter, the base
 -- geometry/palette returns; the answering bank changes every eight bars,
 -- the movement voice can answer it, and intensity develops every four.
 -- This is source-clock dramaturgy, not a transient instrument-hit effect.
 local chapter=floor(phrase/4)
 local within=phrase%4
 local returnMotif=chapter%2==0
 local bankAnswer=(within>=2) and 1 or 0
 local group=choose(role.group,identity,bankAnswer)
 local shape=choose(role.geometry,motif,returnMotif and 0 or 1)
 local motion=choose(role.motion,motif,within>=2 and 1 or 0)
 local palette=choose(role.palette,identity,returnMotif and 0 or 1)
 -- Pass828: intensity/look grammar forms a two-phrase (eight-bar)
 -- sentence, instead of choosing a new effect from the phrase-specific seed
 -- every four bars. A full eight-phrase motif can recur recognizably; the
 -- existing world motor and previous-scene crossfade remain authoritative.
 local lightSentence=floor((phrase%8)/2)
 local light=choose(role.light,identity,lightSentence+(returnMotif and 0 or 1))
 local build=Section.select(stage,identity,phrase)
 local solo=Voices.select(stage,identity,phrase)
 local drive=clamp(f.energy or f.rhythmDensity or .5,0,1)
 local density=clamp(role.density*(.66+.42*drive),.15,.94)
 if stage=='breakdown' or stage=='bridge' then density=min(density,.27)
 elseif stage=='intro' or stage=='outro' then density=min(density,.47)
 elseif stage=='pre_drop' or stage=='build' then density=min(density,.57) end
 local p={identity=key,serial=sig,seed=seed,fingerprint=identity,venue=venue,style=d,stage=stage,
  phrase=phrase,sectionStart=first,sectionFinish=last,barSeconds=bar,bpm=bpm,
  clockProof845=clockProof845,sourceBarClock845=originalPCMClock845==true,
  phaseStart=first+phrase*4*bar,phraseSeconds=4*bar,pace=role.pace,
  geometry=18+shape,motion=38+motion,group=58+group,intensity=78+light,
  color=98+palette,rhythm=116+(seed%20)+1,build=build,solo=solo,
  density=density,paletteHue=(identity%1009)/1009,energy=drive,motif=motif,
  story=Story.select(identity,d), storyScratch={}, storySampleTime=nil,
  storyStart=0,storyEnd=0,storyScope='source_section',
  owner={movement='source-director',dimmer='source-director',palette='source-director',shutter='existing-safety',structures='existing-ProLighting454'},
  controls={movement=true,palette=true,dimmer=true,shutter=false,fixtureBirth=false,strobe=false},
  audioConfidence=clamp(f.directorSourceVoiceConfidence or f.musicConfidence or .52,0,1),
  costEstimate=2,buildScratch={},buildSampleTime=nil,voiceScratch={},
  matrix=Matrix.select(identity,d,phrase,stage,clamp(f.directorSourceVoiceConfidence or f.musicConfidence or .52,0,1)),
  matrixCache={},matrixCacheT=nil}
 -- Pass830: 8-bar physical sentence with frozen, source-verified identity.
 -- Only qualified decoder/source sections get enhanced movement.
 p.motionSentence830=Movement830.plan(p,f,t)
 p.motionGroups831=Groups831.plan(p.motionSentence830)
 p.motionGroove832=Groove832.plan(p.motionSentence830,f)
 p.motionGrammar833=Grammar833.plan(p.motionSentence830)
 p.motionTexture835=Texture835.plan(p.motionSentence830,f)
 p.motionDynamics841=Dynamics841.plan(p.motionSentence830,p.motionTexture835,f)
 p.motionHistoric842=Historic842.plan(p.motionSentence830,f)
 p.motionDeep849=Deep849.plan(p.motionSentence830,f)
 p.motionScore850=Score850.plan(p.motionSentence830,f)
 p.motionContext852=Cognition852.plan(p.motionSentence830,f,p.motionScore850)
 p.musicLookahead852=Cognition852.lookahead(p.motionContext852,t)
 -- A listening-approved phrase may be auditioned in the current physical
 -- aim owner.  Machine-measured 852 evidence alone NEVER activates it.
 p.phraseDialogue853=Phrase853.plan(p.motionSentence830,f,p.motionScore850,p.motionContext852,t)
 -- Source-SHA-pass850/852 qualified, scene-preserving eight subbank grammar.
 -- Does not claim manual listening; no separate motor or fixture authority.
 p.sourceConversations857=Source857.plan(p.motionSentence830,f,p.motionScore850,p.motionContext852,t)
 -- When original-song identity and musical source are qualified, a recurring
 -- measured texture should restore a recognisable geometry/group/motion
 -- instead of rolling another random recipe at an arbitrary four-bar index.
 if p.motionScore850 then
  local theme=p.motionScore850.firstVisualTheme
  local motifSeed=hash(sig..'|Pass850-original-texture|'..d..'|'..theme)
  p.geometry=18+choose(role.geometry,motifSeed,0)
  p.group=58+choose(role.group,motifSeed,0)
  p.motion=38+choose(role.motion,motifSeed,0)
 end
 p.motionArc836=Longform836.plan(p.motionSentence830)
 p.motionWorldSafety837=WorldSafety837.plan(p.motionSentence830)
 -- One scratch record per compiled musical phrase, not per physical beam.
 p.motionScratch830={sampleTime=nil,x=0,y=0,groove=1,texture=1,textureBias=0,dynamics=1,dynamicsBias=0,arc=1,historic=1,historicBias=0,deep=1,deepBias=0,scene850=1,context852=1}
 -- Use confirmed song length for an entire-song arc. Otherwise do not
 -- fabricate an end date; follow the known source-qualified section only.
 if songLength>0 then
  p.storyStart=0;p.storyEnd=songLength;p.storyScope='source_song'
 else p.storyStart=first;p.storyEnd=last end
 if phrase>0 and not skipPrevious then
  -- A seek directly into phrase N must still have a deterministic N-1 blend
  -- source. Compile only that single predecessor; never recurse through a song.
  local previousTime=min(t,first+phrase*4*bar)-.001
  local prev=table.concat({sig,venue,d,stage,string.format('%.2f',first),string.format('%.2f',last),durationKey,phrase-1},'|')..'|evidence='..evidence..'|clock='..clockToken845..'|phrase853='..dialogueToken853..'|source857='..dialogueToken857..sourceSentenceToken(originalPCMClock845,previousTime,bar)
  -- A cold seek must construct the PREVIOUS sentence using its own time.
  -- Previously we forced the predecessor phrase number but passed today's
  -- timestamp, causing its eight-bar movement sentence to be misidentified.
  p.previous=cache[prev] or compile(f,previousTime,phrase-1,true)
 end
 -- Pass826: the FIRST four-bar chapter of a newly verified source section
 -- must inherit the outgoing chapter's world motor pose, dimmer and colour.
 -- Previously p.previous was nil on phrase 0, abruptly replacing every
 -- movement/formation/palette at the section boundary. Reconstruct the
 -- authoritatively adjacent prior chapter for cold seeks, or reuse the last
 -- independently observed one from live playback. Never bridge blackout,
 -- fake-drop, manual OFF or unqualified/legacy predicted sections.
 if not skipPrevious and phrase==0 and first>0 and
    f.directorSharedSectionProof799=='verified_timecoded_form' and
    safeBridgeStage826(stage) and f.fakeDrop~=true and f.livingHardOff~=true and
    f.livingAuthoredPriority~=true and (finite(f.blackout,0)<.68) and
    (t-first)>=0 and (t-first)<bridgeSeconds826(bar) then
  local session=venue..'|'..d
  local seen=lastVerifiedScene826[session]
  if seen and seen.song==sig and seen.plan and seen.plan.sectionFinish<=first+.08 and
      math.abs(seen.plan.sectionFinish-first)<.08 and
      seen.plan.sectionStart<first and
      t>=seen.time and t-seen.time<=max(6,2*bar) and
      safeBridgeStage826(seen.plan.stage) then
   p.previous=seen.plan
   p.entryBridge826='same_song_observed_previous_source_section'
  end
  if not p.previous then
   local source=f.directorSourceScorePlan676
   if type(source)=='table' and source.sourceClock=='original_song_seconds'
       and type(source.sections)=='table' then
    local prevSection
    for _,row in ipairs(source.sections) do
     local a,b=finite(row.start,-1),finite(row.finish,-1)
     local conf=finite(row.confidence,0)
     if a>=0 and b>a and math.abs(b-first)<.08 and conf>=.60 then
      prevSection=row;break
     end
    end
    if prevSection then
     local oldStage=tostring(prevSection.family or prevSection.kind or ''):lower()
     if oldStage=='percussion_break' or oldStage=='ambient_breakdown' then oldStage='breakdown' end
     if safeBridgeStage826(oldStage) then
      local older={}
      for k,v in pairs(f)do older[k]=v end
      older.directorSharedSectionStart=finite(prevSection.start,0)
      older.directorSharedSectionFinish=first
      older.directorSharedSectionKind=oldStage
      older.directorSharedStage=oldStage
      local old=compile(older,first-.001,nil,true)
      if old then
       p.previous=old
       p.entryBridge826='original_timecoded_predecessor_section'
      end
     end
    end
   end
  end
 end
 -- Pass834: only new, uncommitted movement sentences can be gently refined.
 -- All cached prior sentences, source timestamps, blackouts and intensity remain.
 p.motionCritic834=Critic834.review(p,p.previous)
 p.motionQuality838=Quality838.review(p,Movement830,Groups831,Grammar833)
 cacheput(cacheKey,p)
 if not skipPrevious and not forcePhrase and
     f.directorSharedSectionProof799=='verified_timecoded_form' and
     safeBridgeStage826(stage) and f.fakeDrop~=true and t>=first and t<last then
  lastVerifiedScene826[venue..'|'..d]={song=sig,plan=p,time=t}
 end
 return p
end
function M.plan(f,t) return compile(f,t) end
-- Exactly one mutation of this bounded scratch per active score/frame;
-- all physical fixture samples share it, removing per-beam section math.
function M.buildState(p,t)
 if not p or not p.build then return nil end
 if p.buildSampleTime~=t then
  Section.evaluate(p.build,p,t,p.buildScratch)
  p.buildSampleTime=t
 end
 return p.buildScratch
end
function M.storyState(p,t)
 if not p or not p.story then return nil end
 if p.storySampleTime~=t then
  Story.evaluate(p.story,p,t,p.storyScratch)
  p.storySampleTime=t
 end
 return p.storyScratch
end
function M.recipes(p)
 -- Each ID has an executable owner, no renderer stubs or second shutter.
 if not p then return nil end
 if p.build and p.solo then return {p.geometry,p.motion,p.group,p.intensity,p.color,p.rhythm,p.build,p.solo,p.story,p.matrix} end
 if p.build then return {p.geometry,p.motion,p.group,p.intensity,p.color,p.rhythm,p.build,p.story,p.matrix} end
 if p.solo then return {p.geometry,p.motion,p.group,p.intensity,p.color,p.rhythm,p.solo,p.story,p.matrix} end
 return {p.geometry,p.motion,p.group,p.intensity,p.color,p.rhythm,p.story}
end
-- Matrix-style phaser. Wings/mirror/blocks/group-order affect the SAME
-- fixture IDs; no new positional randomness, allocation or independent clock.
local function ceilDiv(a,b)return floor((a+b-1)/b)end
local function spatial(id,index,count,p)
 count=max(1,count);index=max(0,index);local u=index/max(1,count-1)
 local beat=p*0.5
 local left=1-u
 if id==59 then return u,1 end
 if id==60 then return left,1 end
 if id==61 then return abs(u-.5)*2,1 end
 if id==62 then return 1-abs(u-.5)*2,1 end
 if id==63 then return (index%2==0) and 0 or .5,1 end
 if id==64 then return min(u,left),1 end
 if id==65 then return (index%2==0) and beat or beat+.5,1 end
 if id==66 then return (index%3)/3,1 end
 if id==67 then return (index%4)/4,1 end
 if id==68 then return floor(index/2)/max(1,ceilDiv(count,2)),1 end
 if id==69 then return ((index+floor(p*count))%count)/count,1 end
 if id==70 then return ((index%4)+floor(index/4))/max(1,count),1 end
 if id==71 then return abs(u-.5),1 end
 if id==72 then return (u+p*.21)%1,1 end
 if id==73 then return floor(index/3)/max(1,ceilDiv(count,3)),1 end
 if id==74 then return 1-(index%3)/3,1 end
 if id==75 then return index%2==0 and .13 or .63,1 end
 if id==76 then return (u+beat)%1,1 end
 if id==77 then return (floor(index/3)*.25+(index%3)*.045)%1,1 end
 if id==78 then return (index%2==0) and u*.65 or .50+(1-u)*.35,1 end
 return u,1
end
-- local integer split avoids an allocation in every sample
M.phase=spatial
-- Twenty distinct smooth geometric trajectories; all world-space target
-- offsets, not fixture-origin translation. Physical pan motor remains final.
local function motion(k,phase,p,wing)
 local a=tau*(phase+wing*.29);local b=a*.5;local c,s=cos(a),sin(a)
 if k==39 then return s*.46,0 end
 if k==40 then return 0,s*.46 end
 if k==41 then return s*.34,s*.34 end
 if k==42 then return .43*c,.43*s end
 if k==43 then return .48*c,.27*s end
 if k==44 then return .42*sin(a),.24*sin(2*a) end
 if k==45 then return .43*sin(a),.18*sin(a*2+wing) end
 if k==46 then return .38*(2/pi)*math.asin(sin(a)),.14*sin(b) end
 if k==47 then
  -- Musically asymmetric skewed scan: finite return with C1 corner easing.
  -- A mathematical discontinuous saw would ask the physical motor to snap.
  local u=(phase+wing*.29)%1
  local q=u<.82 and (-.36+.72*smooth(u/.82)) or (.36-.72*smooth((u-.82)/.18))
  return q,.12*sin(a)
 end
 if k==48 then return .36*(2/pi)*math.asin(sin(a)),.36*(2/pi)*math.asin(cos(a)) end
 if k==49 then return .38*(2/pi)*math.asin(sin(a)),.31*(2/pi)*math.asin(sin(a+pi/2)) end
 if k==50 then return .35*sin(a)+.11*sin(3*a),.20*sin(2*a) end
 if k==51 then return .46*sin(a),.075*(1-cos(a)) end
 if k==52 then local e=.5+.5*cos(tau*(phase+wing*.07));return e*.43*c,e*.43*s end
 if k==53 then local e=.5-.5*cos(tau*(phase+wing*.07));return e*.43*c,e*.43*s end
 if k==54 then return .37*cos(a),.36*sin(a*1.5) end
 if k==55 then return .44*cos(a*.67),.40*sin(a*.67) end
 if k==56 then local e=.5+.5*cos(a*.3);return e*.34*sin(a),e*.28*cos(a) end
 if k==57 then local e=.5-.5*cos(a*.3);return e*.34*sin(a),e*.28*cos(a) end
 if k==58 then return (.15+.25*sin(a*.5)) * cos(a),(.15+.25*sin(a*.5))*sin(a) end
 return .1*sin(a),.1*cos(a)
end
M.motion=motion
local function formation(id,rank,count,phase)
 local u=rank/max(1,count-1);local x=2*u-1;local a=tau*u;local e=.5+.5*sin(tau*phase)
 if id==19 then return x*(.10+.37*smooth(e)),.03,1 end
 if id==20 then return x*(.47-.37*smooth(e)),.03,.85 end
 if id==21 then return (rank%2==0 and -1 or 1)*(.18+.28*u),.04,1 end
 if id==22 then return x*(.33+.12*cos(a)),x*.15,1 end
 if id==23 then return .36*sin(a+tau*phase),.36*cos(a+tau*phase),1 end
 if id==24 then return .29*sin(a+tau*phase),.10*sin(a*2+tau*phase),1 end
 if id==25 then return x*.075,.46,1 end
 if id==26 then return x*.47,0,.70 end
 if id==27 then return x*.40,.18+.25*e,1 end
 if id==28 then return x*.40,.44-.25*e,1 end
 if id==29 then return x*.52,.07+.19*sin(a+tau*phase),.78 end
 if id==30 then return .36*cos(a),.36*sin(a),1 end
 if id==31 then return .41*cos(a),.24*sin(a),1 end
 if id==32 then return (.16+.27*e)*cos(a),(.16+.27*e)*sin(a),1 end
 if id==33 then return (.46-.27*e)*cos(a),(.46-.27*e)*sin(a),1 end
 if id==34 then return .36*cos(a+tau*phase),.36*sin(a+tau*phase),1 end
 if id==35 then return .36*cos(a+tau*phase*2),.36*sin(a+tau*phase),1 end
 if id==36 then return (rank%2==0 and 1 or -1)*x*.32,.22*cos(a),1 end
 if id==37 then return x*.37,((rank%3)-1)*.17,1 end
 if id==38 then return x*.47,.26+.09*cos(a),.84 end
 return 0,0,1
end
M.formation=formation
local function restConfidence(f,name)
 local c=clamp(f[name..'Confidence'] or f[name..'_confidence'] or 0,0,1)
 return c>=.56
end
-- These feature distinctions require actual analyzers. No invented vocal or
-- stem detection: a missing/untrusted source falls back to the current bed.
local function rhythm(id,f,t,beat,stage)
 local beatPhase=(t*beat)%1
 local kick=clamp(f.kick or 0,0,1);local bass=clamp(f.bassLine or f.bass or 0,0,1)
 local snare=clamp(f.snare or 0,0,1);local hat=clamp(f.hat or 0,0,1)
 local lead=clamp(f.lead or 0,0,1);local vocal=restConfidence(f,'vocal') and clamp(f.vocal,0,1) or 0
 local trans=clamp(f.impact or f.dropEvent or f.fill or 0,0,1)
 if id==117 then return .4+.6*kick end
 if id==118 then return .45+.55*snare end
 if id==119 then return .75+.25*hat end
 if id==120 then return .4+.6*bass end
 if id==121 then return .69+.31*sin(t*beat*pi*.5)^2*bass end
 if id==122 then return .54+.46*clamp(f.melodyMotion or lead,0,1) end
 if id==123 then return .56+.44*lead end
 if id==124 then return .78+.22*sin(t*beat*pi*4)^2*lead end
 if id==125 then return .55+.45*clamp(f.harmony or f.body or bass,0,1) end
 if id==126 then return .52+.48*(vocal>0 and vocal or clamp(f.lead or f.body or 0,0,1)*.65) end
 if id==127 then return .74+.26*(vocal>0 and vocal or clamp(f.lead or 0,0,1)*.55)*sin(t*beat*pi*.5)^2 end
 if id==128 then return .5+.5*max(snare,hat) end
 if id==129 then return .76+.24*sin(t*beat*tau*1.5)^2 end
 if id==130 then return .74+.26*sin(t*beat*tau+.75)^2 end
 if id==131 then return .7+.30*sin(t*beat*pi*.5)^2 end
 if id==132 then return .7+.30*sin(t*beat*tau*2)^2 end
 if id==133 then return .68+.16*sin(t*beat*tau*.75)^2+.16*sin(t*beat*tau*1.5)^2 end
 if id==134 then return .68+.32*(beatPhase<.15 and 1 or 0) end
 if id==135 then return .67+.33*(beatPhase>.87 and 1 or 0) end
 if id==136 then return .26+.74*clamp(f.negativeSpace or f.rest or (1-trans)*.4,0,1) end
 return 1
end
M.rhythm=rhythm
-- Envelope recipes: 0..1 with no shutter toggling or extra lamps. Even a
-- 'strobe accent' is a single user-safe amplitude component, never an ON/OFF.
local function envelope(id,f,t,sectionU,beatPhase,p)
 local u=clamp(sectionU,0,1);local v=clamp(beatPhase,0,1)
 local r=.5+.5*sin(tau*p)
 if id==79 then return smooth(u) end
 if id==80 then return 1-smooth(u) end
 if id==81 then return .65+.35*max(0,1-v*5) end
 if id==82 then return .94 end
 if id==83 then return .69+.31*r end
 if id==84 then return .70+.30*max(0,1-v*3) end
 if id==85 then return .62+.38*math.exp(-v*3) end
 if id==86 then return u<.18 and smooth(u/.18) or u>.82 and smooth((1-u)/.18) or 1 end
 if id==87 then return .87+.13*sin(t*.57+sin(t*1.1))^2 end
 if id==88 then return .79+.21*max(0,1-v*2) end
 if id==89 then return .75+.25*(p%1>.5 and 1 or 0) end
 if id==90 then return .71+.29*r end
 if id==91 then return .68+.32*sin(tau*(p+u))^2 end
 if id==92 then return .56+.44*smooth(u) end
 if id==93 then return .66+.34*r end
 if id==94 then return .83+.17*max(0,1-v*5) end
 if id==95 then return .86+.14*u*max(0,1-v*5) end
 if id==96 then return .72+.28*max(smooth(1-u),.30) end
 if id==97 then return clamp(f.blackout or 0,0,1)>=.68 and 0 or 1 end
 if id==98 then return .52+.48*r end
 return 1
end
M.envelope=envelope
local function colorTint(id,base,t,phase,lane,phrase)
 base=(base or 0)%1;local p=sin(t*.17+phase*tau)*.5+.5
 if id==99 then return base end
 if id==100 then return base+(lane%2)*.50+((lane%2==0) and .035*sin(t*.29) or -.035*sin(t*.29)) end
 if id==101 then return base+(lane%3)/3 end
 if id==102 then return base+((lane%2)==0 and 0 or .5) end
 if id==103 then return base+(lane%3)*.055 end
 if id==104 then return base+.22*p end
 if id==105 then return base+.22*(1-p) end
 if id==106 then return base+.025*sin(t*.09) end
 if id==107 then return base+.5*(.5-.5*cos(t*pi)) end
 if id==108 then return base+(phrase%3)*.11 end
 if id==109 then return base+.62 end
 if id==110 then return base+.12 end
 if id==111 then return 0 end
 if id==112 then return base+.18*sin(phase*tau) end
 if id==113 then return base+.20*lane/4 end
 if id==114 then return base+.12*sin(t*.7-lane*.7) end
 if id==115 then return base+.02 end
 if id==116 then return base+.31 end
 return base
end
M.colorTint=colorTint
-- World target aim receives one independent geometric recipe, one phaser,
-- and one continuous movement recipe. Blend the last two elapsed seconds of
-- any source-qualified 4-bar boundary for a visually coherent handoff.
local function poseOne(p,t,ix,iz,lane,sx,sz,tx,ty,tz,build,rank,count,festival)
 local order=((ix*3+iz*7)%17+17)%17;local gridRank=(order+lane)%17
 -- gridRank is NOT the selected physical soloRank. Using a local `rank`
 -- here silently shadowed the real solo rank and made every beam consume
 -- solo choreography, even when only one physical head was selected.
 local story=M.storyState(p,t)
 -- The narrative motif and section macro modulate the one existing motor.
 local motionPace=(story and story.motion or 1)*(build and build.pace or 1)
 local musicT=p.phaseStart+(t-p.phaseStart)*motionPace
 local scoreGain850,scoreBias850=1,0
 local source857Restraint=1
 -- Exclusive musical aim authorization: verified decoder/song source, no
 -- manual/authored movement ownership, real physical laser bus still on.
 if p.motionScore850 and festival and festival.decoderQualified577==true and
    festival.livingHardOff~=true and festival.livingAuthoredPriority~=true and
    festival.fakeDrop~=true and festival.manualLaserOff~=true and
    festival.manualMovementLock~=true and festival.manualFixtureMovementLock~=true and
    festival.lightingManualMovementLock~=true and
    festival.executionOwnerMovement~='manual' and
    festival.executionOwnerMovement~='user' and
    festival.executionOwnerMovement~='authored' and
    finite(festival.laserBusGate,1)>.001 and finite(festival.blackout,0)<.68 then
  local newClock
  scoreGain850,scoreBias850,newClock=Score850.sample(p.motionScore850,t)
  -- No new gesture: tighter SOURCE-QUALIFIED motion budget only.
  if p.motionContext852 then scoreGain850=scoreGain850*Cognition852.sample(p.motionContext852,t) end
  if p.sourceConversations857 and festival.directorSourceConversations857~=false then
   -- Apply bounded/restraint to LEGACY motion as well as supplemental motion,
   -- otherwise source HOLD chapters still shake the old sine aim continuously.
   local _,_,rest=Source857.sample(p.sourceConversations857,t,ix,iz,lane)
   source857Restraint=rest
   scoreGain850=scoreGain850*rest
  end
  if newClock then musicT=newClock end
 end
 local a,power=spatial(p.group,gridRank,17,musicT/p.barSeconds)
 local x,y=motion(p.motion,musicT*p.pace*.21+a,power,lane*.23)
 -- Musical restraint also applies to the LEGACY sine motor, otherwise only
 -- suppressing the optional additive motor would leave the original
 -- aim waving constantly. No power/brightness/shutter or fixture lifecycle
 -- is touched; the existing physical world motor remains final authority.
 local deepGain,deepBias=1,0
 if p.motionDeep849 and festival and festival.decoderQualified577==true and
    festival.livingHardOff~=true and festival.livingAuthoredPriority~=true and
    festival.fakeDrop~=true and festival.manualLaserOff~=true and
    festival.manualMovementLock~=true and festival.manualFixtureMovementLock~=true and
    festival.lightingManualMovementLock~=true and
    festival.executionOwnerMovement~='manual' and
    festival.executionOwnerMovement~='user' and
    festival.executionOwnerMovement~='authored' and
    finite(festival.laserBusGate,1)>.001 and
    finite(festival.blackout,0)<.68 then
  deepGain,deepBias=Deep849.sample(p.motionDeep849,t)
 end
 x=x*deepGain*scoreGain850;y=y*deepGain*scoreGain850
 local f,g,depth=formation(p.geometry,gridRank,17,musicT*p.pace*.07)
 local reach=sqrt((tx-sx)^2+(tz-sz)^2);if reach<.01 then return tx,ty,tz end
 local angle=math.atan2(tz-sz,tx-sx)
 local offset=x*.46+f*.26+(story and story.shift or 0)+deepBias+scoreBias850
 local voiceLift=0
 if rank and p.solo then
  local vx,vy=M.voiceSample(p,t,rank,count,festival)
  offset=offset+vx
  voiceLift=vy*14
  -- Only the nominated lead head may trace this source contour. Never
  -- reuse a cue from another frame or the outgoing side of a crossfade.
  if rank==1 and festival and festival.directorLead606 and festival.leadTime606==t
    and festival.decoderQualified577==true and festival.decoderAuthority576=='source'
    and not festival.directorPianoMoments877 and finite(festival.directorSparseSolo617,0)>0 then
   offset=offset+festival.leadYaw606
   voiceLift=voiceLift+festival.leadLift606*24
  end
 end
 local spread=(build and build.spread or 1)*(story and story.spread or 1)
 local narrDepth=story and story.depth or 0
 local newReach=reach*clamp(depth*(1+y*.14+narrDepth*(((gridRank%2)*2)-1)) *spread,.64,1.30)
 local h=ty+g*19+y*10+(build and build.lift*16 or 0)+(story and story.lift*12 or 0)+voiceLift
 -- One additive TARGET gesture before the existing physical motor; no
 -- resetting its phase, repositioning the fixture, or second velocity owner.
 -- In particular, source-time authoring/provisional/seek/manual/blackout
 -- authority must not be changed by the extra artistic motor grammar.
 if p.motionSentence830 and festival and festival.decoderQualified577==true and
    festival.livingHardOff~=true and festival.fakeDrop~=true and
    festival.livingAuthoredPriority~=true and festival.authoredOwnsMovement~=true and
    festival.manualFixtureMovementLock~=true and festival.manualMovementLock~=true and
    festival.lightingManualMovementLock~=true and festival.manualLaserOff~=true and
    festival.executionOwnerMovement~='manual' and festival.executionOwnerMovement~='user' and
    festival.executionOwnerMovement~='authored' and
    (finite(festival.laserBusGate,1)>.001) and
    (finite(festival.blackout,0)<.68) then
  local scratch=p.motionScratch830
  if scratch.sampleTime~=t then
   scratch.x,scratch.y=Movement830.sample(p.motionSentence830,t)
   scratch.groove=Groove832.sample(p.motionGroove832,t)
   scratch.texture,scratch.textureBias=Texture835.sample(p.motionTexture835,t)
   scratch.dynamics,scratch.dynamicsBias=Dynamics841.sample(p.motionDynamics841,t)
   scratch.historic,scratch.historicBias=Historic842.sample(p.motionHistoric842,t)
   scratch.arc=Longform836.sample(p.motionArc836,t)
   scratch.deep,scratch.deepBias=Deep849.sample(p.motionDeep849,t)
   scratch.scene850=Score850.sample(p.motionScore850,t)
   scratch.context852=Cognition852.sample(p.motionContext852,t)
   scratch.sampleTime=t
  end
  local x830,y830=scratch.x,scratch.y
  local x831,y831=Groups831.sample(p.motionGroups831,t,ix,iz,lane)
  local x833,y833=Grammar833.sample(p.motionGrammar833,t,lane)
  local x853,y853,rest854=Phrase853.sample(p.phraseDialogue853,t,ix,iz,lane)
  local x857,y857=0,0
  if festival.raveEnabled~=false and festival.directorSourceConversations857~=false then
   x857,y857=Source857.sample(p.sourceConversations857,t,ix,iz,lane)
   if p.sourceConversations857 and Source857._qaAimEnabled then
    Source857.qaRecordPhysicalAim(p.sourceConversations857,t,ix,iz,lane,x857,y857)
   end
  end
  -- PASS871: source-clock planned targets per original world-fixed bank.
  -- The same physical aim owner still performs the final WorldSafety837
  -- clamp and the existing motor remains downstream. This is target-only.
  local x871,y871=0,0
  local catalog=festival.directorLaserCatalog522
  local qualified=catalog and catalog.composition868
  local motion871=catalog and catalog.motionPlan871
  if qualified and motion871 and motion871.ready==true and
     motion871.sourceSHA256==qualified.sourceSHA256 and
     motion871.lead==catalog.lead and
     abs(t-(qualified.sourceClockSeconds or -1000))<.50 and
     qualified.quality871 and qualified.quality871.ready==true then
   x871,y871=MotionStory871.sample(motion871,t,ix,iz,lane)
  end
  -- Pass835: measured ORIGINAL prior-bar texture, not an invented beat hit.
  -- Pass836: 128bar story continues through 32bar/8bar gesture changes.
  -- Pass837: one bounded world target, still downstream of every manual veto
  -- and upstream of the existing physical world-motor acceleration budget.
  local quality=p.motionQuality838
  local damping=quality and quality.suggestedTargetDamping or 1
  local drive=scratch.groove*scratch.texture*scratch.arc*damping*scratch.dynamics*scratch.historic*scratch.deep*scratch.scene850*scratch.context852
  -- Pass854 rest is a bounded source-clock envelope *inside the existing
  -- physical aim owner*. It restrains only the optional 830/831/833 layer,
  -- not source-authored/850 motion, manual controls, palette, power or shutter.
  local dx=(x830*.070+x831*.062+x833*.050)*rest854*source857Restraint+
    x853*.028+x857*.055+scratch.textureBias*.08+scratch.dynamicsBias+scratch.historicBias+
    x871*.075
  local dy=(y830*2.20+y831*1.75+y833*1.65)*rest854*source857Restraint+
    y853*.85+y857*1.10+y871*2.60
  local yaw,lift=WorldSafety837.apply(p.motionWorldSafety837,reach,dx,dy,drive)
  offset=offset+yaw
  h=h+lift
 end
 return sx+cos(angle+offset)*newReach,h,sz+sin(angle+offset)*newReach
end
-- One voice evaluation per real head / score / frame, shared across aim,
-- intensity, palette and physical core/halo width. No per-frame garbage.
function M.voiceSample(p,t,rank,count,f)
 if not p or not p.solo or not rank then return 0,0,1,1,0 end
 local v=p.voiceScratch[rank]
 if not v then v={};p.voiceScratch[rank]=v end
 if v.t~=t or v.count~=count then
  v.x,v.y,v.gain,v.width,v.hue=Voices.sample(p.solo,p,t,rank,count,f)
  v.t=t;v.count=count
 end
 return v.x,v.y,v.gain,v.width,v.hue
end
function M.voiceRank(soloPlan,ix,iz)
 if not soloPlan then return nil end
 -- Pass632: O(1) physical-rank lookup, reused by aim, intensity, color,
 -- halo and selection. Index allocated once at phrase nomination, not frame.
 local row=soloPlan.rankByX and soloPlan.rankByX[ix]
 if row then
  local rank=row[iz]
  return rank and rank<=soloPlan.count and rank or nil
 end
 -- Backward compatibility for external 617 plans and authored QA fixtures.
 for i=1,soloPlan.count do
  local c=soloPlan.candidates[i]
  if c and c.ix==ix and c.iz==iz then return i end
 end
 return nil
end
-- Pass839: lightweight OFFLINE/NATIVE-DEV readback. No per-frame allocation,
-- no claim of measured FPS, real pixels, physical laser-ground contact or
-- approved aesthetics. This does NOT authorize any light or motor output.
function M.motionReadback839(p)
 if type(p)~='table' then return {qualified=false} end
 local q=p.motionSentence830
 local texture=p.motionTexture835
 local arc=p.motionArc836
 local quality=p.motionQuality838
 return {qualified=type(q)=='table' and q.active==true,
  musicClock=q and q.sourceClock,sourceProof=q and q.proof,
  program=q and q.program,sentenceIndex=q and q.sentenceIndex,
  role=q and q.role,style=q and q.style,
  pcmPriorBars=texture and {texture.sampleBarStart,texture.sampleBarEnd} or nil,
  measuredGrooveTexture=texture~=nil,semanticSectionClaim=false,
  priorBarDynamics=p.motionDynamics841 and p.motionDynamics841.trend or 'unavailable',
  dynamicsEvidence=p.motionDynamics841 and p.motionDynamics841.evidence,
  previous32BarDevelopment=p.motionHistoric842 and p.motionHistoric842.trend or 'unavailable',
  deepMusic849=p.motionDeep849~=nil,
  sceneMusic850=p.motionScore850~=nil,
  scoreTrack850=p.motionScore850 and p.motionScore850.track,
  scoreSourceProof850=p.motionScore850 and p.motionScore850.proof,
  scoreChapter850=p.motionScore850 and Score850.chapter(p.motionScore850,p.phaseStart) or nil,
  contextOriginal852=p.motionContext852 and p.motionContext852.track or nil,
  contextQualified852=p.motionContext852~=nil,
  contextProof852=p.motionContext852 and p.motionContext852.proof or nil,
  contextChapter852=Cognition852.chapter(p.motionContext852,p.phaseStart),
  context128BarLookahead852=p.musicLookahead852,
  manuallyAuditedPhrase853=p.phraseDialogue853~=nil,
  phraseDialogueProof853=p.phraseDialogue853 and p.phraseDialogue853.proof,
  phraseDialoguePattern853=p.phraseDialogue853 and p.phraseDialogue853.visualConversation,
  reviewedPhraseCueCount854=p.phraseDialogue853 and p.phraseDialogue853.reviewedCueCount854 or 0,
  originalSourceSong857=p.sourceConversations857 and p.sourceConversations857.track or nil,
  sourceConversation857Active=p.sourceConversations857~=nil,
  sourceConversation857Proof=p.sourceConversations857 and p.sourceConversations857.proof or nil,
  eightWorldSubbanks857=p.sourceConversations857 and p.sourceConversations857.eightFixedWorldSubbanks or false,
  noExtraMotor850=p.motionScore850 and p.motionScore850.noExtraMotor,
  deepOriginalSong849=p.motionDeep849 and p.motionDeep849.track,
  deepHoldHalfBars849=p.motionDeep849 and p.motionDeep849.quietHalfBars,
  deepNoNewMotor849=p.motionDeep849 and p.motionDeep849.noSecondMotor,
  previous32BarEvidence=p.motionHistoric842 and p.motionHistoric842.evidence,
  horizonBars=arc and arc.horizonBars,development=arc and arc.role,
  absoluteSongBar=arc and arc.songAbsoluteBar,globalActNotSectionReset=arc and arc.sourceSongClockAct,
  sourceBarClock845=p.sourceBarClock845==true,clockProof845=p.clockProof845,
  numericalQualityReadOnly=quality and quality.readOnly,
  targetDamping=quality and quality.suggestedTargetDamping,
  maximumAddedYaw=.18,maximumAddedHeight=5.0,
  actualRenderEvidence=false,actualFrameTimeEvidence=false,
  sourceOnly=true}
end
function M.aim(p,t,ix,iz,lane,sx,sz,tx,ty,tz,f,soloPlan)
 if not p or (f and (f.authoredOwnsMovement==true or f.manualFixtureMovementLock==true or
    f.manualMovementLock==true or f.lightingManualMovementLock==true or
    f.executionOwnerMovement=='manual' or f.executionOwnerMovement=='user' or
    f.executionOwnerMovement=='authored')) then return tx,ty,tz end
 local soloRank=M.voiceRank(soloPlan,ix,iz)
 local soloCount=soloPlan and soloPlan.count or 0
 local x,y,z=poseOne(p,t,ix,iz,lane,sx,sz,tx,ty,tz,M.buildState(p,t),soloRank,soloCount,f)
 local elapsed=t-p.phaseStart
 local blendSeconds=min(3.0,max(1.6,p.barSeconds*1.25))
 if p.previous and (p.phrase>0 or p.entryBridge826) and elapsed>=0 and elapsed<blendSeconds then
  local old=p.previous
  if old then
   -- Pass872: the outgoing phrase's source-clock motion is only defined
   -- through its own end. Sampling it into the incoming chapter reused
   -- the NEW chapter's jumped original musical score / phase, so the first
   -- crossfade frame could teleport the old WORLD target. Hold the exact
   -- previous endpoint while the next phrase glides in. Cold seek and
   -- continuous playback now yield the same outgoing pose; no new motor.
   local oldTime=min(t,p.phaseStart-.001)
   local a,b,c=poseOne(old,oldTime,ix,iz,lane,sx,sz,tx,ty,tz,
     M.buildState(old,oldTime),soloRank,soloCount,f)
   local blend=smooth(elapsed/blendSeconds)
   return a+(x-a)*blend,b+(y-b)*blend,c+(z-c)*blend
  end
 end
 return x,y,z
end
-- Direct musical contrast still obeys hard safety and no-flash controls.
-- Shape intensity is a phrase property; crossfade it just like world targets.
-- A new rhythm/color recipe must not make all banks appear to "strobe" at a
-- phrase boundary. No extra shutter command or head is created.
local function opacityFactor(p,f,t,ix,iz,lane,soloRank,soloCount,opening)
 local sectionU=(t-p.sectionStart)/max(.01,p.sectionFinish-p.sectionStart)
 local phase=((t-p.sectionStart)*p.bpm/60)%1
 local order=((ix*3+iz*7)%17+17)%17
 local group=select(1,spatial(p.group,order,17,t/p.barSeconds))
 local dim=envelope(p.intensity,f,t,sectionU,phase,group)
 -- Only retime the incoming ease. Preserve rhythm, matrix, group and
 -- story attenuation, then let the original optical slew and gates run.
 if opening and (p.intensity==79 or p.intensity==80 or p.intensity==86) then dim=dim+(1-dim)*opening end
 local music=rhythm(p.rhythm,f,t,p.bpm/60,p.stage)
 local build=M.buildState(p,t)
 local story=M.storyState(p,t)
 if story then
  dim=dim*story.gain
  local parity=((order%2)==0) and 1 or -1
  dim=dim*(1-.55*max(0,-parity*story.rankBias))
 end
 if build then
  dim=dim*build.gain
  music=1+(music-1)*build.musicMix
 end
 local groupGain=1
 if p.group==69 then
  local progress=((t-p.sectionStart)/max(.5,p.barSeconds*2)*17)%17
  local distance=abs(progress-order)
  distance=min(distance,17-distance)
  groupGain=.12+.88*(1-smooth(min(1,distance/1.25)))
 end
  if soloRank and p.solo then
  local _,_,vgain=M.voiceSample(p,t,soloRank,soloCount,f)
  dim=dim*vgain
 end
 -- Pass638: a virtual grid of REAL heads; never activate more laser objects.
 -- 0.30 light floor and slow four-bar phasing avoid repeated slow strobes.
 if p.matrix then dim=dim*(.48+.52*Matrix.sample(p,t,ix,iz,f)) end
 return clamp(dim*(.77+.23*music)*groupGain,0,1)
end
function M.opacity(p,f,t,ix,iz,lane,a,soloPlan,opening)
 if not p or f.authoredOwnsIntensity==true or f.executionOwnerIntensity=='manual' or f.executionOwnerIntensity=='authored' then return a end
 -- Source-inferred fake drops now use the bounded 149/150 Section
 -- composition rather than an unconditional optical zero. User OFF and real
 -- blackout belong to the pre-existing final renderer safety bus, not to a
 -- guessed phrase label; no phrase can resurrect a hard-muted segment.
 local soloRank=M.voiceRank(soloPlan,ix,iz)
 local soloCount=soloPlan and soloPlan.count or 0
 local current=opacityFactor(p,f,t,ix,iz,lane,soloRank,soloCount,opening)
 local blendSeconds=min(3.0,max(1.6,p.barSeconds*1.25))
 if p.previous and (p.phrase>0 or p.entryBridge826) and t>=p.phaseStart and t<p.phaseStart+blendSeconds then
  local previous=opacityFactor(p.previous,f,t,ix,iz,lane,soloRank,soloCount)
  current=previous+(current-previous)*smooth((t-p.phaseStart)/blendSeconds)
 end
 -- Source can attenuate, not override physical/shutter/off/user brightness.
 return a*clamp(current,0,1)
end
local function hsv(h,s,v)
 h=(h%1)*6;local i=floor(h);local f=h-i
 local p=v*(1-s);local q=v*(1-f*s);local r=v*(1-(1-f)*s)
 if i==0 then return v,r,p elseif i==1 then return q,v,p elseif i==2 then return p,v,r elseif i==3 then return p,q,v elseif i==4 then return r,p,v else return v,p,q end
end
function M.color(p,f,t,lane,r,g,b,soloPlan,ix,iz)
 if not p or f.authoredOwnsColor==true or f.manualLaserColorLock==true or
   f.executionOwnerPalette=='manual' or f.executionOwnerPalette=='authored' then return r,g,b end
 local build=M.buildState(p,t)
 local hu=colorTint(p.color,p.paletteHue,t,(lane%4)/4,lane,p.phrase)
 if build then hu=hu+build.hue end
 local story=M.storyState(p,t)
 if story then hu=hu+story.hue end
 local soloRank=M.voiceRank(soloPlan,ix,iz)
 if soloRank and p.solo then
  local _,_,_,_,vhue=M.voiceSample(p,t,soloRank,soloPlan.count,f)
  hu=hu+vhue
 end
 local saturation=(p.color==115 and p.stage=='breakdown') and .08 or .84
 local cr,cg,cb=hsv(hu,saturation,1)
 -- White Accent is a neutral flash-free color accent, never an incorrect red hue.
 if p.color==111 then cr,cg,cb=1,1,1 end
 local blendSeconds=min(3.0,max(1.6,p.barSeconds*1.25))
 if p.previous and t>=p.phaseStart and t<p.phaseStart+blendSeconds then
  local old=p.previous
  local ph=colorTint(old.color,old.paletteHue,t,(lane%4)/4,lane,old.phrase)
  local oldBuild=M.buildState(old,t)
  if oldBuild then ph=ph+oldBuild.hue end
  local oldStory=M.storyState(old,t)
  if oldStory then ph=ph+oldStory.hue end
  local osat=(old.color==115 and old.stage=='breakdown') and .08 or .84
  local or_,og,ob=hsv(ph,osat,1)
  if old.color==111 then or_,og,ob=1,1,1 end
  local x=smooth((t-p.phaseStart)/blendSeconds)
  cr,cg,cb=or_+(cr-or_)*x,og+(cg-og)*x,ob+(cb-ob)*x
 end
 local alpha=.16+min(.16,p.audioConfidence*.2)
 return clamp(r*(1-alpha)+cr*alpha,0,1),clamp(g*(1-alpha)+cg*alpha,0,1),clamp(b*(1-alpha)+cb*alpha,0,1)
end
function M.beamWidth(p,f,t,ix,iz,original,soloPlan)
 local rank=M.voiceRank(soloPlan,ix,iz)
 if not p or not p.solo or not rank then return original end
 if f and (f.manualFixtureMovementLock==true or f.authoredOwnsIntensity==true) then return original end
 local _,_,_,width=M.voiceSample(p,t,rank,soloPlan.count,f)
 return original*width -- cannot exceed existing user width or create a new halo
end
local sparseCache,sparseOrder={},{}
local function soloCandidate(f,t,ix,iz,hasher,levels)
 if f and t and f.importMove612==t then return nil end
 local first,last=qualified(f,t);if not first then return nil end
 local stage=tostring(f.directorSharedStage or f.musicSection or ''):lower()
 if stage~='build' and stage~='pre_drop' and stage~='breakdown' and stage~='ambient_breakdown' and stage~='bridge' then return nil end
 if f.fakeDrop==true or clamp(f.blackout or 0,0,1)>=.68 or clamp(f.laserBusGate or 1,0,1)<.001 then return nil end
 local beat=60/clamp(f.bpm or f.tempo,60,220);local bars=(last-first)/(beat*4)
 if bars<1.9 or not hasher or not levels then return nil end
 local k=table.concat({song(f),director(f),stage,string.format('%.3f',first),string.format('%.3f',last),ix,iz},':')
 local plan=sparseCache[k]
 if not plan then
  local ranked={}
  for dx=-1,1 do for dz=-1,1 do
   local x,z=ix+dx,iz+dz
   local l=floor(hasher(x,z,881)*4)%4+1
   if finite(levels[l],0)>.065 then
    ranked[#ranked+1]={ix=x,iz=z,weight=hash(k..':'..x..':'..z)}
   end
  end end
  table.sort(ranked,function(a,b)return a.weight<b.weight end)
  local ranks={}
  for n=1,#ranked do
   local c=ranked[n]
   local row=ranks[c.ix]
   if not row then row={};ranks[c.ix]=row end
   row[c.iz]=n
  end
  plan={key=k,active=true,stage=stage,candidates=ranked,rankByX=ranks,count=0,bar=0,
   originalCandidates=#ranked,scheme=hash(k)%3+1}
  sparseCache[k]=plan;sparseOrder[#sparseOrder+1]=k
  if #sparseOrder>24 then sparseCache[table.remove(sparseOrder,1)]=nil end
 end
 local elapsed=max(0,t-first);local b=elapsed/(beat*4)
 local remaining=(last-t)/(beat*4)
 local target
 if stage=='breakdown' or stage=='ambient_breakdown' or stage=='bridge' then
  -- deliberate dark interludes, never a repeated second-by-second strobe
  target=plan.scheme==1 and 0 or plan.scheme==2 and 1 or 2
  if remaining<1 then target=min(3,target+1) end
 elseif bars>=26 then
  if b<4 then target=1 elseif b<8 then target=2 elseif b<16 then target=3
  elseif b<24 then target=4+floor((b-16)/4) elseif b<28 then target=6
  elseif b<31 then target=1 else target=0 end
 elseif bars>=8 then
  local u=b/max(1,bars)
  target=u<.25 and 1 or u<.45 and 2 or u<.75 and 3 or u<.9 and 2 or 1
 else
  target=b<bars*.33 and 1 or b<bars*.67 and 2 or 3
 end
 -- Only medium-length physical solos use the new explicit source score.
 -- Preserve the accepted long 32-bar setup verbatim, including its final
 -- genuinely dark bar.  Deterministic fixture ordering never changes.
 if bars<26 and (stage=='build' or stage=='pre_drop' or stage=='breakdown' or stage=='bridge') then
  local score=compile(f,t)
  local bscore=M.buildState(score,t)
  if bscore and bscore.fixtureLimit~=nil then target=bscore.fixtureLimit end
  if score and score.solo then target=min(target,Voices.count(score.solo,score,t)) end
 end
 -- Pass877: a quiet, tonal, original-source breakdown may spell a few
 -- deliberate notes with ONE already-leased world head at a time. The
 -- score is still authoritative for which physical heads may exist.
 local piano=type(f.directorPianoMoments877)=='table' and f.directorPianoMoments877
 if piano and piano.sourceClock=='original_song_seconds' and
    (stage=='breakdown' or stage=='ambient_breakdown' or stage=='bridge') and
    f.decoderQualified577==true and not f.livingHardOff and not f.manualLaserOff and
    not f.livingAuthoredPriority and clamp(f.blackout or 0,0,1)<.64 and
    clamp(f.laserBusGate or 1,0,1)>.08 then
   -- Pass880: rank up to six EXISTING heads so the final, real-camera
   -- arbiter can select a different visible head for each note. It will
   -- darken all the other candidates; this is NOT six concurrent flashes.
   target=piano.active and min(6,#plan.candidates) or 0
   plan.piano877=true
 else plan.piano877=nil end
 plan.count=min(#plan.candidates,target);plan.bar=b;plan.remaining=remaining
 return plan
end
M.sparse=soloCandidate
function M.selected(p,ix,iz)
 return M.voiceRank(p,ix,iz)~=nil
end
function M.rehearse(f)
 -- Run deterministic, allocation-bounded source-timeline diagnosis offline.
 local a=finite(f.directorSharedSectionStart,0);local b=finite(f.directorSharedSectionFinish,a)
 local beats=max(0,floor((b-a)/max(.25,60/clamp(f.bpm or f.tempo,60,220))))
 local trace={fingerprint=hash(song(f)..'|'..director(f)),beats=beats,phrases=0,patterns={},densityMax=0,flashes=0,violations={}}
 local last=-1
 for t=a,b-.001,max(.25,240/clamp(f.bpm or f.tempo,60,220)*4) do
  local q=compile(f,t)
  if q then
   trace.phrases=trace.phrases+1;trace.patterns[#trace.patterns+1]=q.motion
   trace.densityMax=max(trace.densityMax,q.density)
   if q.motion==last then trace.repeated=1+(trace.repeated or 0) end
   if q.controls.strobe then trace.flashes=trace.flashes+1 end
   last=q.motion
  end
 end
 trace.rarityOK=true;trace.noDoubleShutter=true;trace.cameraIndependent=true
 trace.registeredRealSamplerCount=0
 trace.maxSampledAttenuation=0;trace.maxTargetStep=0
 trace.sampledCandidates=0;trace.brightnessJumps=0
 local prevIntensity=nil;local prevX,prevY,prevZ=nil,nil,nil
 -- Offline only: 16 fixed samples per phrase detect surprise cuts; skips any
 -- unsupported audio inference, so this is an engineering critic, not an
 -- artist/composer substitute or a live full-frame expensive analyzer.
 local samples=min(2048,max(16,trace.phrases*16))
 for j=0,samples-1 do
  local at=a+(b-a)*(j+.5)/samples
  local plan=compile(f,at)
  if plan then
   trace.sampledCandidates=trace.sampledCandidates+1
   local v=M.opacity(plan,f,at,3,4,1,1)
   local x,y,z=M.aim(plan,at,3,4,1,11,21,45,31,55,f)
   trace.maxSampledAttenuation=max(trace.maxSampledAttenuation,v)
   if prevIntensity and abs(v-prevIntensity)>.30 then trace.brightnessJumps=trace.brightnessJumps+1 end
   if prevX then
    local d=sqrt((x-prevX)^2+(y-prevY)^2+(z-prevZ)^2)
    trace.maxTargetStep=max(trace.maxTargetStep,d)
   end
   prevIntensity=v;prevX,prevY,prevZ=x,y,z
  end
 end
 trace.director=director(f);trace.score=clamp(1-.06*trace.brightnessJumps/max(1,samples)-.01*trace.maxTargetStep,0,1)
 trace.criticVersion='629.1-offline-source-rehearsal'
 return trace
end
function M.clear()cache={};order={};sparseCache={};sparseOrder={};lastVerifiedScene826={}end
return M
