-- Compile arrangement marks and existing 8 Hz instrument lanes into
-- editable project cues. Never analyse PCM on the lighting thread.
local V=...
local D={}
local min,max,floor=math.min,math.max,math.floor
local presetIndex={Festival=1,Arena=1,['Laser Heavy']=2,Atmospheric=3,Bass=4,Trance=5,Minimal=6,Club=6,['Hard Rave']=7}
-- Lead gesture, returning gesture, answering layer, melodic answer,
-- response in quarter beats and amount of space left around the lead.
local plot={
 {'double_fan','burst_tunnel','wash','cloud_brightness',.50,.84},
 {'scanner_lattice','laser_cage','fixture_focus','beam_width',.84,.70},
 {'sky_sweep','double_fan','environmental_illumination','fog',1.53,.53},
 {'burst_tunnel','kinetic_grid','ground_fog','wash',.26,.91},
 {'rave_portal','sky_sweep','cloud_brightness','wash',1.16,.72},
 {'laser_cage','scanner_lattice','fixture_focus','environmental_illumination',1.44,.45},
 {'kinetic_grid','rave_portal','wash','fixture_focus',.93,.78}}
local function curve(a,b,c,d)
 return {{at=0,value=a,curve='SMOOTH'},{at=.23,value=b,curve='SMOOTH'},
  {at=.72,value=c,curve='SMOOTH'},{at=1,value=d,curve='SMOOTH'}}
end
local function evidence(a,t0,t1)
 local rate=a.rate or 8
 local rows=a.rows or {}
 local bass,melody,fill,level=0,0,0,0
 for k=max(1,1+floor(t0*rate)),min(#rows,math.ceil(t1*rate)) do
  local r=rows[k]
  bass=bass+max(r[1] or 0,r[2] or 0)
  melody=melody+(r[5] or 0)+.45*(r[12] or 0)
  fill=max(fill,r[9] or 0)
  level=max(level,r[13] or 0)
 end
 return bass,melody,fill,level
end
function D.cues(M,p,a,preset,ps,old,yieldFn)
 local C=V.require('DirectorConcert1175')
 local idx=presetIndex[preset] or 1
 for k,v in ipairs(C.order)do if v==p.lightshow.director1178 then idx=k end end
 local style=plot[idx]
 local marks={}
 for j,v in ipairs(a.energy or {})do
  if v.bar then marks[#marks+1]={bar=v.bar,kind=v.type,order=j} end
 end
 if #marks==0 then
  -- Unmarked song. Use scene boundaries and authored note activity,
  -- never promote a loud bar to a drop without a marker.
  for j,v in ipairs(p.arrangement or {})do
   if not v.muted then marks[#marks+1]={bar=v.startBar,kind='scene',order=j,length=v.bars} end
  end
 end
 table.sort(marks,function(x,y)return x.bar<y.bar or x.bar==y.bar and x.order<y.order end)
 local output={}
 local protected={}
 for j,q in ipairs(old)do protected[j]=M.secondsAtBar(p,q.bar) end
 local function put(kind,b,z,amp,keys,movement,spread,speed,role)
  b=max(0,b)
  local t=M.secondsAtBar(p,b)
  local span=M.secondsAtBar(p,z)-t
  if span<.02 or amp<=0 then return end
  -- The generator never replaces a protected gesture or fires through
  -- a user blackout. Unrelated lanes can still be generated.
  for j,q in ipairs(old)do
   local st=protected[j]
   if st<t+span and t<st+q.duration and (q.type==kind or q.type=='blackout' or kind=='blackout'
     or kind:match('laser') and q.lane=='lasers' or M.isRapidFlashCue(q) and (kind=='strobe' or kind=='drop_flash'))then return end
  end
  output[#output+1]={bar=b,duration=span,type=kind,amount=amp,
   movementPattern=movement,movementSpeed=speed,spread=spread,origin='GENERATED',
   director1178=C.order[idx],phrase1178=role,intensityKeys=keys}
 end
 local drop=0
 local previousEnd=0
 local songEnd=a.duration and a.duration>0 and M.barAtSeconds(p,a.duration) or math.huge
 for i,m in ipairs(marks)do
  local t=m.bar
  local stop=min(marks[i+1] and marks[i+1].bar or math.huge,t+(m.length or 8),songEnd)
  local first=M.secondsAtBar(p,t)
  local low,high,fill,peak=evidence(a,first,M.secondsAtBar(p,min(stop,t+1)))
  local lead=high>low*1.15 and high>.04
  local reply=min(stop,M.barAfterQuarterBeats(p,t,style[5]))
  if m.kind=='drop' and stop>t then
   drop=drop+1
   local soft=lead or idx==3 or idx==6 or (low+high>0 and low<.06)
   local move=style[drop%2==1 and 1 or 2]
   local z=min(stop,t+(soft and 2 or 1))
   if not soft and t>=.125 and t-previousEnd>=.125 then
    put('blackout',t-.125,t-.005,.86,nil,nil,nil,nil,'prepare')
   end
   if not soft and ps.strobe>=.4 then
    put('drop_flash',t,min(z,M.barAtSeconds(p,first+.15)),1,nil,nil,nil,nil,'impact')
   end
   put('laser_burst',t,z,ps.laser,soft and curve(.16,.58,1,.55) or curve(1,.96,.76,.35),
    move,style[6],soft and .78 or 1.32,soft and 'melodic return' or 'bass return')
   put(lead and style[4] or style[3],reply,min(stop,z+.5),.7*ps.fog,curve(.1,.61,1,.13),nil,nil,nil,'answer')
   if not soft then put('fog_hit',t,min(z,t+.5),ps.fog,curve(.78,1,.54,0),nil,nil,nil,'ground') end
   previousEnd=z
  elseif m.kind=='build' then
   -- Reserve the final approach even on a shortened build. A measured
   -- fill takes the moving layer while the rest of the rig holds.
   local z=max(t,stop-(marks[i+1] and marks[i+1].kind=='drop' and .125 or 0))
   local tail=z-min(.5,(z-t)*.25)
   local _,_,accent=evidence(a,M.secondsAtBar(p,tail),M.secondsAtBar(p,z))
   put('sweep',t,z,ps.laser*.72,curve(.18,.29,.68,1),style[2],.34,lead and .84 or 1.18,'gather')
   if accent>.06 or fill>.06 or lead then
    put('beam_width',tail,z,.58,curve(.08,.8,.92,.12),nil,nil,nil,'fill')
   elseif ps.strobe>=.4 then
    put('strobe',tail,z,ps.strobe,curve(.14,.39,.88,.35),nil,nil,nil,'pickup')
   end
  elseif m.kind=='breakdown' or m.kind=='outro' or m.kind=='intro' then
   put('atmosphere',t,min(stop,t+4),.65, m.kind=='outro' and curve(.75,.66,.35,0) or curve(.12,.48,.88,.54),nil,nil,nil,m.kind)
  elseif m.kind=='solo' or m.kind=='scene' and (peak>0 or low+high>0) then
   put('laser_family',t,stop,ps.laser*.64,curve(.2,.86,.76,.21),style[lead and 1 or 2],style[6]*.8,.78,lead and 'melody' or 'groove')
   put(style[4],reply,stop,.32,curve(.22,.42,.54,.08),nil,nil,nil,'frame')
  end
  if yieldFn and i%8==0 then yieldFn(i/#marks) end
  if #output+#old>2048 then return nil,'Cue limit / reduce section markers' end
 end
 return output
end
return D
