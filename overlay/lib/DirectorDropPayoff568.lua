-- Source-owned drop sentence observer. Read-only over actual clipped, lit
-- ordinary beams. The shared 674 flash budget remains the only blinder owner.
local V=...
local Venue=type(V)=='table' and V.require and V.require('DirectorVenue1177')
local M={VERSION='572-live-frame-drop-payoff',WINDOW=.33}
local abs,min,max,sqrt=math.abs,math.min,math.max,math.sqrt
local function finite(x)return type(x)=='number' and x==x and abs(x)<1e8 end
local function n(x,d)return finite(x) and x or d end
local function source(f,w,t,serial)
 return type(f)=='table' and f.decoderQualified577==true and f.decoderAuthority576=='source' and f.directorSharedConductor==true and f.laserDirectorAuthority==true and type(f.track)=='table' and type(w)=='table' and w.source~=nil and w.serial==serial and w.recording==(f.track.show or f.track.file or f.track.id) and finite(w.epoch) and finite(w.wall) and finite(w.t) and abs(w.t-t)<=.08 and abs(n(f.time,-100)-t)<=.08
end
local function eligible(q)
 return q and q.cue and q.cue.phase=='drop' and q.cue.kind=='lift' and q.book and q.focuses and #q.focuses>=1 and #q.focuses<=3 and finite(q.t) and (q.phase=='pre_drop' or q.phase=='drop_release')
end
local protected={'manualLaserOff','livingHardOff','fakeDrop','playerMusicSilence','raveBlackout','livingAuthoredPriority','livingAuthoredProfile','authoredOwnsBrightness','authoredOwnsLaserBrightness','authoredOwnsIntensity','authoredOwnsBlackout','manualDimmerLock','manualFixtureDimmerLock','manualLaserPatternLock','manualMovementLock','manualFixtureMovementLock','lightingManualMovementLock','directorPublishedCueOwns485','userEventOverride','djTransition','transitionChoreography','battleShowSuppressLasers'}
local function permit(f)
 for _,key in ipairs(protected) do
  if f[key]==true then return false end
 end
 if f.raveEnabled==false then return false end
 local own=f.executionOwnerIntensity;local movement=f.executionOwnerMovement
 return own~='manual' and own~='user' and own~='authored' and own~='safety' and movement~='manual' and movement~='user' and movement~='authored' and movement~='safety' and n(f.laserBusGate,0)>.001 and n(f.blackout,0)<.68 and n(f.lightingPreDropBlackout,0)<.82 and n(f.executionSafetyPriority,0)<100 and n(f.authoredCuePulse,0)<=.001 and f.executionPrepositionState~='dark_move'
end
-- Pass1170. Rebalance only the attenuated part of a steady, already
-- moving world line. The source phrase sets the breathing room once.
-- These are relative dimmer corrections, never an attack, shutter or cue.
local function ramp618(v)
 v=max(0,min(1,v));return v*v*(3-2*v)
end
local protect618={blackout=true,finale_blackout=true,fake_drop=true,transition=true,
 breakdown=true,ambient_breakdown=true,outro=true,intro=true}
