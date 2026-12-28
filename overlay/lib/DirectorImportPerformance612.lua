-- Source-time planning for personal music. No hit, shutter or flash authority.
local V=...
local M={}
local abs,min,max,sqrt,floor,ceil=math.abs,math.min,math.max,math.sqrt,math.floor,math.ceil
local function unit(x)return max(0,min(1,x))end
local function valid(x)return type(x)=='number' and x>=0 and x<1e8 end
local measured=setmetatable({},{__mode='k'})
local function key(tr)return tr.contentHash or tr._streamIdentity end
function M.matches(a,tr)
 return a and tr and tr.custom and not tr.myBeat and not tr.recordingSilent and
  a.file==tr.file and key(tr)==a.sha and a.analysisKey==tr.analysisKey and a.spectrumKey==tr.spectrumKey and
  tr.duration==a.duration and tr.tempoMap==a.map and tr.tempoVerified==a.verified and
  V.require('CustomMusic').measured612(tr) or false
end
function M.get(e)
 local a=measured[e]
 if a and a.sha==e.sha and e.source=='cached_import_spectral_texture' then return a end
end
-- Sum spectrum power in the linear domain. Extra channels track salience.
local power={[0]=0}
for k=1,255 do power[k]=10^((k/255-1)*5.2) end
local function levels(b)
 local bass,mid,top,peak,where=0,0,0,0,0
 for k=1,32 do
  local p=power[floor(b[k]*255+.5)]
  if k<=10 then bass=bass+p
  elseif k<=23 then mid=mid+p;if p>peak then peak,where=p,k end
  else top=top+p end
 end
 return sqrt(bass+mid+top),sqrt(bass),sqrt(mid),sqrt(top),peak/max(.00001,mid),where
end
local function scan(tr,reader)
 local stride=max(5,ceil(tr.duration*50/14400))
 local step=stride/50
 local n=floor(tr.duration/step)
 local bands,sums={},{}
 for j=1,9 do sums[j]={[0]=0} end
 local register,dominance={},{}
 local function add(i,k,v)local s=sums[k];s[i]=s[i-1]+v end
 for i=1,n do
  local t=((i-1)*stride+floor(stride/2))/50
  if not reader.spectrumFill(tr,t,bands) then return end
  local e,b,m,h,focus,bin=levels(bands)
  local kick,bass,snare,hat,line,body,rise,hit,fill,drop,pan,motion,busy=reader.analysisAt(tr,t)
  if not valid(busy) then return end
  if reader.silence(tr,t) then e,b,m,h,focus,bin=0,0,0,0,0,0 end
  local drums=e>.01 and max(kick,snare,hat) or 0
  add(i,1,e);add(i,2,b);add(i,3,m);add(i,4,h);add(i,5,drums)
  add(i,6,e>.01 and unit(.55*rise+.25*fill+.20*hit) or 0)
  add(i,7,e>.01 and busy or 0)
  add(i,8,e>.01 and 1 or 0)
  local present=focus>.25 and m>.037 and m>.52*b and m>1.75*h and bin>=11 and drums<.78
  add(i,9,present and 1 or 0)
  register[i]=bin;dominance[i]=present and focus or 0
 end
 local function mean(k,l,r)
  local a=max(0,min(n,floor(l/step+.5)))
  local b=max(0,min(n,floor(r/step+.5)))
  if b<=a then return 0 end
  return (sums[k][b]-sums[k][a])/(b-a)
 end
 local function at(k,i)
  if i<1 or i>n then return 0 end
  return sums[k][i]-sums[k][i-1]
 end
 return mean,at,step,n,register,dominance
end
local function period(tr,r,t)
 if tr.tempoVerified then
  local _,_,bpm=r.positionAtSeconds(tr,t)
  if valid(bpm) and bpm>=45 and bpm<=260 then return 240/bpm end
 end
 -- A movement span in source-seconds mode. Never publish a guessed BPM.
 return 2
