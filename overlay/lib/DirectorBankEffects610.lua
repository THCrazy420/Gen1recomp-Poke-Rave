-- A scored light passage across existing world contacts, haze and cloud light.
-- The source scene is the only clock. No fixture birth, flash or palette rights.
local V=...
local Production=V.require('DirectorProduction488')
local Craft=V.require('DirectorSceneCraft489')
local Story=V.require('DirectorLaserStory556')
local Fields=V.require('DirectorLightFields1180')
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
-- Pass1168. A Director keeps one world composition for a whole source scene.
-- The seven new columns stage opening, weight, flow, space, dialogue, return
-- and answer. Only the field equation runs per receiver. Each field is a
-- bounded attenuation stencil. A dark region reveals the existing light as
-- the stencil passes. Both cloud layers retain their independent controls.
local function arc(x,z)
 local a,b=mirror(x),mirror(z)
 return a*a+b*b
end
local function union(a,b)return a+b-a*b end
local function handoff(u,a,b)
 local t=smooth((u-.24)/.52)
 return a+(b-a)*t
end

-- Per-scene timing in fractions of the occupied span. Slow cloud shading
-- never receives per-voice phases or raw transient amplitude.
local function sky(u,mode)
 if mode==2 then return smooth(u/.44)*smooth((1-u)/.64) end
 if mode==3 then return 1-front(.68*u) end
 if mode==4 then return 4*u*(1-u) end
 if mode==5 then return smooth(u/.72) end
 if mode==6 then return .36*(1-front(u))+.64*smooth((u-.20)/.53) end
 if mode==7 then return 1-front(u*(.72+.28*u)) end
 if mode==8 then return smooth(u/.33)*smooth((1-u)/.42) end
 return 1-front(.82*u)
end

