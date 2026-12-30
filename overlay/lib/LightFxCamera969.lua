-- Pass969: Light FX camera views use the real host voxel camera, never a
-- diagram, a second lighting simulation, or camera-parented fixtures.
-- PLAYER is always the default: it preserves the player's current FPV,
-- third-person, or original perspective (including live yaw/pitch).
-- Other modes are temporary viewer-only offsets during real-world rehearsal.
local V=...
local C={VIEWS={'PLAYER','FPV','ANGLE35','LOOKUP','LOOKDOWN','LEFT','RIGHT','BACK','LOW','HIGH','OVERHEAD','APPROACH'},
        lastFrame=nil,editor=nil}
local VIEW={}
for _,id in ipairs(C.VIEWS) do VIEW[id]=true end
local sin,cos,atan,pi,sqrt=math.sin,math.cos,math.atan,math.pi,math.sqrt
local function norm(vx,vy,vz)
 local l=sqrt(vx*vx+vy*vy+vz*vz)
 if not(l>1e-6 and l<1e8)then return nil end
 return vx/l,vy/l,vz/l,l
end
local function finite(x)
 return type(x)=='number' and x==x and x>-1e8 and x<1e8
end
local function copy(v)
 if type(v)~='table'then return nil end
 local x,y,z=tonumber(v[1]),tonumber(v[2]),tonumber(v[3])
 if not(finite(x)and finite(y)and finite(z))then return nil end
 return {x,y,z}
end
local function source()
 local ok,D=pcall(V.require,'DramalessAtmos')
 if not ok or type(D)~='table'then return nil end
 local v=D.voxel3d and D.voxel3d() or D._Voxel3D
 return type(v)=='table'and v or nil
end
-- Studio authored light preview never replaces the World Rehearsal session.
-- Its only side effect is an opt-in pointer to the current in-memory editor;
-- no WorldTour source, transport, fixture, or project field is modified.
local function opticalRenderer()
 local ok,D=pcall(V.require,'DramalessAtmos')
 return ok and type(D)=='table' and type(D._cin)=='table' and D._cin or nil
end
-- Fetch the *current* world ownership only for validating paired evidence.
-- The renderer's map receipt comes from the frame-time preview source, not
-- this later UI read. Changes during a warp must never look like beam motion.
local function currentMapId()
 local ok,Scene=pcall(V.require,'Scene')
 if not(ok and Scene and type(Scene.overworld)=='function')then return nil end
 local yes,world=pcall(Scene.overworld)
 local map=yes and type(world)=='table' and world.map or nil
 local id=type(map)=='table' and (map.id or map.mapId or map.name) or map
 if id==nil then return nil end
 return tostring(id)
end
local function unbindPreview(sc)
 local C=opticalRenderer()
 if C and type(C._raveStudioPreview972)=='table'
    and C._raveStudioPreview972.editor==sc then
  C._raveStudioPreview972=nil
 end
end
local function bindPreview(sc)
 local C=opticalRenderer()
 if not C then return false end
 if not sc._raveLiveStartOpticalSerial972 then
  sc._raveLiveStartOpticalSerial972=tonumber(C._raveAuthoredFixtureAuditSerial967)or 0
 end
 C._raveStudioPreview972={editor=sc}
 return true
end
function C.currentPlayerMode()
 local ok,S=pcall(V.require,'Settings')
 if not(ok and type(S)=='table'and type(S.cameraPresentationMode)=='function')then return 'unknown' end
 local yes,mode=pcall(S.cameraPresentationMode)
 if yes and (mode=='fpv'or mode=='thirdperson'or mode=='topdown')then return mode end
 return 'unknown'
end
-- Record native player viewpoints only while the user is actively walking in
-- the overworld. The route is bounded, session-local and never moves the player.
function C.beginWalk(sc,time)
 local map=currentMapId()
 if not(sc.project and sc.game and map and finite(time)) then return false,'Open the project on its world map' end
 local attached,msg=C.attach();if not attached then return false,msg end
 C.walk482={project=sc.project.id,game=sc.game,map=map,mode=C.currentPlayerMode(),time=time,poses={},recording=true}
 return true,'Close Studio, walk, reopen Program / Review walk'
end
function C.walkFor(sc)
 local q=C.walk482
 if q and sc and sc.project and q.project==sc.project.id and q.map==currentMapId() and q.mode==C.currentPlayerMode() then return q end