end
-- Locate a measured pickup following a rest before considering a louder
-- downstroke. Scan only the shortlisted transitions at full 50 Hz.
local function locate(tr,r,t,base,post,byBass)
 local band={}
 local first,last=max(0,floor((t-1.35)*50)),min(floor(tr.duration*50)-1,ceil((t+1.1)*50))
 local peak,edge,quiet,lastQuiet=0,nil,0,nil
 local old1,old2=0,0
 for i=first,last do
  if not r.spectrumFill(tr,i/50,band) then return end
  local e,b=levels(band)
  local v=byBass and b or e
  if e<max(.012,base*.075) then quiet=quiet+1
  else
   if quiet>=9 then lastQuiet=i end
   quiet=0
  end
  if i>=first+4 then
   local gain=v-old2
   local score=gain*(1-.28*min(1,abs(t-i/50)))
   if score>peak and v>base+.28*(post-base) then
    peak=score;edge=i
    if old1-old2>.23*gain then edge=i-1 end
   end
   if lastQuiet and i-lastQuiet<=3 and e>max(.032,post*.12) and i/50>=t-1.1 then
    return lastQuiet/50,true
   end
  end
  old2,old1=old1,v
 end
 if edge and peak>max(.024,.14*(post-base)) then return edge/50,false end