-- name, continuous field (x,z,source phase,site bank,background), then
-- floor, surface, haze and sky delays. No per-song table of canned shows.
local repertoire={
 headliner={
  plots.headliner,
  {'arch reveal',function(x,z,u)
    local w=mirror(x)
    return front(z+2.6*w*w-u)
   end,0,.06,.13,.19},
  {'stadium bowl',function(x,z,u)
    local a=front(1.5*arc(x,z)-u)
    return a*(.50+.50*front(x+z))
   end,.04,0,.16,.24},
  {'banner lift',function(x,z,u)
    return front(z-u+.28*front(x-.35*u))
   end,.12,.06,0,.14},
  {'runway lights',function(x,z,u)
    return front(z-.68*u)*front(1.8*mirror(x)-.43)
   end,.08,0,.23,.16},
  {'balcony relay',function(x,z,u)
    return handoff(u,front(x-u)*front(z),front(x+u)*(1-front(z)))
   end,0,.15,.24,.07},
  {'grand arcade',function(x,z,u)
    local h=front(x)
    return union(h*front(z-.77*u),(.9-.6*h)*front(z+.77*u))
   end,.18,.10,.05,0},
  {'crown steps',function(x,z,u)
    local d=max(mirror(x),mirror(z))
    return front(1.8*d-.82*u-.16*front(x+z))
   end,.04,0,.20,.11}
 },
 laser_architect={
  plots.laser_architect,
  {'box iris',function(x,z,u)
    return front(2*max(mirror(x),mirror(z))-u)
   end,.11,0,.17,.23},
  {'lock pins',function(x,z,u)
    return front(x+u)*front(z+.21*u)
   end,0,.12,.21,.26},
  {'rail braid',function(x,z,u)
    return .5*front(x+z-u+.27*front(x-z))+.5*front(x+z+u-.27*front(x-z))
   end,.08,.16,0,.22},
  {'negative grid',function(x,z,u)
    return (1-front(x-.42*u))*(1-front(z+.37*u))
   end,.26,.13,.06,0},
  {'axis exchange',function(x,z,u)
    return handoff(u,front(1.6*x-u),front(1.6*z+u))
   end,.14,0,.21,.08},
  {'vault seams',function(x,z,u)
    return front(2*min(mirror(x+z),mirror(z-x))+.81*u)
   end,.09,.03,.13,0},
  {'corner folds',function(x,z,u)
    local a,b=mirror(x-.32*u),mirror(z+.35*u)
    return front(abs(a-b)*1.82-.36*u)
   end,0,.16,.08,.22}
 },
 cinematic={
  plots.cinematic,
  {'rising sun',function(x,z,u)
    return smooth((u-.6*arc(x,z)-.1)*1.85)*front(.64*z+.12)
   end,.26,.15,.07,0},
  {'far thunder',function(x,z,u)
    local a=front(.55*z-u)
    return a*a*(.66+.34*front(.8*x+.28*z))
   end,.19,.13,0,.06},
  {'river light',function(x,z,u)
    return front(.76*x-.61*u+.31*front(.85*z-.22*u))
   end,.13,.06,0,.17},
  {'moonlit path',function(x,z,u)
    return front(.54*z-.27*u)*(1-front(x+.18*z))
   end,.25,.11,.17,0},
  {'depth dissolve',function(x,z,u)
    local a=front(.75*z)
    return handoff(u,a*front(.66*x-u),1-a)
   end,.15,0,.07,.24},
  {'afterimage',function(x,z,u)
    local a=front(z-.16*x-.74*u)
    return .74*a+.26*front(z+.16*x-.74*u+.26)
   end,.24,.17,.06,0},
  {'horizon split',function(x,z,u)
    return front(1.65*mirror(z)+.14*front(x)-u)
   end,.20,.10,0,.12}
 },
 bass_destroyer={
  plots.bass_destroyer,
  {'impact ring',function(x,z,u)
    local a=front(1.88*arc(x,z)-u)
    return a*a
   end,0,.16,.05,.20},
  {'twin pistons',function(x,z,u)
    local a=front(1.4*x)
    return a*front(z-u)+(1-a)*front(z+u)
   end,0,.09,.16,.24},
  {'low tide',function(x,z,u)
    return front(1.73*mirror(z-.27*u)+.35*x+.57*u)
   end,.06,.19,0,.21},
  {'hollow centre',function(x,z,u)
    return smooth(3.4*arc(x,z))*front(.52*x-.76*z-.5*u)
   end,.10,0,.15,.22},
  {'kick answer',function(x,z,u,b)
    local delay=(b==2 or b==3) and .23 or 0
    local a=front(z+x*.35-u+delay)
    return a*a*(.46+.54*front(x-z+delay))
   end,0,.18,.07,.25},
  {'chevron wall',function(x,z,u)
    return front(mirror(x+z)+mirror(x-z)-u)
   end,.05,.11,0,.18},
  {'back pressure',function(x,z,u)
    local a=front(x-z-.72*u)
    return a*(1-front(z+.54*u))
   end,0,.08,.16,.14}
 },
 trance_dream={
  plots.trance_dream,
  {'halo drift',function(x,z,u)
    return front(1.5*arc(x-.23*u,z+.12*u)-.55*u)
   end,.24,.12,.04,0},
  {'tidal braid',function(x,z,u)
    return front(.53*z+1.1*mirror(x-u)+.24*u)
   end,.08,.20,0,.14},
  {'silk stream',function(x,z,u)
    return front(.62*z+.4*front(.7*x-.45*u)-.45*u)
   end,.22,.13,0,.06},
  {'mist islands',function(x,z,u)
    return front(.64*x-.24*u)*front(.74*z-.28*u)
   end,.25,.16,.09,0},
  {'echoing arcs',function(x,z,u)
    return handoff(u,front(1.7*arc(x,z)-.62*u),front(1.7*arc(x+.5,z+.5)-.62*u))
   end,.20,.08,.12,0},
  {'twin aurora',function(x,z,u)
    return union(front(z+.21*front(x)-.71*u),front(z-.25*front(x)+.71*u))
   end,.19,.10,0,.04},
  {'woven pools',function(x,z,u)
    return .5*front(.83*(x+z)-u)*front(z)+.5*front(.83*(x-z)+u)*front(x)
   end,.21,.06,.13,0}
 },
 underground={
  plots.underground,
  {'door recess',function(x,z,u)
    return front(.78*x-.43*u)*smooth(2.6*mirror(z))
   end,0,.14,.24,.18},
  {'track joints',function(x,z,u)
    local rail=front(x+z-u)
    return rail*rail*front(x-z)
   end,0,.19,.07,.28},
  {'slow channel',function(x,z,u)
    local a=front(z+.29*x-.57*u)
    return a*a*front(x+.20*u)
   end,.05,.16,0,.24},
  {'unlit line',function(x,z,u)
    return (1-front(.72*x+.65*z))*(.38+.62*front(.52*z-.31*u))
   end,.12,.04,.18,0},
  {'side rooms',function(x,z,u)
    local a=front(.75*x)
    return a*front(z-u)+(1-a)*front(z-u+.39)
   end,.13,0,.08,.25},
  {'edge return',function(x,z,u)
    local a=front(1.6*mirror(x)+.34*z+.66*u)
    return a*a*(1-front(z))
   end,0,.11,.17,.24},
  {'blind corner',function(x,z,u)
    return min(front(x-.46*u),front(z+x*.30+.38*u))
   end,.08,.17,0,.22}
 },
 chaos={
  plots.chaos,
  {'broken fan',function(x,z,u)
    return front(.45*z+1.5*mirror(x-z*.37)-.81*u+.16*front(z))
   end,.13,0,.18,.06},
  {'tilted blocks',function(x,z,u)
    return front(1.8*max(mirror(x+z*.28),mirror(z-x*.31))-u)
   end,0,.19,.07,.13},
  {'liquid prism',function(x,z,u)
    local a=front(z+.25*x-u)
    return front(x-.31*z+.41*a+.34*u)
   end,.20,.11,0,.05},
  {'missing cells',function(x,z,u)
    return (1-front(x+z+.27*u)*front(z-x-.32*u))*front(x+.13*u)
   end,.20,.07,.12,0},
  {'odd partners',function(x,z,u,b)
    local right=(b==2 or b==4)
    return handoff(u,front(z-.62*u+(right and .35 or 0)),front(x+.65*u+(right and 0 or .35)))
   end,.12,0,.22,.10},
  {'folded stars',function(x,z,u)
    return front(.89*max(mirror(x),mirror(z))+1.16*min(mirror(x+z),mirror(x-z))-.88*u)
   end,.09,.15,.05,0},
  {'cross current',function(x,z,u)
    local a,b=front(x+.46*z-u),front(z-.51*x+u)
    return a*(1-b)+(1-a)*b
   end,0,.11,.18,.08}
 }
}

