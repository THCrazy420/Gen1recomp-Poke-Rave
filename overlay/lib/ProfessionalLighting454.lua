-- Poke Rave 2.0.54-dev.72 / Pass462 DIRECTOR CUE PROPERTY BRIDGE (experimental).
-- Native render primitives ONLY: no Gen1Recomp/BA/voxel host modifications.
-- These are individually authored world-space programs, not replacement lasers.
local V=...
local Dark485=nil
local SourceMajor659=nil
if type(V)=='table' and type(V.require)=='function' then
 local ok,m=pcall(V.require,'MonumentSourceCue659')
 if ok and type(m)=='table' and type(m.compose)=='function' then SourceMajor659=m end
end
if type(V)=='table' and type(V.require)=='function' then
 local ok,m=pcall(V.require,'DirectorDarkAuthority485')
 if ok and type(m)=='table' and type(m.classify)=='function' then Dark485=m end
end
local FlashBudget674=nil
if type(V)=='table' and type(V.require)=='function' then
 local ok,m=pcall(V.require,'DirectorFlashBudget674')
 if ok and type(m)=='table' and type(m.blinder)=='function' then FlashBudget674=m end
end
local P={VERSION='dev167-WIP-pass674-anti-strobe-source-flash-budget'}
local Physical552
if type(V)=='table' and type(V.require)=='function' then
 local ok,m=pcall(V.require,'DirectorPhysicalAvailability552');if ok and type(m)=='table' and type(m.probe)=='function' then Physical552=m end
end
local sin,cos,sqrt,abs,min,max,floor,pi=math.sin,math.cos,math.sqrt,math.abs,math.min,math.max,math.floor,math.pi
local TAU=2*pi
local facet={3,5,6,8,12}
local function clamp(x,a,b) x=tonumber(x) or 0;return max(a,min(b,x)) end
local function smooth(u)u=clamp(u,0,1);return u*u*(3-2*u)end
-- Compute the same three bands without allocating a closure per LED.
local function band(h,a)return clamp(abs(((h+a)%6)-3)-1,0,1) end
local function hue(h)
 h=((tonumber(h) or 0)%1)*6
 return band(h,0),band(h,4),band(h,2)
end
local function setting(get,key,fallback)
 if type(get)~='function' then return fallback end
 local ok,v=pcall(get,key);if ok and v~=nil then return v end;return fallback
end
local ids={
 'kinetic_rings','prism_heads','architectural_uplight','audience_blinders',
 'pixel_strobes','followspots','floor_led_grids','searchlights',
 'meteor_lights','star_curtains','silhouette_lighting','orbital_cathedral',
 'living_canopy','volumetric_sculptures','spatial_pixel_tubes',
 'solar_helix','prism_crown','aurora_bridge'}
local titles={
 'KINETIC LIGHT RINGS','PRISM MOVING HEADS','ARCHITECTURAL UPLIGHT','AUDIENCE BLINDERS',
 'PIXEL STROBES','FOLLOWSPOTS','FLOOR LED GRIDS','SEARCHLIGHTS',
 'METEOR LIGHTS','STAR CURTAINS','SOFT SILHOUETTES','ORBITAL CATHEDRAL',
 'LIVING LIGHT CANOPY','VOLUMETRIC SCULPTURES','SPATIAL PIXEL TUBES',
 'SOLAR DOUBLE HELIX','PRISM LIGHT CROWN','AURORA SKY BRIDGES'}
P.CATEGORIES=ids;P.TITLES=titles
local packs
if type(V)=='table' and type(V.require)=='function' then
 local ok,module=pcall(V.require,'DirectorEffectPacks')
 if ok and type(module)=='table' and type(module.entries)=='table' then packs=module end
end
local stages={
 kinetic_rings={intro=.1,verse=.6,build=1,breakdown=.6,drop=1,finale=1.4},
 prism_heads={intro=.15,verse=.8,build=1.2,breakdown=.10,drop=1.5,finale=1.1},
 architectural_uplight={intro=1.3,verse=1.0,build=.7,breakdown=1.1,drop=.5,finale=.8},
 audience_blinders={intro=0,verse=0,build=.15,breakdown=0,drop=1.7,finale=1.7},
 pixel_strobes={intro=0,verse=.4,build=1.0,breakdown=0,drop=1.7,finale=1.1},
 followspots={intro=1.4,verse=1.2,build=.6,breakdown=1.4,drop=.35,finale=1.0},
 floor_led_grids={intro=.1,verse=1.0,build=1.1,breakdown=.4,drop=1.2,finale=.7},
 searchlights={intro=.9,verse=.7,build=1.2,breakdown=.8,drop=1.1,finale=1.7},
 meteor_lights={intro=0,verse=.35,build=.9,breakdown=.45,drop=1.3,finale=1.8},
 star_curtains={intro=1.6,verse=.9,build=.2,breakdown=1.8,drop=.15,finale=.7},
 silhouette_lighting={intro=1.7,verse=.85,build=.45,breakdown=1.7,drop=.15,finale=1.2},
 orbital_cathedral={intro=0,verse=.15,build=.8,breakdown=.7,drop=1.2,finale=1.9},
 living_canopy={intro=1.1,verse=.85,build=.75,breakdown=1.7,drop=.8,finale=1.3},
 spatial_pixel_tubes={intro=.42,verse=.95,build=1.20,breakdown=.82,drop=1.28,finale=1.17},
 volumetric_sculptures={intro=.25,verse=.6,build=1.2,breakdown=1.35,drop=1.4,finale=1.6},
 solar_helix={intro=0,verse=.10,build=.4,breakdown=.08,drop=1.3,finale=1.8},
 prism_crown={intro=0,verse=.05,build=.45,breakdown=.10,drop=1.6,finale=1.7},
 aurora_bridge={intro=0,verse=.15,build=.5,breakdown=.35,drop=1.4,finale=1.8}}
-- Seven deliberately different systems of priorities, movement, restraint and timing.
-- 1st to 4th entries are primary visual grammar, other effects remain possible.
local personalities={
 headliner={favorites={'kinetic_rings','searchlights','audience_blinders','orbital_cathedral','volumetric_sculptures','spatial_pixel_tubes'},velocity=.82,spacing=1.02,contrast=.93,lead=2},
 laser_architect={favorites={'prism_heads','volumetric_sculptures','floor_led_grids','searchlights','kinetic_rings','spatial_pixel_tubes'},velocity=.72,spacing=.85,contrast=.72,lead=3},
 cinematic={favorites={'silhouette_lighting','followspots','architectural_uplight','star_curtains','living_canopy','spatial_pixel_tubes'},velocity=.35,spacing=1.12,contrast=.58,lead=1},
 bass_destroyer={favorites={'pixel_strobes','audience_blinders','floor_led_grids','prism_heads','meteor_lights','spatial_pixel_tubes'},velocity=1.21,spacing=.94,contrast=.84,lead=4},
 trance_dream={favorites={'living_canopy','star_curtains','orbital_cathedral','kinetic_rings','meteor_lights','spatial_pixel_tubes'},velocity=.46,spacing=1.20,contrast=.68,lead=5},
 underground={favorites={'architectural_uplight','silhouette_lighting','prism_heads','floor_led_grids','volumetric_sculptures','spatial_pixel_tubes'},velocity=.52,spacing=.68,contrast=.43,lead=6},
 chaos={favorites={'meteor_lights','prism_heads','audience_blinders','living_canopy','volumetric_sculptures','spatial_pixel_tubes'},velocity=1.07,spacing=1.08,contrast=.80,lead=7}}
P.PERSONALITIES=personalities
-- The existing WorldTour/ShowConductor remains the musical authority.
-- This bridge reads its established cue and execution fields; no new show
-- clock, camera anchors, user switches or old-lighting ownership is created.
local fixtureBus=nil
if V and type(V.require)=='function' then
 local ok,module=pcall(V.require,'DirectorFixtureCueBus462')
 if ok and type(module)=='table' and type(module.resolve)=='function' then fixtureBus=module end
end
P.FIXTURE_CUE_BRIDGE=fixtureBus and fixtureBus.VERSION or 'unavailable-legacy-safe'
local Cues1180
if V and type(V.require)=='function' then
 local ok,m=pcall(V.require,'DirectorProCues1180')
 if ok and type(m)=='table' and m.select and m.family then Cues1180=m end
end
local Selection548=nil
if V and type(V.require)=='function' then local ok,m=pcall(V.require,'DirectorSupportSelection548');if ok then Selection548=m end end
-- Pass459: explicit concert cue palette, not passive sky decoration. Every
-- Director may nominate either huge skyborne family, with distinct likelihood
-- and musical interpretation; a bounded phrase can nominate AT MOST ONE.
-- Probabilities are authored priorities, never per-frame randomness.
P.DIRECTOR_ORBITAL_CUES={
 headliner={kinetic={drop=.27,finale=.12},cathedral={drop=.43,finale=.74},program='stadium_crown'},
 laser_architect={kinetic={drop=.32,finale=.29},cathedral={drop=.21,finale=.34},program='geometric_tunnel'},
 cinematic={kinetic={drop=.16,finale=.16},cathedral={drop=.17,finale=.69},program='cinematic_reveal'},
 bass_destroyer={kinetic={drop=.53,finale=.31},cathedral={drop=.24,finale=.50},program='impact_orbit'},
 trance_dream={kinetic={drop=.20,finale=.17},cathedral={drop=.53,finale=.70},program='dream_spiral'},
 underground={kinetic={drop=.24,finale=.16},cathedral={drop=.13,finale=.31},program='minimal_arch'},
 chaos={kinetic={drop=.44,finale=.37},cathedral={drop=.30,finale=.44},program='fractured_orbit'},
}
-- Physical gesture grammar: every Director has DIFFERENT axis, pacing,
-- spacing, layer sequencing and cue-envelope behavior. Color alone is never
-- the only Director distinction. These do not change physical radius or root.
P.ORBITAL_PROGRAMS={
 stadium_crown={tilt=.44,azimuth=.22,sweep=.13,phase=.14,spread=1.13,vertical=2.2,offset=3,motor=1.00,layerDelay=.04},
 geometric_tunnel={tilt=.15,azimuth=.61,sweep=.09,phase=.45,spread=1.50,vertical=0.7,offset=8,motor=.67,layerDelay=.17},
 cinematic_reveal={tilt=.68,azimuth=.10,sweep=.055,phase=.13,spread=.96,vertical=4.0,offset=-2,motor=.31,layerDelay=.33},
 impact_orbit={tilt=.31,azimuth=.89,sweep=.20,phase=.67,spread=1.31,vertical=2.5,offset=7,motor=1.27,layerDelay=.10},
 dream_spiral={tilt=.58,azimuth=.31,sweep=.16,phase=.38,spread=1.20,vertical=4.6,offset=-6,motor=.47,layerDelay=.22},
 minimal_arch={tilt=.78,azimuth=.03,sweep=.045,phase=.09,spread=.92,vertical=1.4,offset=-4,motor=.24,layerDelay=.36},
 fractured_orbit={tilt=.36,azimuth=1.12,sweep=.24,phase=.83,spread=1.39,vertical=3.2,offset=9,motor=1.13,layerDelay=.12},
}
local function stableHash(str)
 local h=34781
 str=tostring(str or '')
 for i=1,#str do h=(h*131+str:byte(i)*17)%2147483647 end
 return h
