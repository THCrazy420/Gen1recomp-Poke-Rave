-- Pass1108: evidence-bound chapter/phrase intent for the EXISTING laser aim owner.
-- No optical authority, fabricated hits, additional controller or live decoder.
local M={VERSION='558-hierarchical-chapter-story-1'}
local min,max,floor,abs=math.min,math.max,math.floor,math.abs
local function finite(x)return type(x)=='number' and x==x and abs(x)<1e8 end
local function cap(x,a,b)return max(a,min(b,x))end
local function smooth(x)x=cap(x,0,1);return x*x*(3-2*x)end
-- The phase profiles control only distributed aim. Even the narrowest
-- ordinary phase retains distinct destinations. No common focus here.
local profiles={
 intro={width=.82,height=.74,motion=.62},theme_introduction={width=.98,height=.85,motion=.86},
 groove={width=1.02,height=.92,motion=.88},theme_development={width=1.12,height=1.05,motion=1},
 pre_build={width=1.02,height=.88,motion=.78},build={width=1.14,height=1.12,motion=1},
 false_drop={width=1,height=1,motion=0},pre_drop={width=1,height=1,motion=1},drop={width=1,height=1,motion=1},
 post_drop={width=1.22,height=1.02,motion=1},secondary_drop={width=1,height=1,motion=1},
 pre_breakdown={width=1,height=1,motion=1},breakdown={width=1,height=1,motion=1},
 bridge={width=1.06,height=.78,motion=.82},rebuild={width=1.10,height=.94,motion=.94},
 theme_return={width=1.06,height=1,motion=.92},climax={width=1,height=1,motion=1},
 pre_finale={width=1.17,height=1.08,motion=.88},finale={width=1,height=1,motion=1},
 outro={width=.91,height=.62,motion=.56}}
M.profiles=profiles
local function mean(a,i,j,k)
 local sum,count=0,0;for n=i,j do local r=a.rows[n];if r then sum=sum+r[k];count=count+1 end end
 return count>0 and sum/count or nil
