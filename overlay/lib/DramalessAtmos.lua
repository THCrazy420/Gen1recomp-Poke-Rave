-- DramalessAtmos
--
-- Full Kanto-style atmosphere (clouds, light shafts, rain, fog, motes,
-- puddles, distant horizon) running inside Weather FX only.
-- Multi-host 3D atmosphere bridge. First-class hosts (all must keep working):
--   BATTLE_ART_VOXEL_GEN2, DRAMATIC_SHAPE, DRAMALESS_SHAPE, potato_voxel / POTATO_VOXEL, STADIUM2_OVERWORLD_MODELS
-- (Gen2-3D-Sprites). Other mods are never edited on disk;
-- we only read their exports.lib and wrap Voxel3D.endScene in memory.
--
-- Missing Dramatic Shape modules are supplied as stubs under
-- lib/voxel_atmos/stubs/. Features that need host data (e.g. sprite
-- reflections in puddles) degrade gracefully.

local V = ...
local StudioOpticalReceipt974 = V.require("StudioOpticalReceipt974")
local safe = (V.safeBind and V.safeBind("DramalessAtmos")) or pcall
local mod = V.mod

local Atmos = {
  _ready = false,
  _active = false,
  _drawing = false,
  _reason = "not-initialised",
  _hostId = nil,
  _Voxel3D = nil,
  _origEndScene = nil,
  _cin = nil,
  _distant = nil,
  _horizon = nil,
  _forest = nil,
  _lastMap = nil,
  _lastOutdoor = true,
  _battleOutdoorCarry = nil,
  _wasBattleScene = false,
  -- Poke Rave 1.1.3: scene provenance keeps the rave rig alive in real 3D
  -- battle scenes while preventing a second copy in Battle Art hosted-extra
  -- passes. Anime Realism FIELD battles keep using the live VoxelScene pass.
  _sceneSlot = nil,
  _sceneBattle = false,
  _sceneAnimeField = false,
  _insideVoxelSceneRender = false,
  _haveVoxelSceneRender = false,
  _lastNeighbors = nil,
  _lastPosed = nil,
  _lastPlayer = nil,
  _lastState = nil,
  _hostRealisticWaterCaptured = false,
  _hostRealisticNativeWater = nil,
  _waterCaps = nil,
  _waterFrame = 0,
  _hostWaterCalled = false,
  _wxWaterDrawn = false,
  _wxVoidPreflightFrame = nil,
  _wxVoidPreflightOwned = false,
  _wxVoidPreflightRepl = nil,
  _hostUnderlaySuppressed = false,
}

local HOSTS = {
  "BATTLE_ART_VOXEL_GEN2", "BATTLE_ART_VOXEL_FORK", "DRAMATIC_SHAPE", "Gen2Recomped-DramaticShapes", "DRAMALESS_SHAPE",
  "potato_voxel", "POTATO_VOXEL", "PotatoVoxel",
  -- Dramatic Shape and its Dramaless fork expose the same exports.lib contract.
  -- Gold/Silver Stadium 2 overworld (Gen2-3D-Sprites) follows that contract too.
  -- convention as Dramaless; host-specific only via mod.find id.
  "STADIUM2_OVERWORLD_MODELS",
}


-- Poke Rave 1.1.34: human-NPC-only beat bounce.
--
-- This is intentionally a VISUAL pose transform. We never change cellX/cellY,
-- px/py, movement state, collision, scripts, AI, or save data. VoxelScene
-- converts the visual pose-Y delta into vertical world lift, so the same lifted
-- pose is reused by the normal actor draw, shadow pass, reflections and any
-- CharacterRenderers provider.
--
-- Compatibility rule: Pokemon entities are rejected before any pose wrapper is
-- installed. Wilds of Kanto exposes species identity on its overworld entities;
-- Wild Skies exposes speciesId on its flyer cast. Both are hard exclusions, as
-- are common Pokemon/object markers used by native/special encounters.
local RAVE_NONHUMAN_SPRITE_IDS = {
  SPRITE_POKE_BALL=true, SPRITE_MONSTER=true, SPRITE_BIRD=true,
  SPRITE_CLEFAIRY=true, SPRITE_SEEL=true, SPRITE_PIKACHU=true,
  SPRITE_SNORLAX=true, SPRITE_SLOWBRO=true, SPRITE_CHANSEY=true,
  SPRITE_LAPRAS=true, SPRITE_RHYDON=true, SPRITE_OMANYTE=true,
  SPRITE_KABUTO=true, SPRITE_AERODACTYL=true, SPRITE_FOSSIL=true,
}
local RAVE_NONHUMAN_SPRITE_PREFIXES = {
  "SPRITE_OW_WILD_", "SKY_ICON_", "SPRITE_WILD_POKEMON_",
}
local function raveEntityText(v)
  if v==nil then return "" end
  return tostring(v):upper()
end
local function raveHasPokemonIdentity(entity)
  if type(entity)~="table" then return true end
  -- Public/observable identities used by Wilds of Kanto, Wild Skies,
  -- follower-style Pokemon entities and other well-behaved Pokemon actors.
  if entity.species~=nil or entity.speciesId~=nil or entity.pokemon~=nil
      or entity.mon~=nil or entity.pokemonId~=nil or entity.dex~=nil
      or entity.dexId~=nil or entity.nationalDex~=nil then return true end
  if entity.isPokemon==true or entity.isWild==true or entity.wild==true
      or entity.wildPokemon==true or entity.isFlyer==true
      or entity.skyFlyer==true or entity.isFollowerPokemon==true then return true end
  local kind=raveEntityText(entity.kind or entity.type or entity.entityType or entity.role)
  if kind:find("POKEMON",1,true) or kind:find("WILD",1,true)
      or kind:find("FLYER",1,true) or kind=="MON" then return true end
  local def=entity.def
  if type(def)=="table" then
    if def.species~=nil or def.speciesId~=nil or def.pokemon~=nil
        or def.mon~=nil or def.isPokemon==true or def.isWild==true then return true end
  end
  return false
end