local voice618={
 ['Recall']=.86,['Pass the line']=.72,['Answer']=.68,['Complete the arc']=.67,
 ['Reveal depth']=.88,['Float the line']=.84,['Protect the lead']=.64,
 ['Frame the turn']=.54,['Carry the line']=.48,['Separate planes']=.64
}
function M.sight618(q,f,t,safety,blocked,laser)
 if blocked or safety~='standard' or not q or not q.book or not q.key or not q.score or
    q.t~=t or not finite(t) or q.amount~=1 or q.cue or q.followCue or q.withdrawal or
    not f or not f.track or f.track.file~=q.book.path or not finite(f.time) or abs(f.time-t)>.08 or
    f.decoderQualified577~=true or f.decoderAuthority576~='source' or f.directorSharedConductor~=true or
    f.laserDirectorAuthority~=true or not permit(f) or not finite(laser) or laser<=0 then return end
 if f.track.custom and (not q.book.import612 or not q.book.sha or q.book.sha~=(f.track.contentHash or f.track._streamIdentity)) then return end
 if protect618[f.directorSharedStage] or protect618[f.lightingIntent] or f.manualFixtureLock or
    f.authoredOwnsFixture or f.authoredOwnsMovement or f.directorSparseSolo617 or
    f.manualBridgeDark504 or f.manualBridgeTransition504 or f.directorEventImpact804 or
    n(f.transitionMix,0)>0 or n(f.blackout,0)>0 or n(f.lightingPreDropBlackout,0)>0 or
    n(f.sourceImpactEnvelope486,0)>.001 or n(f.lightingDropRelease,0)>.001 or
    n(f.directorFinalPermissionVeto827,0)>0 or n(f.laserFade486,1)<=0 then return end
 local amount
 local c=q.gentle607
 if c then
  if not c.gentle607 or not q.contour611 or not q.focuses or #q.focuses<1 or #q.focuses>3 or
     not finite(c.start) or not finite(c.arrival) or not finite(c.finish) or
     not (c.start<c.arrival and c.arrival<c.finish and t>c.start and t<c.finish) then return end
  -- Let the convergence remain gentle. Open gradually across the change
  -- of direction and finish before the next phrase. No hit at the apex.
  amount=(.42+.40*ramp618((t-c.arrival+.85)/1.65))*ramp618((t-c.start)/1.35)*ramp618((c.finish-t)/1.10)
 else
  if not q.stroke610 or not q.intent617 or not q.gesture616 or not q.window618 or
     n(q.score.confidence,0)<.55 then return end
  amount=voice618[q.intent617]
  if not amount and q.lead606 then amount=.48 end
  if not amount then return end
  amount=amount*q.window618
 end
 amount=amount*ramp618((f.laserBusGate-.30)/.22)
 if amount<=0 then return end
 q.scale618=min(1,laser,max(0,n(f.masterShowLevel,1)))
 return amount
end

-- Pass1161. A down-fade for the already moving beam group. A generic
-- arrangement change may precede the end of an authenticated release.
-- Keep only the last authorized steady intensity. The producer frame,
-- flash proof and the cue itself are read-only. One live transport.
local carry609={}
local function forget609(raw,reason)
 carry609.key=nil;carry609.points=nil;carry609.source=nil
 return raw,reason
end
function M.release609(q,f,w,serial,raw,blocked,master)
 if blocked or type(f)~='table' or type(q)~='table' or type(q.cue)~='table' or
    type(q.book)~='table' or type(q.focuses)~='table' or not eligible(q) or q.amount~=1 or q.withdrawal or q.gentle607 or q.followCue or
    not finite(raw) or raw<=0 or f.directorDropLease568~=true or f.directorControlsResponse~=true then
  return forget609(raw,'no_lease')
 end
 local c,t=q.cue,q.t
 if not finite(c.start) or not finite(c.arrival) or not finite(c.finish) or not finite(c.bar) or
    c.bar<=0 or c.start>c.arrival or c.finish<=c.arrival or not source(f,w,t,serial) or not q.key or f.track.file~=q.book.path or f.track.custom or
    f.track.myBeat or t<c.start or t>=c.finish or not finite(master) or master<=0 then
  return forget609(raw,'source')
 end
 if not permit(f) or f.manualFixtureLock or f.authoredOwnsFixture or f.directorSparseSolo617 or f.authoredOwnsMovement or f.manualBridgeDark504 or
    f.manualBridgeTransition504 or f.directorEventImpact804 or n(f.transitionMix,0)>0 or
    n(f.blackout,0)>0 or n(f.lightingPreDropBlackout,0)>0 or n(f.laserBusGate,0)<.34 or
    f.lightingIntent=='blackout' or f.lightingIntent=='finale_blackout' or f.lightingIntent=='fake_drop' or
    f.directorSharedStage=='blackout' or f.directorSharedStage=='fake_drop' or
    f.directorSharedStage=='finale_blackout' then
  return forget609(raw,'protected')
 end
 local old=carry609
 -- Record an outgoing level, never a table of fixtures. Reject transport
 -- discontinuities even when a seek has landed on the same musical cue.
 if f.phase=='drop1' and (q.phase=='pre_drop' or q.phase=='drop_release') then
  old.key=q.key;old.points=q.focuses;old.source=w.source;old.serial=serial
  old.epoch=w.epoch;old.master=master;old.time=t;old.wall=w.wall;old.leaving=false
  old.energy=min(raw,.68*min(1,master/100))
  return raw,'tracked'
 end
 if f.phase~='breakdown' or q.phase~='drop_release' or t<c.arrival or old.key~=q.key or
    old.points~=q.focuses or old.serial~=serial or old.epoch~=w.epoch or old.source~=w.source or
    old.master~=master or t<old.time or t-old.time>1.35 or w.wall<old.wall or
    abs((t-old.time)-(w.wall-old.wall))>.42 then return forget609(raw,'cut') end
 old.time=t;old.wall=w.wall
 -- Never create or strengthen a flash witness. The existing proof window
 -- finishes at +330 ms. No new enrollment on a late seek into breakdown.
 if t-c.arrival<=M.WINDOW then return forget609(raw,'attack') end
 if not old.leaving then
  if raw>=old.energy then return forget609(raw,'no_decrease') end
  old.leaving=true
 end
 -- Hold only to the final beat of the existing release, then hand the
 -- remaining level back to the new scene. No feedback from earlier frames.
 local u=min(1,max(0,(c.finish-t)/min(.46,.25*c.bar)))
 local gain=u*u*(3-2*u)
 return raw+max(0,old.energy-raw)*gain,'out_fade',gain