end
local function structure(tr,r,a,mean,at,dt,n)
 local candidates,falls={},{}
 local last=-100
 local function offer(list,v,radius)
  local old=list[#list]
  if old and v.t-old.t<radius then
   if v.weight>old.weight then list[#list]=v end
  else list[#list+1]=v end
 end
 local scale=max(.04,mean(1,0,a.duration))
 for i=ceil(4/dt),n-ceil(3.6/dt) do
  local t=i*dt
  local pre,post=mean(1,t-3,t),mean(1,t,t+2.4)
  local low,nextLow=mean(2,t-3,t),mean(2,t,t+2.4)
  local tail=mean(1,t+2.4,t+3.6)
  local de,db=post-pre,nextLow-low
  local bite=mean(7,t+.4,t+2.6)
  local byBass=db>.20*scale and db>de*.65 and nextLow>1.46*low
  local stronger=de>.21*scale and post>1.28*pre
  if (byBass or stronger) and post>.55*scale and mean(8,t-4,t-1)>.48
   and mean(8,t+.2,t+2.8)>.80 and tail>max(.67*post,pre*.85) and
   (stronger or mean(2,t+2.4,t+3.6)>low+.4*db) then
   local drift=post-mean(1,t-.55,t)
   local weight=(.53*de+.37*db+.10*drift)/scale+.12*bite
   offer(candidates,{t=t,weight=weight,bass=byBass},4)
  end
  if pre>scale*.66 and post<.60*pre and tail<.76*pre and pre-post>.24*scale and mean(8,t-3,t)>.75 then
   offer(falls,{t=t,weight=(pre-post)/scale,before=pre,after=post},4)
  end
 end
 local qualified={}
 for _,v in ipairs(candidates)do
  local t=v.t;local k=v.bass and 2 or 1
  local pre,post=mean(k,t-2.8,t),mean(k,t,t+2.5)
  local x,hush=locate(tr,r,t,pre,post,v.bass)
  if x and x>=4 and x+3.2<=a.duration and not r.silence(tr,x+.03) then
   local width=period(tr,r,x)
   local body=mean(1,x+.35,x+2.65)
   local lift=body-mean(1,x-2.65,x-.12)
   local bass=mean(2,x+.35,x+2.65)-mean(2,x-2.65,x-.12)
   local rise=mean(6,x-2,x)
   local pulse=mean(7,x+.42,x+2.65)
   local air=mean(4,x+.25,x+2.65)
   local binding=mean(3,x-2,x)/max(.015,mean(1,x-2,x))
   local contrast=(.5*lift+.5*bass)/scale
   local soft=not hush and pulse<.53 and binding>.50 and air<body*.22
   if contrast>.15 and body>.52*scale and mean(1,x+1.45,x+3.25)>body*.62 then
    offer(qualified,{t=x,weight=contrast+.4*pulse+(hush and .14 or 0),soft=soft,bar=width,
     strength=unit(.54+.27*contrast+.15*pulse+.12*rise),quiet=hush},max(10,width*5.5))
   end
  end
 end
 for _,v in ipairs(qualified)do
  if v.strength>=.70 and v.t>=max(6,v.bar*3) and v.t-last>=max(9.5,5*v.bar) then
   v.begin=max(0,v.t-3.5*v.bar)
   v.stop=min(a.duration,v.t+2*v.bar)
   a.arrivals[#a.arrivals+1]=v;last=v.t
  end
 end
 for _,v in ipairs(falls)do
  local t=v.t
  local st=t-min(2,period(tr,r,t))
  local stop=min(a.duration,t+10)
  for i=ceil((t+2.4)/dt),floor(stop/dt) do
   if mean(1,i*dt,i*dt+1.4)>v.before*.78 then stop=i*dt;break end
  end
  for _,d in ipairs(a.arrivals)do
   if d.t<t then st=max(st,d.stop) else stop=min(stop,d.begin);break end
  end
  local prev=a.breaks[#a.breaks]
  if prev then st=max(st,prev.finish) end
  if st<t-.28 and stop>=t+1.6 then
   a.breaks[#a.breaks+1]={start=st,arrival=t,finish=stop,kind='breakdown',
    source='measured_import_sustained_reduction',before=v.before,after=v.after}
  end
 end
end
-- SOLO. A moving spectral ridge can mark a vocal or an instrument.
-- No attempt to infer notes. Reject isolated spikes and uniform pads.
local function lines(a,mean,at,dt,n,reg,dom)
 if dt>.1001 then return end
 local first,last
 local function finish()
  if not first or last-first<26 then return end
  local t,z=(first-1)*dt,last*dt
  local coverage=mean(9,t,z)
  if coverage<.60 or mean(8,t,z)<.95 then return end
  local prev,travel,hits,power=nil,0,0,0
  local shape,center={},0
  for j=first,last do
   if dom[j]>0 then
    hits=hits+1;center=center+reg[j];power=power+dom[j]
    if prev then travel=travel+min(3,abs(prev-reg[j])) end
    prev=reg[j]
   end
  end
  if hits==0 or travel/hits>2.15 then return end
  center=center/hits
  local contrast=coverage-min(mean(9,max(0,t-3),max(0,t)),mean(9,z,z+3))
  local sustain=travel/hits<.17
  if contrast<.15 or (sustain and (contrast<.37 or power/hits<.48 or travel==0)) then return end
  local x=0
  for j=first,last do
   if dom[j]>0 then x=.58*x+.42*max(-1,min(1,(reg[j]-center)/4)) end
   shape[#shape+1]=string.char(79+floor(30*x+.5))
  end
  local es=a.solos.events
  es[#es+1]={start=t,finish=z,shape=table.concat(shape),register=center>18 and 3 or center<14 and 1 or 2,
   kind=sustain and 'sustain' or 'run',score=min(.81,.37+.20*coverage+.22*power/hits+.10*contrast),
   id='import-line:'..first,source='measured_register_dominance'}
 end
 for i=1,n do
  if first and (i-last>5 or at(8,i)<.5 or (i-first>180 and dom[i]==0)) then finish();first=nil end
  if dom[i]>0 then first=first or i;last=i end
 end
 finish()
end
-- Select low and upper register gestures. The same existing Director
-- allocator chooses spacing, preparation, suppression and bank roles.
local function articulation(a,at,mean,dt,n)
 for role=2,3 do
  local channel=role==2 and 2 or 4
  local list=role==2 and a.l or a.h
  for i=3,n-2 do
   local t=(i-.5)*dt
   local v=at(channel,i)
   local base=mean(channel,t-1,t-.05)
   if v>(role==2 and .045 or .012) and v>base*1.45 and v>at(channel,i-1) and v>=at(channel,i+1) then
    local g=unit(.43+.50*(v-base)/v+.19*at(5,i))
    if g>=.70 then
     local old=list[#list]
     if old and t-old[1]<.6 then
      if g>old[2] then old[1],old[2]=t,g end
     elseif #list<2048 then list[#list+1]={t,g} end
    end
   end
  end
 end
end
local function movement(mean,l,z)
 local energy=max(.01,mean(1,l,z))
 local low,air=mean(2,l,z)/energy,mean(4,l,z)/energy
 return {energy,unit(low),unit(mean(3,l,z)/energy),unit(air),unit(mean(6,l,z)*2),0,unit(1.25*mean(7,l,z))}
end
function M.analyze(tr,e,r)
 if not tr.custom or tr.myBeat or tr.recordingSilent or type(tr.file)~='string' or
  not valid(tr.duration) or tr.duration<3 or e.duration~=tr.duration or type(e.sha)~='string'
  or e.sha~=key(tr) or not V.require('CustomMusic').measured612(tr) then return end
 local mean,at,dt,n,reg,dom=scan(tr,r)
 if not mean or mean(8,0,tr.duration)<.025 then return end
 local span=period(tr,r,0)
 local a={sha=e.sha,file=tr.file,analysisKey=tr.analysisKey,spectrumKey=tr.spectrumKey,
  map=tr.tempoMap,verified=tr.tempoVerified,duration=tr.duration,bar=span,
  solos={sha256=e.sha,duration=tr.duration,bpm=240/span,events={}},
  l={},h={},arrivals={},breaks={},phrases={}}
 structure(tr,r,a,mean,at,dt,n)
 lines(a,mean,at,dt,n,reg,dom)
 articulation(a,at,mean,dt,n)
 local base=max(.04,mean(1,0,tr.duration))
 for i,row in ipairs(e.rows)do
  local start,stop=row[1],row[2]
  local hot=movement(mean,start,stop)
  local active=mean(8,start,stop)
  -- Confidence in the texture is independent of confidence in the grid.
  local mid=(start+stop)*.5
  local lift=(mean(1,mid,stop)-mean(1,start,mid))/base
  local sw=mean(6,start,stop)
  local drive=unit(.42*hot[2]+.52*hot[7]+.30*hot[5])
  local air=unit(.39*hot[3]+2.5*hot[4])
  a.phrases[i]={drive=drive,air=air,pressure=unit(.22+1.25*sw+.46*lift),reply=lift<0 and -1 or 1}
  row[3]=unit(.67*hot[1]/base)
  row[11]=min(tr.tempoVerified and .78 or .63,active*(.57+.14*unit(hot[1]/base)+.07*hot[7]))
 end
 for _,v in ipairs(a.arrivals)do
  local t=v.t
  v.pre=movement(mean,t-v.bar,t-.1);v.post=movement(mean,t+.2,t+v.bar)
  v.curve={}
  for i=1,32 do
   local l=v.begin+(t-v.begin)*(i-1)/32
   local z=v.begin+(t-v.begin)*i/32
   v.curve[i]=unit(mean(4,l,z)*2+.32*mean(7,l,z)+.48*mean(6,l,z)+.20*mean(5,l,z))
  end
 end
 measured[e]=a
end
-- Director-specific intervals are materialized once and never shared between
-- scorebooks. Only the numeric evidence and register envelopes are common.
function M.phases(plan,a,cfg)
 local breaks,main,soft={},{},{}
 for i,v in ipairs(a.breaks)do
  breaks[i]={start=v.start,arrival=v.arrival,finish=v.finish,before=v.before,after=v.after,kind=v.kind,source=v.source}
 end
 local prev=0
 for i,v in ipairs(a.arrivals)do
  local t=v.t
  local start=max(prev,v.begin,t-cfg.prep-2.4)
  local stop=min(v.stop,t+cfg.release)
  local list=v.soft and soft or main
  for _,s in ipairs(plan.scenes)do
   if t>=s.start and t<s.finish and t-start>1.6 and stop-t>.4 then
    local c={id='measured:'..i..':'..t,arrival=t,block=s.block,start=start,finish=v.soft and v.stop or stop,
     followFinish=v.stop,bar=v.bar,settle=t-(v.soft and .09 or .16),holdUntil=t+.001,corrected=false,
     phase='drop',kind=v.soft and 'gentle_return' or 'lift',strength=v.strength,score=v.strength,
     gentle607=v.soft or nil,lead=s.lead-1,source612=v}
    list[#list+1]=c;prev=v.stop;break
   end
  end
 end
 return {bar=a.bar,breaks=breaks,main=main,soft=soft}
end
function M.chapters(plan,ph)
 local rows={}
 for i,s in ipairs(plan.scenes)do
  local mode=s.action
  local phase=i==1 and 'intro' or mode=='resolve' and 'outro' or
   mode=='open' and 'build' or mode=='reprise' and 'theme_return' or
   mode=='develop' and 'theme_development' or 'groove'
  rows[i]={id=i,start=s.start,finish=s.finish,phase=phase,source='measured_import_texture',
   rootScene=s.recursFrom or i,scene=i,action=s.gesture=='exchange' and 'exchange' or mode}
 end
 local top
 for i,c in ipairs(ph.main)do
  c.dramaticRole=i==1 and 'drop' or 'secondary_drop';c.dropOrdinal=i
  if not top or c.source612.weight>top.source612.weight then top=c end
 end
 if top and top.arrival>plan.duration*.45 and top.strength>=.88 then top.dramaticRole='climax' end
 return {rows=rows,drops=ph.main,breaks=ph.breaks,bar=ph.bar,duration=plan.duration,
  sha=plan.identity,allowHit=false,allowFlash=false,allowBlackout=false}
end
return M
