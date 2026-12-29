-- Poke Rave 2.0.1 -- optional player HUD and developer diagnostics.
local V=...
local H={}
local Settings=V.require("Settings")
local WorldTour=V.require("WorldTour")
-- Diagnostics are optional infrastructure. A missing voxel bridge must not
-- break the HUD, the pause menu, or a release QA screen. Report it explicitly
-- instead of silently substituting healthy-looking telemetry.
local voxelOk,VoxelAtmos=pcall(V.require,"VoxelAtmosBridge")
local healthOk,Rave3DHealth=pcall(V.require,"Rave3DHealth")
local voxelError=voxelOk and nil or tostring(VoxelAtmos)
if not voxelOk or type(VoxelAtmos)~="table" then
  VoxelAtmos={diagnostics=function()return {reason="voxel-bridge-unavailable",detail=voxelError or "Voxel bridge unavailable"}end}
elseif type(VoxelAtmos.diagnostics)~="function" then
  VoxelAtmos.diagnostics=function()return {reason="voxel-diagnostic-unavailable"}end
end
if not healthOk or type(Rave3DHealth)~="table" or type(Rave3DHealth.assess)~="function" then
  Rave3DHealth={assess=function(raw)
    return {status="UNAVAILABLE",severity="FAIL",host="UNVERIFIED",reason=tostring(raw and raw.reason or "health-module-unavailable"),detail="3D diagnostic infrastructure unavailable",ticks=0,endScenes=0,eligible=0,attempts=0,lasers=0,projections=0,structures=0}
  end}
end
local function clamp(v,a,b)v=tonumber(v)or 0;if v<a then return a elseif v>b then return b end;return v end
local function fmtTime(t)t=math.max(0,tonumber(t)or 0);return string.format("%d:%02d",math.floor(t/60),math.floor(t%60))end
local function safeText(v,max)
  local s=tostring(v or "-")
  if max and #s>max then
    -- Keep valid UTF-8 intact when a title spans the byte limit.
    local stop=max-1
    while stop>0 and s:byte(stop+1)>=128 and s:byte(stop+1)<192 do stop=stop-1 end
    s=s:sub(1,stop).."..."
  end
  return s
