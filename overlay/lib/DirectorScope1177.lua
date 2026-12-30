-- Show Designer. Render an eight-head, four-rank sample through the existing
-- Studio compositor. No WorldTour lease, transport selection or saved fixture.
local V=...
local S=V.require('DirectorLaserStory556')
local P=V.require('DirectorProduction488')
local Attacks=V.require('DirectorRecordedAttacks486')
local Motor=V.require('DirectorWorldRayMotor615')
local View=V.require('RaveViewCulling556')
local Camera=V.require('LightFxCamera969')
local Settings=V.require('Settings')
local Custom=V.require('CustomMusic')
local Sync=V.require('DirectorSync1177')
local M={}
local min,max,abs=math.min,math.max,math.abs
function M.leave(sc,s)
 local l=s.live
 if not l then return end
 s.live=nil
 if sc._raveLiveCamera970 then Camera.armLive(sc,false) end
 sc.lightStudioMode=l.mode;sc.lightPreviewMode972=l.optics;sc.lightCameraView=l.view
 sc.groupPreview482=l.group
end
function M.open(sc,s)
 if not s.src or s.blind or not s.book then return false,'Start a loop first' end
 if sc._raveLiveCamera970 then return false,'Close the Light FX viewer first' end
 if Settings.get('raveEnabled')~='on' then return false,'Enable Rave Mode for 3D laser' end
 if (tonumber(Settings.get('raveLasers')) or 0)<=0 then return false,'Enable lasers for 3D preview' end
 local l={mode=sc.lightStudioMode,optics=sc.lightPreviewMode972,view=sc.lightCameraView,group=sc.groupPreview482}
 sc.lightCameraView='PLAYER'
 local ok,reason=Camera.armLive(sc,true)
 if not ok then sc.lightCameraView=l.view;return false,reason end
 sc.lightStudioMode='CAMERA';sc.lightPreviewMode972='ALL';sc.groupPreview482=nil
 s.live=l
 return true
end
local function compose(s,map,info,host,src,t,wall)
 local l=s.live
 local f=P.at(s.plan,t,l.get)
 if not f then return {},'Outside score' end
 local hit,env=Attacks.at(l.attacks,t)
 local frame={track=s.tr,serial=l.serial,time=t,directorProduction488=f,
  decoderQualified577=true,decoderAuthority576='source',directorSharedConductor=true,
  laserDirectorAuthority=true,raveEnabled=true,laserBusGate=1,directorSharedStage='groove',
  blackout=0,sourceImpactPlan487=l.attacks,sourceImpactDigest486=l.attacks and l.attacks.sha,
  sourceImpactTime486=hit and hit[1],sourceImpactKind486=hit and hit[2],
  sourceImpactEnvelope486=env,lightingDropRelease=env}
 P.consume(frame,l.get)
 local w={source=src,recording=s.tr.show or s.tr.file or s.tr.id,
  serial=l.serial,epoch=l.serial,wall=wall,t=t}
 l.camera=View.update(host,l.camera,0)
 local q,why=S.prepare(frame,t,l.get,'auto',map,map.id,nil,nil,0,l.serial,nil,l.camera,w)
 if not q then return {},tostring(why or f.blocked or 'Protected section') end
 local rows={}
 local st=q.stage
 l.geometry=st
 -- This bounded comparison grid stays fixed across artists. It never
 -- follows the camera or creates a fixture in the editor project.
 for i=0,7 do
  local side=i<4 and -1 or 1
  local sx=st.x+side*st.rx*(.22+.18*(i%4))
  local sz=st.z+st.rz*(i%2==0 and -.52 or .52)
  local sy=st.y+118
  local id=l.ids[i+1]
  local ax,ay,az,on=S.target(q,35+i,9,i%4,sx,sy,sz,st.y,st.x,st.y+24,st.z,nil,false,'wide')
  if on then
   ax,ay,az=Motor.target(l.serial,id,t,ax,ay,az)
   local active=q.gentle607 or q.cue
   rows[#rows+1]={eventType='authored_cue',fixtureId=id,fixtureOpticalRole='laser_projector',
    effectFamily='laser',sourceCue=tostring(active and active.id or 'scene-'..tostring(f.scene.index)),
    sourceSong=s.book.sha,originatingMap=info.map,anchorMode='WORLD_FIXED',
    anchorLocalX=sx,anchorLocalZ=sz,localX=sx,localY=sy,localZ=sz,
    fixturePanTargetX=ax,fixturePanTargetY=ay,fixturePanTargetZ=az,
    fixtureBeamAngle=1.5,fixtureRange=500,intensity=.60,alpha=1,lodScale=1,age=0,
    fixtureMotionSampled=true,studioPreview972=true}
  end
 end
 return rows,#rows>0 and (q.gentle607 and 'Soft return' or q.phase) or 'No eligible aims'
