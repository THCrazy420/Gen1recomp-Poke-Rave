-- Pass972: read-only, studio-clocked authored LASER preview domain.
-- Consumes exactly the player's editor source/camera, never resumes the world
-- DJ clock or creates a WorldTour event. The original first-solid tracer and
-- two-pass laser GPU shader remain sole optical authorities.
local V=...
local M=V.require('MusicMaker')
local Author=M.LightAuthor
if not Author and debug and debug.getinfo and loadfile then
 local dir=debug.getinfo(1,'S').source:match('^@(.+[/\\])[^/\\]+$')
 if dir then Author=assert(loadfile(dir..'LightShowAuthoring482.lua'))() end
end
local Clock=V.require('LightFxSourceClock971')
local Motion=V.require('LightFixtureMotion964')
local Intensity=V.require('LightCueAutomation961')
local Scene=V.require('Scene')
local P={VERSION='972-studio-isolated-optics',MAX_CUES=24}
local abs,min,max=math.abs,math.min,math.max
local function num(x,limit)
 local n=tonumber(x)
 if n and n==n and n~=math.huge and n~=-math.huge and abs(n)<=(limit or 8192) then return n end
end
local function isLaser(c)
 local v=tostring(c.type or''):lower()
 return v:find('laser',1,true)~=nil or v:find('beam',1,true)~=nil
end
local function currentMap()
 local ok,ow=pcall(Scene.overworld)
 if ok and type(ow)=='table' and type(ow.map)=='table' and ow.map.id then
  return tostring(ow.map.id)
 end
 return nil