end

local function link(a,b)
 if not a or not b or a.source~=b.source or a.serial~=b.serial or a.epoch~=b.epoch or a.recording~=b.recording then return false end
 local dt,dw=b.t-a.t,b.wall-a.wall
 return dt>=-.001 and dt<=.75 and dw>=0 and dw<=.75 and abs(dt-dw)<=.12
end
local function clear(s)s.arm=nil;s.proof=nil;s.last=nil;s.lease=nil;s.open600=nil;s.open606=nil;s.approach606=nil;s.points606=nil end
-- The unverified texture's long entrance may mask the measured lift.
-- Only a previously witnessed, lit preparation and on-time release may
-- retime that one generated ease. This cannot arm or publish a blinder.
local function allowsOpening(s,q,p,f,w,live,serial,get,solo)
 if solo or not eligible(q) or q.phase~='drop_release' or q.amount~=1 or
    not p or p.intensity~=79 or p.previous or p.phrase~=0 or p.stage~='groove' or
    p.sourceBarClock845~=true or p.style~=q.book.director or
    f.directorSharedStage~='texture_open' or f.directorDropLease568~=true or
    f.directorSharedSectionProof799=='verified_timecoded_form' or
    f.directorProvisionalForm745~=true or f.directorPCMGroove801~=true or
    f.directorPCMGrooveProof801~='canonical_bundled_track_package_sha256_NOT_runtime_hash' or
    type(f.directorPCMGrooveSource801)~='table' or f.directorPCMGrooveSource801.audioSha256~=q.book.sha or
    not s.arm or not s.spent or s.invalid or s.arm.points~=q.focuses or s.arm.arrival~=q.cue.arrival or
    not s.lease or s.lease.key~=s.arm.key or s.lease.serial~=serial or tostring(s.lease.map)~=q.map or
    not source(f,w,q.t,serial) or not source(f,live,q.t,serial) or
    not link(s.last,w) or not link(w,live) or live.wall-w.wall>.10 or
    q.t<s.lease.time or q.t-s.lease.time>.12 or w.wall-s.last.wall>.12 then return false end
 local c=q.cue
 if c.arrival<p.sectionStart or c.arrival-p.sectionStart>p.barSeconds*.25 or
    c.finish>=p.sectionFinish or c.finish-s.open600<1 or q.t<s.open600 or q.t>=c.finish or
    p.sectionStart~=f.directorSharedSectionStart or p.sectionFinish~=f.directorSharedSectionFinish or
    not permit(f) or n(f.blackout,0)>0 or n(f.lightingPreDropBlackout,0)>0 or
    f.lightingIntent=='blackout' or f.lightingIntent=='finale_blackout' or f.lightingIntent=='fake_drop' or
    f.manualFixtureLock or f.authoredOwnsFixture or f.authoredOwnsMovement or
    f.manualBridgeDark504 or f.manualBridgeTransition504 or f.directorSparseSolo617 then return false end
 return type(get)=='function' and get('raveFlashSafety')=='standard' and get('raveStrobe')=='full' and
    get('raveColorVision')=='standard' and get('raveMuteCore527')~='on'
