-- Poké Rave Pass462 / dev.72 INTERNAL — professional fixture cue bridge.
-- This is NOT a second musical Director or a replacement for the established
-- laser/gobo/fog/cloud controllers. Interpret the shared Director's existing
-- per-property priorities and four stable physical banks for the 15 connected professional rigs.
-- A stateless musical-time recipe survives map changes, camera turns, clock
-- jumps and repeated evaluation. Nothing is positioned relative to an eye.
local V=...
local Dark485=nil
if type(V)=='table' and type(V.require)=='function' then
 local ok,m=pcall(V.require,'DirectorDarkAuthority485')
 if ok and type(m)=='table' and type(m.classify)=='function' then Dark485=m end
end
local Craft=nil
if type(V)=='table' and type(V.require)=='function' then local ok,m=pcall(V.require,'DirectorSceneCraft489');if ok then Craft=m end end
local C={VERSION='2.0.54-dev.72',REVISION=1}
local abs,min,max,floor=math.abs,math.min,math.max,math.floor
local function finite(x,fallback)
 local n=tonumber(x)
 if not n or n~=n or n==math.huge or n==-math.huge or abs(n)>10000000 then return fallback end
 return n
end
local function clamp(x,a,b)
 x=finite(x,a)
 if x<a then return a elseif x>b then return b end
 return x
end
local function stableHash(s)
 local h=34781;s=tostring(s or '')
 for i=1,#s do h=(h*131+s:byte(i)*17)%2147483647 end
 return h
end
local function low(x)return tostring(x or ''):lower()end
local function smooth(x)x=clamp(x,0,1);return x*x*(3-2*x)end
local buses={
 kinetic_rings='fixture',prism_heads='beam',architectural_uplight='environment',
 audience_blinders='fx',pixel_strobes='fx',followspots='beam',
 floor_led_grids='floor',searchlights='beam',meteor_lights='fx',
 star_curtains='environment',silhouette_lighting='environment',
 orbital_cathedral='fixture',living_canopy='environment',volumetric_sculptures='beam',
 solar_helix='fixture',prism_crown='fixture',aurora_bridge='fixture',
 spatial_pixel_tubes='fixture'}
C.BUSES=buses
local orbital={kinetic_rings=true,orbital_cathedral=true,solar_helix=true,prism_crown=true,aurora_bridge=true}
-- These are honest control surfaces, not claims that older effects have been
-- migrated to this compositor. The old systems keep their existing authority.
C.LEGACY_OWNERS={laser_structures='LaserStructureDirector',animated_gobos='RaveSelectedUpgrades2042',
 fog='CinematicAtmos',cloud_banks='TranceCloudFX',festival_fx='CinematicAtmos',
 npc_dance='RaveNPCs',world_reflections='CinematicAtmos'}
local directors={
 headliner={order={1,3,2,4},pace=1.00,contrast=.12,phase=.03},
 laser_architect={order={4,2,1,3},pace=.81,contrast=.14,phase=.21},
 cinematic={order={1,2,4,3},pace=.60,contrast=.06,phase=.08},
 bass_destroyer={order={2,4,1,3},pace=1.24,contrast=.19,phase=.14},
 trance_dream={order={3,1,4,2},pace=.68,contrast=.06,phase=.32},
 underground={order={4,3,2,1},pace=.72,contrast=.09,phase=.11},
 chaos={order={3,4,1,2},pace=1.17,contrast=.18,phase=.43}}
C.PERSONALITIES=directors
local names={'A','B','C','D'}
local priority={safety=100,manual=90,authored=80,director=40,background=10}
C.PRIORITY=priority
local function authored(s,which)
 if s['authoredOwns'..which]==true then return true end
 if s.livingAuthoredProfile==true then return true end
 -- Manual priorities are per-property: a colour-only cue must not claim pan.
 if which=='Intensity' and (tonumber(s.authoredCuePulse) or 0)>.001 then return true end
 return false
end
local function busValue(s,bus)
 bus=bus or 'fixture'
 local q=finite(s[bus],1)
 -- Never increase output beyond an author's selected family intensity.
 -- Missing bus measurements mean unity for standalone/old callers.
 return clamp(q,0,1)