end
local function pct(v)return math.floor(clamp(tonumber(v)or 0,0,10)*100+.5)end
local function dims(viewport)local w=tonumber(viewport and(viewport.width or viewport.windowW or viewport.gameWidth));local h=tonumber(viewport and(viewport.height or viewport.windowH or viewport.gameHeight));if love and love.graphics and love.graphics.getDimensions then local ok,a,b=pcall(love.graphics.getDimensions);if ok then w,h=tonumber(a)or w,tonumber(b)or h end end;return w or 160,h or 144 end
local function box(x,y,w,h,a)if not(love and love.graphics)then return end;love.graphics.setColor(0,0,0,a or .72);love.graphics.rectangle("fill",x,y,w,h,5,5);love.graphics.setColor(1,1,1,.82);love.graphics.rectangle("line",x,y,w,h,5,5)end
local function text(s,x,y,a,maxWidth,compact,maxHeight)
 if not(love and love.graphics)then return end
 local g=love.graphics;local label=tostring(s or "");g.setColor(1,1,1,a or 1)
 if compact then
  local f=g.getFont and g.getFont() or nil
  local fh=f and f.getHeight and f:getHeight() or 14
  local fw=f and f.getWidth and f:getWidth(label) or (#label*8)
  local scale=math.min(1,(maxHeight or 14)/math.max(1,fh),(maxWidth or 9999)/math.max(1,fw))
  g.print(label,x,y,0,scale,scale)
 else g.print(label,x,y) end
end
-- Pass507: keep the optional World Tour song headline at one physical point
-- size for ALL tracks. Previously the generic compact helper shrank the whole
-- line based on title width, so song changes visibly changed its text size.
-- Other status fields retain their compact fitting behavior.
function H._fixedSongTitle(label,x,y,width,alpha)
  local g=love and love.graphics
  if not(g and g.print and g.setColor)then return end
  local previous=g.getFont and g.getFont() or nil
  if H._songFont507==nil then
    local ok,f
    if g.newFont then ok,f=pcall(g.newFont,12) end
    H._songFont507=ok and f or false
  end
  if H._songFont507 and g.setFont then pcall(g.setFont,H._songFont507) end
  local scissored=false;local sx,sy,sw,sh
  if g.getScissor then
    local ok,a,b,c,d=pcall(g.getScissor)
    if ok and a~=nil then sx,sy,sw,sh=a,b,c,d end
  end
  if g.setScissor then scissored=pcall(g.setScissor,x,y,math.max(1,width),15) end
  g.setColor(1,1,1,alpha or 1)
  -- Native hosts may use a physically taller font than requested. Always
  -- bound the raster height IN ADDITION to the scissor, so title pixels
  -- cannot cover the independent BPM/status row when scissor is unavailable.
  local f=g.getFont and g.getFont() or nil
  local fh=f and f.getHeight and f:getHeight() or 12
  local fs=math.min(1,13/math.max(1,fh))
  g.print(tostring(label or "-"),x,y,0,fs,fs)
  if scissored and g.setScissor then
    if sx then pcall(g.setScissor,sx,sy,sw,sh) else pcall(g.setScissor) end
  end
  if previous and g.setFont then pcall(g.setFont,previous) end
end
-- Returns the same panel rect as before when no transport panel is visible.
-- When transport is visible, prefer below it; on short/narrow screens move
-- to the opposite side rather than covering controls or clipping the summary.
function H.modeRect(viewport,playbackRect,mode,battle)
  local sw,sh=dims(viewport);local wide=sw/sh>=1.35
  local expanded=mode=="expanded";local smart=mode=="smart"
  local bw=expanded and math.min(470,sw*.46)or smart and math.min(300,sw*.34)or math.min(220,sw*.28)
  local bh=expanded and 170 or smart and 70 or 52
  local x=sw-bw-10;local y=battle and 46 or 10
  if not wide and sw<420 then x=6;y=battle and 42 or 6;bw=math.min(bw,sw-12)end
  local r=playbackRect
  if type(r)=="table" and tonumber(r.x) and tonumber(r.y) and tonumber(r.w) and tonumber(r.h) then
    if x<r.x+r.w+5 and x+bw+5>r.x and y<r.y+r.h+5 and y+bh+5>r.y then
      local below=r.y+r.h+8
      if below+bh<=sh-4 then y=below
      elseif 6+bw+8<=r.x then x=6
      elseif r.x+r.w+8+bw<=sw-4 then x=r.x+r.w+8
      else y=math.max(4,r.y-bh-8) end
    end
  end
  return x,y,bw,bh
end
-- Pass769: an eight-slot heuristic can call a passage BREAKDOWN even while
-- the last audited shared Director is demonstrably performing GROOVE. Show
-- the ACTUAL current source-qualified Director state on the passive HUD,
-- instead of inventing early darkness for the player's musical expectations.
-- Display-only, never alters the music source or any optical cue authority.
function H.sectionLabel769(d)
 local raw=tostring(d and d.section or 'unknown')
 local a=d and d.directorAudit521
 if type(a)~='table' or tostring(a.songId or '')=='' or
    tostring(a.songId)~=tostring(d.songId) then return raw end
 if (a.serial and a.serial~=d.serial) or (a.cycle and a.cycle~=d.cycle) or
    (a.epoch and a.epoch~=d.epoch) or (a.director and d.director and a.director~=d.director) then return raw end
 local at=tonumber(a.sourceTime);local now=tonumber(d.songTime)
 if not at or not now or at~=at or now~=now or math.abs(at-now)>.75 then return raw end
 if WorldTour.presentedPhase592 and (tonumber(Settings._frameSerial) or 0)>0 then
  local label,time=WorldTour.presentedPhase592(d,a)
  if label then return label,time end
 elseif a.releaseTime589==at and math.abs(at-now)<=.08 then return 'AUTO drop' end
 local stage=tostring(a.renderedStage or ''):lower()
 -- A texture trade or a theme entrance can occupy an entire rough
 -- DROP section. Honor the scored phase after verified release labels.
 if not a.manualFixtureMovementLock and not a.userEventOverride and (a.blackout or 0)<.68 then
  if stage=='texture_exchange' then return 'AUTO exchange' end
  if stage=='theme_entry' then return 'AUTO theme' end
 end
 if stage~='groove' and stage~='verse' and stage~='chorus' and stage~='bridge' and
    stage~='build' and stage~='drop' and stage~='breakdown' and
    stage~='intro' and stage~='outro' and stage~='climax' then return raw end
 -- This says what the Director IS doing, not that a human verified the song.
 return 'AUTO '..stage
end
-- The optional monitor samples the state already admitted for this scene.
-- Never make another music, target or analysis request while drawing a HUD.
local bars12={{'LEAD','liveLead12',.33,.93,.90},{'BASS','liveBass12',.68,.58,1},
 {'DRUMS','liveDrums12',1,.62,.34},{'AIR','liveAir12',.46,.80,1}}
-- A later cloud or lighting request can refresh the mutable festival
-- scratch within a single displayed frame. Use the actual laser build's
-- own measurements and timestamp together, never a previous-frame hold.
local function starts14(events,a,b)
 if events then
  for i=1,#events do
   local t=events[i].start
   if t>b then break end
   if t>a then return true end
  end
 end
 return false
end
-- The .75 s limit matches the same-frame display horizon of
-- WorldTour.presentedPhase592. A timestamp mismatch between the
-- laser clock and the stored observation is rejected even at 1 ms.
local function observation14(C,s,q)
 local p=C._monitorObservation14
 if not p or not q.monitorFrame14 or q.monitorFrame14~=Settings._frameSerial or
    q.monitorFrame14~=C._raveFestivalFrameSerial or p.time~=q.t or p.time~=C._raveLaserCacheT or
    not p.serial or p.serial~=s.serial or p.serial~=C._raveLaserCacheSerial or
    p.transport~=C._raveLaserTransportEpoch592 or p.transport~=C._raveFestivalTransportEpoch592 or
    p.revision~=C._raveFestivalFrameRevision or p.revision~=Settings._optionRevision or
    q.map~=C._raveLaserCacheMap or q.map~=C._raveCurrentMapId or
    not (q.t<=s.time and s.time-q.t<=.75) then return end
 local f=s.directorProduction488
 local e=f and f.eventScore499
 if not e or not f.applied or f.blocked or f.time~=s.time or
    e.path~=q.book.path or e.director~=q.book.director or e.sha~=q.book.sha or
    s.directorSharedConductor~=true or s.laserDirectorAuthority~=true or
    s.directorMelodicCue528 or s.directorSparseSolo617 or s.userEventOverride or
    s.manualLaserOff or s.manualMovementLock or s.manualFixtureMovementLock or
    s.manualLaserPatternLock or s.lightingManualMovementLock or s.livingHardOff or
    s.livingAuthoredPriority or s.authoredOwnsMovement or s.fakeDrop or s.paused or
    s.djTransition==true or s.transitionChoreography==true or s.raveBlackout==true or
    (s.laserBusGate or 0)<=.001 or (s.blackout or 0)>=.20 or
    (s.lightingPreDropBlackout or 0)>=.20 or (s.authoredCuePulse or 0)>.001 or
    (s.executionSafetyPriority or 0)>=100 or s.executionPrepositionState=='dark_move' or
    s.executionOwnerMovement=='authored' or s.executionOwnerMovement=='manual' or
    s.executionOwnerMovement=='user' or s.executionOwnerMovement=='safety' or
    s.worldTourSongSerial576~=s.serial or s.playerMusicSilence or
    p.bank~=(s.bankScore12 and s.bankScore12.name) then return end
 if q.t==s.time then return p end
 local ch=q.chapter
 local book=q.book
 if not ch or not ch.row or s.time>=ch.row.finish or s.time>=q.score.finish or
    (ch.nextDrop and s.time>=ch.nextDrop.start-book.bar*1.5) or
    starts14(book.cues,q.t,s.time) or starts14(book.breaks,q.t,s.time) or
    starts14(book.gentle607,q.t,s.time) then return end
 return p
end
function H.listen12(viewport,r)
 local w,h=dims(viewport)
 local width=math.min(268,w-12)
 local height=88
 if width<134 or h<height+8 then return end
 local x,y=6,6
 if r and r.x and r.y and r.w and r.h and r.x<x+width+4 and r.y<y+height+4 then
  if r.y+r.h+4+height<=h-4 then y=r.y+r.h+4
  elseif r.x+r.w+4+width<=w-4 then x=r.x+r.w+4
  elseif r.x-4>=140 then width=r.x-10
  else return end
 end
 local g=love.graphics
 local prior=g.getFont and g.getFont()
 if prior and g.setFont and g.newFont and H._songFont507==nil then
  local ok,font=pcall(g.newFont,12)
  H._songFont507=ok and font or false
 end
 if prior and g.setFont and H._songFont507 then g.setFont(H._songFont507) end
 local impl=VoxelAtmos._impl
 local C=impl and impl._cin
 local s=C and C._raveFestivalScratch
 local live=s and s.decoderQualified577 and s.decoderAuthority576=='source' and
  s.track and s.time and C._raveFestivalFrameSerial and
  (C._raveAnimationFrozen or C._raveFestivalFrameSerial==Settings._frameSerial)
 local q=live and C._raveStoryFrame556
 local bank=live and s.bankScore12
 local shape
 if q and q.stroke610 and q.book and q.t and q.book.path==s.track.file then
  local p=observation14(C,s,q)
  if p then s=p;shape=q.gesture616 or q.stroke610 end
 end
 -- Never display personal filenames. Use the same production frame.
 local track=live and C._raveFestivalScratch.track
 local f=track and track.custom and C._raveFestivalScratch.directorProduction488
 local score=f and f.eventScore499
 local personal=score and score.import612 and f.applied and not f.blocked and
  score.path==track.file and score.sha==(track.contentHash or track._streamIdentity)
 local treatment
 if live and q and q.book and q.book.path==track.file and not C._raveFestivalScratch.directorSparseSolo617 and
    ((personal and q.book.import612==score.import612 and q.t==f.time and q.book.director==score.director) or
     (not track.custom and observation14(C,s,q))) then
  local c=q.cue or q.gentle607 or q.followCue
  if c and q.contour611 then
   treatment=(q.t<c.arrival and 'GATHER' or (c.gentle607 and 'SOFT' or 'RELEASE'))..' / '..c.figure607:upper()
  elseif q.withdrawal then treatment='WITHDRAW / '..q.withdrawal.delivery608:upper()
  elseif q.solo607 then treatment='LEAD / '..(q.soloName616 or q.solo607.kind):upper() end
 end
 local ok=live and (s.liveConfidence12 or 0)>0
 local status=not live and 'WAITING' or C._raveAnimationFrozen and 'HELD' or ok and 'LIVE' or 'SCORE'
 g.setColor(.028,.046,.081,.93)
 g.rectangle('fill',x,y,width,height,5,5)
 local label=live and (fmtTime(s.time)..'  '..status) or status
 local origin=personal and (track.sourceKind=='imported' and 'FILE' or 'FOLDER') or 'MUSIC'
 text(origin..'  /  '..label,x+8,y+4,1,width-16,true,15)
 local col=(width-16)/4
 for i=1,4 do
  local bar=bars12[i];local sx=x+8+(i-1)*col
  local v=ok and clamp(s[bar[2]],0,1) or 0
  g.setColor(.18,.22,.29,1);g.rectangle('fill',sx,y+23,col-4,5)
  if v>0 then g.setColor(bar[3],bar[4],bar[5],1);g.rectangle('fill',sx,y+23,(col-4)*v,5) end
  text(bar[1],sx,y+30,.92,col-4,true,14)
 end
 -- Only a current, validated movement may label its musical purpose.
 local caption=shape and shape.name:upper()
 if caption and q.intent617 and not treatment and width>=236 then
  local purpose=q.intent617:upper()
  if #purpose+#caption<=30 then caption=purpose..' / '..caption end
 end
 text(treatment or caption or (live and 'SCORED MOTION' or 'NO LIVE SOURCE'),x+8,y+48,1,width-16,true,15)
 text(bank and bank.name:upper() or (live and 'SCENE LIGHTING' or 'ANALYSIS IDLE'),x+8,y+66,.82,width-16,true,15)
 if prior and g.setFont and H._songFont507 then g.setFont(prior) end
 g.setColor(1,1,1,1)
end

function H.draw(viewport,playbackRect)
  if not(love and love.graphics)then return end
  local mode=tostring(Settings.get("raveWorldTourHUD")or"minimal"):lower()
  local diag=tostring(Settings.get("raveDiagnostics")or"off"):lower()
  local debug=tostring(Settings.get("raveQADebugDraw")or"off"):lower()
  if diag=="listening" then
    H.listen12(viewport,playbackRect)
    -- This is a dedicated monitor. Keep the transport clear, including on phones.
    return
  end
  if mode=="off"and diag=="off"and debug=="off"then return end
  -- SHOW DEBUG INFO must remain useful even when no song has started, because
  -- a missing 3D host is precisely when World Tour can have no show to describe.
  if diag~="off" then
    local ok,raw=pcall(VoxelAtmos.diagnostics)
    local health=Rave3DHealth.assess(ok and raw or {reason="voxel-diagnostic-error"},Settings.get("raveEnabled"),V._raveTickFrames)
    local sw,sh=dims(viewport)
    local w=math.min(520,sw-12);local x=6;local y=8
    if debug~="off" then y=math.min(math.max(8,sh-110),168) end
    box(x,y,w,80,.9)
    text("RAVE 3D: "..safeText(health.status,38),x+8,y+5)
    if V._ravePipelineReason and V._ravePipelineReason~="ready" then health.detail=V._ravePipelineReason end
    text("HOST "..safeText(health.host,31).."  "..safeText(health.reason,24),x+8,y+21,.88)
    text(string.format("TICK %d SCENE %d ELIG %d DRAW %d",health.ticks,health.endScenes,health.eligible,health.attempts),x+8,y+37,.86)
    text(string.format("LASERS %d PROJ %d STRUCT %d",health.lasers,health.projections,health.structures),x+8,y+53,.86)
    if health.severity=="FAIL" then text(safeText(health.detail,65),x+8,y+69,.9) end
  end
  local d
  if diag=='off' and debug=='off' and type(WorldTour.hudSummary589)=='function' then
    d=WorldTour.hudSummary589(mode)
  else
    d=WorldTour.describe()
  end
  if not d or not d.song then return end
  local sw,sh=dims(viewport);local wide=sw/sh>=1.35;local battle=d.battle==true
  if mode~="off"then
    local tempoLabel=d.measuredQuiet and "SILENCE" or (d.tempoUnverified and "TEMPO ?" or (tostring(math.floor(tonumber(d.bpm)or 0)).." BPM"))
    local section,displayTime=H.sectionLabel769(d)
    local info=mode=='minimal' and playbackRect and playbackRect.summary
    if info then
      -- The touch transport already displays the title and source time.
      -- Keep the exact Director readback without a duplicate floating panel.
      local label=(tempoLabel..'  '..safeText(section,24)):upper()
      local g=love.graphics
      local prior=g.getFont and g.getFont()
      if info.font and prior and g.setFont then g.setFont(info.font) end
      text(label,info.x,info.y,.93,info.w,true,info.h)
      if info.font and prior and g.setFont then g.setFont(prior) end
    else
      local expanded=mode=="expanded";local smart=mode=="smart"
      local x,y,bw,bh=H.modeRect(viewport,playbackRect,mode,battle)
      local function summaryText(label,tx,ty,a)text(label,tx,ty,a,bw-16,true)end
      box(x,y,bw,bh,.68);H._fixedSongTitle(safeText(d.song,expanded and 64 or 48),x+8,y+6,bw-16,1)
      summaryText(string.format("%s  %s  %s",fmtTime(displayTime or d.songTime),tempoLabel,safeText(section,14)):upper(),x+8,y+29,.9)
      if smart then local r=d.renderStats or{};local fn=d.finale or{};local tr=d.djTransition;local status=(tr and tr.active and ("DJ "..safeText(tr.style or tr.mode,10).." "..tostring(math.floor((tonumber(tr.mix)or 0)*100+.5)).."%"))or(fn.active and ("FINALE "..safeText(fn.stage,12)))or(r.structureProgram and ("STRUCTURE "..safeText(r.structureProgram,18)))or(d.nextDropTime and ((d.nextDropType=="fake"and"FAKE DROP "or"DROP ")..string.format("%.1fs",tonumber(d.timeToDrop)or 0)))or("DIRECTOR "..safeText(d.director,14));summaryText(status:upper(),x+8,y+46,.80) end
      if expanded then
        local bar=tostring(tonumber(d.barIndex)and math.floor(d.barIndex)or"-");local beat=tostring(tonumber(d.beatInBar)and math.floor(d.beatInBar)or"-")
        summaryText(("BAR "..bar.."  BEAT "..beat.."  DIR "..safeText(d.director,16)):upper(),x+8,y+46,.86)
        summaryText(("VENUE "..safeText(d.venue,16).."  PROFILE "..safeText(d.showProfile,16)):upper(),x+8,y+62,.82)
        local drop=d.nextDropTime and((d.nextDropType=="fake"and"FAKE"or"REAL").." "..string.format("%.1fs",tonumber(d.timeToDrop)or 0).." "..tostring(math.floor((tonumber(d.nextDropConfidence)or 0)*100+.5)).."%")or"NONE"
        summaryText(("DROP "..drop):upper(),x+8,y+78,.82)
        local nxt=d.nextMajor and(safeText(d.nextMajor,14).."  "..string.format("%.1fs",tonumber(d.timeToNext)or 0))or"NO MAJOR EVENT QUEUED"
        summaryText(("NEXT "..nxt):upper(),x+8,y+94,.80)
        local tr=d.djTransition;if tr and tr.active then summaryText(("DJ "..safeText(tr.style or tr.mode,12).."  D"..string.format("%.1f",tonumber(tr.bpmDelta)or 0).."  "..string.format("%.1fs",tonumber(tr.remaining)or 0)):upper(),x+8,y+110,.78)
        else summaryText(string.format("E %3d%%  BRI %3d%%  K %3d%%  BASS %3d%%",pct(d.energy),pct(d.brightness),pct(d.kick),pct(d.bass)),x+8,y+110,.78) end
        local fn=d.finale;if fn and fn.active then summaryText(("FINALE "..safeText(fn.stage,9).."  "..safeText(fn.style,15).."  "..string.format("%.1fs",tonumber(fn.remaining)or 0)):upper(),x+8,y+126,.80)
        else summaryText(("FINALE "..safeText(fn and fn.style or "PLANNED",22)):upper(),x+8,y+126,.72)end
        local hr=d.historyEntry;if hr then local star=hr.favorite and "*" or "-";summaryText(("HIST "..star.." "..tostring(d.historyIndex or 1).."/"..tostring(d.historyCount or 1).."  "..safeText(hr.title,18).." X"..tostring(hr.playCount or 0)):upper(),x+8,y+142,.78)
        else summaryText(("HIST "..safeText(d.historyFilter or "RECENT",14).." EMPTY"):upper(),x+8,y+142,.70)end
      end
    end
  end
  if diag~="off"then
    local bw=math.min(470,sw*.58);local deep=diag=="deep";local perf=(diag=="performance"or deep);local inspect=(diag=="events"or deep);local bh=deep and 330 or inspect and 250 or perf and 226 or 188;local x=8;local y=sh-bh-8;box(x,y,bw,bh,.78);local r=d.renderStats or{};local sp=d.spectacleCounts or{};local rej=d.spectacleRejected or{}
    text("WORLD TOUR DIAGNOSTICS",x+8,y+6)
    text(string.format("TIME %.2f  BAR %s BEAT %s  SECTION %s",tonumber(d.songTime)or 0,tostring(d.barIndex or"-"),tostring(d.beatInBar or"-"),safeText(d.section,12)),x+8,y+29,.9)
    text(string.format("E %d%% BRI %d%%  K %d BASS %d SN %d HAT %d",pct(d.energy),pct(d.brightness),pct(d.kick),pct(d.bass),pct(d.snare),pct(d.hat)),x+8,y+38,.86)
    text(string.format("VOC %d RISER %d IMPACT %d  NEXT %s %.1fs",pct(d.vocal),pct(d.riser),pct(d.impact),safeText(d.nextMajor,12),tonumber(d.timeToNext)or 0),x+8,y+54,.84)
    text(string.format("VENUE %s  DIRECTOR %s",safeText(d.venue,16),safeText(d.director,16)),x+8,y+70,.88)
    text(string.format("LAS %d FIX %d ENV %d FOG %s CLD %s",tonumber(r.laserCount)or 0,tonumber(r.fixtureCount)or 0,tonumber(r.environmentLightCount)or 0,safeText(r.fogState,7),safeText(r.cloudState,7)),x+8,y+86,.84)
    text(string.format("DROP %s %.1fs %d%%  A%d S%d P%d PK%d H%d",safeText(d.nextDropType,4),tonumber(d.timeToDrop)or 0,math.floor((tonumber(d.nextDropConfidence)or 0)*100+.5),tonumber(sp.AMBIENT)or 0,tonumber(sp.SUPPORTING)or 0,tonumber(sp.PRIMARY)or 0,tonumber(sp.PEAK)or 0,tonumber(sp.HEADLINE)or 0),x+8,y+102,.82)
    local tr=d.djTransition;if tr and tr.active then text(string.format("DJ %s MIX %d%% BPM-D %.1f REM %.1fs",safeText(tr.style or tr.mode,12),math.floor((tonumber(tr.mix)or 0)*100+.5),tonumber(tr.bpmDelta)or 0,tonumber(tr.remaining)or 0),x+8,y+118,.82)
    else text(string.format("SPECTACLE REJECT %d  HEADLINE CD %.1fs",(tonumber(rej.AMBIENT)or 0)+(tonumber(rej.SUPPORTING)or 0)+(tonumber(rej.PRIMARY)or 0)+(tonumber(rej.PEAK)or 0)+(tonumber(rej.HEADLINE)or 0),tonumber(d.headlineCooldown)or 0),x+8,y+118,.82)end
    text(string.format("FRAME %.2fms  TIER %s  SCALE %d%%",(tonumber(d.frameTime)or 0)*1000,safeText(d.performanceTier,8),pct(d.performanceScale)),x+8,y+134,.82);local fn=d.finale or{};text(string.format("FINALE %s %s  HIST %s %d/%d",safeText(fn.stage,9),safeText(fn.style,12),safeText(d.historyFilter,10),tonumber(d.historyIndex)or 0,tonumber(d.historyCount)or 0),x+8,y+150,.80)
    local fs=d.folderSummary or{};local eventY=166
    if perf then
      local plan=d.performancePlan or{};local ps=d.performanceSample or{};local r=d.renderStats or{}
      text(string.format("ANALYSIS %s %d%%  MUSIC %d/%d",safeText(d.analysisSource,9),math.floor((tonumber(d.analysisQuality)or 0)*100+.5),tonumber(fs.analyzed)or 0,tonumber(fs.total)or 0),x+8,y+166,.78)
      text(string.format("STRUCT %s SEG %d  BUD S%d P%d C%d R%d",safeText(r.structureProgram,14),tonumber(r.premiumStructureSegments)or 0,pct(plan.structureDetail),pct(plan.projectionDetail),pct(plan.cloudDetail),pct(plan.reflection)),x+8,y+182,.78)
      text(string.format("PRESS %d%% PHONE %d%% CULL %d RED %d",pct(ps.pressure),pct(ps.phoneSafeLevel),tonumber(ps.culledEvents)or 0,tonumber(ps.reducedEvents)or 0),x+8,y+198,.78)
      text(string.format("MAP X%d RETIRED %d  %s > %s",tonumber(d.mapTransitions)or 0,tonumber(d.mapRetiredEvents)or 0,safeText(d.lastMapTransitionFrom,10),safeText(d.lastMapTransitionTo or d.lastMap,10)),x+8,y+214,.76)
      eventY=230
    else
      text(string.format("PRESET %s  MAP %s -> %s  XFER %d",safeText(d.runtimePresetName or d.showProfile,16),safeText(d.lastMapTransitionFrom,10),safeText(d.lastMapTransitionTo or d.lastMap,10),tonumber(d.mapTransitions)or 0),x+8,y+166,.78)
      text(string.format("PLAYER MUSIC %d LINKED %d IMPORTED %d",tonumber(fs.total)or 0,tonumber(fs.linkedCount)or 0,tonumber(fs.importedCount)or 0),x+8,y+182,.76)
    end
    if inspect then
      local e=WorldTour.selectedEvent and WorldTour.selectedEvent()or nil
      if e then
        text(string.format("%s  %s / %s  %s",safeText(e.id,20),safeText(e.fixtureRole,12),safeText(e.lodState,8),safeText(e.spectacle,10)),x+8,y+eventY,.82)
        text(string.format("WORLD %.0f,%.0f  LOCAL %.0f,%.0f",tonumber(e.worldX)or 0,tonumber(e.worldZ)or 0,tonumber(e.localX)or 0,tonumber(e.localZ)or 0),x+8,y+eventY+16,.80)
        text(string.format("MAP %s  AGE %.1f/%.1f  %s",safeText(e.originatingMap,12),tonumber(e.age)or 0,tonumber(e.duration)or 0,safeText(e.musicalTrigger,14)),x+8,y+eventY+32,.78)
        text("WHY  "..safeText(e.reasonFired,48),x+8,y+eventY+48,.76)
        if deep then text(string.format("WORLDSPACE %s",safeText(d.worldSpace,56)),x+8,y+eventY+64,.74) end
      else text("NO ACTIVE WORLD SHOW EVENT",x+8,y+eventY,.76)end
    end
  end
  if debug~="off"then
    local wantIds=debug=="event_ids"or debug=="all";local wantWorld=debug=="world_coords"or debug=="all";local wantBounds=debug=="fixture_bounds"or debug=="all"
    local lines={"WORLD DEBUG VIEW  "..debug:upper()}
    if wantIds or wantWorld then
      local ev=WorldTour.visibleEvents and WorldTour.visibleEvents()or{};for i=1,math.min(7,#ev)do local e=ev[i];local line=safeText(e.id,20).."  "..safeText(e.effectFamily,15);if wantWorld then line=line..string.format("  W %.0f,%.0f  L %.0f,%.0f",tonumber(e.worldX)or 0,tonumber(e.worldZ)or 0,tonumber(e.localX)or 0,tonumber(e.localZ)or 0)end;lines[#lines+1]=line end;if #ev>7 then lines[#lines+1]="+"..tostring(#ev-7).." MORE EVENTS"end
    end
    if wantBounds then
      local r=d.renderStats or{};local b=r.rigBounds;lines[#lines+1]="PRIMARY RIG  "..safeText(r.rigEventId,20);if b then lines[#lines+1]=string.format("LOCAL BOUNDS X %.0f..%.0f  Z %.0f..%.0f  R %.0f",tonumber(b.minX)or 0,tonumber(b.maxX)or 0,tonumber(b.minZ)or 0,tonumber(b.maxZ)or 0,tonumber(b.radius)or 0)else lines[#lines+1]="FIXTURE BOUNDS WAITING FOR RENDERER"end
      local re=d.rigEvent;if re then lines[#lines+1]=string.format("RIG WORLD %.0f,%.0f  ORIGIN %s",tonumber(re.worldX)or 0,tonumber(re.worldZ)or 0,safeText(re.originatingMap,16))end
    end
    local bw=math.min(sw-16,520);local bh=12+#lines*16;local x=8;local y=8;if mode~="off"and not wide then y=120 end;box(x,y,bw,bh,.82);for i,line in ipairs(lines)do text(line,x+8,y+5+(i-1)*16,.86)end
  end
  love.graphics.setColor(1,1,1,1)
end
return H
