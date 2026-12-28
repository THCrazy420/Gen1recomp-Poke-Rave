-- Poke Rave 2.0 -- WORLD TOUR authoritative concert timeline and world event registry.
-- Musical time owns event lifetime, but visible world presentation is map-bound.
-- No already-visible laser/structure/event is allowed to have its coordinates
-- rewritten into a different map when the gameplay map changes.
local V=...
local LightCurve=V.require("LightCueAutomation961")
local FixtureMotion=V.require("LightFixtureMotion964")
local W={VERSION="2.2.0",ANCHOR_WORLD_FIXED="WORLD_FIXED",ANCHOR_WORLD_MOVING="WORLD_MOVING",ANCHOR_PLAYER_RELATIVE="PLAYER_RELATIVE",ANCHOR_CAMERA_SPACE="CAMERA_SPACE"}
local Settings=V.require("Settings")
local Scene=V.require("Scene")
local RaveMusic=V.require("RaveMusic")
local WorldSpace=V.require("WeatherWorldSpace")
local Governor=V.require("PerformanceGovernor")
local Analyzer=V.require("WorldTourSongAnalyzer")
local _audioFeaturesOk,AudioFeatures=pcall(V.require,"RaveShowDirector")
if not _audioFeaturesOk then AudioFeatures=nil end
local Profiles=V.require("WorldTourShowProfiles")
local History=V.require("WorldTourShowHistory")
local FinaleTransition=V.require("WorldTourFinaleTransition")
local Venue=V.require("WorldTourVenueDirector")
local Advanced=V.require("WorldTourAdvanced")
local _gpOk,GrandPlanner=pcall(V.require,"DirectorGrandPlanner");if not _gpOk then GrandPlanner=nil end
local _setOk,SetPlanner=pcall(V.require,"DirectorSetPlanner");if not _setOk then SetPlanner=nil end
local NarrativePlanner do local ok,x=pcall(V.require,"DirectorNarrativePlanner");if ok then NarrativePlanner=x end end
local _perOk,Perception2050=pcall(V.require,"DirectorPerception2050");if not _perOk then Perception2050=nil end
local _smOk,StructureMachine=pcall(V.require,"StructureStateMachine2050");if not _smOk then StructureMachine=nil end
local _lodOk,PerceptualLOD=pcall(V.require,"PerceptualShowLOD2050");if not _lodOk then PerceptualLOD=nil end
local CreativeLighting=V.require("CreativeLightingDirector")
local LightingBrain=V.require("LightingDirectorBrain")
local _sharedOk,SharedConductor=pcall(V.require,"DirectorShowConductor");if not _sharedOk then SharedConductor=nil end
-- Pass753: intercept ONLY proven legacy section-template guesses upstream of
-- the earlier show planners, before their dimmers/stages become irreversible.
local ProvisionalSource753 do local ok,m=pcall(V.require,"DirectorProvisionalSource753");if ok and type(m)=="table" and type(m.section)=="function" then ProvisionalSource753=m end end
-- Pass519/520 evidence-aware movement consumes the shared source-clock
-- judgement, after automatic musical scoring and before the living rig.
local _trustOk,Audible519=pcall(V.require,'DirectorAudiblePayoff519')
if not _trustOk or type(Audible519)~='table' then Audible519=nil end
local _motionOk,PhraseMotion520=pcall(V.require,'DirectorPhraseMotion520')
local _energyOk,DirectorEnergyCue522=pcall(V.require,'DirectorEnergyCue522')
local _catalogOk,DirectorLaserCatalog522=pcall(V.require,'DirectorLaserCatalog522')
if not _motionOk or type(PhraseMotion520)~='table' then PhraseMotion520=nil end
-- Pass528 source-clock section rig and player-annotated solo choreography.
local _rig528ok,RigParticipation528=pcall(V.require,'DirectorRigParticipation528')
if not _rig528ok or type(RigParticipation528)~='table' then RigParticipation528=nil end
local _mel528ok,Melodic528=pcall(V.require,'DirectorMelodicChoreography528')
if not _mel528ok or type(Melodic528)~='table' then Melodic528=nil end
local _spec528ok,Spectral528=pcall(V.require,'DirectorSpectralCounterpoint528')
if not _spec528ok or type(Spectral528)~='table' then Spectral528=nil end
local _voice530ok,SourceVoice530=pcall(V.require,'DirectorSourceVoiceChoreography530')
if not _voice530ok or type(SourceVoice530)~='table' then SourceVoice530=nil end
-- Pass755: the exact RAVE-owned module must cross into BA's shared
-- renderer as an already loaded reference, NEVER via BA's V.require.
local Festival50Score755 do local ok,m=pcall(V.require,'DirectorFestival50Score755');if ok and type(m)=='table' and type(m.apply)=='function' then Festival50Score755=m end end
local _stage535ok,Stagecraft535=pcall(V.require,'DirectorUnifiedStagecraft535')
local _world540ok,StageWorld540=pcall(V.require,'DirectorSceneWorld540')
if not _world540ok or type(StageWorld540)~='table' then StageWorld540=nil end
if not _stage535ok or type(Stagecraft535)~='table' then Stagecraft535=nil end
local _layer529ok,LayeredThesis529=pcall(V.require,'DirectorLayeredThesis529')
if not _layer529ok or type(LayeredThesis529)~='table' then LayeredThesis529=nil end
-- Pass490: user-confirmed form corrections survive song changes/re-analysis.
local _annoOk,AnnotationEditor=pcall(V.require,'DirectorAnnotationEditor489')
if not _annoOk or type(AnnotationEditor)~='table' or type(AnnotationEditor.apply)~='function' then AnnotationEditor=nil end
local _storeOk,AnnotationStore=pcall(V.require,'DirectorAnnotationStore490')
if not _storeOk or type(AnnotationStore)~='table' or type(AnnotationStore.load)~='function' or type(AnnotationStore.save)~='function' then AnnotationStore=nil end
local function restoreUserSongEdits(a)
 if not a or not AnnotationStore then return a,{status='annotation_storage_unavailable'} end
 return AnnotationStore.load(a)
end
local _execOk,ExecutionFoundation=pcall(V.require,"DirectorExecutionFoundation");if not _execOk then ExecutionFoundation=nil end
local _mixerOk,PhotometricMixer=pcall(V.require,"DirectorPhotometricMixer");if not _mixerOk then PhotometricMixer=nil end
local _decomposeOk,WorldDecomposer=pcall(V.require,"DirectorWorldDecomposer");if not _decomposeOk then WorldDecomposer=nil end
local _perfOk,StructurePerformance=pcall(V.require,"StructurePerformanceDirector");if not _perfOk then StructurePerformance=nil end
local _lightingThesisOk,LightingThesis476=pcall(V.require,'DirectorLightingThesis476');if not _lightingThesisOk then LightingThesis476=nil end
local _livingOk,LivingLightshow=pcall(V.require,"LivingLightshowDirector");if not _livingOk then LivingLightshow=nil end
local _structureScoreOk,LivingStructureScore=pcall(V.require,"LivingStructureScore");if not _structureScoreOk then LivingStructureScore=nil end
local _scoreClockOk,StructureMusicClock=pcall(V.require,"StructureMusicClock");if not _scoreClockOk then StructureMusicClock=nil end
local _stageOk,Stagecraft=pcall(V.require,"WorldTourStagecraft");if not _stageOk then Stagecraft=nil end
local _crowdRenderOk,RaveNpcRender=pcall(V.require,"RaveNpcRender");if not _crowdRenderOk then RaveNpcRender=nil end
local _polish408Ok,ConcertPolish408=pcall(V.require,"ConcertPolish408");if not _polish408Ok then ConcertPolish408=nil end
local _polish409Ok,ConcertPolish409=pcall(V.require,"ConcertPolish409");if not _polish409Ok then ConcertPolish409=nil end
local _mbOk,MyBeats=pcall(V.require,"MyBeats");if not _mbOk then MyBeats=nil end

local function clamp(v,a,b)v=tonumber(v)or 0;if v<a then return a elseif v>b then return b end;return v end
local function copy(t)local o={};for k,v in pairs(t or{})do o[k]=v end;return o end
local function songKey(track)local id=track and Analyzer.identity(track)or"none";return id end
local S={nextId=1,events={},order={},history={},byKey={},track=nil,serial=-1,songId=nil,lastSongTime=0,cycle=0,epoch=0,venue=nil,analysis=nil,profile=nil,battle=false,battleSerial=0,headlineReadyAt=0,paused=false,freeze=false,frozenTime=nil,forcedSection=nil,forcedUntil=0,selectedEvent=1,renderStats={laserCount=0,fixtureCount=0,environmentLightCount=0,fogState="-",cloudState="-"},performanceTier="HIGH",lastGovernorScale=1,runtimePreset=nil,runtimePresetName=nil,lastSection=nil,historyFilter="recent",lastTransportAction=nil,lastTransportSerial=-1,worldClock=0,structureMusicClock=nil,_structureScoreClock={},structureAnchor=nil,lastMap=nil,mapTransitions=0,lastMapTransitionAt=-999,transitionGraceUntil=-999,mapTransitionGraceUntil=-999,lastMapTransitionFrom=nil,lastMapTransitionTo=nil,mapRetiredEvents=0,pendingVenue=nil,pendingVenueMap=nil,venueHandoffs=0,structureBlockedCue=nil,structureBlockedProgram=nil,parkedStructures={},builtinRebuildStarted=false,builtinRebuildTimer=0,physicalRigAnchors={},mapShowHandoff=nil,_mapLastPlayer={},_mapEdgePrep=nil,_structureIslandScopes={}}
W._state=S
local QA_EFFECTS={
 {name="FAN CHASE",family="laser_activation",role="laser_projector",program="fan_chase"},
 {name="LASER CAGE",family="laser_activation",role="laser_projector",program="laser_cage"},
 {name="MOVING WASH",family="wash",role="wash"},
 {name="SEARCHLIGHT",family="searchlight",role="searchlight"},
 {name="GROUND FOG",family="ground_fog",role="accent"},
 {name="CLOUD FLASH",family="cloud_flash",role="wash"},
 {name="BASS WAVE",family="bass_wave",role="floor"},
 {name="ENVIRONMENT LIGHT",family="environmental_illumination",role="uplight"},
 {name="WATER LIGHT",family="water_lighting",role="wash"},
 {name="HEADLINE",family="headline",role="laser_projector",spectacle="HEADLINE"},
 {name="RAVE PORTAL",family="rave_portal",role="laser_projector",program="rave_portal",spectacle="PEAK"},
 {name="LIGHT CURTAIN",family="volumetric_light_curtain",role="wash",program="volumetric_light_curtain",spectacle="PEAK"},
 {name="KINETIC GRID",family="kinetic_grid",role="moving_spot",program="kinetic_grid",spectacle="PEAK"},
 {name="SKY CHOREOGRAPHY",family="sky_choreography",role="searchlight",program="sky_choreography",spectacle="HEADLINE"},
}
local QA_VENUES={"dense_town","town_plaza","open_route","open_field","forest","shoreline","water","pokemon_center","gym","stadium","bridge","cave","generic_indoor","battle"}
local QA_DIRECTORS={"headliner","laser_architect","cinematic","bass_destroyer","trance_dream","underground","chaos"}
local SPECTACLE_RULES={AMBIENT={max=12,spacing=.05},SUPPORTING={max=8,spacing=.12},PRIMARY={max=4,spacing=.35},PEAK={max=2,spacing=.75},HEADLINE={max=1,spacing=8}}
-- Forward declaration is deliberate: spectacle budgeting runs before the event
-- helpers are otherwise declared, and must always use the song-clock age rather
-- than accidentally resolving a global eventAge on a rarely exercised path.
local eventAge
-- Pass579: capacity checks need only know whether a level is full. Once
-- the threshold is met, scanning more active show events cannot affect the
-- admission decision. No event list, clocks or fixture state are modified.
local function spectacleCount(level,t,stopAt)
  local n=0
  for _,e in pairs(S.events)do
    if e and not e.retired and tostring(e.spectacle or"SUPPORTING"):upper()==level and eventAge(e,t)<(tonumber(e.duration)or 0)then
      n=n+1
      if stopAt~=nil and n>=stopAt then return n end
    end
  end
  return n
end
local function reserveSpectacle(level,t,forced)
  level=tostring(level or"SUPPORTING"):upper();if forced then S.lastSpectacleAt[level]=t;return true end
  local rule=SPECTACLE_RULES[level]or SPECTACLE_RULES.SUPPORTING;local last=tonumber(S.lastSpectacleAt[level])or-999999
  if t-last<(tonumber(rule.spacing)or 0)then S.spectacleRejected[level]=(S.spectacleRejected[level]or 0)+1;return false end
  local capacity=tonumber(rule.max)or 999
  if spectacleCount(level,t,capacity)>=capacity then S.spectacleRejected[level]=(S.spectacleRejected[level]or 0)+1;return false end
  S.lastSpectacleAt[level]=t;return true
end

local function nextId()local id=string.format("SHOW_EVENT_%06d",S.nextId);S.nextId=S.nextId+1;return id end
local function nowSongTime()if S.freeze and S.frozenTime~=nil then return S.frozenTime end;return S.lastSongTime or 0 end
eventAge=function(e,t)
  if e and e.persistenceBehavior=="cross_song"then
    local age=math.max(0,(tonumber(S.worldClock)or 0)-(tonumber(e.worldTimestamp)or 0))
    -- Dev504: a short automatic MANUAL-TRANSPORT transition is a visual
    -- performance cue, not persistent world hardware. Its authored duration
    -- cannot be stretched across seconds of decoded music by the .25s world
    -- integration clamp. Do not alter any authored, finale or DJ bridge.
    if e.manualBridgeSerial504~=nil then
      if e.manualBridgeSerial504~=S.serial or e.manualBridgeCycle504~=S.cycle then return math.max(age,e.duration) end
      if S.manualBridgeSourceSerial504==S.serial and type(t or nowSongTime())=='number' then
        local sourceAge=(t or nowSongTime())-e.manualBridgeStart504
        if sourceAge==sourceAge and sourceAge<math.huge then age=math.max(age,sourceAge) end
      end
    end
    return age
  end
  t=t or nowSongTime();return math.max(0,t-(e.songTimestamp or 0))
end
-- Pass596: an unfiltered, synchronous render query may reuse the event's age
-- across visibility, local position and alpha. Filtered/QA callbacks retain
-- historical independent evaluations so callbacks cannot observe stale state.
local function alphaForAtAge596(e,t,age)
  local dur=tonumber(e.curveSourceSeconds or e.duration)or 0;if dur<=0 then return 0 end;local a=1
  local fi=math.max(0,tonumber(e.fadeIn)or 0);local fo=math.max(0,tonumber(e.fadeOut)or 0)
  if fi>0 and age<fi then a=math.min(a,age/fi)end;if fo>0 and age>dur-fo then a=math.min(a,math.max(0,(dur-age)/fo))end
  if e.crossSongLifecycle=="transition_bridge" and tonumber(e.crossSongRetireSerial)==tonumber(S.serial) and e.crossSongRetireSongAt then
    local span=math.max(.001,(tonumber(e.crossSongRetireSongAt)or 0)-(tonumber(e.crossSongFadeStartSongTime)or 0))
    local remain=((tonumber(e.crossSongRetireSongAt)or 0)-(t or nowSongTime()))/span
    a=math.min(a,clamp(remain,0,1))
  end
  -- Preserve the base alpha/fade and shutter authority; custom keyframes can
  -- only DIM the result, never brighten beyond the original cue limit.
  if e.eventType=='authored_cue' and e.intensityKeys~=nil then
    a=a*LightCurve.evaluate(e.intensityKeys,age/dur)
  end
  return clamp(a,0,1)
end
-- Keep the original public/internal two-argument helper stable for historical
-- source extraction and filtered queries; only the unfiltered hot path skips
-- recalculating the already known age.
local function alphaFor(e,t)return alphaForAtAge596(e,t,eventAge(e,t))end
local function isAlive(e,t)return e and not e.retired and eventAge(e,t)<(tonumber(e.duration)or 0)end
-- A nil result is dead; an age of zero is valid. Computes exactly the same
-- bounds as isAlive, while giving the presentation query its one authoritative
-- age sample for this song/world observation (no caching across frames).
local function liveAge596(e,t)
  if not e or e.retired then return nil end
  local age=eventAge(e,t)
  -- Negate the historical '<' test, rather than using '>=': a NaN clock or
  -- duration must remain ineligible just as it was under isAlive().
  if not (age<(tonumber(e.duration)or 0)) then return nil end
  return age
end
local function currentMap()
  -- Scene.now is a render snapshot and Gen2 voxel hosts may temporarily point it
  -- at a streamed neighbour while drawing terrain. The live overworld is the
  -- gameplay authority for map ownership and must win whenever available.
  if Scene and type(Scene.overworld)=="function" then
    local ok,ow=pcall(Scene.overworld)
    if ok and type(ow)=="table" and type(ow.map)=="table" and ow.map.id~=nil then return tostring(ow.map.id) end
  end
  local world=V.mod and V.mod.world
  if world and type(world.current)=="function" then
    local ok,cur=pcall(world.current,world)
    if ok then
      if type(cur)=="table" and cur.id~=nil then return tostring(cur.id) end
      if type(cur)=="string" and cur~="" then return cur end
    end
  end
  local sc=Scene and Scene.now or{}
  return tostring(sc.mapId or sc.map or select(3,WorldSpace.currentOrigin())or"unknown")
end
local function stableGameplayMap()
  local m=currentMap()
  if m~="" and m~="unknown" then return m end
  local last=tostring(S.lastMap or "")
  if last~="" and last~="unknown" then return last end
  return m
end
-- Pass84: World Tour must never turn a render camera or previous-map
-- Scene.now sample into a physical show effect. The same map-local player
-- evidence that authorizes the laser rig authorizes ordinary accent events.
local function currentPlayerLocal()
  local mapId=currentMap()
  local function bounded(px,pz,map)
    px,pz=tonumber(px),tonumber(pz)
    if not px or not pz or px~=px or pz~=pz or math.abs(px)>10000000 or math.abs(pz)>10000000 then return nil,nil end
    local x,z=px+8,pz+8
    if type(map)=="table" then
      local w,h=tonumber(map.widthCells),tonumber(map.heightCells)
      if (not w or w<=0) and type(map.def)=="table" then w=(tonumber(map.def.width)or 0)*2 end
      if (not h or h<=0) and type(map.def)=="table" then h=(tonumber(map.def.height)or 0)*2 end
      if w and w>0 and (x<.5 or x>w*16-.5) then return nil,nil end
      if h and h>0 and (z<.5 or z>h*16-.5) then return nil,nil end
    end
    return x,z
  end
  local world=Scene and type(Scene.overworld)=="function" and select(2,pcall(Scene.overworld)) or nil
  if type(world)=="table" and type(world.map)=="table"
      and tostring(world.map.id or "") == tostring(mapId) then
    local p=world.player or world.hero or world.avatar
    if type(p)=="table" then
      if tonumber(p.px) and tonumber(p.py) then
        -- Do not fall back to Scene.now if this authoritative sample is invalid:
        -- it may still carry the *previous* map's last visible player frame.
        return bounded(p.px,p.py,world.map)
      end
      local cx,cz=tonumber(p.cellX or p.tileX or p.tx),tonumber(p.cellY or p.tileY or p.ty)
      if cx and cz then return bounded(cx*16,cz*16,world.map) end
      return nil,nil -- an avatar exists but has no trustworthy coordinates
    end
    -- Avatar absent (e.g. scene reload): a MAP-MATCHED, explicit Scene.now
    -- player position can be used, but never the camera or stale-map sample.
  end
  local sc=Scene and Scene.now or nil
  if type(sc)=="table" and sc.playerPosKnown~=false
      and tostring(sc.mapId or "") == tostring(mapId) then
    return bounded(sc.playerWorldX,sc.playerWorldY,nil)
  end
  -- Camera coordinates (camX/camY, eye/focus) are never player positions.
  return nil,nil
end

-- Map-owned hardware never changes its local position. Instead, the outgoing
-- concert aims TOWARD a connected boundary and the destination equipment sweeps
-- IN from its entrance. This is one musical show handed between two sets of
-- stationary physical emitters, not one emitter being re-parented to the camera.
local MAP_SWEEP_SECONDS=1.45
local function mapExtent(m)
  if type(m)~="table" then return nil,nil end
  local w,h=tonumber(m.widthCells),tonumber(m.heightCells)
  if (not w or w<=0) and type(m.def)=="table" then w=(tonumber(m.def.width)or 0)*2 end
  if (not h or h<=0) and type(m.def)=="table" then h=(tonumber(m.def.height)or 0)*2 end
  return w and w>0 and w*16 or nil,h and h>0 and h*16 or nil
end
local function nearestEntrance(x,z,map)
  local w,h=mapExtent(map)
  if not w or not h then return x,z,false end
  local a=math.min(x,w-x,z,h-z)
  if a==x then return 8,clamp(z,8,h-8),true end
  if a==w-x then return w-8,clamp(z,8,h-8),true end
  if a==z then return clamp(x,8,w-8),8,true end
  return clamp(x,8,w-8),h-8,true
end
local function handoffProgress()
  local h=S.mapShowHandoff
  if not h then return 1 end
  return clamp(((tonumber(S.worldClock)or 0)-(tonumber(h.started)or 0))/MAP_SWEEP_SECONDS,0,1)
end
-- Presentation-only plan. Never writes an anchor or advances the music timeline.
-- An unknown/disconnected map has local in-sweep, NOT a fabricated world bridge.
function W.mapShowHandoff(mapId)
  local map=tostring(mapId or stableGameplayMap())
  if map~=stableGameplayMap() then return nil end
  local h=S.mapShowHandoff
  if h and tostring(h.toMap)==map then
    local p=handoffProgress()
    if p<1 then
      local x,z=currentPlayerLocal()
      if not x or not z then return nil end -- wait for local seam frame
      return {mode="incoming",fromMap=h.fromMap,toMap=map,progress=p,
        gain=.30+.70*(p*p*(3-2*p)),entranceX=h.entranceX,entranceZ=h.entranceZ,
        playerX=x,playerZ=z,connected=h.connected==true,fromRigId=h.fromRigId,
        directionX=h.directionX,directionZ=h.directionZ}
    end
  end
  local q=S._mapEdgePrep
  if q and q.map==map and (tonumber(q.amount)or 0)>.001 then
    return {mode="approach",fromMap=map,toMap=nil,progress=clamp(q.amount,0,1),
      gain=1,entranceX=q.edgeX,entranceZ=q.edgeZ,playerX=q.playerX,playerZ=q.playerZ,
      connected=false}
  end
  return nil
end

local function transitionInGrace()
  return (tonumber(S.worldClock)or 0)<(tonumber(S.mapTransitionGraceUntil)or -1)
end
local function resolveWorldPosition(opts)
  opts=opts or{};local map=tostring(opts.originatingMap or currentMap());local mode=opts.anchorMode or W.ANCHOR_WORLD_FIXED
  if mode==W.ANCHOR_CAMERA_SPACE then return nil,nil,map end
  if opts.worldX~=nil and opts.worldZ~=nil then return tonumber(opts.worldX)or 0,tonumber(opts.worldZ)or 0,map end
  local lx=tonumber(opts.localX or opts.x or 0)or 0;local lz=tonumber(opts.localZ or opts.z or 0)or 0;local wx,wz=WorldSpace.toWorld(lx,lz,map);return wx,wz,map
end
local function resetStructureAnchorState()
  S.structureAnchor={serial=S.serial,cycle=S.cycle,lastMode="off",cue=nil,program=nil,id=nil,worldX=nil,worldZ=nil,localX=nil,localZ=nil,originatingMap=nil,activation=0}
  return S.structureAnchor
end
local function structureAnchorState()
  local st=S.structureAnchor
  if type(st)~="table" or st.serial~=S.serial or st.cycle~=S.cycle then st=resetStructureAnchorState() end
  -- dev.27: a gameplay-map ID change is not, by itself, a structure lifecycle
  -- event. Connected seams keep this exact lease/ID/clock alive and rebase its
  -- canonical world position at presentation time. The verified map-transition
  -- handler explicitly parks/clears the lease only for a disjoint/unknown warp.
  return st