-- Reuse only committed observations. A reprise keeps the same origin and
-- mirrored bank axis while changing its scale of response. A seek, fluctuating
-- spectrum, different FPS or temporarily muted bank cannot change the choice.
local function choose(plot,scene,book)
 local c,i=scene.craft,scene.index
 if not c or not i then return plot end
 local score=repertoire[book.director]
 local phrase=book.import612 and book.import612.phrases[i]
 local energy,contrast=unit(scene.energy),unit(c.contrast)
 local contrastChange=c.dialogue or contrast>.145 or (phrase and phrase.pressure>.59)
 local pressure=phrase and phrase.drive>phrase.air or not phrase and
    (c.lead=='floor' or scene.gesture=='pressure' or energy>.78)
 local space=energy<.47 or scene.gesture=='still'
 local part=(i-1)%4
 if scene.action=='open' then return score[2] end
 if scene.action=='reprise' then
  -- Extended repeats alternate statement, variation, recall and answer
  -- on the existing scene grid. Short and long callbacks swap their order.
  if part==3 then return score[8] end
  if part==1 then return score[space and 5 or contrastChange and 6 or pressure and 3 or 4] end
  local far=scene.recursFrom and i-scene.recursFrom>=8
  return score[(part==0)==far and 7 or 1]
 end
 -- A long pocket of stillness once repeated one stencil indefinitely.
 -- Keep the first two scenes sparse, let a softer wave answer in the
 -- third, then return to the identifying figure on the fourth.
 if space then return score[part==2 and 4 or part==3 and 1 or 5] end
 if contrastChange then return score[6] end
 if (phrase and phrase.reply<0) or (not phrase and unit(scene.novelty)>.27) then return score[8] end
 if part==3 and c.lead~='environment' then return plot end
 if pressure and (part~=2 or energy>.78) then return score[3] end
 return score[4]
