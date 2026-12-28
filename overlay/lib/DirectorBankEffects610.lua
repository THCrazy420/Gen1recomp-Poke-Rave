-- A scored light passage across existing world contacts, haze and cloud light.
-- The source scene is the only clock. No fixture birth, flash or palette rights.
local V=...
local Production=V.require('DirectorProduction488')
local Craft=V.require('DirectorSceneCraft489')
local M={}
local min,max,floor,abs=math.min,math.max,math.floor,math.abs
local function unit(v)
 if type(v)~='number' or v~=v or v<=0 then return 0 end
 return min(1,v)
end
local function smooth(u)
 if u<=0 then return 0 elseif u>=1 then return 1 end
 return u*u*(3-2*u)
end
-- Broad periodic light fronts. Both ends and the crest have a zero slope.
local function front(u)
 local v=2*abs(u-floor(u)-.5)
 return v*v*(3-2*v)
end
local function mirror(u)return abs(u-floor(u)-.5) end

-- Directors share a fixed world lattice. The existing site bank is a voice,
-- not a position, so continuous fronts still use real x/z receiver coordinates.
local function wings(x,z,u,bank,bed)
 return front(2*mirror(x)+.14*z-u)
end
local function lattice(x,z,u,bank,bed)
 local a,b=front(x+z-u),front(x-z+u)
 return bed and a*b or a+b-a*b
end
local function curtain(x,z,u,bank,bed)
 return smooth((front(z*.72+x*.11-u)-.18)/.74)
end
local function pressure(x,z,u,bank,bed)
 local d=mirror(x)+mirror(z)
 local r=front(d-u)
 return bed and r or r*r
end
local function ribbons(x,z,u,bank,bed)
 return .5*front(z+.68*x-u)+.5*front(x-.48*z+u)
end
local function slit(x,z,u,bank,bed)
 local strip=front(x*.84-u)
 return bed and strip*.65 or 1-(1-strip)^3
end
local function counter(x,z,u,bank,bed)
 local turn=smooth((u-.30)/.40)
 if bank==1 or bank==4 then turn=1-turn end
 return front(x+z*.41-u)*(1-turn)+front(z-x*.41+u)*turn
end

-- Sequenced layer entrances in fractions of a phrase. The first plane carries
-- the question. Another plane answers it before the next scene takes control.
local plots={
 headliner={'split marquee',wings,0,.09,.17,.25},
 laser_architect={'crossed shutters',lattice,.11,0,.18,.24},
 cinematic={'depth curtains',curtain,.28,.14,.05,0},
 bass_destroyer={'diamond pressure',pressure,0,.17,.08,.26},
 trance_dream={'interwoven veils',ribbons,.24,.13,0,.05},
 underground={'narrow aisle',slit,0,.24,.13,.30},
 chaos={'countermarch',counter,.12,0,.23,.14}
}
local vetoFields={'manualDimmerLock','manualFixtureDimmerLock','userEventOverride','authoredOwnsBrightness',
 'authoredOwnsPalette','battleShowSuppressLasers','transitionChoreography','djTransition',
 'manualBridgeDark504','manualBridgeTransition504','directorPublishedCueOwns485','directorSparseSolo617',
 'directorMelodicCue528','directorDarkPrepositionIntent717'}
local mutes={'raveMuteCore527','raveMuteWide527','raveMuteCloudFan527','raveMuteMapFan527','raveMuteReference527'}
local function valid(v)
 return type(v)=='number' and v==v and abs(v)<1e7
end
local function allowed(s,f,get)
 if type(get)~='function' or type(f)~='table' or not f.applied or f.blocked or not f.craft489 or
    f.preparation489 or f.preparing or f.creativeApplied530 or f.supportApplied537 or f.recallApplied555 or
    f.sourceClock~='original_song_seconds' or f.grid~='existing_grid' or
    s.decoderQualified577~=true or s.decoderAuthority576~='source' or
    s.directorSharedConductor~=true or s.laserDirectorAuthority~=true or
    not valid(s.time) or not valid(f.time) or abs(f.time-s.time)>.08 or Production.veto(s,get) then return end
 if s.worldTourSongSerial576~=nil and s.worldTourSongSerial576~=s.serial or
    s.worldTourTime~=nil and (not valid(s.worldTourTime) or abs(s.worldTourTime-s.time)>.08) then return end
 for i=1,#vetoFields do if s[vetoFields[i]] then return end end
 if (tonumber(s.executionSafetyPriority)or 0)>=100 or s.directorSharedStage=='finale_blackout' or
    s.lightingIntent=='blackout' or s.lightingIntent=='finale_blackout' or
    get('raveEnabled')~='on' or get('raveShowType')~='director' or
    get('raveMovementEnergy')~='authored' or get('raveLaserRole')~='authored' or
    get('raveFlashSafety')~='standard' or
    (tonumber(get('raveLasers')) or 0)<=0 or (tonumber(get('raveLaserChoreography')) or 0)<=0 then return end
 for i=1,#mutes do if get(mutes[i])=='on' then return end end
 local book=f.eventScore499
 if type(book)~='table' or (book.source~='recording_spectral_events_499' and
    (book.source~='measured_import_events_612' or not V.require('DirectorImportPerformance612').matches(book.import612,s.track))) or type(s.track)~='table' or not s.track.file or
    book.path~=s.track.file or type(book.sha)~='string' or not plots[book.director] or
    book.allowFlash~=false or book.allowHit~=false or f.planId~=book.sha..':'..book.director then return end
 local scene=f.scene
 if type(scene)~='table' or scene.payoff or scene.finalPayoff or
    not valid(scene.start) or not valid(scene.finish) or scene.finish-scene.start<3.5 or
    f.time<scene.start or f.time>=scene.finish or unit(scene.confidence)<.55 or
    (scene.action~='open' and scene.action~='develop' and scene.action~='reprise') then return end
 return plots[book.director],scene