end
function M.opening600(s,q,p,f,w,live,serial,settings,solo)
 if not s or not s.open600 then return end
 if not allowsOpening(s,q,p,f,w,live,serial,settings and settings.get,solo) then s.open600=nil;return end
 -- Sustain the silhouette across the physical opening and smoothly
 -- hand back to the section by the last sample of the source cue.
 local length=q.cue.finish-s.open600
 local rise=min(length*.4,max(.4,p.barSeconds*.25))
 local u=min(1,(q.t-s.open600)/rise,(q.cue.finish-q.t)/(length*.5))
 return .5*u*u*(3-2*u)
end
-- The 600 optical reveal owns its entire cue if it ever starts. For a
-- different, conflicting automatic envelope we require the same actual lit
-- approach and source proof. A short run of continuous focus must straddle
-- the attack. Support seven-FPS presentation without moving the source edge
-- or changing the independent 80 ms decoder tolerance.
local function crossing606(s,q,w,live)
 local c=q.cue
 if not (c.build575 and c.build575.source=='sha_matched_prearrival_spectral_rms'
     and q.amount==1 and type(live)=='table' and live.t<=c.arrival+.20 and
     abs(live.t-q.t)<=.08 and s.lease and s.lease.time<c.arrival and
     q.t>=s.lease.time and q.t-s.lease.time<=.20 and link(s.last,w) and
     w.wall-s.last.wall<=.20 and s.approach606 and
     c.arrival-s.approach606>=.25 and s.arm.time>=s.approach606 and s.points606==q.focuses and
     s.arm.points==q.focuses and s.arm.arrival==c.arrival) then return false end
 return true
end
local function continue606(s,q,w,live)
 local t=q.t
 if not (s.last and link(s.last,w) and w.wall-s.last.wall<=.20 and
     s.lease and t>=s.lease.time and t-s.lease.time<=.20 and
     s.points606==q.focuses and live and abs(live.t-t)<=.08) then
  s.approach606=nil;s.open606=nil
 end
 if q.phase=='pre_drop' and not s.spent and q.amount==1 and
    live and abs(live.t-t)<=.08 then
  s.points606=q.focuses;s.approach606=s.approach606 or t
 end