local function raveHumanNpcCandidate(entity,state)
  if type(entity)~="table" or type(entity.pose)~="function" then return false end
  if state and entity==state.player then return false end
  if raveHasPokemonIdentity(entity) then return false end
  local def=entity.def
  -- Engine-authored walking/talking NPCs carry a definition with a sprite.
  -- Requiring this keeps transient helper actors, effects and scenery out.
  if type(def)~="table" then return false end
  local spriteId=raveEntityText(entity.spriteId or def.sprite
    or (entity.spriteDef and entity.spriteDef.id)
    or (entity.sprite and entity.sprite.def and entity.sprite.def.id))
  if spriteId=="" then return false end
  if RAVE_NONHUMAN_SPRITE_IDS[spriteId] then return false end
  for i=1,#RAVE_NONHUMAN_SPRITE_PREFIXES do
    if spriteId:sub(1,#RAVE_NONHUMAN_SPRITE_PREFIXES[i])==RAVE_NONHUMAN_SPRITE_PREFIXES[i] then
      return false
    end
  end
  if def.item==true or def.isItem==true or def.object==true or def.isObject==true then
    return false
  end
  return true
end
Atmos._raveHumanNpcCandidate=raveHumanNpcCandidate
Atmos._raveHasPokemonIdentity=raveHasPokemonIdentity

local function raveNpcHash(entity)
  local s=tostring((entity and (entity.id or entity.actorId or entity.name))
    or ((entity and entity.def and entity.def.name) or "npc"))
  local h=2166136261
  for i=1,#s do
    -- Small deterministic hash; modulo arithmetic is enough for animation
    -- variation and deliberately consumes no gameplay RNG.
    h=(h*16777619+s:byte(i))%2147483647
  end
  local cx=tonumber(entity and entity.cellX) or 0
  local cy=tonumber(entity and entity.cellY) or 0
  return (h+cx*131+cy*313)%2147483647
end

local RaveNpcBouncePolicy882=V.require('RaveNpcBouncePolicy882')
local function raveNpcBounceEnabled()
  if not V.raveStandalone then return false end
  local ok,S=safe(V.require,'Settings')
  return ok and RaveNpcBouncePolicy882.enabled(S) or false
end
Atmos._raveNpcBounceEnabled=raveNpcBounceEnabled

local raveNpcWorldBeat644=nil
local function raveNpcBounceFrame()
  if not raveNpcBounceEnabled() then return nil end
  local t=0
  local bpm=128
  local track=nil
  local serial=nil
  local okM,Music=safe(V.require,"RaveMusic")
  if okM and Music and type(Music.showSync)=="function" then
    local ok,tr,pt,trackSerial=safe(Music.showSync)
    if ok and type(tr)=="table" then
      track=tr
      t=math.max(0,tonumber(pt) or 0)
      bpm=math.max(60,math.min(220,tonumber(tr.bpm) or 128))
      serial=tostring(tr.file or tr.show or tr.title or 'song')..':'..tostring(trackSerial or 0)
    end
  end
  if not track then
    local okT,now=safe(function()
      return love and love.timer and love.timer.getTime and love.timer.getTime()
    end)
    t=(okT and tonumber(now)) or tonumber(Atmos._raveNpcFallbackTime) or 0
  end

  -- Reuse the already-cached authored show snapshot when available so drops
  -- feel more animated than breakdowns without introducing a second music
  -- analysis path.
  local move,kick,dropEvent=1,.35,0
  local C=Atmos._cin
  if C and type(C._raveFestivalState)=="function" then
    local okS,s=safe(C._raveFestivalState,t)
    if okS and type(s)=="table" then
      move=math.max(0,tonumber(s.move) or 1)
      kick=math.max(0,math.min(1,tonumber(s.kick) or .35))
      dropEvent=math.max(0,math.min(1,tonumber(s.dropEvent) or 0))
    end
  end
  local intensity=math.max(.68,math.min(1.65,.72+.22*move+.34*kick+.18*dropEvent))
  if not raveNpcWorldBeat644 then
    local okBeat,beatModule=safe(V.require,'RaveNpcWorldBeat644')
    raveNpcWorldBeat644=(okBeat and type(beatModule)=='table' and beatModule) or false
  end
  local beat=raveNpcWorldBeat644 and raveNpcWorldBeat644.update(t,bpm,serial or 'ambient') or t*bpm/60
  return {time=t,bpm=bpm,beat=beat,intensity=intensity}
end
Atmos._raveNpcBounceFrame=raveNpcBounceFrame

local function raveNpcLift(entity,frame)
  if type(frame)~="table" then return 0 end
  local bpm=math.max(60,tonumber(frame.bpm) or 128)
  local t=math.max(0,tonumber(frame.time) or 0)
  local h=raveNpcHash(entity)
  -- Keep the crowd locked to the musical beat, but offset individual humans
  -- only a few milliseconds so a town does not look like one rigid sprite army.
  local micro=((h%9)-4)*.0075
  local beat=(tonumber(frame.beat) or t*bpm/60)+micro
  local phase=beat-math.floor(beat)
  local hop=math.sin(math.pi*phase)
  if hop<0 then hop=0 end
  -- Ease the arc: planted feet at the beat boundary, readable airtime in the
  -- middle. Roughly 2-4 world pixels at normal authored show energy.
  hop=hop*hop*(3-2*hop)
  local variation=.86+((math.floor(h/9)%13)/12)*.24
  local amplitude=2.25*(tonumber(frame.intensity) or 1)*variation
  return math.max(0,math.min(4.25,amplitude*hop))
end
Atmos._raveNpcLift=raveNpcLift

local raveNpcViewCull=nil
if V.raveStandalone then
  local okC,c=safe(V.require,"RaveNpcViewCull605")
  if okC and type(c)=="table" and type(c.beginHumanPass)=="function" and type(c.noteRenderedFrame)=="function" and type(c.shouldBounceHuman)=="function" then raveNpcViewCull=c end
end

local function installRaveNpcPoseBounce(state)
  if not (type(state)=="table" and raveNpcBounceEnabled()) then return nil,0 end
  local frame=raveNpcBounceFrame()
  if not frame then return nil,0 end
  local wrapped={}
  local restored=false
  local count=0
  local fp=nil
  if Atmos._hostLib and type(Atmos._hostLib.require)=="function" then
    local okFP,part=safe(Atmos._hostLib.require,"FirstPerson")
    if okFP then fp=part end
  end
  local cullContext=raveNpcViewCull and raveNpcViewCull.beginHumanPass(Atmos._Voxel3D,state,fp) or nil

  local function wrapEntity(entity,dx,dz,uncertainOrigin)
    if not uncertainOrigin and cullContext
        and not raveNpcViewCull.shouldBounceHuman(cullContext,entity,dx,dz) then return end
    if wrapped[entity] or not raveHumanNpcCandidate(entity,state) then return end
    local orig=entity.pose
    wrapped[entity]=orig
    count=count+1
    entity.pose=function(self,...)
      local sprite,vx,vy,facing,phase,flip=orig(self,...)
      local lift=raveNpcLift(self or entity,frame)
      if type(vy)=="number" and lift>0 then vy=vy-lift end
      return sprite,vx,vy,facing,phase,flip
    end
  end

  for _,entity in ipairs(state.entities or {}) do wrapEntity(entity) end
  for _,ghost in ipairs(state.ghosts or {}) do
    if type(ghost)=="table" and type(ghost.ox)=="number" and type(ghost.oy)=="number" then
      wrapEntity(ghost.npc,ghost.ox,ghost.oy)
    elseif type(ghost)=="table" then wrapEntity(ghost.npc,nil,nil,true) end
  end

  if count==0 then return nil,0 end
  local function restore()
    if restored then return end
    restored=true
    for entity,orig in pairs(wrapped) do
      if type(entity)=="table" and type(orig)=="function" then entity.pose=orig end
    end
  end
  return restore,count
end
Atmos._installRaveNpcPoseBounce=installRaveNpcPoseBounce

local WX_TO_KANTO = {
  -- Clear / sun family
  CLEAR = "clear", SUNNY = "clear", HEATWAVE = "clear", HARSH_SUN = "clear",
  -- Rain / storm → closed deck + 3D rain. Explicit 3D owns all Weather FX visuals.
  RAIN_LIGHT = "rain", RAIN_HEAVY = "rain", HEAVY_RAIN = "thunderstorm",
  VERDANT_RAIN = "rain", SLEET = "rain",
  STORM = "thunderstorm", DRAGONSTORM = "thunderstorm",
  -- Cold precip: dense overcast 3D clouds/fog + world-space snow/hail.
  SNOW_LIGHT = "snow", SNOW = "snow", SNOW_HEAVY = "blizzard",
  BLIZZARD = "blizzard", HAIL = "snow", THUNDERSNOW = "blizzard",
  -- Dust / ash / wind: broken cloud + fog volumes + world-space grains.
  SANDSTORM = "overcast", DUSTSTORM = "overcast", ASHFALL = "overcast",
  STRONG_WINDS = "mostly", GALE = "gale", BRAWL_WIND = "mostly",
  FLOCKSTORM = "mostly",
  -- Fog / mist: high world-space fog volumes in 3D.
  FOG = "overcast", MIST = "cloudy", HAUNTED_MIST = "cloudy", SMOG = "cloudy",
  -- Typed fronts / oddities
  PLAIN_FRONT = "partly", SWARM = "partly", PSYSTORM = "thunderstorm", RAVE = "thunderstorm",
}

-- 8.1.87 battle sky continuity.
--
-- A 3D/world-backed battle is still physically located in the outdoor voxel
-- world. Some host battle stacks temporarily report Scene.now.outdoor=false
-- while the battle state owns the screen, even though VoxelScene continues to
-- render that outdoor world. Feeding that transient false into CinematicAtmos
-- makes frame() fail its sky gate and removes ALL 3D precipitation in battle.
-- Carry the last proven pre-battle sky authority across the battle instead.
-- Battles that actually started indoors/caves remain dry via Battle._startedIndoors.
local function resolveWeatherOutdoor(Scene)
  local now=Scene and Scene.now or nil
  local inBattle=now and now.visible=="battle" or false
  if inBattle then
    if not Atmos._wasBattleScene then
      Atmos._battleOutdoorCarry=Atmos._lastOutdoor and true or false
    end
    Atmos._wasBattleScene=true
    local startedIndoors=false
    safe(function()
      local B=V.require("Battle")
      startedIndoors=B and B._startedIndoors==true or false
    end)
    if startedIndoors then
      Atmos._battleOutdoorCarry=false
      return false
    end
    if Atmos._battleOutdoorCarry~=nil then return Atmos._battleOutdoorCarry end
  else
    Atmos._wasBattleScene=false
    Atmos._battleOutdoorCarry=nil
  end
  if now and now.outdoor~=nil then return now.outdoor and true or false end
  return Atmos._lastOutdoor and true or false
end
Atmos._resolveWeatherOutdoor=resolveWeatherOutdoor

local function findHost()
  if not (mod and mod.find) then return nil, nil end
  for i = 1, #HOSTS do
    local ok, host = safe(mod.find, mod, HOSTS[i])
    if ok and host then return host, HOSTS[i] end
  end
  return nil, nil
end

-- Poke Rave battle presentation detector. This is deliberately presentation
-- only: it never changes BattleState, damage, timing, arena staging or Anime
-- Realism policy. Two independent facts can prove that the CURRENT 3D target is
-- battle-owned:
--   * Battle Art/Dramatic Shape names its main arena Voxel3D slot "battle";
--   * Anime Realism FIELD keeps the ordinary VoxelScene live under a BattleState
--     stamped with one of its documented _ar* field flags.
-- Scene.now.visible is retained as the cross-host generic fallback.
local raveGameModule=nil
local function raveBattleContext()
  local active = Atmos._sceneSlot == "battle" or Atmos._sceneBattle == true
  local anime = Atmos._sceneAnimeField == true
  local Scene=Atmos._scene
  if not Scene then local ok,v=safe(V.require,"Scene");if ok then Scene=v;Atmos._scene=v end end
  if Scene and Scene.now and Scene.now.visible == "battle" then active = true end
  if V.raveStandalone then
    if raveGameModule==nil then local ok,v=safe(require,"src.core.Game");raveGameModule=(ok and v) or false end
    local Game=raveGameModule or nil;local stack=Game and Game.stack;local states=stack and stack.states
    if type(states)=="table" then for i=#states,1,-1 do local state=states[i];if type(state)=="table" and (state._arAnimeField or state._arFieldCombat or state._arFieldStandalone) then active,anime=true,true;break end end end
  end
  return active, anime
end
Atmos._raveBattleContext = raveBattleContext

-- Only one Poke Rave atmosphere pass belongs to a logical voxel scene. Battle
-- Art's renderHostedExtras() opens a tiny SECOND Voxel3D scene to paint a
-- trainer/ball into an already-composed battle target. Drawing the entire rave
-- there too duplicates lasers and can put them above actors. The main staged
-- arena is explicitly slot="battle"; Anime Realism FIELD is the ordinary
-- VoxelScene.render path, so both desired paths are unambiguous.
local function raveGen2Runtime()
  local g=mod and mod.game
  if type(g)=="table" then
    if tonumber(g.generation)==2 then return true end
    local id=tostring(g.version or g.game or g.id or g.cartridge or ""):lower()
    if id=="gold" or id=="silver" or id=="crystal" or id:find("pokemon gold",1,true) or id:find("pokemon silver",1,true) or id:find("pokemon crystal",1,true) then return true end
  end
  return Atmos._hostId=="BATTLE_ART_VOXEL_GEN2" or Atmos._hostId=="Gen2Recomped-DramaticShapes" or Atmos._hostId=="STADIUM2_OVERWORLD_MODELS"
end
Atmos._raveGen2Runtime=raveGen2Runtime

local function raveSceneEligible()
  if not V.raveStandalone then return true end
  local slot=tostring(Atmos._sceneSlot or ""):lower()
  -- Explicit helper/secondary targets never own the show. Battle Art names its
  -- trainer/ball helper scenes; rejecting those preserves the duplicate-pass fix
  -- without making assumptions about which generation owns the primary world.
  if slot~="" and (slot:find("extra",1,true) or slot:find("hosted",1,true)
      or slot:find("trainer",1,true) or slot:find("ball",1,true)) then return false end
  if Atmos._insideVoxelSceneRender then return true end
  if slot=="battle" then return true end
  local battle=raveBattleContext()
  if battle then
    -- An unnamed direct endScene while a battle is active is a helper pass. The
    -- real main battle target is either slot="battle" or the live VoxelScene path.
    return false
  end
  -- 2.0.7: FAIL OPEN for ordinary world/interior scenes. Gen2Recomped's bundled
  -- DramaticShapes renderer (and Gen2 Battle Art derivatives) can submit the
  -- primary map directly through Voxel3D.endScene even when VoxelScene.render is
  -- present but not the owner of this frame. Weather FX's cartridge-tested Gen2
  -- adapter uses this exact endScene seam. Requiring a Gen1 wrapper provenance
  -- bit here was the reason music could play while the entire Crystal show vanished.
  return true
end
Atmos._raveSceneEligible = raveSceneEligible

-- Some voxel packages carry a second optional "realistic" water renderer in
-- addition to VoxelScene.drawWater. Weather FX owns the complete water pass in
-- WEATHER FX mode, so letting that companion layer draw too wastes CPU/GPU and
-- can leave small pieces of the old material visible. Suppress only the
-- companion's public runtime flag, remember its exact original value, and
-- restore it immediately in ORIGINAL mode/invalidation. No host file is edited.
local function suppressSecondaryHostWater(on)
  local lib=Atmos._hostLib
  local rw=lib and lib.realisticWorld
  if type(rw)~="table" then return false end
  if not Atmos._hostRealisticWaterCaptured then
    Atmos._hostRealisticNativeWater=rw.nativeWater
    Atmos._hostRealisticWaterCaptured=true
  end
  if on then rw.nativeWater=true else rw.nativeWater=Atmos._hostRealisticNativeWater end
  return true
end
Atmos._suppressSecondaryHostWater=suppressSecondaryHostWater

-- Voxel Nexus' bundled realistic WaterEngine wraps Water.draw() and adds its
-- own model-space tide transform. Weather FX already applies connected-water
-- tide to every owned replacement model. Under world curvature the host first
-- depth-draws the mesh through Voxel3D.draw() at the Weather FX datum, then the
-- reflective Water.draw() wrapper can move that same mesh again by the Nexus
-- tide. The two passes no longer coincide and the lower pass reads as old water
-- bleeding through the replacement. Neutralize ONLY that additive host tide
-- while Weather FX owns the water call; ORIGINAL mode and failed ownership keep
-- the exact native function. The engine object is capability-discovered rather
-- than inferred from the shared BATTLE_ART_VOXEL_FORK id.
local ZERO_HOST_WATER_TIDE=function() return 0 end
local function suppressHostWaterModelTide(on)
  local lib=Atmos._hostLib
  local rw=lib and lib.realisticWorld
  local engine=type(rw)=="table" and rw.WaterEngine or nil
  if type(engine)~="table" or type(engine.tideOffset)~="function" then return false end
  if Atmos._hostWaterEngine~=engine then
    Atmos._hostWaterEngine=engine
    Atmos._hostWaterTideOriginal=engine.tideOffset
    Atmos._hostWaterTideSuppressed=false
  end
  if on then
    if not Atmos._hostWaterTideSuppressed then
      -- Capture again if another host layer legitimately replaced the function
      -- since our last release/hot reload boundary.
      if engine.tideOffset~=ZERO_HOST_WATER_TIDE then Atmos._hostWaterTideOriginal=engine.tideOffset end
      engine.tideOffset=ZERO_HOST_WATER_TIDE
      Atmos._hostWaterTideSuppressed=true
    end
  elseif Atmos._hostWaterTideSuppressed then
    engine.tideOffset=Atmos._hostWaterTideOriginal or engine.tideOffset
    Atmos._hostWaterTideSuppressed=false
  end
  return true
end
Atmos._suppressHostWaterModelTide=suppressHostWaterModelTide

-- One capability probe feeds the same Weather FX void-ocean authority on every
-- supported voxel host. The named Dramatic/Dramaless/Potato/Battle-Art family
-- normally exposes VoxelScene.drawWater; Gen2/Stadium-style or future hosts may
-- not. A host-specific WorldUnderlay is OPTIONAL metadata only: it can widen the
-- physical sea horizon, but correctness never depends on that module existing.
local function publishWaterHostCaps(hostId,hostLib,VoxelScene)
  local caps={id=tostring(hostId or "unknown"),drawWater=VoxelScene and type(VoxelScene.drawWater)=="function" or false,
    outerRange=32768,voidRingWorld=96,worldUnderlay=false,publicBattleArtWater=false,
    voxelNexusWater=false,hostWaterModelTide=false}
  if hostLib and type(hostLib.require)=="function" then
    local okU,U=safe(hostLib.require,"WorldUnderlay")
    if okU and type(U)=="table" then
      caps.worldUnderlay=true
      local r=tonumber(U.RANGE);if r and r>=2048 then caps.outerRange=math.min(65536,r) end
    end
    -- Battle Art and Voxel Nexus intentionally share BATTLE_ART_VOXEL_FORK.
    -- Older Battle Art builds did not export _trainSource, but current public
    -- builds do, so that helper is no longer a lineage discriminator. 8.1.90
    -- could therefore call current Battle Art "Voxel Nexus" and select Nexus-
    -- only water paths. The reliable Nexus seam is its bundled realisticWorld
    -- WaterEngine/tideOffset layer. Everything else with the proven structured
    -- Water API is public Battle Art. Either way Weather FX owns the replacement
    -- geometry and suppresses the host relief only after physical preflight.
    local okW,HostWater=safe(hostLib.require,"Water")
    if okW and type(HostWater)=="table" and (caps.id=="BATTLE_ART_VOXEL_FORK" or caps.id=="BATTLE_ART_VOXEL_GEN2") then
      local structured=type(HostWater._waveTime)=="function"
        and type(HostWater.WAVE_TRAINS)=="table" and type(HostWater.WAVE_TRAINS[1])=="table"
        and type(HostWater.WAVE_SWELL)=="table" and type(HostWater.WAVE_BEND)=="table"
        and type(HostWater.begin)=="function" and type(HostWater.draw)=="function"
        and type(HostWater.finish)=="function"
      local rw=hostLib.realisticWorld
      local engine=type(rw)=="table" and rw.WaterEngine or nil
      local nexusTide=type(engine)=="table" and type(engine.tideOffset)=="function"
      caps.voxelNexusWater=structured and nexusTide
      caps.publicBattleArtWater=structured and not caps.voxelNexusWater
      caps.hostWaterModelTide=caps.voxelNexusWater and nexusTide
    end
  end
  Atmos._waterCaps=caps
  safe(function()
    local CW=V.require("ConnectedWater")
    if CW and CW.setVoxelWaterHost then CW.setVoxelWaterHost(caps) end
  end)
  return caps
end
Atmos._publishWaterHostCaps=publishWaterHostCaps

local function waterStyleEnabled()
  local enabled=true
  safe(function()
    local S=V.require("Settings")
    if S and S.weatherFxWaterEnabled then enabled=S.weatherFxWaterEnabled()~=false end
  end)
  return enabled
end

-- Whole-mod quality owns the expensive part of water presentation. FULL keeps
-- screen-space world reflections for near/authored water; SKY keeps the same
-- Fresnel/sky/celestial material without the frame/depth copy; SIMPLE submits
-- only Weather FX's physical animated mesh. The far synthetic VOID horizon is
-- never allowed to be more expensive than SKY, even on MAX, because a 32K
-- presentation ocean has no useful nearby scene geometry to reflect.
local function waterReflectionMode()
  local mode="full"
  safe(function()
    local Q=V.require("Quality")
    if Q and Q.reflectionMode then mode=tostring(Q.reflectionMode() or mode) end
  end)
  if mode~="full" and mode~="sky" and mode~="simple" then mode="full" end
  return mode
end
Atmos._waterReflectionMode=waterReflectionMode


-- Voxel Nexus/Battle-Art draws a giant WorldUnderlay before terrain, outside
-- VoxelScene.drawWater. In VOID FILL = WATER this old cyan/default plane is a
-- second visual sea underneath Weather FX's physical ocean. Preflight the exact
-- Weather FX water renderer for this frame first; only after successful mesh
-- preparation do we suppress the host's outer underlay. This preserves the
-- existing fail-open contract: ORIGINAL mode, non-water voids, or any failed
-- Weather FX preparation immediately leave the native underlay untouched.
local function resetVoidPreflight()
  Atmos._wxVoidPreflightFrame=nil
  Atmos._wxVoidPreflightOwned=false
  Atmos._wxVoidPreflightRepl=nil
  Atmos._hostUnderlaySuppressed=false
end

local function preflightVoidOwnership()
  local frame=Atmos._waterFrame or 0
  if Atmos._wxVoidPreflightFrame==frame then return Atmos._wxVoidPreflightOwned==true end
  Atmos._wxVoidPreflightFrame=frame
  Atmos._wxVoidPreflightOwned=false
  Atmos._wxVoidPreflightRepl=nil
  if not waterStyleEnabled() then return false end
  local W=Atmos._ns
  if not W then return false end
  local CW=nil
  safe(function() CW=V.require("ConnectedWater") end)
  if not (CW and CW.observed and CW.outerSea) then return false end
  local repl,owned,outer=nil,false,nil
  safe(function()
    local CW3=W.require("ConnectedWater3D")
    if CW3 and CW3.setEnabled then CW3.setEnabled(true) end
    if CW3 and CW3.prepare then repl,owned=CW3.prepare(nil) end
    if CW3 and CW3.outerDraws then outer=CW3.outerDraws() end
  end)
  if owned and type(outer)=="table" and #outer>0 then
    Atmos._wxVoidPreflightOwned=true
    Atmos._wxVoidPreflightRepl=repl
    return true
  end
  return false
end
Atmos._preflightVoidOwnership=preflightVoidOwnership

local function wrapHostVoidUnderlay(hostLib)
  if not (hostLib and type(hostLib.require)=="function") then return false end
  local okU,U=safe(hostLib.require,"WorldUnderlay")
  if not okU or type(U)~="table" or type(U.draw)~="function" then return false end
  if U._weatherFxVoidOwnerWrapped then Atmos._WorldUnderlay=U;return true end
  local origDraw=U.draw
  U._weatherFxVoidOwnerWrapped=true
  U._weatherFxVoidOwnerOriginalDraw=origDraw
  U.draw=function(...)
    if preflightVoidOwnership() then
      Atmos._hostUnderlaySuppressed=true
      -- Deliberately suppress ONLY the giant outer plane. The host's
      -- drawFootprints safety floors still run normally beneath loaded maps so
      -- a terrain hole cannot expose Weather FX ocean through authored land.
      return false
    end
    Atmos._hostUnderlaySuppressed=false
    return origDraw(...)
  end
  Atmos._WorldUnderlay=U
  return true
end
Atmos._wrapHostVoidUnderlay=wrapHostVoidUnderlay

local function attachNightSkyHost(NightSky)
  if not (NightSky and Atmos._hostLib) then return end
  local hostLib = Atmos._hostLib
  safe(function()
    -- Always refresh DayNight so Dramaless night is seen by NightSky every frame.
    local ok, DN = safe(hostLib.require, "DayNight")
    if ok and DN then NightSky._DayNight = DN end
    if not NightSky._FirstPerson then
      local ok2, FP = safe(hostLib.require, "FirstPerson")
      if ok2 then NightSky._FirstPerson = FP end
    end
    if not V.raveStandalone and not NightSky._Voxel then
      local ok3, Voxel = safe(hostLib.require, "Voxel")
      if not ok3 or not Voxel then
        ok3, Voxel = safe(hostLib.require, "VoxelState")
      end
      if ok3 and Voxel then NightSky._Voxel = Voxel end
    end
    safe(function()
      local TOD = V.require("TimeOfDay")
      if TOD then NightSky._TOD = TOD end
    end)
  end)
end

local function want3d()
  local ok, Settings = safe(V.require, "Settings")
  if ok and Settings then
    -- First-person: always 3D weather (overrides WX PRESENT = 2D).
    if Settings.isFirstPerson and Settings.isFirstPerson() then return true end
    if Settings.force2dPresent and Settings.force2dPresent() then return false end
    if Settings.allow3dPresent and not Settings.allow3dPresent() then return false end
  end
  return true
end

-- 3D cloud banks are an independent player feature. WX PRESENT = 2D controls
-- precipitation/weather presentation; it must not silently override 3D CLOUDS.
-- This is the key mixed-mode seam for 2D rain/snow under world-space cloud banks.
local function clouds3dWanted()
  local ok,Settings=safe(V.require,"Settings")
  if ok and Settings and Settings.cloudsOn then
    local good,yes=safe(Settings.cloudsOn)
    if good then return yes~=false end
  end
  return true
end
Atmos._clouds3dWanted=clouds3dWanted

-- Standalone Poke Rave is a world presentation, not ordinary Weather FX
-- meteorology. It must keep the 3D show bus awake even if WEATHER RENDERING is
-- 2D, a host restores an old presentation preference, or a Gen2 host does not
-- publish the same weather-mode state as Gen1. RAVE ACTIVE remains authoritative.
local function raveShowWanted()
  if not V.raveStandalone then
    return tostring(Atmos._wxId or ""):upper()=="RAVE"
  end
  local ok,S=safe(V.require,"Settings")
  if ok and S and type(S.get)=="function" then
    local good,v=safe(S.get,"raveEnabled")
    if good and tostring(v or "on"):lower()=="off" then return false end
  end
  return true
end
Atmos._raveShowWanted=raveShowWanted

-- Celestial ownership is independently selectable from precipitation. A player
-- can keep classic 2D rain/snow/fog while sun/moon/stars remain true world-space
-- geometry in the voxel scene. MATCH WEATHER preserves the historical coupling.
local function celestialWorldWanted()
  local ok,Settings=safe(V.require,"Settings")
  if ok and Settings and Settings.use3dCelestial then
    local good,yes=safe(Settings.use3dCelestial)
    if good then return yes and true or false end
  end
  return want3d()
end

local function chunkFor(rel)
  local source = mod:read(rel)
  if not source then error("missing " .. rel, 0) end
  local chunk, err = load(source, "@" .. mod.path .. "/" .. rel)
  if not chunk then error(rel .. " compile: " .. tostring(err), 0) end
  return chunk
end

-- Build a private 3D namespace. Weather FX authority modules are resolved from
-- Weather FX itself; true voxel/render APIs come from the host. Never writes into
-- the host mod.
local function buildNamespace(hostLib)
  local own = {}
  local resolving = {}
  local W = { path = mod.path, mod = mod, safeCall = safe, raveStandalone = V.raveStandalone == true,
    publishSpectacleSnapshot = function(snapshot) V.raveSpectacleSnapshot = snapshot end }

  -- Director and Perform desks publish one shared live override in the root mod.
  function W.readRaveDirectorCue() return V.raveDirectorCue end
  function W.clearExpiredRaveDirectorCue(cue)
    if V.raveDirectorCue==cue then V.raveDirectorCue=nil end
  end

  local STUBS = {
    ForestAtmos = "lib/voxel_atmos/stubs/ForestAtmos.lua",
    Mat4 = "lib/voxel_atmos/stubs/Mat4.lua",
    TileShape = "lib/voxel_atmos/stubs/TileShape.lua",
    SpriteBillboards = "lib/voxel_atmos/stubs/SpriteBillboards.lua",
    TerrainAtlas = "lib/voxel_atmos/stubs/TerrainAtlas.lua",
  }

  local OWN = {
    CinematicAtmos = "lib/voxel_atmos/CinematicAtmos.lua",
    WorldPrecip = "lib/voxel_atmos/WorldPrecip.lua",
    WorldLightning = "lib/voxel_atmos/WorldLightning.lua",
    WorldLighting = "lib/voxel_atmos/WorldLighting.lua",
    WorldCelestialLighting = "lib/voxel_atmos/WorldCelestialLighting.lua",
    NpcLightning = "lib/voxel_atmos/NpcLightning.lua",
    Tornado3D = "lib/voxel_atmos/Tornado3D.lua",
    Rainbow3D = "lib/voxel_atmos/Rainbow3D.lua",
    DistantWorld = "lib/voxel_atmos/DistantWorld.lua",
    HorizonApron = "lib/voxel_atmos/HorizonApron.lua",
    WeatherSetting = "lib/voxel_atmos/WeatherSetting.lua",
    ConnectedWater3D = "lib/voxel_atmos/ConnectedWater3D.lua",
    GustFront = "lib/voxel_atmos/GustFront.lua",
  }

  -- These names are Weather FX authorities, not voxel-host extension points.
  -- Host mods commonly have their own Settings/Scene/Types modules with
  -- unrelated schemas. Resolving those first can leave rain alive through the
  -- embedded cinematic rain profile while every Weather FX-only family gets a
  -- zero channel. Always bind these names to Weather FX's root namespace.
  local ROOT_OWN = {
    Types = true,
    Config = true,
    Settings = true,
    Quality = true,
    Scene = true,
    TimeOfDay = true,
    CelestialSim = true,
    CelestialEngine = true,
    -- Lightning is also Weather FX authority. The private 3D namespace must
    -- publish world-bolt distances onto the same root scheduler object that
    -- Audio consumes; a same-named host helper would split the event stream.
    Lightning = true,
    WindEngine = true,
    LeafPhysics = true,
    SnowPack = true,
    Tornado = true,
    Rainbow = true,
    WindPlayer = true,
    FlatWorldInteraction = true,
    ConnectedWater = true,
    -- Root-owned environment/realism helpers. These are Weather FX modules,
    -- never voxel-host extension points. Resolve them locally before touching
    -- hostLib.require so a host that logs failed requires does not emit false
    -- "reinstall the mod" warnings for perfectly valid Weather FX modules.
    ProfessionalLighting454 = true,
    DirectorFloorWash1180 = true, DirectorLightFields1180 = true, DirectorLightDirection1181 = true,
    DirectorProCues1180 = true, DirectorLaserCues1180 = true,
    RaveFogInstances578 = true, -- exact ordinary-fog instance packing.
    RaveLaserPassIndex577 = true, -- root-owned exact laser submission partition.
    RaveFogBroadphase552 = true, -- exact current-ray bounds belong to Poké Rave.
    -- Pass463 root-owned four-bank conductor is in Poke Rave, never the host.
    DirectorLegacyFixtureBridge463 = true,
    DirectorEnvironmentBanks464 = true,
    DirectorListening608 = true, DirectorBankEffects610 = true, DirectorPhrasing610 = true,
    WeatherState = true,
    DistantWeather = true,
    -- 8.1.59: this is Weather FX's private GPU front-particle backend. Letting
    -- Voxel Nexus/other hosts resolve it first produces a noisy failed host
    -- require and unnecessarily forces the CPU fallback.
    DistantFrontPrecip = true,
    ParticleBatcher = true,
    EnvironmentSurface = true,
    MesoscaleField = true,
    SurfaceVisualState = true,
    UnifiedLighting = true,
    WeatherWorldSpace = true,
    WeatherWorldInteraction = true,
    WorkloadRouter = true,
    WindFlow = true,
    VolumetricRenderer = true,
    CelestialBodies = true,
    CloudField = true,
    NightSky = true,
    Aurora = true,
    PerformanceGovernor = true,
    ProceduralPrecipField = true,
    ProceduralSnowField = true,
    SpatialIndex = true,
    RaveShowDirector = true,
    DirectorFinalAuthority827 = true, -- Pass827 final user-permission veto lives in Poké Rave.
    LaserStructureDirector = true,
    -- Pass404: the new and remastered laser sculpture catalogs ship with
    -- Poke Rave, NOT with the Battle Art voxel host.  Resolve through our
    -- own mod namespace before probing hostLib.require.  The fallback path
    -- logged false missing-module/reinstall errors during real Yellow and
    -- Crystal rendering, even when the mod already contained both files.
    LaserSpectacleArchitectures = true,
    StructureWorldAnchor511 = true,
    StructureVenuePatch512 = true, WorldProjectionZones515 = true, CloudSharedDepthProbe515 = true, -- Pass512 real map-certified source-owned venue locations. -- Pass511 world-fixed premium fixture coordinates; never require from BA.
    LegacyLaserRemaster = true,
    RaveBassAnalysis = true,
    RaveMusic = true,
    RaveLaserOverlapBudget = true, -- Poke Rave optical module; never ask Battle Art to provide it.
    LaserWorldRay522 = true, -- Pass522 source-owned physical optical continuation; not a Battle Art feature.
    DirectorImpactClock804 = true, -- original song time, human-confirmed drops/fakes only; never Battle Art
    -- Pass808–810 are Poke Rave-owned music evidence/arrangement and critic
    -- modules. Battle Art must NEVER be asked to resolve these names.
    DirectorRhythmGrid808 = true,
    DirectorMeasuredPulseAtlas808 = true,
    DirectorWaveformAtlas808 = true, -- exact original OGG amplitude, review only
    DirectorWaveform808 = true, -- in-game waveform preview, no cue/seek control
    DirectorMeasuredPulse808 = true,
    DirectorPolyphonicScore809 = true,
    DirectorRehearsalCritic810 = true,
    DirectorMultiscaleAtlas811 = true,
    DirectorMultiscale811 = true,
    DirectorAudition812 = true,
    DirectorComposition813 = true,
    DirectorArrangementCritic815 = true,
    DirectorArrangementRehearsal823 = true, -- Pass823 Poke Rave-owned bounded offline bank-score chooser, never Battle Art.
    DirectorVisualHandoff847 = true, -- Pass847 atomic audio-deck identity and cosmetic-only crossfade.
    DirectorShowCraft828 = true, -- Pass828 Poke Rave-owned 32-bar artistic score audition; never Battle Art/Beat Maker.
    -- Pass821: these are Poke Rave's own source-qualified ray presentation
    -- helpers, never Battle Art modules. Resolving hostLib.require first
    -- yielded misleading missing-module warnings and 2 failed first probes
    -- per original-game boot despite both source files being installed.
    DirectorFixtureOptics820 = true,
    DirectorCoreLegibility820 = true,
    DirectorVirtualOptics713 = true, -- Pass713 existing-world virtual optics; Poke Rave source authority.
    DirectorBoundedCritic714 = true, -- Pass714 constant-work native final-output observer; read only.
    DirectorOpticalShutter484 = true, -- Poke Rave source-time physical shutter; never probe Battle Art first.
    DirectorBeamContinuity505 = true, -- Pass505 Poke Rave root: stable source dimmer; never query Battle Art host.
    DirectorShowCritic483 = true, -- Pass508 native rehearsal: read-only post-shutter critic belongs to Poke Rave.
    DirectorPostRenderCritic508 = true, -- Pass508 Poke Rave root: never ask Battle Art host for this QA observer.
    DirectorPhraseTiming510 = true, -- Pass510 Poke Rave root evidence-bound act timing; not Battle Art.
    DirectorPhraseCounterpoint509 = true, -- Pass509 Poke Rave root musical section composition; never ask BA.
    -- Pass529: director song evidence and physical motor target choreography
    -- belong to Poke Rave's root. Asking the Battle Art module loader first
    -- silently swallowed these real motor cues even when source QA passed.
    DirectorMelodicChoreography528 = true,
    DirectorSpectralCounterpoint528 = true,
    DirectorRigParticipation528 = true,
    DirectorParallelSpectralAtlas528 = true,
    DirectorLayeredThesis529 = true,
    DirectorSourceVoiceAtlas530 = true,
    DirectorSourceVoiceChoreography530 = true,
    DirectorPhraseRecurrenceAtlas531 = true,
    DirectorRepriseScore531 = true,
    DirectorVoicePhraseAtlas532 = true,
    DirectorVoicePhraseScore532 = true,
    DirectorFullSongEnsembleAtlas533 = true,
    DirectorFullSongEnsembleScore533 = true,
    DirectorKineticArrival534 = true,
    DirectorUnifiedStagecraft535 = true, -- Pass535 root owned, not Battle Art
    DirectorPolyphonicContinuity536 = true,
    DirectorCounterpointDuet537 = true,
    DirectorAutoRehearsal538 = true,
    DirectorThreeVoiceFugue539 = true,
    DirectorSceneWorld540 = true,
    DirectorRenderedRehearsal541 = true,
    DirectorRenderedRehearsalAtlas541 = true,
    DirectorPhysicalFollow542 = true,
    DirectorPhysicalFollow544 = true, -- Pass548: real moving-head source-concert follower lives in Poke Rave, never Battle Art.
    -- Pass630: all physical laser continuity/score modules belong to Poké Rave.
    -- The Battle Art host was queried first, producing false missing-file
    -- warnings and failed first-frame dependency probes on both native games.
    DirectorLaserContinuity613 = true,
    DirectorSparseSolos617 = true,
    DirectorWorldRayMotor615 = true,
    DirectorChoreographyCore619 = true,
    -- Pass871: root-owned original-song musical movement/physical target layers.
    -- The renderer lives in the voxel host but these modules belong to Poke Rave.
    -- An incorrect host-namespace lookup previously disabled live choreography.
    DirectorMotionStory871 = true,
    DirectorCueSentenceLibrary871 = true,
    DirectorMovementLexicon871 = true,
    DirectorMotionCritic871 = true,
    DirectorMovementComposer868 = true,
    DirectorLaserCatalog522 = true,
    DirectorArrangementAtlas850 = true,
    DirectorCognitionAtlas852 = true,
    DirectorAudioNarrativeAtlas863 = true,
    DirectorMusicalArcAtlas864 = true,
    DirectorMotionSentence830 = true,
    DirectorGroupCounterpoint831 = true,
    DirectorAutoGroove832 = true,
    DirectorMotionGrammar833 = true,
    DirectorMotionCritic834 = true,
    DirectorPCMTexture835 = true,
    DirectorLongformMovement836 = true,
    DirectorWorldMotionSafety837 = true,
    DirectorMotionQuality838 = true,
    DirectorCausalGrooveDynamics841 = true,
    DirectorHistoricalPhrasing842 = true,
    DirectorSectionComposition627 = true,
    DirectorSoloVoices628 = true,
    DirectorStoryArc631 = true,
    DirectorLightArray638 = true,
    RaveFloorContact639 = true,
    MonumentSongMoments640 = true,
    MonumentSourceCue659 = true, -- native root module; source-qualified sky lease
    MonumentSourceClock660 = true, -- post-conductor single major-event lease
    RaveMonumentWorldPlacement655 = true,
    -- Pass648 genuine native Yellow: the optical contact admission helper is
    -- owned by Poké Rave. Do not probe the Battle Art module namespace first.
    RaveContactAdmission645 = true,
    RaveNpcWorldBeat644 = true,
    RaveViewCulling556 = true, -- Pass556 render admission belongs to Poke Rave; never probe Battle Art.
    DirectorAccentDiscipline559 = true, -- PASS559 protected experimental module.
    DirectorAccentDiscipline560 = true, DirectorSourceClockWitness575 = true, -- PASS560 rare major source-proven room payoffs.
    DirectorProductionOwnership549 = true, -- Pass549: scene-owned bass/fog/gobo/EQ optics belong to Poke Rave.
    DirectorAutoRehearsalAtlas538 = true,
    DirectorSongManuscripts529 = true,
    MonumentDetailBudget523 = true,
    RaveFacade409 = true, -- Pass409 authored world facade sampler is root-owned; no Battle Art lookup.
    TranceCloudFX = true, -- Root-owned Poke Rave module; do not probe voxel-host lib/ first.
    SpectacleDirector = true, -- Director authority is Poke Rave, never the Battle Art host.
    RaveMusicLightAnalysis = true,
    -- Pass227: this property-only RAVE palette governor is a root module,
    -- never an extension supplied by BATTLE_ART's host namespace. Routing it
    -- through the host produced misleading protected "reinstall" warnings.
    DirectorAtmosColorGovernor = true,
    RaveVocabulary = true,
    RaveSpectrumAnalysis = true,
    LightProbeGrid = true,
    WorldTour = true,
    -- The map-wide projection planner ships with Poke Rave, not with the voxel host.
    ProjectionVenuePlanner = true,
    -- Pass699: these are Poke Rave song/laser authorities, never BATTLE_ART
    -- voxel geometry APIs. Resolve from the standalone mod before probing the
    -- voxel host or a sandboxed host module reports a spurious missing file.
    DirectorLongHorizon714 = true,
    DirectorDarkPreposition717 = true, -- Pass717 virtual-head cue authority is Poke Rave root-owned.
    DirectorCriticFeedback718 = true, -- Pass718 low-cost post-shutter feedback, not a Battle Art module.
    DirectorCriticSchedule725 = true, -- Pass725 future-only feedback source lease is Poke Rave owned.
    -- Pass779: shader/scene modules must resolve under Poke Rave, NOT under
    -- Battle Art's sandbox. A missing-host probe silently defeated real
    -- original-song motor choreography despite source-only tests passing.
    DirectorFestival50Score755 = true,
    DirectorFestival50WorldMotor778 = true,
    -- Pass803: sole Director aim authority must be loaded from Poké Rave,
    -- never the Battle Art host; an omitted ROOT_OWN route broke native.
    DirectorAimAuthority803 = true,
    DirectorCoreCoverage774 = true, -- private OFF-by-default research helper
    DirectorWorldBed749 = true, -- Pass749 AUTO source-owned world bed, never probe Battle Art namespace.
    DirectorTechniqueStory745 = true, -- Pass745 128-bar composition technique canon belongs to Poke Rave.
    DirectorPhraseComposer672 = true,
    DirectorFlashBudget674 = true,
    -- Pass861: these modules belong to the Poke Rave root. The world renderer
    -- executes within the Battle Art voxel bridge; probing its host namespace
    -- first silently kills real gameplay effects even though source tests pass.
    DirectorAutoAperture861 = true,
    LaserFamilyPermissions527 = true, -- root-owned diagnostic mask, never a host extension
    DirectorSupportDialogue537 = true, DirectorBeamSupport545 = true, DirectorPairTransaction546 = true, DirectorMotifRecall547 = true, DirectorMotifTreatment555 = true, DirectorLaserStory556 = true, DirectorDropPayoff568 = true, DirectorPayoffContrast563 = true, DirectorMajorSteam561 = true, DirectorMajorPayoff562 = true, DirectorSpectacle564 = true, DirectorSpectacleRenderer564 = true,
    LaserFamilyPalette531 = true, -- root-owned trial palette, never a companion extension
    DirectorRapidLaserFlash861 = true,
    DirectorTonalBounce861 = true, DirectorShowTracking875 = true,
    -- Pass877: proven cue curtains and sparse tonal heads belong to Poké Rave,
    -- not the Battle Art voxel host (avoid missing-module native warnings).
    DirectorRareBlackout877 = true, DirectorPianoMoments877 = true, DirectorVisibleNoteAccents880 = true,
    DirectorOpticalSustain682 = true,
    DirectorLaserFade486 = true,
    DirectorLaserPerformance499 = true, DirectorLaserEventAtlas499 = true, DirectorProduction488 = true, DirectorSequence493 = true, DirectorPhraseContinuity494 = true, DirectorLandmarkHierarchy495 = true, DirectorPhaser488 = true, DirectorRecordingEvidence488 = true, DirectorSceneCraft489 = true, DirectorSpatialScore490 = true, DirectorSupplementaryScore510 = true, DirectorFormation491 = true, DirectorHeldOptics491 = true, DirectorOpticalWidth492 = true,
    DirectorGoboMorph696 = true,
    -- Pass783: the isolated endpoint rasterizer is owned by Poke Rave itself,
    -- not the Battle Art voxel host; never probe host.require first.
    RaveLaserEndpointAA782 = true,
    RaveLaserCoherentReconstruction788 = true,
    RaveLaserPrefilter793 = true, -- Pass793 source-owned AA helper; never query Battle Art host first.
    RaveLaserCloudAltitudeGuard786 = true,
    -- Pass958 native Yellow: WorldFixtureOptics957 is owned by Poké Rave.
    -- Never ask a Battle Art host to load this root-only module; its sandbox
    -- correctly reports it missing and silently disables real 3D fixture beams.
    WorldFixtureOptics957 = true,
    -- Pass1036: the live Studio domain belongs to Poké Rave, never to the
    -- optional Battle Art voxel host. Its sandbox cannot read this module.
    -- Resolve from the root factory BEFORE host.require, including after
    -- source-clock/camera re-arm. Failed root loads still fail closed.
    LightFxPreviewDomain972 = true,
    CustomMusic = true, DirectorPCMIdentity495 = true, DirectorPCMIdentityAtlas495 = true,
  }

  local function finish(name, value)
    resolving[name] = nil
    own[name] = value
    return value
  end

  function W.require(name)
    if own[name] ~= nil then return own[name] end
    if resolving[name] then error("circular require " .. name, 0) end
    resolving[name] = true

    if OWN[name] then
      local ok, value = safe(function() return chunkFor(OWN[name])(W) end)
      if ok and value ~= nil then return finish(name, value) end
      resolving[name] = nil
      error(ok and (name .. " returned nil") or tostring(value), 0)
    end

    if ROOT_OWN[name] then
      local okRoot, valueRoot = safe(V.require, name)
      if okRoot and valueRoot ~= nil then return finish(name, valueRoot) end
      -- Do not fall through to a same-named host module: it is the wrong API.
      -- Clear the resolving marker so a module that appears later in startup can
      -- be retried on the next frame instead of being cached as a fake cycle.
      resolving[name] = nil
      error("DramalessAtmos: cannot resolve Weather FX root " .. tostring(name), 0)
    end

    -- Poke Rave standalone ships compatibility stubs for a small set of
    -- Weather-FX-only helpers. Resolve those stubs locally before asking the
    -- voxel host; probing a host for modules it is not expected to provide can
    -- emit misleading "reinstall the mod" warnings even though the standalone
    -- Poke Rave install is complete.
    if V.raveStandalone and STUBS[name] then
      local ok, value = safe(function() return chunkFor(STUBS[name])(W) end)
      if ok and value ~= nil then return finish(name, value) end
      resolving[name] = nil
      error(ok and (name .. " stub returned nil") or tostring(value), 0)
    end

    -- Host-owned rendering/voxel APIs are preferred for true extension points
    -- such as Voxel3D, Sky, ShadowMap and DayNight.
    if hostLib and hostLib.require then
      local ok, value = safe(hostLib.require, name)
      if ok and value ~= nil then return finish(name, value) end
    end

    if STUBS[name] then
      local ok, value = safe(function() return chunkFor(STUBS[name])(W) end)
      if ok and value ~= nil then return finish(name, value) end
      resolving[name] = nil
      error(ok and (name .. " stub returned nil") or tostring(value), 0)
    end

    -- Last resort for non-colliding Weather FX helpers. Failed lookups are
    -- deliberately NOT cached; startup/load-order races must be able to recover.
    local okOwn, valueOwn = safe(V.require, name)
    if okOwn and valueOwn ~= nil then return finish(name, valueOwn) end

    resolving[name] = nil
    error("DramalessAtmos: cannot resolve " .. tostring(name), 0)
  end

  W.data = hostLib and hostLib.data
  return W
end

function Atmos.benchmarkStats(out)
  out=out or {}
  local WPmod=nil
  safe(function()
    if Atmos._ns then WPmod=Atmos._ns.require("WorldPrecip") end
  end)
  if WPmod and WPmod.liveCounts then
    local ok,res=safe(WPmod.liveCounts,out)
    if ok and type(res)=="table" then return res end
  end
  return out
end

local function benchmarkModule()
  if Atmos._Benchmark~=nil then return Atmos._Benchmark or nil end
  local ok,m=safe(V.require,"Benchmark")
  Atmos._Benchmark=(ok and m) or false
  return m
end

local function clamp01(x)
  x=tonumber(x) or 0
  if x<0 then return 0 end
  if x>1 then return 1 end
  return x
end

local function smooth01(x)
  x=clamp01(x)
  return x*x*(3-2*x)
end

-- Conservative direct-sun line-of-sight test used only inside the narrow
-- direct-look glare cone. The sun/moon/star meshes are hardware depth-tested;
-- this companion check prevents the screen-space god-ray/whiteout response
-- from surviving when the SUN ITSELF is hidden by a building, terrain column,
-- or posed NPC. It runs only while looking inside the direct-sun optics cone.
local function sunBlockedByWorld(Voxel3D,sun)
  local e=Voxel3D and Voxel3D.eye
  if not (e and sun) then return false end
  local dx,dy,dz=tonumber(sun.dx) or 0,tonumber(sun.dy) or 0,tonumber(sun.dz) or 0
  local dl=math.sqrt(dx*dx+dy*dy+dz*dz); if dl<1e-7 then return false end
  dx,dy,dz=dx/dl,dy/dl,dz/dl

  local VS=Atmos._VoxelScene
  local function dims(map)
    if not map then return 0,0 end
    local w,h=tonumber(map.widthCells),tonumber(map.heightCells)
    if (not w or w<=0) and map.def then local v=tonumber(map.def.width); if v and v>0 then w=v*2 end end
    if (not h or h<=0) and map.def then local v=tonumber(map.def.height); if v and v>0 then h=v*2 end end
    return math.max(0,math.floor(w or 0)),math.max(0,math.floor(h or 0))
  end
  local function groundWorld(x,z)
    if not (VS and type(VS.groundAt)=="function") then return nil end
    local function sample(map,ox,oz)
      local w,h=dims(map); if w<=0 or h<=0 then return nil end
      local lx,lz=x-(tonumber(ox) or 0),z-(tonumber(oz) or 0)
      if lx<0 or lz<0 or lx>=w*16 or lz>=h*16 then return nil end
      local ok,v=safe(VS.groundAt,map,math.floor(lx/16),math.floor(lz/16))
      if ok and type(v)=="number" and v==v then return v end
      return nil
    end
    local v=sample(Atmos._lastMap,0,0); if v~=nil then return v end
    for _,nb in ipairs(Atmos._lastNeighbors or {}) do
      if nb and nb.map then v=sample(nb.map,nb.ox or 0,nb.oy or nb.oz or 0); if v~=nil then return v end end
    end
    return nil
  end

  -- Terrain/buildings: groundAt is the host's solid-column top authority.
  -- Start beyond the player's own cell and march only through the rendered
  -- neighborhood. A 4-unit step is comfortably below one voxel tile.
  if VS and type(VS.groundAt)=="function" then
    for t=8,320,4 do
      local x,y,z=(e[1] or 0)+dx*t,(e[2] or 0)+dy*t,(e[3] or 0)+dz*t
      local gh=groundWorld(x,z)
      if gh~=nil and gh>y+0.20 then return true end
    end
  end

  -- Posed NPCs: finite vertical cylinders matching the collision dimensions
  -- used by Weather FX leaf/NPC physics. This matters mostly for a low sun.
  local hx,hz=dx,dz; local h2=hx*hx+hz*hz
  if h2>1e-6 then
    local function blocksNpc(px,pz,y0,r,height)
      px,pz=tonumber(px),tonumber(pz); if not (px and pz) then return false end
      local ex,ez=(e[1] or 0),(e[3] or 0)
      local t=((px-ex)*hx+(pz-ez)*hz)/h2
      if t<=0 or t>220 then return false end
      local rx,rz=ex+hx*t-px,ez+hz*t-pz
      if rx*rx+rz*rz>(r or 6.4)^2 then return false end
      local yy=(e[2] or 0)+dy*t; y0=tonumber(y0) or 0
      return yy>=y0-0.25 and yy<=y0+(height or 17.5)+0.25
    end
    local posed=Atmos._lastPosed or {}
    if #posed>0 then
      for _,q in ipairs(posed) do
        local ent=q and q.entity
        if q and ent and ent~=Atmos._lastPlayer then
          local y0=(tonumber(q.gh) or 0)+(tonumber(q.lift) or 0)
          if blocksNpc((tonumber(q.px) or 0)+8,(tonumber(q.py) or 0)+8,y0,6.4,17.5) then return true end
        end
      end
    else
      local st=Atmos._lastState
      for _,ent in ipairs((st and st.entities) or {}) do
        if ent and ent~=Atmos._lastPlayer then
          local px=tonumber(ent.px) or (tonumber(ent.cellX) and tonumber(ent.cellX)*16)
          local pz=tonumber(ent.py) or (tonumber(ent.cellY) and tonumber(ent.cellY)*16)
          if px and pz then
            local y0=0
            if VS and type(VS.groundAt)=="function" and st and st.map and tonumber(ent.cellX) and tonumber(ent.cellY) then
              local ok,v=safe(VS.groundAt,st.map,tonumber(ent.cellX),tonumber(ent.cellY)); if ok and type(v)=="number" then y0=v end
            end
            if blocksNpc(px+8,pz+8,y0,6.4,17.5) then return true end
          end
        end
      end
    end
  end
  return false
end

-- True camera forward for optics. Several supported voxel hosts publish
-- `focus` as the player/world anchor rather than a look target, so eye->focus
-- can point almost straight down even while the player looks at the horizon.
-- Prefer explicit host camera vectors, then the host FirstPerson yaw/pitch,
-- and use eye->focus only when it is a plausible view ray.
local function cameraViewDirection(Voxel3D)
  if not Voxel3D then return nil end
  local cam=Voxel3D.camera
  local cf=cam and (cam.forward or cam.look)
  if type(cf)=="table" then
    local x,y,z=tonumber(cf[1]),tonumber(cf[2]),tonumber(cf[3])
    if x and y and z then local l=math.sqrt(x*x+y*y+z*z);if l>1e-6 then return x/l,y/l,z/l end end
  end
  local NS=Atmos._NightSky
  local FP=NS and NS._FirstPerson
  if FP and type(FP.yaw)=="number" then
    local yaw=FP.yaw;local pitch=type(FP.pitch)=="number" and FP.pitch or 0
    local cp=math.cos(pitch)
    return math.sin(yaw)*cp,-math.sin(pitch),math.cos(yaw)*cp
  end
  local e,fo=Voxel3D.eye,Voxel3D.focus
  if e and fo then
    local x,y,z=(tonumber(fo[1]) or 0)-(tonumber(e[1]) or 0),(tonumber(fo[2]) or 0)-(tonumber(e[2]) or 0),(tonumber(fo[3]) or 0)-(tonumber(e[3]) or 0)
    local h2=x*x+z*z;local l2=h2+y*y
    if l2>1e-8 and h2>=l2*.0625 then local l=math.sqrt(l2);return x/l,y/l,z/l end
  end
  -- A horizontal heading is still preferable to a bogus downward focus on
  -- hosts that omit pitch. It enables horizon-level sun optics; elevated-sun
  -- alignment remains conservative until the host supplies a full 3D vector.
  local lf=Voxel3D.lookFlat
  if type(lf)=="table" then
    local x,z=tonumber(lf[1]),tonumber(lf[3] or lf[2])
    if x and z then local l=math.sqrt(x*x+z*z);if l>1e-6 then return x/l,0,z/l end end
  end
  return nil
end
Atmos._cameraViewDirection=cameraViewDirection

-- Project a direct-look sun even on voxel hosts whose matrix format cannot be
-- consumed by NightSky.projectDirection. The normal host projector remains the
-- first choice; this basis fallback is only an optics fail-safe inside 18 deg.
local function fallbackSunScreen(Voxel3D,sun,w,h)
  local fx,fy,fz=cameraViewDirection(Voxel3D)
  if not (fx and sun) then return nil end
  local rx,ry,rz=-fz,0,fx;local rl=math.sqrt(rx*rx+rz*rz)
  if rl<1e-6 then rx,ry,rz=1,0,0 else rx,rz=rx/rl,rz/rl end
  local ux,uy,uz=fy*rz-fz*ry,fz*rx-fx*rz,fx*ry-fy*rx
  local dl=math.sqrt((sun.dx or 0)^2+(sun.dy or 0)^2+(sun.dz or 0)^2);if dl<1e-6 then return nil end
  local dx,dy,dz=(sun.dx or 0)/dl,(sun.dy or 0)/dl,(sun.dz or 0)/dl
  local front=dx*fx+dy*fy+dz*fz;if front<=.05 then return nil end
  local sx=(dx*rx+dy*ry+dz*rz)/front;local sy=(dx*ux+dy*uy+dz*uz)/front
  -- Approximate the common voxel camera's ~70 degree horizontal field only as
  -- fallback. The direct-look cone is narrow, so this remains close to centre.
  local tanHalf=math.tan(math.rad(35))
  return w*.5+(sx/tanHalf)*w*.5,h*.5-(sy/tanHalf)*h*.5
end
Atmos._fallbackSunScreen=fallbackSunScreen

-- Scene-level colour/glare pass for strict 3D. This is drawn into the voxel
-- scene itself after volumetric weather but before the host resolves its canvas.
-- It therefore grades only the rendered world, never menus/HUD/text boxes.
local function draw3dScenePost(Voxel3D,outdoor)
  if not outdoor or not (love and love.graphics and Voxel3D) then return end
  local w,h
  if Voxel3D.size then local ok,cw,ch=safe(Voxel3D.size); if ok then w,h=cw,ch end end
  w=tonumber(w) or 160; h=tonumber(h) or 144
  if w<=1 or h<=1 then return end

  local prevShader,prevDepth,prevWrite,prevBlend,prevAlpha,pr,pg,pb,pa
  safe(function() prevShader=love.graphics.getShader() end)
  safe(function() prevDepth,prevWrite=love.graphics.getDepthMode() end)
  safe(function() prevBlend,prevAlpha=love.graphics.getBlendMode() end)
  safe(function() pr,pg,pb,pa=love.graphics.getColor() end)
  safe(love.graphics.setShader)
  safe(love.graphics.setDepthMode)

  -- Match the legacy 2D PSYSTORM wash exactly, but apply it only to the voxel
  -- scene. The eased WeatherState.psy channel remains the intensity authority.
  local psy=0
  safe(function()
    local WS=V.require("WeatherState")
    if WS and type(WS.ch)=="table" then psy=tonumber(WS.ch.psy) or 0 end
  end)
  if tostring(Atmos._wxId or ""):upper()=="PSYSTORM" then psy=math.max(psy,.01) end
  if psy>.004 then
    -- Match the 2D Psychic Storm's additive violet emission, but keep it
    -- inside the voxel scene so HUD/menu layers are never tinted.
    safe(love.graphics.setBlendMode,"add","alphamultiply")
    safe(love.graphics.setColor,.42,.10,.55,math.min(.60,psy*.42))
    safe(love.graphics.rectangle,"fill",0,0,w,h)
    Atmos._lastPsyWash=math.min(.60,psy*.42)
  else
    Atmos._lastPsyWash=0
  end

  -- Direct-sun optics: no passive halo merely because the disc is on-screen.
  -- Rays begin only in a narrow centre-aim cone and ramp smoothly to a
  -- near-white sensor wash. Cloud transmission is the occlusion authority.
  local glare=0
  Atmos._lastLensFlareCount=0
  Atmos._lastSunGlareReason="inactive"
  safe(function()
    local C=V.require("Config")
    if C and type(C.visual)=="function" and not C.visual("glare") then Atmos._lastSunGlareReason="disabled";return end
    local screenScale=1
    local okS,S=pcall(V.require,"Settings")
    if okS and S and S.screenEffectsScale then screenScale=tonumber(S.screenEffectsScale()) or 1 end
    if screenScale<=0 then Atmos._lastSunGlareReason="screen-effects-off";return end
    local CE=V.require("CelestialEngine"); local st=CE and CE.state and CE.state(); local sun=st and st.sun
    if not (sun and Voxel3D.eye) then Atmos._lastSunGlareReason="camera-unavailable";return end
    -- 8.1.15: first-limb sunrise is the visibility authority. The solar centre
    -- can still be below the horizon while the upper limb is already visible,
    -- so do not gate glare/rays on sun.dy. This prevents a late optical pop.
    local discVis=clamp01(tonumber(st and st.solarDiscVisibility) or tonumber(sun.horizonFraction) or 0)
    local rise=clamp01(tonumber(st and st.solarRayRamp) or discVis)
    if (tonumber(sun.alpha) or 0)<=.01 or discVis<=0 or rise<=0 then Atmos._lastSunGlareReason="sun-not-visible";return end
    local fx,fy,fz=cameraViewDirection(Voxel3D)
    if not fx then Atmos._lastSunGlareReason="camera-forward-unavailable";return end
    local dot=math.max(-1,math.min(1,fx*(sun.dx or 0)+fy*(sun.dy or 0)+fz*(sun.dz or 0)))
    -- 8.1.26: optical response begins much earlier than the old 7.5-degree hard
    -- cone. Separate flare/ray/wash/whiteout bands make the approach gradual:
    -- faint lens response first, then rays, then a warm sensor wash, with true
    -- blinding whiteout reserved for increasingly direct staring.
    local angleDeg=math.deg(math.acos(dot))
    local glareStart=18.0; if angleDeg>=glareStart then Atmos._lastSunGlareReason="outside-look-cone";return end
    -- The visible disc is depth-tested. Gate the separate screen-space glare
    -- against the same world line of sight so a roof/wall/NPC cannot hide the
    -- sun while its god rays or whiteout keep shining through that occluder.
    if sunBlockedByWorld(Voxel3D,sun) then Atmos._lastSunGlareReason="world-occluded";return end
    local align=smooth01((glareStart-angleDeg)/glareStart)
    local rayAlign=smooth01((15.0-angleDeg)/13.0)
    local warmAlign=smooth01((13.0-angleDeg)/11.0)
    local whiteAlign=smooth01((11.5-angleDeg)/10.5)
    local trans=clamp01(tonumber(sun.discTransmission) or 1)^1.25; local bodyA=clamp01(tonumber(sun.alpha) or 0)
    glare=clamp01(align*trans*bodyA*rise)*screenScale; if glare<=.001 then Atmos._lastSunGlareReason="too-dim";return end
    local x,y; local NS=V.require("NightSky"); if NS and NS.projectDirection then x,y=NS.projectDirection(Voxel3D,sun.dx,sun.dy,sun.dz,w,h) end
    if not (x and y) then x,y=fallbackSunScreen(Voxel3D,sun,w,h) end
    if not (x and y) then Atmos._lastSunGlareReason="projection-failed";return end
    Atmos._lastSunGlareReason="drawing"

    -- 8.1.16 camera optics. Real lenses produce a compact bloom around the
    -- solar image plus faint ghost circles mirrored through the optical axis.
    -- They are gaze-, cloud-, body-alpha- and sunrise-ramp-gated by `glare`, so
    -- the effect cannot shine through clouds/geometry or pop on at sunrise.
    Atmos._lastLensFlareCount=0
    local flareStrength=(glare^1.30)*(.52+.48*rise)
    if flareStrength>.004 and love.graphics.circle then
      safe(love.graphics.setBlendMode,"add","alphamultiply")
      local function softDisc(px,py,rad,rr,gg,bb,aa)
        for ring=7,1,-1 do
          local t=ring/7; local fall=(1-t); local a0=aa*(.035+.19*fall*fall)
          safe(love.graphics.setColor,rr,gg,bb,a0)
          safe(love.graphics.circle,"fill",px,py,math.max(.6,rad*t))
        end
      end
      local minDim=math.max(1,math.min(w,h))
      -- Sensor bloom is compact enough to preserve photosphere detail.
      softDisc(x,y,minDim*.071,1.0,.84,.42,flareStrength*.46)
      softDisc(x,y,minDim*.042,1.0,.97,.78,flareStrength*.36)
      local cx,cy=w*.5,h*.5; local vx,vy=cx-x,cy-y
      local ghosts={
        {.34,.026,1.00,.62,.58,.22},
        {.63,.044,.62,.88,1.00,.16},
        {.91,.021,.78,1.00,.86,.14},
        {1.18,.058,.70,.82,1.00,.13},
        {1.47,.032,1.00,.72,.82,.12},
        {1.76,.074,.70,.92,.96,.085},
      }
      for i=1,#ghosts do
        local g=ghosts[i]; softDisc(x+vx*g[1],y+vy*g[1],minDim*g[2],g[3],g[4],g[5],flareStrength*g[6])
      end
      Atmos._lastLensFlareCount=#ghosts
    end
    local rays=(rayAlign^1.25)*trans*bodyA*rise
    if rays>.004 then
      safe(love.graphics.setBlendMode,"add","alphamultiply"); local extent=math.sqrt(w*w+h*h)*1.18; local TAU=math.pi*2
      for i=1,28 do
        local ang=(i-1)*(TAU/28)+math.sin(i*3.71)*.045; local spread=.012+.018*((i*37)%11)/10; local len=extent*(.72+.40*((i*53)%17)/16)
        local aa,bb=ang-spread,ang+spread; local x1,y1=x+math.cos(aa)*len,y+math.sin(aa)*len; local x2,y2=x+math.cos(bb)*len,y+math.sin(bb)*len
        safe(love.graphics.setColor,1,.94,.72,rays*(.020+.024*((i*29)%13)/12)); safe(love.graphics.polygon,"fill",x,y,x1,y1,x2,y2)
      end
    end
    local white=(whiteAlign^1.55)*trans*bodyA*rise; local warm=(warmAlign^1.30)*trans*bodyA*rise
    safe(love.graphics.setBlendMode,"alpha","alphamultiply"); safe(love.graphics.setColor,1,.91,.66,math.min(.38,warm*.32)); safe(love.graphics.rectangle,"fill",0,0,w,h)
    safe(love.graphics.setColor,1,.995,.965,math.min(.94,white*.94)); safe(love.graphics.rectangle,"fill",0,0,w,h)
  end)
  Atmos._lastSunGlare=glare

  if prevShader then safe(love.graphics.setShader,prevShader) else safe(love.graphics.setShader) end
  if prevDepth then safe(love.graphics.setDepthMode,prevDepth,prevWrite) else safe(love.graphics.setDepthMode,"lequal",true) end
  if prevBlend then safe(love.graphics.setBlendMode,prevBlend,prevAlpha) end
  if pr then safe(love.graphics.setColor,pr,pg,pb,pa) end
end
Atmos._draw3dScenePost=draw3dScenePost

local function drawWorldCelestial()
  local Voxel3D=Atmos._Voxel3D
  if not (Atmos._drawing and celestialWorldWanted() and Voxel3D and Voxel3D.vp) then
    Atmos._worldCelestialDrew=false
    return false
  end
  Atmos._worldCelestialDrew=false
  safe(function()
    if not Atmos._NightSky then Atmos._NightSky=V.require("NightSky") end
    local NS=Atmos._NightSky; if not NS then return end
    attachNightSkyHost(NS)
    local cw,ch; if Voxel3D.size then local good,w0,h0=safe(Voxel3D.size); if good then cw,ch=w0,h0 end end
    local tt=(Atmos._forest and Atmos._forest.time) or 0
    local CR2=V.require("CelestialRenderer2")
    local drew=CR2 and CR2.drawProjected and CR2.drawProjected(Voxel3D,tt,cw,ch) or false
    Atmos._worldCelestialDrew=drew and true or false
    Atmos._celestialBackgroundDrew=Atmos._worldCelestialDrew
  end)
  return Atmos._worldCelestialDrew
end

local function drawInScene()
  if not Atmos._drawing then return end
  local fullWeather=want3d()
  local cloudWeather=clouds3dWanted()
  local raveWeather=raveShowWanted()
  if not fullWeather and not cloudWeather and not raveWeather then return end
  Atmos._raveDrawAttemptCount=(Atmos._raveDrawAttemptCount or 0)+(raveWeather and 1 or 0)
  safe(function()
    local TOD = V.require("TimeOfDay")
    local night = TOD and (TOD.pin == "NITE" or TOD.tod == "NITE" or (TOD.isNight and TOD.isNight()))
    package.loaded._WX_NIGHT = night and true or false
  end)
  local cin = Atmos._cin
  local Voxel3D = Atmos._Voxel3D
  if not (cin and Voxel3D and Voxel3D.vp) then return end

  -- Animation clock is advanced in Atmos.update(dt). Do not call
  -- ForestAtmos.update(0) here — that was a no-op that invited TOD snaps.

  -- Align light-shaft shear with the host sun/moon *this frame*.
  -- Cache DayNight/ShadowMap on Atmos so we never hostLib.require per frame.
  if not V.raveStandalone then safe(function()
    if not Atmos._DayNight or not Atmos._ShadowMap then
      local hostLib = Atmos._hostLib
      if not hostLib then return end
      if not Atmos._DayNight then
        local ok, DN = safe(hostLib.require, "DayNight")
        if ok then Atmos._DayNight = DN end
      end
      if not Atmos._ShadowMap then
        local ok, SM = safe(hostLib.require, "ShadowMap")
        if ok then Atmos._ShadowMap = SM end
      end
    end
    local DayNight, ShadowMap = Atmos._DayNight, Atmos._ShadowMap
    if not ShadowMap then return end
    -- ONE celestial-shadow authority only. Older revisions wrote the raw
    -- TimeOfDay/CelestialBodies shear here, then DayNight.applyRig wrote the
    -- smoothed CelestialEngine shear later in the same frame. Because the raw
    -- clock is slightly ahead of the presentation clock, the visible shadow
    -- could twitch forward, be corrected backward, then step forward again.
    -- Read the same frame-smoothed rig used everywhere else instead.
    local kx, kz
    safe(function()
      local CE = V.require("CelestialEngine")
      if CE and CE.shadowRig then kx, kz = CE.shadowRig() end
    end)
    if type(kx) ~= "number" and DayNight and DayNight.shearAt then
      kx, kz = DayNight.shearAt(nil)
    end
    if type(kx) == "number" and type(kz) == "number" then
      ShadowMap.KX, ShadowMap.KZ = kx, kz
    end
  end) end

  local map = Atmos._lastMap
  local outdoor = Atmos._lastOutdoor
  if outdoor == nil then outdoor = true end

  local prevBlend, prevAlpha
  safe(function()
    prevBlend, prevAlpha = love.graphics.getBlendMode()
  end)
  local pr, pg, pb, pa
  safe(function() pr, pg, pb, pa = love.graphics.getColor() end)

  -- 8.0.4/8.1.67 celestial occlusion authority. Celestial presentation is
  -- independently selectable from weather presentation; when enabled, project
  -- the infinite vault after world depth exists even if precipitation remains 2D.
  -- Preserve historical full-3D behavior; in mixed 2D-weather mode only draw
  -- the celestial vault when its own CELESTIAL RENDERING setting requests 3D.
  if not V.raveStandalone and (fullWeather or celestialWorldWanted()) then drawWorldCelestial() end

  -- A primary rainbow is sky geometry, not a screen overlay. Draw it after the
  -- far celestial vault (so terrain/buildings can depth-occlude it) and before
  -- clouds/weather (so a surviving cloud bank can naturally hide parts of it).
  if fullWeather and not V.raveStandalone then
    safe(function()
      local RB=Atmos._ns and Atmos._ns.require("Rainbow3D")
      if RB and RB.draw then RB.draw(Voxel3D) end
    end)
  end

  local BM=benchmarkModule()
  if BM and BM.beginAtmos then BM.beginAtmos() end
  local ok, err = safe(function()
    if cin.draw then
      local policy=Atmos._drawPolicy or {};Atmos._drawPolicy=policy
      local raveBattle,animeField=raveBattleContext()
      policy.weather3d=fullWeather;policy.clouds3d=cloudWeather;policy.rave3d=raveWeather;policy.raveOnly=V.raveStandalone==true
      policy.raveBattle=V.raveStandalone==true and raveBattle or false
      policy.animeFieldBattle=V.raveStandalone==true and animeField or false
      cin.draw(map, outdoor, Atmos._lastNeighbors, Atmos._lastPosed, Atmos._lastPlayer, Atmos._lastState, policy)
    end
  end)
  if BM and BM.endAtmos then BM.endAtmos() end
  if not ok then
    Atmos._lastDrawError = tostring(err)
    safe(function() if cin.markFrameFailed then cin.markFrameFailed() end end)
    -- An exception before CinematicAtmos reaches its own precipitation guard
    -- must revoke LAST FRAME'S draw proof. Otherwise Draw.lua can suppress the
    -- 2D safety layer using stale counters while the whole 3D pass is broken.
    safe(function()
      if Atmos._ns then
        local WPmod = Atmos._ns.require("WorldPrecip")
        if WPmod and WPmod.markDrawFailed then WPmod.markDrawFailed() end
      end
    end)
  else
    local sub = nil
    if cin.drawErrors then safe(function() sub = cin.drawErrors() end) end
    Atmos._lastDrawError = sub
  end

  -- Gale funnels are true world geometry, so buildings/actors can occlude them
  -- through the same scene depth buffer. They are drawn after the cloud/weather
  -- body and before transient NPC lightning reaction overlays.
  if fullWeather and not V.raveStandalone then
    local T3=Atmos._tornado3dForRuntime()
    if T3 and T3.draw then safe(T3.draw,Voxel3D) end
  end

  -- A lightning-char overlay is deliberately independent of the atmosphere
  -- subpasses. It redraws only an already-rendered NPC and expires in memory;
  -- no host sprite, texture or entity state is ever mutated.
  if fullWeather and not V.raveStandalone then
    local NL = Atmos._npcLightningForRuntime()
    if NL and NL.draw then safe(NL.draw,Voxel3D) end
  end

  -- Final 3D-only scene colour/lens response: PSYSTORM violet wash and
  -- camera-facing solar glare. This remains under the game's HUD/UI because it
  -- is composited into the voxel scene before endScene resolves the canvas.
  if fullWeather and not V.raveStandalone then safe(draw3dScenePost,Voxel3D,outdoor) end

  safe(love.graphics.setShader)
  if prevBlend then safe(love.graphics.setBlendMode, prevBlend, prevAlpha) end
  if pr then safe(love.graphics.setColor, pr, pg, pb, pa) end
  safe(love.graphics.setDepthMode, "lequal", true)
end

function Atmos.install()
  if Atmos._ready and Atmos._active then return true end
  Atmos._ready = true
  Atmos._active = false
  Atmos._drawing = false

  local host, hostId = findHost()
  if not host then
    Atmos._reason = "no-3d-voxel-host"
    return false
  end
  Atmos._hostId = hostId

  -- The voxel host supplies the clock when available, but Weather FX keeps
  -- astronomy active and derives the physical light rig from that shared clock.
  safe(function()
    local TOD = V.require("TimeOfDay")
    if TOD and TOD.setHostOwnsClock then
      TOD.setHostOwnsClock(true)
    end
  end)
  if not (host.exports and host.exports.lib) then
    Atmos._reason = "host-missing-exports-lib"
    return false
  end

  local hostLib = host.exports.lib
  Atmos._hostLib = hostLib
  -- Pass332: FlatWorldInteraction MUST receive the actual installed Battle
  -- Art geometry resolver. Poke Rave standalone W.require("TileShape") is a
  -- compatibility stub with forMap()={}, intentionally incapable of telling
  -- tree, roof and real ground apart. It is NOT a source for laser placement.
  -- Resolve once at install, never by probing private ROM or regenerating
  -- terrain, and leave unavailable hosts unclassified rather than inventing
  -- surface data. Weather FX's other private namespace stub consumers remain
  -- unchanged.
  Atmos._FlatTileShape = nil
  if hostLib and type(hostLib.require)=="function" then
    local okTS,hostTS=safe(hostLib.require,"TileShape")
    if okTS and type(hostTS)=="table" and type(hostTS.forMap)=="function"
       and type(hostTS.at)=="function" then
      Atmos._FlatTileShape=hostTS
    end
  end
  -- Grid movement uses movement.speed. Dramatic/first-person free-move hosts
  -- bypass that step hook, so install an in-memory wrapper over their own
  -- movement vector when the optional FreeMove seam exists. No host file is
  -- edited and unsupported hosts simply keep the normal grid hook.
  if not V.raveStandalone then safe(function()
    local WP=V.require("WindPlayer")
    if WP and WP.installFreeMove then WP.installFreeMove(hostLib) end
  end) end
  local W = buildNamespace(hostLib)
  -- Keep the namespace reachable: handlesSnow() has to be able to ask
  -- WorldPrecip whether it is actually drawing before it suppresses the 2D
  -- layer. Without this it could only guess, which is why it gave up and
  -- returned a hardcoded false.
  Atmos._ns = W
  W.weatherFxId = Atmos._wxId or "CLEAR"

  local okV, Voxel3D = safe(function() return W.require("Voxel3D") end)
  if not okV or not Voxel3D or not Voxel3D.endScene then
    Atmos._reason = "Voxel3D-unavailable"
    return false
  end
  Atmos._Voxel3D = Voxel3D

  -- 8.1.66: install the conformal snow-surface repaint at the host's own
  -- Voxel3D draw seam. The wrapper identifies cached TERRAIN meshes by object
  -- identity and redraws those exact vertices only; no host atlas/mesh/map file
  -- is mutated and unsupported hosts fail open to their untouched render path.
  if not V.raveStandalone then safe(function()
    local SSP=V.require("SnowSurfacePaint")
    if SSP and SSP.install then SSP.install(hostLib,Voxel3D,host) end
  end) end

  -- In-memory celestial rig adapter. Weather FX owns the compatible shadow map
  -- when the host exposes the standard caster API, while DayNight consumes the
  -- same physical sun/moon direction and tint. No host file/save is edited.
  safe(function()
    local DayNight=hostLib.require("DayNight")
    local ShadowMap=hostLib.require("ShadowMap")
    if not (DayNight and ShadowMap) or DayNight._wxCelestialWrapped then return end
    DayNight._wxCelestialWrapped=true

    -- Weather FX now owns the shadow-map implementation itself. Voxel hosts
    -- keep submitting their normal terrain/building/tree/NPC/player casters
    -- through the same public ShadowMap table, so compatibility stays intact,
    -- but the host no longer owns the texture, projection, cache or GPU pass.
    -- This is an in-memory replacement only; no companion-mod file is edited.
    safe(function()
      local WXShadow=V.require("WeatherShadowMap")
      if WXShadow and WXShadow.install then
        local installed,why=WXShadow.install(hostLib,ShadowMap)
        if not installed then ShadowMap._wxInstallReason=tostring(why or "declined") end
      end
    end)
    local origApply=DayNight.applyRig
    local origTint=DayNight.tint
    local origBody=DayNight.body
    local origBodyAt=DayNight.bodyAt
    local origGlow=DayNight.glow
    local origShear=DayNight.shearAt
    function DayNight.applyRig(outdoor,...)
      local ret
      if origApply then ret=origApply(outdoor,...) end
      if outdoor then
        safe(function()
          local CE=V.require("CelestialEngine")
          local kx,kz,a=CE and CE.shadowRig and CE.shadowRig()
          if type(kx)=="number" and type(kz)=="number" then
            ShadowMap.KX,ShadowMap.KZ=kx,kz
            Voxel3D.SHADOW_KX,Voxel3D.SHADOW_KZ=kx,kz
          end
          if type(a)=="number" then Voxel3D.SHADOW_ALPHA=a end
        end)
      end
      return ret
    end
    local raveTintScratch={1,1,1}
    local function venueTint(base)
      if not (V.raveStandalone and tostring(Atmos._wxId or ""):upper()=="RAVE") then return base end
      local exposure=tonumber(Atmos._raveVenueExposure) or .88
      raveTintScratch[1]=(tonumber(base and base[1]) or 1)*exposure
      raveTintScratch[2]=(tonumber(base and base[2]) or 1)*exposure
      raveTintScratch[3]=(tonumber(base and base[3]) or 1)*exposure
      return raveTintScratch
    end
    function DayNight.tint(outdoor,...)
      local base=nil
      if outdoor then
        local ok,CE=safe(V.require,"CelestialEngine")
        if ok and CE and CE.hostTint then
          local ok2,t=safe(CE.hostTint); if ok2 and type(t)=="table" then base=t end
        end
      end
      if not base and origTint then base=origTint(outdoor,...) end
      return venueTint(base or {1,1,1})
    end
    function DayNight.shearAt(t,...)
      local ok,CE=safe(V.require,"CelestialEngine")
      if ok and CE and CE.shadowRig then
        local ok2,kx,kz=safe(CE.shadowRig); if ok2 and type(kx)=="number" then return kx,kz,false end
      end
      return origShear and origShear(t,...) or 0,0,false
    end
    local function wxBody()
      local ok,CB=safe(V.require,"CelestialBodies")
      if ok and CB and CB.bodies then
        local ok2,b=safe(CB.bodies)
        if ok2 and b then
          local sun=b.sun
          -- Keep the host-facing body on the sun for the complete limb-contact
          -- interval. Otherwise the brighter moon can win slightly before the
          -- solar halo reaches zero, and host water/reflection code immediately
          -- suppresses solar glow when `body.moon` flips true.
          if sun and ((tonumber(sun.horizonFraction) or 0)>0 or (tonumber(sun.haloStrength) or 0)>0.0001)
             and (tonumber(sun.discTransmission) or 1)>0.02 then
            return sun
          end
          local body=((b.moon and (b.moon.intensity or 0)>(b.sun.intensity or 0)) and b.moon or b.sun)
          if body and (body.horizonFraction~=nil and (tonumber(body.horizonFraction) or 0)>0 or (body.alpha or 0)>0.02) then return body end
        end
      end
    end
    function DayNight.body(t,...)
      local body=wxBody()
      if body then
        return {dx=body.dx,dy=body.dy,dz=body.dz,moon=body.kind=="moon",_wx=true,
          phase=body.phase,illumination=body.illumination,color=body.color}
      end
      return origBody and origBody(t,...) or nil
    end
    function DayNight.bodyAt(t,...)
      local body=wxBody()
      if body then
        -- Preserve the host's bodyAt shape (azimuth°, elevation°, isMoon) and
        -- append phase as a harmless fourth value for water/companion users.
        return math.deg(body.azimuth or body.theta or 0),
          math.deg(body.altitude or body.el or 0), body.kind=="moon", body.phase
      end
      return origBodyAt and origBodyAt(t,...) or 0,0,false,nil
    end
    function DayNight.glow(t,...)
      -- Weather FX owns the visible celestial bodies. Keep host halo/glow off;
      -- atmospheric sunrise/set colour is handled by SmoothSky/AtmosphereModel,
      -- and direct staring is handled by the narrow-angle god-ray pass above.
      local ok,CE=safe(V.require,"CelestialEngine")
      if ok and CE and CE.state then local ok2,st=safe(CE.state); if ok2 and st and (st.sun or st.moon) then return 0,nil end end
      return origGlow and origGlow(t,...) or 0,nil
    end
  end)

  -- CinematicAtmos draws through beginEffect/endEffect (Dramatic Shape API).
  -- Dramaless does not define them; install safe in-memory polyfills so
  -- clouds/rays/rain can bind shaders without editing the host mod on disk.
  if type(Voxel3D.beginEffect) ~= "function" then
    function Voxel3D.beginEffect(shader)
      if not Voxel3D.vp then return false end
      if shader then
        local ok = safe(love.graphics.setShader, shader)
        if not ok then return false end
      end
      -- Keep depth test; do not write depth for translucent volumes.
      safe(love.graphics.setDepthMode, "lequal", false)
      return true
    end
  end
  if type(Voxel3D.endEffect) ~= "function" then
    function Voxel3D.endEffect()
      safe(love.graphics.setShader)
      safe(love.graphics.setDepthMode, "lequal", true)
    end
  end

  -- Scene-start wrapper now only clears celestial proof. The actual celestial
  -- draw happens from drawInScene() immediately before endScene, after world
  -- depth exists. Keeping this hook preserves frame ownership/debug semantics
  -- without reintroducing an unoccluded background copy.
  if type(Voxel3D.beginScene)=="function" and not Atmos._origBeginScene then
    Atmos._origBeginScene=Voxel3D.beginScene
    function Voxel3D.beginScene(...)
      Atmos._celestialBackgroundDrew=false
      Atmos._worldCelestialDrew=false
      -- Battle Art 1.10.4 beginScene(w,h,cx,cy,vw,vh,clear,slot,...) names
      -- the primary staged arena "battle". Capture the slot before the host
      -- binds its target. Anime Realism FIELD does not stage an OverworldBattle;
      -- it remains the normal VoxelScene path and is detected from its live
      -- BattleState flags below.
      local slot=select(8,...)
      Atmos._sceneSlot=type(slot)=="string" and slot or nil
      local battle,anime=raveBattleContext()
      Atmos._sceneBattle=(Atmos._sceneSlot=="battle") or battle
      Atmos._sceneAnimeField=anime and true or false
      return Atmos._origBeginScene(...)
    end
  end
  -- Optional fields some Kanto draws read; never crash if absent.
  if Voxel3D.focus == nil then Voxel3D.focus = { 0, 0, 0 } end
  if Voxel3D.eye == nil then Voxel3D.eye = { 0, 40, 0 } end

  if not V.raveStandalone then
    local okF, forest = safe(function() return W.require("ForestAtmos") end)
    if okF then Atmos._forest = forest end
  end

  local okC, cin = safe(function() return W.require("CinematicAtmos") end)
  if not okC or not cin then
    Atmos._reason = "CinematicAtmos-load-failed: " .. tostring(cin)
    return false
  end
  Atmos._cin = cin
  if Atmos._visualAuditStructure then cin._visualAuditForcedProgram=Atmos._visualAuditStructure end

  -- WorldPrecip is not optional in a full 3D atmosphere. Older builds allowed
  -- CinematicAtmos to swallow a WorldPrecip compile/load error and silently
  -- fall back to the legacy rain-only renderer. The result looked deceptively
  -- half-working: rain rendered while snow/hail/sand/leaves/ash could never
  -- spawn because their simulator did not exist. Validate it during install so
  -- a broken precipitation module makes the 3D bridge fail closed instead of
  -- masquerading as a healthy rain-only 3D implementation.
  if not V.raveStandalone then
    local okWP, wpOrErr = safe(function() return W.require("WorldPrecip") end)
    if not okWP or not wpOrErr then
      Atmos._reason = "WorldPrecip-load-failed: " .. tostring(wpOrErr)
      Atmos._active = false;Atmos._drawing = false;return false
    end
    Atmos._worldPrecip = wpOrErr;Atmos._worldPrecipNs = Atmos._ns
    safe(function() Atmos._distant = W.require("DistantWorld") end)
    safe(function() Atmos._horizon = W.require("HorizonApron") end)
  else
    Atmos._worldPrecip=nil;Atmos._worldPrecipNs=nil;Atmos._distant=nil;Atmos._horizon=nil
  end

  -- Night stars/planets + greyer rain sky via one Sky.paint wrap (host only).
  if not Atmos._skyWrapped then
    local okSky, Sky = safe(function() return hostLib.require("Sky") end)
    if okSky and Sky and type(Sky.paint) == "function" then
      local NightSky
      safe(function()
        local src = mod:read("lib/NightSky.lua")
        if not src then return end
        NightSky = assert((loadstring or load)(src, "@NightSky"))(V)
      end)
      local origPaint = Sky.paint
      -- Gen2 Sky.paint may pass extra args (top, axis, ray); always forward them.
      function Sky.paint(w, h, sky, horizonY, cell, body, ...)
        local skyArg = sky
        if NightSky and sky and sky.bands and Atmos._cin and Atmos._cin.skyWeather then
          local ok, info = safe(Atmos._cin.skyWeather)
          if ok and info then
            local copy = {}
            for k, v in pairs(sky) do copy[k] = v end
            copy.bands = NightSky.applyWeatherBands(sky.bands, info)
            skyArg = copy
          end
        end
        -- Never forward host DayNight body (wrong axis). Leave body to outer
        -- Weather FX wrap (main) which injects CelestialBodies positions.
        local result = origPaint(w, h, skyArg, horizonY, cell, nil, ...)
        attachNightSkyHost(NightSky)
        -- main.lua owns the final Weather FX night-sky draw when its shared
        -- Sky wrapper is installed.  This wrapper still applies Dramaless
        -- weather bands, but must not paint the same stars/planets a second
        -- time.  Check dynamically so install order cannot change ownership.
        if not Sky._wxNightWrapped and not celestialWorldWanted() then
          -- 2D presentation only. Active voxel presentation owns celestial
          -- bodies exclusively in the beginScene projected-world background stage.
          local showStars = NightSky and NightSky.isNight and NightSky.isNight(nil)
          if NightSky and showStars then
            local edge
            safe(function() edge = Sky.region(h, horizonY) end)
            local t = (Atmos._forest and Atmos._forest.time) or 0
            safe(NightSky.draw, w, h, edge or (h * 0.42), nil, t)
          end
        end
        return result
      end
      Atmos._skyWrapped = true
    end
  end

  -- Capture scene context from VoxelScene.render by wrapping it when available
  local okS, VoxelScene = safe(function() return hostLib.require("VoxelScene") end)
  if okS and VoxelScene then Atmos._VoxelScene=VoxelScene end
  Atmos._haveVoxelSceneRender=okS and VoxelScene and type(VoxelScene.render)=="function" or false
  if not V.raveStandalone then
    publishWaterHostCaps(hostId,hostLib,okS and VoxelScene or nil)
    safe(wrapHostVoidUnderlay,hostLib)
  end

  -- Current Battle Art resolves its live actor poses into a private `posed`
  -- buffer inside VoxelScene.render(); it intentionally does not publish that
  -- list on state.posed. Use Battle Art's public CharacterRenderers.afterActors
  -- extension seam to observe exactly the NPC records the host just rendered.
  -- The host module owns the registration. A small module slot lets hot reloads
  -- replace the delegate without stacking duplicate renderer entries.
  if not V.raveStandalone then safe(function()
    local CharacterRenderers = hostLib.require("CharacterRenderers")
    if not (CharacterRenderers and type(CharacterRenderers.register)=="function") then return end
    CharacterRenderers._weatherFxNpcLightningObserver = function(context)
      if type(context)=="table" then
        -- Also publish the host-resolved pose list into the atmosphere frame
        -- context before wrapped Voxel3D.endScene() runs drawInScene().
        Atmos._lastPosed = context.posed or Atmos._lastPosed
        Atmos._lastState = context.state or Atmos._lastState
        Atmos._lastPlayer = context.player or Atmos._lastPlayer
      end
      local NL = Atmos._npcLightningForRuntime()
      if NL and NL.observeActors then safe(NL.observeActors,context) end
    end
    if not CharacterRenderers._weatherFxNpcLightningObserverRegistered then
      local handle = CharacterRenderers.register({
        id = "weather_fx_npc_lightning_observer",
        name = "Weather FX NPC Lightning Observer",
        apiVersion = CharacterRenderers.API_VERSION or 1,
        priority = -100000,
        afterActors = function(context)
          local fn = CharacterRenderers._weatherFxNpcLightningObserver
          if type(fn)=="function" then fn(context) end
          -- Observer only: never claim or replace host character rendering.
          return false
        end,
      })
      if handle then CharacterRenderers._weatherFxNpcLightningObserverRegistered = handle end
    end
  end) end
  if okS and VoxelScene and VoxelScene.render and not Atmos._wrappedScene then
    local orig = VoxelScene.render
    -- Forward every host render argument. Dramatic Shape 1.9.x and current
    -- PotatoVoxel add an optional `eyes`/multi-view argument after paletteFor;
    -- future hosts may append more. Weather FX only observes scene state and
    -- must never truncate the host's render contract.
    VoxelScene.render = function(state, w, h, vw, vh, paletteFor, ...)
      -- 1.1.11 standalone fast path: Poke Rave only needs scene context and the
      -- host depth pass. Do not run Weather FX water/tornado/snow/wind observers.
      if V.raveStandalone then
        if state then
          Atmos._lastMap=state.map;Atmos._lastNeighbors=state.neighbors;Atmos._lastPosed=state.posed;Atmos._lastPlayer=state.player;Atmos._lastState=state
          -- Pass137: the standalone fast path must register the exact rendered
          -- voxel scene before lasers and World Tour consume observed map origins.
          -- This is a read-only scene observation; do not revive the weather-only
          -- water, snow, tornado or wind observers skipped by this fast path.
          safe(function()
            local WS=V.require("WeatherWorldSpace")
            if WS and WS.observeVoxelState then WS.observeVoxelState(state) end
          end)
          local outdoor=true
          safe(function()
            local Scene=V.require("Scene")
            outdoor=resolveWeatherOutdoor(Scene)
            -- Preserve the established canopy-atmosphere exception exactly; the
            -- standalone fast path skips only dormant Weather FX observers.
            if outdoor == false and Scene and Scene.now and Scene.now.visible~="battle" and Scene.now.mapId then
              local DN=hostLib.require("DayNight")
              if DN and DN.isCanopy and state.map and DN.isCanopy(state.map) then outdoor=true end
            end
          end)
          Atmos._lastOutdoor=outdoor
          -- Poke Rave 1.1.36: the standalone fast path still needs the cheap
          -- flat-world surface observer. Laser first-hit clipping, floor contact
          -- and WORLD LIGHTING bounce all consume this cached footprint. This is
          -- read-only and does not re-enable Weather FX water/tornado/snow/wind.
          safe(function()
            local FW=V.require("FlatWorldInteraction")
            if not Atmos._FlatTileShape and not V.raveStandalone then local okTS,TS=safe(W.require,"TileShape");if okTS then Atmos._FlatTileShape=TS end end
            if FW and FW.observeVoxel then FW.observeVoxel(state,VoxelScene,Atmos._FlatTileShape) end
          end)
        end
        -- Poke Rave 1.1.34: temporarily wrap ONLY qualified human NPC pose()
        -- methods for this voxel render. The engine's real positions never move.
        -- Restore before returning or rethrowing so no gameplay/2D call can
        -- observe the presentation-only bounce wrapper.
        local bounceRestore=nil
        if state then
          local okB,restore=safe(installRaveNpcPoseBounce,state)
          if okB and type(restore)=="function" then bounceRestore=restore end
        end
        local wasInside=Atmos._insideVoxelSceneRender;Atmos._insideVoxelSceneRender=true
        local okR,r1,r2,r3,r4,r5=safe(orig,state,w,h,vw,vh,paletteFor,...)
        Atmos._insideVoxelSceneRender=wasInside
        if bounceRestore then safe(bounceRestore) end
        if not okR then error(r1,0) end
        if raveNpcViewCull and state then safe(function()
          local fp=nil
          if Atmos._hostLib and type(Atmos._hostLib.require)=="function" then
            local okFP,part=safe(Atmos._hostLib.require,"FirstPerson")
            if okFP then fp=part end
          end
          raveNpcViewCull.noteRenderedFrame(Voxel3D,state,fp)
        end) end
        return r1,r2,r3,r4,r5
      end
      Atmos._waterFrame=(Atmos._waterFrame or 0)+1
      Atmos._hostWaterCalled=false
      Atmos._wxWaterDrawn=false
      resetVoidPreflight()
      if state then
        Atmos._lastMap = state.map
        Atmos._lastNeighbors = state.neighbors
        Atmos._lastPosed = state.posed
        Atmos._lastPlayer = state.player
        Atmos._lastState = state
        local NL = Atmos._npcLightningForRuntime()
        if NL and NL.observe then safe(NL.observe,state) end
        -- Feed one shared flat-world footprint classifier from the exact voxel
        -- state the host is about to draw. Tornado/wind/shelter systems only
        -- observe this data; no host map or geometry is modified.
        safe(function()
          local FW=V.require("FlatWorldInteraction")
          if not Atmos._FlatTileShape and not V.raveStandalone then local okTS,TS=safe(W.require,"TileShape");if okTS then Atmos._FlatTileShape=TS end end
          if FW and FW.observeVoxel then FW.observeVoxel(state,VoxelScene,Atmos._FlatTileShape) end
        end)
        safe(function()
          local CW=V.require("ConnectedWater"); if CW and CW.observeVoxel then CW.observeVoxel(state,Atmos._FlatTileShape) end
        end)
        safe(function()
          local T=V.require("Tornado"); if T and T.observeVoxelState then T.observeVoxelState(state) end
        end)
        safe(function()
          local W=V.require("WeatherWorldSpace"); if W and W.observeVoxelState then W.observeVoxelState(state) end
        end)
        -- Prefer Weather FX Scene outdoor flag; fall back to outdoor=true for
        -- voxel overworld (host only renders outdoor maps in practice).
        local outdoor = true
        safe(function()
          local Scene = V.require("Scene")
          outdoor = resolveWeatherOutdoor(Scene)
          -- Canopy maps still get atmosphere (Kanto behaviour). During battle
          -- resolveWeatherOutdoor already carries the pre-battle canopy result.
          if outdoor == false and Scene and Scene.now and Scene.now.visible~="battle" and Scene.now.mapId then
            local DN = hostLib.require("DayNight")
            if DN and DN.isCanopy and state.map and DN.isCanopy(state.map) then
              outdoor = true
            end
          end
        end)
        Atmos._lastOutdoor = outdoor
        safe(function()
          local SSP=V.require("SnowSurfacePaint")
          if SSP and SSP.observeScene then SSP.observeScene(state,outdoor) end
        end)
      end
      -- Tornado carry changes only the presentation pose during this host render.
      -- Gameplay coordinates remain on a valid cell until the normal visited-map
      -- warp occurs. protected-call is used only during the rare carry window so a host
      -- draw error cannot leave the entity pose patched.
      local T=nil;local pose=nil
      safe(function() T=V.require("Tornado");if T and T.presentationPose then pose=T.presentationPose() end end)
      local player=state and state.player
      local waveLift=0
      if not pose and player and player.surfing then
        safe(function()
          local S=V.require("Settings")
          if S and S.weatherFxWaterEnabled and not S.weatherFxWaterEnabled() then return end
          local CW3=W.require("ConnectedWater3D")
          if CW3 and CW3.playerBob then waveLift=tonumber(CW3.playerBob(state)) or 0 end
        end)
      end
      if (pose or math.abs(waveLift)>0.0001) and player and type(player.pose)=="function" then
        local originalPose,oldPy=player.pose,player.py
        player.pose=function(self,...)
          local sprite,vx,vy,facing,phase,flip=originalPose(self,...)
          if pose then
            -- Tornado carry remains higher-priority and may temporarily move
            -- presentation x/z; gameplay coordinates are restored after draw.
            local rz=tonumber(pose.z) or tonumber(self.py) or tonumber(vy) or 0
            self.py=rz
            return sprite,tonumber(pose.x) or vx,rz-(tonumber(pose.lift) or 0),pose.facing or facing,phase,flip
          end
          -- Surf wave bob is VISUAL Y ONLY. VoxelScene converts e.py-vy into
          -- lift for both the visible body and first-person eye, so subtracting
          -- the sampled wave here rides the actual hydrosphere field without
          -- changing px/py, cellX/cellY, collision, warps or Surf authority.
          local baseVy=tonumber(vy) or tonumber(self.py) or 0
          return sprite,vx,baseVy-waveLift,facing,phase,flip
        end
        local wasInside=Atmos._insideVoxelSceneRender
        Atmos._insideVoxelSceneRender=true
        local okR,r1,r2,r3,r4,r5=safe(orig,state,w,h,vw,vh,paletteFor,...)
        Atmos._insideVoxelSceneRender=wasInside
        player.pose,player.py=originalPose,oldPy
        if not okR then error(r1,0) end
        return r1,r2,r3,r4,r5
      end
      local wasInside=Atmos._insideVoxelSceneRender
      Atmos._insideVoxelSceneRender=true
      local okR,r1,r2,r3,r4,r5=safe(orig,state,w,h,vw,vh,paletteFor,...)
      Atmos._insideVoxelSceneRender=wasInside
      if not okR then error(r1,0) end
      return r1,r2,r3,r4,r5
    end
    Atmos._wrappedScene = true
  end

  -- Replace the host's per-tile water surface geometry only at the final water
  -- pass. The host still owns reflections, depth, shoreline terrain, actors and
  -- Surf gameplay. If the replacement cannot build, the original draw list is
  -- forwarded unchanged.
  if not V.raveStandalone and okS and VoxelScene and VoxelScene.drawWater and not Atmos._wrappedWater then
    local origWater=VoxelScene.drawWater
    VoxelScene.drawWater=function(draws,cast,...)
      Atmos._hostWaterCalled=true
      -- Water is world geometry, not a Weather FX 2D/3D presentation choice.
      -- If the voxel host is drawing water, keep connected hydrosphere ownership
      -- even when precipitation itself is presented with the 2D compositor.
      local repl,owned=nil,false
      local useWxWater=waterStyleEnabled()
      if not useWxWater then
        safe(suppressSecondaryHostWater,false)
        safe(suppressHostWaterModelTide,false)
        safe(function()
          local CW3=W.require("ConnectedWater3D")
          if CW3 and CW3.setEnabled then CW3.setEnabled(false) elseif CW3 and CW3.invalidate then CW3.invalidate() end
        end)
        return origWater(draws,cast,...)
      end
      safe(suppressSecondaryHostWater,true)
      if Atmos._wxVoidPreflightFrame==Atmos._waterFrame and Atmos._wxVoidPreflightOwned then
        repl,owned=Atmos._wxVoidPreflightRepl,true
      else
        safe(function()
          local CW3=W.require("ConnectedWater3D")
          if CW3 and CW3.setEnabled then CW3.setEnabled(true) end
          if CW3 and CW3.prepare then repl,owned=CW3.prepare(draws) end
        end)
      end
      if owned then
        -- Voxel Nexus' WaterEngine adds an extra model-space tide inside
        -- Water.draw(). Weather FX already owns tide on `repl`, so suppress the
        -- host addition for the complete owned draw transaction. Restoration is
        -- unconditional even if a host draw raises.
        local hostCaps=Atmos._waterCaps or {}
        if hostCaps.hostWaterModelTide then safe(suppressHostWaterModelTide,true) end
        local waterExtraN=select("#",...);local waterExtra={...};local waterUnpack=table.unpack or unpack
        local okOwned,result=safe(function()
          local CW3=W.require("ConnectedWater3D")
          local outer=(CW3 and CW3.outerDraws and CW3.outerDraws()) or {}
          local reflectMode=waterReflectionMode()
          if #outer>0 then
            -- The synthetic 32K VOID horizon is presentation-only. 8.1.45's
            -- ordinary scene shader was cheap but visibly changed the material.
            -- Use the SAME host water shader family in SKY mode for FULL/SKY
            -- presets, or the same SIMPLE physical path as the near water on the
            -- lowest preset. This keeps one continuous-looking ocean while still
            -- forbidding a second framebuffer/depth copy and far SSR march.
            local fast=false
            if hostCaps.voxelNexusWater and CW3 and CW3.drawOuterFast then
              local farMode=(reflectMode=="simple") and "simple" or "sky"
              local okFast,v=safe(CW3.drawOuterFast,farMode);fast=okFast and v==true
            end
            if not fast then origWater(outer,cast,waterUnpack(waterExtra,1,waterExtraN)) end
          end
          if repl and #repl>0 then
            if reflectMode=="sky" and CW3 and CW3.drawRowsSky then
              local okSky,v=safe(CW3.drawRowsSky,repl,true)
              if okSky and v==true then result=true else result=origWater(repl,cast,waterUnpack(waterExtra,1,waterExtraN)) end
            elseif reflectMode=="simple" and CW3 and CW3.drawRowsSimple then
              local okSimple,v=safe(CW3.drawRowsSimple,repl)
              if okSimple and v==true then result=true else result=origWater(repl,cast,waterUnpack(waterExtra,1,waterExtraN)) end
            else
              result=origWater(repl,cast,waterUnpack(waterExtra,1,waterExtraN))
            end
          end
          -- 8.1.38 authored ponds are intentionally separated from the ordinary
          -- water list so VoxelScene's curved-world OPAQUE prepass cannot hide
          -- their submerged bed/fish before the translucent reflective surface.
          -- Any specialized-pass failure immediately falls back to the host water
          -- function for those same Weather FX pond meshes, preserving visibility.
          if CW3 and CW3.pondDraws then
            local ponds=CW3.pondDraws() or {}
            if #ponds>0 then
              local okP,drawn=safe(CW3.drawPonds,cast,reflectMode)
              if not okP or drawn==false then origWater(ponds,cast,waterUnpack(waterExtra,1,waterExtraN)) end
            end
          end
          if CW3 and CW3.drawAfterWater then safe(CW3.drawAfterWater) end
          return result
        end)
        if hostCaps.hostWaterModelTide then safe(suppressHostWaterModelTide,false) end
        if not okOwned then error(result,0) end
        Atmos._wxWaterDrawn=true
        return result
      end
      return origWater(draws,cast,...)
    end
    Atmos._wrappedWater=true
  end

  if not Atmos._origEndScene then
    Atmos._origEndScene = Voxel3D.endScene
    function Voxel3D.endScene()
      -- Every named Dramatic/Dramaless/Potato/Battle-Art host normally reaches
      -- the wrapped drawWater seam above. If a supported voxel host lacks that
      -- seam, or legitimately skips it because its current map has no host water
      -- draw list, still render Weather FX's presentation-only VOID sea once at
      -- the end of the 3D scene. This is an overlay fallback only: it cannot
      -- create Surf/collision/ice and never redraws authored water.
      if not V.raveStandalone and Atmos._drawing and waterStyleEnabled() and not Atmos._wxWaterDrawn then
        safe(function()
          local CW=V.require("ConnectedWater")
          if CW and CW.outerSea then
            local CW3=W.require("ConnectedWater3D")
            if CW3 and CW3.setEnabled then CW3.setEnabled(true) end
            if CW3 and CW3.prepare then CW3.prepare(nil) end
            if CW3 and CW3.drawStandaloneVoid and CW3.drawStandaloneVoid(nil) then Atmos._wxWaterDrawn=true end
          end
        end)
      end
      local eligible=raveSceneEligible()
      local raveWanted=raveShowWanted()
      -- Pair the *new* authored optical composite with THIS finished scene.
      -- Read the prior counter before atmospheric drawing starts. Later
      -- callbacks cannot retroactively qualify a beam drawn in another pass.
      local opticalBefore974=Atmos._cin and
        tonumber(Atmos._cin._raveAuthoredFixtureAuditSerial967) or 0
      Atmos._completedStudioOptics974=nil
      Atmos._endSceneCount=(Atmos._endSceneCount or 0)+1
      Atmos._lastSceneEligible=eligible and true or false
      Atmos._lastRaveWanted=raveWanted and true or false
      if eligible then Atmos._eligibleSceneCount=(Atmos._eligibleSceneCount or 0)+1 end
      if Atmos._drawing and eligible and (want3d() or clouds3dWanted() or raveWanted) then
        -- The standalone show has its own wake signal. This deliberately mirrors
        -- the Crystal-proven Weather FX RAVE endScene contract instead of relying
        -- on weather presentation settings to wake lasers/fog/cloud geometry.
        safe(drawInScene)
      elseif Atmos._drawing and eligible and celestialWorldWanted() then
        -- 2D weather + 3D celestial: draw only the world-space celestial vault.
        safe(drawWorldCelestial)
      end
      local result=Atmos._origEndScene()
      -- The host has now completed the same Canvas that contained the laser
      -- composite. A draw error, missing composite or unrelated scene clears
      -- the receipt instead of recycling last frame's optical statistics.
      Atmos._completedStudioOptics974=StudioOpticalReceipt974.complete(
        Atmos._endSceneCount,opticalBefore974,eligible,
        Atmos._lastDrawError,Atmos._cin and Atmos._cin._raveAuthoredFixtureStats957)
      -- Private OFF-by-default capability probe. The host deliberately
      -- unbinds its depth attachment BEFORE the texture can be read.
      -- This only records evidence, never changes the cloud compositor.
      if Atmos._qaCloudDepthProbe515==true and eligible then
        safe(function()
          local Probe=W.require("CloudSharedDepthProbe515")
          Atmos._cloudDepthProbe515=Probe.inspect(Voxel3D,love.graphics,"post-endScene")
        end)
      end
      Atmos._sceneSlot=nil
      Atmos._sceneBattle=false
      Atmos._sceneAnimeField=false
      return result
    end
    -- Detect later host re-registration without silently replacing its closure.
    -- Chaining an unknown endScene wrapper risks recursion; expose loss to the
    -- player-visible diagnostic rather than guessing at another mod's authority.
    Atmos._endSceneWrapper = Voxel3D.endScene
  end

  Atmos._active = true
  Atmos._drawing = true
  Atmos._reason = "full-atmos:" .. tostring(hostId)
  return true
end

function Atmos.active()
  return Atmos._active and Atmos._drawing
end

-- Called synchronously by Settings.handleOptionChanged so WATER STYLE can
-- restore native host water immediately from the in-game menu. The draw wrapper
-- independently rechecks the setting every frame, making this a responsiveness
-- path rather than a single point of correctness.
function Atmos.onWaterStyleChanged(style)
  if V.raveStandalone then return false end
  local W=Atmos._ns
  if not W then return false end
  local enabled=tostring(style or "weatherfx")~="original"
  resetVoidPreflight()
  safe(suppressSecondaryHostWater,enabled)
  local ok=false
  safe(function()
    local CW3=W.require("ConnectedWater3D")
    if CW3 and CW3.setEnabled then CW3.setEnabled(enabled);ok=true
    elseif not enabled and CW3 and CW3.invalidate then CW3.invalidate();ok=true end
  end)
  return ok
end

-- Presentation-aware ownership. A voxel host can be installed/active while
-- Weather FX is explicitly presenting its 2D compositor. FPV intentionally
-- remains strict 3D via want3d(), matching the renderer itself.
function Atmos.wants3d()
  return Atmos.active() and (want3d() or raveShowWanted())
end

function Atmos.handlesCelestialWorld()
  -- Ownership is selected independently from precipitation presentation. This
  -- prevents Sky.paint from painting a second screen-space copy when players
  -- select 2D weather + 3D celestial.
  return Atmos.active() and celestialWorldWanted() and Atmos._Voxel3D ~= nil
end

function Atmos.voxel3d() return Atmos._Voxel3D end

function Atmos.reason()
  if Atmos._lastDrawError then
    return tostring(Atmos._reason) .. "|err:" .. tostring(Atmos._lastDrawError):sub(1, 40)
  end
  return Atmos._reason
end

function Atmos._worldPrecipForOwnership()
  if V.raveStandalone then return nil end
  local ns=Atmos._ns
  if not ns then return nil end
  if Atmos._worldPrecip and Atmos._worldPrecipNs==ns then return Atmos._worldPrecip end
  local ok,WPmod=safe(ns.require,"WorldPrecip")
  if ok and WPmod then
    Atmos._worldPrecip,Atmos._worldPrecipNs=WPmod,ns
    return WPmod
  end
  return nil
end

function Atmos._npcLightningForRuntime()
  local ns=Atmos._ns
  if not ns then return nil end
  if Atmos._npcLightning and Atmos._npcLightningNs==ns then return Atmos._npcLightning end
  local ok,NL=safe(ns.require,"NpcLightning")
  if ok and NL then
    Atmos._npcLightning,Atmos._npcLightningNs=NL,ns
    return NL
  end
  return nil
end

function Atmos._tornado3dForRuntime()
  local ns=Atmos._ns
  if not ns then return nil end
  if Atmos._tornado3d and Atmos._tornado3dNs==ns then return Atmos._tornado3d end
  local ok,T3=safe(ns.require,"Tornado3D")
  if ok and T3 then Atmos._tornado3d,Atmos._tornado3dNs=T3,ns;return T3 end
  return nil
end

function Atmos.handlesPrecipitation()
  if not want3d() or not Atmos.active() then return false end
  local WPmod=Atmos._worldPrecipForOwnership()
  if not (WPmod and WPmod.drawingRain) then return false end
  local ok,drawing=safe(WPmod.drawingRain)
  return (ok and drawing) and true or false
end

-- 2D snow is suppressed ONLY when the 3D world-space snow is provably on
-- screen this frame.
--
-- History: this returned a hardcoded false because an earlier version returned
-- true whenever 3D *should* be running, which zeroed the 2D channel and then
-- left nothing at all on screen when 3D silently failed. The 3D path had in
-- fact been failing continuously -- WorldPrecip was a LuaJIT compile error and
-- never loaded at all -- so the hardcoded false was the only thing keeping any
-- snow visible, and what it kept was the flat 2D overlay.
--
-- The fix is not to flip the constant back. It is to ask the thing that knows:
-- WorldPrecip reports whether it emitted flake geometry on the last frame. If
-- it did, the 2D sheet is redundant and drawing both is what makes world snow
-- look like an overlay. If it did not -- module missing, host absent, zero
-- intensity, everything culled -- we fall back to 2D exactly as before. Fail
-- closed: any doubt returns false and the player still sees snow.
function Atmos.handlesSnow()
  if not want3d() or not Atmos.active() then return false end
  local WPmod=Atmos._worldPrecipForOwnership()
  if not (WPmod and WPmod.drawingSnow) then return false end
  local ok,drawing=safe(WPmod.drawingSnow)
  return (ok and drawing) and true or false
end

function Atmos.handlesGrains(kind)
  if not want3d() or not Atmos.active() then return false end
  local WPmod=Atmos._worldPrecipForOwnership()
  if not (WPmod and WPmod.drawingGrain) then return false end
  local ok,drawing=safe(WPmod.drawingGrain,kind)
  return (ok and drawing) and true or false
end


-- Does the 3D layer own lightning?
--
-- NOTE THE DIFFERENCE FROM handlesSnow/handlesPrecipitation. Those ask whether
-- geometry was actually emitted last frame, because rain and snow draw
-- CONTINUOUSLY -- if they drew, they are on screen.
--
-- Lightning does not. A bolt lasts a fraction of a second and then there is
-- nothing for many seconds. A "did it draw this frame" gate would therefore
-- report false almost all the time, and the 2D bolt overlay would come back
-- between strikes -- which is exactly the overlay this is meant to replace.
--
-- So the question is whether 3D lightning is INSTALLED AND RUNNING, not whether
-- it happened to be mid-strike on this particular frame.
-- Does the 3D atmosphere own ALL precipitation?
--
-- Every previous attempt gated the 2D layer channel by channel: rain, then
-- snow, then hail/sand/debris/ash, then splash. Each round fixed the channels
-- named in the report and missed the next one, because a weather carries
-- whatever channels it likes -- SLEET has hail, PSYSTORM debris, DRAGONSTORM
-- sand AND debris, VERDANT_RAIN splash. Enumerating them cannot converge.
--
-- The rule is now the one that was actually asked for: on the 3D setting there
-- is no 2D weather at all. If the 3D atmosphere is running, it owns
-- precipitation outright and the flat particle layer does not draw.
--
-- This is safe only because every family now has a 3D path -- rain, snow, and
-- all four grain kinds including hail, which was wired for this. If a family
-- is ever added without one, it must be given a 3D path, NOT an exception here.
--
-- Deliberately not a per-frame "did it draw" test: precipitation ramps in and
-- out, and a frame where the 3D layer emitted nothing would flash the 2D sheet.
function Atmos.handlesAllPrecipitation()
  if not (want3d() and Atmos.active()) then return false end
  local WPmod=Atmos._worldPrecipForOwnership()
  if not WPmod then return false end
  if WPmod.immersiveCamera then
    local okImm,imm=safe(WPmod.immersiveCamera)
    if not (okImm and imm) then return false end
  end
  if not WPmod.drawingAllRequested then return false end
  local ok,owns=safe(WPmod.drawingAllRequested)
  return (ok and owns) and true or false
end

function Atmos.handlesLightning()
  if not want3d() or not Atmos.active() then return false end
  local cin = Atmos._cin
  if not (cin and cin.passHealthy) then return false end
  local ok, healthy = safe(cin.passHealthy, "world-lightning")
  return (ok and healthy) and true or false
end

function Atmos.handlesFog()
  if not want3d() or not Atmos.active() then return false end
  local cin = Atmos._cin
  if not (cin and cin.fogDrawing) then return false end
  local ok, drawing = safe(cin.fogDrawing)
  return (ok and drawing) and true or false
end

Atmos._raveOnlyChannels=Atmos._raveOnlyChannels or {rain=0,snow=0,hail=0,sand=0,ash=0,debris=0,fog=0,veil=0,dim=0,warm=0,glare=0,psy=0,strike=0,rave=1}
function Atmos.syncFromWeatherFx(state)
  -- Standalone Poke Rave is not a weather engine. Even a direct caller that
  -- bypasses VoxelAtmosBridge is reduced to RAVE/CLEAR with every precipitation
  -- and severe-weather channel hard-zeroed before shared renderer code sees it.
  if V.raveStandalone then
    local enabled=(tonumber(state and state.level) or 0)>0 and tostring(state and state.id or "RAVE"):upper()~="CLEAR"
    Atmos._raveOnlyChannels.rave=enabled and 1 or 0
    state={id=enabled and "RAVE" or "CLEAR",level=enabled and 1 or 0,ch=Atmos._raveOnlyChannels,pinnedBy="rave_fx",_spatialStrength=1,_spatialCloud=1}
  end
  -- Capture the authoritative id even before the 3D host finishes installing.
  -- main.lua calls sync before update/install, so returning early here used to
  -- drop the first selected non-rain state during late host startup.
  local weatherId = state and state.id
  if type(weatherId) == "table" then
    weatherId = weatherId.id or weatherId.name
  end
  weatherId = tostring(weatherId or ""):upper()
  -- Weather FX pipeline OFF (level 0): force 3D path to CLEAR immediately.
  -- Without this, 3D kept the last profile (snow/rain/etc.) because intensity
  -- comes from CinematicAtmos weather bags, not State.ch — so turning weather
  -- off left 3D precip running while 2D correctly stopped.
  local level = tonumber(state and state.level) or 0
  if level <= 0 then
    weatherId = "CLEAR"
  end
  if weatherId == "" or weatherId == "NIL" or weatherId == "NONE"
      or weatherId == "OFF" or weatherId == "NONE_WEATHER" then
    weatherId = "CLEAR"
  end
  Atmos._wxId = weatherId
  -- Lighting-director exposure adaptation for standalone Rave. This multiplies
  -- the host's world-light tint before Poke Rave's additive fixtures are drawn,
  -- so beams/floor pools gain real contrast without a fake black HUD overlay.
  -- CLASSIC stays close to the inherited daytime look; higher realism reserves
  -- progressively more headroom for stage light.
  Atmos._raveVenueExposure=1
  if V.raveStandalone and weatherId=="RAVE" then
    local okS,S=safe(V.require,"Settings")
    local mode="classic"
    if okS and S and S.get then local okM,m=safe(S.get,"raveRealism"); if okM and m then mode=tostring(m):lower() end end
    Atmos._raveVenueExposure=(mode=="super") and .64 or ((mode=="realistic") and .74 or .88)
  end
  -- Publish the authoritative Weather FX id into the shared voxel namespace.
  -- CinematicAtmos and WorldPrecip can read this directly every frame, so a
  -- failed/stale ModSetting or notify callback cannot leave rain working while
  -- snow/hail/sand/ash/debris silently receive no spawn demand.
  if Atmos._ns then
    Atmos._ns.weatherFxId = weatherId
    -- Strict 3D must consume the SAME live eased channels as 2D/audio.  Publish
    -- the stable WeatherState channel table by reference (read-only) rather than
    -- rebuilding values from the discrete catalogue id. This removes the old
    -- "blend internally, then suddenly rain at commit" split and allocates
    -- nothing per frame.
    Atmos._ns.weatherFxChannels = state and state.ch or nil
    Atmos._ns.weatherFxSpatialStrength = state and state._spatialStrength or 1
    Atmos._ns.weatherFxSpatialCloud = state and state._spatialCloud or 1
    -- Distinguish a finite front from manual/config weather. Manual weather is
    -- still allowed to establish its authored deck immediately; only a real
    -- front uses the physical cloud footprint to grow/part the local sky.
    Atmos._ns.weatherFxSpatialLocalized = state and state.pinnedBy == "front" or false
    Atmos._ns.weatherFxSourceId = weatherId
    Atmos._ns.weatherFxTargetId = state and state.softTo or nil
    if state and state.synoptic then
      -- Internal read-only hot path. Avoid a protected call every frame; the
      -- bridge already guards the optional method and the planner itself owns
      -- persistent state.
      Atmos._ns.weatherFxTransition = state.synoptic()
    else
      Atmos._ns.weatherFxTransition = nil
    end
    -- Publish the continuous meteorological state by reference as well. The old
    -- sample() call copied a table every frame; peek() is safe because this is an
    -- internal read-only bridge and materially reduces GC traffic on weak hosts.
    if not V.raveStandalone then safe(function()
      local WS=V.require("WeatherSimulation")
      if WS and WS.peek then Atmos._ns.weatherFxMeteo=WS.peek()
      elseif WS and WS.sample then Atmos._ns.weatherFxMeteo=WS.sample() end
    end) else Atmos._ns.weatherFxMeteo=nil end
  end
  if not Atmos.active() or not Atmos._cin then return end
  local cin = Atmos._cin
  local kanto = WX_TO_KANTO[weatherId] or "clear"
  if weatherId == "CLEAR" or weatherId == "SUNNY" then kanto = "clear" end
  if cin.weatherSetting and cin.weatherSetting.setValue and Atmos._lastKantoWeather~=kanto then
    safe(function() cin.weatherSetting:setValue(kanto) end);Atmos._lastKantoWeather=kanto
  end
  -- Ground snow packs do not exist in standalone Poke Rave.
  if not V.raveStandalone and cin.notifyWxWeather then safe(cin.notifyWxWeather, weatherId) end
end

-- Runtime proof surface for DEBUG/tests. This reports the actual simulator
-- object used by the installed 3D host, not a synthetic copy.
function Atmos.precipProof()
  if not Atmos._worldPrecip then
    return { loaded=false, reason=tostring(Atmos._reason or "WorldPrecip-unavailable") }
  end
  local out = { loaded=true, host=Atmos._hostId, wxId=Atmos._wxId }
  if Atmos._worldPrecip.spawnStatus then
    local ok, st = safe(Atmos._worldPrecip.spawnStatus)
    if ok then out.spawn = st end
  end
  if Atmos._worldPrecip.drawStatus then
    local ok, st = safe(Atmos._worldPrecip.drawStatus)
    if ok then out.draw = st end
  end
  return out
end

local function syncWorldBackedBattleWeather(step)
  local Scene=Atmos._scene
  if not (Scene and Scene.now and Scene.now.visible=="battle" and Scene.now.battleOpaque==false) then return false end
  local okS,S=safe(V.require,"Settings")
  if okS and S then
    if S.force2dPresent and S.force2dPresent() then return false end
    if S.allow3dPresent and not S.allow3dPresent() then return false end
  end
  local okB,B=safe(V.require,"Battle"); local battle=okB and B and B.current and B.current() or nil
  local okD,BD=safe(V.require,"BattleDraw")
  if not (battle and okD and BD) then return false end
  if BD.tick then safe(BD.tick,step,battle) end
  local id=BD.weatherId and BD.weatherId(battle) or "CLEAR"
  id=tostring(id or "CLEAR"):upper()
  local hardOff=S and S.weatherDisabled and S.weatherDisabled()
  if hardOff then id="CLEAR" end
  Atmos._wxId=id
  if Atmos._ns then
    Atmos._ns.weatherFxId=id
    Atmos._ns.weatherFxSourceId=id
    Atmos._ns.weatherFxTargetId=nil
    Atmos._ns.weatherFxChannels=(not hardOff and BD.channels and BD.channels()) or nil
    Atmos._ns.weatherFxSpatialStrength=1
    Atmos._ns.weatherFxSpatialCloud=1
    Atmos._ns.weatherFxSpatialLocalized=false
    Atmos._ns.weatherFxTransition=nil
  end
  Atmos._battle3dWeatherOwned=true
  return true
end
Atmos._syncWorldBackedBattleWeather=syncWorldBackedBattleWeather

function Atmos.update(dt)
  if not Atmos._ready then Atmos.install() end
  if not Atmos.active() then
    if not Atmos._ready then return end
    -- retry install occasionally if host appeared late
    if not Atmos._active then safe(Atmos.install) end
    return
  end
  -- Keep outdoor flag in sync without resolving Scene through the loader each frame.
  if not Atmos._scene then
    local ok,Scene=safe(V.require,"Scene"); if ok then Atmos._scene=Scene end
  end
  local Scene=Atmos._scene
  if Scene and Scene.now then
    Atmos._lastOutdoor=resolveWeatherOutdoor(Scene)
  end
  local step = tonumber(dt) or 0
  if step < 0 then step = 0 end
  if step > 0.25 then step = 0.25 end  -- avoid hitch-induced lattice jumps
  Atmos._battle3dWeatherOwned=false
  if not V.raveStandalone then syncWorldBackedBattleWeather(step) end
  local weather3d=want3d()
  local clouds3d=clouds3dWanted()
  local rave3d=raveShowWanted()
  if not weather3d and not rave3d and Atmos._weather3dWasActive and Atmos._cin and Atmos._cin.suspendWeather3d then
    safe(Atmos._cin.suspendWeather3d)
  end
  Atmos._weather3dWasActive=weather3d or rave3d
  if weather3d or clouds3d or rave3d then
    if Atmos._forest and Atmos._forest.update then safe(Atmos._forest.update, step) end
    if Atmos._cin and Atmos._cin.update then safe(Atmos._cin.update, step) end
  end
  local NL=(weather3d and not V.raveStandalone) and Atmos._npcLightningForRuntime() or nil
  local hardWeatherOff=false
  if not V.raveStandalone then safe(function()
    local S=V.require("Settings"); local WS=V.require("WeatherState")
    hardWeatherOff=(S and S.weatherDisabled and S.weatherDisabled())
      or (WS and (tonumber(WS.level) or 0)<=0)
  end) end
  if hardWeatherOff then
    if NL and NL.clearEffects then safe(NL.clearEffects) end
  elseif NL and NL.update then safe(NL.update,step) end
end

function Atmos.setAuditStructure(name)
  name=tostring(name or "")
  Atmos._visualAuditStructure=(name~="" and name or nil)
  if Atmos._cin then
    Atmos._cin._visualAuditForcedProgram=Atmos._visualAuditStructure
    -- 2.0.38 developer-audit determinism: selecting an existing production
    -- structure must take effect on the very next rendered frame.  Clear only
    -- the presentation lifecycle/cache used by this QA seam; normal gameplay
    -- never calls setAuditStructure.
    Atmos._cin._raveFestivalFrameSerial=nil
    Atmos._cin._raveFestivalFrameRevision=nil
    Atmos._cin._raveFestivalFrameMusicSerial=nil
    Atmos._cin._raveLaserStructureState={}
    Atmos._cin._raveLaserStructureStates={}
  end
  return Atmos._visualAuditStructure
end

-- Read-only paired receipt consumed by Beat Maker's live editor camera.
-- Unlike global latest-optics stats, this exact witness is sealed only after
-- the actual native host endScene succeeded. No new rasterization occurs here.
function Atmos.completedStudioOptics974()
  return Atmos._completedStudioOptics974
end

function Atmos.diagnostics()
  local passes=nil; local errs=nil
  if Atmos._cin then
    safe(function() if Atmos._cin.drawPasses then passes=Atmos._cin.drawPasses() elseif Atmos._cin._drawPass then passes=Atmos._cin._drawPass end end)
    safe(function() if Atmos._cin.drawErrors then errs=Atmos._cin.drawErrors() end end)
  end
  return {
    active=Atmos._active==true, drawing=Atmos._drawing==true, reason=Atmos._reason,
    hostId=Atmos._hostId, weatherId=Atmos._wxId, sceneSlot=Atmos._sceneSlot,
    insideVoxelScene=Atmos._insideVoxelSceneRender==true,
    haveVoxelSceneRender=Atmos._haveVoxelSceneRender==true,
    endSceneHookOwned=Atmos._endSceneWrapper~=nil and Atmos._Voxel3D~=nil
        and Atmos._Voxel3D.endScene==Atmos._endSceneWrapper,
    endScenes=Atmos._endSceneCount or 0, eligibleScenes=Atmos._eligibleSceneCount or 0,
    raveDrawAttempts=Atmos._raveDrawAttemptCount or 0,
    lastSceneEligible=Atmos._lastSceneEligible==true,lastRaveWanted=Atmos._lastRaveWanted==true,
    lastDrawError=Atmos._lastDrawError, drawPasses=passes, drawErrors=errs,
    lasers=Atmos._cin and Atmos._cin._raveLaserCount or 0,
    fixtures=Atmos._cin and math.max(0,math.floor((Atmos._cin._raveLaserCount or 0)/2)) or 0,
    environmentLights=Atmos._cin and ((Atmos._cin._raveWorldEventLightCount or 0)+math.max(0,math.floor((Atmos._cin._raveLaserCount or 0)/5))) or 0,
    fogVolumes=Atmos._cin and ((Atmos._cin._raveFogVolumeCount or Atmos._cin._raveFogCount) or 0) or 0,
    clouds=Atmos._cin and (Atmos._cin._cloudDescriptorCount or Atmos._cin._raveCloudCount or 0) or 0,
    cloudDrawn=Atmos._cin and Atmos._cin._cloudDrawn==true or false,
    cloudBank1Drawn=Atmos._cin and Atmos._cin._cloudBank1Drawn==true or false,
    cloudBank2Drawn=Atmos._cin and Atmos._cin._cloudBank2Drawn==true or false,
    -- Pass507: bounded proof of camera-depth compositing without exposing
    -- private cloud assets, changing the weather model or touching geometry.
    cloudPuffDepthMethod507=Atmos._cin and Atmos._cin._raveCloudPuffMethod507 or nil,
    cloudCoverageMethod509=Atmos._cin and Atmos._cin._cloudCoverageMethod509 or nil,
    cloudCoverageDraws509=Atmos._cin and (Atmos._cin._cloudCoverageDraws509 or 0) or 0,
    cloudPuffDepthDraws507=Atmos._cin and (Atmos._cin._raveCloudPuffDraws507 or 0) or 0,
    cloudPuffDepthCount507=Atmos._cin and (Atmos._cin._raveCloudPuffCount507 or 0) or 0,
    eqCloudVertices=Atmos._cin and (Atmos._cin._eqCloudVertexCount or 0) or 0,
    eqCloudBaseline=Atmos._cin and Atmos._cin._eqCloudBaseline or nil,
    eqCloudTop=Atmos._cin and Atmos._cin._eqCloudTop or nil,
    eqCloudOrientation=Atmos._cin and Atmos._cin._eqCloudOrientation or nil,
    eqCloudFootprintWidth=Atmos._cin and Atmos._cin._eqCloudFootprintWidth or nil,
    eqCloudFootprintDepth=Atmos._cin and Atmos._cin._eqCloudFootprintDepth or nil,
    eqCloudSpectrumSource=Atmos._cin and Atmos._cin._eqCloudSpectrumSource or nil,
    frameWeatherCoverage=Atmos._cin and Atmos._cin._lastFrameWeatherCoverage or nil,
    frameRaveAmount=Atmos._cin and Atmos._cin._lastFrameRaveAmount or nil,
    floorPools=Atmos._cin and (Atmos._cin._raveFloorCount or 0) or 0,
    floorOverlapPeak=Atmos._cin and (Atmos._cin._raveFloorOverlapPeak or 0) or 0,
    floorBudgetAttenuated=Atmos._cin and (Atmos._cin._raveFloorBudgetAttenuated or 0) or 0,
    floorMinBudgetScale=Atmos._cin and (Atmos._cin._raveFloorMinBudgetScale or 1) or 1,
    projectionPlacements=Atmos._cin and (Atmos._cin._raveProjectionPlacementCount or 0) or 0,
    projectionQuads=Atmos._cin and (Atmos._cin._raveProjectionQuadCount or 0) or 0,
    projectionMapStrength=Atmos._cin and (Atmos._cin._raveProjectionMapStrength or 0) or 0,
    projectionGoboStrength=Atmos._cin and (Atmos._cin._raveGoboStrength or 0) or 0,
    projectionLocalAlpha=Atmos._cin and (Atmos._cin._raveProjectionLocalAlpha or 0) or 0,
    projectionStationary=Atmos._cin and Atmos._cin._raveProjectionStationary==true or false,
    waterHits=Atmos._cin and (Atmos._cin._raveWaterHitCount or 0) or 0,
    waterReflectionQuads=Atmos._cin and (Atmos._cin._raveWaterReflectionQuadCount or 0) or 0,
    underwaterConeQuads=Atmos._cin and (Atmos._cin._raveUnderwaterConeQuadCount or 0) or 0,
    bassWaves=Atmos._cin and (Atmos._cin._raveBassWaveCount or 0) or 0,
    environmentReceivers=Atmos._cin and (Atmos._cin._raveBounceProbeCount or 0) or 0,
    environmentEventLights=Atmos._cin and (Atmos._cin._raveWorldEventLightCount or 0) or 0,
    -- Historical solid-mesh metric retained for compatibility. Premium
    -- structures now consist of authored laser ribbons, not metal geometry.
    structureVertices=Atmos._cin and (Atmos._cin._raveStructureVertexCount or 0) or 0,
    structureGeometryKind="laser_ribbons_no_solid_mesh",
    structureLaserSegments=Atmos._cin and (Atmos._cin._ravePremiumSegmentCount or 0) or 0,
    structureLaserGeneratedVertices=Atmos._cin and (Atmos._cin._raveLaserPremiumRowVertices or 0) or 0,
    structureLaserSubmittedVertices=Atmos._cin and (Atmos._cin._raveLaserPremiumSubmittedVertices or 0) or 0,
    structureProgram=Atmos._cin and Atmos._cin._visualAuditStructure or nil,
    structureAnchorX=Atmos._cin and Atmos._cin._raveStructureAnchorX or nil,
    structureAnchorZ=Atmos._cin and Atmos._cin._raveStructureAnchorZ or nil,
    structureRigX=Atmos._cin and Atmos._cin._raveStructureRigX or nil,
    structureRigZ=Atmos._cin and Atmos._cin._raveStructureRigZ or nil,
    structureAlpha=Atmos._cin and Atmos._cin._raveStructureAlpha or nil,
    structureActive=Atmos._cin and Atmos._cin._raveStructureActive or nil,
    premiumSegments=Atmos._cin and (Atmos._cin._ravePremiumSegmentCount or 0) or 0,
    premiumAlphaMin=Atmos._cin and Atmos._cin._ravePremiumAlphaMin or nil,
    premiumAlphaMax=Atmos._cin and Atmos._cin._ravePremiumAlphaMax or nil,
    premiumWidthMin=Atmos._cin and Atmos._cin._ravePremiumWidthMin or nil,
    premiumWidthMax=Atmos._cin and Atmos._cin._ravePremiumWidthMax or nil,
    festivalAccentLevel=Atmos._cin and Atmos._cin._raveFestivalScratch and Atmos._cin._raveFestivalScratch.accentLevel or nil,
    festivalBlackout=Atmos._cin and Atmos._cin._raveFestivalScratch and Atmos._cin._raveFestivalScratch.blackout or nil,
    festivalEnergy=Atmos._cin and Atmos._cin._raveFestivalScratch and Atmos._cin._raveFestivalScratch.energy or nil,
    festivalDrop=Atmos._cin and Atmos._cin._raveFestivalScratch and Atmos._cin._raveFestivalScratch.drop or nil,
    festivalBass=Atmos._cin and Atmos._cin._raveFestivalScratch and Atmos._cin._raveFestivalScratch.bass or nil,
    festivalStructureIntensity=Atmos._cin and Atmos._cin._raveFestivalScratch and Atmos._cin._raveFestivalScratch.laserStructureIntensity or nil,
    structureGenerated=Atmos._cin and (Atmos._cin._raveStructureGeneratedCount or 0) or 0,
    ordinarySegments=Atmos._cin and (Atmos._cin._raveOrdinarySegmentCount or 0) or 0,
    structureLayers=Atmos._cin and (Atmos._cin._raveStructureLayerCount or 0) or 0,
    structurePerLayer=Atmos._cin and (Atmos._cin._raveStructurePerLayer or 0) or 0,
    structureSegmentBudget=Atmos._cin and (Atmos._cin._raveStructureSegmentBudget or 0) or 0,
    resolvedStructureProgram=Atmos._cin and Atmos._cin._raveResolvedStructureProgram or nil,
    auditForcedProgram=Atmos._cin and Atmos._cin._visualAuditForcedProgram or nil,
    festivalDirectorAuthority=Atmos._cin and Atmos._cin._raveFestivalScratch and Atmos._cin._raveFestivalScratch.laserDirectorAuthority or nil,
    festivalDirectorMode=Atmos._cin and Atmos._cin._raveFestivalScratch and Atmos._cin._raveFestivalScratch.laserDirectorMode or nil,
    festivalStructureCue=Atmos._cin and Atmos._cin._raveFestivalScratch and Atmos._cin._raveFestivalScratch.laserStructureCueId or nil,
    festivalStructureProgram=Atmos._cin and Atmos._cin._raveFestivalScratch and Atmos._cin._raveFestivalScratch.laserStructureProgram or nil,
    festivalSerial=Atmos._cin and Atmos._cin._raveFestivalScratch and Atmos._cin._raveFestivalScratch.serial or nil,
    structureScopeId=Atmos._cin and Atmos._cin._raveStructureScopeId or nil,
    -- Pass511: read-only evidence of physical venue leases. Inspect the
    -- renderer result after player translation; no diagnostics write cues.
    structureWorldLock511Status=Atmos._cin and Atmos._cin._raveStructureWorldLeaseStatus511 or nil,
    structureWorldLock511Key=Atmos._cin and Atmos._cin._raveStructureWorldLeaseKey511 or nil,
    structureWorldLock511Corrections=Atmos._cin and (Atmos._cin._raveStructureWorldLeaseCorrected511 or 0) or 0,
    structureWorldLock511Hidden=Atmos._cin and (Atmos._cin._raveStructureWorldLeaseHidden511 or 0) or 0,
    structureWorldLock511Y=Atmos._cin and Atmos._cin._raveStructureBirthY511 or nil,
    structureVenueStatus512=Atmos._cin and Atmos._cin._raveVenuePatchStatus512 or nil,
    structureVenueKey512=Atmos._cin and Atmos._cin._raveVenuePatchKey512 or nil,
    structureVenueCount512=Atmos._cin and Atmos._cin._raveVenuePatchCount512 or 0,
    structureVenueReuse512=Atmos._cin and Atmos._cin._raveVenuePatchReuses512 or 0,
    structureVenueBirthY512=Atmos._cin and Atmos._cin._raveVenueBirthY512 or nil,
    structureMapVisible=Atmos._cin and Atmos._cin._raveStructureMapVisible,
    structureLifeCue=Atmos._cin and Atmos._cin._raveLaserStructureState and Atmos._cin._raveLaserStructureState.cue or nil,
    structureLifeProgram=Atmos._cin and Atmos._cin._raveLaserStructureState and Atmos._cin._raveLaserStructureState.program or nil,
    structureLifeActive=Atmos._cin and Atmos._cin._raveLaserStructureState and Atmos._cin._raveLaserStructureState.active,
    structureLifeLastMode=Atmos._cin and Atmos._cin._raveLaserStructureState and Atmos._cin._raveLaserStructureState.lastMode or nil,
    structureLifeSerial=Atmos._cin and Atmos._cin._raveLaserStructureState and Atmos._cin._raveLaserStructureState.serial or nil,
    structureLifeLastT=Atmos._cin and Atmos._cin._raveLaserStructureState and Atmos._cin._raveLaserStructureState.lastT or nil,
    structureLifeRetiredCue=Atmos._cin and Atmos._cin._raveLaserStructureState and Atmos._cin._raveLaserStructureState.retiredCue or nil,
    structureLifeReleaseReason=Atmos._cin and Atmos._cin._raveLaserStructureState and Atmos._cin._raveLaserStructureState.releaseReason or nil,
    laserRowVertices=Atmos._cin and (Atmos._cin._raveLaserRowCount or 0) or 0,
    laserPremiumRowVertices=Atmos._cin and (Atmos._cin._raveLaserPremiumRowVertices or 0) or 0,
    premiumPixelAngle514=Atmos._cin and (Atmos._cin._ravePremiumPixelAngle514Used or 0) or 0,
    premiumPixelExpanded514=Atmos._cin and (Atmos._cin._ravePremiumCoverageExpanded514 or 0) or 0,
    premiumPixelMaxRatio514=Atmos._cin and (Atmos._cin._ravePremiumCoverageMaxRatio514 or 1) or 1,
    laserEmitCalls=Atmos._cin and (Atmos._cin._raveLaserStatCalls or 0) or 0,
    laserMinAlpha=Atmos._cin and Atmos._cin._raveLaserStatMinAlpha or nil,
    laserMaxAlpha=Atmos._cin and Atmos._cin._raveLaserStatMaxAlpha or nil,
    laserMinWidth=Atmos._cin and Atmos._cin._raveLaserStatMinWidth or nil,
    laserMaxWidth=Atmos._cin and Atmos._cin._raveLaserStatMaxWidth or nil,
    laserBounds={
      minX=Atmos._cin and Atmos._cin._raveLaserStatMinX or nil,maxX=Atmos._cin and Atmos._cin._raveLaserStatMaxX or nil,
      minY=Atmos._cin and Atmos._cin._raveLaserStatMinY or nil,maxY=Atmos._cin and Atmos._cin._raveLaserStatMaxY or nil,
      minZ=Atmos._cin and Atmos._cin._raveLaserStatMinZ or nil,maxZ=Atmos._cin and Atmos._cin._raveLaserStatMaxZ or nil,
    },
    laserEye={x=Atmos._cin and Atmos._cin._raveLaserEyeX or nil,y=Atmos._cin and Atmos._cin._raveLaserEyeY or nil,z=Atmos._cin and Atmos._cin._raveLaserEyeZ or nil},
    laserUploadOk=Atmos._cin and Atmos._cin._raveLaserUploadOk,
    laserBeginEffectOk=Atmos._cin and Atmos._cin._raveLaserBeginEffectOk,
    laserDrawOk=Atmos._cin and Atmos._cin._raveLaserDrawOk,
    laserCompositeRows=Atmos._cin and (Atmos._cin._raveLaserCompositeRows or 0) or 0,
    laserMeshCapacity=Atmos._cin and (Atmos._cin._raveLaserMeshCapacity or 0) or 0,
  }
end

function Atmos.invalidate()
  Atmos._hostWaterCalled=false;Atmos._wxWaterDrawn=false
  resetVoidPreflight()
  safe(suppressSecondaryHostWater,false)
  safe(suppressHostWaterModelTide,false)
  if Atmos._cin and Atmos._cin.invalidate then
    safe(Atmos._cin.invalidate)
  end
  if not V.raveStandalone then
    local NL=Atmos._npcLightningForRuntime();if NL and NL.invalidate then safe(NL.invalidate) end
    local T3=Atmos._tornado3dForRuntime();if T3 and T3.invalidate then safe(T3.invalidate) end
    -- Undo hydrosphere renderer mutations before the host water renderer can be used again.
    local W=Atmos._ns;if W then safe(function() local CW3=W.require("ConnectedWater3D");if CW3 and CW3.invalidate then CW3.invalidate() end end) end
    safe(function() local CW=V.require("ConnectedWater");if CW and CW.invalidate then CW.invalidate() end end)
    safe(function() local FW=V.require("FlatWorldInteraction");if FW and FW.invalidate then FW.invalidate() end end)
    safe(function() local SSP=V.require("SnowSurfacePaint");if SSP and SSP.invalidate then SSP.invalidate() end end)
  end
end

return Atmos