end
-- Pass618: one headline per song, optional distinct finale headline for long
-- recordings, regardless of how many generic analyzer drops are labelled.
-- Tickets do not persist between playback identities or rewind/seeks.
P._headlineTickets={}
local function ticketFor(show,serial,t,stage,token,chosen,length)
 local key=tostring(show)..'|'..tostring(serial)
 local book=P._headlineTickets[key]
 if not book or t<(book.lastTime or 0)-.04 then
  book={first=nil,second=nil,lastTime=t};P._headlineTickets[key]=book
 end
 book.lastTime=t
 if not book.first then
  book.first={token=token,chosen=chosen}
 elseif book.first.token~=token and not book.second and stage=='finale'
   and length>=115 then
  book.second={token=token,chosen=chosen}
 end
 if book.first.token==token then return book.first end
 if book.second and book.second.token==token then return book.second end
 return nil
end
-- A ring may EXIST in the world but its LED geometry is not drawn when dark.
-- The real song clock provides both the cue interval and continuous fades;
-- camera angles/eye positions, frustum visibility and map footprint NEVER
-- enter eligibility or lighting time. Empty venues are not filled with rings.
function P.majorStructureCue(f,d,stage)
 local policy=P.DIRECTOR_ORBITAL_CUES[d]
 local out={selected=nil,gain=0,program=policy and policy.program or 'none',reason='no-orbital-cue'}
 if not policy then return out end
 -- A normal source-driven AUTO show no longer launches an unrelated, guessed
 -- eight-bar monument. A second independently chosen sky cue was previously
 -- competing with the 640 song-rare event and could flicker at section edges.
 -- Standalone legacy tools without the source field preserve their old path.
 if f.laserStructureMajorSongEvent640~=nil then
  if SourceMajor659 then return SourceMajor659.compose(f,d) end
  out.reason='source-monument-module-unavailable';return out
 end
 if stage~='drop' and stage~='finale' then
  out.reason=(stage=='build' and 'dark-preposition-build') or 'not-a-headline-musical-moment'
  return out
 end
 -- Pass469: distinguish partial musical dimming from an actual hard
 -- blackout. `no_flash` correctly caps a safety-filtered blackout at 0.42;
 -- the previous blanket >0.35 test killed every Cathedral vertex for one
 -- audio frame, only to re-emit the SAME installation on the next frame.
 -- The shared Director calls a hard blackout at 0.68. Preserve predictive
 -- pre-drop veto, explicit cues, fake drops and manual OFF independently.
 -- Intermediate partial blackouts still attenuate global brightness in plan().
 if f.fakeDrop==true or f.djTransition==true or tostring(f.directorCue or '')=='blackout'
   or clamp(max(f.preDrop or 0,f.lightingPreDropBlackout or 0),0,1)>.35
   or clamp(f.blackout or 0,0,1)>=.68 then
  out.reason='manual-or-predrop-dark';return out
 end
 if stage=='finale' and f.finaleActive==true then
  local finaleStage=tostring(f.finaleStage or ''):lower()
  if finaleStage=='build' or finaleStage=='blackout' or finaleStage=='crowd_freeze'
    or finaleStage=='fog_drawdown' or finaleStage=='cloud_charge' then
   out.reason='finale-preparation-dark';return out
  end
 end
 -- A new authored/analyzed *section* is a new lighting opportunity. A long
 -- drop is NOT a permission to relaunch a Cathedral every eight bars. Prefer
 -- the current true music-timeline start/finish, already selected by the song
 -- analyzer and the shared seven-Director conductor. No camera parameters.
 local bpm=tonumber(f.bpm) or tonumber(f.tempo) or 135
 local barSeconds=240/clamp(bpm,60,220)
 local clock=max(0,tonumber(f.time) or tonumber(f.worldTourTime) or 0)
 local sectionStart=tonumber(f.directorSharedSectionStart)
 local sectionFinish=tonumber(f.directorSharedSectionFinish)
 local hasSection=sectionStart and sectionFinish and sectionStart>=0
   and sectionFinish>sectionStart and clock>=sectionStart-.05
   and clock<sectionFinish+.01
 if sectionStart and sectionFinish and sectionFinish>sectionStart and not hasSection then
  out.reason='outside-authoritative-section';return out
 end
 -- A stale or malformed timeline never fabricates a section identity. This
 -- fallback is specifically for standalone/legacy callers without authority.
 -- Real song analyzer timelines take precedence whenever actually present.
 local span=barSeconds*8
 local epoch=floor(clock/span)
 local start=hasSection and sectionStart or epoch*span
 local inside=clock-start
 local remaining=(hasSection and (sectionFinish-sectionStart)) or span
 local visible=min(9.2,remaining,span*.84) -- Pass467: fade, hold and ingress ALL inside 10 seconds
 local show=tostring(f.songId or f.trackId or f.signatureName or f.serial or 'current-song')
 local cueId=hasSection and string.format('section:%.3f',sectionStart) or tostring(epoch)
 local token=show..':'..d..':'..stage..':'..cueId
 -- Each recording receives a persistent, distinguishable architectural
 -- signature, with orbital families deliberately common enough to be seen.
 -- This is not a per-beat roll: the user may hear several songs before any
 -- given one is replayed, and a camera turn must not reroll the sculpture.
 local flavor=stableHash(show..':sky-signature')%9
 local familyNames={'kinetic_rings','orbital_cathedral','solar_helix',
   'prism_crown','aurora_bridge','living_canopy','volumetric_sculptures',
   'orbital_cathedral','kinetic_rings'}
 local chosen=familyNames[flavor+1]
 local duration=max(0,tonumber(f.duration)or 0)
 -- A second unique finale installation is a distinct moment, never a
 -- duplicate entrance or an always-on ceiling. 1-2 majors maximum/song.
 local second=familyNames[((flavor+3)%9)+1]
 if second==chosen then second=familyNames[((flavor+4)%9)+1] end
 local ticket=nil
 if visible>=2.8 and inside>=0 and inside<visible then
  ticket=ticketFor(show,f.serial,clock,stage,token,
    stage=='finale' and second or chosen,duration)
 end
 local family=ticket and ticket.chosen or nil
 local roll=(stableHash(token)%1000)/1000
 out.songFamily=family or chosen;out.epoch=epoch;out.window=visible;out.roll=roll;out.barSeconds=barSeconds
 out.ticket=token;out.sectionStart=start;out.sectionFinish=hasSection and sectionFinish or nil
 out.clockAuthority=hasSection and 'authored-song-section' or 'legacy-bar-fallback'
 out.age=inside;out.progress=clamp(inside/max(.001,visible),0,1)
 if visible<2.8 or inside<0 or inside>=visible then
  out.reason='outside-musical-gesture';return out
 end
 if not family then out.reason='song-major-already-spent';return out end
 -- Proportional ramps for short phrases; long gestures always fade over real
 -- musical seconds. No per-frame random switch, no guessed audio offset.
 local rise=min(1.6,visible*.25)
 local retire=min(2.25,visible*.30)
 local gain=smooth(inside/max(.01,rise))*smooth((visible-inside)/max(.01,retire))
 if gain<=.025 then out.reason='dark-between-show-cues';return out end
 out.selected=family;out.gain=gain;out.reason='director-musical-cue'
 return out
end
-- Backwards-compatible read-only orbitals view for QA/diagnostics. Non-orbital
-- major sculptures are still bounded by the very same 9.2-second conductor.
function P.orbitalCue(f,d,stage)
 local out=P.majorStructureCue(f,d,stage)
 if out.selected~='kinetic_rings' and out.selected~='orbital_cathedral' then
  out.selected=nil;out.gain=0
 end
 return out
end
local function phaseFor(f)
 local s=tostring(f.directorSharedStage or f.musicSection or f.phase or 'verse'):lower()
 -- Never let "pre_drop" or "fake_drop" masquerade as a genuine drop.
 if s:find('fake',1,true) then return 'fake_drop'
 elseif s:find('pre_drop',1,true) or s:find('predrop',1,true) then return 'pre_drop'
 elseif s:find('blackout',1,true) then return 'blackout'
 elseif s:find('transit',1,true) then return 'transition'
 elseif s:find('final',1,true) or s:find('outro',1,true) then return 'finale'
 elseif s:find('drop',1,true) or s:find('climax',1,true) or s:find('impact',1,true) then return 'drop'
 elseif s:find('build',1,true) or s:find('rise',1,true) then return 'build'
 elseif s:find('break',1,true) or s:find('bridge',1,true) or s:find('quiet',1,true) then return 'breakdown'
 elseif s:find('intro',1,true) or s:find('entrance',1,true) then return 'intro' end
 return 'verse'
end

local function directorFor(f,get)
 local d=tostring(setting(get,'raveDirector','headliner')):lower()
 if f.directorPersonality and personalities[f.directorPersonality] then d=f.directorPersonality end
 if f.director and personalities[f.director] then d=f.director end
 return personalities[d] and d or 'headliner'
end
local function on(get,id) return setting(get,'ravePro_'..id,'on')=='on' end
-- Ring radii are WORLD UNITS, NEVER percentages of a town footprint or view.
-- A small town is no reason to turn the headline installation into a toy.
-- Rings float on an elevated, map-owned festival rig; their authored rotations
-- and position offsets are in global map coordinates, not camera coordinates.
P.MONUMENTAL={kineticMinRadius=40,kineticRadiusStep=7,cathedralMinRadius=58,cathedralRadiusStep=8,
  kineticBaseY=132,kineticLayerY=8,cathedralBaseY=152,cathedralLayerY=21,
  skyClearance=20}

local function proCountEligible526(f,get,request)
 if setting(get,'raveProCount526','off')~='on' or type(request)~='number' or request~=request or request<.5 or request>2 then return false end
 local pattern=setting(get,'raveLaserPattern','mixed')
 if setting(get,'raveShowType','director')~='director' or (pattern~='mixed' and pattern~='auto') or f.decoderQualified577~=true or f.decoderAuthority576~='source' or f.directorSharedConductor~=true then return false end
 if f.raveEnabled==false or f.manualLaserOff or f.livingHardOff or f.livingAuthoredPriority or f.livingAuthoredProfile or f.authoredOwnsIntensity or f.authoredOwnsMovement or f.authoredOwnsPalette or f.authoredOwnsLaserBrightness or f.authoredOwnsBlackout or f.manualLaserPatternLock or f.manualMovementLock or f.manualFixtureMovementLock or f.lightingManualMovementLock or f.manualDimmerLock or f.manualFixtureDimmerLock or f.fakeDrop or f.raveBlackout==true or (tonumber(f.raveBlackout)or 0)>=.2 or f.playerMusicSilence then return false end
 local protected={manual=true,user=true,authored=true,safety=true}
 if protected[f.executionOwnerIntensity] or protected[f.executionOwnerMovement] or protected[f.executionOwnerPalette] or protected[f.executionOwnerFixture] or f.authoredOwnsFixture or f.manualFixtureLock or (tonumber(f.authoredCuePulse)or 0)>.001 or (tonumber(f.blackout)or 0)>=.2 or (tonumber(f.laserBusGate)or 0)<=.001 or (tonumber(f.lightingPreDropBlackout)or 0)>=.2 or (tonumber(f.lightingDropRelease)or 0)>.001 or (tonumber(f.sourceImpactEnvelope486)or 0)>.001 or (f.directorEventImpact804 and f.directorEventImpact804~=0) or (f.directorEventPrepare804 and f.directorEventPrepare804~=0) or f.executionPrepositionState=='dark_move' then return false end
 return f.directorSharedStage~='pre_drop' and f.directorSharedStage~='blackout' and f.directorSharedStage~='fake_drop'