end
local function timing(u,delay)
 local t=(u-delay)/(1-delay)
 return smooth(t/.21),smooth(t)
end
function M.prepare(s,get)
 s.bankScore12=nil
 s.bankFloor12,s.bankEnvironment12,s.bankFog12,s.bankCloud12=0,0,0,0
 local f=s.directorProduction488
 local plot,scene=allowed(s,f,get)
 if not plot then return end
 local u=(f.time-scene.start)/(scene.finish-scene.start)
 local envelope=smooth((1-u)/.21)
 local weight=min(unit(f.story),unit((tonumber(get('raveMusicalStorytelling'))or 0)/100))*envelope
 if weight<=0 then return end
 -- Direction and alignment are committed for the entire phrase. A returning
 -- theme answers in reverse. Live balance only shapes depth, never phase.
 local reverse=(scene.recursFrom~=nil)~=(scene.reverse==true)
 local confidence=unit(s.liveConfidence12)
 local bottom=unit(s.liveBass12)
 local drums=unit(s.liveDrums12)
 local air=unit(s.liveAir12)
 local lead=unit(s.liveLead12)
 local pulse=s.livePulse12 or confidence*(.56*bottom+.44*drums)
 local float=s.liveFloat12 or confidence*(.65*lead+.35*air)
 local energy=unit(scene.energy)
 weight=weight*(.68+.32*energy)
 -- Even a complete reversal of spectral balance on the next sample can
 -- contribute at most .025 of the incoming gain at a fixed phrase position.
 local floorMode=get('raveFloorLights')
 if (floorMode=='full' or floorMode=='max') and Craft.admitted(s,'floor',get) then
  local attack,phase=timing(u,plot[3])
  s.bankFloor12,s.bankFloorPhase12=weight*attack*(.14+.025*pulse),phase
 end
 if get('raveEnvironmentLight') and Craft.admitted(s,'environment',get) then
  local attack,phase=timing(u,plot[4])
  s.bankEnvironment12,s.bankEnvironmentPhase12=weight*attack*(.121+.019*float+.006*pulse),phase
 end
 if get('raveFog') and Craft.creativeDomain530(s,'fog',get) then
  local attack,phase=timing(u,plot[5])
  s.bankFog12,s.bankFogPhase12=weight*attack*(.092+.018*pulse),phase
 end
 if Craft.creativeDomain530(s,'cloud',get) then
  local attack,phase=timing(u,plot[6])
  -- A single, gradual illumination answer shared by both cloud layers.
  s.bankCloud12=weight*attack*(.091+.014*float)*(1-front(phase*.82))
 end
 if s.bankFloor12+s.bankEnvironment12+s.bankFog12+s.bankCloud12<=0 then return end
 s.bankScore12=plot
 s.bankAxis12=reverse and -1 or 1
 s.bankTime12,s.bankPath12=f.time,s.track.file
 s.bankOrigin12=((tonumber(scene.lead) or 1)-1)*.25
 return plot.name
end

-- Preserve the combined bank and craft floor. The value can only be carved
-- out of the active wash. A real shutter, no light or a closed bus stays closed.
local owners={authored=true,safety=true,manual=true,user=true}
function M.sample(s,kind,x,z,bank,gain)
 local p=s.bankScore12
 if not p or gain<=.52 or not valid(s.time) or abs(s.time-s.bankTime12)>.08 or
    not s.track or s.track.file~=s.bankPath12 or s.directorSparseSolo617 or
    s.decoderQualified577~=true or s.decoderAuthority576~='source' or s.manualDimmerLock or
    s.manualFixtureDimmerLock or s.fakeDrop or s.playerMusicSilence or s.manualLaserOff then return gain end
 local depth,u
 if kind=='floor' then
  if s.manualFloorLock or s.authoredOwnsFloor or owners[s.executionOwnerFloor] then return gain end
  depth,u=s.bankFloor12,s.bankFloorPhase12
 elseif kind=='environment' then
  if s.manualEnvironmentLock or s.authoredOwnsEnvironment or owners[s.executionOwnerEnvironment] then return gain end
  depth,u=s.bankEnvironment12,s.bankEnvironmentPhase12
 elseif kind=='fog' then
  if s.manualFogLock or s.authoredOwnsFog or owners[s.executionOwnerFog] then return gain end
  depth,u=s.bankFog12,s.bankFogPhase12
 elseif kind=='cloud' then
  if s.manualCloudLock or s.authoredOwnsCloud or owners[s.executionOwnerCloud] then return gain end
  return max(.52,gain*(1-s.bankCloud12))
 else return gain end
 if depth<=0 or not valid(x) or not valid(z) then return gain end
 local space=s.bankOrigin12
 local shade=p[2](x*s.bankAxis12/272+space,z/272+space*.5,u,bank,kind~='floor')
 return max(.52,gain*(1-depth*shade))
end
for _,p in pairs(plots) do p.name=p[1];p.sample=M.sample end
return M