end
local function moment(s,stage)
 local t=max(0,finite(s.time,finite(s.worldTourTime,0)))
 local start=finite(s.directorSharedSectionStart,nil)
 local finish=finite(s.directorSharedSectionFinish,nil)
 if start and finish and finish>start then
  if t<start-.02 or t>=finish+.02 then return t,nil,nil,false end
  return t,start,finish,true
 end
 return t,nil,nil,false
end
local function roleByPosition(position,section)
 if position==1 then return 'lead' end
 if position==2 then return 'support' end
 if section=='drop' or section=='finale' then
  return position==3 and 'accent' or 'texture'
 end
 return position==3 and 'texture' or 'accent'
end
-- Existing artistic lead/support hierarchy changes family priority without
-- stealing the manually selected effect or a reserved sky spectacle.
function C.selectionBias(s,id)
 local bus=buses[id];if not bus then return 1 end
 local lead=low(s.lightingLeadBus or s.directorFixtureLead)
 local support=low(s.lightingSupportBus or s.directorFixtureSupport)
 local accent=low(s.lightingAccentBus or s.directorFixtureAccent)
 if lead==bus then return 1.15 end
 if support==bus then return 1.05 end
 if accent==bus then return 1.07 end
 if lead~='' then return .94 end
 return 1
end
-- The same fixtures use LED faces or terrain pools when their beam bus
-- is switched off. Ordinary ray and effect ownership is unchanged.
local faceBus1180={prism_heads='fixture',searchlights='fixture',followspots='floor'}
function C.resolve(s,d,stage,selected,lightsOnly1180)
 s=type(s)=='table'and s or {};selected=type(selected)=='table'and selected or {}
 local style=directors[d]or directors.headliner
 local time,start,finish,authoritative=moment(s,stage)
 local serial=tostring(s.serial or 0)
 local song=tostring(s.songId or s.trackId or s.signatureName or 'current-song')
 local sectionId=start and string.format('%.3f',start) or tostring(floor(max(0,finite(s.bar,0))/4))
 local cueId=table.concat({serial,song,d or 'headliner',stage or 'verse',sectionId},':')
 local policy=Dark485 and Dark485.classify(s,stage) or nil
 local dark=(policy~=nil and policy.physicalDark) or (policy==nil and (s.fakeDrop==true or s.directorCue=='blackout' or stage=='blackout' or stage=='fake_drop'
  or max(finite(s.blackout,0),finite(s.lightingPreDropBlackout,0))>=.82
  or low(s.executionPrepositionState)=='dark_move' or low(s.laserDirectorMode)=='off' and s.executionSafetyPriority==100))
 local manualIntensity=authored(s,'Intensity')
 local manualMovement=authored(s,'Movement')
 local manualPalette=authored(s,'Palette')
 -- A score is valid only while the same original song-clock cue is active.
 -- Expired/foreign metadata must never dim fixtures after a seek or handoff.
 local score=type(s.directorCueScore484)=='table' and s.directorCueScore484 or nil
 if score and (score.id~=s.directorCueId484 or time<finite(score.start,1e20)
   or time>=finite(score.finish,-1) or score.sourceClock~='original_song_seconds') then score=nil end
 if not score and policy and policy.fakeDrop then
  local restrained=type(s.directorRestraintScore485)=='table' and s.directorRestraintScore485 or nil
  if restrained and restrained.sourceClock=='original_song_seconds'
   and restrained.id==s.directorCueId484 and time>=finite(restrained.start,1e20)
   and time<finite(restrained.finish,-1) then score=restrained end
 end
 local rate=style.pace
 local out={version=C.VERSION,identity=cueId,director=d,stage=stage,dark=dark,
  clockAuthority=authoritative and 'shared-musical-section' or 'shared-bar-fallback',
  ownerIntensity=dark and 'safety' or manualIntensity and 'authored' or score and 'director-score' or 'director',
  ownerMovement=manualMovement and 'authored' or score and 'director-score' or 'director',
  ownerPalette=manualPalette and 'authored' or 'director',
  capabilities={},fixtureGroups=0,preposition=low(s.executionPrepositionState)=='dark_move',
  cueScoreId=score and score.id or nil,cueMeaning=score and score.meaning or nil,
  darkAuthority485=policy and policy.reason or nil,
  creativeGesture485=score and score.creativeGesture485 or nil,
  creativeFocus485=score and score.creativeFocus485 or nil}
 -- Section-envelope edges use the REAL audio timeline, never a camera/frame
 -- counter. Else let the original ProLighting stage envelope do the fading.
 local envelope=1
 if score and not dark then
  -- Legacy section envelopes went to literal zero on EVERY section exit and
  -- restart. A world fixture bank now tracks through the boundary: no
  -- hard shutter is licensed by a mere section marker. Preserve user OFF.
  envelope=.90+.10*smooth((time-score.sourceStart)/.32)
 elseif authoritative then
  local fadeIn=min(.36,(finish-start)*.12)
  local fadeOut=min(.55,(finish-start)*.15)
  if fadeIn>.01 then envelope=envelope*smooth((time-start)/fadeIn) end
  if fadeOut>.01 then envelope=envelope*smooth((finish-time)/fadeOut) end
 end
 for _,chosen in ipairs(selected)do
  local id=chosen.id
  local bus=(lightsOnly1180 and faceBus1180[id]) or buses[id] or chosen.bus
  if bus then
   local pureOrbital=orbital[id]==true
   -- Do not retime, shrink, offset or phase-shift the sky rings; they already
   -- have their own tightly checked musical tickets and motor programs.
   local ownerOrbital=pureOrbital and 'existing-orbital-cue' or nil
   local family={id=id,bus=bus,cue=cueId..':'..id,groups={},sky= pureOrbital,
    owner={dimmer=ownerOrbital or out.ownerIntensity,movement=ownerOrbital or out.ownerMovement,palette=ownerOrbital or out.ownerPalette}}
   local pressure=(pureOrbital or manualIntensity)and 1 or busValue(s,bus)
   local open=(pureOrbital or manualIntensity)and 1 or clamp(s.lightingFixtureOpen or 1,0,1)
   for position,index in ipairs(style.order)do
    local letter=names[index]
    local guid=id..':bank-'..letter
    local salt=stableHash(song..':'..d..':'..id..':'..letter)
    local executionSpeed=clamp(s['executionGroupSpeed'..letter] or 1,.4,1.6)
    local executionPhase=clamp(s['executionGroupPhase'..letter] or (salt%1000)/1000,0,1)
    local role=roleByPosition(position,stage)
    local emphasis=role=='lead' and 1 or role=='support' and .96 or role=='accent' and .92 or .86
    if stage=='breakdown' or stage=='intro' then emphasis=max(.86,emphasis) end
    local scoreWeight=(score and type(score.bankWeights)=='table') and clamp(score.bankWeights[index],score.creative485 and .50 or .68,1) or 1
    local scoreDim=score and clamp(score.dimmer,.64,1) or 1
    local strength=(pureOrbital or manualIntensity) and 1 or
      clamp((.92+style.contrast*((salt%23)/22-.5))*emphasis*pressure*open*envelope*scoreWeight*scoreDim
       *(policy and policy.relativeReserve or 1),0,1)
    -- Existing orbital ticket + original ProLighting blackout remain authoritative.
    -- Preposition-state may be 'dark_move' during a VALID finale ticket;
    -- masking an accepted ring here caused missing Cathedral light in native.
    if dark and not pureOrbital then strength=0 end
    -- Pure world/orbital tickets, beam attacks and flash families retain their existing authority.
    if Craft and not pureOrbital and not manualIntensity and bus=='fixture' then strength=strength*Craft.gain(s,'fixture') end
    local motion=(pureOrbital or manualMovement)and 1 or clamp(executionSpeed*rate*(score and clamp(score.motor,score.creative485 and .35 or .50,1) or 1),.4,1.5)
    local phase=(pureOrbital or manualMovement)and 0 or (executionPhase+style.phase)%1
    local tint=(pureOrbital or manualPalette)and 0 or (((salt%7)-3)*.007)
    family.groups[index]={id=guid,slot=index,bank=letter,role=role,dimmer=strength,
      shutter=(pureOrbital or not dark) and strength>.001,speed=motion,phase=phase,colorOffset=tint,
      ownerDimmer=family.owner.dimmer,ownerMotion=family.owner.movement,
      ownerColor=family.owner.palette}
    out.fixtureGroups=out.fixtureGroups+1
   end
   out.capabilities[id]=family
  end
 end
 return out
end
return C