end
local function ramp606(s,q,p,f,w,live,serial,get,solo,legacy,core)
 if legacy or solo or not eligible(q) or q.phase~='drop_release' or q.amount~=1
    or not p or p.stage~='groove' or p.sourceBarClock845~=true
    or p.style~=q.book.director or not (p.intensity==79 or p.intensity==80 or p.intensity==86)
    or not core or not core.envelope or not source(f,w,q.t,serial)
    or not source(f,live,q.t,serial) or not permit(f)
    or f.directorDropLease568~=true or f.directorLead606 or q.lead606
    or not (f.directorSharedStage=='texture_open' or f.directorSharedStage=='theme_return'
     or f.directorSharedStage=='theme_entry' or f.directorSharedStage=='texture_exchange'
     or f.directorSharedStage=='development' or f.directorSharedStage=='groove')
    or f.directorSharedSectionProof799=='verified_timecoded_form'
    or f.directorProvisionalForm745~=true or f.directorPCMGroove801~=true
    or f.directorPCMGrooveProof801~='canonical_bundled_track_package_sha256_NOT_runtime_hash'
    or type(f.directorPCMGrooveSource801)~='table' or f.directorPCMGrooveSource801.audioSha256~=q.book.sha
    or not s.arm or not s.spent or s.invalid or s.arm.points~=q.focuses or s.arm.arrival~=q.cue.arrival
    or s.points606~=q.focuses or not s.lease or s.lease.key~=s.arm.key or s.lease.serial~=serial
    or tostring(s.lease.map)~=q.map or not link(s.last,w) or not link(w,live)
    or live.wall-w.wall>.10 or q.t<s.lease.time or q.t-s.lease.time>.20 or w.wall-s.last.wall>.20
    or n(f.blackout,0)>0 or n(f.lightingPreDropBlackout,0)>0 or n(f.laserFade486,1)<1
    or f.lightingIntent=='blackout' or f.lightingIntent=='finale_blackout' or f.lightingIntent=='fake_drop'
    or f.manualFixtureLock or f.authoredOwnsFixture or f.authoredOwnsMovement or f.authoredOwnsLaserStructures
    or f.manualBridgeDark504 or f.manualBridgeTransition504 or f.directorSparseSolo617
    or type(get)~='function' or get('raveFlashSafety')~='standard' or get('raveStrobe')~='full'
    or get('raveColorVision')~='standard' or get('raveMuteCore527')=='on'
    or get('raveFocalSpectacles')=='off' or get('raveEnabled')~='on' or get('raveShowType')~='director'
    or get('raveMovementEnergy')~='authored' or n(tonumber(get('raveLasers')),0)<=0
    or (get('raveLaserPattern')~='mixed' and get('raveLaserPattern')~='auto')
    or n(tonumber(get('raveMusicalStorytelling')),0)<100 or n(tonumber(get('raveLaserChoreography')),0)<100 then return end
 local c=q.cue
 if s.open606~=c or c.arrival<p.sectionStart or p.sectionStart~=f.directorSharedSectionStart
    or p.sectionFinish~=f.directorSharedSectionFinish or q.t<c.arrival or
    p.sectionFinish<=p.sectionStart or not finite(p.barSeconds) or p.barSeconds<=0 then return end
 local finish=min(p.sectionFinish,c.finish)
 -- An outgoing texture may still have a previous plan attached many
 -- seconds after 619 finished its blend. Protect both adjacent blends.
 if p.previous then
  if p.intensity~=80 or n(p.phrase,0)<1 or not finite(p.phaseStart)
     or not finite(p.phraseSeconds) or p.phaseStart+min(3,max(1.6,p.barSeconds*1.25))>c.arrival
     or p.phaseStart+p.phraseSeconds<finish then return end
 end
 local duration=finish-c.arrival
 if duration<1 or q.t>=finish then return end
 local lead=f.directorMelodicCue528
 if type(lead)=='table' and q.t>=n(lead.start,1e9) and q.t<n(lead.finish,-1) then return end
 local u=(c.arrival-p.sectionStart)/(p.sectionFinish-p.sectionStart)
 local weak=core.envelope(p.intensity,f,c.arrival,u,0,0)
 if weak>=.25 then return end
 -- The existing head can only recover a fraction of its scheduled dimming.
 -- Begin at zero, crest in one beat and converge back to the original cue.
 local rise=min(duration*.45,max(.40,p.barSeconds*.25))
 local a=min(1,(q.t-c.arrival)/rise,(finish-q.t)/(duration*.5))
 return .42*(1-4*weak)*a*a*(3-2*a)
end
function M.opening606(s,q,p,f,w,live,serial,settings,solo,legacy,core)
 if not s or not s.open606 then return end
 local gain=ramp606(s,q,p,f,w,live,serial,settings and settings.get,solo,legacy,core)
 if not gain then s.open606=nil end
 return gain
end
-- Distance to an actual clipped beam segment, not simply the desired endpoint.
function M.distance(row,p)
 for i=1,6 do if not finite(row[i]) then return 1e6 end end
 local x,y,z=row[4]-row[1],row[5]-row[2],row[6]-row[3]
 local d=x*x+y*y+z*z;if d<1e-8 then return 1e6 end
 local a,b,c=p.x-row[1],p.y-row[2],p.z-row[3];local u=max(0,min(1,(a*x+b*y+c*z)/d))
 return sqrt((a-x*u)^2+(b-y*u)^2+(c-z*u)^2)
end
local function identity(row,epoch)
 if row.color531Epoch~=epoch then return nil end
 if row.family527=='core' and row[34]==epoch then return row[12],row[13]
 elseif row.family527=='wide' and row.wide516Epoch==epoch then return row.wide516X,row.wide516Z
 elseif row.family527=='cloudfan' and row.fan519Epoch==epoch then return row.fan519X,row.fan519Z end