end
function M.observe(sc,s,mapId,map)
 local l=s.live
 if not l or not s.src or not s.book or not s.plan or s.blind or s.loading or
    s.book.director~=V.require('DirectorConcert1175').order[s.director] or
    sc.lightPreviewMode972~='ALL' or not sc.project or sc.concert1175~=s then return end
 if not s.hold and not s.src:isPlaying() then return end
 local raw=s.src:tell('seconds')
 if not(type(raw)=='number' and raw>=s.from-.002 and raw<s.to)then return end
 local t=Sync.time(raw,s.tr)
 if not(t>=0 and t<s.book.duration) then return end
 local D=V.require('DramalessAtmos')
 local host=D.voxel3d and D.voxel3d() or D._Voxel3D
 if not host then return end
 if l.book~=s.book or l.source~=s.src or l.map~=mapId or l.seek~=s.seek or
    (l.time and t<l.time-.001) then
  l.map=mapId;l.book=s.book;l.source=s.src;l.seek=s.seek
  l.motor={};l.story={};l.serial=(l.serial or 0)+1;l.tag='director-'..l.serial
  l.ids={};for i=1,8 do l.ids[i]='desk/'..i end
  l.get=function(k)if k=='raveDirector' then return l.book.director end;return Settings.get(k) end
  l.attacks=s.analysis and s.analysis.recordingImpactClock486 or Attacks.forTrack(s.tr)
 end
 l.time=t
 local info={eligible=true,editor=sc,project=sc.project,projectId=sc.project.id,mode='ALL',
  sourceSerial=tonumber(sc.project._changeSerial) or 0,map=mapId,clock=l.tag,time=t}
 local ok,rows,msg
 if s.tr.custom and Custom.silenceAt(s.tr,t) then ok,rows,msg=true,{},'Silence'
 else
  ok,rows,msg=S.rehearse1177(l.story,Motor.rehearse1177,l.motor,compose,
    s,map,info,host,s.src,t,love.timer.getTime())
 end
 if not ok then l.status='Director unavailable';return end
 l.rows=rows;l.status=msg;info.status=msg;info.authored=#rows;info.examined=8
 return rows,info
end
-- A paused settings screen or 2D presentation may occlude the host world.
-- The fallback is a labelled aim plot, never a camera frame or contact proof.
local function plot(sc,s,l,why)
 local scene=V.require('Scene')
 local world=scene and scene.overworld and scene.overworld()
 if not (world and world.map and world.map.id and sc.game and sc.game.stack and
    sc.game.stack:top()==sc and sc._raveLiveCamera970) then return nil,why end
 local id=tostring(world.map.id)
 local ok,rows,info=pcall(M.observe,sc,s,id,world.map)
 if not ok or not rows or not info then return nil,why end
 if #rows==0 or not l.geometry then
  if l.status=='settings' then return nil,'Check Director mode, movement and lasers' end
  return nil,l.status or why
 end
 return {plot=rows,stage=l.geometry},'Aim plot / '..tostring(l.status)..' / no contacts'
end
function M.frame(sc)
 local s=sc.concert1175;local l=s and s.live
 if not l or not s.src then return nil,'Waiting for source' end
 local frame,why=Camera.liveFrameFor(sc)
 if not frame or l.source~=s.src or l.book~=s.book or l.seek~=s.seek then
  return plot(sc,s,l,why or 'Waiting for source')
 end
 return frame,(l.status or 'Director')..' / '..tostring(frame.previewSubmitted or 0)..' beams / '..tostring(frame.previewOptics or '')
end
return M
