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
  (tr._meter1177 or 4)==a.meter1178 and (tr.beatOrigin or 0)==a.origin1178 and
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
-- The normal semantic and spectral grids are both 50 Hz. Every probe
-- here falls exactly on a measured frame. Use the authenticated page
-- directly when resident, avoiding 45 interpolations per frame.
local function sample(tr,r,t,bands)
 local e,b,m,h,focus,bin
 local kick,snare,hat,rise,hit,fill,busy
 local page=r.performancePage1177
 if page then
  local ix=floor(t*50+.5)
  local spec,sem=page.spectrum,page.semantic
  if ix*32+32>#spec or ix*13+13>#sem then return end
  local lo,mid,hi,peak,where=0,0,0,0,0
  local offset=ix*32
  for k=1,10 do lo=lo+power[spec:byte(offset+k)] end
  for k=11,23 do
   local p=power[spec:byte(offset+k)]
   mid=mid+p
   if p>peak then peak,where=p,k end
  end
  for k=24,32 do hi=hi+power[spec:byte(offset+k)] end
  e,b,m,h,focus,bin=sqrt(lo+mid+hi),sqrt(lo),sqrt(mid),sqrt(hi),peak/max(.00001,mid),where
  offset=ix*13
  kick,snare,hat=sem:byte(offset+1)/255,sem:byte(offset+3)/255,sem:byte(offset+4)/255
  rise,hit,fill,busy=sem:byte(offset+7)/255,sem:byte(offset+8)/255,sem:byte(offset+9)/255,sem:byte(offset+13)/255
 else
  if not r.spectrumFill(tr,t,bands) then return end
  e,b,m,h,focus,bin=levels(bands)
  local bass,line,body,drop,pan,motion
  kick,bass,snare,hat,line,body,rise,hit,fill,drop,pan,motion,busy=r.analysisAt(tr,t)
  if not valid(busy) then return end
 end
 if r.silence(tr,t) then return 0,0,0,0,0,0,0,0,0 end
 local drums=e>.01 and max(kick,snare,hat) or 0
 local present=focus>.25 and m>.037 and m>.52*b and m>1.75*h and bin>=11 and drums<.78
 return e,b,m,h,present and focus or 0,bin,drums,e>.01 and unit(.55*rise+.25*fill+.20*hit) or 0,busy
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
  local e,b,m,h,dominant,bin,drums,rise,busy=sample(tr,reader,t,bands)
  if not e then return end
  add(i,1,e);add(i,2,b);add(i,3,m);add(i,4,h);add(i,5,drums)
  add(i,6,rise);add(i,7,e>.01 and busy or 0)
  add(i,8,e>.01 and 1 or 0)
  add(i,9,dominant>0 and 1 or 0)
  if stride==5 then
   register[i]=bin;dominance[i]=dominant
  end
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
  local _,beat,bpm,meter=r.positionAtSeconds(tr,t)
  if valid(bpm) and bpm>=22.5 and bpm<=520 then
   meter=meter or 4
   if r.secondsAtBeat and valid(beat) and tr.tempoMap and #tr.tempoMap>1 then
    local span=r.secondsAtBeat(tr,beat+meter)-r.secondsAtBeat(tr,beat)
    if valid(span) and span>0 then return span end
   end
   return meter*60/bpm
  end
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
-- A loud pickup followed by a withdrawn bed can outscore the true
-- release half a second later. Recheck only fast-receding candidates
-- against a local 50 Hz trace. Do not retime the recorded hit itself.
local function sustain1177(tr,r,x,hush,pre,post,byBass,mean)
 local k=byBass and 2 or 1
 local threshold=pre+.30*(post-pre)
 if post<=pre or mean(k,x+.22,x+.56)>threshold then return x,hush end
 local band={}
 local start=floor(x*50+.5)
 local first,gap,off=nil,0,0
 local floorLevel=pre+.08*(post-pre)
 local quiet=0
 for i=start+7,start+78 do
  if not r.spectrumFill(tr,i/50,band) then return end
  local e,b=levels(band)
  local amount=byBass and b or e
  -- A rolling entrance (for example quiet drum strokes before the
  -- bass) is still a genuine entrance. Require a continuous return to
  -- the old floor, rather than merely a quiet pickup at lower volume.
  quiet=amount<=floorLevel and quiet+1 or 0
  gap=max(gap,quiet)
  if amount>threshold then
   if not first then first=i end
   off=0
   if i-first>=14 then
    if gap>=8 then return first/50,false,x end
    return x,hush
   end
  else
   off=off+1
   if off>=3 then first=nil end
  end
 end
 return x,hush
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
 local qualified,returns={},{}
 for _,v in ipairs(candidates)do
  local t=v.t;local k=v.bass and 2 or 1
  local pre,post=mean(k,t-2.8,t),mean(k,t,t+2.5)
  local x,hush=locate(tr,r,t,pre,post,v.bass)
  local pickup
  if x and x+1.6<a.duration then x,hush,pickup=sustain1177(tr,r,x,hush,pre,post,v.bass,mean) end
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
   -- A sustained bass return under an already present bed need not
   -- increase total loudness. A short kick or a silent gap cannot qualify.
   local under=not hush and binding>.53 and pulse<.61 and bass>.26*scale
     and lift<.21*scale and body>.56*scale and mean(2,x+1.55,x+3.05)>post*.55
   soft=soft or under
   -- Confirm the transition after locating its actual attack. A
   -- midrange lead over an unchanged rhythm bed takes the foreground,
   -- without borrowing a drop simply because the soloist is loud.
   local leadOnly=not v.bass and bass<.09*scale and mean(9,x+.15,x+2.4)>.72 and
     mean(5,x+.15,x+2.4)<mean(5,x-2,x)+.13 and air<mean(4,x-2,x)+.08*scale
   if not leadOnly and (contrast>.15 or under) and body>.52*scale and mean(1,x+1.45,x+3.25)>body*.62 then
    local entry={t=x,weight=contrast+.4*pulse+(hush and .14 or 0),soft=soft,bar=width,pickup1177=pickup,
     strength=unit(.54+.27*contrast+.15*pulse+.12*rise+(under and .13 or 0)),quiet=hush}
    -- Keep the alternative as source evidence only, pending the spacing
    -- and foreground checks below. It can never add a second attack.
    if entry.strength>=.74 then
     entry.answerRole1178=bass>.18*scale and 2 or 3
     returns[#returns+1]=entry
    end
    offer(qualified,entry,max(10,width*5.5))
   end
  end
 end
 for _,v in ipairs(qualified)do
  if v.strength>=.70 and v.t>=max(6,v.bar*3) and v.t-last>=max(9.5,5*v.bar) then
   v.begin=max(0,v.t-3.5*v.bar,a.arrivals[#a.arrivals] and a.arrivals[#a.arrivals].stop or 0)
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
 -- Only a later return in a free, short gap may answer an opening.
 -- All drops keep their original times, pre-rolls and effect reservations.
 local j,k=1,1
 for _,v in ipairs(returns) do
  local t=v.t
  while a.arrivals[j] and a.arrivals[j].t<=t do j=j+1 end
  local prev,nextCue=a.arrivals[j-1],a.arrivals[j]
  if prev and v~=prev and t-prev.t<max(10,5.5*v.bar) and t-prev.stop>1
     and (not nextCue or t+1<nextCue.begin) and mean(8,t-1,t+1)>.95 then
   while a.breaks[k] and a.breaks[k].finish<t-1 do k=k+1 end
   if not a.breaks[k] or a.breaks[k].start>t+1 then
    a.answers1178[#a.answers1178+1]={t,v.strength,v.answerRole1178,prev.t}
   end
  end
 end
end
-- SOLO. A moving spectral ridge can mark a vocal or an instrument.
-- No attempt to infer notes. Reject isolated spikes and uniform pads.
-- Scan long sets at the same 100 ms as singles. The macro scan stays
-- bounded at 14,400 entries. For the foreground track, each 25.6-second
-- page holds one register and confidence byte per sample. Line state and
-- comparison windows span page boundaries so an onset is emitted only once.
local function denseLeads1177(tr,r)
 local pages,buf,bands={},{},{}
 local n=floor(tr.duration*10)
 for i=1,n do
  local e,_,_,_,dom,bin=sample(tr,r,((i-1)*5+2)/50,bands)
  if not e then return end
  local k=1+(i-1)%256
  buf[k]=string.char(e<=.01 and 255 or dom>0 and bin or 0,floor(dom*255+.5))
  if k==256 or i==n then pages[#pages+1]=table.concat(buf,'',1,k) end
 end
 local function point(i)
  local k=2*((i-1)%256)+1
  local reg,level=pages[1+floor((i-1)/256)]:byte(k,k+1)
  return reg,level/255,reg~=255
 end
 local function mean(channel,l,z)
  local start=max(0,floor(l*10+.5))
  local stop=min(n,floor(z*10+.5))
  if start>=stop then return 0 end
  local count=0
  for i=start+1,stop do
   local _,v,on=point(i)
   if (channel==9 and v>0) or (channel==8 and on) then count=count+1 end
  end
  return count/(stop-start)
 end
 return mean,point,n
end
local function lines(a,mean,at,dt,n,reg,dom,tr,r)
 local function short(i) return reg[i],dom[i],at(8,i)>=.5 end
 local point=short
 if dt>.1001 then
  mean,point,n=denseLeads1177(tr,r)
  if not mean then return end
  dt=.1
 end
 local first,last,shortStart,shortEnd
 local function finish()
  if not first then return end
  local paired=false
  if last-first<26 then
   -- A short run can breathe for up to nine cells before answering.
   -- Neither fragment is long enough to steal the lead in isolation.
   if last-first<12 or mean(9,(first-1)*dt,last*dt)<.83 then
    shortStart=nil
    return
   end
   if not shortStart or first-shortEnd>10 or mean(8,(shortEnd-1)*dt,first*dt)<.999 then
    shortStart,shortEnd=first,last
    return
   end
   first,paired=shortStart,true
  end
  shortStart=nil
  local t,z=(first-1)*dt,last*dt
  local coverage=mean(9,t,z)
  if coverage<.60 or mean(8,t,z)<.95 then return end
  local prev,travel,hits,power=nil,0,0,0
  local shape,center={},0
  for j=first,last do
   local bin,focus=point(j)
   if focus>0 then
    hits=hits+1;center=center+bin;power=power+focus
    if prev then travel=travel+min(3,abs(prev-bin)) end
    prev=bin
   end
  end
  if hits==0 or travel/hits>2.15 then return end
  if paired and (power/hits<.52 or travel/hits<.22 or coverage<.69) then return end
  -- Compare a local bar in measured time. Repeated bass ostinati
  -- and drones lose the foreground seat, keeping the ordinary groove.
  local lag=max(3,floor(period(tr,r,t)/dt+.5))
  if last-first>lag*2 then
   local agree,pairs=0,0
   for j=first+lag,last do
    local x,f=point(j)
    local y,g=point(j-lag)
    if f>0 and g>0 then
     pairs=pairs+1;if x==y then agree=agree+1 end
    end
   end
   if pairs>=hits*.38 and agree>pairs*.94 and travel/hits>.17 then return end
  end
  center=center/hits
  local contrast=coverage-min(mean(9,max(0,t-3),max(0,t)),mean(9,z,z+3))
  local sustain=travel/hits<.17
  if contrast<.15 or (sustain and (contrast<.37 or power/hits<.48 or travel==0)) then return end
  local x=0
  for j=first,last do
   local bin,focus=point(j)
   if focus>0 then x=.58*x+.42*max(-1,min(1,(bin-center)/4)) end
   shape[#shape+1]=string.char(79+floor(30*x+.5))
  end
  local es=a.solos.events
  es[#es+1]={start=t,finish=z,shape=table.concat(shape),register=center>18 and 3 or center<14 and 1 or 2,
   kind=sustain and 'sustain' or 'run',score=min(.81,.37+.20*coverage+.22*power/hits+.10*contrast),
   id='import-line:'..first,paired1178=paired or nil,source='measured_register_dominance'}
 end
 for i=1,n do
  local _,focus,on=point(i)
  if first and (i-last>5 or not on or (i-first>180 and focus==0)) then finish();first=nil end
  if focus>0 then first=first or i;last=i end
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
-- Merge into the ordinary event allocator. Respect the existing spacing,
-- scene budgets, head roles, hit exclusions, and melodic foreground.
local function answers1178(a)
 local j=1
 local lines=a.solos.events
 for _,v in ipairs(a.answers1178) do
  local t=v[1]
  while lines[j] and lines[j].finish<t-1 do j=j+1 end
  if not lines[j] or lines[j].start>t+1 then
   local list=v[3]==2 and a.l or a.h
   local lo,hi=1,#list
   while lo<=hi do
    local i=floor((lo+hi)/2)
    if list[i][1]<t then lo=i+1 else hi=i-1 end
   end
   local before,after=list[hi],list[lo]
   if (not before or t-before[1]>=.6) and (not after or after[1]-t>=.6) and #list<2048 then
    table.insert(list,lo,{t,v[2],v[4]})
   else
    -- No duplicate lease. Only annotate a coincident peak with the call.
    local hit=before and t-before[1]<=.12 and before or after and after[1]-t<=.12 and after
    if hit then hit[3]=v[4] end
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
  meter1178=tr._meter1177 or 4,origin1178=tr.beatOrigin or 0,
  solos={sha256=e.sha,duration=tr.duration,bpm=240/span,events={}},
  l={},h={},arrivals={},breaks={},phrases={},answers1178={}}
 structure(tr,r,a,mean,at,dt,n)
 lines(a,mean,at,dt,n,reg,dom,tr,r)
 local data=r.performancePage1177 and r.performancePage1177.roles1178
 local roles=data and V.require('DirectorStemRoles1178')
 if roles then roles.enrich(a,tr,r,data) end
 articulation(a,at,mean,dt,n)
 answers1178(a)
 local base=max(.04,mean(1,0,tr.duration))
 local line=1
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
  local percussion=mean(5,start,stop)
  local melodic=mean(9,start,stop)
  local support=unit(active*max(melodic,percussion))
  -- Preserve uncertainty. This is an audible lead register, never an
  -- instrument or singer identity. Carry measured repeated textures into
  -- the next answer without adding any light or flash authority.
  local root=row[9] and row[9]>0 and a.phrases[row[9]]
  local turn=lift<0 and -1 or 1
  if root and (row[10] or 0)>=.96 and abs(lift)<.12 then turn=-root.reply end
  local pressure=unit(.22+1.25*sw+.46*lift)
  if melodic>.60 and percussion<.42 then pressure=pressure*(1-.24*support) end
  -- Assign a role only when a measured phrase has clear evidence.
  -- Spectrum alone is never described as a named instrument.
  while a.solos.events[line] and a.solos.events[line].finish<=start do line=line+1 end
  local solo=a.solos.events[line]
  local part
  if active>.60 then
   if solo and min(stop,solo.finish)-max(start,solo.start)>=min(2.6,.35*(stop-start)) then
    part=solo.part1178 or 'lead'
   elseif percussion>.57 and hot[7]>.48 then part='drums'
   elseif hot[2]>.76 and hot[2]>hot[3]*1.4 then part='bass' end
  end
  if roles and active>.60 then part=roles.part(data,start,stop) or part end
  a.phrases[i]={part1178=part,drive=drive,air=air,pressure=pressure,reply=turn,lead1177=melodic,confidence1177=support}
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
   local weight=mean(4,l,z)*2+.32*mean(7,l,z)+.48*mean(6,l,z)+.20*mean(5,l,z)
   local pickup=v.pickup1177
   if pickup and z>pickup and l<min(t,pickup+.30) then weight=weight*.55 end
   -- A continuing melodic bed gains anticipation through the low
   -- withdrawal. Punchy builds answer changes in the drum envelope.
   local breath=unit((v.post[2]-mean(2,l,z)/max(.015,mean(1,l,z)))*1.4)
   local shift=unit(mean(5,l,z)-mean(5,l-v.bar*.5,z-v.bar*.5))
   v.curve[i]=unit(weight+(v.soft and .16*breath or .17*shift))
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
     followFinish=v.stop,bar=v.bar,meter1178=a.meter1178,settle=t-(v.soft and .09 or .16),holdUntil=t+.001,corrected=false,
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