end
local function sampleWalk(route,host)
 local game=route.game;local top=game and game.stack and game.stack:top()
 -- Gen2 keeps its playable base overworld outside the overlay stack.
 local Scene=V.require('Scene');local now=Scene.now
 if top and not top.isOverworld then return end
 if not (now and now.visible=='world' and not now.pauseMenu and not now.uiOverlay) then return end
 if route.map~=currentMapId() or route.mode~=C.currentPlayerMode() then route.recording=false;return end
 local w=Scene.overworld();local p=w and w.player
 local x=p and tonumber(p.px or p.x);local z=p and tonumber(p.py or p.y)
 if not(finite(x) and finite(z)) then return end
 local poses=route.poses;local prev=poses[#poses]
 if prev and (x-prev.x)^2+(z-prev.z)^2<4 then return end
 local eye,focus=copy(host.eye),copy(host.focus)
 if not(eye and focus) then return end
 local candidate=host.atmosphereCameraCandidate
 poses[#poses+1]={x=x,z=z,eye=eye,focus=focus,up=copy(type(candidate)=='table' and candidate.up) or copy(host.camera and host.camera.up) or {0,1,0}}
 if #poses>=24 then route.recording=false end
end
function C.valid(view)return VIEW[view]==true end
function C.select(sc,view)
 if not(sc and C.valid(view))then return false,'INVALID CAMERA VIEW'end
 -- Never label an already-live third-person camera FPV. That view MUST be
 -- selected in the actual game before studio use; unlike angle offsets it
 -- cannot be manufactured by the editor's projection override.
 if view=='FPV' and sc._raveLiveCamera970 and C.currentPlayerMode()~='fpv' then
  return false,'SWITCH THE GAME CAMERA TO FPV FIRST'
 end
 if view=='APPROACH' then
  local route=C.walkFor(sc)
  if not(route and #route.poses>=2) then return false,'Record a walk on this map first' end
  route.recording=false
  sc.walkPose482=sc.lightCameraView==view and ((sc.walkPose482 or 1)%#route.poses+1) or 1
 end
 sc.lightCameraView=view -- UI preference only; never serialize it into the song.
 if sc._raveLiveCamera970 then
  -- A camera button invalidates the frame proof. Never show a frame
  -- acquired under the previous angle with the new angle's label.
  local ok,Bridge=pcall(V.require,'VoxelAtmosBridge')
  local d=ok and Bridge and Bridge.diagnostics and Bridge.diagnostics()or{}
  sc._raveLiveStartSerial970=tonumber(d.endScenes)or 0
  sc._raveLiveStartOpticalSerial972=nil
  sc._ravePreviewSwitchSerial972=tonumber(sc._raveLastOpticalSerial972)or 0
  sc._ravePreviewDemandSerial973=tonumber(sc._raveLastOpticalSerial972)or 0
  sc.cameraAppliedView=nil
  sc._raveProjectionPose979=nil
 end
 return true,view
end
function C.status(sc)
 local view=sc and sc.lightCameraView or'PLAYER'
 if not C.valid(view)then view='PLAYER'end
 return {view=view,playerMode=C.currentPlayerMode(),frame=C.lastFrame}
end
-- A camera pose is a temporary VIEW ONLY. All ray/contact source world positions
-- and the 7 Directors continue using the original world/song clocks.
function C.derive(base,view,session)
 if not C.valid(view)then return nil,'INVALID CAMERA VIEW'end
 if view=='PLAYER'then return nil,'INHERIT PLAYER CAMERA'end
 if type(base)~='table'then return nil,'LIVE HOST CAMERA UNAVAILABLE'end
 if view=='APPROACH' then
  local route=C.walkFor(session);local point=route and route.poses[session.walkPose482 or 1]
  if not point then return nil,'Walking viewpoint unavailable for this map' end
  local pose={};for k,v in pairs(base)do pose[k]=v end
  pose.eye,pose.focus,pose.up=copy(point.eye),copy(point.focus),copy(point.up)
  pose._raveCameraView969=view;return pose
 end
 local eye,focus=copy(base.eye),copy(base.focus)
 if not(eye and focus)then return nil,'LIVE HOST CAMERA UNAVAILABLE'end
 local fx,fy,fz,dist=norm(focus[1]-eye[1],focus[2]-eye[2],focus[3]-eye[3])
 if not fx then return nil,'INVALID HOST CAMERA'end
 if view=='FPV'then -- No fake conversion from a top-down/3rd camera.
  return nil,'FPV FOLLOWS LIVE PLAYER CAMERA; SELECT FPV IN GAME'
 end
 local hx,hz=fx,fz;local hl=sqrt(hx*hx+hz*hz)
 if hl<1e-5 then hx,hz=0,1 else hx,hz=hx/hl,hz/hl end
 local heading=atan(hx,hz);local pitch=atan(fy,math.max(1e-6,hl))
 local yawAdd,pitchOverride=0,nil
 if view=='LEFT'then yawAdd=-pi/2
 elseif view=='RIGHT'then yawAdd=pi/2
 elseif view=='BACK'then yawAdd=pi
 elseif view=='LOOKUP'then pitchOverride=math.min(pi*.45,pitch+pi/4)
 elseif view=='LOOKDOWN'then pitchOverride=math.max(-pi*.45,pitch-pi/4)
 elseif view=='ANGLE35'then pitchOverride=-pi*35/180
 elseif view=='OVERHEAD'then pitchOverride=-pi*75/180
 elseif view=='LOW'then eye[2]=eye[2]-math.min(12,dist*.3)
 elseif view=='HIGH'then eye[2]=eye[2]+math.min(18,dist*.45)end
 if view=='OVERHEAD' then eye[2]=eye[2]+math.min(28,dist*.7) end
 local yaw=heading+yawAdd;pitch=pitchOverride or pitch
 local cp=cos(pitch);local x,y,z=sin(yaw)*cp,sin(pitch),cos(yaw)*cp
 local pose={};for k,v in pairs(base)do pose[k]=v end
 pose.eye=eye;pose.focus={eye[1]+x*dist,eye[2]+y*dist,eye[3]+z*dist}
 pose.up=copy(base.up)or{0,1,0}
 pose._raveCameraView969=view
 return pose
end
-- This is the effective camera used by the real host viewProjection call.
-- Recorded only in memory; project edits, 7 Directors and fixture coordinates
-- remain untouched. The scene serial ties it to an endScene generation.
local function markRenderedPose(session,host,pose,view)
 if not(session and type(pose)=='table')then return end
 local eye,focus=copy(pose.eye),copy(pose.focus)
 if not(eye and focus)then return end
 local ok,Bridge=pcall(V.require,'VoxelAtmosBridge')
 local d=ok and Bridge and type(Bridge.diagnostics)=='function' and Bridge.diagnostics() or nil
 local sceneBase=tonumber(d and d.endScenes)
 if not(finite(sceneBase) and sceneBase%1==0 and sceneBase>=0)then return end
 session._raveProjectionPose979={beforeScene=sceneBase,
  cameraPose={eye[1],eye[2],eye[3],focus[1],focus[2],focus[3]},
  view=view,playerMode=C.currentPlayerMode()}
end
-- Host viewProjection uses Voxel3D.camera during the actual world rendering
-- pass. Swap only for this one call, then restore the original pointer, even
-- on failure. No scene/player/fixture matrices or project data are mutated.
function C.attach(worldRehearsal)
 -- Pass981: the live editor installs the camera hook before its caller can
 -- provide World Rehearsal. Keep the session owner dynamically updateable:
 -- the first nil attachment must never permanently capture nil in a closure.
 if type(worldRehearsal)=='table' then C.worldRehearsal=worldRehearsal end
 local host=source()
 if not(host and type(host.viewProjection)=='function')then return false,'3D HOST CAMERA UNAVAILABLE'end
 if host._raveCameraViewWrapper969 and host.viewProjection==host._raveCameraViewInstalled969 then return true end
 local original=host.viewProjection
 host.viewProjection=function(...)
  local owner=C.worldRehearsal
  local session=owner and owner.activeSession
  -- The explicitly armed editor uses the SAME host camera projection. The
  -- main DAW never changes the camera unless its live 3D viewer is armed.
  if not session and C.editor and C.editor._raveLiveCamera970 then
   session=C.editor
  end
  local view=session and (session==C.editor and session.lightCameraView or session.cameraView or session.lightCameraView) or'PLAYER'
  local sceneOK=false
  if session then
   local ok,Scene=pcall(V.require,'Scene')
   sceneOK=ok and type(Scene)=='table' and type(Scene.now)=='table'
      and Scene.now.visible=='world' and (Scene.now.pauseMenu~=true or
       (session==C.editor and session.concert1175 and session.concert1175.live and
        Scene.menuPauseAnchor529 and Scene.menuPauseAnchor529(session.game)))
  end
  if session and view=='FPV' and C.currentPlayerMode()~='fpv' then
   session.cameraReason='SELECT FPV IN GAME; NEVER SYNTHESIZE FPV'
   return original(...)
  end
  -- Pass986: Voxel3D.camera is legitimately NIL for the ordinary orbit
  -- (original/15/35/etc.). Its *actual renderer-computed* eye/focus become
  -- available only AFTER viewProjection returns. Capturing before it returns
  -- silently labels all original/angle screenshots as unverified. The
  -- projection function remains the sole authority for the camera.
  local function pack(...)return{n=select('#',...),...}end
  local function originalResult(...)return pack(pcall(original,...))end
  local function unpackResult(r)return (table.unpack or unpack)(r,2,r.n)end
  local function rendererPose(fallback)
   local eye,focus=copy(host.eye),copy(host.focus)
   if eye and focus then return {eye=eye,focus=focus}end
   return fallback
  end
  local route=C.walk482
  if not session and route and route.recording then
   local results=originalResult(...)
   if not results[1] then error(results[2],0) end
   sampleWalk(route,host);return unpackResult(results)
  end
  if not(sceneOK and view~='PLAYER' and view~='FPV' and C.valid(view))then
   if not(sceneOK and (view=='PLAYER' or view=='FPV'))then return original(...)end
   local results=originalResult(...)
   if not results[1]then error(results[2],0)end
   -- Both placed FPV and default orbit publish the exact world eye/focus
   -- used to compute the native host perspective matrix.
   markRenderedPose(session,host,rendererPose(host.camera),view)
   return unpackResult(results)
  end
  local old=host.camera
  if type(old)=='table' and
      (old.stereo==true or old.eyeIndex~=nil or old.view or old.proj)then
   session.cameraReason='EXPLICIT HOST CAMERA REQUIRED';return original(...)
  end
  local base=old
  if type(base)~='table' then
   -- Pass987: a temporary alternate view can be based on the REAL orbit
   -- pose, but only if the same frame's host projection just computed it.
   -- This is two matrix calculations, NOT two world draws or audio ticks.
   local baseline=originalResult(...)
   if not baseline[1]then error(baseline[2],0)end
   base={eye=copy(host.eye),focus=copy(host.focus)}
   if not(base.eye and base.focus)then
    session.cameraReason='HOST ORBIT EYE/FOCUS UNAVAILABLE'
    return unpackResult(baseline)
   end
  end
  local derived,why=C.derive(base,view,session)
  if not derived then session.cameraReason=why;return original(...)end
  host.camera=derived
  local results=originalResult(...)
  host.camera=old
  if not results[1]then
   session.cameraAppliedView=nil
   session.cameraReason='HOST CAMERA PROJECTION FAILED'
   error(results[2],0)
  end
  markRenderedPose(session,host,rendererPose(derived),view)
  session.cameraReason='REAL HOST VIEW';session.cameraAppliedView=view
  return (table.unpack or unpack)(results,2,results.n)
 end
 host._raveCameraViewWrapper969=original
 host._raveCameraViewInstalled969=host.viewProjection
 return true
end
-- Capture an actual completed renderer buffer when returning from live world
-- rehearsal. A frozen frame is labelled FROZEN, never treated as a live editor
-- renderer. The image is NOT saved in a player's project.
function C.captureFrame(session,ready)
 C.lastFrame=nil
 if not(session and ready)then return nil,'NO QUALIFIED 3D WORLD FRAME'end
 local host=source()
 local g=love and love.graphics
 if not(host and type(host.canvas)=='function' and g and type(g.newImage)=='function')then
  return nil,'RENDERER FRAME READBACK UNAVAILABLE'
 end
 local ok,canvas=pcall(host.canvas)
 if not(ok and canvas and type(canvas.newImageData)=='function')then return nil,'3D FRAMEBUFFER UNAVAILABLE'end
 local width,height=0,0
 if type(canvas.getDimensions)=='function'then local yes,w,h=pcall(canvas.getDimensions,canvas);if yes then width,height=tonumber(w)or 0,tonumber(h)or 0 end end
 if width<64 or height<64 or width>4096 or height>4096 then return nil,'INVALID RENDERER FRAME SIZE'end
 local good,data=pcall(canvas.newImageData,canvas)
 if not(good and data)then return nil,'FRAMEBUFFER READBACK FAILED'end
 local made,img=pcall(g.newImage,data)
 if not(made and img)then return nil,'FROZEN FRAME TEXTURE FAILED'end
 C.lastFrame={image=img,projectId=session.projectId,cueId=session.cueId,
  view=session.cameraView or'PLAYER',playerMode=session.playerCameraMode,
  sourceSerial=session.projectSerial,map=session.map,width=width,height=height,
  live=false,originalRenderer=true}
 return C.lastFrame
end
-- Pass975: opt-in A/B snapshots of real, completed host optical frames.
-- A snapshot is acquired ONLY after the normal liveFrameFor() provenance
-- checks pass. This is a one-shot CPU readback on a user click, not a second
-- renderer or a per-frame transfer. The pixels and metadata remain in RAM;
-- nothing gets written to project storage or the world show.
local function clearAB(sc)
 local ab=sc and sc._raveCompare975
 if type(ab)=='table' then
  for _,slot in ipairs({'A','B'}) do
   local item=ab[slot]
   if item and item.image and type(item.image.release)=='function' then
    pcall(item.image.release,item.image)
   end
  end
 end
 if sc then sc._raveCompare975=nil;sc._raveCompareView975=nil;sc._raveCompareFixture990=nil end
end
C.clearComparison=clearAB
function C.comparisonFrame(sc)
 local slot=sc and sc._raveCompareView975
 if slot~='A' and slot~='B' then return nil,'LIVE' end
 local item=sc._raveCompare975 and sc._raveCompare975[slot]
 if not(item and item.image and sc.project and sc.project.id==item.projectId) then
  return nil,'NO STORED '..slot..' FRAME'
 end
 return item, 'FROZEN ORIGINAL HOST FRAME '..slot
end
function C.cycleComparison(sc)
 if not(sc and sc._raveLiveCamera970 and C.editor==sc)then return false,'LIVE 3D REQUIRED' end
 local sequence={'LIVE','A','B'}
 local current=sc._raveCompareView975 or'LIVE'
 local i=1
 for j,v in ipairs(sequence)do if v==current then i=j;break end end
 for j=1,3 do
  local next=sequence[((i+j-1)%3)+1]
  if next=='LIVE' or (sc._raveCompare975 and sc._raveCompare975[next])then
   sc._raveCompareView975=next
   return true,'DISPLAY '..next..(next=='LIVE' and ' / REAL TIME' or ' / FROZEN CAPTURE')
  end
 end
 return false,'NO STORED FRAMES'
end
function C.captureComparison(sc,slot)
 if slot~='A' and slot~='B' then return false,'INVALID COMPARISON SLOT' end
 if not(sc and sc._raveLiveCamera970 and C.editor==sc and sc.isOpaque==false)
 then return false,'LIVE LIGHT FX REQUIRED' end
 local frame,why=C.liveFrameFor(sc)
 if not(frame and frame.live and frame.originalRenderer and frame.pairedStudioScene974
    and type(frame.previewTime)=='number' and finite(frame.previewTime)
    and type(frame.opticalSerial)=='number' and frame.opticalSerial>0
    and frame.image and type(frame.image.newImageData)=='function')then
  return false,'WAIT FOR PAIRED OPTICAL SCENE / '..tostring(why)
 end
 -- Pass984: each capture allocates a CPU readback plus a retained GPU
 -- texture. A very large Canvas can exceed mobile graphics budgets when A
 -- and B are resident simultaneously. Refuse over-budget captures before
 -- any allocation; the continuous LIVE host scene remains unaffected.
 if not(finite(frame.width) and finite(frame.height) and
    frame.width>=64 and frame.height>=64 and
    frame.width*frame.height<=8847360)then
  return false,'A/B FRAME TOO LARGE FOR SAFE SNAPSHOT / REDUCE 3D RESOLUTION'
 end
 -- Pass984: reject a world change BEFORE allocating CPU readback and GPU
 -- texture. This also keeps the previously saved A/B texture undisturbed.
 local project=sc.project
 local currentMap=currentMapId()
 local mapId=type(frame.previewMap)=='string' and frame.previewMap or currentMap
 if frame.previewMap and (not currentMap or frame.previewMap~=currentMap)then
  return false,'MAP MOVED SINCE OPTICAL FRAME / CAPTURE AGAIN'
 end
 local g=love and love.graphics
 if not(g and type(g.newImage)=='function')then return false,'NATIVE IMAGE COPY UNAVAILABLE' end
 local good,data=pcall(frame.image.newImageData,frame.image)
 if not(good and data)then return false,'FRAME READBACK FAILED' end
 local made,img=pcall(g.newImage,data)
 if not(made and img)then return false,'NATIVE TEXTURE COPY FAILED' end
 local cues=project and project.lightshow and project.lightshow.cues
 local cue=type(cues)=='table' and cues[tonumber(sc.lightCueIndex) or 1]
 local snapshot={image=img,width=frame.width,height=frame.height,view=frame.view,
  live=false,originalRenderer=true,pairedStudioScene974=true,previewGroupId=frame.previewGroupId,
  projectId=project.id,sourceSerial=tonumber(project._changeSerial)or 0,walkPose=frame.view=='APPROACH' and sc.walkPose482 or nil,
  mapId=mapId,frameMapVerified=type(frame.previewMap)=='string',
  cueId=frame.previewCueId,selectedCueId=cue and cue.id,
  mode=frame.previewMode,playerMode=C.currentPlayerMode(),
  sceneSerial=frame.serial,opticalSerial=frame.opticalSerial,time=frame.previewTime,
  fixtureId=frame.firstFixtureId,aimX=frame.firstAimX,aimY=frame.firstAimY,
  aimZ=frame.firstAimZ,hitX=frame.firstHitX,hitY=frame.firstHitY,hitZ=frame.firstHitZ,
  colorMix=frame.firstPaletteMix,contacts=frame.previewContacts,
  gpuDrawn=frame.gpuDrawn,submitted=frame.previewSubmitted,
  source='ORIGINAL HOST CANVAS / MANUAL READBACK'}
 -- Pass992: the frame-time scene receipt is already primitive-copy-sealed.
 -- The A/B still receives its OWN copy, so a later scene, capture or UI
 -- selection cannot change the frozen record. Never write it to a song.
 if type(frame.previewBeamWitnesses)=='table' and #frame.previewBeamWitnesses<=24 then
  snapshot.beamWitnesses={}
  for i,b in ipairs(frame.previewBeamWitnesses)do
   local w={}
   for k,v in pairs(b)do
    if type(v)=='string' or type(v)=='number' or type(v)=='boolean' then w[k]=v end
   end
   snapshot.beamWitnesses[i]=w
  end
 end
 -- Pass979: renderer-time projection witness is authoritative. For
 -- historical test hosts without that hook we retain capture-time pose only,
 -- explicitly labelled as not render-proven in the final comparison.
 local projection=type(frame.renderedPose)=='table' and frame.renderedPose
 if projection then
  snapshot.cameraPose={}
  for i=1,6 do snapshot.cameraPose[i]=projection[i] end
  snapshot.renderPoseVerified=true
 else
  local host=source();local camera=host and host.camera
  local eye=camera and copy(camera.eye);local focus=camera and copy(camera.focus)
  if eye and focus then snapshot.cameraPose={eye[1],eye[2],eye[3],focus[1],focus[2],focus[3]} end
  snapshot.renderPoseVerified=false
 end
 -- Diagnostic only: compare a bounded grid of *whole-frame* native pixels.
 -- Clouds and other scene changes can contribute; this never certifies a
 -- beam's visible pixels or substitutes for human FPV artistic review.
 if type(data.getPixel)=='function' then
  local samples={};local width,height=frame.width,frame.height
  local okPixels=true
  for iy=0,23 do
   for ix=0,39 do
    local sx=math.min(width-1,math.floor((ix+.5)*width/40))
    local sy=math.min(height-1,math.floor((iy+.5)*height/24))
    local ok,r,g,b=pcall(data.getPixel,data,sx,sy)
    if not(ok and finite(r)and finite(g)and finite(b))then okPixels=false;break end
    samples[#samples+1]={r,g,b}
   end
   if not okPixels then break end
  end
  if okPixels and #samples==960 then snapshot.pixelSamples=samples end
 end
 if not sc._raveCompare975 then sc._raveCompare975={} end
 local previous=sc._raveCompare975[slot]
 sc._raveCompare975[slot]=snapshot
 if previous and previous.image and type(previous.image.release)=='function' then
  pcall(previous.image.release,previous.image)
 end
 return true,string.format('CAPTURE %s / %.2fs / SCENE %d / %s',
  slot,snapshot.time,snapshot.sceneSerial,snapshot.gpuDrawn and'GPU BEAM DRAWN'or'BEAM NOT DRAWN')
end
-- Pass992: deterministic overlap-aware fixture pairing. The original
-- single-emitter receipt silently compared whichever row happened to be
-- FIRST. Two overlapping cues can reorder rows, so never infer that the
-- first item at time A is the same light as the first item at time B.
local function findWitnesses(a,b,id)
 local wa,wb={},{}
 for _,x in ipairs(a)do if x.fixtureId==id then wa[#wa+1]=x end end
 for _,x in ipairs(b)do if x.fixtureId==id then wb[#wb+1]=x end end
 if #wa==0 or #wb==0 then return nil end
 -- Prefer identical source cue in both snapshots: only that pair may
 -- plausibly represent one moving cue across time. Otherwise this is a
 -- fixture-level musical cue transition, not one continuous motor path.
 for _,x in ipairs(wa)do
  for _,y in ipairs(wb)do
   if x.sourceCue==y.sourceCue then
    return {fixtureId=id,a=x,b=y,transition=false}
   end
  end
 end
 return {fixtureId=id,a=wa[1],b=wb[1],transition=true}
end
function C.comparisonBeamChoices(sc)
 local ab=sc and sc._raveCompare975
 local a,b=ab and ab.A,ab and ab.B
 if not(a and b and type(a.beamWitnesses)=='table' and
    type(b.beamWitnesses)=='table')then return {} end
 local hasA,hasB={},{}
 for _,w in ipairs(a.beamWitnesses)do
  if type(w.fixtureId)=='string' then hasA[w.fixtureId]=true end
 end
 for _,w in ipairs(b.beamWitnesses)do
  if type(w.fixtureId)=='string' then hasB[w.fixtureId]=true end
 end
 local choice={}
 for id in pairs(hasA)do if hasB[id] then choice[#choice+1]=id end end
 table.sort(choice)
 return choice
end
local function selectedPair(sc)
 local options=C.comparisonBeamChoices(sc)
 if #options==0 then return nil,'NO COMMON SUBMITTED FIXTURE IN BOTH FRAMES' end
 local focus=sc._raveCompareFixture990 or options[1]
 local present=false
 for _,id in ipairs(options)do if id==focus then present=true;break end end
 if not present then return nil,'SELECTED FIXTURE NO LONGER IN BOTH CAPTURES' end
 local ab=sc._raveCompare975
 local pair=findWitnesses(ab.A.beamWitnesses,ab.B.beamWitnesses,focus)
 if not pair then return nil,'NO COMMON SUBMITTED FIXTURE IN BOTH FRAMES' end
 pair.count=#options
 for i,id in ipairs(options)do if id==focus then pair.index=i;break end end
 return pair
end
function C.comparisonFocusLabel(sc)
 local options=C.comparisonBeamChoices(sc)
 if #options==0 then return 'NO PAIRED BEAMS' end
 local p,why=selectedPair(sc)
 if not p then return tostring(why) end
 return string.format('BEAM %d/%d / %s',p.index,p.count,p.fixtureId)
end
function C.cycleComparisonBeam(sc,direction)
 if not(sc and sc._raveLiveCamera970 and C.editor==sc)then
  return false,'ACTIVE LIGHT FX EDITOR REQUIRED' end
 local options=C.comparisonBeamChoices(sc)
 if #options<2 then return false,'CAPTURE MULTIPLE COMMON LASERS FIRST' end
 local previous=sc._raveCompareFixture990
 local idx=1
 for i,id in ipairs(options)do if id==previous then idx=i;break end end
 local step=direction==-1 and -1 or 1
 local nextIndex=((idx-1+step)%#options)+1
 sc._raveCompareFixture990=options[nextIndex] -- UI only; never project data.
 return true,C.comparisonFocusLabel(sc)
end
-- Pass976: Do not mistake a revision, map transfer, framebuffer resize or
-- repeated composite for time-evolving optics. The stills are kept for
-- historical inspection, but only same-source, same-pose scenes are compared.
function C.comparisonReceipt(sc,slot)
 local frame=sc and sc._raveCompare975 and sc._raveCompare975[slot]
 if (slot~='A' and slot~='B') or not frame then return tostring(slot)..': NO CAPTURE' end
 local pair=selectedPair(sc)
 local witness=type(pair)=='table' and (slot=='A' and pair.a or pair.b)
 local v=witness or frame
 local aim=(finite(v.aimX) and finite(v.aimY) and finite(v.aimZ)) and
   string.format('%.1f,%.1f,%.1f',v.aimX,v.aimY,v.aimZ) or 'UNKNOWN'
 local hit=(finite(v.hitX) and finite(v.hitY) and finite(v.hitZ)) and
   string.format('%.1f,%.1f,%.1f',v.hitX,v.hitY,v.hitZ) or 'UNVERIFIED'
 local mix=finite(v.colorMix) and
   string.format('%.0f%%',v.colorMix*100) or 'UNKNOWN'
 return string.format('%s %.2fs / AIM %s / COLOR %s / HIT %s',
    slot,tonumber(frame.time)or 0,aim,mix,hit)..
    (frame.beamWitnesses and (' / '..#frame.beamWitnesses..' MESH-EMITTED') or '')
end
-- Pass982/983: one shared compatibility gate controls both the headline and
-- the physical contact line. Distinct musical cues may be compared as a
-- transition when the first witnessed emitter stays the same, but they are
-- NEVER labelled as a single-cue motor move. Readback pixels alone are not
-- proof of a beam changing or of terrain contact.
function C.comparisonEligibility(sc)
 local ab=sc and sc._raveCompare975
 local a,b=ab and ab.A,ab and ab.B
 if not(a and b)then return false,'FPV FIRST / CAPTURE A AND B TO COMPARE' end
 if a.projectId~=b.projectId then return false,'A/B DIFFERENT PROJECTS / NOT DIRECTLY COMPARABLE' end
 if a.sourceSerial~=b.sourceSerial then return false,'A/B DIFFERENT SOURCE REVISIONS / NOT OPTICAL MOTION PROOF' end
 if not(sc.project and sc.project.id==a.projectId) or
    (tonumber(sc.project._changeSerial)or 0)~=a.sourceSerial then
  return false,'A/B SOURCE EDITED SINCE CAPTURE / HISTORICAL FRAMES'
 end
 if not(a.mapId and b.mapId)then return false,'A/B MAP ID UNAVAILABLE / VISUAL INSPECTION ONLY'end
 if a.mapId~=b.mapId then return false,'A/B DIFFERENT WORLD MAPS / NOT DIRECTLY COMPARABLE' end
 if a.width~=b.width or a.height~=b.height then
  return false,'A/B FRAME RESOLUTION CHANGED / NOT DIRECTLY COMPARABLE' end
 if a.view~=b.view or a.playerMode~=b.playerMode or a.mode~=b.mode or a.previewGroupId~=b.previewGroupId then
  return false,'A/B DIFFERENT CAMERA, CUE, OR FIXTURE / NOT DIRECTLY COMPARABLE' end
 -- Same first fixture is essential before computing a surface displacement.
 -- A transition to a different fixture can still be inspected as two stills.
 local beamPair=nil
 local structured=a.beamWitnesses~=nil or b.beamWitnesses~=nil
 if structured then
  if not(type(a.beamWitnesses)=='table' and type(b.beamWitnesses)=='table')then
   return false,'A/B MULTI-BEAM RENDERER WITNESS MISSING / SOURCE ONLY' end
  local pair,why=selectedPair(sc)
  if not pair then return false,why end
  beamPair=pair
 elseif a.fixtureId~=b.fixtureId then
  return false,'A/B DIFFERENT CAMERA, CUE, OR FIXTURE / NOT DIRECTLY COMPARABLE' end
 if a.sceneSerial==b.sceneSerial or a.opticalSerial==b.opticalSerial then
  return false,'A/B REPEATED SCENE OR OPTICS / CAPTURE A FRESH FRAME' end
 if not(finite(a.time) and finite(b.time)) or math.abs(a.time-b.time)<.001 then
  return false,'A/B SAME SONG TIME / CHOOSE A DIFFERENT PLAYHEAD' end
 local pa,pb=a.cameraPose,b.cameraPose
 if type(pa)~='table' or type(pb)~='table' then
  return false,'A/B CAMERA POSE UNAVAILABLE / VISUAL COMPARISON ONLY' end
 for i=1,6 do
  if not(finite(pa[i]) and finite(pb[i])) then
   return false,'A/B CAMERA POSE UNAVAILABLE / VISUAL COMPARISON ONLY' end
  if math.abs(pa[i]-pb[i])>0.002 then
   return false,'A/B PLAYER CAMERA MOVED / NOT A FIXED-VIEW COMPARISON' end
 end
 return true,(beamPair and beamPair.transition or (not beamPair and a.cueId~=b.cueId))
  and 'CUE TRANSITION / NOT SINGLE-CUE MOTOR PROOF' or 'SAME CUE',beamPair
end
-- A frozen cross-view pair answers a separate spatial question from a
-- moving cue. Keep the fixed-view motion proof and its gates independent.
function C.groupLabels(sc,host)
 local grouping=sc.groupPreview482
 if not(grouping and sc.project and grouping.projectId==sc.project.id and host) then return end
 local ls=sc.project.lightshow
 local group
 for _,row in ipairs(ls.fixtureGroups or {}) do if row.id==grouping.id then group=row;break end end
 if not group then return end
 local selected={};for _,id in ipairs(group.members) do selected[id]=true end
 local map=currentMapId();local marks={}
 local frustum=V.require('RaveViewCulling556').update(host,{},0)
 if not frustum.valid then return marks end
 for _,f in ipairs(ls.fixtures or {}) do
  if selected[f.id] and (f.mapId=='AUTO' or f.mapId==map) then
   local x,y,z=f.x-frustum.ex,f.y-frustum.ey,f.z-frustum.ez
   local depth=x*frustum.fx+y*frustum.fy+z*frustum.fz
   if depth>.001 then
    local sx=.5+.5*(x*frustum.rx+y*frustum.ry+z*frustum.rz)/(depth*frustum.tx)
    local sy=.5-.5*(x*frustum.ux+y*frustum.uy+z*frustum.uz)/(depth*frustum.ty)
    if sx>=0 and sx<=1 and sy>=0 and sy<=1 then marks[#marks+1]={x=sx,y=sy,name=f.name} end
   end
  end
 end
 return marks
end
function C.sameInstantEligibility(sc)
 local ab=sc and sc._raveCompare975
 local a,b=ab and ab.A,ab and ab.B
 if not(a and b and sc.project and a.projectId==sc.project.id and b.projectId==a.projectId
   and a.sourceSerial==(sc.project._changeSerial or 0) and b.sourceSerial==a.sourceSerial
   and a.mapId and a.mapId==b.mapId and a.width==b.width and a.height==b.height
   and a.mode==b.mode and a.cueId==b.cueId and a.previewGroupId==b.previewGroupId
   and finite(a.time) and finite(b.time) and math.abs(a.time-b.time)<.0005
   and (a.view~=b.view or (a.view=='APPROACH' and a.walkPose~=b.walkPose)) and a.sceneSerial~=b.sceneSerial and a.opticalSerial~=b.opticalSerial
   and a.frameMapVerified and b.frameMapVerified and a.renderPoseVerified and b.renderPoseVerified) then return false end
 local pa,pb=a.cameraPose,b.cameraPose
 if not(pa and pb) then return false end
 local changed=false
 for i=1,6 do if not(finite(pa[i]) and finite(pb[i])) then return false end;if math.abs(pa[i]-pb[i])>.002 then changed=true end end
 if not changed then return false end
 local function viewLabel(shot)
  local label=shot.view=='APPROACH' and ('WALK '..tostring(shot.walkPose or '?')) or shot.view
  local rows=sc.project.lightshow and sc.project.lightshow.cues or {}
  for _,cue in ipairs(rows) do
   if shot.mode=='CUE' and cue.id==shot.cueId and cue.viewIntent and cue.viewIntent[shot.view] then
    return label..(cue.viewIntent[shot.view]=='OFF_CAMERA' and ' (off-camera intended)' or ' (visibility intended)')
   end
  end
  return label
 end
 return true,string.format('SAME INSTANT %.3f s / %s + %s',a.time,viewLabel(a),viewLabel(b))
end
function C.viewComparisonEligibility(sc)
 local ok,kind=C.sameInstantEligibility(sc);if ok then return true,kind end
 return C.comparisonEligibility(sc)
end
function C.comparisonSummary(sc)
 local a=sc and sc._raveCompare975 and sc._raveCompare975.A
 local b=sc and sc._raveCompare975 and sc._raveCompare975.B
 local spatial,description=C.sameInstantEligibility(sc);if spatial then return description end
 local eligible,kind,pair=C.comparisonEligibility(sc)
 if not eligible then return kind end
 local aa,bb=pair and pair.a or a,pair and pair.b or b
 local changeText=''
 if a.pixelSamples and b.pixelSamples and #a.pixelSamples==#b.pixelSamples then
  local changed=0
  for i=1,#a.pixelSamples do
   local x,y=a.pixelSamples[i],b.pixelSamples[i]
   local diff=(math.abs(x[1]-y[1])+math.abs(x[2]-y[2])+math.abs(x[3]-y[3]))/3
   if diff>.055 then changed=changed+1 end
  end
  changeText=string.format(' / WHOLE-FRAME SAMPLES %.1f%% CHANGED (NOT BEAM PROOF)',
    changed*100/#a.pixelSamples)
 end
 local cameraWarning=(a.renderPoseVerified and b.renderPoseVerified) and '' or
  ' / CAMERA RENDER POSE UNVERIFIED (SOURCE ONLY)'
 local mapWarning=(a.frameMapVerified and b.frameMapVerified) and '' or
  ' / MAP STAMP NOT FRAME-PROVEN'
 local gpuWarning=(a.gpuDrawn and b.gpuDrawn) and '' or
  ' / GPU BEAM DRAW UNVERIFIED (SOURCE ONLY)'
 local cueWarning=kind~='SAME CUE' and (' / '..kind) or ''
 local focus=pair and (' / BEAM '..pair.index..'/'..pair.count..' / '..pair.fixtureId) or ''
 local batch=pair and ' / MESH ROWS (GPU BATCH ONLY, NOT PER-BEAM PIXELS)' or ''
 local function delta(k)
  if finite(aa[k]) and finite(bb[k])then return bb[k]-aa[k] end
 end
 local dx,dy,dz=delta('aimX'),delta('aimY'),delta('aimZ')
 local mix=delta('colorMix')
 if dx and dy and dz then
  local magnitude=math.sqrt(dx*dx+dy*dy+dz*dz)
  local detail=string.format(' / AIM XYZ Δ %+0.2f,%+0.2f,%+0.2f (3D %.2f)',
    dx,dy,dz,magnitude)
  if mix then detail=detail..string.format(' / COLOR %+0.1f%%',mix*100) end
  return string.format('A/B %.2fs → %.2fs / SOURCE Δ AIM X %+0.2f',a.time,b.time,dx)..
    detail..focus..batch..changeText..cameraWarning..mapWarning..gpuWarning..cueWarning
 end
 return string.format('A/B %.2fs → %.2fs / %d → %d CONTACTS (SOURCE ONLY)',
  a.time,b.time,a.contacts or 0,b.contacts or 0)..focus..batch..changeText..cameraWarning..mapWarning..gpuWarning..cueWarning
end
-- A second, compact line keeps XYZ surface movement visible even when
-- a small landscape screen truncates the long comparison summary.
function C.comparisonVectorDetail(sc)
 local ab=sc and sc._raveCompare975
 local a,b=ab and ab.A,ab and ab.B
 if not(a and b)then return 'CAPTURE BOTH SONG POSITIONS' end
 local eligible,why,pair=C.comparisonEligibility(sc)
 if not eligible then return 'VECTOR LOCKED / '..why end
 local aa,bb=pair and pair.a or a,pair and pair.b or b
 if not(a.frameMapVerified and b.frameMapVerified and
    a.renderPoseVerified and b.renderPoseVerified) then
  return 'VECTOR SOURCE ONLY / RENDER MAP OR CAMERA POSE UNVERIFIED' end
 if not(a.gpuDrawn and b.gpuDrawn) then
  return 'VECTOR SOURCE ONLY / BOTH GPU BEAM DRAWS NOT VERIFIED' end
 local function d(k)
  if finite(aa[k])and finite(bb[k])then return bb[k]-aa[k]end
 end
 local hx,hy,hz=d('hitX'),d('hitY'),d('hitZ')
 if not(hx and hy and hz)then return 'FIRST SURFACE HIT UNAVAILABLE / NO CONTACT CLAIM'end
 return string.format('HIT XYZ Δ %+0.1f,%+0.1f,%+0.1f / CONTACTS %d→%d / GPU %s→%s',
  hx,hy,hz,tonumber(a.contacts)or 0,tonumber(b.contacts)or 0,
  a.gpuDrawn and'YES'or'NO',b.gpuDrawn and'YES'or'NO')..
  (pair and (' / '..pair.fixtureId..' '..(pair.transition and 'CUE TRANSITION' or 'SAME CUE')) or '')
end
function C.frameFor(sc)
 local f=C.lastFrame;local p=sc and sc.project
 if not(f and p and f.projectId==p.id)then return nil,'NO RECORDED 3D FRAME'end
 if (tonumber(p._changeSerial)or 0)~=(tonumber(f.sourceSerial)or 0)then return nil,'SOURCE EDITED / REHEARSE AGAIN'end
 if (sc.lightCameraView or'PLAYER')~=f.view then return nil,'CAMERA VIEW CHANGED / REHEARSE AGAIN'end
 if sc.lightCueIndex and sc.project.lightshow and sc.project.lightshow.cues then
  local cue=sc.project.lightshow.cues[sc.lightCueIndex]
  if cue and f.cueId and f.cueId~=cue.id then return nil,'CUE CHANGED / REHEARSE AGAIN'end
 end
 return f,'FROZEN REAL GAME FRAME'
end
-- Pass970: a continuously updated REAL host canvas in the Light FX camera
-- page. There is no alternate shader, fake beam, remote texture or camera-owned
-- source. The compositor must have completed a fresh eligible world frame
-- after this editor view was enabled; otherwise we show WAIT, not LIVE.
function C.armLive(sc,yes)
 if not sc then return false,'STUDIO UNAVAILABLE' end
 if not yes then
  clearAB(sc)
  unbindPreview(sc)
  if C.editor==sc then C.editor=nil end
  sc.groupPreview482=nil;sc._raveLiveCamera970=nil;sc.isOpaque=true;sc._raveLiveStartSerial970=nil
  sc._raveLiveSourceSerial970=nil;sc._raveLiveStartOpticalSerial972=nil
  sc._ravePreviewSwitchSerial972=nil
  sc._ravePreviewDemandSerial973=nil
  sc._raveApprovedOptical973=nil
  sc.cameraAppliedView=nil
  sc._raveProjectionPose979=nil
  return true,'LIVE WORLD VIEW OFF'
 end
 if sc.keyboard or sc.wizard or sc.exitConfirm or sc.publishJob or
    sc.lightshowJob or sc.projectSwitchConfirm then
  return false,'FINISH STUDIO ACTION FIRST'
 end
 if not(sc.project and sc.screenId=='PokeRaveMusicMaker'
    and sc.game and sc.game.stack and sc.game.stack.top
    and sc.game.stack:top()==sc)then return false,'ACTIVE LIGHT FX EDITOR REQUIRED' end
 local ok,Scene=pcall(V.require,'Scene')
 local world=ok and Scene and Scene.overworld and Scene.overworld()
 if not(world and world.map)then return false,'OVERWORLD REQUIRED FOR LIVE CAMERA' end
 if (sc.lightCameraView or'PLAYER')=='FPV' and C.currentPlayerMode()~='fpv' then
  return false,'SET FPV IN THE GAME FIRST'
 end
 local Bridge=V.require('VoxelAtmosBridge')
 -- The editor is currently opaque, so presentation3d() may correctly be
 -- false until this viewer is armed. Check host capability, then demand a
 -- fresh eligible rendered 3D frame in liveFrameFor after opening.
 local host=source()
 if not(host and type(host.canvas)=='function'
    and type(host.viewProjection)=='function')then
  return false,'3D RENDERER UNAVAILABLE'
 end
 local d=Bridge.diagnostics and Bridge.diagnostics()or{}
 -- Pass977: the editor has no World Rehearsal session, so explicitly
 -- install the REAL host projection hook before exposing multi-angle buttons.
 -- Without this, selecting an angle could change only its UI label.
 local attached,attachWhy=C.attach()
 if not attached then return false,attachWhy end
 clearAB(sc)
 C.editor=sc
 sc._raveLiveCamera970=true;sc.isOpaque=false
 sc._raveLiveStartSerial970=tonumber(d.endScenes)or 0
 sc._raveLiveSourceSerial970=tonumber(sc.project._changeSerial)or 0
 sc._raveLiveStartOpticalSerial972=nil
 sc._ravePreviewSwitchSerial972=nil
 sc._ravePreviewDemandSerial973=nil
 sc._raveApprovedOptical973=nil
 sc.lightPreviewMode972=sc.lightPreviewMode972 or 'ALL'
 sc.cameraAppliedView=nil
 sc._raveProjectionPose979=nil
 C.lastFrame=nil
 bindPreview(sc)
 return true,'LIVE WORLD / STUDIO CUE OPTICS WAIT'
end
function C.liveFrameFor(sc)
 if not(sc and sc._raveLiveCamera970 and C.editor==sc and sc.isOpaque==false)then
  return nil,'LIVE 3D OFF'
 end
 if not(sc.game and sc.game.stack and sc.game.stack.top
      and sc.game.stack:top()==sc)then return nil,'STUDIO NOT ACTIVE' end
 -- Pass972 allows live edits without silently displaying old optics. Any
 -- change is rendered again from the live source BEFORE a frame qualifies.
 bindPreview(sc) -- optical host may still be initializing; camera-only fallback below
 local ok,Scene=pcall(V.require,'Scene')
 local fromPause=ok and Scene and sc.concert1175 and sc.concert1175.live and
     Scene.menuPauseAnchor529 and Scene.menuPauseAnchor529(sc.game)
 if not(ok and Scene and Scene.now and Scene.now.visible=='world'
     and (Scene.now.pauseMenu~=true or fromPause))then return nil,'REAL WORLD FRAME WAIT' end
 local Bridge=V.require('VoxelAtmosBridge')
 if not(Bridge and Bridge.presentation3d and Bridge.presentation3d())then
  return nil,'3D PRESENTATION NOT READY'
 end
 local d=Bridge.diagnostics and Bridge.diagnostics()or{}
 local serial=tonumber(d.endScenes)or 0
 if d.active~=true or d.lastSceneEligible~=true or d.lastDrawError
    or serial <= (tonumber(sc._raveLiveStartSerial970)or 0)then
  return nil,'FRESH 3D WORLD FRAME WAIT'
 end
 -- A fresh world Canvas alone does not mean a new authoring playhead/gesture
 -- was rendered. Inspect a separate per-composite-frame laser witness.
 local oc=opticalRenderer()
 -- Legacy host-only camera path still refuses dirty/stale published frames.
 -- Actual studio optics can accept edits ONLY with a fresh source+GPU witness.
 if not oc and (sc.project.dirty==true or
   (tonumber(sc.project._changeSerial)or 0)~=
      (tonumber(sc._raveLiveSourceSerial970)or 0)) then
  return nil,'PUBLISHED SOURCE CHANGED; REHEARSE AGAIN'
 end
 local q=oc and oc._raveAuthoredFixtureStats957
 -- The real bridge seals the optical witness only AFTER the exact host
 -- endScene finishes. Never pair the latest global laser stats with an
 -- unrelated or earlier Canvas. Legacy mocked bridges without the new
 -- contract retain the old test path; production bridge always has it.
 if type(Bridge.completedStudioOptics974)=='function' then
  local yes,paired=pcall(Bridge.completedStudioOptics974)
  if not(yes and type(paired)=='table')then
   return nil,'COMPLETED 3D SCENE / OPTICAL PAIR WAIT'
  end
  if paired.sceneSerial~=serial then
   return nil,'SCENE DOES NOT OWN THIS OPTICAL FRAME'
  end
  -- Pass978: a paired 3D scene retains the renderer-time world map.
  -- Comparing it with a UI-time map prevents accepting an old optical
  -- witness after a warp or changing overworld before the next draw.
  local renderMap=paired.previewMap
  local mapNow=currentMapId()
  if type(renderMap)=='string' and (not mapNow or renderMap~=mapNow)then
   return nil,'RENDER WORLD MAP CHANGED / NEW OPTICAL FRAME WAIT'
  end
  q=paired
 end
 local mode=sc.lightPreviewMode972 or 'ALL'
 local selectedCueId=nil
 if mode=='CUE' then
  local cues=sc.project.lightshow and sc.project.lightshow.cues
  local index=tonumber(sc.lightCueIndex)
  local selected=index and index%1==0 and type(cues)=='table' and cues[index]
  if type(selected)~='table' or type(selected.id)~='string' or selected.id=='' then
   return nil,'SELECT A VALID CUE FOR 3D REHEARSAL'
  end
  selectedCueId=selected.id
 end
 if (oc or type(Bridge.completedStudioOptics974)=='function') and not(q and q.previewEditor==sc and q.previewProjectId==sc.project.id
     and q.previewSourceSerial==(tonumber(sc.project._changeSerial)or 0)
     and q.previewMode==mode and q.previewCueId==selectedCueId
     and q.previewGroupId==(sc.groupPreview482 and sc.groupPreview482.projectId==sc.project.id and sc.groupPreview482.id or nil)
     and (not q.previewCameraView or
          q.previewCameraView==(sc.lightCameraView or 'PLAYER'))
     and type(q.frameSerial)=='number'
     and q.frameSerial>math.max(tonumber(sc._raveLiveStartOpticalSerial972)or 0,
       tonumber(sc._ravePreviewSwitchSerial972)or 0,
       tonumber(sc._ravePreviewDemandSerial973)or 0)) then
  return nil,'NEW STUDIO CUE OPTICS FRAME WAIT'
 end
 local t
 if oc then
  local Clock=V.require('LightFxSourceClock971')
  if sc.concert1175 and sc.concert1175.live then
   local live=sc.concert1175.live
   if not live.tag or live.tag~=q.previewClock then return nil,'DESIGNER FRAME WAIT' end
   t=live.time
  else t=Clock and Clock.cursor and Clock.cursor(sc) end
  local tolerance=sc.transport and sc.transport.state=='playing' and .20 or .002
  if not(finite(t) and finite(q.previewSongTime) and
    math.abs(t-q.previewSongTime)<=tolerance)then
   return nil,'SONG PLAYHEAD / OPTICS FRAME MISMATCH'
  end
  -- Pass973: a newly completed scene cannot borrow the previous scene's
  -- optical witness, even when stale stats metadata was rewritten to match
  -- this source time. After any source/cue/transport change, a NEW laser
  -- composite is mandatory; an old frame may only be reused unchanged.
  local prev=sc._raveApprovedOptical973
  if prev then
   if serial<prev.sceneSerial or q.frameSerial<prev.opticalSerial or
      (serial>prev.sceneSerial and q.frameSerial<=prev.opticalSerial) or
      (serial<=prev.sceneSerial and q.frameSerial>prev.opticalSerial) then
    -- A new authored-beam submission is not the same thing as a completed
    -- host framebuffer. Conversely a newly presented world scene cannot
    -- inherit an older optical composite. Require BOTH generations to move.
    return nil,'SCENE / OPTICAL COMPOSITE GENERATIONS NOT PAIRED'
   end
   if q.frameSerial<=prev.opticalSerial and
      (q.previewSourceSerial~=prev.sourceSerial or
       q.previewMode~=prev.mode or q.previewCueId~=prev.cueId or q.previewGroupId~=prev.groupId or
       q.previewClock~=prev.clock or
       math.abs(t-prev.time)>(sc.transport and sc.transport.state=='playing' and .04 or .002)) then
    return nil,'CUE OR PLAYHEAD CHANGED / NEW OPTICAL COMPOSITE WAIT'
   end
  end
 end
 local view=sc.lightCameraView or'PLAYER'
 if view=='FPV'and C.currentPlayerMode()~='fpv' then
  return nil,'SELECT ACTUAL FPV IN GAME'
 end
 if view~='PLAYER'and view~='FPV'and sc.cameraAppliedView~=view then
  return nil,'HOST CAMERA VIEW NOT APPLIED'
 end
 local poseStamp=sc._raveProjectionPose979
 local renderedPose=poseStamp and poseStamp.cameraPose
 if not(poseStamp and poseStamp.beforeScene+1==serial and
   poseStamp.view==view and poseStamp.playerMode==C.currentPlayerMode()) then
  renderedPose=nil
 end
 local host=source()
 local g=love and love.graphics
 if not(host and type(host.canvas)=='function'and g and type(g.draw)=='function')then
  return nil,'NATIVE 3D CANVAS UNAVAILABLE'
 end
 local yes,canvas=pcall(host.canvas)
 if not(yes and canvas and type(canvas.getDimensions)=='function')then
  return nil,'NATIVE 3D CANVAS WAIT'
 end
 local dims,w,h=pcall(canvas.getDimensions,canvas)
 if not(dims and finite(w)and finite(h)and w>=64 and h>=64
      and w<=4096 and h<=4096)then return nil,'INVALID 3D CANVAS' end
 -- Pass973: accept only after the real canvas and source proof passed.
 -- This is view/session-local metadata; it never touches the music project.
 if q then
  sc._raveApprovedOptical973={sceneSerial=serial,opticalSerial=q.frameSerial,
   sourceSerial=q.previewSourceSerial,mode=q.previewMode,cueId=q.previewCueId,groupId=q.previewGroupId,
   clock=q.previewClock,time=t,view=view}
 end
 -- A direct Canvas is intentionally not an image readback: the renderer owns
 -- and updates the actual pixels; no CPU texture readback at 60Hz.
 local optical= q and (q.gpuDrawn==true and 'GPU BEAM DRAWN' or
    ((tonumber(q.renderable)or 0)>0 and 'BEAM GPU NOT VERIFIED' or
     (q.reason or 'NO BEAM CONTACT'))) or 'OPTICS UNAVAILABLE'
 return {image=canvas,width=w,height=h,view=view,live=true,originalRenderer=true,
   serial=serial,pairedStudioScene974=type(Bridge.completedStudioOptics974)=='function' and q~=nil,
   previewTime=q and q.previewSongTime,previewOptics=optical,
   previewMode=q and q.previewMode,previewCueId=q and q.previewCueId,previewGroupId=q and q.previewGroupId,
   previewMap=q and q.previewMap,renderedPose=renderedPose,groupLabels=C.groupLabels(sc,host),
   previewContacts=q and (tonumber(q.renderable)or 0) or 0,
   opticalSerial=q and q.frameSerial, gpuDrawn=q and q.gpuDrawn==true,
   firstFixtureId=q and q.firstFixtureId,firstAimX=q and q.firstAimX,
   firstAimY=q and q.firstAimY,firstAimZ=q and q.firstAimZ,
   firstHitX=q and q.firstHitX,firstHitY=q and q.firstHitY,firstHitZ=q and q.firstHitZ,
   firstPaletteMix=q and q.firstPaletteMix,
   previewSubmitted=q and (tonumber(q.submitted)or 0) or 0,
   previewBeamWitnesses=q and q.beamWitnesses,
   source=q and 'REAL HOST STUDIO CUE CANVAS' or 'REAL HOST WORLD CANVAS'},
     q and ('LIVE STUDIO 3D / '..optical) or 'LIVE 3D WORLD / OPTICS NOT READY'
end
return C