end
local vetoFields={'manualDimmerLock','manualFixtureDimmerLock','userEventOverride','authoredOwnsBrightness',
 'authoredOwnsPalette','battleShowSuppressLasers','transitionChoreography','djTransition',
 'manualBridgeDark504','manualBridgeTransition504','directorPublishedCueOwns485','directorSparseSolo617',
 'directorMelodicCue528','directorDarkPrepositionIntent717'}
local mutes={'raveMuteCore527','raveMuteWide527','raveMuteCloudFan527','raveMuteMapFan527','raveMuteReference527'}
local function valid(v)
 return type(v)=='number' and v==v and abs(v)<1e7
end
local owners={authored=true,safety=true,manual=true,user=true}
-- Laser permission is never fabricated. A genuine laser-off setting leaves
-- the shared production frame unapplied and the laser gate at zero. Read the
-- existing scene only to shade independently enabled lights. Respect the
-- non-laser vetoes even when the production reason only describes the gate.
local function lightOnly(s,f,get)
 if type(f)~='table' or f.applied or
    f.blocked~='protected_owner_or_dark_state' and f.blocked~='manual_settings' or
    f.sourceClock~='original_song_seconds' or s.decoderQualified577~=true or
    s.decoderAuthority576~='source' or not valid(s.time) or not valid(f.time) or
    abs(s.time-f.time)>.08 or not s.track or type(s.track.file)~='string' or
    s.directorSharedConductor~=true or s.raveEnabled==false or
    s.livingAuthoredProfile or s.livingAuthoredPriority or s.livingHardOff or
    s.authoredOwnsBlackout or s.authoredOwnsMovement or s.authoredOwnsIntensity or
    s.manualMovementLock or s.manualFixtureMovementLock or s.lightingManualMovementLock or
    owners[s.executionOwnerIntensity] or owners[s.executionOwnerMovement] or
    owners[s.executionOwnerPalette] or s.fakeDrop or s.playerMusicSilence or
    s.raveBlackout==true or s.raveBlackout=='on' or (tonumber(s.raveBlackout) or 0)>=.20 or
    (tonumber(s.blackout) or 0)>=.20 or (tonumber(s.lightingPreDropBlackout) or 0)>=.20 or
    s.executionPrepositionState=='dark_move' or (tonumber(s.authoredCuePulse) or 0)>.001 or
    (tonumber(s.executionSafetyPriority) or 0)>=100 or
    s.directorSharedStage=='blackout' or s.directorSharedStage=='finale_blackout' or
    s.directorSharedStage=='fake_drop' or s.lightingIntent=='blackout' or s.lightingIntent=='finale_blackout' or
    s.worldTourSongSerial576~=nil and s.worldTourSongSerial576~=s.serial or
    s.worldTourTime~=nil and (not valid(s.worldTourTime) or abs(s.worldTourTime-s.time)>.08) or
    get('raveEnabled')~='on' or get('raveShowType')~='director' or
    get('raveMovementEnergy')~='authored' or (tonumber(get('raveMusicalStorytelling')) or 0)<=0 or
    (tonumber(get('raveLaserChoreography')) or 0)<=0 then return end
 for i=1,#vetoFields do if s[vetoFields[i]] then return end end
 local scene=f.scene
 local e=f.eventScore499
 if type(scene)~='table' or not valid(scene.start) or not valid(scene.finish) or
    not valid(scene.index) or scene.finish-scene.start<3.5 or
    f.time<scene.start or f.time>=scene.finish or unit(scene.confidence)<.5 or
    type(e)~='table' or not plots[e.director] or e.allowHit~=false or e.allowFlash~=false or
    type(e.sha)~='string' or f.planId~=e.sha..':'..e.director then return end
 local book=Story.lightBook1180(f,s)
 if book then return plots[book.director],scene,book end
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
-- Cue onset and end are never quantized. The attack of a hard release is
-- protected by existing source and fixture ownership. This can only dim.
local function position(u,delay,arrival)
 if not arrival then return timing(u,delay) end
 local a=smooth((u-delay*.5)/.23)
 if u<=.5 then return a,u end
 return a,.5+.5*smooth((u*2-1-delay*.43)/(1-delay*.43))
