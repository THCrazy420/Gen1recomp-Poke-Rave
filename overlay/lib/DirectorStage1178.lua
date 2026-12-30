-- An on-demand plot of the complete 16 x 12 rehearsal rig. Uses production
-- score, targets and private motor state. No emitter, soundtrack, game
-- camera, transport, venue feedback or GPU texture survives the inspection.
local V=...
local M={}
local S=V.require('DirectorLaserStory556')
local P=V.require('DirectorProduction488')
local C=V.require('DirectorConcert1175')
local Craft=V.require('DirectorSceneCraft489')
local View=V.require('RaveViewCulling556')
local Motor=V.require('DirectorWorldRayMotor615')
local Sync=V.require('DirectorSync1177')
local Settings=V.require('Settings')
local Custom=V.require('CustomMusic')
local Attacks=V.require('DirectorRecordedAttacks486')
local floor,min,max,abs=math.floor,math.min,math.max,math.abs
local names={'All','Lead','Reply 1','Reply 2','Reply 3'}
local colors={'cyan','pink','orange','green'}
local families={'Floor','Cloud','Gobo','Scene'}
local roles={'floor','cloud','gobo','environment'}
local views={'Front','Side','Plan'}
local function on(value)return value~=false and value~='off' and value~=0 and value~='0' end
local function simulate(s,t,rig,get)
 local b,tr=s.book,s.tr
 local clock=s.analysis and s.analysis.recordingImpactClock486 or Attacks.forTrack(tr)
 local w,h=40,40
 local scene=V.require('Scene')
 local world=scene and scene.overworld and scene.overworld()
 local map=world and world.map
 if map and map.id and tonumber(map.widthCells) and tonumber(map.heightCells) then
  w,h=tonumber(map.widthCells),tonumber(map.heightCells)
 else map={id='REHEARSAL',widthCells=w,heightCells=h} end
 local host={eye={w*8,24,h*3},focus={w*8,36,h*8},fovY=1.1,size=function()return 1280,720 end}
 local view=View.update(host,nil,0)
 local previous
 -- Include the approach in this pose. A seek alone must never fabricate
 -- a witnessed departure or release a previously unowned focal group.
 for i=6,0,-1 do
  local pos=max(0,t-i*.5)
  if not previous or pos>previous then
   previous=pos
   local f=P.at(s.plan,pos,get)
   local q,reason,frame
   if f and not (tr.custom and Custom.silenceAt(tr,pos)) then
    local hit,env=Attacks.at(clock,pos)
    frame={track=tr,serial=1,time=pos,directorProduction488=f,decoderQualified577=true,
     decoderAuthority576='source',directorSharedConductor=true,laserDirectorAuthority=true,
     raveEnabled=true,laserBusGate=1,directorSharedStage='groove',blackout=0,
     sourceImpactPlan487=clock,sourceImpactDigest486=clock and clock.sha,
     sourceImpactTime486=hit and hit[1],sourceImpactKind486=hit and hit[2],
     sourceImpactEnvelope486=env,lightingDropRelease=env}
    local witness={t=pos,wall=pos,source=s,recording=tr.show or tr.file or tr.id,serial=1,epoch=1}
    q,reason=S.prepare(frame,pos,get,'auto',map,map.id,w*8,h*8,0,1,'desk',view,witness)
   else reason=f and 'Silence' or 'Outside score' end
   if q then
    local stage=q.stage
    local cue=q.gentle607 or q.cue or q.followCue
    local lead=(cue or q.motionScore or q.score).lead
    if i==0 then
     rig.stage=stage
     rig.phase=q.gentle607 and (pos<cue.arrival and 'Soft build' or 'Soft return')
      or q.soloName616 or (q.phase or 'hold'):gsub('_',' ')
     rig.intent=cue and cue.why1178 or q.score.intent617 or q.score.figure608
     for k=2,5 do
      rig[k]=Craft.admitted(frame,roles[k-1],get) and C.preview(b,pos,cue,0,k,q.score) or 0
     end
     if not on(get('raveFloorLights')) then rig[2]=0 end
     if not on(get('clouds')) or not (on(get('cloudBank1Enabled')) or on(get('cloudBank2Enabled'))) then rig[3]=0 end
     rig.fog=on(get('raveFog')) and (tonumber(get('raveFog')) or 100)/100 or 0
    end
    for n=0,191 do
     local col,row=n%16,floor(n/16)
     local x,z=stage.x+stage.rx*(col/8-.9375),stage.z+stage.rz*(row/6-11/12)
     local y=stage.y+118
     local ax,ay,az,lit=S.target(q,12+col,9+row,n%4,x,y,z,stage.y,stage.x,stage.y+24,stage.z,nil,false,'wide')
     if lit then
      ax,ay,az=Motor.target(1,n,pos,ax,ay,az)
      if i==0 then
       local bank=(n-lead)%4+1
       rig.count[bank]=rig.count[bank]+1
       local lines=rig.lines
       lines[#lines+1]={x,y,z,ax,ay,az,bank}
      end
     end
    end
   elseif i==0 then rig.reason=reason or 'No eligible targets' end
  end
 end
 return rig
end
function M.snapshot(s)
 local t=Sync.time(s.time or s.anchor,s.tr)
 local r={time=t,lines={},count={0,0,0,0},lane=1,view=1,zoom=1}
 local function get(k)
  if k=='raveDirector' then return s.book.director end
  return Settings.get(k)
 end
 if not s.book or not s.plan or s.blind then r.reason='No active score'
 elseif not on(get('raveEnabled')) or not on(get('raveLasers')) then r.reason='Show or lasers off'
 else
  local ok,err=S.rehearse1177({},Motor.rehearse1177,{},simulate,s,t,r,get)
  if not ok then r.reason='Stage unavailable';r.error=tostring(err) end
 end
 return r
end
function M.action(s,k)
 local r=s.stage1178
 if not r then return end
 if k=='stageView' then r.view=r.view%3+1
 elseif k=='stageZoom' then r.zoom=r.zoom==1 and 1.5 or r.zoom==1.5 and 2 or 1
 elseif k=='stageLane' then r.lane=r.lane%5+1 end
end
-- Fixed orthographic three-quarter, side and plan projections. The display
-- is a plot of targets, not a claim of successful world ray contacts.
function M.paint(r,G,x,y,w,h,color,scale)
 local st=r.stage
 if not st or r.reason or w<8 or h<8 then return end
 local width=G.getLineWidth()
 local sx,sy,sw,sh=G.getScissor()
 if sx then G.intersectScissor(x,y,w,h) else G.setScissor(x,y,w,h) end
 local radius=max(90,st.rx,st.rz)
 local function project(a,b,c)
  a,b,c=(a-st.x)/radius,(b-st.y)/125,(c-st.z)/radius
  if r.view==2 then a,c=c,-a end
  if r.view==3 then return x+w*(.5+.41*a*r.zoom),y+h*(.5+.41*c*r.zoom) end
  return x+w*(.5+(.34*a+.12*c)*r.zoom),y+h*(.5+(.29-.60*b+.12*c-.045*a)*r.zoom)
 end
 local function grid(level,k,amount)
  color(k,.08+.46*amount)
  for j=-4,4 do
   local x1,y1=project(st.x-radius,level,st.z+radius*j/4)
   local x2,y2=project(st.x+radius,level,st.z+radius*j/4)
   G.line(x1,y1,x2,y2)
   x1,y1=project(st.x+radius*j/4,level,st.z-radius)
   x2,y2=project(st.x+radius*j/4,level,st.z+radius)
   G.line(x1,y1,x2,y2)
  end
 end
 G.setLineWidth(max(1,scale*.75))
 grid(st.y,'cyan',r[2])
 if r.view~=3 and r[3]>0 then grid(st.y+126,'purple',r[3]) end
 if r.fog>0 then
  color('text',min(.12,r.fog*.05))
  G.rectangle('fill',x,y+.64*h,w,.20*h)
 end
 for j=1,#r.lines do
  local ray=r.lines[j]
  if r.lane==1 or ray[7]==r.lane-1 then
   local a,b=project(ray[1],ray[2],ray[3])
   local u,v=project(ray[4],ray[5],ray[6])
   color(colors[ray[7]],r.lane==1 and .39 or .83)
   G.line(a,b,u,v)
   G.circle('fill',a,b,1.35*scale)
   if r.lane~=1 then G.circle('line',u,v,2.1*scale) end
  end
 end
 G.setLineWidth(width)
 if sx then G.setScissor(sx,sy,sw,sh) else G.setScissor() end
end
function M.draw(s,x,y,w,h,text,rect,button,image)
 local r=s.stage1178 or M.snapshot(s)
 s.stage1178=r
 local a=x+8;local span=w-16
 local bottom=y+h-48
 local width=span/4
 local function btn(i,k,title,tint)
  button('rehearse:stage'..k,title,a+i*width,bottom,width-5,30,tint,false)
 end
 local n=r.lane==1 and #r.lines or r.count[r.lane-1]
 text(('RIG  /  %.2fs   %d aims   %s'):format(r.time,n,r.reason or r.phase or 'Hold'),a,y+8,12,'cyan',span)
 local height=bottom-y-77
 rect(a,y+29,span,height,'shadow',4)
 if r.reason then text(r.reason,a+8,y+39,12,'orange',span-16)
 elseif image then image(r,a,y+29,span,height) end
 for i=1,4 do
  local left=a+width*(i-1)
  text(families[i],left,bottom-46,10,colors[i],width-6)
  rect(left,bottom-31,width-7,3,'panel3')
  rect(left,bottom-31,(width-7)*min(1,max(0,r[i+1] or 0)),3,colors[i])
 end
 text('192-head plot / before clipping and world lighting',a,bottom-23,10,'muted',span)
 btn(0,'View',views[r.view],'purple');btn(1,'Zoom',r.zoom..'x','panel2')
 btn(2,'Lane',names[r.lane],'cyan')
end
return M