end
function M.observe(s,q,f,w,serial,map,rows,count,epoch,story,physical,live)
 local audit={participants=0,near=0,meanDistance=0,blinderProof=false}
 if not eligible(q) or not source(f,w,q.t,serial) or not permit(f) or (live~=nil and (type(live)~='table' or not link(w,live) or live.wall-w.wall>.10)) then
  if s.arm or s.proof then s.invalid=true end;clear(s);audit.reason='invalid_source_or_permission';return audit
 end
 local t,c=q.t,q.cue;local key=tostring(serial)..':'..q.book.sha..':'..q.book.director..':'..c.id..':'..tostring(map)
 if s.key~=key then clear(s);s.key=key;s.spent=false;s.invalid=false;s.invalidReason572=nil end
 if s.last and not link(s.last,w) then
  if s.arm or s.proof or s.last.epoch~=w.epoch or s.last.source~=w.source or w.t<s.last.t-.001 then s.invalid=true;s.invalidReason572="decoder_discontinuity" end
  s.arm=nil;s.proof=nil
 end
 -- The existing observer accepts longer gaps than a visible ease can.
 local crossing=q.phase=='drop_release' and s.lease and s.lease.time<c.arrival and
  t-s.lease.time<=.12 and s.last and link(s.last,w) and w.wall-s.last.wall<=.12
 continue606(s,q,w,live)
 local witnessed606=q.phase=='drop_release' and not s.spent and not s.invalid and s.arm and
   crossing606(s,q,w,live)
 s.last=w;s.lease={key=key,time=t,arrival=c.arrival,recording=f.track.file,witness=w,serial=serial,map=map}
 local seen={};local sum=0
 for i=1,count do
  local row=rows[i]
  if row and n(row[10],0)>.02 then
   local ix,iz=identity(row,epoch)
   local col=ix and physical and physical[ix];local st=col and col[iz]
   local id=ix and iz and tostring(ix)..':'..tostring(iz)
   if id and not seen[id] and st and st.aimOwner803=='story556' and abs(n(st.t,-100)-t)<.0001 and story.focused563(q,ix,iz) then
    seen[id]=true;local d=1e6
    for _,p in ipairs(q.focuses)do d=min(d,M.distance(row,p)) end
    audit.participants=audit.participants+1;sum=sum+d;if d<=20 then audit.near=audit.near+1 end
   end
  end
 end
 if audit.participants>0 then audit.meanDistance=sum/audit.participants end
 -- A blinder can only reinforce a real, lit preparation, not a late seek
 -- or a nominal phase label. A visible cohort need not be perfectly settled.
 if not s.invalid and not s.spent and q.phase=='pre_drop' and t>=c.arrival-1.4 and t<c.arrival and audit.participants>=2 and audit.near>=2 then
  s.arm={time=t,key=key,points=q.focuses,right=q.focusRight,view=q.releaseView,arrival=c.arrival}
 end
 if q.phase=='drop_release' and t>=c.arrival and t<=c.arrival+M.WINDOW and not s.invalid and s.arm and s.arm.key==key and c.arrival-s.arm.time<=1.4 and (live==nil or live.t<=c.arrival+M.WINDOW) then
  if not s.spent then
   -- Independently record the first *observed* release for recipe 79.
   -- A late proof can never initiate the opening on a subsequent frame.
   if crossing and t-c.arrival<=.10 then s.open600=t end
   if witnessed606 then s.open606=c end
   s.spent=true;s.proof={key=key,arrival=c.arrival,points=s.arm.points,right=s.arm.right,view=s.arm.view,sourceClock='original_song_seconds',roomProof='witnessed_shared_drop_568'} end
 end
 if s.proof and t<=c.arrival+M.WINDOW then audit.blinderProof=true else s.proof=nil end
 audit.reason=s.invalid and 'invalidated' or s.arm and 'armed' or 'not_yet_armed';return audit