end
function M.prepare(s,get)
 s.bankScore12=nil
 s.lightPlan1181,s.lightReason1181,s.lightLens1181=nil,nil,nil
 s.bankFloor12,s.bankEnvironment12,s.bankFog12,s.bankCloud12=0,0,0,0
 s.bankGobo1180=0
 s.bankIntent1180,s.bankArrival1180,s.bankOnly1180=nil,nil,nil
 s.bankStart1180,s.bankFinish1180=nil,nil
 if type(get)~='function' then return end
 local f=s.directorProduction488
 local lasers=get('raveLasers')
 local only=lasers=='off' or lasers=='0' or lasers==0 or lasers==false
 local plot,scene,book
 if only then plot,scene,book=lightOnly(s,f,get)
 else
  plot,scene=allowed(s,f,get)
  if plot then book=Story.lightBook1180(f,s) end
 end
 if not plot then return end
 plot=choose(plot,scene,f.eventScore499)
 local intent,style,cue,dx,dz,plan,reason,lens
 local focal=get('raveFocalSpectacles')~='off'
 if book then
  plot,intent,style,cue,dx,dz,plan,reason,lens=Fields.select(book,scene,f.time,plot,focal,only)
 end
 local t=f.time
 local start,finish=scene.start,scene.finish
 if cue then start,finish=cue.start,cue.finish end
 local u=(t-start)/(finish-start)
 local arrival=(intent=='gentle' or intent=='release') and cue.arrival or nil
 if arrival then
  if arrival<=start or arrival>=finish then return end
  if t<=arrival then u=.5*smooth((t-start)/(arrival-start))
  else u=.5+.5*(t-arrival)/(finish-arrival) end
 end
 local story=unit((tonumber(get('raveMusicalStorytelling')) or 0)/100)
 local envelope=smooth((1-u)/.21)
 if book and not cue then envelope=envelope*Fields.shoulder(book,t,focal) end
 local weight=(only and story or min(unit(f.story),story))*envelope
 if weight<=0 then return end
 s.bankIntent1180,s.bankArrival1180,s.bankOnly1180=intent,arrival,only
 if intent then s.bankStart1180,s.bankFinish1180=start,finish end
 -- Arrivals can cross the production scene seam. Keep their physical axis,
 -- phase and energy constant across it. The light cue never owns an impact.
 local reverse=(scene.recursFrom~=nil)~=(scene.reverse==true)
 if cue then reverse=style[1]%2==0 end
 local confidence=unit(s.liveConfidence12)
 local bottom=unit(s.liveBass12)
 local drums=unit(s.liveDrums12)
 local air=unit(s.liveAir12)
 local lead=unit(s.liveLead12)
 local pulse=unit(s.livePulse12 or confidence*(.56*bottom+.44*drums))
 local float=unit(s.liveFloat12 or confidence*(.65*lead+.35*air))
 local energy=unit(cue and (cue.strength or cue.score or .6) or scene.energy)
 weight=weight*(.68+.32*energy)
 -- Light-only motion at reduced safety uses lower contrast. No flash is
 -- requested in any profile. Avoid live spectral jumps in a protected mode.
 if only and get('raveFlashSafety')~='standard' then
  weight=weight*.65;pulse,float=0,0
 end
 local floorMode=get('raveFloorLights')
 if (floorMode=='full' or floorMode=='max') and Craft.admitted(s,'floor',get) then
  local attack,phase=position(u,style and style[2] or plot[3],arrival)
  s.bankFloor12,s.bankFloorPhase12=weight*attack*(.14+.025*pulse),phase
 end
 if get('raveEnvironmentLight') and Craft.admitted(s,'environment',get) then
  local attack,phase=position(u,style and style[3] or plot[4],arrival)
  s.bankEnvironment12,s.bankEnvironmentPhase12=weight*attack*(.121+.019*float+.006*pulse),phase
  if style and get('raveGoboAnimation')=='director' and Craft.admitted(s,'gobo',get) then
   local a,p=position(u,style[6],arrival)
   s.bankGobo1180,s.bankGoboPhase1180=weight*a*(.127+.017*float),p
  end
 end
 if not s.authoredOwnsAtmosphere and get('raveFog') and Craft.creativeDomain530(s,'fog',get) then
  local attack,phase=position(u,style and style[4] or plot[5],arrival)
  s.bankFog12,s.bankFogPhase12=weight*attack*(.092+.018*pulse),phase
 end
 if not s.authoredOwnsAtmosphere and Craft.creativeDomain530(s,'cloud',get) then
  local attack,phase=position(u,style and style[5] or plot[6],arrival)
  local shade=arrival and smooth(2*phase)*(1-smooth((phase-.5)/.38)) or sky(phase,plot.column)
  s.bankCloud12=weight*attack*(.091+.014*float)*shade
 end
 if s.bankFloor12+s.bankEnvironment12+s.bankFog12+s.bankCloud12+s.bankGobo1180<=0 then return end
 s.bankScore12=plot
 if plan then s.lightPlan1181,s.lightReason1181,s.lightLens1181=plan,reason,lens or plan.lens end
 s.bankAxis12=reverse and -1 or 1
 s.bankTime12,s.bankPath12=t,s.track.file
 local origin=cue and (tonumber(cue.lead) or 0) or ((tonumber(scene.lead) or 1)-1)
 s.bankOrigin12=origin*.25
 s.bankOffsetX1180,s.bankOffsetZ1180=dx or 0,dz or 0
 return plot.name