end
local function reset548(state)
 if state then state.last=nil;state.lease=nil;state.preview549=nil;state.pending549=nil end
end
local function higher(a,b)
 if a.score==b.score then return a.index<b.index end
 return a.score>b.score
end
-- Read-only within this module. An independent light plan never opens a
-- headline or allocates orbital state. The public outputs remain per-call.
local independent={gain=0,reason='independent-lights'}
function P.plan(f,get,opts)
 f=type(f)=='table' and f or {};opts=opts or {}
 local state548=opts.selectionState548
 -- Laser OFF closes the ray and monumental paths. Only independent LED
 -- faces/pools can use the same depth-tested row emitter in this mode.
 local laserSwitch=tostring(setting(get,'raveLasers','100')):lower()
 local lightsOnly=f.manualLaserOff==true or laserSwitch=='off' or laserSwitch=='false' or
   laserSwitch=='0%' or (tonumber(laserSwitch) or 100)<=0
 if setting(get,'raveEnabled','on')~='on' or setting(get,'raveProMaster','on')~='on'
    or f.raveEnabled==false or f.playerMusicSilence or f.battleShowSuppressLasers or
    (lightsOnly and (not Cues1180 or not fixtureBus or Cues1180.protected(f))) then
   reset548(state548);return {},{disabled=true,manualLaserOff=lightsOnly,brightness=0}
 end
 local level=tonumber(setting(get,'raveProBrightness','100')) or 0
 if level<=0 or level~=level then reset548(state548);return {},{disabled=true,manualLaserOff=lightsOnly,brightness=0} end
 local q=tostring(setting(get,'raveProQuality','auto'))
 local tier=tostring(f.performanceTier or f.qualityTier or 'HIGH'):upper()
 local cheap=(q=='low' or (q=='auto' and (tier=='LOW' or tier=='MINIMAL' or tier=='PHONE')))
 local medium=(q=='medium' or (q=='auto' and tier=='MEDIUM'))
 local d=directorFor(f,get);local personality=personalities[d];local stage=phaseFor(f)
 local darkPolicy=Dark485 and Dark485.classify(f,stage) or nil
 -- Fake drops are withheld payoffs, not permission for an inferred preDrop
 -- envelope to multiply an otherwise visible professional stage to zero.
 -- Explicit authored/physical blackout remains above this branch.
 local automaticPreDrop=darkPolicy and darkPolicy.fakeDrop and 0 or (f.preDrop or 0)
 local realBlackout=clamp(max(f.blackout or 0,automaticPreDrop),0,1)
 if (darkPolicy and darkPolicy.physicalDark) or
    (not darkPolicy and (stage=='blackout' or stage=='fake_drop' or
    (f.directorCue=='blackout') or realBlackout>=.94 or f.fakeDrop==true)) then
  reset548(state548);return {},{director=d,stage=stage,blackout=true,orbitalReason='explicit-hard-blackout'} end
 local brightness=clamp(f.masterShowLevel or 1,.45,2)*clamp(level/100,0,1.3)
 local density=clamp((tonumber(setting(get,'raveFixtureDensity','100')) or 100)/100,.3,1.8)
 local request526=opts.fixtureRequest526
 local countTrial526=proCountEligible526(f,get,request526)
 local motion=setting(get,'raveMovementEnergy','authored')
 local motionScale=(motion=='low' and .58) or (motion=='high' and 1.35) or 1
 local p=f.phaseU;local fade=(type(p)=='number' and clamp(p,0,1)<.12) and smooth(p/.12) or 1
 -- A live, timecoded cue must not inherit the legacy phaseU zero-shutter
 -- reset at every new section. Do not change explicit OFF or hard blackouts.
 local score=type(f.directorCueScore484)=='table' and f.directorCueScore484 or nil
 if not score and darkPolicy and darkPolicy.fakeDrop and type(f.directorRestraintScore485)=='table' then
   score=f.directorRestraintScore485
 end
 if score and score.id==f.directorCueId484 and (tonumber(f.time)or -1)>=score.start
    and (tonumber(f.time)or -1)<score.finish and score.persistBeamBed then
   fade=max(.90,fade)
 end
 -- Unverified fake-drop labels must not produce a blackout merely because a
 -- new section starts at phaseU=0. Keep only the background bed; no impact.
 if darkPolicy and darkPolicy.fakeDrop and not darkPolicy.physicalDark then
  fade=max(.85,fade)
 end
 local maxActive=(stage=='finale' or stage=='drop') and 3 or 2
 if darkPolicy and darkPolicy.fakeDrop then maxActive=1 end
 if cheap then maxActive=1 elseif medium then maxActive=min(maxActive,2) end
 local look,u,opening,lead,intent,weight,frontGain,replyGain
 if Cues1180 and (lightsOnly or f.bankIntent1180) then
  local automatic=(lightsOnly or not f.manualLaserPatternLock) and motion=='authored' and setting(get,'raveShowType','director')=='director' and
    (tonumber(setting(get,'raveMusicalStorytelling','100')) or 0)>0 and
    (tonumber(setting(get,'raveLaserChoreography','100')) or 0)>0
  look,u,opening,lead,intent,weight,frontGain,replyGain=Cues1180.select(f,d,stage,automatic)
 end
 -- Never consume a laser headline ticket, reservation or flash while OFF.
 local major=lightsOnly and independent or P.majorStructureCue(f,d,stage)
 if major.selected and not on(get,major.selected) then
  major.selected=nil;major.gain=0;major.reason='individual-major-structure-switch-off'
 end
 local orbital=lightsOnly and independent or {selected=nil,gain=0,program=major.program,reason=major.reason,
  epoch=major.epoch,window=major.window,ticket=major.ticket,
  clockAuthority=major.clockAuthority,sectionStart=major.sectionStart,
  sectionFinish=major.sectionFinish,age=major.age,progress=major.progress}
 if major.selected=='kinetic_rings' or major.selected=='orbital_cathedral' then
  orbital.selected=major.selected;orbital.gain=major.gain
 end
 local forced=opts.forceFamily
 -- Only the laser-enabled path needs the ordered reserve list for production
 -- packs and handover. Independent light has at most three built-in slots.
 local scores
 if not lightsOnly then scores={} end
 local first,second,third
 local top,nextBest,last=.08,.08,.08
 local song=tonumber(f.serial) or 0
 local cueSeed
 if score then
  cueSeed=stableHash(tostring(f.songId or '')..':'..tostring(score.sourceStart)..':'..tostring(score.motif))
 else
  cueSeed=floor((tonumber(f.bar) or floor((tonumber(f.time)or 0)*.25))/8)*17
 end
 local noFloor=lightsOnly and (setting(get,'raveFloorLights','max')=='off' or f.manualFloorLock or f.authoredOwnsFloor)
 local noWall=lightsOnly and (setting(get,'raveEnvironmentLight','authored')=='off' or f.manualEnvironmentLock or f.authoredOwnsEnvironment)
 for i,id in ipairs(ids) do
  -- Ineligible families have no light-only rank. Strict > preserves the
  -- original index tie-break because ids are visited in index order.
  if not lightsOnly or (not forced and Cues1180.usable(id,opts,noFloor,noWall)) then
   local base=(stages[id] or {})[stage] or .1
   local fav=0
   for j,name in ipairs(personality.favorites) do if name==id then fav=1.70-(j-1)*.17;break end end
   local metric=base*(.65+fav)
   if fixtureBus and type(fixtureBus.selectionBias)=='function' then metric=metric*fixtureBus.selectionBias(f,id) end
   -- The section / motif seed is shared by the entire current plan.
   metric=metric*(.89+.20*((i*73+cueSeed+song*13+personality.lead*11)%29)/28)
   if id=='audience_blinders' and f.directorSharedConductor==true then
    -- A source-proven major arrival is assigned to either the blinder or
    -- the room accent by ONE shared budget; percussion is never a license.
    local verified=FlashBudget674 and FlashBudget674.sceneBlinder and
      FlashBudget674.sceneBlinder(f)
    metric=verified and max(metric,3.0) or
      ((tonumber(f.proBlinderLevel522)or 0)>.06 and max(metric,3.0) or 0)
   end
   if id=='audience_blinders' or id=='pixel_strobes' then
    if setting(get,'raveFlashSafety','standard')~='standard' then metric=metric*.35 end
    if stage~='drop' and stage~='finale' and stage~='climax' and not (id=='audience_blinders' and FlashBudget674 and FlashBudget674.dropBlinder and FlashBudget674.dropBlinder(f)) then metric=0 end
   end
   if id=='kinetic_rings' or id=='orbital_cathedral' or id=='living_canopy'
       or id=='volumetric_sculptures' or id=='solar_helix'
       or id=='prism_crown' or id=='aurora_bridge' then
    -- All four monumental 3D installations share one song-selected identity
    -- and one finite music-timed window. Ordinary pro lighting is unaffected.
    if major.selected==id then metric=max(metric,3.10)*major.gain
    else metric=0 end
   end
   if not on(get,id) then metric=0
   elseif lightsOnly then
    local priority=Cues1180.priority(id,d,lead,maxActive==1)
    if priority>0 then metric=priority+min(.25,metric*.09) end
   end
   if metric>.08 then
    if scores then
     scores[#scores+1]={id=id,score=metric,index=i}
    elseif metric>top then
     third,last=second,nextBest
     second,nextBest=first,top
     first,top=id,metric
    elseif metric>nextBest then
     third,last=second,nextBest
     second,nextBest=id,metric
    elseif metric>last then
     third,last=id,metric
    end
   end
  end
 end
 local quality=cheap and 'low' or medium and 'medium' or 'high'
 if packs and not lightsOnly then
  for i,effect in ipairs(packs.entries) do
   if setting(get,'ravePro_'..effect.id,effect.defaultOn and 'on' or 'off')=='on' then
    local mode=effect.cue and setting(get,'raveLaserPattern','mixed')
    local automatic=not effect.cue or ((mode=='mixed' or mode=='auto') and setting(get,'raveShowType','director')=='director')
    if automatic then
     local metric,cue=packs.score(effect,f,stage,d,quality)
     if metric>.08 then scores[#scores+1]={id=effect.id,score=metric,index=#ids+i,bus=effect.bus,cue=cue} end
    end
   end
  end
 end
 if scores and #scores>1 then table.sort(scores,higher) end
 local selected={}
 if forced then
  if (not lightsOnly or Cues1180.usable(forced,opts,noFloor,noWall)) and on(get,forced) and stages[forced] then selected[1]={id=forced,intensity=1} end
 elseif lightsOnly then
  if first then selected[1]={id=first,intensity=clamp(.55+top*.20,0,.93)} end
  if second and maxActive>=2 then selected[2]={id=second,intensity=clamp(.55+nextBest*.20,0,.93)} end
  if third and maxActive>=3 then selected[3]={id=third,intensity=clamp(.55+last*.20,0,.93)} end
 else
  -- A confirmed orbital cue is the Director's headline piece, not a spare
  -- background category discarded when ordinary strobes score highly.
  if major.selected then
   selected[#selected+1]={id=major.selected,intensity=clamp(.92*major.gain,0,.92)}
  end
  local productionLedger={cost=0,groups={}}
  for _,v in ipairs(scores) do
   if #selected>=maxActive then break end
   if v.id~=major.selected and (not packs or packs.admitProduction(packs.byId[v.id],productionLedger,quality)) then
    selected[#selected+1]={id=v.id,intensity=clamp(.55+v.score*.20,0,.93),bus=v.bus,cue=v.cue}
   end
  end
 end
 if not lightsOnly and not forced and ((tonumber(f.proBlinderLevel522)or 0)>.06 or
     (FlashBudget674 and FlashBudget674.sceneBlinder and FlashBudget674.sceneBlinder(f)))
    and on(get,'audience_blinders') and (stage=='drop' or stage=='climax' or stage=='finale' or (FlashBudget674 and FlashBudget674.dropBlinder and FlashBudget674.dropBlinder(f))) then
  local found=false
  for _,q in ipairs(selected)do if q.id=='audience_blinders' then found=true;break end end
  if not found then
   if #selected>=maxActive then selected[#selected]={id='audience_blinders',intensity=.82}
   else selected[#selected+1]={id='audience_blinders',intensity=.82} end
  end
 end
 local safe=setting(get,'raveFlashSafety','standard')
 local selection548
 if not lightsOnly and Selection548 and state548 and opts.selectionSource548 and setting(get,'raveSupportDialogue537','off')=='on' then
  local flash=(tonumber(f.proBlinderLevel522)or 0)>.06 or (FlashBudget674 and FlashBudget674.sceneBlinder and FlashBudget674.sceneBlinder(f))
  -- The real renderer supplies map, rig and surveyed terrain. Detached
  -- source planning remains unchanged; native admission must also prove
  -- prospective site feasibility. The existing pair witness is independent.
  local physical552=opts.physicalContext552 and Physical552 and Physical552.probe(opts,quality) or nil
  if opts.physicalContext552 and not physical552 then physical552=function()return false,'physical-module-unavailable' end end
  selected,selection548=Selection548.resolve(state548,opts.selectionSource548,f,get,scores,selected,{major=major.selected,forced=forced,flash=flash,maxActive=maxActive,quality=quality,requireReservation549=true,transport550=true,handover550=true,physical552=physical552})
 else reset548(state548) end
 -- A witnessed, standard-safety arrival is foreground, not an optional
 -- support lease. Keep the existing slot cap; consume no extra flash budget.
 local reserved=not lightsOnly and not forced and safe=='standard' and setting(get,'raveStrobe','full')~='off'
   and on(get,'audience_blinders') and FlashBudget674 and FlashBudget674.dropBlinder and FlashBudget674.dropBlinder(f)
 if reserved then
  local existing
  for i=#selected,1,-1 do if selected[i].id=='audience_blinders' then existing=table.remove(selected,i) end end
  if #selected>=maxActive then table.remove(selected,#selected) end
  table.insert(selected,1,{id='audience_blinders',intensity=existing and existing.intensity or .82})
 end
 if lightsOnly and frontGain and not forced and #selected>1 then
  local strength=safe=='standard' and 1 or .54
  for i=1,#selected do
   local value=i==1 and frontGain or replyGain
   selected[i].intensity=selected[i].intensity*(1-strength*(1-value))
  end
 end
 local palette=(lightsOnly or look) and setting(get,'ravePaletteMode','authored')
 local global={director=d,stage=stage,personality=personality,
  manualLaserOff=lightsOnly,look1180=look,phase1180=u or 0,open1180=opening or .5,intent1180=intent,
  weight1180=(weight or 0)*(safe=='standard' and 1 or .54),
  mono1180=palette and (palette=='mono' or f.manualLaserColorLock or f.manualPaletteLock),
  pair1180=palette and (f.authoredOwnsPalette or setting(get,'raveColorVision','standard')~='standard'
    or (palette~='rainbow' and palette~='authored')),
  quality=quality,selection548=selection548,
  brightness=brightness*(1-realBlackout)*fade*(darkPolicy and darkPolicy.relativeReserve or 1),density=density,fixtureRequest526=request526,countTrial526=countTrial526,motion=motionScale*personality.velocity,
  flashAllowed=(not lightsOnly and safe=='standard'),directorStrobeHitColour=setting(get,'raveDirectorStrobeColor','show'),stageGate=fade,blackout=false,enabled=#selected>0,
  majorStructureSelected=major.selected,majorStructureGain=major.gain,
  majorStructureSongFamily=major.songFamily,
  orbitalSelected=orbital.selected,orbitalGain=orbital.gain,orbitalReason=orbital.reason,
  orbitalProgram=orbital.program,orbitalEpoch=orbital.epoch,orbitalWindow=orbital.window,
  orbitalTicket=orbital.ticket,orbitalClockAuthority=orbital.clockAuthority,
  orbitalSectionStart=orbital.sectionStart,orbitalSectionFinish=orbital.sectionFinish,
  orbitalCueAge=orbital.age,orbitalCueProgress=orbital.progress,sourceMonumentConfirmed=major.sourceQualified==true,sourceMonumentEventCount=major.epoch,sourceMonumentReason=major.reason}
 if fixtureBus then
  global.fixtureCuePlan=fixtureBus.resolve(f,d,stage,selected,lightsOnly)
 end
 return selected,global
end

-- Real world-space geometry builder. Only the camera-facing optical cross
-- section is view dependent; centerlines, motors, positions and IDs never are.
-- Layout of the existing blinder face, not another light pulse. Locked
-- observer at cue admission selects a world-space front row; no camera chase.
function P.dropBlinderLayout570(drop,j,units,valid)
 local points=drop and drop.points
 if type(points)~='table' or #points<1 or #points>3 then return nil end
 local p=points[(j-1)%#points+1];local side=drop.right or {}
 local l=sqrt((side.x or 0)^2+(side.z or 0)^2)
 local rx,rz=1,0;if l>.1 then rx,rz=side.x/l,side.z/l end
 local off=(floor((j-1)/#points)-(math.ceil(units/#points)-1)*.5)
 local x,y,z=p.x+rx*off*6,p.y+5,p.z+rz*off*6
 local v=drop.view
 if type(v)=='table' and v.valid and type(v.ex)=='number' and type(v.ey)=='number' and type(v.ez)=='number' then
  local dx,dz=p.x-v.ex,p.z-v.ez;local d=sqrt(dx*dx+dz*dz)
  if d>=54 and d<500 then
   local fraction=clamp(65/d,.60,.86)
   local a,b=v.ex+dx*fraction+rx*off*10,v.ez+dz*fraction+rz*off*10
   local h=v.ey+(p.y-v.ey)*fraction+8
   -- Do not move a face close to the player or outside the known world map.
   if valid(a-rx*5,b-rz*5) and valid(a+rx*5,b+rz*5) and h>=p.y-5 then
    return a,h,b,rx,rz,5.0,8.4,true
   end
  end
 end
 return x,y,z,rx,rz,3.8,7.2,false
end
function P.append(rows,n,ctx)
 local f=ctx.festival or {};local get=ctx.settings;local selected,global=P.plan(f,get,ctx)
 local diagnostics={director=global.director,stage=global.stage,manualLaserOff=global.manualLaserOff,intent1180=global.intent1180,selection548=global.selection548,systems={},segments=0,vertices=0,fixtureRequest526=global.fixtureRequest526,countTrial526=global.countTrial526==true,anchor={ctx.ax,ctx.ay,ctx.az},quality=global.quality,brightness=global.brightness,
  majorStructureSelected=global.majorStructureSelected,majorStructureGain=global.majorStructureGain,
  majorStructureSongFamily=global.majorStructureSongFamily,sourceBlackout=(f.blackout or 0),sourcePreDrop=(f.preDrop or 0),sourcePhaseU=(f.phaseU or 0),mapRejected=0,alphaRejected=0,budgetRejected=0,skyRejected=0,viewRejected=0,attemptedSegments=0,monumentalWorldSpace=true,
  orbitalSelected=global.orbitalSelected,orbitalGain=global.orbitalGain or 0,
  orbitalReason=global.orbitalReason,orbitalProgram=global.orbitalProgram,
  orbitalEpoch=global.orbitalEpoch,orbitalWindow=global.orbitalWindow,
  orbitalTicket=global.orbitalTicket,orbitalClockAuthority=global.orbitalClockAuthority,
  orbitalSectionStart=global.orbitalSectionStart,orbitalSectionFinish=global.orbitalSectionFinish,
  orbitalCueAge=global.orbitalCueAge,ringAssemblies=0,sourceMonumentConfirmed=global.sourceMonumentConfirmed==true,sourceMonumentEventCount=global.sourceMonumentEventCount,sourceMonumentReason=global.sourceMonumentReason,
  fixtureCueVersion=global.fixtureCuePlan and global.fixtureCuePlan.version,
  fixtureCueIdentity=global.fixtureCuePlan and global.fixtureCuePlan.identity,
  fixtureCueOwnerIntensity=global.fixtureCuePlan and global.fixtureCuePlan.ownerIntensity,
  fixtureCueOwnerMovement=global.fixtureCuePlan and global.fixtureCuePlan.ownerMovement,
  fixtureCueClock=global.fixtureCuePlan and global.fixtureCuePlan.clockAuthority,
  fixtureCueGroups=global.fixtureCuePlan and global.fixtureCuePlan.fixtureGroups or 0,
  cueScore484=global.fixtureCuePlan and global.fixtureCuePlan.cueScoreId,
  cueMeaning484=global.fixtureCuePlan and global.fixtureCuePlan.cueMeaning}
 if #selected==0 or not ctx.eye then return n,diagnostics end
 local t=tonumber(f.time) or tonumber(ctx.time) or 0
 local ax,ay,az=tonumber(ctx.ax)or 0,tonumber(ctx.ay)or 0,tonumber(ctx.az)or 0
 local radius=clamp(ctx.radius or 48,12,75)*clamp((tonumber(setting(get,'raveProCoverage','100')) or 100)/100,.55,1.4)
 local emit=assert(ctx.emit,'native renderer emitter required')
 -- Extra curve tessellation MUST have GPU line budget or the silhouette shears off.
 local limit=(global.quality=='low' and 220 or global.quality=='medium' and 360 or 850)*6
 local baseN=n
 local activeFamily=nil
 local beamFade486=1
 -- Distinct dimmer envelope on a previously admitted ordinary slot.
 -- Ordinary renderer admission and actual visible proof retain their floors.
 local handoverEnvelope551=1
 local activeDiagnostics551=nil
 local activeLane=1
 local activeBank=nil
 local cohort526=nil
 -- Only existing complete heads, no recalculated spacing or partial geometry.
 -- OFF, low-quality, or protected lanes retain the original index list.
 local function paired526(cap,centered)
  local ids={}
  if cap==4 and global.countTrial526 and global.fixtureRequest526<=1 then
   ids=centered and {2,3} or {1,3}
  else for j=1,cap do ids[j]=j end end
  cohort526={capacity=cap,indices=ids}
  return ids
 end
 local function setLane(index)
  activeLane=1+((floor(tonumber(index) or 1)-1)%4)
  local families=global.fixtureCuePlan and global.fixtureCuePlan.capabilities
  local family=families and families[activeFamily]
  activeBank=family and family.groups[activeLane] or nil
 end
 local function currentHue(h)
  if global.mono1180 then return (tonumber(f.paletteA)or .54)%1 end
  if global.pair1180 then
   return (tonumber(activeLane%2==0 and f.paletteB or f.paletteA)or .54)%1
  end
  return ((h or .5)+(activeBank and activeBank.colorOffset or 0))%1
 end
 local map=ctx.map
 local function valid(x,z)
  if ctx.withinMap then return ctx.withinMap(x,z,map)~=false end
  return true
 end
 -- The *root* is a real valid map-owned festival fixture. Its elevated ring
 -- rails may span across map edges; an out-of-map root can never be accepted.
 if not valid(ax,az) then diagnostics.reason='ring-rig-root-outside-map';return n,diagnostics end
 local skyPose607,skyLevel607
 local function draw(x,y,z,u,v,w,width,r,g,b,a,kind)
  if global.manualLaserOff and kind~='led' then return false end
  -- Large aerial ring spans can cross the administrative town rectangle:
  -- their ANCHOR remains within the actual map and every point is well above
  -- all ordinary walking/building contact surfaces. Reject subterranean rings.
  -- All other families keep their original strict map/occlusion rules.
  if n-baseN>=limit then diagnostics.budgetRejected=diagnostics.budgetRejected+1;return false end
  if kind=='sky-ring' then
   local pose=skyPose607
   if pose and pose.forwardX607 then
    -- Rotate the entire local sculpture, including offsets between banks,
    -- about a single birth pivot. Musical motors retain their own phase.
    local fx,fz=pose.forwardX607,pose.forwardZ607
    local rx,rz=pose.x,pose.z
    x,z=rx-fz*(x-rx)+fx*(z-rz),rz+fx*(x-rx)+fz*(z-rz)
    u,w=rx-fz*(u-rx)+fx*(w-rz),rz+fx*(u-rx)+fz*(w-rz)
   end
   if min(y,v)<ay+P.MONUMENTAL.skyClearance then
    diagnostics.skyRejected=diagnostics.skyRejected+1;return false
   end
  elseif not valid(x,z) or (kind~='ray' and not valid(u,w)) then
   diagnostics.mapRejected=diagnostics.mapRejected+1;return false
  end
  a=clamp(a*(activeBank and activeBank.dimmer or 1)*global.brightness,0,.86)
  if a<.012 then diagnostics.alphaRejected=diagnostics.alphaRejected+1;return false end
  if kind=='sky-ring' and skyLevel607 then
   if skyLevel607<=0 then return false end
   if skyLevel607<=1 then a=a*skyLevel607
   else
    local lift=.22*(skyLevel607-1)*a
    a=a+(.86-a)*lift/(1+lift)
   end
  end
  -- Apply a committed physical handover AFTER the ordinary fixture's
  -- nominal admission. Zero remains closed; dim output never exceeds the
  -- independently admitted full-target alpha. No minimum brightness bump.
  if handoverEnvelope551<1 then
   a=a*handoverEnvelope551
   if a<=0 then return false end
  end
  -- Preserve the normal fixture admission floor and photosensitivity cap.
  -- Only an admitted beam-bus ray fades. Yokes, LEDs and room strobes keep
  -- their own output, and arbitrarily dim nonzero rays can still be submitted.
  if kind=='ray' and beamFade486<1 then
   a=a*beamFade486
   if a<=0 then return false end
  end
  if kind=='ray' and ctx.trace then
   local hit=ctx.trace(x,y,z,u,v,w)
   if hit and hit.u and hit.u>.005 and hit.u<.999 then u,v,w=hit.x+(hit.nx or 0)*.025,hit.y+(hit.ny or 0)*.025,hit.z+(hit.nz or 0)*.025 end
  end
  local old=n
  diagnostics.attemptedSegments=diagnostics.attemptedSegments+1
  n=emit(rows,n,x,y,z,u,v,w,ctx.eye,clamp(width,.08,11),r,g,b,a)
  if n==old then diagnostics.viewRejected=diagnostics.viewRejected+1 end
  -- Optional read-only physical witness; the renderer still owns all geometry.
  if n>old then
   if activeDiagnostics551 then
    activeDiagnostics551.minAlpha=math.min(activeDiagnostics551.minAlpha or a,a)
    activeDiagnostics551.maxAlpha=math.max(activeDiagnostics551.maxAlpha or a,a)
    if a<.012 then activeDiagnostics551.subthreshold=activeDiagnostics551.subthreshold+1 end
   end
   -- Newly retained dim fade geometry MUST NOT lower the existing
   -- physical-pair admission threshold. Only actual eligible rows at the
   -- ordinary alpha floor enter the independent transaction witness.
   if ctx.pairWitness546 and (handoverEnvelope551==1 or a>=.012) then
    local family=global.fixtureCuePlan and global.fixtureCuePlan.capabilities[activeFamily]
    ctx.pairWitness546(rows,old+1,n,activeFamily,kind,activeBank,family)
   end
  end
  return n>old
 end
 local function led(x,y,z,u,v,w,a,h,width,strobeWhite)
  local r,g,b=hue(currentHue(h))
  if strobeWhite then r,g,b=1,1,1
  elseif ctx.color532 then r,g,b=ctx.color532(activeFamily,r,g,b,false) end
  -- Independent physical LED tube and local halo, not a long coherent laser.
  if draw(x,y,z,u,v,w,width or .9,r,g,b,a,'led') then
   if global.quality=='high' then
    ctx.setHalo(1)
    draw(x,y,z,u,v,w,(width or .9)*2.6,r,g,b,a*.11,'led')
    ctx.setHalo(0)
   end
  end
 end
 local function ray(x,y,z,u,v,w,a,h,width)
  local r,g,b=hue(currentHue(h))
  if ctx.color532 then r,g,b=ctx.color532(activeFamily,r,g,b,false) end
  ctx.setHalo(1);draw(x,y,z,u,v,w,(width or 1)*2.6,r,g,b,a*.22,'ray');ctx.setHalo(0)
  draw(x,y,z,u,v,w,width or 1,r,g,b,a*.65,'ray')
 end
 local function warm(x,y,z,u,v,w,a)draw(x,y,z,u,v,w,1.8,1,.71,.36,a,'led')end
 local function point(x,y,z,a,h,sz,strobeWhite)
  sz=sz or .75
  led(x-sz,y,z,x+sz,y,z,a,h,sz*.9,strobeWhite)
  led(x,y-sz,z,x,y+sz,z,a*.74,h,sz*.7,strobeWhite)
  if global.quality=='high' then led(x,y,z-sz,x,y,z+sz,a*.54,h,sz*.7,strobeWhite) end
 end
 -- Pass461 PURE LIGHT ONLY. No rails, winches, spokes, trusses, fixtures,
 -- suspension, or metallic elements exist in ring geometry. Every submitted
 -- primitive represents light: a diffuse luminous halo, a saturated emissive
 -- ribbon, and (HIGH quality only) short white-hot optical core segments.
 -- All layers follow exactly ONE world-space orbital centerline, rather than
 -- creating visible parallel structural rails. Existing emitter provides real
 -- world depth, but this is not a true participating-media simulation.
 local function ring(cx,cy,cz,r,tilt,azimuth,rotation,steps,alpha,seed,cathedral)
  local ca,sa,st,ct=cos(azimuth),sin(azimuth),sin(tilt),cos(tilt)
  diagnostics.ringRadiusMin=min(diagnostics.ringRadiusMin or r,r)
  diagnostics.ringRadiusMax=max(diagnostics.ringRadiusMax or r,r)
  diagnostics.ringDiameterMax=2*diagnostics.ringRadiusMax
  diagnostics.ringCenters=diagnostics.ringCenters or {}
  diagnostics.ringCenters[#diagnostics.ringCenters+1]={cx,cy,cz}
  diagnostics.ringOrientations=diagnostics.ringOrientations or {}
  diagnostics.ringOrientations[#diagnostics.ringOrientations+1]={tilt,azimuth,rotation}
  diagnostics.ringRoot={ax,ay,az}
  diagnostics.ringMaterial='pure-light'
  diagnostics.ringHardwareSegments=0
  diagnostics.ringSupportSegments=0
  local centerline={}
  for i=0,steps-1 do
   local a=(i/steps)*TAU+rotation
   local ua,va=cos(a),sin(a)
   centerline[i+1]={cx+r*(ca*ua-sa*st*va),cy+r*ct*va,cz+r*(sa*ua+ca*st*va)}
  end
  local hueBase=((tonumber(f.paletteA)or .52)+seed*.077)%1
  local function chroma(i)
   local h=(hueBase+i*.008+sin(t*.065+seed*.7)*.012)%1
   local cr,cg,cb=hue(h)
   return cr,cg,cb
  end
  local segments=0
  -- A deliberately slow musical brightness ripple, never a strobe and never
  -- a hardware pixel or radial brace. All shaders stay below original alpha
  -- limits and are subject to the existing blackout and individual OFF gates.
  local function ripple(i)
   return .70+.30*sin(t*(.30+.009*seed)-i*TAU*2/steps+seed*.63)^2
  end
  ctx.setHalo(1)
  for i=1,steps do
   local j=(i%steps)+1
   local p,q=centerline[i],centerline[j]
   local cr,cg,cb=chroma(i)
   if draw(p[1],p[2],p[3],q[1],q[2],q[3],cathedral and 8.6 or 7.5,
     cr,cg,cb,alpha*.27*ripple(i),'sky-ring') then segments=segments+1 end
  end
  ctx.setHalo(0)
  for i=1,steps do
   local j=(i%steps)+1
   local p,q=centerline[i],centerline[j]
   local cr,cg,cb=chroma(i)
   if draw(p[1],p[2],p[3],q[1],q[2],q[3],cathedral and 3.8 or 3.4,
     .24+.76*cr,.24+.76*cg,.24+.76*cb,alpha*.88*ripple(i),'sky-ring') then segments=segments+1 end
  end
  if global.quality=='high' then
   -- An optical core is light of the SAME centerline, not a physical tube.
   -- Alternate arcs avoid budget exhaustion for 4 monumental Cathedral rings.
   for i=1,steps,2 do
    local j=(i%steps)+1
    local p,q=centerline[i],centerline[j]
    local cr,cg,cb=chroma(i)
    if draw(p[1],p[2],p[3],q[1],q[2],q[3],1.20,
      .65+.35*cr,.65+.35*cg,.65+.35*cb,alpha*.58*ripple(i),'sky-ring') then segments=segments+1 end
   end
  end
  diagnostics.ringAssemblies=(diagnostics.ringAssemblies or 0)+1
  diagnostics.ringSegments=(diagnostics.ringSegments or 0)+segments
  diagnostics.ringLightSegments=(diagnostics.ringLightSegments or 0)+segments
 end
 local function bass()return clamp(f.bassLine or f.bass or 0,0,1)end
 local function kick()return clamp(f.kick or f.impact or 0,0,1)end
 local function snare()return clamp(f.snare or f.high or 0,0,1)end
 local function mood()return (tonumber(f.paletteA)or .54)%1 end
 local function gain1180(x,y)
  if not global.look1180 then return 1 end
  return Cues1180.gain(global,x,y)
 end
 local function shortMotion(speed,phase)
  local bank=activeBank
  local p=t*speed*global.motion*(bank and bank.speed or 1)
    +(phase or 0)+(bank and bank.phase or 0)*TAU
  return p + .24*sin(p*.38) -- continuous angular velocity, no discrete snap
 end
 if not P._placement655Resolved then
  P._placement655Resolved=true
  if type(V)=='table' and type(V.require)=='function' then
   local ok,p=pcall(V.require,'RaveMonumentWorldPlacement655')
   if ok and type(p)=='table' and p.place then P._placement655=p end
  end
 end
 local placementModule=P._placement655
 local front=nil
 local forcedFamily=ctx.forceFamily
 local birthIdentity=not global.manualLaserOff and tostring(f.songId or f.trackId or f.serial or'unknown')..':'..
   tostring(global.orbitalTicket or f.directorSharedSectionStart or'unknown-section')..':'..
   tostring(forcedFamily or global.majorStructureSelected or'none')
 local function frontFor(family)
  if not placementModule then return nil end
  if not front or front.family~=family then
   local pose=placementModule.place({x=ax,y=ay,z=az,map=ctx.map,mapId=ctx.mapId,
     family=family,identity=birthIdentity,view=ctx.view,withinMap=ctx.withinMap,
     songId=tostring(f.songId or f.trackId or f.serial or 'unknown'),
     spread=(f.songId~=nil or f.trackId~=nil or f.serial~=nil)})
   front=pose;front.family=family
   diagnostics.monumentPlacement=pose.status
   diagnostics.monumentWorldFixed=pose.worldFixed
   diagnostics.monumentWorldCenter={pose.x,pose.y,pose.z}
   diagnostics.monumentBirthDistance=pose.birthDistance
   diagnostics.monumentBirthProjection={pose.projectedX,pose.projectedY}
  end
  return front
 end
 local program=P.ORBITAL_PROGRAMS[global.orbitalProgram] or P.ORBITAL_PROGRAMS.stadium_crown
 local age=max(0,tonumber(global.orbitalCueAge) or 0)
 diagnostics.orbitalMovementProgram=global.orbitalProgram
 -- Three distinct *world-space* monumental architectures. They are all
 -- pure emissive light (no physical trusses or camera-attached effects),
 -- reuse the same strict finite GPU/opacity budget and 10s source ticket.
 local function skyRibbon(x,y,z,u,v,w,a,h,width)
  local r,g,b=hue((mood()+h)%1)
  ctx.setHalo(1)
  draw(x,y,z,u,v,w,width*2.8,r,g,b,a*.22,'sky-ring')
  ctx.setHalo(0)
  draw(x,y,z,u,v,w,width,.42+.58*r,.42+.58*g,.42+.58*b,a*.76,'sky-ring')
 end
 -- Build a single dispatcher for the selected slots. All coordinates and
 -- dependencies remain local to this draw. No cross-frame scratch is shared.
 local function render(family,a)
  if family=='kinetic_rings' then
  local c=global.quality=='low' and 1 or (global.quality=='high' and 3 or 2)
  -- Pass472: finer true world-space orbital centerlines without new support
  -- hardware or camera-facing bends. Ring count and radius remain unchanged.
  -- Worst-case sky-ring segments stay under per-tier budgets (low 176/220,
  -- medium 288/360, high 720/850 for the 4 Cathedral loops).
  local steps=global.quality=='low' and 44 or global.quality=='medium' and 64 or 80
  for j=1,c do
   setLane(j)
   local side=(j%2==0) and -1 or 1
   -- 80-108+ world-unit diameters at EVERY quality tier. Neither map-room
   -- radius nor COMPACT installation coverage can shrink the physical rings.
   local rr=P.MONUMENTAL.kineticMinRadius+(j-1)*P.MONUMENTAL.kineticRadiusStep
   -- Movement personalities alter speed and artwork, NEVER installed size.
   local motor=shortMotion(side*(.035+.012*j)*program.motor,j*.83+program.phase*j)
   local tilt=program.tilt+.30*sin(shortMotion((.046+.006*j)*program.motor,j*.31+program.phase))
   local azimuth=program.azimuth+.27*j+t*.016*side*program.motor+program.sweep*sin(t*(.023+.004*j)*program.motor+j)
   local pose=frontFor('kinetic_rings')
   local cx=(pose and pose.x or ax)+(j-(c+1)/2)*12*program.spread
   local cy=(pose and pose.y or ay+P.MONUMENTAL.kineticBaseY)+(j-1)*P.MONUMENTAL.kineticLayerY+program.vertical*sin(t*.045*program.motor+j)
   local cz=(pose and pose.z or az+8)+(j-1)*7*program.spread+program.offset
   local layerGate=.70+.30*smooth((age-program.layerDelay*(j-1))/1.4)
   ring(cx,cy,cz,rr,tilt,azimuth,motor,steps,a*.94*layerGate,j,false)
  end
  elseif family=='prism_heads' then
  local count=global.quality=='low' and 3 or global.quality=='medium' and 5 or facet[1+((floor(t/42)+global.personality.lead)%5)]
  for j=1,2 do
   setLane(j)
   local side=j==1 and -1 or 1;local px=ax+side*radius*.5;local pz=az+17;local py=ay+24
   if global.manualLaserOff then
    -- Fixed prism cells fade through the chosen pattern. No rotating
    -- rods, housings, long lines, sky rays or terrain stand-ins.
    local petals=global.quality=='low' and 6 or global.quality=='medium' and 8 or 12
    for k=1,petals do
     local ang=TAU*k/petals;local x,y=cos(ang),sin(ang)
     local px1,py1=px+6*x,py+6*y
     local tint=mood()+side*.24*k/petals
     local level=a*.62*gain1180(x,y)
     led(px1-x,py1-y,pz,px1+x,py1+y,pz,level,tint,2.15)
    end
   else
   local heading=shortMotion((.08+j*.029)*side,j*1.5)
   -- Short physical yoke and neck, independently aimed before beams split.
   led(px-1.8,py-3,pz,px-1.8,py+1.5,pz,a*.38,mood(),.95)
   led(px+1.8,py-3,pz,px+1.8,py+1.5,pz,a*.38,mood(),.95)
   led(px-1.8,py+1.5,pz,px+1.8,py+1.5,pz,a*.52,mood(),1.05)
   local tilt=.23+sin(shortMotion(.037*j,j))* .22
   for k=1,count do
    local spread=(k-(count+1)*.5)*(.07+.04*bass())
    local ang=heading+spread
    local dim=gain1180(2*(k-1)/(count-1)-1,side*.65)
    ray(px,py,pz,px+cos(ang)*radius*.86,ay+4+tilt*radius*.3,pz+sin(ang)*radius*.86,a*.45*dim,mood()+(k%3)*.08,1.1)
   end
   end
  end
  elseif family=='architectural_uplight' then
  local facade=ctx.facade
  if not facade then return end -- no guessed wall or fabricated building receiver
  local x,z=facade[1],facade[2];local dx,dz=tonumber(facade.dirX)or 0,tonumber(facade.dirZ)or 1
  local num=global.quality=='low' and 2 or 4
  for _,j in ipairs(paired526(num,true)) do
   setLane(j)
   local offset=(j-(num+1)/2)*8;local px=x+offset*dz-dx*3;local pz=z-offset*dx-dz*3
   local x=2*(j-1)/(num-1)-1
   if global.manualLaserOff then
    -- Surveyed facade only, using the same existing offsets.
    for k=1,4 do
     local y=ay+1+3.3*(k-1)
     led(px-dz*1.25,y,pz+dx*1.25,px+dz*1.25,y,pz-dx*1.25,
       a*(.52-.05*k)*gain1180(x,(k-2.5)*.5),mood()+j*.042,3.3)
    end
   else
    ray(px,ay+.6,pz,px+dx*4,ay+16+2*sin(j+t*.12),pz+dz*4,a*.39*gain1180(x,.3),mood()+j*.042,3.1)
   end
  end
  elseif family=='audience_blinders' then
  if setting(ctx.settings,'raveStrobe','full')=='off' then diagnostics.blinderReason='user-strobe-off';return end
  local drop=FlashBudget674 and FlashBudget674.dropBlinder and FlashBudget674.dropBlinder(f,t)
  local cue=type(f.directorEnergyCue522)=='table' and f.directorEnergyCue522 or nil
  local scene=FlashBudget674 and FlashBudget674.sceneBlinder and
    FlashBudget674.sceneBlinder(f)
  local hit=math.max(cue and clamp(tonumber(f.proBlinderLevel522)or 0,0,1) or 0,
    scene and clamp(FlashBudget674.blinderLevel(f),0,1) or 0)
  if not cue and not scene then hit=max(kick(),clamp(f.dropEvent or 0,0,1)) end
  diagnostics.blinderSourceImpact=hit
  diagnostics.blinderProof=drop and drop.roomProof or cue and (cue.reason or cue.veto) or 'legacy_without_source_energy_judge' 
  if hit<((cue or scene) and .06 or .45) then diagnostics.blinderReason=cue and 'no-verified-source-time-white-hit' or 'no-current-audio-impact';return end
  local safe=global.flashAllowed and 1 or .30
  local pulse=(cue or scene) and hit or (global.flashAllowed and smooth((hit-.4)/.6) or .22+.13*hit)
  -- Pass674: even STANDARD shared AUTO spends one original-source blinder
  -- event at most once per 24 seconds. Reduced/No Flash spend NONE.
  if f.directorSharedConductor==true then
   local why
   if FlashBudget674 then pulse,why=FlashBudget674.blinder(f,t,setting(ctx.settings,'raveFlashSafety','standard'),pulse) else pulse=0;why='module' end
   diagnostics.blinderBudget571=why
   if pulse<=.001 then diagnostics.blinderReason='flash-budget:'..tostring(why);return end
  end
  diagnostics.blinderReason='admitted';diagnostics.blinderPulse571=pulse
  -- On a witnessed drop, the existing six/three blinder units occupy the
  -- committed focal composition. No screen-space overlay or camera chase.
  local units=global.quality=='low' and 3 or 6
  for j=1,units do
   setLane(j)
   local x,y,z=ax+(j-3.5)*6,ay+19,az+14
   local rx,rz=1,0
   local half,faceWidth,front=1.2,2.0,false
   if drop then
    local a1,a2,a3,a4,a5,a6,a7,a8=P.dropBlinderLayout570(drop,j,units,valid)
    if a1 then x,y,z,rx,rz,half,faceWidth,front=a1,a2,a3,a4,a5,a6,a7,a8 end
   end
   -- Pass699: genuine neutral WHITE controlled blinder moment, not the
   -- old amber decorative LED. Same source-event budget, geometry count,
   -- flash restrictions and user/manual OFF authorities as before.
   local before=n
   draw(x-half*rx,y,z-half*rz,x+half*rx,y,z+half*rz,faceWidth,1,1,1,a*(drop and .90 or .60)*pulse*safe,'led')
   if j%2==0 then
     -- Secondary existing line becomes a broad, soft local halo; no new row.
     if drop then ctx.setHalo(1) end
     draw(x,y-(drop and 3.1 or 1.4),z,x,y+(drop and 3.1 or 1.4),z,drop and 8.8 or 1.8,1,1,1,a*(drop and .48 or .45)*pulse*safe,'led')
     if drop then ctx.setHalo(0) end
   end
   if drop then diagnostics.dropBlinderSubmitted568=(diagnostics.dropBlinderSubmitted568 or 0)+n-before;if front and n>before then diagnostics.dropBlinderFront570=(diagnostics.dropBlinderFront570 or 0)+1 end end
  end
  elseif family=='pixel_strobes' then
  -- Cap spatially-localized flash sequences to <=2.4 cycles/sec even in
  -- NORMAL mode. Respect the actual song BPM when known, never >3 Hz.
  -- The reduced-flashing setting uses an ambient travelling wave only.
  local bpm=tonumber(f.bpm)or tonumber(f.tempo)or 135
  local rate=global.flashAllowed and clamp(bpm/60,.5,2.4) or .28
  diagnostics.pixelStrobeHz=f.directorSharedConductor==true and 0 or rate
  local units=global.quality=='low' and 8 or 16
  for j=1,units do
   setLane(j)
   local phase=(t*rate+(j-1)/units*TAU)
   local dim
   if f.directorSharedConductor==true then
    -- A measured passage may light a sequential wave, NEVER toggle the
    -- entire pixel field on every backbeat, even in Standard mode.
    dim=.24+.10*sin(t*.30-j*.36)
   else
    dim=global.flashAllowed and (sin(phase*TAU)> .2 and .44 or .03) or (.22+.10*sin(phase))
    if snare()<.18 then dim=dim*.55 end
   end
   point(ax+(j-(units+1)/2)*3.4,ay+24,az+16,a*dim,mood()+(j%3)*.08,.55,
     global.directorStrobeHitColour=='white')
  end
  elseif family=='followspots' then
  if global.manualLaserOff then
   -- Blend fixed ground contacts instead of tracing a moving beam or
   -- caching an unbounded sequence of moving terrain probes.
   local n=global.quality=='low' and 2 or global.quality=='medium' and 3 or 4
   local span=radius*.65
   for j=-n,n do
    local x=j/n;local xx,zz=ax+x*span,az+8
    local s=ctx.surface and valid(xx,zz) and ctx.surface(xx,zz)
    if s and s.valid and not s.water and s.kind~='water' then
     setLane(j+n+1)
     local h=(tonumber(s.groundY) or ay)+.28
     local dim=a*.54*gain1180(x,.26)
     local tint=mood()+.08*x
     led(xx-2,h,zz,xx+2,h,zz,dim,tint,4.4)
     led(xx,h,zz-2,xx,h,zz+2,dim*.67,tint,4.4)
    end
   end
   return
  end
  local target=ctx.landmark
  if not target then return end
  for j=1,(global.quality=='low' and 1 or 2) do
   setLane(j)
   local side=j==1 and -1 or 1
   local sx=ax+side*radius*.52;local sz=az-10;local sy=ay+34
   local settle=.18*sin(shortMotion(.06+j*.013,j))
   local x,z=target.x+settle,target.z
   if global.look1180 then
    local u=global.phase1180
    x=x+side*radius*.165*cos(TAU*u)*global.weight1180
    z=z+radius*.085*sin(TAU*u)*global.weight1180
   end
   ray(sx,sy,sz,x,target.y or ay+14,z,a*.32*gain1180(side*.45,.2),mood()+.03*j,3.0)
  end
  elseif family=='floor_led_grids' then
  local step=global.quality=='low' and 5 or 4
  local rowsCount=global.quality=='high' and 5 or 3
  for x=-rowsCount,rowsCount do
   for z=-rowsCount,rowsCount do
    setLane((x+rowsCount)*2+(z+rowsCount)+1)
    if (abs(x)+abs(z))%2==0 then
     local xx,zz=ax+x*step*2,az+z*step*2
     -- Probe real terrain/water instead of placing a blanket ground plane.
     local surface=ctx.surface and ctx.surface(xx,zz) or nil
     if activeDiagnostics551 then
      activeDiagnostics551.surfaceProbes=activeDiagnostics551.surfaceProbes+1
      if not surface or not surface.valid then activeDiagnostics551.surfaceInvalid=activeDiagnostics551.surfaceInvalid+1
      elseif surface.water==true or surface.kind=='water' then activeDiagnostics551.surfaceWater=activeDiagnostics551.surfaceWater+1 end
     end
     if surface and surface.valid and surface.water~=true and surface.kind~='water' then
      local py=(tonumber(surface.groundY)or ay)+.28
      local intensity
      if global.look1180 then
       intensity=a*.45*gain1180(x/rowsCount,z/rowsCount)
      else
       local ripple=sin(sqrt(x*x+z*z)*1.5-t*(.50+.20*bass()))
       intensity=a*(.23+.22*ripple*ripple)
      end
      led(xx-2,py,zz,xx+2,py,zz,intensity,mood()+.11*(x+z),.70)
      led(xx,py,zz-2,xx,py,zz+2,intensity*.62,mood()+.11*(x+z),.65)
     end
    end
   end
  end
  elseif family=='searchlights' then
  for _,j in ipairs(paired526(global.quality=='low' and 2 or 4,false)) do
   setLane(j)
   local x=ax+cos(j*TAU/4)*radius*.65;local z=az+sin(j*TAU/4)*radius*.65
   if global.manualLaserOff then
    -- Only the four wide lamp faces are visible. The light travels by
    -- handing brightness to fixed cells, leaving the lamp world anchor alone.
    for k=-2,2 do
     local dim=gain1180(k*.45,(j-2.5)*.47)
     local y=ay+12+1.4*(2-abs(k))
     local xx=x+k*3.4
     led(xx-.95,y,z,xx+.95,y,z,a*.62*dim,mood()+j*.035,3.2)
    end
   else
    local angle=shortMotion((j%2==0 and -.026 or .032),j*.73)
    ray(x,ay+8,z,x+cos(angle)*radius*.6,ay+85,z+sin(angle)*radius*.6,a*.29*gain1180((j-2.5)*.5,.4),mood()+j*.035,4.5)
   end
  end
  elseif family=='meteor_lights' then
  for j=1,(global.quality=='low' and 3 or 7) do
   setLane(j)
   local speed=.25+j*.037*global.motion
   local frac=(t*speed+j*.271)%1
   local x=ax+(j-4)*7+cos(j*2.2)*7;local z=az-25+frac*radius*1.1
   local y=ay+60-frac*32
   local dim=a*gain1180((j-4)/3,frac*2-1)
   point(x,y,z,dim*(.70-.40*frac),mood()+.06*j,.65)
   for k=1,3 do
    local d=k*.09
    if frac>d then led(x, y+8*d, z-radius*.8*d,x, y+15*d,z-radius*.8*(d+.07),dim*(.28-k*.07),mood()+.06*j,.48) end
   end
  end
  elseif family=='star_curtains' then
  local columns=global.quality=='low' and 5 or 9
  for j=1,columns do
   setLane(j)
   local x=ax+(j-(columns+1)/2)*6
   local side=2*(j-1)/(columns-1)-1
   if not global.manualLaserOff then led(x,ay+42,az+16,x,ay+20,az+16,a*.28*gain1180(side,0),mood(),.48) end
   for k=1,4 do
    local twinkle
    if global.look1180 then twinkle=.87*gain1180(side,(2.5-k)*.55)
    else twinkle=.55+.32*sin(t*(.3+.047*j)+j*1.8+k*.9)^2 end
    point(x,ay+41-k*5,az+16,a*twinkle,mood()+.034*k,.68)
   end
  end
  elseif family=='silhouette_lighting' then
  local target=ctx.landmark
  if not target then return end
  -- Backlight stays behind landmark and is clipped by real solid geometry.
  for _,j in ipairs(paired526(global.quality=='low' and 2 or 4,false)) do
   setLane(j)
   local ang=j*TAU/4+(global.manualLaserOff and 0 or .12*sin(t*.08))
   local sx=target.x+cos(ang)*7;local sz=target.z+sin(ang)*7
   if global.manualLaserOff then
    for k=1,3 do
     local y=ay+4*k
     local dim=gain1180(cos(ang),(k-2)*.7)
     led(sx-1,y,sz,sx+1,y,sz,a*.48*dim,mood()+.07*j,3)
    end
   else
    ray(sx,ay+2,sz,target.x+cos(ang)*5,(target.y or ay+13)+9,target.z+sin(ang)*5,a*.24*gain1180(cos(ang),sin(ang)),mood()+.07*j,4.8)
   end
  end
  elseif family=='orbital_cathedral' then
  local m=global.quality=='low' and 2 or global.quality=='medium' and 3 or 4
  -- Pass472: match chord density to the giant 116–164-unit sky arches.
  -- Reserve optical budget for the complete luminous curve first.
  local steps=global.quality=='low' and 44 or global.quality=='medium' and 48 or 72
  local dur=max(100,tonumber(f.duration)or 230)
  local u=clamp(t/dur,0,1)
  -- Authored continuous transitions: arch -> tunnel -> dome -> crown.
  -- Smoothstep prevents each new form from snapping on a musical boundary.
  local tunnel=smooth((u-.20)/.12)
  local dome=smooth((u-.49)/.12)
  local crown=smooth((u-.77)/.11)
  diagnostics.cathedralProgress=u
  diagnostics.cathedralStage=(u<.26 and 'arch') or (u<.55 and 'tunnel') or (u<.83 and 'dome') or 'crown'
  for j=1,m do
   setLane(j)
   local layer=(j-1)/max(1,m-1)
   local side=(j%2==0) and -1 or 1
   local rr=P.MONUMENTAL.cathedralMinRadius+(j-1)*P.MONUMENTAL.cathedralRadiusStep
   local motor=shortMotion(side*(.019+j*.005)*program.motor,j*.6+program.phase)
   local tilt=(program.tilt+.18*layer+.15*sin(t*.035*side*program.motor+j))*(1-tunnel)+(.08+.17*layer)*tunnel
   tilt=tilt*(1-dome)+(.51+.26*layer+program.sweep*.3)*dome
   tilt=tilt*(1-crown)+(program.tilt*.35+.16*layer)*crown
   -- Each 116-164 unit diameter orbital lives above occupied town scenery.
   -- No camera angle/view range is consulted to place or move it.
   local pose=frontFor('orbital_cathedral')
   local cy=(pose and pose.y or ay+P.MONUMENTAL.cathedralBaseY)+layer*P.MONUMENTAL.cathedralLayerY+program.vertical*sin(t*(.034+.003*j)*program.motor+j*.77)
   local cz=(pose and pose.z or az+8)+tunnel*layer*23*program.spread-dome*layer*12+program.offset
   local cx=(pose and pose.x or ax)+(layer-.5)*(34*dome*program.spread)+crown*(layer-.5)*24
   local azimuth=program.azimuth+j*.24+motor*(.24+.08*layer)+t*.012*side*program.motor+program.sweep*sin(t*.024*program.motor+j)
   local layerGate=.68+.32*smooth((age-program.layerDelay*(j-1))/1.5)
   ring(cx,cy,cz,rr,tilt,azimuth,motor*.68,steps,a*.79*layerGate,j*2,true)
  end
  elseif family=='solar_helix' then
  local steps=global.quality=='low' and 35 or global.quality=='medium' and 49 or 72
  local turns=1.7
  for strand=1,2 do
   setLane(strand)
   for j=0,steps-1 do
    local u,v=j/steps,(j+1)/steps
    local function xyz(q)
     local angle=q*TAU*turns+(strand-1)*pi+t*.09*program.motor
     local rr=30+5*sin(q*pi)
     return ax+rr*cos(angle),ay+37+q*69,az+17+rr*sin(angle)
    end
    local x,y,z=xyz(u);local ex,ey,ez=xyz(v)
    skyRibbon(x,y,z,ex,ey,ez,a*(.78+.10*sin(u*TAU+t*.13)^2),.09+.17*strand,2.0)
   end
  end
  diagnostics.songMonumentForm='double_helical_sky_spires'
  elseif family=='prism_crown' then
  local petals=global.quality=='low' and 5 or global.quality=='medium' and 7 or 9
  local cy=ay+106
  for j=1,petals do
   setLane(j)
   local theta=(j-1)*TAU/petals+t*.038*program.motor
   local half=TAU/petals*.35
   local r=57
   local x1,z1=ax+cos(theta-half)*r,az+17+sin(theta-half)*r
   local x2,z2=ax+cos(theta+half)*r,az+17+sin(theta+half)*r
   local xm,zm=ax+cos(theta)*r*1.21,az+17+sin(theta)*r*1.21
   local yy=ay+48+4*sin(t*.10+j)
   skyRibbon(x1,yy,z1,xm,ay+80,zm,a,.08+.048*j,2.5)
   skyRibbon(xm,ay+80,zm,x2,yy,z2,a,.08+.048*j,2.5)
   skyRibbon(x1,yy,z1,ax,cy,az+17,a*.78,.08+.048*j,1.5)
   skyRibbon(x2,yy,z2,ax,cy,az+17,a*.78,.08+.048*j,1.5)
  end
  diagnostics.songMonumentForm='radial_prismatic_petal_crown'
  elseif family=='aurora_bridge' then
  local strands=global.quality=='low' and 3 or 4
  local steps=global.quality=='low' and 21 or global.quality=='medium' and 31 or 49
  for j=1,strands do
   setLane(j)
   for k=0,steps-1 do
    local function xyz(u)
     local x=ax+(u-.5)*132
     local z=az+3+j*13+3*sin(t*.085+u*pi*2+j*.65)
     local y=ay+42+52*sin(pi*u)+(j-1)*5
     return x,y,z
    end
    local x,y,z=xyz(k/steps);local ex,ey,ez=xyz((k+1)/steps)
    skyRibbon(x,y,z,ex,ey,ez,a*(.83+.12*sin(t*.12+j*.5)^2),.25+.048*j,2.5)
   end
  end
  diagnostics.songMonumentForm='layered_arching_aurora_bridges'
  elseif family=='living_canopy' then
  local side=global.quality=='low' and 3 or 5
  for x=-side,side do
   for z=-side,side do
    setLane((x+side)*2+(z+side)+1)
    if (x+z)%2==0 then
     local px,pz=ax+x*5,az+z*5+15
     local y=ay+43+4*sin(t*.33+sqrt(x*x+z*z)*.65)+2*sin(t*.17+x*.34)
     local alpha=a*(.22+.13*sin(t*.29+x*.25-z*.31)^2)
     point(px,y,pz,alpha,mood()+.02*x,.52)
     if x<side then led(px,y,pz,px+4.3,y+.8*sin(t*.25+z*.3),pz,alpha*.24,mood()+.02*x,.50) end
    end
   end
  end
 -- Pass515: independent 3D addressable light tubes, not another laser shape.
 -- Four fixture banks each own stable world columns. Every module is driven by
 -- smooth measured-source energy and an independent slow phase, rather than
 -- beat-wide hard flashing. The certified fixture root comes from WorldTour.
  elseif family=='spatial_pixel_tubes' then
  local columns=(global.quality=='low' and 4) or (global.quality=='medium' and 6) or 8
  local cells=(global.quality=='low' and 3) or (global.quality=='medium' and 4) or 6
  local laneEnergy={clamp(f.sub or f.bassLine or f.bass or 0,0,1),
    clamp(f.body or f.bassLine or f.bass or 0,0,1),
    clamp(f.high or f.hat or f.snare or 0,0,1),
    clamp(f.air or f.lead or f.vocal or 0,0,1)}
  local look=tostring(setting(ctx.settings,'raveProPixelTubeLook','weave'))
  if look~='cascade' and look~='aurora' then look='weave' end
  diagnostics.pixelTubeLook=look
  diagnostics.pixelTubePixels=0;diagnostics.pixelTubeColumns=columns
  diagnostics.pixelTubeOrigin={ax,ay,az}
  for j=1,columns do
   local bank=1+((j-1)%4);setLane(bank)
   local side=(j%2==0)and 1 or -1
   local depth=floor((j-1)/2)
   local px=ax+side*(10+depth*3.8)
   local pz=az+12+depth*5.4
   local y0=ay+9+(j%3)*1.2
   local gap=2.7
   for k=1,cells do
    -- Never alter physical tube sites with the camera, player, or beat.
    local wave,hueBase
    if look=='cascade' then
      wave=.5+.5*sin(t*(.36+.014*bank)-k*.91+j*.18)
      hueBase=mood()+bank*.047+k*.012
    elseif look=='aurora' then
      wave=.5+.5*sin(t*(.115+.006*bank)+j*.27+k*.31)
      hueBase=mood()+.027*j+.021*sin(t*.075+k*.27)
    else
      wave=.5+.5*sin(t*(.29+.022*bank)+j*.79-k*.56)
      hueBase=mood()+bank*.070+j*.011+k*.005
    end
    local energy=.66+.34*laneEnergy[bank]
    local alpha=a*(.36+.39*wave)*energy
    local bottom=y0+(k-1)*gap
    local top=bottom+gap*.88
    led(px,bottom,pz,px,top,pz,alpha,hueBase,.56)
    diagnostics.pixelTubePixels=diagnostics.pixelTubePixels+1
   end
  end
  diagnostics.pixelTubeClock='original-song-seconds'
  diagnostics.pixelTubeOwner='map-owned-world-tour-rig'
  elseif family=='volumetric_sculptures' then
  local fog=clamp(f.fog or f.scatter or 0,0,2)
  if fog<.10 then return end
  local density=.21+.26*min(1,fog)
  for j=1,(global.quality=='low' and 4 or 8) do
   setLane(j)
   local ang=j*TAU/(global.quality=='low' and 4 or 8)+shortMotion(.014,j)*.16
   local x=ax+cos(ang)*radius*.32;local z=az+sin(ang)*radius*.32+15
   local tx=ax+cos(ang)*radius*.48;local tz=az+sin(ang)*radius*.48+15
   -- Broad distributed shafts, not the pre-existing laser-gate grammar.
   ctx.setHalo(1)
   local r,g,b=hue(mood()+j*.022)
   draw(x,ay+1,z,tx,ay+44+4*sin(t*.19+j),tz,7.5,r,g,b,a*density,'ray')
   ctx.setHalo(0)
  end
  end
 end
 for _,active in ipairs(selected) do
  local family=active.id;local before=n
  local bus=active.bus or (fixtureBus and fixtureBus.BUSES and fixtureBus.BUSES[family])
  beamFade486=bus=='beam' and (f.laserFade486 or 1) or 1
  activeFamily=family;cohort526=nil;setLane(1)
  local rendererIntensity=active.intensity
  handoverEnvelope551=1;activeDiagnostics551=nil
  if global.selection548 and global.selection548.liveSelection and type(active.handoverEnvelope551)=='number' and type(active.baseIntensity551)=='number'
      and active.handoverEnvelope551>=0 and active.handoverEnvelope551<=1 and active.baseIntensity551>=0 and active.baseIntensity551<=1
      and abs(active.intensity-active.baseIntensity551*active.handoverEnvelope551)<1e-9 then
   handoverEnvelope551=active.handoverEnvelope551;rendererIntensity=active.baseIntensity551
  end
  -- Per-family observations only while the existing private trial is on.
  -- Report deltas, not cumulative counts from preceding foreground geometry.
  local before551
  if global.selection548 then
   before551={map=diagnostics.mapRejected,alpha=diagnostics.alphaRejected,budget=diagnostics.budgetRejected,view=diagnostics.viewRejected,sky=diagnostics.skyRejected,attempted=diagnostics.attemptedSegments}
   activeDiagnostics551={envelope=handoverEnvelope551,nominalIntensity=rendererIntensity,subthreshold=0,surfaceProbes=0,surfaceInvalid=0,surfaceWater=0}
  end
  skyPose607=nil
  local oldAx,oldAy,oldAz=ax,ay,az
  local skip=false
  if placementModule and (family=='kinetic_rings' or family=='orbital_cathedral') then
   local pose=frontFor(family)
   skyPose607=pose
   if pose and pose.withheld then skip=true end
  elseif placementModule and (family=='solar_helix' or family=='prism_crown'
       or family=='aurora_bridge') then
   local pose=placementModule.place({x=ax,y=ay,z=az,map=ctx.map,
     mapId=ctx.mapId,family=family,identity=birthIdentity..'|'..family,
     songId=tostring(f.songId or f.trackId or f.serial or 'unknown'),
     spread=(f.songId~=nil or f.trackId~=nil or f.serial~=nil),
     view=ctx.view,withinMap=ctx.withinMap})
   if pose and pose.withheld then skip=true
   elseif pose then ax,az=pose.x,pose.z;skyPose607=pose end
  end
  if skyPose607 then
   local level=tostring(setting(get,'raveStructureBrightness','follow'))
   skyLevel607=level=='off' and 0 or clamp((tonumber(level) or 100)/100,0,10)
   if skyLevel607<=0 then skip=true end
   diagnostics.monumentWorldCenter={skyPose607.x,skyPose607.y,skyPose607.z}
   diagnostics.monumentBirthDistance=skyPose607.birthDistance
   diagnostics.monumentForwardX607=skyPose607.forwardX607
   diagnostics.monumentForwardZ607=skyPose607.forwardZ607
  end
  local pack=packs and packs.byId[family]
  local rejected,packError
  if pack then
   local beats=(tonumber(f.beatIndex) and tonumber(f.beatPhase)) and (f.beatIndex+f.beatPhase)
     or t*clamp(f.bpm or f.tempo or 120,20,400)/60
   local sample={time=t,beats=beats,radius=radius,quality=global.quality,stage=global.stage,
     director=global.director,motion=global.motion,cue=active.cue,bass=bass(),kick=kick(),snare=snare()}
   local primitive=pack.primitive=='ray' and ray or led
   local level=1
   if pack.primitive=='ray' then
    local laserLevel=tostring(setting(get,'raveLasers','100')):gsub('%%','')
    level=clamp((tonumber(laserLevel) or 100)/100,0,1)
   end
   local mono=setting(get,'ravePaletteMode','authored')=='mono'
   rejected,packError=packs.render(pack,sample,function(index,x,y,z,u,v,w,offset,alpha,width)
    setLane(1+floor((index-1)*4/pack.segments[global.quality]))
    primitive(ax+x,ay+y,az+z,ax+u,ay+v,az+w,active.intensity*alpha*level,
      mood()+(mono and -(activeBank and activeBank.colorOffset or 0) or offset),width)
   end)
  elseif not skip and (handoverEnvelope551>0) then render(family,rendererIntensity) end
  ax,ay,az=oldAx,oldAy,oldAz
  if before551 then
   activeDiagnostics551.mapRejected=diagnostics.mapRejected-before551.map
   activeDiagnostics551.alphaRejected=diagnostics.alphaRejected-before551.alpha
   activeDiagnostics551.budgetRejected=diagnostics.budgetRejected-before551.budget
   activeDiagnostics551.viewRejected=diagnostics.viewRejected-before551.view
   activeDiagnostics551.skyRejected=diagnostics.skyRejected-before551.sky
   activeDiagnostics551.attempted=diagnostics.attemptedSegments-before551.attempted
  end
  diagnostics.systems[#diagnostics.systems+1]={id=family,vertices=n-before,fixtureCohort526=cohort526,geometry551=activeDiagnostics551,
    cue1180=global.look1180 and Cues1180.family[family] and family~='spatial_pixel_tubes' and global.look1180[1] or nil,
    role=pack and pack.role,bus=active.bus,cueReason=active.cue and active.cue.reason,
    cueStart=active.cue and active.cue.start,cueLanding=active.cue and active.cue.landing,cueFinish=active.cue and active.cue.finish,
    sampleRejections=rejected,sampleError=packError,
    withheld=skip and 'no_separated_certified_sky_site' or nil}
 end
 ctx.setHalo(0)
 diagnostics.vertices=n-baseN;diagnostics.segments=floor((n-baseN)/6)
 return n,diagnostics
end
return P