end
-- `editor` is the exact in-memory studio screen, supplied by its live-camera
-- owner. A hidden/old editor, foreign transport, game pause, or stale project
-- cannot contribute a beam. No global singleton song source is modified.
function P.observe(editor,renderMap)
 local failure={eligible=false,status='STUDIO PREVIEW NOT ARMED',sourceOnly=false}
 if not(editor and editor._raveLiveCamera970 and editor.isOpaque==false
   and editor.screenId=='PokeRaveMusicMaker' and editor.lightStudioMode=='CAMERA'
   and editor.approvedTab=='LIGHTSHOW')then return nil,failure end
 if not(editor.game and editor.game.stack and type(editor.game.stack.top)=='function'
   and editor.game.stack:top()==editor)then
  return nil,{eligible=false,status='STUDIO OWNER CHANGED'} end
 local s=Scene.now
 local designer=editor.concert1175 and editor.concert1175.live
 local fromPause=designer and Scene.menuPauseAnchor529 and Scene.menuPauseAnchor529(editor.game)
 if not(type(s)=='table'and s.visible=='world'and (s.pauseMenu~=true or fromPause))then
  return nil,{eligible=false,status='LIVE OVERWORLD NOT PRESENT'} end
 local map=currentMap()
 if not map or map=='unknown' or (renderMap~=nil and tostring(renderMap)~=map)then
  return nil,{eligible=false,status='MAP OWNERSHIP NOT VERIFIED'} end
 local project=editor.project
 if not(project and type(project.id)=='string' and type(project.lightshow)=='table'
    and type(project.lightshow.cues)=='table')then
  return nil,{eligible=false,status='NO VALID EDITOR PROJECT'} end
 if editor.concert1175 then
  -- No project-owned beam can leak into an automatic Director comparison.
  local desk=editor.concert1175
  if not desk.live then return nil,failure end
  return V.require('DirectorScope1177').observe(editor,desk,map,Scene.overworld().map)
 end
 local t,clock=Clock.cursor(editor)
 if not num(t,360000)then return nil,{eligible=false,status='STUDIO SONG CLOCK UNAVAILABLE'} end
 local mode=editor.lightPreviewMode972 or'ALL'
 if mode~='ALL'and mode~='CUE'and mode~='OFF' then
  return nil,{eligible=false,status='INVALID OPTICAL PREVIEW MODE'} end
 local info={eligible=true,status='STUDIO CLOCK / REAL CONTACT PENDING',
   editor=editor,project=project,projectId=project.id,
   sourceSerial=num(project._changeSerial,1e9)or 0,
   time=t,clock=clock,mode=mode,map=map,authored=0,
   sourceOnly=false,hardwareSafetyCertified=false,rendererApproved=false}
 local grouping=editor.groupPreview482
 if grouping and grouping.projectId==project.id then info.previewGroupId=grouping.id end
 if mode=='OFF'then info.status='STUDIO AUTHORED BEAMS OFF';return {},info end
 local chosen
 if mode=='CUE'then
  local idx=num(editor.lightCueIndex,2048)
  chosen=idx and idx%1==0 and project.lightshow.cues[idx] or nil
  if not chosen then info.status='NO SELECTED CUE';return {},info end
  -- Pass973: selected-cue identity is part of the optical frame witness.
  -- CUE A and CUE B must never share an accepted GPU frame just because
  -- both were viewed in the same selector mode at the same transport time.
  if type(chosen.id)~='string' or chosen.id=='' then
   info.status='SELECTED CUE HAS NO ID';return {},info
  end
  info.previewCueId=chosen.id
 end
 local selectedMembers
 if grouping and grouping.projectId==project.id then
  selectedMembers={}
  for _,g in ipairs(project.lightshow.fixtureGroups or {})do
   if g.id==grouping.id then for _,fid in ipairs(g.members or {})do selectedMembers[fid]=true end;break end
  end
 end
 local beams={};local examined=0
 for _,logical in ipairs(project.lightshow.cues)do
  if #beams>=P.MAX_CUES then break end
  if (not chosen or logical==chosen) and type(logical)=='table' and
       logical.muted~=true and not logical.orphanedFixtureId and isLaser(logical) then
   -- Check the logical cue once before expanding a group on this frame.
   examined=examined+1
   local ok,start=pcall(M.secondsAtBar,project,tonumber(logical.bar))
   start=ok and num(start,360000) or nil
   local duration=num(logical.duration,600);local power=num(logical.amount,2)
   if start and duration and duration>.001 and power and power>=0
       and t>=start and t<start+duration and logical.anchorMode=='WORLD_FIXED' then
    local members=Author.expand(project.lightshow,logical)
    for i=1,members and #members or 1 do
     if #beams>=P.MAX_CUES then break end
     local cue=members and members[i] or logical
     if type(cue.fixtureId)=='string' and cue.fixtureId~='' and (not selectedMembers or selectedMembers[cue.fixtureId]) then
    local fixture=M.lightFixtureById(project,cue.fixtureId)
    if fixture and fixture.enabled==true and fixture.anchorMode=='WORLD_FIXED'
       and fixture.role=='laser_projector' and
       (fixture.mapId=='AUTO' or tostring(fixture.mapId)==map) then
     local x,y,z=num(fixture.x),num(fixture.y),num(fixture.z)
     local tx,ty,tz=num(fixture.targetX),num(fixture.targetY),num(fixture.targetZ)
     local angle,rng=num(fixture.beamAngle,80),num(fixture.range,512)
     local span=Author.span(cue)
     local phase=(t-start)/span
     local validIntensity=Intensity.validate(cue.intensityKeys)
     local dx,dy,dz,mix=Motion.evaluate(cue.fixtureMotionKeys,phase)
     if x and y and z and tx and ty and tz and angle and rng and angle>=1 and rng>=1
         and validIntensity and dx and dy and dz and (mix==nil or num(mix,1)) then
      local envelope=Intensity.evaluate(cue.intensityKeys,phase)
      local fadeIn=num(cue.fadeIn,600)or 0
      local fadeOut=num(cue.fadeOut,600)or 0
      local rise=fadeIn>0 and min(1,(t-start)/fadeIn)or 1
      local fall=fadeOut>0 and min(1,(start+span-t)/fadeOut)or 1
      local alpha=max(0,min(1,envelope*min(rise,fall)))
      -- Non-optical/malformed or dimmed-out cues never create an event.
      if alpha>.001 and power>.001 then
       local a,b=Author.colors(project.lightshow,cue)
       beams[#beams+1]={eventType='authored_cue',
        fixtureId=fixture.id,fixtureOpticalRole=fixture.role,
        effectFamily=tostring(cue.type),sourceCue=cue.id,
        sourceSong=project.id,originatingMap=map,anchorMode='WORLD_FIXED',
        anchorLocalX=x,anchorLocalZ=z,localX=x,localY=y,localZ=z,
        fixturePanTargetX=tx+dx,fixturePanTargetY=ty+dy,
        fixturePanTargetZ=tz+dz,fixtureBeamAngle=angle,fixtureRange=rng,
        intensity=power,alpha=alpha,lodScale=1,age=t-start,
        paletteA=a,paletteB=b,paletteMix=mix,
        fixtureMotionSampled=cue.fixtureMotionKeys~=nil,
        studioPreview972=true}
      end
     end
    end
   end
  end
 end end end
 info.authored=#beams;info.examined=examined
 info.status=#beams>0 and'STUDIO CUE EVENTS / REAL RAY CONTACT PENDING'
   or 'NO ACTIVE QUALIFIED LASER BEAMS'
 return beams,info
end
function P.cycle(sc)
 if not sc then return false,'NO EDITOR' end
 local old=sc.lightPreviewMode972 or'ALL'
 local modes={ALL='CUE',CUE='OFF',OFF='ALL'}
 local nextMode=modes[old]
 if not nextMode then return false,'INVALID OPTICAL MODE' end
 sc.lightPreviewMode972=nextMode
 -- Reset optical proof; a previous frame never certifies new A/B selection.
 sc._ravePreviewSwitchSerial972=(num(sc._raveLastOpticalSerial972,1e9)or 0)
 return true,nextMode
end
return P