end

-- Preserve the combined bank and craft floor. The value can only be carved
-- out of the active wash. A real shutter, no light or a closed bus stays closed.

function M.sample(s,kind,x,z,bank,gain)
 local p=s.bankScore12
 if not p or gain<=.52 or not valid(s.time) or abs(s.time-s.bankTime12)>.08 or
    not s.track or s.track.file~=s.bankPath12 or s.directorSparseSolo617 or
    s.decoderQualified577~=true or s.decoderAuthority576~='source' or s.manualDimmerLock or
    s.manualFixtureDimmerLock or s.fakeDrop or s.playerMusicSilence or
    s.manualLaserOff and not s.bankOnly1180 then return gain end
 local depth,u
 if kind=='floor' then
  if s.manualFloorLock or s.authoredOwnsFloor or owners[s.executionOwnerFloor] then return gain end
  depth,u=s.bankFloor12,s.bankFloorPhase12
 elseif kind=='environment' then
  if s.manualEnvironmentLock or s.authoredOwnsEnvironment or owners[s.executionOwnerEnvironment] then return gain end
  depth,u=s.bankEnvironment12,s.bankEnvironmentPhase12
 elseif kind=='gobo' then
  if s.manualGoboLock or s.authoredOwnsGobo or s.authoredOwnsProjection or owners[s.executionOwnerGobo] or
     s.manualEnvironmentLock or s.authoredOwnsEnvironment or owners[s.executionOwnerEnvironment] then return gain end
  depth,u=s.bankGobo1180,s.bankGoboPhase1180
 elseif kind=='fog' then
  if s.manualFogLock or s.authoredOwnsFog or owners[s.executionOwnerFog] then return gain end
  depth,u=s.bankFog12,s.bankFogPhase12
 elseif kind=='cloud' then
  if s.manualCloudLock or s.authoredOwnsCloud or owners[s.executionOwnerCloud] then return gain end
  return max(.52,gain*(1-s.bankCloud12))
 else return gain end
 if depth<=0 or not valid(x) or not valid(z) then return gain end
 local space=s.bankOrigin12
 local a=x*s.bankAxis12/272+space-s.bankOffsetX1180
 local b=z/272+space*.5-s.bankOffsetZ1180
 local shade=p[2](a,b,u,bank,kind~='floor')
 if kind=='gobo' then
  -- Answer the base motion in projection space with softer counterpoint.
  shade=shade*.72+Fields.projection(p.column,a,b,u,bank)*.28
 end
 return max(.52,gain*(1-depth*shade))
end
for _,row in pairs(repertoire) do
 for col,p in ipairs(row) do p.name=p[1];p.sample=M.sample;p.column=col end
end
Fields.bind(M.sample)
return M