end
local function retire(e,reason)
  if not e or e.retired then return end;e.retired=true;e.retiredReason=reason or"expired";e.retiredAt=nowSongTime();S.events[e.id]=nil;S.byKey[e.eventKey]=nil
  S.history[#S.history+1]=e;if #S.history>128 then table.remove(S.history,1)end
end
-- Pass847 split provenance contract: an authored WORLD_FIXED cue belongs
-- to its birth map and survives a temporary visit to another map while alive.
-- A one-shot signature moment is a single entrance spectacle, not persistent
-- hardware: leaving its map retires it and tombstones its event key until the
-- next song/seek, so it cannot replay upon a quick map return.
local function retireDepartedMapCues(fromMap)
  local leaving={}
  for id,e in pairs(S.events) do
    if e.eventType=="signature_moment" and e.persistenceBehavior~="cross_song"
        and e.anchorMode~=W.ANCHOR_PLAYER_RELATIVE
        and e.anchorMode~=W.ANCHOR_CAMERA_SPACE
        and tostring(e.originatingMap)==tostring(fromMap) then
      leaving[#leaving+1]=id
    end
  end
  S._departedCueKeys=S._departedCueKeys or {}
  for _,id in ipairs(leaving) do
    local e=S.events[id]
    if e then
      S._departedCueKeys[e.eventKey]=true
      retire(e,"map_transition")
      S.mapRetiredEvents=(tonumber(S.mapRetiredEvents)or 0)+1
    end
  end
end
local function retireIncompatible(reason)
  local ids={};for id,e in pairs(S.events)do if e.persistenceBehavior~="cross_song"then ids[#ids+1]=id end end;for _,id in ipairs(ids)do retire(S.events[id],reason or"song_change")end
  S.structureAnchor=nil;S.parkedStructures={};S.structureBlockedCue=nil;S.structureBlockedProgram=nil
end
local function prepareCrossSongHandoff(priorSerial,newSerial,newSong,newTrack,newSongTime)
  local now=tonumber(S.worldClock)or 0
  for _,e in pairs(S.events)do
    if e and e.persistenceBehavior=="cross_song" and tonumber(e.sourceSerial)==tonumber(priorSerial) then
      if e.crossSongLifecycle=="persistent_world" or e.eventType=="primary_rig" then
        -- The physical rig is world hardware, not an outgoing-song cue. Keep its
        -- identity and world timestamp, but transfer bookkeeping to the incoming
        -- song so ownership audits never mistake persistent hardware for stale art.
        e.sourceSerial=tonumber(newSerial)or 0;e.songSerial=e.sourceSerial
        e.sourceSong=tostring(newSong or e.sourceSong or"none")
        e.sourceTitle=tostring(newTrack and newTrack.title or e.sourceTitle or"")
      elseif e.crossSongLifecycle=="transition_bridge" then
        -- DJ bridge cues may cross the promotion boundary, but only long enough
        -- to finish a soft release. Clamp their remaining world-clock lifetime
        -- instead of hard-clearing them and causing visible structure/light pops.
        local age=eventAge(e);local grace=math.max(.18,math.min(1.35,tonumber(e.fadeOut)or .45))
        e.duration=math.min(tonumber(e.duration)or(age+grace),age+grace)
        e.fadeOut=math.min(math.max(.08,tonumber(e.fadeOut)or grace),grace)
        e.crossSongRetireAt=now+grace
        -- The world/event clock is deliberately frame-clamped at low FPS, so it
        -- cannot be the sole settled-handoff authority. Tie the bridge release to
        -- the incoming audio clock as well: after promotion, 1.35 real song
        -- seconds is the maximum lifetime even if only a few heavy 3D frames ran.
        e.crossSongRetireSerial=tonumber(newSerial)or 0
        e.crossSongFadeStartSongTime=tonumber(newSongTime)or 0
        e.crossSongRetireSongAt=e.crossSongFadeStartSongTime+grace
      end
    end
  end
end
function W.createEvent(opts)
  opts=opts or{};local key=opts.eventKey
  -- One-shot signature moments are retired on map exit and cannot respawn on
  -- the return trip; authored world-fixed cues keep their real event identity.
  if key and opts.eventType=="signature_moment" and S._departedCueKeys
      and S._departedCueKeys[key] then return nil,false end
  -- Pass847: a live world-fixed cue is preserved across map changes; existing
  -- byKey identity is preferred over a new event (never double-create).
  if key and S.byKey[key]then local old=S.events[S.byKey[key]];if isAlive(old)then return old,false end end
  local wx,wz,map=resolveWorldPosition(opts);local t=tonumber(opts.songTimestamp);if t==nil then t=nowSongTime()end
  local intensityKeys,keyProblem=LightCurve.copy(opts.intensityKeys)
  if opts.intensityKeys~=nil and not intensityKeys then return nil,keyProblem end
  local fixtureMotionKeys,motionProblem=FixtureMotion.copy(opts.fixtureMotionKeys)
  if opts.fixtureMotionKeys~=nil and not fixtureMotionKeys then return nil,motionProblem end
  if fixtureMotionKeys and (opts.anchorMode~='WORLD_FIXED' or type(opts.fixtureId)~='string'
      or opts.fixtureId=='') then return nil,'World-fixed fixture patch required' end
  local e={id=nextId(),curveSourceSeconds=tonumber(opts.curveSourceSeconds),intensityKeys=intensityKeys,fixtureMotionKeys=fixtureMotionKeys,eventKey=key or("adhoc:"..S.nextId),eventType=tostring(opts.eventType or"fixture"),sourceSong=tostring(opts.sourceSong or S.songId or"none"),sourceTitle=tostring(opts.sourceTitle or(S.track and S.track.title)or""),sourceSerial=tonumber(opts.sourceSerial)or S.serial,owningDirector=tostring(opts.owningDirector or Settings.get("raveDirector")or"headliner"),musicalTrigger=tostring(opts.musicalTrigger or"continuous"),sourceCue=opts.sourceCue,songTimestamp=t,creationTimestamp=t,worldTimestamp=tonumber(opts.worldTimestamp)or tonumber(S.worldClock)or 0,duration=math.max(.02,tonumber(opts.duration)or 4),age=0,remainingLifetime=0,fadeIn=math.max(0,tonumber(opts.fadeIn)or .08),fadeOut=math.max(0,tonumber(opts.fadeOut)or .6),worldX=wx,worldY=tonumber(opts.worldY or opts.y or 0)or 0,worldZ=wz,orientation=tonumber(opts.orientation)or 0,velocityX=tonumber(opts.velocityX)or 0,velocityY=tonumber(opts.velocityY)or 0,velocityZ=tonumber(opts.velocityZ)or 0,originatingMap=map,anchorLocalX=tonumber(opts.localX or opts.x),anchorLocalZ=tonumber(opts.localZ or opts.z),currentVisibility=false,fixtureRole=tostring(opts.fixtureRole or"beam"),effectFamily=tostring(opts.effectFamily or opts.eventType or"fixture"),paletteState=opts.paletteState,paletteA=tonumber(opts.paletteA),paletteB=tonumber(opts.paletteB),paletteMix=tonumber(opts.paletteMix),intensity=clamp(opts.intensity or 1,0,2),movementProgram=tostring(opts.movementProgram or"hold"),renderPriority=clamp(opts.renderPriority or .6,0,1),performancePriority=clamp(opts.performancePriority or .6,0,1),geometryInteraction=opts.geometryInteraction~=false,battleTransitionBehavior=tostring(opts.battleTransitionBehavior or"adapt"),persistenceBehavior=tostring(opts.persistenceBehavior or"song_event"),anchorMode=opts.anchorMode or W.ANCHOR_WORLD_FIXED,spectacle=tostring(opts.spectacle or"SUPPORTING"),reasonFired=tostring(opts.reasonFired or opts.musicalTrigger or"show cue"),realDropConfidence=tonumber(opts.realDropConfidence),fakeDropConfidence=tonumber(opts.fakeDropConfidence),targetDropTime=tonumber(opts.targetDropTime),targetKind=opts.targetKind,signatureMomentId=opts.signatureMomentId,transitionStyle=opts.transitionStyle,volumeShape=opts.volumeShape,volumeWidth=tonumber(opts.volumeWidth),volumeHeight=tonumber(opts.volumeHeight),volumeDepth=tonumber(opts.volumeDepth),volumeDensity=tonumber(opts.volumeDensity),volumeFalloff=opts.volumeFalloff,lightRadius=tonumber(opts.lightRadius),lightHeight=tonumber(opts.lightHeight),lightReceiverBudget=tonumber(opts.lightReceiverBudget),reflectionStrength=tonumber(opts.reflectionStrength),cloudLightStrength=tonumber(opts.cloudLightStrength),beatStart=tonumber(opts.beatStart),movementSpeed=clamp(opts.movementSpeed or 1,.25,4),spread=clamp(opts.spread or .5,0,1),beatSync=opts.beatSync==true,frequency=clamp(opts.frequency or 1,.25,8),layer=math.floor(clamp(opts.layer or 1,1,8)),lodState="FULL",songSerial=tonumber(opts.sourceSerial)or S.serial,cycle=S.cycle,worldSpaceEpoch=WorldSpace.epoch(),crossSongLifecycle=opts.crossSongLifecycle,fixtureId=opts.fixtureId,fixturePanTargetX=tonumber(opts.fixturePanTargetX),fixturePanTargetY=tonumber(opts.fixturePanTargetY),fixturePanTargetZ=tonumber(opts.fixturePanTargetZ),fixtureBeamAngle=tonumber(opts.fixtureBeamAngle),fixtureRange=tonumber(opts.fixtureRange),fixtureOpticalRole=opts.fixtureOpticalRole}
  -- Explicit WORLD coordinates are the placement authority, not the current
  -- gameplay map or an optional/stale localX supplied by another subsystem.
  -- Defer display when the birth map has no independently confirmed origin.
  -- Recompute its local presentation whenever that map's trusted origin changes.
  e.worldSpaceAnchored=(opts.worldX~=nil and opts.worldZ~=nil)
      and e.anchorMode~=W.ANCHOR_CAMERA_SPACE
      and e.anchorMode~=W.ANCHOR_PLAYER_RELATIVE or false
  if e.worldSpaceAnchored then
    local ox,oz
    if type(WorldSpace.knownOrigin)=="function" then ox,oz=WorldSpace.knownOrigin(map) end
    if type(ox)=="number" and type(oz)=="number" then
      e.anchorLocalX,e.anchorLocalZ=e.worldX-ox,e.worldZ-oz
    else e.anchorLocalX,e.anchorLocalZ=nil,nil end
  end
  S.events[e.id]=e;S.order[#S.order+1]=e.id;S.byKey[e.eventKey]=e.id;return e,true
end
function W.getEvent(id)return S.events[id]end
function W.eventLocalPosition(e,mapId,t,sharedPx,sharedPz,hasSharedPlayer,observedAge,verifiedOx,verifiedOz)
  if not e then return nil end
  t=t or nowSongTime()
  local age=observedAge
  if age==nil then age=eventAge(e,t) end
  if e.anchorMode==W.ANCHOR_CAMERA_SPACE then return nil,nil,nil end
  local map=tostring(mapId or currentMap())
  -- 2.0.46: PLAYER_RELATIVE presentation belongs to the live player frame,
  -- not to the map on which the cue was first created. Keeping the same event
  -- alive through a seamless connection preserves choreography/moving-head
  -- state while its anchor follows the player's new map-local coordinates.
  if e.anchorMode==W.ANCHOR_PLAYER_RELATIVE then
    -- Pass590: unfiltered same-query snapshot is valid only within this
    -- synchronous world render. Outside that query preserve live reads.
    local x,z
    if hasSharedPlayer then x,z=sharedPx,sharedPz else x,z=currentPlayerLocal() end
    if x==nil or z==nil then return nil,nil,nil end
    return x,tonumber(e.worldY)or 0,z
  end
  if tostring(e.originatingMap or "")~=map then return nil,nil,nil end
  if e.worldSpaceAnchored then
    local ox,oz=verifiedOx,verifiedOz
    if ox==nil or oz==nil then
      if type(WorldSpace.knownOrigin)=="function" then ox,oz=WorldSpace.knownOrigin(map) end
    end
    if type(ox)~="number" or type(oz)~="number" then return nil,nil,nil end
    return (tonumber(e.worldX)or 0)-ox+(tonumber(e.velocityX)or 0)*age,
      (tonumber(e.worldY)or 0)+(tonumber(e.velocityY)or 0)*age,
      (tonumber(e.worldZ)or 0)-oz+(tonumber(e.velocityZ)or 0)*age
  end
  -- 2.0.45: every visible World Tour event is rendered in the LOCAL frame of
  -- its birth map. Connected WeatherWorldSpace origins are metadata for weather,
  -- not concert transforms. This prevents route-origin accumulation from pushing
  -- the whole show one/two/three maps ahead after repeated travel.
  local x=(tonumber(e.anchorLocalX)or 0)+(tonumber(e.velocityX)or 0)*age
  local z=(tonumber(e.anchorLocalZ)or 0)+(tonumber(e.velocityZ)or 0)*age
  local y=(tonumber(e.worldY)or 0)+(tonumber(e.velocityY)or 0)*age
  return x,y,z
end

local function tierFor(scale)
  scale=tonumber(scale)or 1;if scale>=.90 then return"ULTRA"elseif scale>=.74 then return"HIGH"elseif scale>=.56 then return"MEDIUM"else return"LOW"end
end
-- Pass583: contributionLod only reads its argument in our existing Governor.
-- A private single-use scratch record avoids an ephemeral options table per
-- visible event per query. Reentrant calls fall back to an independent record.
local GC582 -- declared before the governor scratch path (actual state initialized below)
local lodParams583={}
local lodScratchBusy583=false
local function allowed(e,scale,lx,lz,sharedPx,sharedPz,hasSharedPlayer)
  -- PLAYER_RELATIVE rigs remain continuous across connected-map seams. Map
  -- transition grace applies only to map-owned world geometry/structures; the
  -- live player-follow rig must not blink/reset at a connection boundary.
  if Governor and type(Governor.contributionLod)=="function"then
    -- Stage visibility from the authoritative map-local player only. If the
    -- gameplay position has not settled (camera-only/stale-map frame), defer
    -- distance culling instead of binding world lights to the view camera.
    local px,pz
    if hasSharedPlayer then px,pz=sharedPx,sharedPz else px,pz=currentPlayerLocal() end
    local dist=0
    if px~=nil and pz~=nil then
      local dx,dz=(tonumber(lx)or px)-px,(tonumber(lz)or pz)-pz
      dist=math.sqrt(dx*dx+dz*dz)
    end
    local reuse=not lodScratchBusy583 and W._qaDisableGC582~=true
    local opts=reuse and lodParams583 or {}
    if reuse then lodScratchBusy583=true;GC582.lodReuses=GC582.lodReuses+1
    else GC582.lodFallbacks=GC582.lodFallbacks+1 end
    opts.priority=e.performancePriority;opts.spectacle=e.spectacle
    opts.musical=e.musicalTrigger and 1 or .62
    opts.visibility=tonumber(e.alpha)or 1;opts.distance=dist
    opts.range=tonumber(e.lightRadius)or 72;opts.camera=1;opts.role=e.fixtureRole
    local keep,lod,mul,score=Governor.contributionLod(opts)
    if reuse then lodScratchBusy583=false end
    e.lodState=lod or"FULL";e.lodScale=tonumber(mul)or 1;e.contributionScore=score;return keep~=false
  elseif Governor and type(Governor.eventLod)=="function"then local keep,lod,mul=Governor.eventLod(e.performancePriority,e.spectacle);e.lodState=lod or"FULL";e.lodScale=tonumber(mul)or 1;return keep~=false end
  scale=tonumber(scale)or 1;if e.spectacle=="HEADLINE"or e.spectacle=="PEAK"or e.performancePriority>=.82 then e.lodState=scale<.55 and"REDUCED"or"FULL";return true end
  local threshold=(1-scale)*.90;if e.performancePriority<threshold then e.lodState="CULLED";return false end
  e.lodState=(scale<.70 and e.performancePriority<.70)and"REDUCED"or"FULL";return true
end
-- Pass964: sample opt-in fixture automation in the original song-clock
-- render snapshot. Never mutate the world event or the saved fixture.
local function applyFixtureMotionToSnapshot964(v)
 if v.eventType~='authored_cue' or v.fixtureMotionKeys==nil then return end
 if type(v.fixtureId)~='string' or v.anchorMode~='WORLD_FIXED' then
  v.fixtureId=nil;v.alpha=0;return
 end
 local duration=tonumber(v.curveSourceSeconds or v.duration)or 0
 if duration<=.001 then v.fixtureId=nil;v.alpha=0;return end
 local dx,dy,dz,mix=FixtureMotion.evaluate(v.fixtureMotionKeys,v.age/duration)
 if dx==nil then v.fixtureId=nil;v.alpha=0;v.fixtureMotionRejected=true;return end
 local x,y,z=tonumber(v.fixturePanTargetX),tonumber(v.fixturePanTargetY),tonumber(v.fixturePanTargetZ)
 if not(x and y and z) then v.fixtureId=nil;v.alpha=0;return end
 v.fixturePanTargetX=x+dx;v.fixturePanTargetY=y+dy;v.fixturePanTargetZ=z+dz
 v.paletteMix=mix;v.fixtureMotionSampled=true
end
-- Display the age, dimmer and motion of a cue at the same certified decoder
-- observation as the rest of the shot. Dispatch and retirement stay in update.
local function presentationTime(frame, authority)
  local current=nowSongTime()
  if frame and authority=="source" and not S.paused and not S.freeze and
      S.track~=nil and frame.track==S.track and frame.serial==S.serial and
      type(frame.time)=="number" and frame.time>=current and frame.time<math.huge then
    return frame.time
  end
  return current
end
function W.visibleEvents(filter,frame,authority)
  local out={};local t=presentationTime(frame,authority);local scale=Governor.scale and Governor.scale()or 1;local mapNow=currentMap()
  -- Pass590: one unfiltered query has one authoritative player/map snapshot;
  -- filtered/callback callers retain their historically fresh reads.
  local share=filter==nil and W._qaLegacyWorldSnapshot590~=true
  -- Pass596: no event-age reuse across filter callbacks, frames, or reentrant
  -- calls. Also avoid aging foreign-map fixtures in the unfiltered path.
  local oneAge=filter==nil and W._qaLegacyHotAge596~=true
  local px,pz,sampled=nil,nil,false
  for _,id in ipairs(S.order)do local e=S.events[id]
    if e then
      local mapBound=e.anchorMode~=W.ANCHOR_CAMERA_SPACE and e.anchorMode~=W.ANCHOR_PLAYER_RELATIVE
      local mapOK=(not mapBound) or tostring(e.originatingMap or"")==tostring(mapNow)
      local age=oneAge and mapOK and liveAge596(e,t) or nil
      if mapOK and ((oneAge and age~=nil) or (not oneAge and isAlive(e,t))) then
        if share and not sampled and e.anchorMode~=W.ANCHOR_CAMERA_SPACE then
          px,pz=currentPlayerLocal();sampled=true
        end
        local lx,ly,lz=W.eventLocalPosition(e,share and mapNow or nil,t,px,pz,share and sampled,oneAge and age or nil)
        if lx~=nil and lz~=nil and allowed(e,scale,lx,lz,px,pz,share and sampled)and(not filter or filter(e))then
          local v=copy(e);v.localX,v.localY,v.localZ=lx,ly,lz
          v.age=oneAge and age or eventAge(e,t)
          v.remainingLifetime=math.max(0,e.duration-v.age)
          v.alpha=oneAge and alphaForAtAge596(e,t,v.age) or alphaFor(e,t)
          applyFixtureMotionToSnapshot964(v)
          v.contributionScore=e.contributionScore;e.currentVisibility=v.alpha>0;out[#out+1]=v
        end
      end
    end
  end;return out
end
-- Pass91: presentation of the *observed rendered world*, not just the live
-- gameplay map. Return immutable map-local fixture positions AND canonical
-- world-space positions for the renderer to consume. This query never creates
-- show events, rewinds the musical clock, rebases an emitter, or treats the
-- camera/player as a source. It also refuses a guessed origin for a map the
-- voxel host has not confirmed as rendered.
-- Pass582: retained PRIVATE scratch tables, never returned to callers. We recycle
-- only internal map-index buckets; every event snapshot in the public return
-- value remains a fresh independent copy. This is NOT a cache of moving visuals.
-- Buckets are cleared after the synchronous query so event IDs/map names cannot
-- retain retired songs or neighboring maps. Reentrant queries take fresh tables.
GC582={busy=false,byMap={},buckets={},keys={},noEvents={},bucketLimit=16,
  queries=0,bucketReuses=0,bucketCreates=0,entriesRecycled=0,reentrantFallbacks=0,lodReuses=0,lodFallbacks=0}
function W.gcRecycleAudit582(reset)
  local out={queries=GC582.queries,bucketReuses=GC582.bucketReuses,
    bucketCreates=GC582.bucketCreates,entriesRecycled=GC582.entriesRecycled,
    reentrantFallbacks=GC582.reentrantFallbacks,lodReuses=GC582.lodReuses,
    lodFallbacks=GC582.lodFallbacks,busy=GC582.busy,retainedBuckets=#GC582.buckets}
  if reset==true then
    GC582.queries=0;GC582.bucketReuses=0;GC582.bucketCreates=0
    GC582.entriesRecycled=0;GC582.reentrantFallbacks=0
    GC582.lodReuses=0;GC582.lodFallbacks=0
  end
  return out
end
function W.visibleRenderedWorldEvents(filter,frame,authority)
  local observed=WorldSpace.renderedMaps and WorldSpace.renderedMaps() or {}
  local out={};local t=presentationTime(frame,authority);local scale=Governor.scale and Governor.scale() or 1
  local oneAge=filter==nil and W._qaLegacyHotAge596~=true
  -- Pass580: the primary unfiltered world draw often observes several connected
  -- maps. Avoid a full registry walk for EACH observed map when show density is
  -- high. Build stable, per-map ID buckets once for this one query, preserving
  -- S.order and re-reading S.events at emission. Filtered QA/caller queries
  -- retain the exact historical path, including callback ordering/side effects.
  -- Single-map/small-show scenes use the old scan (no allocation penalty).
  local byMap=nil;local usingRecycled=false;local usedBuckets=0
  if filter==nil and #observed>=3 and #S.order>=96 then
    usingRecycled=not GC582.busy and W._qaDisableGC582~=true
    if usingRecycled then
      GC582.busy=true
      byMap=GC582.byMap
    else
      byMap={}
      if GC582.busy then GC582.reentrantFallbacks=GC582.reentrantFallbacks+1 end
    end
    for _,eventId in ipairs(S.order)do
      local e=S.events[eventId]
      if e and e.anchorMode~=W.ANCHOR_CAMERA_SPACE and e.anchorMode~=W.ANCHOR_PLAYER_RELATIVE then
        local birth=tostring(e.originatingMap or "")
        local ids=byMap[birth]
        if not ids then
          if usingRecycled then
            usedBuckets=usedBuckets+1
            if usedBuckets<=GC582.bucketLimit then
              ids=GC582.buckets[usedBuckets]
              if ids then GC582.bucketReuses=GC582.bucketReuses+1
              else ids={};GC582.buckets[usedBuckets]=ids;GC582.bucketCreates=GC582.bucketCreates+1 end
            else
              ids={} -- bound the retained pool even in huge streamed worlds
            end
            GC582.keys[usedBuckets]=birth
          else ids={} end
          byMap[birth]=ids
        end
        ids[#ids+1]=eventId
      end
    end
  end
  local noEvents=GC582.noEvents
  for _,entry in ipairs(observed) do
    local id=tostring(entry.id or "")
    local ox,oz
    if WorldSpace.knownOrigin then ox,oz=WorldSpace.knownOrigin(id) end
    if id~="" and type(ox)=="number" and type(oz)=="number" then
      for _,eventId in ipairs(byMap and (byMap[id] or noEvents) or S.order) do
        local e=S.events[eventId]
        -- Author-created PLAYER_RELATIVE events are not world installations.
        -- Pass596: short-circuit foreign-map/anchor checks before age work
        -- only for unfiltered queries; callback callers retain the old path.
        local mapsMatch=oneAge and e and e.anchorMode~=W.ANCHOR_CAMERA_SPACE
          and e.anchorMode~=W.ANCHOR_PLAYER_RELATIVE
          and tostring(e.originatingMap or "")==id
        local age=mapsMatch and liveAge596(e,t) or nil
        if (oneAge and age~=nil) or (not oneAge and e and isAlive(e,t)
            and e.anchorMode~=W.ANCHOR_CAMERA_SPACE
            and e.anchorMode~=W.ANCHOR_PLAYER_RELATIVE
            and tostring(e.originatingMap or "")==id) then
          local lx,ly,lz=W.eventLocalPosition(e,id,t,nil,nil,nil,
            oneAge and age or nil,oneAge and ox or nil,oneAge and oz or nil)
          if lx~=nil and lz~=nil and (not filter or filter(e,id)) then
            local v=copy(e)
            v.localX,v.localY,v.localZ=lx,ly,lz
            v.worldX,v.worldZ=lx+ox,lz+oz
            v.originX,v.originZ=ox,oz
            v.renderedMap=id
            v.age=oneAge and age or eventAge(e,t)
            v.remainingLifetime=math.max(0,e.duration-v.age)
            v.alpha=oneAge and alphaForAtAge596(e,t,v.age) or alphaFor(e,t)
            applyFixtureMotionToSnapshot964(v)
            -- Presentation only; no LOD, fixture, or motor mutation.
            v.lodState=e.lodState or "FULL"
            out[#out+1]=v
          end
        end
      end
    end
  end
  if usingRecycled then
    -- Clear references without discarding reusable backing tables. Only this
    -- query owns them, and no externally returned event can reference them.
    for i=1,usedBuckets do
      local key=GC582.keys[i]
      local ids=byMap[key]
      GC582.entriesRecycled=GC582.entriesRecycled+#ids
      for j=#ids,1,-1 do ids[j]=nil end
      byMap[key]=nil
      GC582.keys[i]=nil
    end
    GC582.queries=GC582.queries+1
    GC582.busy=false
  end
  return out
end
-- RC12 release qualification: a READ-ONLY, explicitly separated event audit.
-- visibleRenderedWorldEvents() is a voxel *observation* query: an ordinary 2D
-- host can legitimately report zero even with registered persistent fixtures.
-- Never use this audit to spawn a fixture, invent a world origin, or claim pixels.
function W.fixtureAudit(limit)
  limit=math.max(0,math.min(64,math.floor(tonumber(limit)or 24)))
  local t=nowSongTime()
  local map=stableGameplayMap()
  local observed=WorldSpace.renderedMaps and WorldSpace.renderedMaps()or{}
  local verified={};local observedIds={};local verifiedCount=0
  for _,entry in ipairs(observed)do
    local id=tostring(entry.id or"")
    if id~="" then
      observedIds[#observedIds+1]=id
      local ox,oz=nil,nil
      if WorldSpace.knownOrigin then ox,oz=WorldSpace.knownOrigin(id)end
      if type(ox)=="number" and type(oz)=="number" then
        if not verified[id] then verifiedCount=verifiedCount+1 end
        verified[id]={ox,oz}
      end
    end
  end
  local result={songId=S.songId,songSerial=S.serial,songTime=t,map=map,
    mapTransitions=S.mapTransitions,registeredCount=0,liveCount=0,
    mapOwnedLiveCount=0,currentMapOwnedCount=0,playerRelativeCount=0,
    cameraSpaceCount=0,observedMapCount=#observedIds,
    verifiedObservedMapCount=verifiedCount,observedMapIds=observedIds,
    observedMapOwnedCount=0,unknownOriginCount=0,events={}}
  for _,id in ipairs(S.order)do
    local e=S.events[id]
    if e then
      result.registeredCount=result.registeredCount+1
      if isAlive(e,t)then
        result.liveCount=result.liveCount+1
        local mode=e.anchorMode
        if mode==W.ANCHOR_PLAYER_RELATIVE then
          result.playerRelativeCount=result.playerRelativeCount+1
        elseif mode==W.ANCHOR_CAMERA_SPACE then
          result.cameraSpaceCount=result.cameraSpaceCount+1
        else
          result.mapOwnedLiveCount=result.mapOwnedLiveCount+1
          local birth=tostring(e.originatingMap or"")
          if birth==map then result.currentMapOwnedCount=result.currentMapOwnedCount+1 end
          if verified[birth] then result.observedMapOwnedCount=result.observedMapOwnedCount+1 end
          local ox,oz=nil,nil
          if WorldSpace.knownOrigin then ox,oz=WorldSpace.knownOrigin(birth)end
          local trustworthy=type(ox)=="number" and type(oz)=="number"
          if not trustworthy then result.unknownOriginCount=result.unknownOriginCount+1 end
        end
        if #result.events<limit then
          local birth=tostring(e.originatingMap or"")
          local ox,oz=nil,nil
          if WorldSpace.knownOrigin then ox,oz=WorldSpace.knownOrigin(birth)end
          local trusted=type(ox)=="number" and type(oz)=="number"
          local row={id=e.id,map=birth,anchorMode=mode,eventType=e.eventType,
            fixtureRole=e.fixtureRole,worldOriginVerified=trusted,
            observedMap=verified[birth]~=nil,age=eventAge(e,t),
            remainingLifetime=math.max(0,(tonumber(e.duration)or 0)-eventAge(e,t))}
          -- An event can have a WORLD_FIXED birth/map anchor AND a moving
          -- beam/head programmed in world coordinates. Do not mistake a
          -- deliberately moving light for a teleported/stationary structure:
          -- expose both its immutable birth anchor and instantaneous position.
          -- Neither value is manufactured when the birth map's origin is unknown.
          if trusted and mode~=W.ANCHOR_PLAYER_RELATIVE and mode~=W.ANCHOR_CAMERA_SPACE then
            if e.worldSpaceAnchored then
              row.birthWorldX,row.birthWorldZ=e.worldX,e.worldZ
            elseif type(e.anchorLocalX)=="number" and type(e.anchorLocalZ)=="number" then
              row.birthWorldX,row.birthWorldZ=e.anchorLocalX+ox,e.anchorLocalZ+oz
            end
            local lx,_,lz=W.eventLocalPosition(e,birth,t)
            if lx~=nil and lz~=nil then row.worldX=lx+ox;row.worldZ=lz+oz end
            local vx,vz=tonumber(e.velocityX)or 0,tonumber(e.velocityZ)or 0
            row.velocityX,row.velocityZ=vx,vz
            row.isMovingFixture=math.abs(vx)>0.000001 or math.abs(vz)>0.000001
          end
          result.events[#result.events+1]=row
        end
      end
    end
  end
  result.renderQueryCount=#W.visibleRenderedWorldEvents()
  if not S.track then result.zeroReason="no_active_song"
  elseif result.liveCount==0 then result.zeroReason="no_live_registered_events"
  elseif result.observedMapCount==0 then result.zeroReason="no_voxel_rendered_map_observation"
  elseif result.verifiedObservedMapCount==0 then result.zeroReason="no_verified_rendered_map_origin"
  elseif result.mapOwnedLiveCount==0 then result.zeroReason="only_player_or_camera_relative_events"
  elseif result.observedMapOwnedCount==0 then result.zeroReason="no_live_fixture_owned_by_observed_map"
  elseif result.renderQueryCount==0 then result.zeroReason="observed_fixture_not_eligible_for_render_query"
  else result.zeroReason=nil end
  return result
end

local function cleanup()
  -- Pass587: the old path allocated an entirely new S.order array EVERY
  -- simulation tick (including empty shows), copied surviving event IDs, and
  -- discarded the previous backing array for GC. Compact this private, dense
  -- registry in-place, in the same order, with the exact same expiry tests.
  -- Event snapshots still return independent copies; no laser/motor stepping,
  -- event life, song-clock or map ownership rule changes here.
  local t=nowSongTime();local wc=tonumber(S.worldClock)or 0
  local order=S.order;local count=#order;local write=1
  for read=1,count do
    local id=order[read];local e=S.events[id]
    if e then
      local handoffSongExpired=e.crossSongRetireSongAt and tonumber(e.crossSongRetireSerial)==tonumber(S.serial) and t>=tonumber(e.crossSongRetireSongAt)
      local handoffWorldExpired=e.crossSongRetireAt and wc>=tonumber(e.crossSongRetireAt)
      if handoffSongExpired or handoffWorldExpired or not isAlive(e,t)then
        retire(e,(handoffSongExpired or handoffWorldExpired)and"cross_song_handoff_settled"or"expired")
      else
        if write~=read then order[write]=id end
        write=write+1
      end
    end
  end
  for i=write,count do order[i]=nil end
end
local function sectionInfo(t)
  local base=Analyzer.at(S.analysis,t)or{section="unknown",confidence=0}
  if S.forcedSection and t<(S.forcedUntil or 0)then base.section=S.forcedSection;base.confidence=1;base.forced=true end
  return base
end
-- Pass501 (PRIVATE reconstruction): an analyzer's one-beat prediction is not
-- authority for a FULL-STAGE blackout. Demand a credible REAL drop at a
-- verified upcoming structural section boundary, never a transient inside a
-- continuing drop. Do not affect editor-authored/manual blackout events or
-- the separate explicit section-boundary `pre_drop` cue.
local function automaticOneBeatBlackoutEligible(sig)
  if type(sig)~="table" then return false end
  local when,target=tonumber(sig.time),tonumber(sig.targetDropTime)
  if not when or not target or target<=when then return false end
  if tostring(sig.targetKind or ""):lower()~="real"
      or sig.isFake==true or sig.classificationConflict==true then return false end
  local real=tonumber(sig.realDropConfidence)or 0
  local fake=tonumber(sig.fakeDropConfidence)or 0
  if real<.72 or fake>.55 or real-fake<.16 then return false end
  local beat=math.max(.1,tonumber(S.analysis and S.analysis.beatSeconds)or .5)
  if target-when>math.max(.55,beat*1.5) then return false end
  local active=sectionInfo(when+.00001)
  local current=tostring(active and active.section or ""):lower()
  if current=="drop" or current=="climax" or current=="fake_drop" or current=="fake" then return false end
  local tolerance=math.max(.20,beat*.52)
  for _,section in ipairs(S.analysis and S.analysis.sections or {}) do
    local kind=tostring(section.kind or ""):lower()
    local starts=tonumber(section.start)
    if starts and starts>when and (kind=="drop" or kind=="climax")
        and math.abs(starts-target)<=tolerance then return true end
  end
  return false
end
W._pass501AutomaticOneBeatBlackoutEligibleForTest=automaticOneBeatBlackoutEligible
local function eventForMusicalSignal(sig,t)
  local ax,az=currentPlayerLocal();if not ax then return nil,false end
  local lx,lz=ax-8,az-8;local director=tostring(Settings.get("raveDirector")or"headliner")
  -- Reject a speculative full-rig blackout before spending a spectacle lease.
  -- Other authored pre-drop cues and deliberate blackouts are unaffected.
  if sig.kind=="anticipation_1beat" and not automaticOneBeatBlackoutEligible(sig) then
    return nil,false
  end
  local kind=tostring(sig.kind or"");local major=sig.major==true;local spectacle=major and"PEAK"or"SUPPORTING";local role="beam";local family="musical_accent";local duration=.7;local bar=(S.analysis and S.analysis.barSeconds)or 2;local beat=(S.analysis and S.analysis.beatSeconds)or .5
  if kind=="drop" then role="laser_projector";family="drop_fan";duration=math.max(3.2,bar*2);spectacle="PEAK"
  elseif kind=="section:drop"or kind=="section:climax"then role="laser_projector";family="drop_fan";duration=math.max(2.5,bar*1.5);spectacle="PEAK"
  elseif kind=="fake_drop"then role="moving_spot";family="fake_drop_suspense";duration=math.max(1.4,bar*.9);spectacle="PRIMARY"
  elseif kind=="anticipation_8bar"then role="moving_spot";family=kind;duration=math.max(2,bar*4);spectacle="AMBIENT"
  elseif kind=="anticipation_4bar"then role="beam";family=kind;duration=math.max(1.5,bar*2);spectacle="SUPPORTING"
  elseif kind=="anticipation_2bar"then role="moving_spot";family=kind;duration=math.max(1.1,bar);spectacle="SUPPORTING"
  elseif kind=="anticipation_1bar"then role="wash";family=kind;duration=math.max(.7,bar-beat*.3);spectacle="PRIMARY"
  elseif kind=="anticipation_1beat"or kind=="pre_drop"then role="wash";family="pre_drop_blackout";duration=math.max(.35,beat*.92);spectacle="PRIMARY"
  elseif kind=="impact"then role="blinder";family="impact_hit";duration=.45;spectacle="PRIMARY"
  elseif kind=="riser"then role="moving_spot";family="build_sweep";duration=2.2;spectacle="SUPPORTING"
  elseif kind=="fill"then role="accent";family="fill_accent";duration=.65;spectacle="SUPPORTING"
  elseif kind=="silence"then role="wash";family="negative_space";duration=2.5;spectacle="AMBIENT" end
  -- A section label alone may still be heuristic. If the new sustained-drop
  -- classifier says this is a fake, never spend PEAK budget on it.
  if sig.classificationConflict==true and (kind=="section:drop" or kind=="section:climax") and sig.sectionSource~="authored" then
    -- A heuristic section contradicted by its nearest transient should neither
    -- withhold the full stage as a fake drop nor invent an unsupported PEAK.
    role="accent";family="musical_accent";spectacle="SUPPORTING";duration=.8
  elseif sig.isFake==true or (tonumber(sig.fakeDropConfidence)or 0)>(tonumber(sig.realDropConfidence)or 0)+.04 then
    if family=="drop_fan"then family="fake_drop_suspense";role="moving_spot";spectacle="PRIMARY";duration=math.max(1.2,bar*.75)end
  end
  local st=tonumber(sig.time)or t
  -- A deliberately withheld impact must release its fixture bank at the
  -- real musical section boundary, not bleed suspense into the payoff.
  if family=="fake_drop_suspense" and type(S.analysis)=="table" then
    for _,sec in ipairs(S.analysis.sections or {})do
      local boundary=tonumber(sec.start)
      local name=tostring(sec.kind or ""):lower()
      if boundary and boundary>st and (name=="drop" or name=="climax") then
        duration=math.min(duration,math.max(.05,boundary-st-.025))
        break
      end
    end
  end
  if not reserveSpectacle(spectacle,st,false)then return nil,false end
  local key=table.concat({S.songId,S.serial,S.cycle,kind,string.format("%.2f",st)},":")
  return W.createEvent{eventKey=key,eventType=family,fixtureRole=role,effectFamily=family,localX=lx,localZ=lz,originatingMap=currentMap(),songTimestamp=st,duration=duration,fadeIn=.05,fadeOut=math.min(.8,duration*.3),intensity=sig.strength or .7,musicalTrigger=kind,owningDirector=director,spectacle=spectacle,renderPriority=major and .9 or .58,performancePriority=major and .92 or .62,lightRadius=(spectacle=="PEAK"and 64 or spectacle=="PRIMARY"and 42 or 28),lightHeight=(spectacle=="PEAK"and 24 or 16),reflectionStrength=major and .72 or .42,reasonFired=sig.reason or kind,realDropConfidence=sig.realDropConfidence,fakeDropConfidence=sig.fakeDropConfidence,targetDropTime=sig.targetDropTime,targetKind=sig.targetKind}
end
W._pass122SignalFixtureForTest=eventForMusicalSignal
local function profileHeadlineAt(t)
  local p=S.profile or{};local tol=math.max(.35,(S.analysis and S.analysis.beatSeconds or .5)*1.25)
  for _,ht in ipairs(p.headlineTimes or{})do if math.abs((tonumber(ht)or-999)-t)<=tol then return true end end
  return false
end
local function headlineEligible(t,info,sig)
  if t<(S.headlineReadyAt or 0)then return false end;if not info or not sig then return false end
  if sig.kind=="fake_drop"or sig.isFake==true or sig.classificationConflict==true then return false end
  local fake=tonumber(sig.fakeDropConfidence)or 0;local real=tonumber(sig.realDropConfidence)or tonumber(sig.strength)or 0;if fake>real+.03 then return false end
  local sec=tostring(info.section or"");if sec~="drop"and sec~="climax"then return false end
  -- Drop labels from authored/heuristic sections need corroboration from the
  -- sustained-drop detector before they can consume the rare headline budget.
  if (sig.kind=="section:drop"or sig.kind=="section:climax")and sig.realDropConfidence~=nil and real<.54 then return false end
  if sig.biggestDrop==true or tonumber(sig.dropRank)==1 then return true end
  if profileHeadlineAt(tonumber(sig.time)or t)and real>=.56 then return true end
  return sig.major==true and real>=.90
end
W._pass122HeadlineEligibleForTest=headlineEligible
local function createHeadline(t,reason,forced)
  -- A missing gameplay avatar is an incomplete staging frame, not a headline.
  -- Never spend the rare reveal budget until a trustworthy map-local anchor
  -- exists.  Duplicate rebuilds must also be budget-neutral.
  local ax,az=currentPlayerLocal();if not ax then return nil,false end
  local lx,lz=ax-8,az-8;local key=table.concat({S.songId,S.serial,S.cycle,"headline",math.floor(t*2)},":")
  local existing=S.byKey[key] and S.events[S.byKey[key]]
  if isAlive(existing)then return existing,false end
  if not reserveSpectacle("HEADLINE",t,forced==true)then return nil,false end
  local e,created=W.createEvent{eventKey=key,eventType="headline",fixtureRole="laser_projector",effectFamily="headline_architecture",localX=lx,localZ=lz,songTimestamp=t,duration=7,fadeIn=.08,fadeOut=1.2,intensity=1.0,musicalTrigger=reason or"major drop",spectacle="HEADLINE",renderPriority=1,performancePriority=1,movementProgram="world_tour_headline",lightRadius=92,lightHeight=34,reflectionStrength=.92,cloudLightStrength=1,reasonFired=forced and"QA forced headline"or(reason or"headline budget")}
  if created then local p=S.profile or{};local cd=math.max(16,(tonumber(p.headlineCooldownBars)or 12)*(S.analysis and S.analysis.barSeconds or 2));S.headlineReadyAt=t+cd end
  return e,created
end
local function signatureRole(family)
  if family=="rave_portal"then return"laser_projector"elseif family=="volumetric_light_curtain"then return"wash"elseif family=="kinetic_grid"then return"moving_spot"elseif family=="sky_choreography"then return"searchlight"end;return"laser_projector"
end
local function processSignatureMoments(a,b)
  local profile=S.profile or{};local moments=profile.signatureMoments or{};if #moments<1 then return end
  local ax,az=currentPlayerLocal();if not ax then return end
  local lx,lz=ax-8,az-8
  for _,m in ipairs(moments)do local mt=tonumber(m.time)or-1;if mt>a and mt<=b then
    local level=tostring(m.spectacle or"PEAK"):upper();if level=="HEADLINE"and mt<(S.headlineReadyAt or 0)then level="PEAK"end
    local family=tostring(m.family or"rave_portal");local key=table.concat({S.songId,S.serial,S.cycle,"signature",tostring(m.id or family),string.format("%.2f",mt)},":")
    if not (S._departedCueKeys and S._departedCueKeys[key]) and reserveSpectacle(level,mt,false) then
      local e,created=W.createEvent{eventKey=key,eventType="signature_moment",fixtureRole=signatureRole(family),effectFamily=family,localX=lx,localZ=lz,songTimestamp=mt,duration=tonumber(m.duration)or 8,fadeIn=.10,fadeOut=1.1,intensity=tonumber(m.strength)or.82,musicalTrigger="signature moment",sourceCue=m.id,spectacle=level,renderPriority=level=="HEADLINE"and 1 or .94,performancePriority=.96,reasonFired=tostring(m.reason or"persistent song signature moment"),signatureMomentId=m.id}
      if created and level=="HEADLINE"then S.headlineReadyAt=mt+math.max(16,((S.profile and S.profile.headlineCooldownBars)or 10)*((S.analysis and S.analysis.barSeconds)or 2))end
    end
  end end
end
local function processManualCues(from,t)
  if not(S.track and S.track.myBeat and MyBeats and MyBeats.lightCuesAt)then return end
  local range=from~=nil and type(MyBeats.lightCuesBetween)=="function"
  local ok,cues
  if range then ok,cues=pcall(MyBeats.lightCuesBetween,S.track,from,t)
  else ok,cues=pcall(MyBeats.lightCuesAt,S.track,t,true)end
  if not(ok and type(cues)=="table")then return end
  -- Genuine map streaming can briefly remove the gameplay avatar while the
  -- SONG clock continues. Capture only *sustained* author cues that are still
  -- relevant; no camera anchor, no unlimited backlog, no postponed strobe.
  local pending=S.pendingManualCues or{};S.pendingManualCues=pending
  for i=#pending,1,-1 do
    local e=pending[i]
    if e.serial~=S.serial or e.cycle~=S.cycle or t-e.start>.65 or t<e.start then table.remove(pending,i)end
  end
  if #cues==0 and #pending==0 then return end -- quiet frame, zero allocations
  local ax,az=currentPlayerLocal()
  if not ax then
    local map=currentMap()
    for _,cue in ipairs(cues)do
      if cue.muted or cue.orphanedFixtureId then goto next_pending_qa_cue end
      local typ=tostring(cue.type or""):lower()
      local start=tonumber(cue.startTime)or t
      local dur=tonumber(cue.durationSeconds or cue.duration)or .5
      local mode=tostring(cue.anchorMode or W.ANCHOR_WORLD_FIXED)
      if cue.catchUp~=true and typ:find("strobe",1,true)==nil and typ:find("flash",1,true)==nil
          and dur>.08 and t>=start and t-start<math.min(.65,dur)
          and (mode==W.ANCHOR_PLAYER_RELATIVE or (map~="unknown" and map~="")) then
        local cid=tostring(cue.id or cue.cueId or(typ..":"..tostring(cue.bar or start)))
        local seen=false
        for _,e in ipairs(pending)do if e.identity==cid and e.start==start then seen=true;break end end
        if not seen and #pending<24 then
          local saved=copy(cue);saved.startTime=start
          pending[#pending+1]={identity=cid,cue=saved,start=start,map=map,serial=S.serial,cycle=S.cycle}
        end
      end
      ::next_pending_qa_cue::
    end
    return
  end
  local staged={}
  local map=currentMap()
  for _,e in ipairs(pending)do
    local dur=tonumber(e.cue.durationSeconds or e.cue.duration)or .5
    local age=t-e.start
    local mode=tostring(e.cue.anchorMode or W.ANCHOR_WORLD_FIXED)
    if age>=0 and age<math.min(.65,dur)
        and (mode==W.ANCHOR_PLAYER_RELATIVE or e.map==map) then staged[#staged+1]=e.cue end
  end
  S.pendingManualCues={}
  for _,cue in ipairs(cues)do staged[#staged+1]=cue end
  local lx,lz=ax-8,az-8
  for _,cue in ipairs(staged)do
    if cue.muted or cue.orphanedFixtureId then goto next_authored_fixture end
    local cid=tostring(cue.id or cue.cueId or(cue.type..":"..tostring(cue.bar or cue.startTime or"?")));local key=table.concat({S.songId,S.serial,S.cycle,"manual",cid},":");local typ=tostring(cue.type or"accent"):lower();local role=tostring(cue.fixtureRole or cue.role or"accent");if typ:find("laser",1,true)then role="laser_projector"elseif typ:find("wash",1,true)or typ=="color"or typ=="palette"then role="wash"elseif typ:find("search",1,true)then role="searchlight"elseif typ:find("fog",1,true)then role="accent"elseif typ:find("strobe",1,true)then role="strobe"elseif typ:find("blackout",1,true)then role="wash"end
    local dur=tonumber(cue.durationSeconds or cue.duration)or .5
    -- A skipped sub-frame hit gets ONE <=80 ms late witness, with the original
    -- cue identity and physical coordinates. No backdating into expiry and no
    -- revival on a seek, a stalled renderer, or a mere map boundary.
    local late=cue.catchUp==true
    local shownAt=late and t or (tonumber(cue.startTime)or t)
    local shownFor=late and math.min(.08,math.max(.04,(t-(from or t))*.5))or math.max(.02,dur)
    -- Pass956 fixture patch: map-local authored positions feed the *real* world
    -- event origin; unpatched cues retain the historical song-owned spawn.
    -- Aim cone and floor witness are authoring metadata only until 3D shader
    -- targeting and actual geometry raycasts are independently native-tested.
    local fixture=type(cue.fixture)=="table"and cue.fixture or nil
    local patched=cue.fixtureId~=nil
    if patched and (not fixture or fixture.id~=cue.fixtureId)then goto next_authored_fixture end
    local placed=fixture and fixture.enabled==true and fixture.anchorMode==W.ANCHOR_WORLD_FIXED
    local boundMap=placed and tostring(fixture.mapId or"AUTO")or nil
    if boundMap=="AUTO"then boundMap=currentMap()end
    if placed and boundMap~=currentMap()then placed=false end
    if fixture and not placed then goto next_authored_fixture end
    if patched and not placed then goto next_authored_fixture end
    if placed then
      -- Imported or old sidecars must not defeat the validated model by NaN,
      -- wrong map, non-finite target or missing physical field.
      local fields={'x','y','z','targetX','targetY','targetZ','beamAngle','range'}
      for _,field in ipairs(fields)do
        local v=tonumber(fixture[field]);if not v or v~=v or v==math.huge or v==-math.huge then goto next_authored_fixture end
      end
      if tonumber(fixture.range)<1 or tonumber(fixture.range)>512 or tonumber(fixture.beamAngle)<1 or tonumber(fixture.beamAngle)>80 then goto next_authored_fixture end
    end
    local ex=placed and tonumber(fixture.x)or lx
    local ez=placed and tonumber(fixture.z)or lz
    local ey=placed and tonumber(fixture.y)or nil
    W.createEvent{eventKey=key,eventType="authored_cue",fixtureRole=role,effectFamily=typ,localX=ex,localZ=ez,worldY=ey,originatingMap=placed and boundMap or currentMap(),fixtureId=placed and fixture.id or nil,fixturePanTargetX=placed and fixture.targetX or nil,fixturePanTargetY=placed and fixture.targetY or nil,fixturePanTargetZ=placed and fixture.targetZ or nil,fixtureBeamAngle=placed and fixture.beamAngle or nil,fixtureRange=placed and fixture.range or nil,fixtureOpticalRole=placed and fixture.role or nil,songTimestamp=shownAt,duration=shownFor,curveSourceSeconds=(not late) and cue.curveSourceSeconds or nil,fadeIn=late and 0 or cue.fadeIn,fadeOut=late and .03 or cue.fadeOut,intensity=cue.amount or .8,intensityKeys=cue.intensityKeys,fixtureMotionKeys=placed and cue.fixtureMotionKeys or nil,musicalTrigger="Music Maker cue",sourceCue=cid,movementProgram=cue.movementPattern,beatStart=cue.startBeat,movementSpeed=cue.movementSpeed,spread=cue.spread,beatSync=cue.beatSync,frequency=cue.frequency,layer=cue.layer,paletteA=cue.colorA,paletteB=cue.colorB,anchorMode=cue.anchorMode,spectacle=typ=="headline"and"HEADLINE"or typ=="blackout"and"PRIMARY"or"SUPPORTING",renderPriority=.78,performancePriority=.78,reasonFired="authored Lightshow Editor cue"}
    ::next_authored_fixture::
  end
end
local function showAnchor()
  local x,z=currentPlayerLocal()
  if not x then return nil,nil end
  return x-8,z-8
end
local function plannedCueEvent(cue,director,opts)
  if type(cue)~="table"then return nil,false end;opts=opts or{};local st=tonumber(opts.songTimestamp);if st==nil then st=tonumber(cue.time)or nowSongTime()end
  local level=tostring(cue.spectacle or"SUPPORTING"):upper();local cueKind=tostring(cue.kind or"");local forced=cueKind:find("^finale_")~=nil or opts.forced==true
  local lx,lz=showAnchor();if lx==nil then return nil,false end
  local pal=W.currentPalette();local kind=tostring(cue.kind or cue.family or"planned_cue")
  local key=table.concat({tostring(opts.sourceSong or S.songId),tostring(opts.sourceSerial or S.serial),"plan",kind,string.format("%.2f",st),tostring(cue.style or"")},":")
  -- Crossfade/venue/renderer updates can submit the same plan multiple times.
  -- A staged event is idempotent: looking it up must not spend another cue
  -- slot or refresh spacing in the scarce spectacle budget.
  local existing=S.byKey[key] and S.events[S.byKey[key]]
  if isAlive(existing)then return existing,false end
  if not reserveSpectacle(level,st,forced)then return nil,false end
  local family=tostring(cue.family or kind);local pri=clamp(cue.performancePriority or(level=="HEADLINE"and 1 or .9),0,1);local intensity=clamp(cue.intensity or .8,0,2)
  local radius=(level=="HEADLINE"and 92)or(level=="PEAK"and 72)or(level=="PRIMARY"and 54)or 38
  return W.createEvent{eventKey=key,sourceSong=opts.sourceSong or S.songId,sourceSerial=opts.sourceSerial,eventType="planned_choreography",fixtureRole=cue.role or"wash",effectFamily=family,localX=lx,localZ=lz,originatingMap=currentMap(),songTimestamp=st,worldTimestamp=(tonumber(S.worldClock)or 0)+(tonumber(opts.worldDelay)or 0),duration=math.max(.08,tonumber(cue.duration)or 1),fadeIn=family:find("blackout",1,true)and .02 or .08,fadeOut=math.min(1.2,math.max(.12,(tonumber(cue.duration)or 1)*.32)),intensity=intensity,musicalTrigger=kind,sourceCue=kind,owningDirector=director,movementProgram=cue.program or cue.style or"hold",spectacle=level,renderPriority=level=="HEADLINE"and 1 or .92,performancePriority=pri,persistenceBehavior=cue.persistenceBehavior or opts.persistenceBehavior or"song_event",crossSongLifecycle=opts.crossSongLifecycle or cue.crossSongLifecycle,transitionStyle=cue.style,paletteA=pal.a,paletteB=pal.b,paletteMix=pal.mix,lightRadius=radius,lightHeight=(level=="HEADLINE"and 34 or 22),lightReceiverBudget=(level=="HEADLINE"and 32 or 18),reflectionStrength=(level=="HEADLINE"and .92 or .68),cloudLightStrength=(level=="HEADLINE"and 1 or .72),reasonFired="planned "..kind}
end
local function sectionFogVolume(info,director)
  -- Pass870: the user-selected blanket is the ONLY automatic volumetric fog
  -- family in this mode. A separate sectionFogVolume at showAnchor() would
  -- respawn near the moving player each chapter and ignore Fog Height.
  -- User-authored fog cues are unaffected; this gates only automatic events.
  local fogShape=tostring(Settings.get("raveFogShape") or "volumes")
  local heightChoice=tonumber(Settings.get("raveFogHeight")) or 100
  if fogShape=="blanket" or heightChoice<=25 then return nil end
  info=info or{};local section=tostring(info.section or"unknown"):lower();if section=="unknown"then return nil end
  local lx,lz=showAnchor();if lx==nil then return nil end
  local bar=(S.analysis and S.analysis.barSeconds)or 2;local remain=math.max(bar*2,(tonumber(info.sectionFinish)or(nowSongTime()+bar*5))-nowSongTime());local duration=math.min(24,math.max(4,remain))
  local venue=S.venue and tostring(S.venue.kind or"")or"";local shape,w,d,h="patch",68,64,20
  if venue:find("indoor",1,true)or venue=="cave"or venue=="bridge"then shape,w,d,h="corridor",52,92,17
  elseif venue=="open_route"or venue=="open_field"or venue=="stadium"then shape,w,d,h="rolling_bank",112,104,25
  elseif venue=="forest"then shape,w,d,h="patches",76,74,27
  elseif venue=="shoreline"or venue=="water"then shape,w,d,h="rolling_bank",104,128,21 end
  local behavior=S.profile and S.profile.fogBehavior or{};local density=clamp((tonumber(behavior.rolling)or .62)*((section=="breakdown"and 1.18)or(section=="build"and .94)or(section=="drop"and .82)or .72),.16,1.4)
  local seed=(tonumber(S.serial)or 0)*.731+#section*.417;local vx,vz=math.cos(seed)*2.1,math.sin(seed)*2.1;local key=table.concat({S.songId,S.serial,S.cycle,"fog_volume",section,tostring(info.sectionStart or math.floor(nowSongTime()))},":")
  return W.createEvent{eventKey=key,eventType="fog_volume",fixtureRole="atmosphere",effectFamily="fog_volume",localX=lx,localZ=lz,worldY=2.2,originatingMap=currentMap(),songTimestamp=nowSongTime(),duration=duration,fadeIn=math.min(1.6,duration*.18),fadeOut=math.min(2.4,duration*.25),intensity=density,musicalTrigger="section:"..section,owningDirector=director,spectacle="AMBIENT",renderPriority=.52,performancePriority=.58,persistenceBehavior="song_event",volumeShape=shape,volumeWidth=w,volumeDepth=d,volumeHeight=h,volumeDensity=density,volumeFalloff="soft_ellipsoid",velocityX=vx,velocityZ=vz,lightRadius=w*.55,lightHeight=h,reasonFired="spatial fog for "..section.." / "..venue}
end
local function updateHistoryForCurrent()
  if not S.track then return nil end
  return History.touch(S.track,S.profile,W.effectiveDirector(Settings.get("raveDirector")),{venue=S.venue and S.venue.kind})
end
local function songChanged(track,t,serial,desc)
  local priorTrack,priorProfile,priorSong,priorSerial=S.track,S.profile,S.songId,S.serial
  if priorTrack then local gp=(GrandPlanner and GrandPlanner.describe and GrandPlanner.describe())or nil;History.annotate(priorTrack,{lastVenue=S.venue and S.venue.kind,lastDirector=W.effectiveDirector(Settings.get("raveDirector")),finaleStyle=priorProfile and priorProfile.finalePlan and priorProfile.finalePlan.style,lastGrandPlan=gp and gp.last or nil})end
  -- A DJ mixer crossover is a new song-clock owner, NOT a new crossfade.
  -- Keep the already consumed transition milestones so an incoming Director
  -- cannot replay release/blackout/equalizer cues that sounded seconds ago.
  local crossover=RaveMusic.transitionState and RaveMusic.transitionState() or nil
  local keepMix=crossover and crossover.active==true and crossover.incoming==track
      and crossover.visualOwner=="incoming"
  local priorMix=keepMix and (tonumber(S.transitionMix) or 0) or 0
  retireIncompatible("song_change");S._departedCueKeys={};S._autoEffectSeen={};S.track=track;S.serial=serial or 0;S.songId=songKey(track);prepareCrossSongHandoff(priorSerial,S.serial,S.songId,track,t);S.lastSongTime=t or 0;S.cycle=0;S.epoch=S.epoch+1;S.analysis=Analyzer.get(track,false);S.analysis,S.annotationStorage=restoreUserSongEdits(S.analysis);S.profile=Profiles.get(track,false,nil,S.analysis);S.headlineReadyAt=(t or 0)+math.max(8,(S.analysis and S.analysis.barSeconds or 2)*4);S.forcedSection=nil;S.forcedUntil=0;S.lastSpectacleAt={};S.spectacleRejected={};S._processedTime=nil;S.lastSection=nil;S.transitionMix=math.max(0,math.min(1,priorMix));S.incomingProfile=nil;S.lastMap=(S.lastMap and S.lastMap~=currentMap()) and S.lastMap or currentMap();S.transitionGraceUntil=(tonumber(S.worldClock)or 0)+.9;S.mapTransitionGraceUntil=-999;S.lastMapTransitionFrom=nil;S.lastMapTransitionTo=S.lastMap;S.venue=nil;S.pendingVenue=nil;S.pendingVenueMap=nil
  S.pendingManualCues={} -- no authored cue can arrive from the previous song
  -- Retain existing map-local lighting hardware while changing the record.
  -- A new song may change programs immediately; it does not need a new truss.
  S._rigCarryUntil=(tonumber(S.worldClock)or 0)+8
  updateHistoryForCurrent()
  if GrandPlanner and type(GrandPlanner.seedHistory)=="function" then pcall(GrandPlanner.seedHistory,History.list("recent")) end
  local action=desc and tostring(desc.transportAction or"")or"";local actionSerial=desc and tonumber(desc.transportActionSerial)or-1;S.lastTransportAction=action;S.lastTransportSerial=actionSerial
  if actionSerial==S.serial and(action=="manual_skip"or action=="manual_previous"or action=="manual_select"or action=="history_replay")then
    local director=W.effectiveDirector(Settings.get("raveDirector"))
    for _,cue in ipairs(FinaleTransition.manualHandoff(director))do
      local delay=tonumber(cue.time)or 0
      local e,created=plannedCueEvent(cue,director,{songTimestamp=t or 0,worldDelay=delay,persistenceBehavior="cross_song",crossSongLifecycle="transition_bridge",sourceSong=priorSong or S.songId,sourceSerial=priorSerial,forced=true})
      if e and created and (e.effectFamily=='manual_skip_blackout' or e.effectFamily=='manual_skip_arrival') then
        e.manualBridgeSerial504=S.serial;e.manualBridgeCycle504=S.cycle;e.manualBridgeStart504=(t or 0)+delay
      end
    end
  end
end
function W.update(dt)
 if RaveMusic.isMenuPause529 and RaveMusic.isMenuPause529() and RaveMusic._src then
  S.paused=true;S.manualBridgeSourceSerial504=nil;return
 end
  local sourceSync=RaveMusic.showVisualSync or RaveMusic.showSync;local track,t,serial,authority504=sourceSync();t=tonumber(t)or 0;serial=tonumber(serial)or 0;S.manualBridgeSourceSerial504=authority504=='source' and serial or nil;local desc=RaveMusic.describe and RaveMusic.describe()or nil;S.paused=desc and desc.paused==true or false
  -- Pass1126: never scan unrelated soundtrack profiles during audible playback.
  -- Active-track get() still runs synchronously in songChanged, preserving
  -- authored scores and revision validation. Explicit rebuild APIs are unchanged.
  if track and not S.paused then S.builtinRebuildTimer=0
  elseif not S.builtinRebuildDone576 then
    if not S.builtinRebuildStarted and Profiles.beginBuiltinRebuild then
    Profiles.beginBuiltinRebuild(RaveMusic.ALL_TRACKS or {});S.builtinRebuildStarted=true
  end
  S.builtinRebuildTimer=(S.builtinRebuildTimer or 0)+math.max(0,tonumber(dt)or 0)
  if S.builtinRebuildTimer>=.50 and Profiles.rebuildBuiltinStep then
    S.builtinRebuildTimer=0
    local built,_,_,rebuiltTrack=Profiles.rebuildBuiltinStep(1)
    -- If the song currently playing has just been rebuilt, adopt its upgraded
    -- choreography immediately. Waiting for the next song/next app launch makes
    -- the Director sound unchanged even after a successful library rebuild.
    local status=Profiles.rebuildStatus and Profiles.rebuildStatus()
    if status and status.builtinPending==0 then S.builtinRebuildDone576=true end
    if built>0 and rebuiltTrack and S.track and S.songId==songKey(rebuiltTrack)
        and not (S.profile and S.profile.mode=="custom") then
      S.analysis=Analyzer.get(S.track,false)or S.analysis;S.analysis,S.annotationStorage=restoreUserSongEdits(S.analysis)
      S.profile=Profiles.get(S.track,false,nil,S.analysis)or S.profile
    end
  end
  end
  -- Pass636: reuse the authoritative transport descriptor already sampled on
  -- this update; avoid a second decoded-duration query in the render path.
  -- A new serial (seek/restart/cross-song) invalidates the previous duration.
  local dur=desc and tonumber(desc.duration) or nil
  if dur and dur==dur and dur>0 and dur<21600 and tonumber(desc.serial)==serial then
    S.activeSongDuration636=dur;S.activeDurationSerial636=serial
  else S.activeSongDuration636=nil;S.activeDurationSerial636=nil end
  if not S.paused and not S.freeze then S.worldClock=(tonumber(S.worldClock)or 0)+math.max(0,math.min(.25,tonumber(dt)or 0))end
  -- Structure performance/actuators follow elapsed AUDIO time, even when the
  -- frame-clamped world/event clock lags at low FPS. This clock is continuous
  -- through map seams and natural DJ promotion; it never ages world events.
  if StructureMusicClock and type(StructureMusicClock.advance)=="function" then
    S.structureMusicClock=StructureMusicClock.advance(S._structureScoreClock,
      track and songKey(track) or nil,serial,t,dt,S.paused,S.freeze,S.worldClock,RaveMusic._sessionId)
  end
  if not track then S.track=nil;S.lastSongTime=0;cleanup();return end
  if S.track~=track or S.serial~=serial or S.songId~=songKey(track)then songChanged(track,t,serial,desc)
  elseif not S.freeze then
    -- A backwards jump on the same playback serial is a seek/repeat. It starts a
    -- new timeline cycle; map transitions never change the song clock and thus
    -- never enter this branch.
    if t+1.0<(S.lastSongTime or 0)then S.cycle=S.cycle+1;retireIncompatible("timeline_seek_or_repeat");S._departedCueKeys={};S._autoEffectSeen={};S.pendingManualCues={};S.headlineReadyAt=t+math.max(4,(S.analysis and S.analysis.barSeconds or 2)*2)end;S.lastSongTime=t
  end
  -- Capture only validated live local player positions; never the FPV camera
  -- or a stale Scene.now neighbor-map sample. This is also updated below after
  -- a connected seam has actually settled.
  local mapNow=currentMap();local mapChanged=mapNow~=S.lastMap and mapNow~="";if mapChanged then
    -- dev.40: this is a known transient load boundary, not evidence that the
    -- steady-state concert is too expensive.  Keep the current visual tier
    -- stable while the destination map attaches; sustained pressure after the
    -- short window still degrades normally.
    if Governor and type(Governor.beginExpectedLoad)=="function"then pcall(Governor.beginExpectedLoad,.80)end
    local prior=S.lastMap
    local previous=S._mapLastPlayer and S._mapLastPlayer[prior]
    local nx,nz=currentPlayerLocal()
    local newMap=nil
    if Scene and type(Scene.overworld)=="function" then
      local ok,ow=pcall(Scene.overworld)
      if ok and type(ow)=="table" and type(ow.map)=="table"
          and tostring(ow.map.id or "")==mapNow then newMap=ow.map end
    end
    -- Both origins must be specifically known: toWorld() otherwise falls back
    -- to the current map and would recreate the original 2-3-map FPV jump.
    local ox,oz,tx,tz=nil,nil,nil,nil
    if type(WorldSpace.knownOrigin)=="function" then
      ox,oz=WorldSpace.knownOrigin(prior)
      tx,tz=WorldSpace.knownOrigin(mapNow)
    end
    local connected=ox~=nil and oz~=nil and tx~=nil and tz~=nil
        and ((tx-ox)^2+(tz-oz)^2)<=2048*2048
        and WorldSpace.isCurrentNeighbor and WorldSpace.isCurrentNeighbor(prior)==true
    -- Only an actually VERIFIED A->B adjacency may share an existing musical
    -- performance lease.  Neither a similarly named map nor a coordinate
    -- fallback can grant connected-world identity.  Once proven, A->B->A and
    -- multi-map walks keep the identical scope for the lifetime of the show.
    local island=S._structureIslandScopes
    if prior and prior~="" and prior~="unknown" then
      island[prior]=island[prior] or tostring(prior)
    end
    if connected and prior and island[prior] then
      island[mapNow]=island[prior]
    else
      island[mapNow]=island[mapNow] or tostring(mapNow)
    end
    local entranceX,entranceZ,valid=nx,nz,false
    if nx and nz then entranceX,entranceZ,valid=nearestEntrance(nx,nz,newMap) end
    if connected and previous and nx and nz and newMap then
      local prevWorldX,prevWorldZ=(tonumber(previous.x)or 0)+ox,(tonumber(previous.z)or 0)+oz
      local w,h=mapExtent(newMap)
      if w and h then
        entranceX,entranceZ=clamp(prevWorldX-tx,8,w-8),clamp(prevWorldZ-tz,8,h-8)
        valid=true
      end
    end
    S.mapShowHandoff={fromMap=prior,toMap=mapNow,started=S.worldClock,
      entranceX=entranceX,entranceZ=entranceZ,connected=connected and valid,
      fromRigId=S.byKey["physical_primary_rig:"..tostring(prior)], directionX=nx and entranceX and nx-entranceX or 0,
      directionZ=nz and entranceZ and nz-entranceZ or 0}
    S._mapEdgePrep=nil
    S.mapTransitions=(tonumber(S.mapTransitions)or 0)+1;S.lastMapTransitionAt=tonumber(S.worldClock)or 0;S.transitionGraceUntil=(tonumber(S.worldClock)or 0)+1.2;S.mapTransitionGraceUntil=(tonumber(S.worldClock)or 0)+.45;S.lastMapTransitionFrom=prior;S.lastMapTransitionTo=mapNow
    -- 2.0.46 seam continuity: world-fixed/world-moving presentation remains
    -- map-owned, but PLAYER_RELATIVE rigs survive connected-map boundaries.
    -- Their identity/choreography stays continuous while eventLocalPosition()
    -- re-anchors them to the live player's destination-map local frame.
    -- Map ownership is immutable. The current-map visibility filter hides
    -- other maps without destroying their still-live cues. If the player
    -- returns before the director expires them, the originals are at exactly
    -- the coordinates where they were first lit.
    S.mapRetiredEvents=S.mapRetiredEvents or 0
    retireDepartedMapCues(prior)
    -- Pass847: authored WORLD_FIXED show cues remain hidden off-map without
    -- being deleted. Their event ID, anchor, lifetime and fade are preserved
    -- for A -> B -> A until normal song-clock expiry or a source seek.
    -- Map-local one-shot signature flashes are retired and tombstoned above.
    -- dev.27 connected-world continuity. A seamless A->B observer-root change
    -- is NOT a structure death/rebirth. Keep the exact live premium-structure
    -- ID, cue, animation clock and canonical world coordinates. The renderer
    -- rebases that same installation into B while A remains observed. Only an
    -- unverified/disjoint teleport falls back to the historical park/block path.
    local oldStructure=S.structureAnchor
    -- Pass441: retain the exact DEPARTING hardware ID and its physical owner.
    -- A connected A->B structure still belongs to A while displayed on B.
    -- If B->A has a one-frame late voxel root, parking by origin A means a
    -- later lookup keyed only by the departed map B cannot find this lease.
    -- Never restore some unrelated parked structure: the pending seam records
    -- only the hardware that was genuinely active at this map departure.
    if type(oldStructure)=="table" and oldStructure.id and oldStructure.originatingMap then
      S.mapShowHandoff.parkedStructureId=oldStructure.id
      S.mapShowHandoff.parkedStructureOwner=tostring(oldStructure.originatingMap)
    end
    if connected and type(oldStructure)=="table" and oldStructure.id then
      S.structureBlockedCue=nil;S.structureBlockedProgram=nil
      S._structureMapNow=mapNow;S._structureOriginatingMap=oldStructure.originatingMap;S._structureMapVisible=true
    else
      if type(oldStructure)=="table" and oldStructure.id then
        S.structureBlockedCue=tostring(oldStructure.cue or "")
        S.structureBlockedProgram=tostring(oldStructure.program or "")
      end
      if type(oldStructure)=="table" and oldStructure.id and oldStructure.originatingMap then
        S.parkedStructures[tostring(oldStructure.originatingMap)]=oldStructure
      end
      S.structureAnchor=nil
      S._structureMapNow=mapNow;S._structureOriginatingMap=nil;S._structureMapVisible=false
    end
    S.lastMap=mapNow
  end
  -- Pass440: a voxel stream can publish its new root one frame AFTER gameplay
  -- changes the map. The first frame must default to disconnected, but that
  -- provisional classification must not permanently destroy the old moving-
  -- head performance when actual A<->B adjacency arrives inside seam grace.
  -- Never guess from proximity alone; require both canonical origins, an
  -- explicit NEW-root neighbour edge, and a settled destination player/map.
  if not mapChanged then
    local handoff=S.mapShowHandoff
    if handoff and handoff.connected~=true
        and tostring(handoff.toMap or "")==tostring(mapNow)
        and tostring(handoff.fromMap or "")~=tostring(mapNow)
        and (tonumber(S.worldClock)or 0)-(tonumber(handoff.started)or 0)<=.45
        and type(WorldSpace.currentOrigin)=="function"
        and type(WorldSpace.knownOrigin)=="function"
        and type(WorldSpace.isCurrentNeighbor)=="function" then
      local _,_,observedRoot=WorldSpace.currentOrigin()
      local prior=tostring(handoff.fromMap or "")
      local ox,oz=WorldSpace.knownOrigin(prior)
      local tx,tz=WorldSpace.knownOrigin(mapNow)
      local nx,nz=currentPlayerLocal()
      local actualMap=nil
      if Scene and type(Scene.overworld)=="function" then
        local ok,ow=pcall(Scene.overworld)
        if ok and type(ow)=="table" and type(ow.map)=="table"
            and tostring(ow.map.id or "")==tostring(mapNow) then actualMap=ow.map end
      end
      local width,height=mapExtent(actualMap)
      if tostring(observedRoot or "")==tostring(mapNow)
          and prior~="" and prior~="unknown"
          and type(ox)=="number" and type(oz)=="number"
          and type(tx)=="number" and type(tz)=="number"
          and ((tx-ox)^2+(tz-oz)^2)<=2048*2048
          and WorldSpace.isCurrentNeighbor(prior)==true
          and nx~=nil and nz~=nil and width and height then
        handoff.connected=true
        local entranceX,entranceZ,valid=nearestEntrance(nx,nz,actualMap)
        if valid then handoff.entranceX,handoff.entranceZ=entranceX,entranceZ end
        local originalScope=S._structureIslandScopes[prior] or prior
        local currentLease=S.structureAnchor
        -- A new, legitimately authored B structure wins; only the original
        -- same-song parked lease may resume after a late spatial proof.
        if not (type(currentLease)=="table" and currentLease.id) then
          S._structureIslandScopes[mapNow]=originalScope
          -- Restore ONLY the structure captured on this exact outgoing
          -- transition. Its originating map may predate the departed map by
          -- several naturally connected world hops (A->B->A or A->B->C).
          local owner=tostring(handoff.parkedStructureOwner or "")
          local parked=owner~="" and S.parkedStructures[owner] or nil
          if type(parked)=="table" and parked.id
              and parked.id==handoff.parkedStructureId
              and parked.serial==S.serial and parked.cycle==S.cycle then
            S.structureAnchor=parked
            S.parkedStructures[owner]=nil
            S.structureBlockedCue=nil;S.structureBlockedProgram=nil
            S._structureMapNow=mapNow
            S._structureOriginatingMap=parked.originatingMap
            S._structureMapVisible=true
          end
        end
        S.lateVerifiedSeams=(tonumber(S.lateVerifiedSeams)or 0)+1
      end
    end
  end
  -- On first startup beginShow may have already recorded lastMap before the
  -- first update. Seed the starting map's scope even without a mapChanged tick.
  if mapNow~="" and mapNow~="unknown" then
    S._structureIslandScopes[mapNow]=S._structureIslandScopes[mapNow] or mapNow
  end
  -- As the player approaches the OUTGOING map boundary, steer the *aim*, not
  -- the emitters. Unknown map dimensions or unrelated teleports do not create
  -- an invented connecting sweep. A soft edge pre-cue makes the next rig feel
  -- like an intentional continuation instead of an ON/OFF map switch.
  local px,pz=currentPlayerLocal()
  S._mapLastPlayer=S._mapLastPlayer or {}
  if px and pz then
    local priorPlayer=S._mapLastPlayer[mapNow]
    local mapRef=nil
    if Scene and type(Scene.overworld)=="function" then
      local ok,ow=pcall(Scene.overworld)
      if ok and type(ow)=="table" and type(ow.map)=="table" and tostring(ow.map.id or "")==mapNow then mapRef=ow.map end
    end
    local w,h=mapExtent(mapRef)
    S._mapEdgePrep=nil
    if priorPlayer and w and h then
      local dx,dz=px-priorPlayer.x,pz-priorPlayer.z
      local candidates={{d=w-px,v=dx,x=w-8,z=pz},{d=px,v=-dx,x=8,z=pz},
                        {d=h-pz,v=dz,x=px,z=h-8},{d=pz,v=-dz,x=px,z=8}}
      local best=nil
      for _,c in ipairs(candidates)do
        if c.d>=0 and c.d<96 and c.v>.05 and(not best or c.d<best.d) then best=c end
      end
      if best then S._mapEdgePrep={map=mapNow,amount=clamp((96-best.d)/96,0,1),
        edgeX=best.x,edgeZ=best.z,playerX=px,playerZ=pz} end
    end
    S._mapLastPlayer[mapNow]={x=px,z=pz}
    local handoff=S.mapShowHandoff
    if handoff and handoff.toMap==mapNow and handoff.entranceX==nil then
      handoff.entranceX,handoff.entranceZ=nearestEntrance(px,pz,mapRef)
    end
  end
  local scale=Governor.scale and Governor.scale()or 1;S.lastGovernorScale=scale;S.performanceTier=(Governor.spectacleTier and Governor.spectacleTier())or tierFor(scale)
  -- 2.0.46 seam-stable venue ownership. A seamless map boundary may change the
  -- host's venue classification immediately (route -> town, town -> route),
  -- but instantly replacing venueLayout restages the active fixture bank and
  -- looks like the whole show teleported in first person. Latch the live venue
  -- through the seam; remember the destination venue and commit it only on the
  -- next musical section boundary. Multiple map crossings within one section
  -- simply replace the pending destination with the most recent map.
  local classified=S.qaVenueOverride and{kind=S.qaVenueOverride,confidence=1,reason="QA override",layout=Venue.layout(S.qaVenueOverride)}or Venue.classify(Scene and Scene.now or{})
  if S.qaVenueOverride then
    S.venue=classified;S.pendingVenue=nil;S.pendingVenueMap=nil
  elseif not S.venue then
    S.venue=classified
  elseif mapChanged then
    S.pendingVenue=classified;S.pendingVenueMap=mapNow
  elseif S.pendingVenue and tostring(S.pendingVenueMap or"")==tostring(mapNow) then
    -- Scene metadata can settle a frame or two after a connected-map handoff;
    -- refresh only the pending candidate, never the live fixture layout.
    S.pendingVenue=classified
  end
  local prevWasProcessed=S._processedTime~=nil and S._processedTime<=S.lastSongTime
  local prev=S._processedTime;if prev==nil or prev>S.lastSongTime then prev=math.max(-.01,S.lastSongTime-.30)end
  -- Pass234: a large transport jump is not naturally elapsed performance.
  -- Rebuild continuous Director state at destination time, but do not inject
  -- every one-shot automatic cue that occurred between the old/new playheads.
  -- Leave authored-cue timeline handling independent of this AUTO-only guard.
  local cuePrev,skipped=prev,false
  -- Older mock/legacy bridge implementations may not expose the new helper.
  -- Only the AUTO one-shot interval changes; all core time bookkeeping stays.
  if FinaleTransition and type(FinaleTransition.autoCueStart)=="function" then
    cuePrev,skipped=FinaleTransition.autoCueStart(prev,S.lastSongTime,
      S.analysis and S.analysis.barSeconds,S._processedTime~=nil)
  end
  if skipped then S.skippedAutoCueIntervals=(tonumber(S.skippedAutoCueIntervals)or 0)+1 end
  local tr=RaveMusic.transitionState and RaveMusic.transitionState()or{active=false,mix=0};local director=W.effectiveDirector(Settings.get("raveDirector"))
  if tr.active and tr.incoming then
   -- Even after audible ownership switches early, an outbound bridge retains
   -- the OUTGOING palette as its origin. Never pass the incoming profile twice.
   local outgoingProfile=(tr.outgoing and Profiles.get(tr.outgoing,false)) or S.profile
   S.incomingProfile=Profiles.get(tr.incoming,false)
   local cues=FinaleTransition.transitionCues(S.transitionMix,tr,director,outgoingProfile,S.incomingProfile)
   for _,cue in ipairs(cues)do plannedCueEvent(cue,director,{songTimestamp=tonumber(tr.outgoingTime)or S.lastSongTime,persistenceBehavior="cross_song",crossSongLifecycle="transition_bridge",sourceSong=tr.outgoing and songKey(tr.outgoing) or S.songId,sourceSerial=tr.outgoingSerial,forced=true})end
   S.transitionMix=clamp(tr.mix or 0,0,1)
  else S.transitionMix=0;S.incomingProfile=nil end
  for _,cue in ipairs(FinaleTransition.finaleCuesBetween(S.profile,S.analysis,cuePrev,S.lastSongTime,director,tr.active==true))do plannedCueEvent(cue,director)end
  local signals=Analyzer.significantBetween(S.analysis,cuePrev,S.lastSongTime);local bestMajor=nil;for _,sig in ipairs(signals)do eventForMusicalSignal(sig,S.lastSongTime);if sig.major and(not bestMajor or(tonumber(sig.strength)or 0)>(tonumber(bestMajor.strength)or 0))then bestMajor=sig end end;S._processedTime=S.lastSongTime
  processSignatureMoments(cuePrev,S.lastSongTime)
  local info=sectionInfo(S.lastSongTime);local sec=tostring(info and info.section or"unknown");if sec~=S.lastSection then
    -- Musical boundaries are the safe place to hand the live show to a new
    -- venue. This keeps the map seam spatially continuous while still allowing
    -- the destination to influence choreography naturally at the next section.
    if S.pendingVenue and not S.qaVenueOverride then
      S.venue=S.pendingVenue;S.pendingVenue=nil;S.pendingVenueMap=nil;S.venueHandoffs=(tonumber(S.venueHandoffs)or 0)+1
    end
    S.lastSection=sec;sectionFogVolume(info,director)
  end
  if bestMajor and headlineEligible(S.lastSongTime,info,bestMajor)then createHeadline(S.lastSongTime,"major musical section",false)end
  processManualCues(prevWasProcessed and prev or nil,S.lastSongTime);cleanup()
end
function W.currentTime()return nowSongTime()end
function W.currentSection()return sectionInfo(nowSongTime())end
function W.musicalState()
  local t=nowSongTime();local out=(type(Analyzer.timelineAt)=="function"and Analyzer.timelineAt(S.analysis,S.track,t))or Analyzer.at(S.analysis,t)or{};out.songTime=t;out.songId=S.songId;out.bpm=S.track and S.track.bpm or(S.analysis and S.analysis.bpm);return out
end
function W.currentPalette(songTime,info)
  songTime=songTime or nowSongTime()
  local p=S.profile and S.profile.palette and S.profile.palette.sections or nil;info=info or sectionInfo(songTime);local kind=tostring(info.section or"intro");if kind=="drive"or kind=="verse"or kind=="bridge"then kind="intro"end;local pair=p and(p[kind]or p.intro)or{.62,.82};local mix=.5
  if kind=="build"then local s=info.sectionStart or 0;local z=info.sectionFinish or s+1;mix=clamp((songTime-s)/math.max(.001,z-s),0,1)elseif kind=="breakdown"then mix=.28 elseif kind=="drop"or kind=="climax"then mix=.72 end
  return{a=clamp(pair[1]or .62,0,1),b=clamp(pair[2]or .82,0,1),mix=mix,name=S.profile and S.profile.palette and S.profile.palette.name or"world_tour"}
end
function W.effectAnchor(localX,localZ,directorState,trigger)
  trigger=math.max(0,tonumber(trigger)or 0)
  if not S.track or trigger<=.055 then return localX,localZ,0,nil end
  local cue=directorState and(directorState.cueIndex or directorState.laserProgram1 or directorState.effectProgram1)or"effect"
  -- dev.27: one automatic WORLD_FIXED effect per DIRECTOR CUE, not per map.
  -- Crossing A -> B changes the observer root only. The already-lit A effect
  -- remains at its canonical world coordinate and can still be rendered from
  -- the connected world; the seam itself must never birth a duplicate on B.
  -- A genuinely new Director cue/phase receives a new key and may stage new
  -- equipment wherever the player actually is at that musical moment.
  local map=stableGameplayMap()
  local key=table.concat({S.songId,S.serial,S.cycle,"effect_world_fixed",tostring(cue),tostring(directorState and directorState.phase or"")},":")
  S._autoEffectSeen=S._autoEffectSeen or {}
  local seen=S._autoEffectSeen[key]
  if seen then
    local old=S.events[seen]
    if old and isAlive(old) then
      if tostring(old.originatingMap)==map then
        return tonumber(old.anchorLocalX)or 0,tonumber(old.anchorLocalZ)or 0,alphaFor(old,nowSongTime()),old.id
      end
      -- Same live musical cue, different observer map: do not restage it.
      return tonumber(localX)or 0,tonumber(localZ)or 0,0,old.id
    end
    return tonumber(localX)or 0,tonumber(localZ)or 0,0,seen
  end
  local e=W.createEvent{eventKey=key,eventType="show_effect",fixtureRole="laser_projector",effectFamily=tostring(directorState and directorState.laserProgram1 or"show_effect"),localX=localX,localZ=localZ,originatingMap=stableGameplayMap(),anchorMode=W.ANCHOR_WORLD_FIXED,songTimestamp=nowSongTime(),duration=10,fadeIn=.06,fadeOut=3,intensity=trigger,musicalTrigger=tostring(directorState and directorState.phase or"accent"),owningDirector=directorState and directorState.directorPersonality or Settings.get("raveDirector"),movementProgram=tostring(directorState and directorState.laserProgram1 or"accent"),spectacle=trigger>.75 and"PEAK"or"PRIMARY",renderPriority=.9,performancePriority=.9,reasonFired="world-owned automatic accent, one birth per musical cue"}
  S._autoEffectSeen[key]=e.id
  return tonumber(e.anchorLocalX)or 0,tonumber(e.anchorLocalZ)or 0,alphaFor(e,nowSongTime()),e.id
end
function W.primaryRigAnchor(localX,localZ,directorState)
  if not S.track then return localX,localZ,1,nil end
  -- One physical lattice per gameplay map and musical slot. Keep map-owned
  -- coordinates immutable; reuse the existing map-local equipment during the
  -- beginning of the next track rather than spawning a redundant new truss.
  -- Explicit show effects may follow the player; physical rigs may not.
  -- PASS82: The *physical* stage is an installation on a map, not an eight-beat
  -- cue. Track, phrase, playback serial, skip and player movement must not change
  -- the emitter lattice's birth position or its hardware identity.
  local map=stableGameplayMap()
  S.physicalRigAnchors=S.physicalRigAnchors or {}
  local fixture=S.physicalRigAnchors[map]
  -- The draw frame can be one map behind the gameplay ID at an FPV seam.
  -- Never permanently register out-of-bounds coordinates as physical hardware.
  local liveMap=nil
  if Scene and type(Scene.overworld)=="function" then
    local ok,ow=pcall(Scene.overworld)
    if ok and type(ow)=="table" and type(ow.map)=="table"
        and tostring(ow.map.id or "")==map then liveMap=ow.map end
  end
  local function inBounds(x,z)
    x,z=tonumber(x),tonumber(z)
    if not x or not z or x~=x or z~=z then return false end
    if not liveMap then return true end
    local w,h=tonumber(liveMap.widthCells),tonumber(liveMap.heightCells)
    if (not w or w<=0) and type(liveMap.def)=="table" then w=(tonumber(liveMap.def.width)or 0)*2 end
    if (not h or h<=0) and type(liveMap.def)=="table" then h=(tonumber(liveMap.def.height)or 0)*2 end
    if w and w>0 and (x<.5 or x>w*16-.5) then return false end
    if h and h>0 and (z<.5 or z>h*16-.5) then return false end
    return true
  end
  if fixture and not inBounds(fixture.x,fixture.z) then
    -- A pre-Pass83 bad registration must not poison this map until restart.
    S.physicalRigAnchors[map]=nil;fixture=nil
  end
  if not fixture then
    if not inBounds(localX,localZ) then return tonumber(localX)or 0,tonumber(localZ)or 0,0,nil,false end
    fixture={x=tonumber(localX)or 0,z=tonumber(localZ)or 0}
    S.physicalRigAnchors[map]=fixture
  end
  -- The event is metadata for a physical installation; audible emission is
  -- exclusively controlled by the conductor and ordinary/premium bus. This
  -- physical registry is not a long-lived forced ON instruction.
  local key="physical_primary_rig:"..map
  local previously=S.byKey[key] and S.events[S.byKey[key]]
  if previously and (not inBounds(previously.anchorLocalX,previously.anchorLocalZ)
      or math.abs((tonumber(previously.anchorLocalX)or 0)-fixture.x)>.01
      or math.abs((tonumber(previously.anchorLocalZ)or 0)-fixture.z)>.01) then
    retire(previously,"invalid_previous_map_local_installation")
  end
  local e=W.createEvent{eventKey=key,eventType="primary_rig",fixtureRole="laser_projector",effectFamily="primary_fixture_lattice",localX=fixture.x,localZ=fixture.z,originatingMap=map,anchorMode=W.ANCHOR_WORLD_FIXED,
    worldTimestamp=S.worldClock,duration=86400,persistenceBehavior="cross_song",crossSongLifecycle="persistent_world",fadeIn=0,fadeOut=0,
    intensity=0,musicalTrigger="physical_fixture_installation",owningDirector="shared_conductor",
    movementProgram="physical_hardware_stationary",spectacle="AMBIENT",renderPriority=.96,performancePriority=.95,
    reasonFired="one stationary physical fixture registry per map"}
  return fixture.x,fixture.z,1,e.id,false
end
function W.structureAnchor(localX,localZ,directorState)
  if not S.track then return localX,localZ,nil,false end
  directorState=directorState or{}
  local mode=tostring(directorState.laserDirectorMode or"off"):lower()
  local cue=tostring(directorState.laserStructureCueId or"")
  local program=tostring(directorState.laserStructureProgram or"")
  local activeMode=(mode=="on"or mode=="hold") and cue~="" and program~=""

  -- Director OFF/blackouts are presentation states, not a deletion of the
  -- world-owned installation. Keep the seam block and the birth-map lease
  -- until a different musical cue, song change, or bounded lease expiry.
  -- In particular, a single OFF frame while the map grace clock advances must
  -- NOT erase parked structures and then permanently block the returning cue.
  local transientPerformanceDark=directorState.structurePerformanceId~=nil
    and directorState.directorSharedConductor==true
    and (tonumber(directorState.laserBusGate)or 1)<=.001
  -- A 12-unit wall-clock eviction can erase a still-current installation
  -- during a longer connected-map excursion. Keep one lease per origin map
  -- for the CURRENT song/cycle; retireIncompatible clears all leases on a
  -- real song change/seek. Musical replacement on that map consumes its lease.
  for owner,lease in pairs(S.parkedStructures) do
    if type(lease)~="table" or lease.serial~=S.serial or lease.cycle~=S.cycle then
      S.parkedStructures[owner]=nil
    end
  end

  -- The old premium structure remains on its birth map. During grace, B's
  -- incoming ordinary fixtures establish the next venue. An active SAME
  -- musical cue does not assemble a replacement solely because of the seam.
  -- A genuinely new musical cue may create a different structure afterward.
  local connectedSeamLease=S.mapShowHandoff and S.mapShowHandoff.connected==true
    and type(S.structureAnchor)=="table" and S.structureAnchor.id~=nil
  if transitionInGrace() and not connectedSeamLease then
    S.structureAnchor=nil
    S._structureMapNow=stableGameplayMap();S._structureOriginatingMap=nil;S._structureMapVisible=false
    return localX,localZ,nil,false,false
  end
  if activeMode and S.structureBlockedCue~=nil
      and cue==tostring(S.structureBlockedCue or"")
      and program==tostring(S.structureBlockedProgram or"")
      and not (S.parkedStructures[stableGameplayMap()]
        and S.parkedStructures[stableGameplayMap()].cue==cue
        and S.parkedStructures[stableGameplayMap()].program==program)
      then
    S.structureAnchor=nil
    S._structureMapNow=stableGameplayMap();S._structureOriginatingMap=nil;S._structureMapVisible=false
    return localX,localZ,nil,false,false
  end
  if activeMode and S.structureBlockedCue~=nil then
    -- A new Director cue/program is a legitimate new birth on this map.
    S.structureBlockedCue=nil;S.structureBlockedProgram=nil
  end

  local mapKey=stableGameplayMap()
  local parked=S.parkedStructures[mapKey]
  if parked and (not S.structureAnchor or not S.structureAnchor.id) and activeMode
      and parked.serial==S.serial and parked.cycle==S.cycle then
    -- Reclaim the physical installation before reauthoring it. The original
    -- cue resumes the exact same ID. A DIFFERENT origin-map musical cue uses
    -- this fixed location for a new ID, never the current player position.
    -- Consume the lease only for an active origin-map cue; OFF/grace cannot.
    S.structureAnchor=parked
    S.parkedStructures[mapKey]=nil
  end
  local st=structureAnchorState()
  -- An OFF -> ON envelope of the SAME performance does not rebirth hardware
  -- at the new player position. Only a new cue/program or missing owner does.
  local modeRise=(st.lastMode=="off" and activeMode and not st.id)
  local newCue=activeMode and (st.cue~=cue or st.program~=program)
  local created=false
  if activeMode and (not st.id or modeRise or newCue) then
    -- A musical replacement changes the geometry at the existing physical
    -- installation. It cannot re-anchor the entire venue to wherever the
    -- player walked during the previous phrase or song.
    local reuseLeasePosition=st.id~=nil and st.localX~=nil and st.localZ~=nil
      and tostring(st.originatingMap)==tostring(stableGameplayMap())
    st.activation=(tonumber(st.activation)or 0)+1
    st.id=table.concat({"STRUCTURE",tostring(S.serial),tostring(S.cycle),tostring(tonumber(S.mapTransitions)or 0),string.format("%04d",st.activation)},":")
    st.originatingMap=stableGameplayMap()
    -- Premium structures are map-local objects. Never route their presentation
    -- coordinates through WeatherWorldSpace connected-map origins.
    if not reuseLeasePosition or directorState.structureSiteSpread804==true then
      st.localX,st.localZ=tonumber(localX)or 0,tonumber(localZ)or 0
    end
    do
      local wx,wz=nil,nil
      if WorldSpace and type(WorldSpace.knownOrigin)=="function" then
        local ox,oz=WorldSpace.knownOrigin(st.originatingMap)
        if type(ox)=="number" and type(oz)=="number" then wx,wz=st.localX+ox,st.localZ+oz end
      end
      st.worldX,st.worldZ=wx or st.localX,wz or st.localZ
      st.worldCanonical=(wx~=nil and wz~=nil)
    end
    st.worldBorn=tonumber(S.worldClock)or 0
    st.cue,st.program=cue,program
    created=true
  end
  if not transientPerformanceDark then st.lastMode=activeMode and mode or "off" end
  if not st.id or st.localX==nil or st.localZ==nil then return localX,localZ,nil,created,false end
  local mapNow=stableGameplayMap();local mapVisible=(not st.originatingMap)or tostring(st.originatingMap)==tostring(mapNow)
  local presentX,presentZ=st.localX,st.localZ
  if st.worldCanonical and WorldSpace and type(WorldSpace.knownOrigin)=="function" then
    local rx,rz=WorldSpace.knownOrigin(mapNow)
    if type(rx)=="number" and type(rz)=="number" then
      presentX,presentZ=(tonumber(st.worldX)or st.localX)-rx,(tonumber(st.worldZ)or st.localZ)-rz
      if not mapVisible and type(WorldSpace.renderedMaps)=="function" then
        for _,entry in ipairs(WorldSpace.renderedMaps() or {}) do
          if entry and tostring(entry.id or "")==tostring(st.originatingMap or "") then mapVisible=true;break end
        end
      end
    end
  end
  S._structureMapNow=mapNow;S._structureOriginatingMap=st.originatingMap;S._structureMapVisible=mapVisible
  return presentX,presentZ,st.id,created,mapVisible
end
-- Pass154: parked premium architecture stays on its BIRTH map while that
-- map is still part of the host's verified rendered world. This is presentation
-- metadata only; a map boundary is not a second structure cue/activation.
function W.visibleRenderedStructures(directorState)
  local f=directorState or {}
  local mode=tostring(f.laserDirectorMode or "off"):lower()
  local cue=tostring(f.laserStructureCueId or "")
  local program=tostring(f.laserStructureProgram or "")
  if not S.track or (mode~="on" and mode~="hold") or cue=="" or program=="" then return {} end
  local root=stableGameplayMap()
  if not (WorldSpace and type(WorldSpace.knownOrigin)=="function"
      and type(WorldSpace.renderedMaps)=="function") then return {} end
  local rx,rz=WorldSpace.knownOrigin(root)
  if type(rx)~="number" or type(rz)~="number" then return {} end
  local maps=WorldSpace.renderedMaps() or {}
  local seen,rootVisible={},false
  for _,entry in ipairs(maps) do
    if entry and tostring(entry.id or "")==root and entry.map
        and tostring(entry.map.id or "")==root then rootVisible=true end
  end
  if not rootVisible then return {} end
  local out={}
  for _,entry in ipairs(maps) do
    local id=entry and tostring(entry.id or "") or ""
    local st=S.parkedStructures[id]
    if id~="" and id~=root and not seen[id] and st and entry.map
        and tostring(entry.map.id or "")==id and st.serial==S.serial
        and st.cycle==S.cycle and st.id and st.cue==cue and st.program==program
        and tonumber(st.localX) and tonumber(st.localZ)
        then
      local ox,oz=WorldSpace.knownOrigin(id)
      if type(ox)=="number" and type(oz)=="number" then
        local wx,wz=st.localX+ox,st.localZ+oz
        out[#out+1]={id=st.id,originatingMap=id,cue=cue,program=program,
          worldX=wx,worldZ=wz,localX=wx-rx,localZ=wz-rz,
          worldBorn=st.worldBorn,mapRef=entry.map}
        seen[id]=true
      end
    end
  end
  return out
end
local PROFILE_SETTING_KEYS={"raveDirector","raveMasterLevel","raveRealism","raveMusicLightSync","raveBassVisuals","raveBassReach","raveDropImpact","raveMovementEnergy","raveBlackoutStyle","ravePaletteMode","raveWhiteAccents","raveFixtureDensity","raveLaserRole","raveLasers","raveStructureBrightness","raveMonumentCoreWidth","raveMonumentHaloWidth","raveGoboAnimation","raveLaserDisplay","raveNpcBounce","raveIndoorLasers","raveLaserPattern","raveBeamWidth","raveFloorLights","raveEnvironmentLight","raveFog","raveFogShape","raveFogHeight","raveReactiveFog","cloudBankStyle","raveCloudLight","raveStrobe","raveFullScreenStrobe","raveDirectorStrobeColor","raveFocalSpectacles","raveMusicalStorytelling","raveLaserChoreography","raveEnsembleFormation491","raveIndependentWidth492","raveDirectorImprovisation","raveVisualContinuity","raveDramaticContrast","ravePlaybackPanel","ravePlaybackLayout","quality","autoPerformance","performanceTarget","textureDetail","reflectionDetail","effectDistance","simulationDetail","particleCap","raveWorldTourHUD"}
-- Pass547: a preset is a venue/production-scale choice, NEVER another Director.
-- Explicit standalone creative controls remain changeable in their menus; applying,
-- switching, loading, or leaving a preset cannot silently overwrite them.
local PROFILE_CREATIVE_KEYS={
  raveDirector=true,raveMusicLightSync=true,raveDropImpact=true,raveMovementEnergy=true,
  raveBlackoutStyle=true,ravePaletteMode=true,raveWhiteAccents=true,raveDirectorStrobeColor=true,
  raveLaserRole=true,raveLaserPattern=true,raveFocalSpectacles=true,
  raveMusicalStorytelling=true,raveLaserChoreography=true,raveEnsembleFormation491=true,raveIndependentWidth492=true,
  raveDirectorImprovisation=true,raveVisualContinuity=true,raveDramaticContrast=true,
  raveGoboAnimation=true,raveBassVisuals=true,raveBassReach=true,
  raveProPixelTubeLook=true,raveCloudPalette=true,cloudBank2Palette=true,
  raveEnvironmentLight=true,raveTranceClouds=true,
}
-- Pass548 final authority matrix: explicit allow-list protects ALL remaining
-- user-set creative, safety, fixture enable and fog/cloud options. Previously
-- the creative deny-list still let presets turn on strobe, change laser master,
-- substitute fog/cloud styles or re-enable manually disabled fixtures.
-- Venue presets may affect physical scale and the optional performance budget,
-- never safety/ownership/manual fixture or post-Director creative controls.
local PROFILE_VENUE_KEYS={
  raveMasterLevel=true,raveRealism=true,raveFixtureDensity=true,
  raveMonumentCoreWidth=true,raveMonumentHaloWidth=true,raveBeamWidth=true,
  raveWorldTourHUD=true,
}
local PROFILE_PERFORMANCE_KEYS={quality=true,autoPerformance=true,performanceTarget=true,textureDetail=true,reflectionDetail=true,effectDistance=true,simulationDetail=true,particleCap=true}
local function profileMayChangePerformance()
  return tostring(Settings.get("raveProfilePerformance")or"keep"):lower()=="follow"
end
local function applySettings(values)
  if type(values)~="table"then return 0 end;local n=0;local allowPerformance=profileMayChangePerformance()
  for _,k in ipairs(PROFILE_SETTING_KEYS)do
    local v=values[k]
    if v~=nil and (PROFILE_VENUE_KEYS[k] or (allowPerformance and PROFILE_PERFORMANCE_KEYS[k])) and type(Settings.set)=="function"then local ok,result=pcall(Settings.set,k,v);if ok and result~=false then n=n+1 end end
  end
  return n
end
function W.captureConfiguration()
  local o={};local allowPerformance=profileMayChangePerformance()
  for _,k in ipairs(PROFILE_SETTING_KEYS)do
    if PROFILE_VENUE_KEYS[k] or (allowPerformance and PROFILE_PERFORMANCE_KEYS[k]) then local ok,v=pcall(Settings.get,k);if ok and v~=nil then o[k]=v end end
  end
  o.director=Settings.get("raveDirector");o.hud=o.raveWorldTourHUD;o._captured=true;o._scope="venue";o._performanceIncluded=allowPerformance;return o
end
function W.savePresetSlot(slot)
  slot=math.max(1,math.min(3,tonumber(slot)or 1));local data=W.captureConfiguration();return Profiles.saveUserPreset("CUSTOM_"..slot,data)
end
function W.loadPresetSlot(slot)
  slot=math.max(1,math.min(3,tonumber(slot)or 1));local data=Profiles.loadUserPreset("CUSTOM_"..slot);if data then applySettings(data);S.runtimePreset=data;S.runtimePresetName="CUSTOM "..slot;return data end;return nil
end
-- An explicit reset must not subsequently replay the pre-preset snapshot.
function W.clearProfileForReset524()
  S.manualProfileSnapshot=nil;S.runtimePreset=nil;S.runtimePresetName=nil
end
function W.selectProfile(name)
  name=tostring(name or"custom"):lower()
  if name=="custom"or name=="current"then
    if type(S.manualProfileSnapshot)=="table" then applySettings(S.manualProfileSnapshot) end
    S.manualProfileSnapshot=nil;S.runtimePreset=nil;S.runtimePresetName=nil;return nil
  end
  local p=Profiles.preset(name)
  if p then
    -- Capture the player's manual setup only when entering preset mode. Switching
    -- between presets must not overwrite the snapshot with values from the last preset.
    if S.runtimePreset==nil and type(S.manualProfileSnapshot)~="table" then S.manualProfileSnapshot=W.captureConfiguration() end
    applySettings(p.settings);S.runtimePreset=p;S.runtimePresetName=p.name;return p
  end
  local slot=name:match("custom_(%d)");if slot then return W.loadPresetSlot(tonumber(slot))end;return nil
end
function W.effectiveDirector(fallback)
  -- The chosen SHOW PERSONALITY is authoritative even while a profile is active.
  -- The preset's historical `director` field is metadata, not a live writer.
  return tostring((Settings.get("raveDirector"))or fallback or"headliner")
end
local function applyEventToDirector(s,e,t)
  local beforeFocus=s.focusRole
  local q=clamp((tonumber(e.intensity)or 1)*(tonumber(e.alpha)or 1),0,1.5);if q<=.001 then return end
  -- Authored cue properties survive My Beats sidecar -> World Tour event -> live director.
  -- Pulse the cue envelope using the song's beat clock; never alter other show events.
  if e.eventType=="authored_cue"then
    if e.beatSync then
      local beatDelta
      if e.beatStart~=nil and MyBeats and type(MyBeats.beatsAt)=="function"then
        local ok,beat=pcall(MyBeats.beatsAt,S.track,t)
        if ok and type(beat)=="number"then beatDelta=math.max(0,beat-e.beatStart)end
      end
      if beatDelta==nil then
        local bpm=tonumber(S.track and S.track.bpm)or 120
        beatDelta=(tonumber(e.age)or 0)*clamp(bpm/60,0,8)
      end
      q=q*(.5+.5*math.sin(beatDelta*clamp(e.frequency or 1,.25,8)*math.pi*2))
    end
    local speed=clamp(e.movementSpeed or 1,.25,4);local spread=clamp(e.spread or .5,0,1)
    s.authoredMovementSpeed=speed;s.authoredSpread=spread;s.authoredLayer=math.floor(clamp(e.layer or 1,1,8))
    s.authoredBeatSync=e.beatSync==true;s.authoredCuePulse=q
    local program=tostring(e.movementProgram or"hold")
    if program~="hold"then s.laserProgram1=program;s.lightingMotionProgram=program end
    if e.paletteA~=nil then s.paletteA=e.paletteA end
    if e.paletteB~=nil then s.paletteB=e.paletteB end
    -- These are consumed by the existing rig-motion and spread controls,
    -- not just exposed as unused diagnostics.
    s.move=(tonumber(s.move)or 1)*(1+(speed-1)*clamp(q,0,1))
    s.scatter=(tonumber(s.scatter)or 1)*(1+(spread-.5)*clamp(q,0,1))
  end
  local fam=tostring(e.effectFamily or e.eventType or""):lower();local role=tostring(e.fixtureRole or""):lower()
  if e.spectacle=="HEADLINE" or fam=="headline_architecture" or fam=="headline" then
    s.focusRole="laser_projector";s.laserProgram1=(s.owningDirector=="laser_architect")and"laser_cage"or"double_fan";s.effectProgram1="shockwave";s.beam=(tonumber(s.beam)or 1)*(1+.55*q);s.fixture=(tonumber(s.fixture)or 1)*(1+.28*q);s.fx=(tonumber(s.fx)or 1)*(1+.48*q);s.floor=(tonumber(s.floor)or 1)*(1+.22*q);s.environment=(tonumber(s.environment)or 1)*(1+.18*q);s.whiteAccent=math.max(tonumber(s.whiteAccent)or 0,.42*q);s.strobeGate=math.max(tonumber(s.strobeGate)or 0,.36*q)
  elseif fam=="pre_drop_blackout" or fam=="blackout" then
    s.blackout=math.max(tonumber(s.blackout)or 0,.92*q);s.beam=(tonumber(s.beam)or 1)*(1-.94*clamp(q,0,1));s.floor=(tonumber(s.floor)or 1)*(1-.88*clamp(q,0,1));s.environment=(tonumber(s.environment)or 1)*(1-.86*clamp(q,0,1))
  elseif fam=="drop_fan" or fam=="laser_burst" or fam=="laser_activation" or fam=="laser_family" then
    s.focusRole="laser_projector";s.laserProgram1=(e.eventType=="authored_cue" and e.movementProgram and e.movementProgram~="hold" and e.movementProgram)or((fam=="laser_family"or fam=="laser_activation")and tostring(e.sourceCue or"")~="" and tostring(e.sourceCue))or"double_fan";s.beam=(tonumber(s.beam)or 1)*(1+.34*q);s.fixture=(tonumber(s.fixture)or 1)*(1+.14*q);s.fx=(tonumber(s.fx)or 1)*(1+.12*q)
  elseif fam=="impact_hit" then
    s.whiteAccent=math.max(tonumber(s.whiteAccent)or 0,.72*q);s.impact=math.max(tonumber(s.impact)or 0,.88*q);s.dropEvent=math.max(tonumber(s.dropEvent)or 0,.62*q);s.strobeGate=math.max(tonumber(s.strobeGate)or 0,.38*q)
  elseif fam=="build_sweep" or fam=="beam_movement" or fam=="fixture_movement" then
    s.focusRole=(role~=""and role)or"moving_spot";s.move=(tonumber(s.move)or 1)*(1+.38*q);s.laserProgram1=s.laserProgram1 or"scanner_lattice"
  elseif fam=="negative_space" then
    s.beam=(tonumber(s.beam)or 1)*(1-.62*clamp(q,0,1));s.fixture=(tonumber(s.fixture)or 1)*(1-.45*clamp(q,0,1));s.fx=(tonumber(s.fx)or 1)*(1-.72*clamp(q,0,1));s.environment=(tonumber(s.environment)or 1)*(1-.30*clamp(q,0,1))
  elseif fam=="beam_angle" or fam=="beam_width" then
    s.beam=(tonumber(s.beam)or 1)*(1+.18*q);s.move=(tonumber(s.move)or 1)*(1+.12*q);s.focusRole="beam"
  elseif fam=="fixture_intensity" then
    s.fixture=(tonumber(s.fixture)or 1)*(1+.30*q);s.beam=(tonumber(s.beam)or 1)*(1+.16*q)
  elseif fam=="fixture_focus" then
    s.focusRole=(role~=""and role)or"moving_spot";s.environment=(tonumber(s.environment)or 1)*(1+.10*q)
  elseif fam=="color" or fam=="palette" or fam=="color_shift" then
    s.paletteMix=clamp((tonumber(s.paletteMix)or .5)+(.35*q),0,1)
  elseif fam=="fog" or fam=="fog_hit" or fam=="ground_fog" then
    s.fog=(tonumber(s.fog)or 1)*(1+.38*q);s.fx=(tonumber(s.fx)or 1)*(1+.08*q)
  elseif fam=="cloud_brightness" or fam=="cloud_flash" or fam=="cloud" or fam=="cloud_light" then
    s.environment=(tonumber(s.environment)or 1)*(1+.30*q);s.fog=(tonumber(s.fog)or 1)*(1+.12*q);if fam=="cloud_flash"then s.whiteAccent=math.max(tonumber(s.whiteAccent)or 0,.50*q)end
  elseif fam=="strobe" then
    s.strobeGate=math.max(tonumber(s.strobeGate)or 0,q)
  elseif fam=="wash" or fam=="wash_lighting" then
    s.focusRole="wash";s.environment=(tonumber(s.environment)or 1)*(1+.32*q);s.floor=(tonumber(s.floor)or 1)*(1+.14*q)
  elseif fam=="bass_wave" then
    s.focusRole="floor";s.floor=(tonumber(s.floor)or 1)*(1+.42*q);s.impact=math.max(tonumber(s.impact)or 0,.62*q);s.effectProgram1="shockwave"
  elseif fam=="searchlight" then
    s.focusRole="searchlight";s.beam=(tonumber(s.beam)or 1)*(1+.26*q);s.move=(tonumber(s.move)or 1)*(1+.24*q);s.laserProgram1="sky_sweep"
  elseif fam=="environmental_illumination" or fam=="pokemon_lighting" or fam=="npc_lighting" or fam=="water_lighting" then
    s.focusRole=(fam=="water_lighting")and"wash"or"environment";s.environment=(tonumber(s.environment)or 1)*(1+.36*q);s.floor=(tonumber(s.floor)or 1)*(1+.08*q)
  elseif fam=="anticipation_8bar"then
    s.anticipationStage=1;s.move=(tonumber(s.move)or 1)*(1+.08*q);s.fx=(tonumber(s.fx)or 1)*(1-.12*q);s.environment=(tonumber(s.environment)or 1)*(1-.06*q)
  elseif fam=="anticipation_4bar"then
    s.anticipationStage=2;s.move=(tonumber(s.move)or 1)*(1+.16*q);s.beam=(tonumber(s.beam)or 1)*(1-.14*q);s.fixture=(tonumber(s.fixture)or 1)*(1-.08*q);s.laserProgram1="kinetic_grid"
  elseif fam=="anticipation_2bar"then
    s.anticipationStage=3;s.move=(tonumber(s.move)or 1)*(1+.30*q);s.beam=(tonumber(s.beam)or 1)*(1-.30*q);s.floor=(tonumber(s.floor)or 1)*(1-.18*q);s.laserProgram1="kinetic_grid";s.focusRole="moving_spot"
  elseif fam=="anticipation_1bar"then
    s.anticipationStage=4;s.move=(tonumber(s.move)or 1)*(1+.44*q);s.beam=(tonumber(s.beam)or 1)*(1-.52*q);s.floor=(tonumber(s.floor)or 1)*(1-.46*q);s.environment=(tonumber(s.environment)or 1)*(1-.24*q);s.laserProgram1="volumetric_light_curtain";s.focusRole="wash"
  elseif fam=="fake_drop_suspense"then
    -- Pass873: an automatically inferred *withheld payoff* is not a player
    -- blackout. Do not mint a new global black level here: that scalar also
    -- controls all ordinary core heads, making the retained steady bed
    -- disappear despite a live nonzero Director beam bus. A genuine earlier
    -- authored blackout remains in s.blackout and is never reduced here.
    s.fakeDrop=true;s.beam=(tonumber(s.beam)or 1)*(1-.70*q);s.floor=(tonumber(s.floor)or 1)*(1-.62*q);s.move=(tonumber(s.move)or 1)*(1+.22*q);s.laserProgram1="rave_portal";s.focusRole="laser_projector";s.strobeGate=(tonumber(s.strobeGate)or 0)*.22
  elseif fam=="rave_portal"then
    s.focusRole="laser_projector";s.laserProgram1="rave_portal";s.beam=(tonumber(s.beam)or 1)*(1+.34*q);s.fog=(tonumber(s.fog)or 1)*(1+.16*q);s.accentLevel=math.max(tonumber(s.accentLevel)or 0,.72*q)
  elseif fam=="volumetric_light_curtain"then
    s.focusRole="wash";s.laserProgram1="volumetric_light_curtain";s.effectProgram1="curtain";s.beam=(tonumber(s.beam)or 1)*(1+.18*q);s.fog=(tonumber(s.fog)or 1)*(1+.44*q);s.environment=(tonumber(s.environment)or 1)*(1+.18*q);s.accentLevel=math.max(tonumber(s.accentLevel)or 0,.68*q)
  elseif fam=="kinetic_grid"then
    s.focusRole="moving_spot";s.laserProgram1="kinetic_grid";s.move=(tonumber(s.move)or 1)*(1+.46*q);s.fixture=(tonumber(s.fixture)or 1)*(1+.16*q);s.beam=(tonumber(s.beam)or 1)*(1+.16*q);s.accentLevel=math.max(tonumber(s.accentLevel)or 0,.66*q)
  elseif fam=="sky_choreography"then
    s.focusRole="searchlight";s.laserProgram1="sky_choreography";s.effectProgram1="sky";s.beam=(tonumber(s.beam)or 1)*(1+.36*q);s.move=(tonumber(s.move)or 1)*(1+.28*q);s.environment=(tonumber(s.environment)or 1)*(1+.28*q);s.accentLevel=math.max(tonumber(s.accentLevel)or 0,.78*q)
  elseif fam=="finale_build"then
    s.finaleActive=true;s.finaleStage="build";s.focusRole="moving_spot";s.laserProgram1=tostring(e.movementProgram or s.laserProgram1 or"double_fan");s.fixture=(tonumber(s.fixture)or 1)*(1+.22*q);s.move=(tonumber(s.move)or 1)*(1+.32*q);s.environment=(tonumber(s.environment)or 1)*(1+.20*q);s.fog=(tonumber(s.fog)or 1)*(1+.14*q)
  elseif fam=="finale_crowd_freeze"then
    s.finaleActive=true;s.finaleStage="crowd_freeze";s.crowdDanceFreeze=true;s.crowdDanceMode="freeze";s.move=(tonumber(s.move)or 1)*.72
  elseif fam=="finale_fog_drawdown"then
    s.finaleActive=true;s.finaleStage="fog_drawdown";s.fog=(tonumber(s.fog)or 1)*.55;s.fogDrawdown=.86*q
  elseif fam=="finale_cloud_charge"then
    s.finaleActive=true;s.finaleStage="cloud_charge";s.cloudInternalGlow=math.max(tonumber(s.cloudInternalGlow)or 0,.86*q);s.cloudLightShaftStrength=math.max(tonumber(s.cloudLightShaftStrength)or 0,.92*q);s.environment=(tonumber(s.environment)or 1)*(1+.16*q)
  elseif fam=="finale_blackout"then
    s.finaleActive=true;s.finaleStage="blackout";s.blackout=math.max(tonumber(s.blackout)or 0,.94*q);s.beam=(tonumber(s.beam)or 1)*(1-.96*clamp(q,0,1));s.floor=(tonumber(s.floor)or 1)*(1-.92*clamp(q,0,1));s.environment=(tonumber(s.environment)or 1)*(1-.90*clamp(q,0,1))
  elseif fam=="finale_structure_release"then
    s.finaleActive=true;s.finaleStage="structure_release";s.structureTier=math.max(tonumber(s.structureTier)or 0,3);s.reserveHeadline=true;s.finalDropRelease=true;s.focusRole="laser_projector";s.laserProgram1=tostring(e.movementProgram or"double_fan");s.beam=(tonumber(s.beam)or 1)*(1+.52*q);s.fixture=(tonumber(s.fixture)or 1)*(1+.28*q)
  elseif fam=="finale_white_hit"then
    s.finaleActive=true;s.finaleStage="white_hit";s.whiteAccent=math.max(tonumber(s.whiteAccent)or 0,.92*q);s.strobeGate=math.max(tonumber(s.strobeGate)or 0,.22*q)
  elseif fam=="finale_bass_concussion"then
    s.finaleActive=true;s.finaleStage="bass_concussion";s.floor=(tonumber(s.floor)or 1)*(1+.52*q);s.bassConcussion=math.max(tonumber(s.bassConcussion)or 0,q);s.effectProgram1="bass_concussion"
  elseif fam=="finale_impact"then
    s.finaleActive=true;s.finaleStage="impact";s.focusRole="laser_projector";s.laserProgram1=tostring(e.movementProgram or"double_fan");s.beam=(tonumber(s.beam)or 1)*(1+.66*q);s.fixture=(tonumber(s.fixture)or 1)*(1+.38*q);s.floor=(tonumber(s.floor)or 1)*(1+.36*q);s.environment=(tonumber(s.environment)or 1)*(1+.42*q);s.whiteAccent=math.max(tonumber(s.whiteAccent)or 0,.78*q);s.strobeGate=math.max(tonumber(s.strobeGate)or 0,.48*q);s.effectProgram1="finale_impact"
  elseif fam=="finale_sustain"then
    s.finaleActive=true;s.finaleStage="sustain";s.focusRole="wash";s.environment=(tonumber(s.environment)or 1)*(1+.48*q);s.floor=(tonumber(s.floor)or 1)*(1+.20*q);s.beam=(tonumber(s.beam)or 1)*(1+.12*q);s.move=(tonumber(s.move)or 1)*(.72+.12*q)
  elseif fam=="finale_motif_recall"then
    s.finaleActive=true;s.finaleStage="motif_recall";s.motifRecallStrength=math.max(tonumber(s.motifRecallStrength)or 0,.96*q);s.laserProgram1=tostring(e.movementProgram or e.program or s.motifLaserProgram or s.laserProgram1 or"double_fan");s.projectionMappingStrength=math.max(tonumber(s.projectionMappingStrength)or 0,.82*q)
  elseif fam=="finale_projection_expand"then
    s.finaleActive=true;s.finaleStage="projection_expand";s.projectionReceiverCoverage=math.max(tonumber(s.projectionReceiverCoverage)or 1,1.34*q);s.goboProjectionStrength=math.max(tonumber(s.goboProjectionStrength)or 0,.88*q);s.projectionMappingStrength=math.max(tonumber(s.projectionMappingStrength)or 0,.94*q)
  elseif fam=="finale_color_resolve"then
    s.finaleActive=true;s.finaleStage="color_resolve";s.paletteMix=clamp((tonumber(s.paletteMix)or .5)+.18*q,0,1);s.cloudPaletteStrength=math.max(tonumber(s.cloudPaletteStrength)or 0,.82*q);s.environment=(tonumber(s.environment)or 1)*(1+.16*q)
  elseif fam=="finale_floor_charge"then
    s.finaleActive=true;s.finaleStage="floor_charge";s.floor=(tonumber(s.floor)or 1)*(1+.38*q);s.fogBassDisplacement=math.max(tonumber(s.fogBassDisplacement)or 0,.72*q);s.waterRippleResponse=math.max(tonumber(s.waterRippleResponse)or 0,.78*q)
  elseif fam=="transition_motif_tease"then
    s.transitionChoreography=true;s.transitionChoreographyStage=fam;s.djTransition=true;s.motifTease=math.max(tonumber(s.motifTease)or 0,.52*q);s.projectionMappingStrength=math.max(tonumber(s.projectionMappingStrength)or 0,.46*q)
  elseif fam=="transition_eq_handoff"then
    s.transitionChoreography=true;s.transitionChoreographyStage=fam;s.djTransition=true;s.djEqHandoff=math.max(tonumber(s.djEqHandoff)or 0,q);s.cloudPaletteStrength=math.max(tonumber(s.cloudPaletteStrength)or 0,.72*q)
  elseif fam=="transition_structure_swap"then
    s.transitionChoreography=true;s.transitionChoreographyStage=fam;s.djTransition=true;s.structureAssemblyEnabled=1;s.structureAssemblyMode="transition_swap";s.structureAssemblyProgress=clamp(q,0,1);s.move=(tonumber(s.move)or 1)*(1+.22*q)
  elseif fam=="transition_release"or fam=="transition_palette_bridge"or fam=="transition_reposition"or fam=="transition_arrival"then
    s.transitionChoreography=true;s.transitionChoreographyStage=fam;s.djTransition=true
    if fam=="transition_release"then s.focusRole="wash";s.environment=(tonumber(s.environment)or 1)*(1+.12*q);s.beam=(tonumber(s.beam)or 1)*(.78+.08*q)
    elseif fam=="transition_palette_bridge"then s.focusRole="moving_spot";s.move=(tonumber(s.move)or 1)*(1+.24*q);s.fog=(tonumber(s.fog)or 1)*(1+.16*q)
    elseif fam=="transition_reposition"then s.focusRole="laser_projector";s.laserProgram1=tostring(e.movementProgram or"rave_portal");s.move=(tonumber(s.move)or 1)*(1+.32*q)
    else s.focusRole="wash";s.environment=(tonumber(s.environment)or 1)*(1+.34*q);s.beam=(tonumber(s.beam)or 1)*(1+.18*q);s.whiteAccent=math.max(tonumber(s.whiteAccent)or 0,.26*q)end
  elseif fam=="manual_skip_blackout"then
    s.manualBridgeDark504=true;s.transitionChoreography=true;s.blackout=math.max(tonumber(s.blackout)or 0,.88*q);s.beam=(tonumber(s.beam)or 1)*(1-.90*clamp(q,0,1));s.environment=(tonumber(s.environment)or 1)*(1-.82*clamp(q,0,1))
  elseif fam=="manual_skip_arrival"then
    s.manualBridgeTransition504=true;s.transitionChoreography=true;s.focusRole="moving_spot";s.laserProgram1=tostring(e.movementProgram or"rave_portal");s.move=(tonumber(s.move)or 1)*(1+.30*q);s.environment=(tonumber(s.environment)or 1)*(1+.18*q)
  elseif fam=="fog_volume"then
    s.spatialFog=true;s.fog=(tonumber(s.fog)or 1)*(1+.26*q)
  elseif fam=="battle_ambient" then
    s.focusRole="wash";s.beam=0;s.strobeGate=0;s.environment=(tonumber(s.environment)or 1)*(.72+.12*q);s.fog=(tonumber(s.fog)or 1)*(.72+.10*q)
  elseif fam=="battle_converge" then
    s.focusRole="moving_spot";s.move=(tonumber(s.move)or 1)*(1+.22*q);s.beam=(tonumber(s.beam)or 1)*(1+.12*q);s.environment=(tonumber(s.environment)or 1)*(1-.10*q)
  elseif fam=="battle_release" then
    s.focusRole="wash";s.environment=(tonumber(s.environment)or 1)*(1+.18*q);s.floor=(tonumber(s.floor)or 1)*(1+.12*q)
  end
  -- Family defaults must not replace an explicit Lightshow Editor motion choice.
  if e.eventType=="authored_cue" and e.movementProgram and e.movementProgram~="hold"then
    s.laserProgram1=e.movementProgram;s.lightingMotionProgram=e.movementProgram
  end
  -- Pass224: publish exact property ownership, not a blanket exemption that
  -- stops independent background colors or music/safety bookkeeping. Multiple
  -- simultaneously visible cues OR their claims on this fresh show snapshot.
  if e.eventType=="authored_cue" then
    local motion=tostring(e.movementProgram or"hold")
    local focusChanged=beforeFocus~=s.focusRole
    local role=tostring(e.fixtureRole or""):lower()
    local isMove=(motion~="hold" or math.abs((tonumber(e.movementSpeed)or 1)-1)>.001
      or math.abs((tonumber(e.spread)or .5)-.5)>.001)
    local isLaser=role=="laser_projector" or role=="moving_spot" or role=="searchlight"
    local isColor=fam=="color" or fam=="palette" or fam=="color_shift"
    s.authoredOwnsPalette=s.authoredOwnsPalette==true or e.paletteA~=nil or e.paletteB~=nil or isColor
    s.authoredOwnsFocus=s.authoredOwnsFocus==true or focusChanged or isLaser or isMove
    s.authoredOwnsMovement=s.authoredOwnsMovement==true or isMove or isLaser
  end
end
function W.enrichDirectorState(s,clockAuthority)
  if type(s)~="table"then return s end
  -- Pass576: expose the World Tour song cycle to the LAST renderer so a
  -- delayed handoff/seek cannot spend a rare major-room event on a stale act.
  s.worldTourSongSerial576=S.serial
  -- Full-song narrative arcs use the real active decoded duration, not a
  -- guessed venue/phrase length. The value is sampled ONCE by WorldTour.update.
  s.songDuration=(S.activeDurationSerial636==S.serial and S.track~=nil) and S.activeSongDuration636 or nil
  -- Compose visuals at the renderer's audible-deck sample. Event dispatch and
  -- seeks still belong to update. RaveMusic returns the canonical track table
  -- for both observations; a matching filename alone cannot identify a deck.
  local mt=presentationTime(s,clockAuthority)
  local sectionNow=sectionInfo(mt)or{}
  local v=S.venue or Venue.classify(Scene and Scene.now or{});local p=W.currentPalette(mt,sectionNow);s.worldTour=true;s.venueType=v.kind;s.venueConfidence=v.confidence;s.venueLayout=v.layout;s.showProfileSongId=S.songId;s.sectionConfidence=tonumber(sectionNow.confidence)or 0;s.analysisQuality=tonumber(S.analysis and S.analysis.analysisQuality)or 1;s.playerMusicActive=S.track and S.track.custom==true or false;s.customTrackActive=s.playerMusicActive;s.myBeatsActive=S.track and S.track.myBeat==true or false;s.runtimePresetName=S.runtimePresetName;local paletteMode=tostring(Settings.get("ravePaletteMode")or"authored"):lower();
  if paletteMode=="authored" then
    -- Pass548: this is a FALLBACK palette only. Previously the profile palette
    -- unconditionally overwrote the seven Directors' chosen colors every frame.
    if s.paletteA==nil then s.paletteA=p.a end
    if s.paletteB==nil then s.paletteB=p.b end
    if s.paletteMix==nil then s.paletteMix=p.mix end
  end;s.showProfileName=p.name;s.performanceTier=S.performanceTier;s.performanceScale=tonumber(S.lastGovernorScale)or 1;s.performancePlan=Governor.qualityPlan and Governor.qualityPlan()or nil;s.playerMusicActive=S.track and S.track.custom==true or false;s.myBeatsActive=S.track and S.track.myBeat==true or false;s.worldTourTime=mt;s.worldTourSection=sectionNow.section
  local l=v.layout or{};s.beam=(tonumber(s.beam)or 1)*(tonumber(l.scale)or 1);s.environment=(tonumber(s.environment)or 1)*(tonumber(l.environment)or 1);s.fog=(tonumber(s.fog)or 1)*(tonumber(l.fog)or 1);s.scatter=(tonumber(s.scatter)or 1)*(tonumber(l.horizontal)or 1)
  local rp=S.runtimePreset;if rp then s.worldTourPreset=S.runtimePresetName;s.presetProjectionLanguage=rp.projectionLanguage;s.presetCloudLanguage=rp.cloudLanguage;s.presetFogLanguage=rp.fogLanguage;s.presetWaterLanguage=rp.waterLanguage;s.presetHierarchy=rp.hierarchy;s.beam=s.beam*(tonumber(rp.laserDensity)or 1);s.fixture=(tonumber(s.fixture)or 1)*(tonumber(rp.fixtureDensity)or 1);s.fog=s.fog*(tonumber(rp.fog)or 1);s.environment=s.environment*(tonumber(rp.environment)or 1)
    -- Venue modifiers never claim music/safety/event composition properties.
    -- Bass-floor, strobeGate and headlineBias now remain Director-owned.
  end
  for _,e in ipairs(W.visibleEvents(nil,s,clockAuthority))do if e.eventType~="primary_rig"and e.eventType~="show_effect"then applyEventToDirector(s,e,mt)end end
  -- 2.0.5 music-aware lighting direction. Macro section gives the rig its
  -- pacing; independent instrument/transient channels decide where energy is
  -- spent. This avoids continuous random motion and stops vocals/fake drops
  -- from receiving the same treatment as a real impact.
  local info=sectionNow;local sig=(type(Analyzer.signalAt)=="function"and Analyzer.signalAt(S.track,mt))or{}
  local section=tostring(info.section or s.phase or "unknown"):lower();local energy=clamp(sig.energy or s.energy or 0,0,1);local brightness=clamp(sig.brightness or s.brightness or 0,0,1)
  local kick=clamp(sig.kick or s.kick or 0,0,1);local bass=clamp(sig.bass or s.bassLine or s.bass or 0,0,1);local snare=clamp(sig.snare or s.snare or 0,0,1);local hat=clamp(sig.hat or s.hat or 0,0,1)
  local lead=clamp(sig.lead or s.lead or 0,0,1);local vocal=clamp(sig.vocal or s.vocal or 0,0,1);local riser=clamp(sig.riser or s.riser or 0,0,1);local impact=clamp(sig.impact or s.impact or 0,0,1);local fill=clamp(sig.fill or s.fill or 0,0,1);local density=clamp(sig.density or s.rhythmDensity or 0,0,1)
  -- Pass753: the original Analyzer can still return its unverified eight-slot
  -- labels before the shared Conductor sees them. Keep its raw provenance for
  -- QA, but NEVER let a made-up drop/breakdown pre-dim the entire show.
  s.directorProvisionalSectionCorrection753=nil
  s.directorProvisionalRawSection753=nil
  if ProvisionalSource753 then
    local safe,reason=ProvisionalSource753.section(section,S.analysis,mt,{
      track=S.track,director=W.effectiveDirector(Settings.get("raveDirector")),
      forced=info.forced==true,authored=s.livingAuthoredPriority==true or s.authoredOwnsMovement==true,
      manual=s.livingHardOff==true})
    if reason then
      s.directorProvisionalRawSection753=section
      s.directorProvisionalSectionCorrection753=reason
      section=safe
    end
  end
  -- Pass827: the one original-source Conductor owns verified musical chapters.
  -- World Tour still publishes detector evidence, but cannot independently
  -- recategorize the same source-time chapter after the Director committed it.
  local proofStart=tonumber(s.directorSharedSectionStart)
  local proofFinish=tonumber(s.directorSharedSectionFinish)
  local sourceTime=tonumber(s.time)
  local directorSource827=s.directorControlsResponse==true and
    s.directorSharedConductor==true and
    s.directorSharedSectionProof799=='verified_timecoded_form' and
    proofStart and proofFinish and mt>=proofStart and mt<proofFinish and
    sourceTime and math.abs(mt-sourceTime)<=.08 and
    tonumber(s.serial)==tonumber(S.serial)
  if directorSource827 then
    local verifiedSection=tostring(s.directorSharedSectionKind or ''):lower()
    if verifiedSection~='' then
      section=verifiedSection
      s.worldTourSectionAligned827=true
    end
  end
  s.musicAware=true;s.musicSection=section;s.energy=energy;s.brightness=brightness;s.kick=kick;s.bassLine=bass;s.snare=snare;s.hat=hat;s.lead=lead;s.vocal=vocal;s.riser=riser;s.impact=math.max(tonumber(s.impact)or 0,impact);s.fill=fill;s.rhythmDensity=density
  -- 2.0.18: consume the persistent Show Profile instead of merely displaying it.
  -- Venue classification remains unchanged; this is song identity/runtime authority.
  local profileAuthority847=directorSource827 and {
    directorOwnsRig=true,verifiedSection=section,
    verifiedStart=proofStart,verifiedFinish=proofFinish} or nil
  local pc=(Profiles and type(Profiles.runtimeControls)=="function")and
    Profiles.runtimeControls(S.profile,S.analysis,mt,sig,profileAuthority847)or nil
  if type(pc)=="table"then
    -- Pass847: defense in depth. Even if a legacy/custom plugin does not
    -- recognize the optional section authority, an AUTOMATIC Show Profile
    -- cannot rescale the shared Director's committed physical intensity.
    local generatedDirectorProfile=directorSource827 and not (S.profile and S.profile.mode=="custom")
    local arc=generatedDirectorProfile and 1 or clamp(tonumber(pc.intensityScale)or 1,.30,1.35)
    s.profileSectionAuthority847=directorSource827 and "verified_shared_director" or nil
    s.showProfileRuntime=true;s.showArcScale=arc;s.showNarrative=generatedDirectorProfile and section or pc.narrative;
    s.dropClass=generatedDirectorProfile and nil or pc.dropClass;
    s.dropType=generatedDirectorProfile and nil or pc.dropClass;
    s.profileDropMotionProgram=generatedDirectorProfile and nil or pc.dropMotionProgram;
    s.profileStructureProgram=generatedDirectorProfile and nil or pc.structureProgram;s.songProjectionLanguage=pc.songProjectionLanguage;s.songCloudLanguage=pc.songCloudLanguage;s.songFogLanguage=pc.songFogLanguage;s.songWaterLanguage=pc.songWaterLanguage;s.songPaletteOffset=pc.songPaletteOffset;s.songIdentity=pc.songIdentity
    s.structureTier=generatedDirectorProfile and 0 or (tonumber(pc.structureTier)or 0);
    s.reserveHeadline=not generatedDirectorProfile and pc.reserveHeadline==true
    s.profileMovementProgram=directorSource827 and nil or pc.movementProgram;
    s.profileLaserProgram=directorSource827 and nil or pc.laserProgram
    s.profileCloudLight=tonumber(pc.cloudLight)or 1;s.profileCloudPalette=tonumber(pc.cloudPalette)or 1
    s.profileWaterLight=tonumber(pc.waterLight)or 1;s.profileEnvSpill=tonumber(pc.envSpill)or 1
    s.profileEnvRim=tonumber(pc.envRim)or 1;s.profileEnvPools=tonumber(pc.envPools)or 1
    -- Publish persistent Show Profile authority under the exact names consumed by the renderers.
    s.cloudLightStrength=tonumber(pc.cloudLight)or 1;s.cloudPaletteStrength=tonumber(pc.cloudPalette)or 1
    s.cloudLocalReceiver=tonumber(pc.cloudLocalReceiver)or .82;s.cloudSearchlightScatter=tonumber(pc.cloudSearchlightScatter)or .74
    s.worldLightSpill=tonumber(pc.envSpill)or 1;s.worldLightRim=tonumber(pc.envRim)or 1;s.worldGroundPools=tonumber(pc.envPools)or 1
    s.reflectionStrength=tonumber(pc.envReflections)or .72;s.lightReceiverBudget=tonumber(pc.envReceiverBudget)or 24
    s.waterLightStrength=tonumber(pc.waterLight)or 1;s.waterReflectionStrength=tonumber(pc.waterReflection)or .78
    s.waterSheetReflection=tonumber(pc.waterSheetReflection)or .84;s.waterRippleResponse=tonumber(pc.waterRippleResponse)or .72
    s.waterHorizonGlow=tonumber(pc.waterHorizonGlow)or .58
    s.crowdSway=tonumber(pc.crowdSway)or .72;s.crowdJump=tonumber(pc.crowdJump)or .82;s.crowdWave=tonumber(pc.crowdWave)or .54
    s.crowdFreezeBeforeDrop=pc.crowdFreezeBeforeDrop~=false;s.crowdDropRelease=tonumber(pc.crowdDropRelease)or 1
    s.negativeSpace=math.max(tonumber(s.negativeSpace)or 0,
      generatedDirectorProfile and 0 or (tonumber(pc.plannedNegativeSpace)or 0))
    s.profileFogGround=tonumber(pc.fogGround)or 1;s.profileFogRolling=tonumber(pc.fogRolling)or 1
    s.profileFogPatches=tonumber(pc.fogPatches)or 1;s.profileFogLight=tonumber(pc.fogLight)or 1
    s.profileBassWaves=tonumber(pc.bassWaves)or 1;s.profileBassEnvironment=tonumber(pc.bassEnvironment)or 1
    s.fixture=(tonumber(s.fixture)or 1)*arc*((tonumber(pc.fixtureWash)or 1)*.34+(tonumber(pc.fixtureSpot)or 1)*.30+(tonumber(pc.fixtureUplight)or 1)*.18+(tonumber(pc.fixtureSearchlight)or 1)*.18)
    s.beam=(tonumber(s.beam)or 1)*arc*(tonumber(pc.fixtureBeam)or 1)*(tonumber(pc.fixtureLaser)or 1)
    s.environment=(tonumber(s.environment)or 1)*arc*(tonumber(pc.envSpill)or 1)
    s.floor=(tonumber(s.floor)or 1)*arc*(tonumber(pc.bassFloor)or 1)
    s.fog=(tonumber(s.fog)or 1)*(.72+.28*arc)*(tonumber(pc.fogLight)or 1)
    s.fx=(tonumber(s.fx)or 1)*(.76+.24*arc)
    local plannedBreath=generatedDirectorProfile and 0 or clamp(tonumber(pc.plannedNegativeSpace)or 0,0,1)
    if plannedBreath>0 then
      s.negativeSpace=math.max(tonumber(s.negativeSpace)or 0,plannedBreath*.62)
      s.beam=(tonumber(s.beam)or 1)*(1-plannedBreath*.46);s.fx=(tonumber(s.fx)or 1)*(1-plannedBreath*.34)
      s.fixture=(tonumber(s.fixture)or 1)*(1-plannedBreath*.24)
    end
    if not s.directorControlsResponse and pc.movementProgram and tostring(pc.movementProgram)~="" and (tonumber(s.preDrop)or 0)<.34 then s.lightingMotionProgram=pc.movementProgram end
    if not directorSource827 and pc.laserProgram and (not s.laserProgram1 or tostring(s.laserProgram1)=="" or tostring(s.laserProgram1)=="auto") then s.laserProgram1=pc.laserProgram end
  end
  -- 2.0.35 shared stagecraft: whole-song narrative, deterministic motif memory,
  -- camera-aware composition, coherent projection receivers, fog sculpting and
  -- musical structure assembly all consume the same analyzed song state.
  if Stagecraft and type(Stagecraft.apply)=="function" then
    s=Stagecraft.apply(s,{songId=S.songId,profile=S.profile,analysis=S.analysis,time=mt,signal=sig,track=S.track}) or s
  end
  -- Pass85: a fake-drop section contains the substring "drop", but must not
  -- enter any real payoff branches *before* final bus arbitration.
  local dropClass=tostring(s.dropClass or s.dropType or ""):lower()
  local fakeSection=(section=="fake_drop" or section=="fake" or section:find("fake_drop",1,true)~=nil
      or dropClass=="fake_drop" or dropClass=="fake" or sig.isFake==true
      or (tonumber(sig.fakeDropConfidence)or 0)>(tonumber(sig.realDropConfidence)or 0)+.04)
  if fakeSection then s.fakeDrop=true end
  -- dev.42: PRE_DROP contains the substring "drop", but anticipation must never
  -- enter the real-payoff branch. Classify it before generic DROP substring logic.
  local preDropSection=(section=="pre_drop" or section=="predrop" or section=="pre-drop"
    or section:find("pre_drop",1,true)~=nil or section:find("pre-drop",1,true)~=nil)
  local realSection=(section=="drop" or section=="climax" or section:find("drop",1,true)~=nil)
    and not preDropSection and not s.fakeDrop
  -- Pass827: the World Tour venue/profile and authenticated events above
  -- already contribute to the scene. The following legacy musical section
  -- branch was a SECOND author of whole-rig speed, head poses, bank light and
  -- flash levels on every snare/kick, even when Director Control was selected.
  -- Retain its source description, but do not let it overwrite the active
  -- Director's physical buses. Only genuine blackouts/fake-drop withholding
  -- and explicit DJ handoffs may still override later in this function.
  local physicalOwner827=s.directorControlsResponse==true
  local fix827,beam827,fog827,floor827,env827,fx827,scatter827,move827,
    strobe827,white827,accent827,hold827,release827,laser827,focus827
  if physicalOwner827 then
    fix827,beam827,fog827,floor827,env827,fx827,scatter827,move827,
    strobe827,white827,accent827,hold827,release827,laser827,focus827=
    s.fixture,s.beam,s.fog,s.floor,s.environment,s.fx,s.scatter,s.move,
    s.strobeGate,s.whiteAccent,s.accentLevel,s.poseHoldBeats,
    s.poseReleaseThreshold,s.laserProgram1,s.focusRole
  end
  local sectionU=clamp((mt-(tonumber(info.sectionStart)or mt))/math.max(.001,(tonumber(info.sectionFinish)or(mt+1))-(tonumber(info.sectionStart)or mt)),0,1)
  if section=="breakdown" or section=="bridge" then
    -- A breakdown is not an empty stage or a washed-out miniature drop:
    -- keep colored environmental haze/silhouettes and slow geometric sheets,
    -- retire floor/strobe accents and give vocals explicit visual space.
    s.move=(tonumber(s.move)or 1)*(.54+.16*lead);s.fixture=(tonumber(s.fixture)or 1)*(.76+.14*vocal);s.strobeGate=(tonumber(s.strobeGate)or 1)*(.18+.22*impact)
    s.fog=(tonumber(s.fog)or 1)*1.12;s.environment=(tonumber(s.environment)or 1)*1.08
    s.floor=(tonumber(s.floor)or 1)*.78;s.negativeSpace=math.max(tonumber(s.negativeSpace)or 0,.40)
    if not s.directorControlsResponse then s.lightingMotionProgram="slow_breathing_sheet" end
  elseif section=="build" or section:find("build",1,true) then
    local tighten=.72+.52*sectionU+.34*riser+.16*density;s.move=(tonumber(s.move)or 1)*tighten;s.beam=(tonumber(s.beam)or 1)*(.82+.22*sectionU+.12*brightness);s.strobeGate=(tonumber(s.strobeGate)or 1)*(.42+.26*sectionU)
    -- Build = visible increasing aperture/height with temporary floor/world
    -- reserve, not an early white strobe or unchanged steady searchlights.
    s.floor=(tonumber(s.floor)or 1)*(.68+.28*sectionU)
    s.environment=(tonumber(s.environment)or 1)*(.78+.24*sectionU)
    s.fog=(tonumber(s.fog)or 1)*(.92+.12*sectionU)
    if not s.directorControlsResponse then s.lightingMotionProgram=(sectionU>.68)and"rising_opposed_fans"or"staged_fan_sheet" end
  elseif realSection and not s.fakeDrop then
    local hit=math.max(kick,snare,impact,tonumber(s.dropEvent)or 0)
    if s.fakeDrop then hit=hit*.16 end
    s.accentLevel=math.max(tonumber(s.accentLevel)or 0,hit);s.beam=(tonumber(s.beam)or 1)*(.76+.40*hit+.10*bass);s.floor=(tonumber(s.floor)or 1)*(.78+.42*kick+.18*bass);s.strobeGate=(tonumber(s.strobeGate)or 1)*(.20+.80*hit)
  else
    s.move=(tonumber(s.move)or 1)*(.70+.22*lead+.14*hat+.20*fill+.18*density);s.floor=(tonumber(s.floor)or 1)*(.82+.28*bass+.16*kick)
  end
  -- Semantic drop language. These modifiers are intentionally different
  -- production choices rather than another global "more intensity" multiplier.
  if realSection and not s.fakeDrop then
    local dc=tostring(s.dropClass or"bass_drop")
    if dc=="bass_drop"then
      s.floor=(tonumber(s.floor)or 1)*1.18;s.environment=(tonumber(s.environment)or 1)*1.10;s.move=(tonumber(s.move)or 1)*.94;s.dropMotionLanguage="low_impact_release"
    elseif dc=="melodic_release"then
      s.fixture=(tonumber(s.fixture)or 1)*1.14;s.beam=(tonumber(s.beam)or 1)*1.10;s.strobeGate=(tonumber(s.strobeGate)or 1)*.72;s.dropMotionLanguage="wide_melodic_release"
    elseif dc=="trance_euphoric"then
      s.fixture=(tonumber(s.fixture)or 1)*1.16;s.environment=(tonumber(s.environment)or 1)*1.16;s.fog=(tonumber(s.fog)or 1)*1.08;s.strobeGate=(tonumber(s.strobeGate)or 1)*.58;s.dropMotionLanguage="euphoric_orbit_release";s.profileCloudLight=(tonumber(s.profileCloudLight)or 1)*1.18
    elseif dc=="halftime_drop"then
      s.floor=(tonumber(s.floor)or 1)*1.22;s.beam=(tonumber(s.beam)or 1)*1.06;s.move=(tonumber(s.move)or 1)*.70;s.poseHoldBeats=math.max(tonumber(s.poseHoldBeats)or 0,1.6);s.dropMotionLanguage="halftime_slam"
    elseif dc=="vocal_release"then
      s.fixture=(tonumber(s.fixture)or 1)*1.12;s.environment=(tonumber(s.environment)or 1)*1.12;s.strobeGate=(tonumber(s.strobeGate)or 1)*.32;s.negativeSpace=math.max(tonumber(s.negativeSpace)or 0,.18);s.dropMotionLanguage="vocal_bloom"
    elseif dc=="hardstyle_kick_switch"then
      s.floor=(tonumber(s.floor)or 1)*1.30;s.beam=(tonumber(s.beam)or 1)*1.16;s.move=(tonumber(s.move)or 1)*1.24;s.strobeGate=(tonumber(s.strobeGate)or 1)*.78;s.dropMotionLanguage="kick_switch_pillars"
    elseif dc=="dnb_doubletime_drop"then
      s.move=(tonumber(s.move)or 1)*1.34;s.fixture=(tonumber(s.fixture)or 1)*1.12;s.beam=(tonumber(s.beam)or 1)*1.08;s.strobeGate=(tonumber(s.strobeGate)or 1)*.70;s.dropMotionLanguage="doubletime_ceiling_chase"
    elseif dc=="techno_percussion_drop"then
      s.move=(tonumber(s.move)or 1)*1.14;s.fixture=(tonumber(s.fixture)or 1)*.96;s.floor=(tonumber(s.floor)or 1)*1.12;s.strobeGate=(tonumber(s.strobeGate)or 1)*.52;s.dropMotionLanguage="percussion_grid"
    elseif dc=="dubstep_redrop"then
      s.floor=(tonumber(s.floor)or 1)*1.28;s.fx=(tonumber(s.fx)or 1)*1.18;s.beam=(tonumber(s.beam)or 1)*1.10;s.move=(tonumber(s.move)or 1)*.84;s.dropMotionLanguage="redrop_cube_slam"
    elseif dc=="euphoric_vocal_chorus"then
      s.fixture=(tonumber(s.fixture)or 1)*1.18;s.environment=(tonumber(s.environment)or 1)*1.22;s.fog=(tonumber(s.fog)or 1)*1.08;s.strobeGate=(tonumber(s.strobeGate)or 1)*.28;s.dropMotionLanguage="vocal_fan_bloom"
    elseif dc=="ambient_release"then
      s.beam=(tonumber(s.beam)or 1)*.66;s.fixture=(tonumber(s.fixture)or 1)*.72;s.environment=(tonumber(s.environment)or 1)*1.14;s.fog=(tonumber(s.fog)or 1)*1.18;s.strobeGate=0;s.dropMotionLanguage="ambient_water_release"
    elseif dc=="minimal_drop"then
      s.beam=(tonumber(s.beam)or 1)*.82;s.fixture=(tonumber(s.fixture)or 1)*.86;s.strobeGate=(tonumber(s.strobeGate)or 1)*.40;s.negativeSpace=math.max(tonumber(s.negativeSpace)or 0,.34);s.dropMotionLanguage="minimal_precision"
    end
    if pc and pc.dropMotionProgram and not s.fakeDrop then s.dropMotionLanguage=pc.dropMotionProgram end
    if s.reserveHeadline then
      s.headlineBias=(tonumber(s.headlineBias)or 1)*1.18;s.whiteAccent=math.max(tonumber(s.whiteAccent)or 0,.18);s.finalDropRelease=true
    end
  end
  -- Vocals get readable breathing room; brightness may lift colour/white detail
  -- but never forces a strobe. Fake drops intentionally keep the payoff withheld.
  s.strobeGate=(tonumber(s.strobeGate)or 1)*(1-.68*vocal);s.whiteAccent=math.max(tonumber(s.whiteAccent)or 0,brightness*.10+impact*.16)
  if s.fakeDrop then s.strobeGate=(tonumber(s.strobeGate)or 0)*.18;s.beam=(tonumber(s.beam)or 1)*.52;s.fx=(tonumber(s.fx)or 1)*.45 end

  -- 2.0.5 final motor program. World Tour owns the authoritative section and
  -- fake-drop decision, so finalize moving-head cadence here after event cues
  -- have been applied. Breakdowns/vocals deliberately hold composed poses;
  -- builds tighten toward the transition; real impacts release rapidly; fake
  -- drops refuse the payoff and keep a long suspense pose.
  local poseHold=tonumber(s.poseHoldBeats)or 1.5
  if section=="breakdown" then poseHold=4
  elseif section=="intro" or section=="outro" then poseHold=2.5
  elseif section=="build" or section:find("build",1,true) then poseHold=4-3.35*math.max(riser,density,sectionU)
  elseif realSection and not s.fakeDrop then poseHold=1-.45*math.max(kick,snare,impact) end
  poseHold=clamp(poseHold+vocal*.80,.5,4)
  if s.fakeDrop then poseHold=math.max(poseHold,2.5) end
  s.poseHoldBeats=poseHold
  s.poseReleaseThreshold=s.fakeDrop and .90 or clamp(.72-.18*impact+.12*vocal,.48,.84)
  s.negativeSpace=clamp(math.max(tonumber(s.negativeSpace)or 0,(section=="breakdown" and .58 or 0)+vocal*.24-density*.10),0,.72)
  if physicalOwner827 then
    -- Do not defeat a true authored hard-dark or a verified fake-drop reserve.
    -- Ordinary hit/hat/fill changes are informational and may still feed the
    -- sparse eight-lane accent system, but not the whole physical rig.
    s.move,s.strobeGate,s.whiteAccent,s.accentLevel,s.poseHoldBeats,
      s.poseReleaseThreshold,s.laserProgram1,s.focusRole=
      move827,strobe827,white827,accent827,hold827,release827,laser827,focus827
    if s.fakeDrop~=true and (tonumber(s.blackout)or 0)<.68 then
      s.fixture,s.beam,s.fog,s.floor,s.environment,s.fx,s.scatter=
        fix827,beam827,fog827,floor827,env827,fx827,scatter827
    end
    s.worldTourPhysicalOwner827='director_retained'
  end
  local tr=RaveMusic.transitionState and RaveMusic.transitionState()or nil;if tr and tr.active then local mix=clamp(tr.mix or 0,0,1);local ts=FinaleTransition.transitionState(tr,W.effectiveDirector(Settings.get("raveDirector")),S.profile,S.incomingProfile);s.djTransition=true;s.djTransitionMix=mix;s.djTransitionStyle=tr.style or tr.mode;s.djBpmDelta=tr.bpmDelta;s.djEnergyDelta=tr.energyDelta
    s.djOutgoingAuthority=ts.outgoingAuthority;s.djIncomingAuthority=ts.incomingAuthority;s.djEqHandoff=math.max(tonumber(s.djEqHandoff)or 0,tonumber(ts.eqHandoff)or 0);s.motifTease=math.max(tonumber(s.motifTease)or 0,tonumber(ts.motifTease)or 0);s.transitionFogBlend=ts.fogBlend;s.transitionEnergyIntent=ts.energyIntent;s.transitionPaletteStrategy=ts.paletteStrategy;s.transitionFocalBridge=ts.focalBridge;s.transitionMotifCarry=ts.motifCarry;s.transitionContrastBridge=ts.contrastBridge
    s.structureAssemblyEnabled=1;s.structureAssemblyProgress=math.max(tonumber(s.structureAssemblyProgress)or 0,tonumber(ts.structureAssemble)or 0);s.structureAssemblyMode="transition_swap"
    if mix<.34 then s.focusRole="wash";s.laserProgram1=s.laserProgram1 or"volumetric_light_curtain";s.fog=(tonumber(s.fog)or 1)*(1+.10*mix)
    elseif mix<.72 then s.focusRole="laser_projector";s.laserProgram1="rave_portal";s.beam=(tonumber(s.beam)or 1)*(1+.18*mix);s.move=(tonumber(s.move)or 1)*(1+.12*mix)
    else s.focusRole="searchlight";if tostring(tr.style or"")=="slam"then s.laserProgram1="sky_choreography"end;s.whiteAccent=math.max(tonumber(s.whiteAccent)or 0,(mix-.70)*.75)end
  end

  -- 2.0.30: deepen personality/palette/time/material/accessibility/battle policy after
  -- all musical/event decisions are known, so safety caps and user choices stay authoritative.
  if Advanced and type(Advanced.apply)=="function" then s=Advanced.apply(s,W.effectiveDirector(Settings.get("raveDirector")),{battle=S.battle,transition=tr,serial=S.serial}) end

  -- 2.0.49 grand creative planner. This reasons across the next 64 bars,
  -- assigns fixture roles, contrast/palette/environment intent, structure
  -- transformations, transition/finale strategy, show memory and self-evaluation.
  -- It runs before the 2.0.48 per-frame creative composer and the 2.0.47 safety
  -- arbiter, so long-horizon intent can become concrete choreography without
  -- weakening blackout/user authority.
  if GrandPlanner and type(GrandPlanner.apply)=="function" then
    s=GrandPlanner.apply(s,{serial=S.serial,songId=S.songId,time=mt,section=section,timeline=info,analysis=S.analysis,profile=S.profile,track=S.track,director=W.effectiveDirector(Settings.get("raveDirector")),battle=S.battle,transition=tr,venue=v}) or s
  end

  -- 2.0.50 whole-set narrative and perception layer. SetPlanner prevents
  -- consecutive songs from spending the same big ideas; Perception2050 turns
  -- the long-horizon plan into predictive scene/fixture/path/camera/material
  -- decisions; StructureMachine gives premium architecture persistent physical
  -- state; PerceptualLOD trims low-value work before visible headline content.
  local cameraIntent=tostring(s.cameraCompositionIntent or "world")
  local common2050={serial=S.serial,songId=S.songId,time=mt,section=section,timeline=info,analysis=S.analysis,profile=S.profile,track=S.track,director=W.effectiveDirector(Settings.get("raveDirector")),battle=S.battle,transition=tr,venue=v,cameraIntent=cameraIntent}
  if SetPlanner and type(SetPlanner.apply)=="function" then s=SetPlanner.apply(s,common2050) or s end
  if Perception2050 and type(Perception2050.apply)=="function" then s=Perception2050.apply(s,common2050) or s end
  if StructureMachine and type(StructureMachine.apply)=="function" then s=StructureMachine.apply(s,common2050) or s end
  if PerceptualLOD and type(PerceptualLOD.apply)=="function" then s=PerceptualLOD.apply(s,common2050) or s end

  -- Pass222 cached musical narrative planner. It adds section/repetition identity,
  -- stable Song DNA/Visual Thesis, motif/reveal memory and bounded candidate
  -- scoring. It only biases the existing grand-plan topology/motion before the
  -- proven creative/safety/execution stages consume it.
  if NarrativePlanner and type(NarrativePlanner.apply)=="function" then
    s=NarrativePlanner.apply(s,common2050) or s
  end

  -- 2.0.48 creative Director stage. This is allowed to brighten/dim existing
  -- buses, rotate fixture-bank roles and design multi-point focal compositions.
  -- It runs after musical/venue/profile/transient logic so it can reason about the
  -- complete show, but before the 2.0.47 safety arbiter so hard blackouts and
  -- withheld-payoff rules remain authoritative.
  if CreativeLighting and type(CreativeLighting.apply)=="function" then
    s=CreativeLighting.apply(s,{serial=S.serial,time=mt,battle=S.battle,transition=tr,venue=v,profile=S.profile}) or s
  end

  -- 2.0.47/2.0.48 final safety arbitration: after the creative planner has
  -- composed the look, decide what is still permitted this frame. An expired
  -- event can never remain visible merely because an earlier layer omitted a zero.
  if LightingBrain and type(LightingBrain.apply)=="function" then
    s=LightingBrain.apply(s,{serial=S.serial,time=mt,battle=S.battle,transition=tr,venue=v,profile=S.profile}) or s
  end
  -- Shared music/show bus wins LAST. All seven styles use this one judgement,
  -- including AUTO ordinary laser and premium architecture OFF permissions.
  local qualifiedClock485=clockAuthority=='source' and s.track==S.track and s.serial==S.serial and
      type(s.time)=='number' and math.abs(s.time-mt)<=.08
  if SharedConductor and type(SharedConductor.apply)=="function" then s=SharedConductor.apply(s,{serial=S.serial,songId=S.songId,time=mt,section=section,timeline=info,
    analysis=S.analysis,profile=S.profile,track=S.track,
    sourceClock485=qualifiedClock485,
    director=W.effectiveDirector(Settings.get("raveDirector")),transition=tr,venue=v}) or s end

  -- Pass520: source-time, phrase-stable AUTO movement with user-owned
  -- movement and global hard OFF always winning. The unchanged motor/slew
  -- limiter still owns the actual movement, not this composer.
  if PhraseMotion520 and type(PhraseMotion520.apply)=='function' then
    local ok,out=pcall(PhraseMotion520.apply,s,{songId=S.songId,time=mt,
      sourceClock485=qualifiedClock485,get=Settings.get,
      director=W.effectiveDirector(Settings.get('raveDirector')),
      sectionStart=info.sectionStart,sectionFinish=info.sectionFinish,
      barSeconds=S.analysis and S.analysis.barSeconds})
    if ok and type(out)=='table' then s=out end
  end

  -- Pass528: section-stable rig cohort and explicit source-annotated solo.
  if RigParticipation528 and type(RigParticipation528.apply)=='function' then
    s=RigParticipation528.apply(s) or s
  end
  if Melodic528 and type(Melodic528.apply)=='function' then
    s=Melodic528.apply(s,{time=mt,songId=S.songId,analysis=S.analysis,
      barSeconds=S.analysis and S.analysis.barSeconds,
      director=W.effectiveDirector(Settings.get('raveDirector'))}) or s
  end

  -- Measured second/third musical layers never invent instrument/solo facts.
  if Spectral528 and type(Spectral528.apply)=='function' then
    s=Spectral528.apply(s,{time=mt,track=S.track,analysis=S.analysis,
       director=W.effectiveDirector(Settings.get('raveDirector'))}) or s
  end

  -- Pass530: independent 0.25s source-measured harmonic-register contours;
  -- strictly source-clock and downstream motor, no new shutter authority.
  if SourceVoice530 and type(SourceVoice530.apply)=='function' then
    s=SourceVoice530.apply(s,{time=mt,track=S.track,analysis=S.analysis,
      director=W.effectiveDirector(Settings.get('raveDirector'))}) or s
  end

  -- Pass529: real song-specific 8-bar chapter score. Measured evidence is
  -- descriptive, manual/blackout ownership remains with the existing systems.
  if LayeredThesis529 and type(LayeredThesis529.apply)=='function' then
    s=LayeredThesis529.apply(s,{time=mt,track=S.track,analysis=S.analysis,
      director=W.effectiveDirector(Settings.get('raveDirector'))}) or s
  end

  -- Living Lightshow: phrase-level composition AFTER shared safety arbitration,
  -- BEFORE retained structure performance. No new fixtures or event identities.
  if LivingLightshow and type(LivingLightshow.apply)=="function" then
    s=LivingLightshow.apply(s,{serial=S.serial,songId=S.songId,time=mt,section=section,
      timeline=info,analysis=S.analysis,profile=S.profile,transition=tr,
      incomingProfile=S.incomingProfile,
      director=W.effectiveDirector(Settings.get("raveDirector")),settings=Settings,
      track=S.track,signalAt=Analyzer.signalAt,
      spectrumAt=AudioFeatures and AudioFeatures.spectrumAt}) or s
  end

  -- Pass476 song lighting thesis can pick ONE song-specific major program,
  -- but only if the shared musical/safety conductor already authorized a
  -- genuine structure cue. It cannot start or extend a 10-second lease.
  if LightingThesis476 and type(LightingThesis476.commitStructure)=='function' then
    s=LightingThesis476.commitStructure(s,{profile=S.profile}) or s
  end

  -- Pass88: a structure's PERFORMANCE lease is separate from the Director's
  -- per-phrase proposal. Final shared musical blackout still has absolute
  -- priority; StateMachine then follows the retained performance identity.
  if StructurePerformance and type(StructurePerformance.apply)=="function" then
    s=StructurePerformance.apply(s,{serial=S.serial,songId=S.songId,map=stableGameplayMap(),
      worldScope=S._structureIslandScopes[stableGameplayMap()],
      worldClock=S.structureMusicClock or S.worldClock,time=mt,section=section,timeline=info,analysis=S.analysis,profile=S.profile,track=S.track,transition=tr}) or s
    if LivingStructureScore and type(LivingStructureScore.apply)=="function" then
      s=LivingStructureScore.apply(s) or s
    end
    S.lastLivingComposition=s.livingShow and {phrase=s.livingPhrase,section=s.livingSection,
      motif=s.livingMotif,gesture=s.livingGesture,half=s.livingGestureHalf,
      phraseDirection=s.livingPhraseDirection,
      audioReturnPhrase=s.livingAudioReturnPhrase,
      audioReturnConfidence=s.livingAudioReturnConfidence,
      audioPatternSource=s.livingAudioPatternSource,
      layerShares=s.livingLayerShares,transitionState=s.livingTransitionState,
      incomingVisualLanguage=s.livingIncomingVisualLanguage,
      grammar=s.livingLaserGrammar,cloudMotion=s.livingCloudMotion,
      previousGrammar=s.livingPreviousLaserGrammar,grammarBlend=s.livingGrammarBlend,
      previousReserveDescent=s.livingPreviousReserveDescent,
      reservedGrammar=s.livingReservedGrammar,reserveDescent=s.livingReserveDescent,
      finaleDevelopment=s.livingFinaleDevelopment,
      structureOuter=s.livingStructureOuter,structureInner=s.livingStructureInner,
      structureScoreIntent=s.livingStructureScoreIntent,structureScoreOuter=s.livingStructureScoreOuter,
      structureScoreCore=s.livingStructureScoreCore,structureScoreTravel=s.livingStructureScoreTravel,
      structureScoreAccent=s.livingStructureScoreAccent,structureScoreLease=s.livingStructureScoreLease,
      structureProgram=s.laserStructureProgram,structureLease=s.structurePerformanceId,
      conductorLaserGate=s.laserBusGate,authored=s.livingAuthoredPriority,
      transitionMix=s.livingDJBridge,reason=s.livingReason} or nil
    S.lastStructurePerformance=s.structurePerformanceId and {
      id=s.structurePerformanceId,stage=s.structurePerformanceStage,reason=s.structurePerformanceReason,
      age=s.structurePerformanceAge,minimum=s.structurePerformanceMinimum,
      preferred=s.structurePerformancePreferred,maximum=s.structurePerformanceMaximum,
      opticalStart=s.structurePerformanceStartedAt,opticalDeadline=s.structurePerformanceOpticalDeadline,
      fadeSeconds=s.structurePerformanceFadeSeconds,cueNumber=s.structurePerformanceCueNumber,
      mode=s.laserDirectorMode,songSerial=s.structurePerformanceSongSerial,
      program=s.laserStructureProgram,map=stableGameplayMap(),worldScope=S._structureIslandScopes[stableGameplayMap()]} or nil
    if StructureMachine and type(StructureMachine.apply)=="function" then
      s=StructureMachine.apply(s,{serial=S.serial,time=mt,worldClock=S.structureMusicClock or S.worldClock,map=stableGameplayMap()}) or s
    end
  end

  -- dev.42 / Pass99 recovery: retained premium-structure performance is applied
  -- after the earlier musical-section envelope. A structure that began during a
  -- drop/climax can therefore carry a stronger intensity/motor value into the
  -- next BREAKDOWN unless WorldTour reasserts the final section grammar here.
  -- Keep the installation/lease/world anchor alive as a subdued silhouette, but
  -- never allow breakdown presentation to inherit drop/climax brightness or
  -- motion. This is intentionally a final presentation clamp, not a timer/lease
  -- rewrite, and does not change normal BUILD/PRE_DROP/DROP/CLIMAX authority.
  if section=="breakdown" then
    if tonumber(s.laserStructureIntensity) then
      s.laserStructureIntensity=math.min(tonumber(s.laserStructureIntensity),.78)
    end
    if tonumber(s.laserStructureMotionAmount) then
      s.laserStructureMotionAmount=math.min(tonumber(s.laserStructureMotionAmount),.72)
    end
    if tonumber(s.laserDirectorGate) then
      s.laserDirectorGate=math.min(tonumber(s.laserDirectorGate),.58)
    end
  end

  -- Pass223: map-independent musical intent is decomposed onto the *existing*
  -- world-owned physical rig. The renderer still owns canonical landmark
  -- resolution, visibility, collision, and the actual world-space endpoints.
  -- Do this before Pass221 tracking so focal topology changes use PREPOSITION.
  if WorldDecomposer and type(WorldDecomposer.apply)=="function" then
    s=WorldDecomposer.apply(s,{serial=S.serial,songId=S.songId,time=mt,
      map=stableGameplayMap(),venue=v,section=section,
      cameraIntent=cameraIntent}) or s
  end

  -- Pass226 final AUTO light-mix budget: protect material contrast by
  -- ducking competing floor/environment receivers, never the coherent beams.
  -- Do this AFTER manual/safety/venue planning and BEFORE execution tracking.
  if PhotometricMixer and type(PhotometricMixer.apply)=="function" then
    s=PhotometricMixer.apply(s,{section=section,venueKind=v.kind}) or s
  end

  -- Pass221 execution foundation: final resolved show intent is tracked above
  -- map scope. It never invents artistic cues; it preserves property ownership,
  -- phases fixture groups independently and hides focal target repositioning.
  if ExecutionFoundation and type(ExecutionFoundation.apply)=="function" then
    s=ExecutionFoundation.apply(s,{serial=S.serial,songId=S.songId,time=mt,map=stableGameplayMap(),section=section,timeline=info,transition=tr}) or s
  end

  -- Pass408 six selected show improvements. This changes presentation only;
  -- no cue timing, map fixture leases, settings, clouds or original music.
  -- Apply after final safety/execution so hard OFF/blackout remain authoritative.
  if ConcertPolish409 and type(ConcertPolish409.apply)=="function" then
    s=ConcertPolish409.apply(s,{section=section,time=mt,director=W.effectiveDirector(Settings.get("raveDirector")),venue=v}) or s
  elseif ConcertPolish408 and type(ConcertPolish408.apply)=="function" then
    s=ConcertPolish408.apply(s,{section=section,time=mt,director=W.effectiveDirector(Settings.get("raveDirector")),venue=v}) or s
  end

  -- Pass535: ONE shared measured whole-song stagecraft motif is rendered
  -- by the EXISTING monument lease, gobo projector and fog sculptor. This
  -- commits only bounded mechanical/pattern-motion geometry, after show
  -- permissions and user ownership, before the final engine/render stage.
  -- It NEVER issues a new structure cue, opens optics or changes brightness.
  if Stagecraft535 and type(Stagecraft535.apply)=='function' then
    s=Stagecraft535.apply(s,{time=mt,track=S.track,profile=S.profile,
      section=section,director=W.effectiveDirector(Settings.get('raveDirector'))}) or s
  end

  -- Pass540: physical geometry-only staging after source proof, manual
  -- authority and existing lease selection. Existing cloud/environment optics
  -- retain full control over emissive intensity, palette, alpha and safety.
  if StageWorld540 and type(StageWorld540.apply)=='function' then
    s=StageWorld540.apply(s,{time=mt,track=S.track,profile=S.profile,
      section=section,director=W.effectiveDirector(Settings.get('raveDirector'))}) or s
  end
  -- Pass134 bounce-only guests. Use the authoritative analyzed beat grid,
  -- including any track-specific timing offset, rather than guessed renderer
  -- time. No arm, head, leg or dance pose is ever selected by show direction.
  local preDropBlackout=clamp(s.lightingPreDropBlackout or s.preDrop or 0,0,1)
  local freeze=s.fakeDrop==true or ((s.crowdFreezeBeforeDrop~=false) and preDropBlackout>.58)
  local beatClock=mt*((tonumber(S.track and S.track.bpm)or 120)/60)
  s.beatPhase=(tonumber(info.beatPhase)or (beatClock%1))%1
  s.beatIndex=tonumber(info.beatIndex)or math.floor(beatClock)
  s.crowdDanceMode="bounce_only" -- retained name for old renderer API hosts
  s.crowdDanceFreeze=freeze
  local crowdScale=(section=="breakdown" and(tonumber(s.crowdSway)or .72))
    or (realSection and(tonumber(s.crowdJump)or .82)*(tonumber(s.crowdDropRelease)or 1))or 1
  s.crowdDanceEnergy=clamp((energy*.38+density*.20+kick*.18+impact*.24)*crowdScale,0,1.4)
  if RaveNpcRender and type(RaveNpcRender.setDanceState)=="function" then pcall(RaveNpcRender.setDanceState,s) end
  -- Pass522: after all seven creative personalities and manual ownership
  -- arbiters, choose a genuinely compatible full-vocabulary laser program.
  -- The saved MIXED value has Director control, legacy AUTO maps here as well.
  if _catalogOk and DirectorLaserCatalog522 and type(DirectorLaserCatalog522.apply)=='function' then
    local ok,out=pcall(DirectorLaserCatalog522.apply,s,{time=mt,songId=S.songId,track=S.track,
      director=W.effectiveDirector(Settings.get('raveDirector')),
      mode=Settings.get('raveLaserPattern'),
      barSeconds=S.analysis and S.analysis.barSeconds})
    if ok and type(out)=='table' then s=out end
  end
  -- Pass522: source-audio energy & verified release timing can REQUEST one
  -- selective pre-drop accent or existing audience-blinder hit. It does not
  -- create a blackout, open a shutter or create any new fixture.
  if _energyOk and DirectorEnergyCue522 and type(DirectorEnergyCue522.apply)=='function' then
    s=DirectorEnergyCue522.apply(s,S.track,S.analysis,mt,{
      director=W.effectiveDirector(Settings.get('raveDirector')),
      flashSafety=Settings.get('raveFlashSafety')}) or s
  end
  -- Shared renderer builds the 128-bar source plan AFTER WorldTour enriches;
  -- carry only the preloaded, source-owned routing function across this seam.
  -- Dev488: compile once per recording / analysis revision / personality.
  -- This is a descriptive treatment, not a second musical or shutter clock.
  s.directorProduction488=nil
  S.musicAnalysis527=nil
  if clockAuthority=='source' and s.track==S.track and s.serial==S.serial and
     type(s.time)=='number' and math.abs(s.time-mt)<=.08 then
    local ok,production=pcall(V.require,'DirectorProduction488')
    if ok and type(production)=='table' then
      local director=W.effectiveDirector(Settings.get('raveDirector'))
      local success,err,source527=pcall(production.attach,s,S.track,S.analysis,director,mt,Settings.get)
      if not success then s.directorProduction488=nil;S.production488Error=tostring(err)
      elseif s.directorProduction488 and source527 then
        S.musicAnalysis527={source=source527,serial=s.serial,showId=S.track.show or S.track.file or S.track.id,time=mt,director=director}
      end
    end
  end
  s.directorFestival50Module755=Festival50Score755
  -- Read-only outcome of the actual completed seven-Director pipeline,
  -- not a duplicated/imagined lighting plan. Developer QA can compare it
  -- directly to what the native frame rendered at this source time.
  local audit=s.directorAudibleJudgement519 or{}
  local movement=s.directorMotionScore520 or{}
  -- Read-only production-state evidence, never a second source-clock writer.
  -- Retained solely for explicit developer native QA; no player UI is added.
  local sourceVoice=s.directorSourceVoiceCue530
  local proof=s.directorSourceVoiceInfo530
  local sourceVoices={}
  for i,v in ipairs(sourceVoice and sourceVoice.voices or {}) do
    if i>3 then break end
    sourceVoices[#sourceVoices+1]={register=v.register,bank=v.bank,
      pitchCandidate=v.pitch,confidence=v.confidence,start=v.start,finish=v.finish}
  end
  local reprise=sourceVoice and sourceVoice.repriseScore531
  S.latestSourceVoiceAudit530={songId=S.songId,sourceTime=mt,
    matchedOriginal=proof~=nil,originalId=proof and proof.id,
    exactIdentity=proof and proof.verification,
    active=sourceVoice and sourceVoice.active==true or false,
    sourceVoiceCount=#sourceVoices,voices=sourceVoices,
    phrase531=reprise and {sceneIndex=reprise.sceneIndex,
      motifId=reprise.motifId,returnCandidate=reprise.recurrenceCandidate,
      confidence=reprise.recurrenceConfidence,figure=reprise.figure,
      story=reprise.story,sourceTime=reprise.sourceTime} or nil,
    -- Read-only live evidence from the real motion path. No player editing UI.
    voicePhrases532=sourceVoice and sourceVoice.voicePhraseScore532 and
      {count=sourceVoice.voicePhraseScore532.count,
       style=sourceVoice.voicePhraseScore532.style,
       layers=sourceVoice.voicePhraseScore532.layers,
       sourceClock=sourceVoice.voicePhraseScore532.sourceClock} or nil,
    -- Read-only source-clock show planning; actual output is still owned by
    -- CinematicAtmos motor and its final visibility/safety chain.
    ensemble533=sourceVoice and sourceVoice.fullSongEnsembleScore533 and
     {sceneIndex=sourceVoice.fullSongEnsembleScore533.sceneIndex,
      visualAct=sourceVoice.fullSongEnsembleScore533.visualAct,
      sourceTime=sourceVoice.fullSongEnsembleScore533.sourceTime,
      story=sourceVoice.fullSongEnsembleScore533.story,
      lead=sourceVoice.fullSongEnsembleScore533.melodyProxyLead,
      answer=sourceVoice.fullSongEnsembleScore533.melodyProxyAnswer,
      returnCandidate=sourceVoice.fullSongEnsembleScore533.returnCandidate,
      motifId=sourceVoice.fullSongEnsembleScore533.motifId,
      noShutterAuthority=sourceVoice.fullSongEnsembleScore533.noShutterAuthority} or nil,
    kineticArrival534=sourceVoice and sourceVoice.kineticArrivalScore534 and
     {phase=sourceVoice.kineticArrivalScore534.phase,
      eventTime=sourceVoice.kineticArrivalScore534.eventTime,
      sourceTime=sourceVoice.kineticArrivalScore534.sourceTime,
      sceneIndex=sourceVoice.kineticArrivalScore534.sceneIndex,
      nextLead=sourceVoice.kineticArrivalScore534.lead,
      nextAnswer=sourceVoice.kineticArrivalScore534.answer,
      figure=sourceVoice.kineticArrivalScore534.style,
      envelope=sourceVoice.kineticArrivalScore534.envelope,
      noShutterAuthority=sourceVoice.kineticArrivalScore534.noShutterAuthority,
      lowDimmerMovementAuthorized=sourceVoice.opticallyDimPreposition534==true} or nil,
    director=W.effectiveDirector(Settings.get('raveDirector')),
    maskedContinuity536=sourceVoice and sourceVoice.maskedRegister536 and
      copy(sourceVoice.maskedRegister536) or nil,
    counterpointDuet537=sourceVoice and sourceVoice.counterpointDuet537 and
      {figure=sourceVoice.counterpointDuet537.figure,
       lead=sourceVoice.counterpointDuet537.lead,
       answer=sourceVoice.counterpointDuet537.answer,
       sourceTime=sourceVoice.counterpointDuet537.sourceTime,
       confidence=sourceVoice.counterpointDuet537.confidence,
       noShutterAuthority=sourceVoice.counterpointDuet537.noShutterAuthority} or nil,
    concertMovement543=sourceVoice and sourceVoice.concertMovement543 and
      {figure=sourceVoice.concertMovement543.figure,
       sourceTime=sourceVoice.concertMovement543.sourceTime,
       sceneIndex=sourceVoice.concertMovement543.sceneIndex,
       lead=sourceVoice.concertMovement543.lead,
       answer=sourceVoice.concertMovement543.answer,
       motifId=sourceVoice.concertMovement543.motifId,
       sourceProgress=sourceVoice.concertMovement543.sourceProgress,
       noShutterAuthority=sourceVoice.concertMovement543.noShutterAuthority} or nil,
    threeVoiceFugue539=sourceVoice and sourceVoice.threeVoiceFugue539 and
      {figure=sourceVoice.threeVoiceFugue539.figure,
       third=sourceVoice.threeVoiceFugue539.third,
       sourceTime=sourceVoice.threeVoiceFugue539.sourceTime,
       sceneIndex=sourceVoice.threeVoiceFugue539.sceneIndex,
       noShutterAuthority=sourceVoice.threeVoiceFugue539.noShutterAuthority} or nil,
    sceneWorld540=s.directorSceneWorld540 and
      copy(s.directorSceneWorld540) or nil,
    rehearsalChoice538=sourceVoice and sourceVoice.rehearsalSelection538 and
      copy(sourceVoice.rehearsalSelection538) or nil,
    renderedChoice541=sourceVoice and sourceVoice.renderedChoice541 and
      copy(sourceVoice.renderedChoice541) or nil,
    stagecraft535=s.directorStagecraft535 and copy(s.directorStagecraft535) or nil,
    laserGate=tonumber(s.laserBusGate)or 0,
    manualMovementLock=s.manualFixtureMovementLock==true or s.authoredOwnsMovement==true,
    noInstrumentIsolation=true,noNewEmissionAuthority=true}
  S.latestDirectorAudit521={songId=S.songId,sourceTime=mt,
   serial=S.serial,cycle=S.cycle,epoch=S.epoch,
   director=W.effectiveDirector(Settings.get('raveDirector')),
   heardEvidenceStage=audit.stage,rawStage=audit.rawStage,
   audioEvidenceProof=audit.proof,releaseAuthorized=audit.releaseAuthorized==true,
   releaseLevel=tonumber(audit.releaseLevel)or 0,
   userEventOverride=audit.userEventOverride==true,
   prematurePayoffPrevented=s.directorPrematureReleasePrevented519==true,
   renderedStage=s.directorSharedStage,motionProgram=s.lightingMotionProgram,
   motionPhrase=movement.phraseIdentity,motionMotif=movement.motifIdentity,
   motionProof=movement.proof,motionSuppressed=movement.skipped,
   laserGate=tonumber(s.laserBusGate)or 0,
   blackout=tonumber(s.blackout)or 0,strobeGate=tonumber(s.strobeGate)or 0,
   manualFixtureMovementLock=s.manualFixtureMovementLock==true or s.authoredOwnsMovement==true,
   energyTrajectory=s.directorEnergyCue522 and s.directorEnergyCue522.energyTrajectory,
   energyEvidence=s.directorEnergyCue522 and s.directorEnergyCue522.evidence and s.directorEnergyCue522.evidence.source,
   blinderRequest=tonumber(s.proBlinderLevel522)or 0,
   preBeatRequest=s.directorEnergyCue522 and s.directorEnergyCue522.preBeatLaserAccent or 0,
   energyCueReason=s.directorEnergyCue522 and s.directorEnergyCue522.reason,
   laserPatternRequested=s.directorLaserCatalog522 and s.directorLaserCatalog522.requestedMode,
   laserCatalogSize=s.directorLaserCatalog522 and s.directorLaserCatalog522.catalogSize,
   laserEligibleCount=s.directorLaserCatalog522 and s.directorLaserCatalog522.eligible,
   laserLeadRequested=s.directorLaserCatalog522 and s.directorLaserCatalog522.lead,
   laserCompanionRequested=s.directorLaserCatalog522 and s.directorLaserCatalog522.companion,
   laserCatalogReason=s.directorLaserCatalog522 and s.directorLaserCatalog522.reason}
  return s
end
function W.beginBattle(ctx)
  S.battle=true;S.battleSerial=S.battleSerial+1;local mode=tostring(Settings.get("raveBattleShow")or"full"):lower();if mode=="off"then return true end
  local px,pz=currentPlayerLocal()
  if px==nil or pz==nil then return true end -- do not stage on the camera
  local ambient=mode=="ambient"
  W.createEvent{eventKey="battle_enter:"..S.serial..":"..S.battleSerial,eventType="battle_transition",fixtureRole=ambient and"wash"or"moving_spot",effectFamily=ambient and"battle_ambient"or"battle_converge",localX=px-8,localZ=pz-8,duration=2.2,intensity=ambient and .48 or .9,musicalTrigger="battle entered",spectacle=ambient and"SUPPORTING"or"PRIMARY",renderPriority=.95,performancePriority=.94,battleTransitionBehavior="reposition",reasonFired="continuous concert battle entry"};return true
end
function W.endBattle(ctx)
  local was=S.battle;S.battle=false;local mode=tostring(Settings.get("raveBattleShow")or"full"):lower();if not was or mode=="off"then return true end
  local px,pz=currentPlayerLocal()
  if px==nil or pz==nil then return true end
  W.createEvent{eventKey="battle_exit:"..S.serial..":"..S.battleSerial,eventType="battle_transition",fixtureRole="wash",effectFamily="battle_release",localX=px-8,localZ=pz-8,duration=2.0,intensity=(mode=="ambient")and .42 or .75,musicalTrigger="battle ended",spectacle="SUPPORTING",renderPriority=.84,performancePriority=.86,reasonFired="return to persistent overworld show"};return true
end
function W.install()
  if S.installed then return true end;S.installed=true;local ev=V.mod and V.mod.events;if ev and type(ev.on)=="function"then pcall(function()ev:on("battle.started",function(ctx)W.beginBattle(ctx)end)end);pcall(function()ev:on("battle.ended",function(ctx)W.endBattle(ctx)end)end)end;return true
end
function W.reportRenderStats(t)
  for k,v in pairs(t or{})do S.renderStats[k]=v end
  local x,z,r=tonumber(S.renderStats.rigLocalX),tonumber(S.renderStats.rigLocalZ),math.max(0,tonumber(S.renderStats.rigRadius)or 0)
  if x and z and r>0 then
    -- Same numerical bounds are reported by fog/floor/laser cache hits in the
    -- same frame. Reuse the immutable existing bounds, no fresh table per pass.
    local b=S.renderStats.rigBounds
    if not (b and b.minX==x-r and b.maxX==x+r and b.minZ==z-r and b.maxZ==z+r and b.radius==r) then
      S.renderStats.rigBounds={minX=x-r,maxX=x+r,minZ=z-r,maxZ=z+r,radius=r}
    end
  end
end
function W.setQADebug(mode)
  mode=tostring(mode or"off"):lower();local allowed={off=true,event_ids=true,world_coords=true,fixture_bounds=true,all=true};if not allowed[mode]then mode="off"end
  if Settings and type(Settings.set)=="function"then Settings.set("raveQADebugDraw",mode)end;return mode
end
local function cycleSetting(key,values,dir)
  dir=(tonumber(dir)or 1)>=0 and 1 or-1;local cur=tostring(Settings.get(key)or"");local idx=1;for i,v in ipairs(values)do if tostring(v)==cur then idx=i break end end;idx=((idx-1+dir)%#values)+1;Settings.set(key,values[idx]);return values[idx]
end
function W.nextEffect(dir)
  local px,pz=currentPlayerLocal()
  if px==nil or pz==nil then return nil,"player_position_unavailable" end
  dir=(tonumber(dir)or 1)>=0 and 1 or-1;S.qaEffectIndex=((tonumber(S.qaEffectIndex)or 0)+dir-1)%#QA_EFFECTS+1
  if S.qaEffectId and S.events[S.qaEffectId]then retire(S.events[S.qaEffectId],"QA effect step")end
  local q=QA_EFFECTS[S.qaEffectIndex];local e=W.createEvent{eventKey="qa_effect:"..S.serial..":"..S.qaEffectIndex..":"..math.floor(nowSongTime()*10),eventType="qa_effect",effectFamily=q.family,fixtureRole=q.role,sourceCue=q.program,localX=px-8,localZ=pz-8,duration=86400,fadeIn=0,fadeOut=.1,intensity=1,musicalTrigger="Visual QA",spectacle=q.spectacle or"PRIMARY",renderPriority=1,performancePriority=1,reasonFired="Visual QA: "..q.name};S.qaEffectId=e.id;return e,q.name
end
function W.previousEffect()return W.nextEffect(-1)end
function W.cycleVenue(dir)
  S.pendingVenue=nil;S.pendingVenueMap=nil
  dir=(tonumber(dir)or 1)>=0 and 1 or-1;local idx=1;for i,v in ipairs(QA_VENUES)do if v==S.qaVenueOverride then idx=i break end end;if not S.qaVenueOverride and dir<0 then idx=1 end;idx=((idx-1+dir)%#QA_VENUES)+1;S.qaVenueOverride=QA_VENUES[idx];S.venue={kind=S.qaVenueOverride,confidence=1,reason="QA override",layout=Venue.layout(S.qaVenueOverride)};return S.qaVenueOverride
end
function W.clearVenueOverride()S.qaVenueOverride=nil;S.venue=nil;S.pendingVenue=nil;S.pendingVenueMap=nil;return true end
function W.cycleDirector(dir)return cycleSetting("raveDirector",QA_DIRECTORS,dir)end
function W.cycleCloud(dir)return cycleSetting("cloudBankStyle",{"volumetric","blocky","cumulus","cirrus","eq_horizon","eq_cathedral","eq_wave"},dir)end
function W.cycleFog(dir)return cycleSetting("raveFog",{"off","50","75","100","150","200"},dir)end
function W.cycleColor(dir)return cycleSetting("ravePaletteMode",{"authored","mono","complementary","rainbow"},dir)end
function W.cycleQuality(dir)return cycleSetting("quality",{"auto","max","high","medium","low","potato"},dir)end
function W.cycleReflection(dir)return cycleSetting("reflectionDetail",{"quality","full","sky","simple"},dir)end
function W.freeze()if not S.freeze then S.freeze=true;S.frozenTime=S.lastSongTime end;return true end
function W.resume()S.freeze=false;S.frozenTime=nil;S._processedTime=S.lastSongTime;return true end
function W.forceSection(kind,seconds)S.forcedSection=tostring(kind or"drop");S.forcedUntil=nowSongTime()+math.max(.5,tonumber(seconds)or 8);return true end
function W.triggerHeadline()S.headlineReadyAt=0;return createHeadline(nowSongTime(),"developer trigger",true)end
function W.nextEvent()local e=W.visibleEvents();if #e==0 then return nil end;S.selectedEvent=(S.selectedEvent%#e)+1;S.selectedEventId=e[S.selectedEvent].id;return e[S.selectedEvent]end
function W.previousEvent()local e=W.visibleEvents();if #e==0 then return nil end;S.selectedEvent=((S.selectedEvent-2)%#e)+1;S.selectedEventId=e[S.selectedEvent].id;return e[S.selectedEvent]end
function W.selectedEvent()
  local e=S.selectedEventId and W.inspect(S.selectedEventId)or nil;if e then return e end
  local all=W.visibleEvents();if #all<1 then return nil end;S.selectedEvent=math.max(1,math.min(#all,tonumber(S.selectedEvent)or 1));S.selectedEventId=all[S.selectedEvent].id;return W.inspect(S.selectedEventId)
end
-- Pass490 manual authoring API: review/confirm/undo via the active track.
-- Host cache READBACK must succeed before committing a correction into the
-- live conductor; never silently replace a user's edit or original analyzer.
function W.measuredSongLightingThesis()
 if not S.track or not LayeredThesis529 or type(LayeredThesis529.inspect)~='function' then return nil end
 return LayeredThesis529.inspect(S.track,S.analysis,nowSongTime(),
   W.effectiveDirector(Settings.get('raveDirector')))
end

function W.reviewMusicalAnnotations()
 if not S.analysis or not AnnotationEditor then return nil,{reason='no_active_song_or_editor'} end
 local report=AnnotationEditor.review(S.analysis)
 if report then
  report.storage=copy(S.annotationStorage or {})
  -- Display-only, 16-Hz actual OGG waveform, never a source-event cue.
  -- Only the matching original bundled track may display a waveform; reject
  -- third-party replacements, imported audio and changed source checksums.
  local track=S.track
  if type(track)=='table' and not track.custom and not track.imported and
     not track.myBeat and not track.externalPath and not track.relativePath and
     not track.folderToken and S.analysis.originalAudioDurationVerified then
    local okWave,WaveAtlas=pcall(V.require,'DirectorWaveformAtlas808')
    local wave=okWave and WaveAtlas and WaveAtlas.tracks and WaveAtlas.tracks[track.file]
    local sha=track.audioSha256 or track.sha256 or track.contentHash
    if wave and (not sha or sha==wave.sha256) and
       math.abs((tonumber(S.analysis.duration) or -100)-wave.duration)<.25 then
      report.waveformTrackFile=track.file
      report.waveformOriginalSha256=wave.sha256
      report.waveformDisplayOnly=true
      report.waveformNotProofOfDrops=true
    end
  end
  -- Every candidate's proof is inspectable; the player can use the existing
  -- versioned SECTION/EVENT editor to correct any false classification.
  if Audible519 and type(Audible519.compile)=='function' then
   local ok,plan=pcall(Audible519.compile,S.analysis,S.track)
   if ok and type(plan)=='table' then
    local impacts={}
    for _,sec in ipairs(plan.sections or{})do
     if sec.kind=='drop' or sec.kind=='fake_drop' or sec.kind=='pre_drop' then
      impacts[#impacts+1]={index=sec.index,time=sec.start,kind=sec.kind,
       accepted=sec.releaseTime~=nil,releaseTime=sec.releaseTime,
       confidence=sec.releaseConfidence,proof=sec.releaseSource or
        (sec.templateOnly and 'programmed_bar_layout_not_drop_proof' or sec.source),
       userCorrected=sec.explicit,hasVerifiedPCM=sec.pcmContrast~=nil}
     end
    end
    report.directorAudibleAudit519={sourceClock='original_song_seconds',
     programmedEightChapterGrid=plan.programmedEightChapterGrid,
     verifiedImpacts=plan.verifiedImpactCount,
     unverifiedGridDrops=plan.rejectedTemplateDrops,
     impacts=impacts,measuredSuggestions=copy(plan.measuredSuggestions),
     pcmSource=plan.pcmStatus,noAutomaticOverwritingManualCorrections=true}
   end
  end
 end
 return report
end
function W.applyMusicalAnnotation(edit,expectedRevision)
 if not S.analysis or not AnnotationEditor or not AnnotationStore then
  return nil,{reason='annotation_host_unavailable'} end
 local previous=tonumber(S.analysis.correctionRevision)or 0
 local edited,why=AnnotationEditor.apply(S.analysis,edit,expectedRevision)
 if not edited then return nil,why end
 local receipt,err=AnnotationStore.save(edited,previous)
 if not receipt then return nil,{reason=err,notCommitted=true} end
 S.analysis=edited;S.annotationStorage=receipt
 -- Rebuild ONLY after the annotation write succeeds; custom profiles survive.
 S.profile=Profiles.get(S.track,false,nil,S.analysis)or S.profile
 return receipt
end
function W.undoMusicalAnnotation()
 if not S.analysis or not AnnotationEditor or not AnnotationStore then
  return nil,{reason='annotation_host_unavailable'} end
 local previous=tonumber(S.analysis.correctionRevision)or 0
 local prior,why=AnnotationEditor.undo(S.analysis)
 if not prior then return nil,why end
 -- Undo is a NEW monotonic revision; persisted revision must never go back.
 local restored=copy(prior)
 restored.correctionRevision=previous+1
 restored._annotationUndo=S.analysis
 local receipt,err=AnnotationStore.save(restored,previous)
 if not receipt then return nil,{reason=err,notCommitted=true} end
 S.analysis=restored;S.annotationStorage=receipt
 S.profile=Profiles.get(S.track,false,nil,S.analysis)or S.profile
 return receipt
end
function W.musicalAnnotationStatus()
 return copy(S.annotationStorage or {status='no_active_song'})
end
function W.regenerateCurrentShow()if not S.track then return nil end;S.analysis=Analyzer.regenerate(S.track);S.analysis,S.annotationStorage=restoreUserSongEdits(S.analysis);S.profile=Profiles.regenerate(S.track,S.analysis);History.annotate(S.track,{customized=false,generated=true,signatureMoments=(function()local o={};for _,m in ipairs(S.profile.signatureMoments or{})do if #o>=4 then break end;o[#o+1]=tostring(m.family or m.id or"signature")end;return o end)(),finaleStyle=S.profile.finalePlan and S.profile.finalePlan.style,director=W.effectiveDirector(Settings.get("raveDirector"))});return S.profile end
function W.resetCurrentShow()if not S.track then return nil end;S.profile=Profiles.resetAutomatic(S.track,S.analysis);History.annotate(S.track,{customized=false,generated=true,finaleStyle=S.profile.finalePlan and S.profile.finalePlan.style});return S.profile end
function W.setHistoryFilter(filter)S.historyFilter=History.setFilter(filter);return S.historyFilter end
function W.historyCurrent()local row,i,n=History.current(S.historyFilter);return row,i,n end
function W.historyStep(dir)return History.step(dir,S.historyFilter)end
function W.toggleHistoryFavorite()local row=History.current(S.historyFilter);if not row then return false end;return History.setFavorite(row.songId,nil)end
function W.replayHistoryCurrent()local row=History.current(S.historyFilter);if not row then return false end;return RaveMusic.playHistoryEntry and RaveMusic.playHistoryEntry(row)or false end
function W.historyStats()return History.stats()end
-- Query the committed treatment without modifying the song, cue editor or renderer.
function W.directorProductionReview488()
 local ok,P=pcall(V.require,'DirectorProduction488')
 if not ok or not S.track or not S.analysis then return nil end
 local plan=P.forTrack(S.track,S.analysis,W.effectiveDirector(Settings.get('raveDirector')))
 if not plan then return nil end
 return {version=P.VERSION,plan=copy(plan),rehearsal=P.review(plan),error=S.production488Error}
end
function W.musicAnalysisStatus527()
 local Readout=V.require('MusicAnalysisReadout527')
 local ok,witness=pcall(RaveMusic.decoderWitness575)
 return Readout.status(S.musicAnalysis527,ok and witness or nil,W.effectiveDirector(Settings.get('raveDirector')))
end
function W.directorAudit521()return copy(S.latestDirectorAudit521 or {}) end
function W.sourceVoiceAudit530()return copy(S.latestSourceVoiceAudit530 or {}) end
-- Pass1141. A timecoded physical release can land inside a longer
-- conductor BUILD. Only label an observed, permitted, post-clip cohort.
-- Never write back to the conductor, optics, flash budget or transport.
-- The update clock can trail the physical draw on a slow frame. Record
-- only qualified post-clip observations and consume them in that frame.
-- This is display data only. Neither the planner nor the emitter reads it.
local presentation592={}
function W.reportDropPhase589(f,q,observation,map,motion)
  local p=presentation592
  p.frame=nil;p.track=nil
  local a=S.latestDirectorAudit521
  if not a then return end
  a.releaseTime589=nil
  if not q or not q.book then return end
  local soft=q.gentle607
  if soft then
    if not motion or motion.gentle608~=soft.id or (motion.visible or 0)<1 or
       (motion.heads or 0)<1 or q.cue or q.withdrawal or q.followCue then return end
  elseif not q.cue or not observation or
      (observation.reason~='armed' and observation.reason~='not_yet_armed') then return end
  local t=q.t
  local c=soft or q.cue
  if type(t)~='number' or type(c.arrival)~='number' or type(c.finish)~='number' then return end
  local release=(soft or q.phase=='drop_release') and t>=c.arrival and t<c.finish
  local building=(soft or q.phase=='pre_drop') and type(c.start)=='number' and t>=c.start and t<c.arrival
  if not (release or building) then return end
  if S.freeze or S.paused or S.track~=f.track or S.serial~=f.serial or
     a.serial~=S.serial or a.epoch~=S.epoch or a.cycle~=S.cycle or
     a.director~=q.book.director or a.sourceTime~=t or
     (S.lastMap and tostring(S.lastMap)~=tostring(map)) then return end
  -- Pass1156. A prepared cast can separate beyond the focal points, or
  -- the core may be between dimmer phrases. Never call that a witnessed
  -- AUTO drop. Distinguish the authenticated moving cue from a stale
  -- arrangement label while other owned, post-clip heads are in motion.
  local motionOnly=not soft and (observation.participants or 0)<1
  if motionOnly and not (release and observation.reason=='armed' and
     motion and (motion.heads or 0)>0 and (motion.visible or 0)>0 and
     a.renderedStage=='texture_open' and (a.laserGate or 0)>.001 and
     (a.blackout or 0)==0 and not a.manualFixtureMovementLock and
     not a.userEventOverride) then return end
  if release and not motionOnly and not soft then a.releaseTime589=t end
  local n=tonumber(Settings._frameSerial)
  if not n or n<=0 or type(S.lastSongTime)~='number' or f.decoderQualified577~=true or f.decoderAuthority576~='source'
     or f.directorSharedConductor~=true or f.laserDirectorAuthority~=true
     or f.time~=t or c.phase~='drop' or c.kind~=(soft and 'gentle_return' or 'lift') then return end
  p.frame=n;p.track=S.track;p.serial=S.serial;p.cycle=S.cycle;p.epoch=S.epoch
  p.director=a.director;p.songId=S.songId;p.map=S.lastMap
  p.transport=RaveMusic._arrivalTransportEpoch566
  p.revision=Settings._optionRevision;p.updated=S.lastSongTime
  p.time=t;p.phase=soft and (release and 'SOFT drop' or 'SOFT build') or motionOnly and 'CUE lift' or release and 'AUTO drop' or 'AUTO build'
  p.untilTime=release and c.finish or c.arrival
end

function W.presentedPhase592(d,a)
  local p=presentation592
  if not p.frame or p.frame~=Settings._frameSerial or p.revision~=Settings._optionRevision
      or S.paused or S.freeze or S.track~=p.track or S.lastMap~=p.map
      or p.transport~=RaveMusic._arrivalTransportEpoch566
      or p.updated~=S.lastSongTime or d.songTime~=p.updated or d.songId~=p.songId
      or d.serial~=p.serial or d.cycle~=p.cycle or d.epoch~=p.epoch or d.director~=p.director
      or type(a.sourceTime)~='number' or a.sourceTime<p.time or a.sourceTime>=p.untilTime
      or p.time<p.updated or p.time-p.updated>.75 then return end
  -- A later festival read may have replaced the audit in this same
  -- frame. Never carry a label past the scored edge or into a manual cue.
  if a.manualFixtureMovementLock or a.userEventOverride or (a.blackout or 0)>=.68
      or (a.laserGate or 1)<=.001 then return end
  return p.phase,p.time
end

-- Passive HUD does not inspect every event, deep-copy rig snapshots or
-- poll the music library. Diagnostics still use the complete describe().
function W.hudSummary589(mode)
  local track=S.track
  if not track then return nil end
  local t=nowSongTime()
  local info=sectionInfo(t)
  local d={song=track.title,songId=S.songId,songTime=t,bpm=track.bpm,
    tempoUnverified=track.custom and track.tempoVerified==false,
    measuredQuiet=track.recordingSilent==true,battle=S.battle,
    section=info.section or 'unknown',serial=S.serial,cycle=S.cycle,epoch=S.epoch,
    director=W.effectiveDirector(),directorAudit521=S.latestDirectorAudit521}
  if mode=='smart' or mode=='expanded' then
    d.djTransition=RaveMusic.transitionState and RaveMusic.transitionState() or nil
    d.finale=FinaleTransition.finaleState(S.profile,S.analysis,t,d.director)
    d.nextDropTime,d.nextDropType,d.timeToDrop=info.nextDropTime,info.nextDropType,info.timeToDrop
    d.renderStats=S.renderStats
  end
  if mode=='expanded' then
    d.nextDropConfidence=info.nextDropConfidence
    d.barIndex,d.beatInBar=info.barIndex,info.beatInBar
    d.nextMajor,d.timeToNext=info.nextMajor and info.nextMajor.kind,info.timeToNext
    d.venue=S.venue and S.venue.kind
    d.showProfile=S.runtimePresetName or (S.profile and (S.profile.userLabel or (S.profile.palette and S.profile.palette.name)))
    d.historyFilter=S.historyFilter
    d.historyEntry,d.historyIndex,d.historyCount=History.current(S.historyFilter)
    local signal=Analyzer.signalAt and Analyzer.signalAt(track,t)
    if signal then d.energy,d.brightness,d.kick,d.bass=signal.energy,signal.brightness,signal.kick,signal.bass end
  end
  return d
end

function W.describe()
  local info=sectionInfo(nowSongTime());local next_=info and info.nextMajor;local ev=W.visibleEvents();local counts={};local spectacle={AMBIENT=0,SUPPORTING=0,PRIMARY=0,PEAK=0,HEADLINE=0};for _,e in ipairs(ev)do counts[e.fixtureRole]=(counts[e.fixtureRole]or 0)+1;local k=tostring(e.spectacle or"SUPPORTING"):upper();spectacle[k]=(spectacle[k]or 0)+1 end;local signal=(type(Analyzer.signalAt)=="function"and Analyzer.signalAt(S.track,nowSongTime()))or{};local rig=nil;if S.renderStats.rigEventId then rig=W.inspect(S.renderStats.rigEventId)end;local hist,hi,hn=History.current(S.historyFilter);local finale=FinaleTransition.finaleState(S.profile,S.analysis,nowSongTime(),W.effectiveDirector(Settings.get("raveDirector")));local tr=RaveMusic.transitionState and RaveMusic.transitionState()or nil;local trShow=FinaleTransition.transitionState(tr,W.effectiveDirector(Settings.get("raveDirector")),S.profile,S.incomingProfile)
  local trackDesc=RaveMusic.describe and RaveMusic.describe()or{};local folderSummary=nil;local okCustom,Custom=pcall(V.require,"CustomMusic");if okCustom and Custom and type(Custom.folderSummary)=="function" then folderSummary=Custom.folderSummary() end
  -- Read-only executable lighting-thesis audit. No extra compilation,
  -- no palette/effect mutation and no audio or fixture allocation here.
  local lightScore=(NarrativePlanner and NarrativePlanner.describeLighting and
    S.track and NarrativePlanner.describeLighting(S.serial,S.songId))or nil
  local lightingPreview=nil
  if lightScore then
    local did=W.effectiveDirector(Settings.get('raveDirector'))
    local d=lightScore.directors and lightScore.directors[did]
    lightingPreview={schema=lightScore.schema,identity=lightScore.identity,
     primaryStructure=lightScore.primaryStructure,
     centralMotif=lightScore.centralMotif,
     selectedMajorCount=lightScore.selectedMajorCount,
     sectionCount=#(lightScore.sections or{}),phraseCount=#(lightScore.phrases or{}),
     palettePrimary=lightScore.palette and lightScore.palette.primary,
     paletteSecondary=lightScore.palette and lightScore.palette.secondary,
     director=did,directorIntent=d and d.intent,
     status=lightScore.status}
  end
  -- Pass588: diagnostics used to allocate/clone the entire Governor state
  -- twice for one read-only UI snapshot. Frame-time and the returned plan
  -- can use the very same independent sample without altering show physics.
  local performanceSample=Governor.sample and Governor.sample()or nil
  return{version=W.VERSION,song=S.track and S.track.title or nil,songId=S.songId,songTime=nowSongTime(),bpm=S.track and S.track.bpm or nil,tempoUnverified=S.track and S.track.custom and S.track.tempoVerified==false,measuredQuiet=S.track and S.track.recordingSilent==true,serial=S.serial,cycle=S.cycle,section=info and info.section or"unknown",sectionConfidence=info and info.confidence or 0,beatIndex=info and info.beatIndex or nil,beatInBar=info and info.beatInBar or nil,barIndex=info and info.barIndex or nil,beatPhase=info and info.beatPhase or nil,barPhase=info and info.barPhase or nil,energy=signal.energy,brightness=signal.brightness,kick=signal.kick,bass=signal.bass,snare=signal.snare,hat=signal.hat,vocal=signal.vocal,riser=signal.riser,impact=signal.impact,nextMajor=next_ and next_.kind or nil,timeToNext=info and info.timeToNext or nil,biggestDropTime=info and info.biggestDropTime or nil,nextDropTime=info and info.nextDropTime or nil,timeToDrop=info and info.timeToDrop or nil,nextDropType=info and info.nextDropType or nil,nextDropConfidence=info and info.nextDropConfidence or nil,djTransition=tr,transitionChoreography=trShow,finale=finale,director=W.effectiveDirector(Settings.get("raveDirector")),showProfile=S.runtimePresetName or(S.profile and(S.profile.userLabel or(S.profile.palette and S.profile.palette.name)))or nil,profileSchema=Profiles.schemaVersion and Profiles.schemaVersion()or nil,choreographyRebuild=Profiles.rebuildStatus and Profiles.rebuildStatus()or nil,signatureGrammar=S.profile and S.profile.signatureGrammar or nil,songIdentity=S.profile and S.profile.songIdentity or nil,analysisQuality=S.analysis and S.analysis.analysisQuality or nil,analysisSource=S.analysis and S.analysis.source or nil,venue=S.venue and S.venue.kind or nil,venueConfidence=S.venue and S.venue.confidence or 0,activeEvents=#ev,eventCounts=counts,spectacleCounts=spectacle,spectacleRejected=copy(S.spectacleRejected),headlineCooldown=math.max(0,(S.headlineReadyAt or 0)-nowSongTime()),frameTime=(performanceSample and performanceSample.ema or 0),performanceTier=S.performanceTier,performanceScale=S.lastGovernorScale,performancePlan=Governor.qualityPlan and Governor.qualityPlan()or nil,performanceSample=performanceSample,renderStats=copy(S.renderStats),rigEvent=rig,historyEntry=hist,historyIndex=hi,historyCount=hn,historyFilter=S.historyFilter,historyStats=History.stats(),grandPlanner=(GrandPlanner and GrandPlanner.describe and GrandPlanner.describe()or nil),lightingThesis=lightingPreview,livingLightshow=(LivingLightshow and LivingLightshow.describe and LivingLightshow.describe().last or nil),livingComposition=copy(S.lastLivingComposition),lastTransportAction=S.lastTransportAction,qaDebugDraw=tostring(Settings.get("raveQADebugDraw")or"off"),frozen=S.freeze,battle=S.battle,selectedEventId=S.selectedEventId,qaEffect=QA_EFFECTS[S.qaEffectIndex or 0]and QA_EFFECTS[S.qaEffectIndex].name or nil,qaVenueOverride=S.qaVenueOverride,pendingVenue=S.pendingVenue and S.pendingVenue.kind or nil,pendingVenueMap=S.pendingVenueMap,venueHandoffs=tonumber(S.venueHandoffs)or 0,worldSpace=WorldSpace.describe and WorldSpace.describe()or"",runtimePresetName=S.runtimePresetName,playerMusicActive=(S.track and S.track.custom==true)or(trackDesc and trackDesc.catalog=="player")or false,myBeatsActive=(S.track and S.track.myBeat==true)or(trackDesc and trackDesc.myBeat==true)or false,trackCatalog=trackDesc and trackDesc.catalog,mapTransitions=S.mapTransitions,lateVerifiedSeams=tonumber(S.lateVerifiedSeams)or 0,structureMusicClock=S.structureMusicClock,worldEventClock=S.worldClock,structureClockLag=(tonumber(S.structureMusicClock)or 0)-(tonumber(S.worldClock)or 0),mapRetiredEvents=tonumber(S.mapRetiredEvents)or 0,lastMap=S.lastMap,mapShowHandoff=W.mapShowHandoff(S.lastMap),lastMapTransitionAt=S.lastMapTransitionAt,lastMapTransitionFrom=S.lastMapTransitionFrom,lastMapTransitionTo=S.lastMapTransitionTo,mapTransitionGrace=math.max(0,(tonumber(S.mapTransitionGraceUntil)or 0)-(tonumber(S.worldClock)or 0)),folderSummary=folderSummary,structureMapNow=S._structureMapNow,structureOriginatingMap=S._structureOriginatingMap,structureMapVisible=S._structureMapVisible,structurePerformance=copy(S.lastStructurePerformance),
 epoch=S.epoch,directorAudit521=copy(S.latestDirectorAudit521)}
end
function W.inspect(id)local e=S.events[id];if not e then return nil end;local x,y,z=W.eventLocalPosition(e);local o=copy(e);o.localX,o.localY,o.localZ=x,y,z;o.age=eventAge(e);o.remainingLifetime=math.max(0,e.duration-o.age);o.alpha=alphaFor(e);applyFixtureMotionToSnapshot964(o);return o end
return W