end
-- Separate read-only movement audit. No tail can publish an optical arrival.
function M.motionAudit569(q,rows,count,epoch,story,physical,view,viewModule)
 local out={heads=0,visible=0,near=0,core=0,wide=0,cloudfan=0,planned=0,adaptive=0}
 if not q or not (q.cue and q.cue.phase=='drop' or q.followCue or q.gentle607) or not q.focuses or #q.focuses==0 or not story or not story.ownsDropMotion569 then return out end
 -- CinematicAtmos owns one state table per (ix,iz). Reuse this
 -- identity while visiting segments. A later visible ray of an
 -- off-screen head must still be allowed to contribute to the count.
 local seen={}
 if q.gentle607 then out.gentle608=q.gentle607.id end
 for i=1,count do local row=rows[i]
  if row and n(row[10],0)>.02 then
   local ix,iz=identity(row,epoch);local col=ix and physical and physical[ix];local st=col and col[iz]
   if st and st.aimOwner803=='story556' and abs(n(st.t,-100)-q.t)<.0001 and story.ownsDropMotion569(q,ix,iz) then
    local mark=seen[st]
    if not mark then seen[st]=1;out.heads=out.heads+1;out[row.family527]=out[row.family527]+1;if story.hasVisibleExit569 and story.hasVisibleExit569(q,ix,iz) then out.planned=out.planned+1 end;if story.adaptiveExit570 and story.adaptiveExit570(q,ix,iz) then out.adaptive=out.adaptive+1 end end
    if view and view.valid and viewModule and viewModule.segment and mark~=2 and viewModule.segment(view,row[1],row[2],row[3],row[4],row[5],row[6],0) then
     seen[st]=2;out.visible=out.visible+1
     local d=1e6;for _,p in ipairs(q.focuses)do d=min(d,M.distance(row,p)) end
     if d<=20 then out.near=out.near+1 end
    end
   end
  end
 end
 return out
end
-- Read-only advisory feedback for the NEXT phrase. No hit, dimmer,
-- shutter, physical head, focus, or current cue may be changed here.
function M.feedback1177(q,f,w,serial,view,motion)
 if not Venue or not q or q.amount~=1 or not view or not view.valid or
    not motion or motion.heads<4 or not source(f,w,q.t,serial) or
    f.transport1177~=w.epoch or not permit(f) or f.paused or
    f.manualFixtureLock or f.authoredOwnsFixture or f.authoredOwnsMovement or
    n(f.blackout,0)>0 or n(f.lightingPreDropBlackout,0)>0 or
    n(f.sourceImpactEnvelope486,0)>.001 or n(f.lightingDropRelease,0)>.001 or
    n(f.transitionMix,0)>0 or f.directorEventImpact804 or f.directorEventPrepare804 then return end
 Venue.observe(q,f,motion)
end
function M.publish(s,f,w,map)
 f.directorDropLease568=nil;f.directorDropPayoff568=nil
 local l=s and s.lease
 local reason
 if not l then reason='no_lease'
 elseif tostring(l.map)~=tostring(map) then reason='map'
 elseif type(f.track)~='table' or f.track.file~=l.recording then reason='recording'
 elseif f.decoderQualified577~=true or f.decoderAuthority576~='source' then reason='source'
 elseif f.directorSharedConductor~=true or f.laserDirectorAuthority~=true or not finite(f.time) or not permit(f) then reason='permission'
 elseif type(w)~='table' or not link(l.witness,w) then reason='witness_link'
 elseif abs(l.time-f.time)>.10 then reason='frame_age' end
 if reason then if s then s.publishReason571=reason;s.publishAge571=l and finite(f.time) and f.time-l.time or nil end;return false end
 f.directorDropLease568=true
 s.publishReason571='lease_only';s.publishAge571=f.time-l.time
 if s.proof and s.proof.key==l.key and f.time>=l.arrival and f.time<=l.arrival+M.WINDOW and w.t<=l.arrival+M.WINDOW then
  f.directorDropPayoff568={arrival=l.arrival,time=f.time,points=s.proof.points,right=s.proof.right,view=s.proof.view,sourceClock=s.proof.sourceClock,roomProof=s.proof.roomProof}
  s.publishReason571='proof_published'
 end
 return f.directorDropPayoff568~=nil
end
return M