end
local function sceneAt(plan,t)
 for _,s in ipairs(plan.scenes)do if t>=s.start and t<s.finish then return s end end
 return plan.scenes[#plan.scenes]
end
function M.compile(plan,pcm,phrase,cues,breaks)
 if not plan or not pcm or not phrase or pcm.sha256~=plan.identity or phrase.sha~=plan.identity or
   plan.source~='original_stereo_pcm' or plan.grid~='existing_grid' or not finite(pcm.barSeconds) or pcm.barSeconds<=0 or
   abs(pcm.duration-plan.duration)>.06 or abs(phrase.duration-plan.duration)>.06 then return nil end
 local bar=pcm.barSeconds;local rows={};local prev=0
 local function append(start,finish,phase,source,root,action)
  if finish<=start then return end
  local sc=sceneAt(plan,start+.00001);local rootScene=root and sceneAt(plan,phrase.rows[root][2]+.00001) or sc
  rows[#rows+1]={id=#rows+1,start=start,finish=finish,phase=phase,source=source,root=root,action=action,scene=sc and sc.index,rootScene=rootScene and rootScene.index}
 end
 -- Existing phrase book rows may cover only a subwindow of their chapter.
 -- Their ordinal is the original chapter index (see original score builder).
 -- Fill gaps with neutral groove, not guessed drops or fake-outs.
 for i,r in ipairs(phrase.rows)do
  if type(r)~='table' or not finite(r[2]) or not finite(r[3]) or not finite(r[5]) or not finite(r[6]) or r[2]<prev-.001 or r[3]<=r[2] or r[3]>plan.duration+.06 then return nil end
  local left=max(prev,r[2]);local right=min(plan.duration,r[3]);local act=r[1];local phase='groove';local root
  local bi=floor(left/bar)+1;local bj=floor((right-.001)/bar)+1
  local before=mean(pcm,bi-2,bi-1,1);local after=mean(pcm,bi,bj,1)
  local novel=mean(pcm,bi,bj,6) or 0
  if act=='entrance' and i==1 then phase='intro'
  elseif act=='introduce' and r[5]>=.55 and r[6]>0 then phase='theme_introduction';root=i
  elseif act=='reprise' and r[5]>=.55 and r[6]>=1 and r[6]<i and phrase.rows[r[6]] then phase='theme_return';root=r[6]
  elseif act=='resolve' and right>=plan.duration-4*bar then phase='outro'
  elseif act=='expand' and r[5]>=.55 and before and after and after>=before+.065 then phase='build'
  elseif act=='exchange' and r[5]>=.60 and novel>=.16 and r[6]==0 then phase='bridge'
  elseif (act=='develop' or act=='exchange') and r[5]>=.50 then phase='theme_development'
  end
  if left>prev+.000001 then append(prev,left,'groove','unclassified_phrase_gap',nil,'sustain')end
  append(left,right,phase,'sha_matched_recording_phrase',root,act);prev=right
 end
 if prev<plan.duration then append(prev,plan.duration,'groove','unclassified_phrase_gap',nil,'sustain')end
 if #rows==0 then return nil end
 -- A source-confirmed sustained lift is necessary for any drop variant.
 -- Relative dramatic role is a movement choice, not proof of a new attack.
 local drops={};local strongest
 for _,c in ipairs(cues)do if c.phase=='drop'then
  drops[#drops+1]=c
  if not strongest or c.strength>strongest.strength then strongest=c end
 end end
 for i,c in ipairs(drops)do
  local role=i>1 and 'secondary_drop' or 'drop'
  if c==strongest and c.arrival>=plan.duration*.45 and c.strength>=.72 then role='climax' end
  if i==#drops and plan.finale and abs(plan.finale[1]-c.arrival)<.000001 and c.arrival>=plan.duration*.68 then role='finale' end
  c.dramaticRole=role;c.dropOrdinal=i
 end
 return {rows=rows,drops=drops,breaks=breaks,bar=bar,duration=plan.duration,sha=plan.identity,allowHit=false,allowFlash=false,allowBlackout=false}
end
local function locate(rows,t)
 local lo,hi=1,#rows;while lo<=hi do local m=floor((lo+hi)/2);local r=rows[m];if t<r.start then hi=m-1 elseif t>=r.finish then lo=m+1 else return r end end
end
function M.at(book,t,phase,cue,withdrawal)
 if not book or not finite(t) or t<0 or t>=book.duration then return nil end
 local r=locate(book.rows,t);if not r then return nil end
 local kind=r.phase;local nextDrop,previous
 for _,c in ipairs(book.drops)do if c.start>t then nextDrop=c;break elseif c.finish<=t then previous=c end end
 if phase=='pre_drop' then kind='pre_drop'
 elseif phase=='drop_release' then kind=cue and cue.dramaticRole or 'drop'
 elseif phase=='pre_breakdown' or phase=='breakdown' or phase=='rebuild' or phase=='post_drop' then kind=phase
 elseif phase=='accent' then kind=r.phase -- event is subordinate to chapter
 elseif nextDrop and t>=nextDrop.start-book.bar*1.5 and (not previous or t>=previous.finish) then
  kind=nextDrop.dramaticRole=='finale' and 'pre_finale' or 'pre_build'
 end
 return {row=r,phase=kind,profile=profiles[kind],progress=smooth((t-r.start)/max(.01,r.finish-r.start)),nextDrop=nextDrop}
end
-- Same phase intent, different Directors. Angle offsets remain small for
-- restrained Underground; the larger movements are distributed translations.
local styleScale={headliner=1,laser_architect=.92,cinematic=.86,bass_destroyer=1,trance_dream=.94,underground=.68,chaos=1}
function M.distributed(ch,director,rank,u,sceneAction)
 local p=ch and ch.profile;if not p then return 1,1,u,0 end
 local scale=styleScale[director]or 1;local progress=ch.progress
 -- The existing scene owner has already chosen a resting pose or a
 -- reverse resolution curve. Blending a forward chapter clock into it
 -- makes rests drift and can reverse an outro. Keep chapter dimensions
 -- and the later bank-specific spectral gestures on top of this base.
 if sceneAction=='hold' or sceneAction=='resolve' then
  return 1+(p.width-1)*scale,p.height,u,0
 end
 local motion=p.motion*scale
 local direction=rank%2==0 and 1 or -1
 -- Ordered call/answer in a source 'exchange' passage, not inferred instruments.
 if ch.row.action=='exchange' then progress=smooth((progress-(rank%2)*.30)/.70) end
 local sweep=0
 if ch.phase=='theme_development' or ch.phase=='bridge' then sweep=direction*(progress-.5)*.40*motion
 elseif ch.phase=='theme_return' then sweep=(progress-.5)*.26*motion
 elseif ch.phase=='build' or ch.phase=='pre_build' or ch.phase=='pre_finale' then sweep=direction*progress*.24*motion end
 return 1+(p.width-1)*scale,p.height,cap(u*(1-motion)+progress*motion,0,1),sweep
end
-- Pass1125: compile a musical anticipation sentence only for an already
-- authenticated drop. Read-only measured bands and RMS shape its movement;
-- they do NOT certify a drop, beat, stem, silence, flash, or blackout.
local alphabet='0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_'
local decode={};for i=1,#alphabet do decode[alphabet:sub(i,i)]=(i-1)/63 end
local function mix(a,b,u)return a+(b-a)*u end
local buildStyles={
 headliner={turn=.48,lift=12,stagger=.10,order={0,1,2,3}},
 laser_architect={turn=.56,lift=8,stagger=.13,order={0,2,1,3}},
 cinematic={turn=.32,lift=14,stagger=.07,order={0,1,2,3}},
 bass_destroyer={turn=.46,lift=5,stagger=.08,order={2,0,3,1}},
 trance_dream={turn=.44,lift=13,stagger=.12,order={1,3,0,2}},
 underground={turn=.27,lift=6,stagger=.06,order={0,2,1,3}},
 chaos={turn=.61,lift=10,stagger=.14,order={1,3,0,2}}}
-- Same anticipation vocabulary using measured import bands.
function M.importBuild612(c,director)
 local v=c.source612
 local p,total,early,late,peak={0},0,0,0,0
 local steps=12
 for i=1,steps do
  local t=c.start+(c.settle-c.start)*(i-.5)/steps
  local j=min(32,max(1,floor(32*(t-v.begin)/(v.t-v.begin))+1))
  local w=v.curve[j]
  total=total+.65+1.05*w;p[i+1]=total
  if i<=4 then early=early+w*.25 elseif i>=9 then late=late+w*.25 end
  peak=math.max(peak,w)
 end
 for i=2,#p do p[i]=p[i]/total end
 return {steps=steps,progress=p,gather=cap(.30-.14*early,.18,.34),
  intensify=cap(.67-.18*(late-early),.52,.78),early=early,late=late,peak=peak,
  style=buildStyles[director],quiet=v.quiet,hushSpan=v.quiet and .20 or 0,
  source='measured_import_preparation',allowFlash=false,allowHit=false,allowBlackout=false}
end
function M.compileBuild575(c,pcm,band,wave,rate,director)
 local style=buildStyles[director]
 if not style or not c or c.phase~='drop' or not pcm or not band or not wave or
   pcm.sha256~=band.sha256 or pcm.sha256~=wave.sha256 or type(wave.bins)~='string' or
   not finite(rate) or rate<=0 or not finite(band.halfBarSeconds) or band.halfBarSeconds<=0 or
   not finite(pcm.barSeconds) or pcm.barSeconds<=0 or type(pcm.rows)~='table' or type(band.rows)~='table' or
   not finite(c.bar) or c.bar<=0 or not finite(c.start) or not finite(c.settle) or not finite(c.arrival) or c.start>=c.settle or c.settle>c.arrival then return nil end
 if not finite(pcm.duration) or not finite(band.duration) or not finite(wave.duration) or
   abs(pcm.duration-band.duration)>.09 or abs(pcm.duration-wave.duration)>.09 or
   c.start<0 or c.arrival>pcm.duration then return nil end
 local function rms(a,b)
  local sum,count=0,0
  -- Only samples whose complete bin ends before the original arrival.
  for j=math.max(1,math.ceil(a*rate)+1),math.min(#wave.bins,math.floor(b*rate)) do
   local v=decode[wave.bins:sub(j,j)]
   if v then sum=sum+v;count=count+1 end
  end
  return count>0 and sum/count or nil
 end
 local span=c.settle-c.start;local steps=12;local weights,total={},0
 local first,late,peak
 for i=1,steps do
  local a=c.start+span*(i-1)/steps;local b=c.start+span*i/steps
  local t=(a+b)*.5
  -- A bin that overlaps the hit is not valid buildup evidence. Use the
  -- latest complete spectral and PCM windows before it instead.
  local bi=math.min(math.floor(c.arrival/band.halfBarSeconds),floor(t/band.halfBarSeconds)+1)
  local pi=math.min(math.floor(c.arrival/pcm.barSeconds),floor(t/pcm.barSeconds)+1)
  local br=band.rows[bi];local pr=pcm.rows[pi]
  if not br or not pr or not finite(br[5]) or not finite(br[6]) or not finite(br[11]) or not finite(br[12]) or not finite(pr[5]) or not finite(pr[7]) then return nil end
  local air=cap((br[5]+br[6])*.5,0,1)
  local rise=cap((br[11]+br[12])*.5,0,1)
  local rhythm=cap(pr[7],0,1);local flux=cap(pr[5],0,1)
  local evidence=cap(.30*air+.30*rise+.22*rhythm+.18*flux,0,1)
  local w=.65+1.05*evidence
  weights[i]=w;total=total+w
  if i<=4 then first=(first or 0)+evidence/4 end
  if i>=9 then late=(late or 0)+evidence/4 end
  peak=math.max(peak or 0,evidence)
 end
 local progress={0};local accum=0
 for i=1,steps do accum=accum+weights[i];progress[i+1]=accum/total end
 progress[steps+1]=1
 -- Optional short suspension based on a sustained low amplitude window,
 -- never inferred from a single quiet sample or a generic phase name.
 local beat=c.bar/4
 local hushSpan=cap(beat*.55,.20,.38)
 local tail=rms(c.arrival-hushSpan,c.arrival)
 local prior=rms(math.max(c.start,c.arrival-beat*3),c.arrival-hushSpan)
 local hush=tail and prior and prior>=.12 and tail<=prior*.40 and tail<=.20
 local gather=cap(.30-.14*(first or 0),.18,.34)
 local intensify=cap(.67-.18*((late or 0)-(first or 0)),.52,.78)
 return {steps=steps,progress=progress,gather=gather,intensify=intensify,
  early=first,late=late,peak=peak,style=style,quiet=not not hush,
  hushSpan=hush and hushSpan or 0,source='sha_matched_prearrival_spectral_rms',
  allowFlash=false,allowHit=false,allowBlackout=false}
end
-- Pass1141. The hot motor paths only need numeric samples. Keep the
-- full named record for review tools and avoid one table per head.
function M.sample589(c,t,rank,compressionOnly)
 local a=c and c.build575
 if not a or not finite(t) then return nil end
 local u=cap((t-c.start)/math.max(.01,c.settle-c.start),0,1)
 local i=math.min(a.steps,floor(u*a.steps)+1);local f=u*a.steps-(i-1)
 local weighted=mix(a.progress[i],a.progress[i+1],f)
 local shaped=mix(u,weighted,.48)
 -- Explicit acceleration in anticipation without compromising the original
 -- late servo convergence. Bank offsets vanish before the final approach.
 local bank=a.style.order[(rank or 0)%4+1]
 local offset=a.style.stagger*(bank/3-.5)*4*u*(1-u)
 shaped=cap(shaped+offset,0,1)
 local legacy=u*u*u*(10+u*(-15+6*u));legacy=legacy^1.35
 local eased=shaped*shaped*shaped*(10+shaped*(-15+6*shaped));eased=eased^1.35
 local blend=.82*(1-smooth((u-.65)/.24))
 local compression=mix(legacy,eased,blend)
 if compressionOnly then return compression end
 -- Support choreography rises in a distinct ordered sweep, then holds
 -- through the exact arrival. No second shared point or extra flash.
 local bankStart=.08+bank*.07
 local rise=smooth((shaped-bankStart)/math.max(.01,.82-bankStart))
 local sign=(bank%2==0 and 1 or -1)
 if c.dramaticRole=='secondary_drop' then sign=-sign end
 return compression,sign*a.style.turn*rise,a.style.lift*rise,shaped,bank,u
end
function M.buildAt575(c,t,rank)
 local compression,turn,lift,shaped,bank,u=M.sample589(c,t,rank)
 if not compression then return nil end
 local a=c.build575
 local phase=u<a.gather and 'gather' or u<a.intensify and 'intensify' or 'final_focus'
 if a.quiet and t>=c.arrival-a.hushSpan and t<c.arrival then phase='suspension' end
 if t>=c.arrival then phase='release' end
 return {phase=phase,tension=shaped,compression=compression,
  turn=turn,lift=lift,bank=bank,
  quiet=a.quiet,source=a.source}
end
return M
