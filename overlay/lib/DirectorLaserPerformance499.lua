-- Source-timed laser PERFORMANCE inside the existing aim owner. This module
-- cannot alter brightness, shutter, geometry, optical widths, heads or clock.
-- Measured register transients and stable pitched partials are NOT stems or
-- a ground-truth polyphonic note score. Missing evidence means abstention.
local V=...
local M={VERSION='dev506-melodic-ensemble-loans-1',SCHEMA=1}
local min,max,abs,floor=math.min,math.max,math.abs,math.floor
local function finite(x)return type(x)=='number' and x==x and abs(x)<1e8 end
local function clamp(x,a,b)return max(a,min(b,x))end
local function smooth(x)x=clamp(x,0,1);return x*x*(3-2*x)end
-- Pair assignments are stable WORLD subbanks (existing 871 mapping). Each
-- pair has a contrasting movement. -1 is intentionally reserved/still.
-- p,low,high weights, preparation/release length, pair roles; artist grammar.
local styles={
 headliner={p=.14,l=.12,h=.085,prep=.73,rel=.58,gap=.93,threshold=.74,roles={1,1,2,2,1,1,3,3}},
 laser_architect={p=.17,l=.10,h=.12,prep=.68,rel=.50,gap=.82,threshold=.70,roles={1,2,3,1,2,3,1,3}},
 cinematic={p=.17,l=.065,h=.045,prep=.94,rel=.82,gap=1.35,threshold=.83,roles={1,1,0,2,1,1,0,3}},
 bass_destroyer={p=.09,l=.18,h=.075,prep=.68,rel=.52,gap=.91,threshold=.70,roles={2,2,1,2,2,2,3,1}},
 trance_dream={p=.16,l=.075,h=.085,prep=.84,rel=.72,gap=1.15,threshold=.79,roles={1,3,1,2,3,1,1,0}},
 underground={p=.085,l=.095,h=.065,prep=.74,rel=.63,gap=1.30,threshold=.84,roles={0,2,0,1,0,3,0,1}},
 chaos={p=.16,l=.13,h=.13,prep=.70,rel=.54,gap=.87,threshold=.72,roles={1,3,2,1,3,2,1,2}},
}
M.styles=styles
local atlas
local function source()
 if not atlas and type(V)=='table' and type(V.require)=='function' then atlas=V.require('DirectorLaserEventAtlas499') end
 return atlas
end
local function rows(text,n)
 local out={}
 if type(text)~='string' then return out end
 for line in text:gmatch('[^;]+')do
  local row={};for v in line:gmatch('[^,]+')do row[#row+1]=tonumber(v)end
  if #row==n then local valid=true;for i=1,n do if not finite(row[i]) then valid=false end end;if valid then out[#out+1]=row end end
 end
 return out
end
-- Binary lookup on disjoint, sorted intervals. No wall clock/camera state.
local function interval(a,t)
 local lo,hi=1,#a
 while lo<=hi do local mid=floor((lo+hi)/2);local r=a[mid];if t<r.start then hi=mid-1 elseif t>=r.finish then lo=mid+1 else return r end end
end
local function safeWindow(plan,a,b)
 for _,h in ipairs(plan.recordedHits489 or {})do
  if h[1]>b+2.5 then break end
  local guard=(h[3]>=.65 and (h[2]=='hit' or h[2]=='lift')) and 2.5 or .40
  if a<h[1]+.50 and b>h[1]-guard then return false end
 end
 return a>=0 and b<=plan.duration
end
local function insert(list,q,plan)
 if not safeWindow(plan,q.start,q.finish) then return end
 local prev=list[#list]
 if prev and q.start<prev.finish then return end
 list[#list+1]=q
end
-- Dev500: the actual pan servo uses a .18-second target filter followed
-- by acceleration-limited motion. These are conservative source-time planning
-- limits, not a hardware audio-latency estimate. Closely spaced evidence is
-- interpreted as one legato gesture instead of requesting impossible note poses.
local phrasing={
 headliner={spacing=.43,lead=.30,arc=.88,partner=.68,dialogue=1.00,turn=1},
 laser_architect={spacing=.38,lead=.29,arc=1.00,partner=.77,dialogue=1.00,turn=-1},
 cinematic={spacing=.56,lead=.35,arc=.94,partner=.63,dialogue=.68,turn=1},
 bass_destroyer={spacing=.43,lead=.30,arc=.72,partner=.66,dialogue=.88,turn=-1},
 trance_dream={spacing=.47,lead=.33,arc=1.00,partner=.81,dialogue=.79,turn=1},
 underground={spacing=.58,lead=.35,arc=.65,partner=.61,dialogue=.65,turn=-1},
 chaos={spacing=.40,lead=.30,arc=.95,partner=.74,dialogue=1.00,turn=-1},
}
-- Use absolute relative pitch within the same observed phrase. Short events
-- stay in the analysis record but cannot demand separate motor arrivals.
local function develop(book)
 local cfg=phrasing[book.director];book.phrasing500=cfg
 local counts={0,0,0};local ranks={}
 for i,role in ipairs(book.roles)do if role>0 then counts[role]=counts[role]+1;ranks[i]=counts[role] end end
 book.ranks500=ranks;book.counts500=counts
 -- A recording-relative pitch center gives isolated pitched events a distinct
 -- register pose too, rather than mapping every single-note phrase to zero.
 local pitches={};for _,q in ipairs(book.parts[1])do for _,v in ipairs(q.notes)do pitches[#pitches+1]=v.pitch end end
 table.sort(pitches);local center=pitches[max(1,floor((#pitches+1)*.5))] or 66
 book.pitchCenter500=center
 for _,q in ipairs(book.parts[1])do
  local notes=q.notes;local first=notes[1];local base=clamp((first.pitch-center)/18,-1,1)*.28
  local knots={{source=first.start,arrival=q.arrival,begin=q.start,pitch=first.pitch,contour=base,amp=first.amp,id=first.id}};local last=knots[1]
  local lo,hi=first.pitch,first.pitch
  for _,v in ipairs(notes)do lo=min(lo,v.pitch);hi=max(hi,v.pitch)end
  local range=max(6,hi-first.pitch,first.pitch-lo)
  for i=2,#notes do
   local v=notes[i];local change=(v.pitch-last.pitch)/range
   if v.start-last.source>=cfg.spacing and abs(change)>.04 then
    -- A larger contour step earns longer preparation. Previous arrivals
    -- cannot be overwritten, and knots can never leave the original lease.
    local lead=min(cfg.lead+.06*min(1,abs(change)),(v.start-last.source)*.70)
    local arrival=v.start-lead
    local begin=max(last.source,arrival-min(.34,.20+.10*abs(change)))
    if arrival-begin>=.14 then
     local k={source=v.start,arrival=arrival,begin=begin,pitch=v.pitch,contour=base+.72*clamp((v.pitch-first.pitch)/range,-1,1),amp=v.amp,id=v.id}
     knots[#knots+1]=k;last=k
    end
   end
  end
  q.knots500=knots;q.range500=range
 end
 -- A two-role dialogue is admitted only from the already selected measured
 -- peaks, with a real ordered separation. Near-simultaneous hits instead
 -- share a coordinated direction. Never add notes, pulses, or active time.
 local events={};for role=2,3 do for _,q in ipairs(book.parts[role])do events[#events+1]=q end end
 table.sort(events,function(a,b)if a.peak==b.peak then return a.role<b.role end return a.peak<b.peak end)
 local prev,turns,history=nil,{1,1,1},{}
 for _,q in ipairs(events)do
  local h=history[q.role] or {};local last=h.last;local gap=last and q.peak-last.peak
  -- Pass the lead only on a measured recurring rhythmic interval, not on
  -- every transient. A lone or irregular event keeps its committed leader.
  if gap and h.gap and gap>=.35 and gap<=2.2 and abs(gap-h.gap)<=max(.075,.14*gap) and last.confidence>=.80 and q.confidence>=.80 and counts[q.role]>1 then
   turns[q.role]=turns[q.role]%counts[q.role]+1;q.relay500=true
  end
  q.turn500=turns[q.role];history[q.role]={last=q,gap=gap}
  if prev then
   local gap=q.peak-prev.peak
   if prev.role~=q.role and gap>=.28 and gap<=1.65 and prev.confidence>=.80 and q.confidence>=.80 then
    q.answer500=prev.id;q.answerRole500=prev.role;q.direction500=-(prev.direction500 or cfg.turn)
   elseif prev.role~=q.role and gap>=0 and gap<.12 then
    q.unison500=prev.id;q.direction500=prev.direction500 or cfg.turn
   end
  end
  if not q.direction500 then q.direction500=cfg.turn end
  -- Mirror only the answering side of a measured, closely spaced phrase.
  if q.respondsTo1178 then q.direction500=-q.direction500 end
  prev=q
 end
 return book
end
-- Whole-song memory of observed partial contours. Rehearse already admitted
-- leases, including adjacent leases separated by a short real rest. No lease,
-- note, clock, shutter, intensity, or source event is added or retimed.
local function developMemory501(book)
 local cfg=book.phrasing500
 local part=book.parts[1]
 local function descriptor(i,j,notes)
  local n=#notes;if n<3 or n>8 then return end
  local span=notes[n].start-notes[1].start
  if span<.65 or span>11.0 then return end
  local lo,hi,confidence,strength=notes[1].pitch,notes[1].pitch,0,0
  local signs,distinct={},{};local moving=0
  for k,v in ipairs(notes)do
   if v.confidence<.76 or n==3 and v.confidence<.84 then return end
   confidence=confidence+v.confidence;strength=strength+v.amp
   lo=min(lo,v.pitch);hi=max(hi,v.pitch)
   if k>1 then
    local d=v.pitch-notes[k-1].pitch;local gap=v.start-notes[k-1].start
    if gap<.18 or gap>3.5 then return end
    signs[#signs+1]=d>0 and '+' or d<0 and '-' or '0'
    if d~=0 then moving=moving+1;distinct[d]=true end
   end
  end
  if moving<2 or hi-lo<3 or next(distinct)==nil then return end
  if n==3 then local count=0;for _ in pairs(distinct)do count=count+1 end;if count<2 then return end end
  return {i=i,j=j,notes=notes,span=span,confidence=confidence/n,strength=strength/n,range=max(6,hi-notes[1].pitch,notes[1].pitch-lo),key=n..table.concat(signs),time=notes[1].start,finish=notes[n].finish}
 end
 local function similarity(a,b)
  if b.time-a.finish<6 or b.time-a.time<8 then return end
  local ratio=b.span/a.span;if ratio<.82 or ratio>1.20 then return end
  local n=#a.notes;local pErr,tErr,dErr=0,0,0
  for k=1,n do
   local x,y=a.notes[k],b.notes[k];local pd=abs((x.pitch-a.notes[1].pitch)-(y.pitch-b.notes[1].pitch))
   if pd>(n==3 and 0 or 1) then return end
   local td=abs((x.start-a.time)*ratio-(y.start-b.time));if td>max(.085,(n==3 and .045 or .085)*b.span) then return end
   local dd=abs((x.finish-x.start)*ratio-(y.finish-y.start));if dd>max(.16,.60*(y.finish-y.start)) then return end
   pErr=pErr+pd;tErr=tErr+td;dErr=dErr+dd
  end
  if pErr/n>.65 or tErr/n>max(.06,.045*b.span) then return end
  return 1-.22*pErr/n-.32*tErr/(n*b.span)-.10*dErr/(n*b.span)
 end
 local history={};local matches=0
 local function compatible(w,root)
  for i=w.i,w.j do
   local m=part[i].motif501
   -- A first exemplar is immutable once committed. An overlapping shorter
   -- or longer match cannot rebase all its previous returns.
   if m and (m.root~=root or m.returning or m.first~=w.time or m.finish~=w.finish or m.n~=#w.notes or m.leases~=w.j-w.i+1) then return false end
  end
  return true
 end
 local function apply(w,root,returning)
  local dynamics=returning and clamp(w.strength/max(root.strength,1e-6),.85,1.15) or 1
  for i=w.i,w.j do
   local q=part[i]
   q.motif501={root=root.notes[1].id,anchor=w.notes[1].pitch,range=root.range,first=w.time,finish=w.finish,n=#w.notes,leases=w.j-w.i+1,returning=returning,dynamics=dynamics}
  end
 end
 for i=1,#part do
  if not part[i].motif501 then
   local windows={};local notes={}
   for j=i,min(#part,i+4) do
    local q=part[j];local previous=notes[#notes]
    if q.motif501 or previous and (q.notes[1].start-previous.finish>2.6 or q.notes[#q.notes].finish-notes[1].start>12) or #notes+#q.notes>8 then break end
    for _,v in ipairs(q.notes)do notes[#notes+1]=v end
    local snapshot={};for k,v in ipairs(notes)do snapshot[k]=v end
    local w=descriptor(i,j,snapshot);if w then windows[#windows+1]=w end
   end
   local winner,match,score
   for j=#windows,1,-1 do
    local w=windows[j]
    for _,a in ipairs(history[w.key] or {})do
     if compatible(a,a.notes[1].id) then
      local s=similarity(a,w)
      if s and (not score or s>score+.000001) then winner,match,score=w,a,s end
     end
    end
    if winner then break end -- longest independently supported motif wins
   end
   if winner then
    apply(match,match,false);apply(winner,match,true);matches=matches+1
   end
   for _,w in ipairs(windows)do
    local bucket=history[w.key] or {};history[w.key]=bucket
    bucket[#bucket+1]=w;if #bucket>48 then table.remove(bucket,2)end -- keep initial exemplar, bound cost
   end
  end
 end
 book.motifMatches501=matches
 -- A repeated alternating four-event cadence is stronger evidence than an
 -- isolated pair. Keep dev500 directions/roles; only develop the qualified
 -- conversation's complementary depth/release, not an extra rhythmic hit.
 local events={};for role=2,3 do for _,q in ipairs(book.parts[role])do events[#events+1]=q end end
 table.sort(events,function(a,b)if a.peak==b.peak then return a.role<b.role end return a.peak<b.peak end)
 local cadences=0
 for i=4,#events do
  local a,b,c,d=events[i-3],events[i-2],events[i-1],events[i]
  local x,y,z=b.peak-a.peak,c.peak-b.peak,d.peak-c.peak
  if a.role==c.role and b.role==d.role and a.role~=b.role and x>=.28 and y>=.28 and z>=.28 and max(x,y,z)<=1.65 and abs(x-z)<=max(.085,.16*x) and a.confidence>=.80 and b.confidence>=.80 and c.confidence>=.80 and d.confidence>=.80 and b.answer500==a.id and c.answer500==b.id and d.answer500==c.id then
   -- Only these already-realized leases, never the intervening silent gap.
   local root=a.cadence501 and a.cadence501.root or (a.role..':'..a.id)
   for _,q in ipairs({a,b,c,d})do if not q.cadence501 then q.cadence501={root=root,phase=q.role==a.role and 1 or 2,period=x+y};cadences=cadences+1 end end
  end
 end
 book.cadenceEvents501=cadences
 return book
end

-- Dev502: select an independent *observed pitched-partial contour*, not an
-- instrument. Harmonic and common-family veto also checked during analysis.
-- Only already-admitted primary leases can own counterpoint; no extra lease,
-- flash, note accent, authority or motion lane is created.
local function harmonic502(a,b)
 local r=2^(abs(a-b)/12)
 for k=1,6 do if abs(12*math.log(r/k)/math.log(2))<.45 then return true end end
 return false
end
local function developCounterline502(book,source)
 local idmap={};local list={};local count=0
 for _,q in ipairs(book.parts[1])do for _,n in ipairs(q.notes)do idmap[n.id]={q=q,n=n} end end
 for _,r in ipairs(rows(source.c,6))do
  local id,a,b,p,g,c=unpack(r);local owner=idmap[id];local n=owner and owner.n
  if n and id==floor(id) and p==floor(p) and p>=48 and p<=88 and abs(p-n.pitch)>=4 and not harmonic502(p,n.pitch) and c>=.78 and c<=1 and g>=.22 and g<=1 and a>=n.start-.0001 and b<=n.finish+.0001 and b-a>=.13 then
   list[#list+1]={q=owner.q,n=n,a=a,b=b,p=p,g=g,c=c}
  end
 end
 table.sort(list,function(a,b)if a.a==b.a then return a.p<b.p end return a.a<b.a end)
 local function qualifies(a,b)
  if b.a<a.b-.0001 or b.a-a.b>1.30 or b.a-a.a<.24 or b.a-a.a>2.2 then return false end
  local lead=b.n.pitch-a.n.pitch;local counter=b.p-a.p
  -- A constant parallel interval may be an unresolved harmonic or doubled
  -- voice. Require distinct pitch motion (or distinct sustained vs moving).
  if abs(lead-counter)<2 or max(abs(lead),abs(counter))<2 or abs(counter)>12 then return false end
  if a.q==b.q and abs(counter)<2 then return false end
  if a.q~=b.q and b.q.start<a.q.finish then return false end
  return true
 end
 local function add(v,anchor,root)
  local q=v.q;local begin=max(q.start,v.a-.48);local arrival=max(begin+.18,v.a-.22)
  local finish=min(q.finish,v.b+.38);local hold=min(finish-.14,max(v.a+.06,v.b-.03))
  if arrival>hold or finish-hold<.13 or begin>=finish then return false end
  -- Dev503: preserve dev502's complete admission decision, original source
  -- timestamps and release; rehearse the already qualified preparation with
  -- additional motor settling time. Never start outside the parent lease.
  -- No runtime clock offset, darkness/ownership change or new event.
  local previousBegin,previousArrival=begin,arrival
  begin=max(q.start,v.a-.70)
  arrival=max(begin+.18,v.a-.36)
  if arrival>hold or arrival<=begin then begin,arrival=previousBegin,previousArrival end
  local a=q.counter502 or {};q.counter502=a
  a[#a+1]={root=root,begin=begin,arrival=arrival,hold=hold,finish=finish,pitch=v.p,primary=v.n.pitch,source=v.a,sourceEnd=v.b,confidence=v.c,amp=v.g,contour=clamp((v.p-anchor)/12,-1,1),anchor=anchor}
  return true
 end
 -- Rehearse pairs disjointly. Extend a qualified sequence up to four
 -- observations, but retain any genuine gap; no movement between leases.
 local i=1
 while i<#list do
  local a,b=list[i],list[i+1]
  if qualifies(a,b) then
   local j=i+1;while j<#list and j-i<3 and qualifies(list[j],list[j+1]) do j=j+1 end
   -- Pair must be complete, with feasible preparations on both members.
   local root=a.n.id..':'..string.format('%.4f',a.a);local accepted={}
   for k=i,j do local v=list[k];if add(v,a.p,root) then accepted[#accepted+1]=v end end
   if #accepted~=j-i+1 then
    for _,v in ipairs(accepted)do local q=v.q;table.remove(q.counter502);if #q.counter502==0 then q.counter502=nil end end
   else count=count+1 end
   i=j+1
  else i=i+1 end
 end
 book.counterPhrases502=count;book.counterObservations502=#list
 return book
end
-- Continuous, bounded counterline request. A separate partial never takes
-- the lead head away from its original committed melody. For overlapping
-- preparatory tails within one lease, weighted average prevents overshoot.
local function counterAt502(q,t)
 if not q.counter502 then return 0,0 end
 local w,sum=0,0
 for _,k in ipairs(q.counter502)do
  if t>k.begin and t<k.finish then
   local v=t<k.arrival and smooth((t-k.begin)/(k.arrival-k.begin)) or (t<=k.hold and 1 or smooth((k.finish-t)/(k.finish-k.hold)))
   v=v*k.amp*k.confidence;w=w+v;sum=sum+v*(.24*clamp((k.anchor-k.primary)/18,-1,1)+.76*k.contour)
  end
 end
 return w>0 and sum/w or 0,min(1,w)
end

-- Dev505: scene-committed support-bank loans, in the existing eight-world-bank
-- score. A rhythmically evidenced repeated gesture can borrow one inactive
-- partner from another voice, but never its leader or a reserved bank.
local function assignRoles505(book,plan)
 local loans=0;local scenes=0
 local function intersects(part,a,b)
  for _,q in ipairs(part)do if q.start>=b then break end;if q.finish>a then return true end end
  return false
 end
 for _,sc in ipairs(plan.scenes or {})do
  if (sc.confidence or 0)>=.65 and sc.finish-sc.start>=3 and (sc.action=='develop' or sc.action=='open' or sc.action=='reprise') then
   local winner,score,chosen=nil,-1,nil
   for role=2,3 do
    local eligible={};local confidence=0;local related=0
    for _,q in ipairs(book.parts[role])do
     if q.start>=sc.finish then break end
     if q.start>=sc.start and q.finish<=sc.finish and q.confidence>=.80 then
      eligible[#eligible+1]=q;confidence=confidence+q.confidence
      if q.cadence501 or q.relay500 then related=related+1 end
     end
    end
    if #eligible>=2 and related>=1 then
     for bank=1,8 do
      local donor=book.roles[bank]
      if donor>0 and donor~=role and (book.ranks500[bank]or 0)>=2 and not intersects(book.parts[donor],sc.start-.20,sc.finish+.20) then
       local value=related+.25*confidence+.001*(book.ranks500[bank]or 0)
       if value>score then winner={role=role,bank=bank,donor=donor,scene=sc.index};score=value;chosen=eligible end
      end
     end
    end
   end
   if winner then
    scenes=scenes+1
    for _,q in ipairs(chosen)do q.borrow505=winner;loans=loans+1 end
   end
  end
 end
 book.roleLoans505=loans;book.roleLoanScenes505=scenes
 return book
end
-- Dev506: choose a single scene-level melodic supporter only in a scene
-- without a 505 rhythmic loan. Preserve all old decisions; never borrow
-- a leader, reserved bank, or a bank whose original voice is active nearby.
local function assignMelodic506(book,plan)
 local count,scenes=0,0
 local function intersects(part,a,b)
  for _,q in ipairs(part) do if q.start>=b then break end;if q.finish>a then return true end end
  return false
 end
 for _,sc in ipairs(plan.scenes or {})do
  if (sc.confidence or 0)>=.65 and sc.finish-sc.start>=3 and (sc.action=='develop' or sc.action=='open' or sc.action=='reprise') then
   local occupied=false
   for role=2,3 do for _,q in ipairs(book.parts[role])do if q.start>=sc.finish then break end;if q.borrow505 and q.borrow505.scene==sc.index then occupied=true;break end end end
   local eligible,seen,observations={},{},{}
   if not occupied then
    for _,q in ipairs(book.parts[1])do
     if q.start>=sc.finish then break end
     if q.start>=sc.start and q.finish<=sc.finish then
      for _,v in ipairs(q.notes)do if v.confidence>=.78 and v.finish-v.start>=.15 then observations[#observations+1]={q=q,v=v} end end
     end
    end
    for i=2,#observations do
     local a,b=observations[i-1],observations[i];local gap=b.v.start-a.v.start;local interval=abs(b.v.pitch-a.v.pitch)
     if gap>=.24 and gap<=2.6 and interval>=2 and interval<=12 and b.v.start>=a.v.finish-.02 then
      for _,x in ipairs({a,b})do if not seen[x.q] then seen[x.q]=true;eligible[#eligible+1]=x.q end end
     end
    end
   end
   -- A measured contour can span separate leases, but the original rests
   -- and event boundaries stay intact. Reject repeated pitches or isolated notes.
   if #eligible>0 then
    local bank,rank=nil,0
    for i=1,8 do local role=book.roles[i];local rr=book.ranks500[i]or 0
     if role>=2 and rr>=2 and rr>rank and not intersects(book.parts[role],sc.start-.20,sc.finish+.20)then bank,rank=i,rr end
    end
    if bank then
     local loan={role=1,bank=bank,donor=book.roles[bank],scene=sc.index}
     for _,q in ipairs(eligible)do q.borrow506=loan;count=count+1 end
     scenes=scenes+1
    end
   end
  end
 end
 book.melodicLoans506=count;book.melodicScenes506=scenes
 return book
end
-- Only a book created for a measured import can request the same optional
-- family hue treatment as the catalogue. A copied name, source label or
-- hash is not proof. Weak keys cannot retain a retired score or decoder.
local imports1178=setmetatable({},{__mode='k'})
local reader1178,music1178
function M.palette1178(book,tr,t)
 local a=imports1178[book]
 if not (a and a==book.import612 and a.verified==true and a.file==book.path and
    a.sha==book.sha and a.duration==book.duration and t>=0 and t<a.duration and
    type(tr)=='table' and (tr.sourceKind=='imported' or tr.sourceKind=='linked')) then return false end
 reader1178=reader1178 or V.require('DirectorImportPerformance612')
 music1178=music1178 or V.require('CustomMusic')
 return reader1178.matches(a,tr) and not music1178.silenceAt(tr,t)
end
-- Build one immutable performance from the same authenticated recording and
-- committed Director plan. Never borrow from a filename-only import.
function M.compile(path,sha,plan,override,import)
 local a=not import and (override or source())
 local s=import or (a and a.tracks and a.tracks[path])
 if import and (plan.source~='cached_import_spectral_texture' or import.file~=path or plan.import612~=import) then return nil end
 local p=plan and styles[plan.director]
 if not s or not p or not finite(s.duration) or type(sha)~='string' or (not import and #sha~=64) or s.sha~=sha or plan.identity~=sha or not finite(plan.duration) or abs(s.duration-plan.duration)>.09 then return nil end
 local out={sha=sha,path=path,director=plan.director,duration=plan.duration,roles=p.roles,parts={{},{},{}},solo={},source=import and 'measured_import_events_612' or 'recording_spectral_events_499',import612=import,allowFlash=false,allowHit=false}
 if import then imports1178[out]=import end
 local previous,previousEnd=nil,-100
 local run={};local remembered={}
 local function closeRun()
  if #run==0 then return end
  local first,last=run[1],run[#run]
  local t,e=first.start,last.finish
  local prep=max(.67,min(p.prep,max(.67,(e-t)*.55)));local hold=max(t+.18,e-.05)
  local q={start=t-prep,arrival=t-.30,peak=t,hold=hold,finish=hold+p.rel,id=first.id,pitch=first.pitch,delta=first.delta,amp=first.amp,role=1,confidence=first.confidence,notes=run}
  -- Relative pitch-interval and timing signature; only claim a recurrence
  -- of the observed contour, never a named melody or song-section identity.
  local key=nil
  if #run>=3 then
   local sig={};for j=2,#run do
    sig[#sig+1]=tostring(run[j].pitch-run[j-1].pitch)..':'..tostring(floor((run[j].start-run[j-1].start)/.08+.5))
   end
   key=table.concat(sig,'|');local root=remembered[key]
   if root and t-root.peak>=2 then
    q.recalledFrom=root.id;q.recalledContour=true
    -- Recognition preserves group identities. A returning contour receives
    -- a modest style-dependent development in the same movement vocabulary.
    q.variation=plan.director=='cinematic' and .92 or plan.director=='underground' and .90 or 1.08
   end
  end
  local n=#out.parts[1];insert(out.parts[1],q,plan)
  if key and #out.parts[1]>n and not remembered[key] then remembered[key]=q end
  run={}
 end
 for i,r in ipairs(rows(s.p,6))do
  local t,e,n,g,c,edge=unpack(r)
  if t>=0 and e>t and e-t>=.15 and e<=plan.duration+.01 and n>=48 and n<=88 and c>=.66 and c<=1 and g>=0 and g<=1 then
   local delta=(previous and t-previousEnd<1.4) and clamp((n-previous)/9,-1,1) or 0
   local amp=p.p*(.55+.45*g)*c
   -- Only join adjacent evidence with a short measured gap and enough time
   -- for a new target. Otherwise use a genuine release and rest.
   local last=run[#run]
   if last and (t-last.finish>.20 or t-last.start<.18 or e-run[1].start>6.5 or #run>=8 or not safeWindow(plan,run[1].start-p.prep,e+p.rel)) then closeRun() end
   run[#run+1]={start=t,finish=e,id=i,pitch=n,delta=delta,amp=amp,confidence=c}
   -- Sparse solo eligibility is stricter and independent of motion selection.
   if edge==1 and c>=.82 and safeWindow(plan,t,min(e,t+.28)) then
    out.solo[#out.solo+1]={start=t,finish=min(e,t+.28),id=i,pitch=n,confidence=c}
   end
   previous=n;previousEnd=e
  end
 end
 closeRun()
 local budgets={headliner={3,2},laser_architect={3,3},cinematic={1,1},bass_destroyer={4,2},trance_dream={2,3},underground={1,2},chaos={3,3}}
 local scenes=plan.scenes or {{start=0,finish=plan.duration,action='develop',confidence=1}}
 for role=2,3 do
  local text=role==2 and s.l or s.h
  local list=import and text or rows(text,2);local at=1
  for _,sc in ipairs(scenes)do
   local candidates={};local width=sc.finish-sc.start
   local limit=max(1,math.ceil(width/7.5*budgets[plan.director][role-1]))
   if sc.action=='hold' or sc.action=='resolve' or (sc.confidence or 1)<.55 then limit=0 end
   if sc.action=='thin' then limit=min(limit,role==2 and 1 or 0) end
   if sc.action=='establish' then limit=min(limit,2) end
   while at<=#list and list[at][1]<sc.finish do
    local r=list[at];local t,g=unpack(r)
    if limit>0 and t>=sc.start and g>=p.threshold and g<=1 then
     local a,b=t-p.prep,t+.075+p.rel
     if a>=sc.start and b<=sc.finish and safeWindow(plan,a,b) then
      candidates[#candidates+1]={start=a,arrival=t-.30,peak=t,hold=t+.075,finish=b,id=at,role=role,amp=(role==2 and p.l or p.h)*g*((sc.action=='thin' or sc.action=='establish')and .80 or 1),delta=0,confidence=g,scene=sc.index,respondsTo1178=import and r[3] or nil}
     end
    end
    at=at+1
   end
   -- Rehearse candidates as a scene ensemble. Choose strong observations
   -- with separation rather than immediately scheduling the first eligible hit.
   local selected={}
   for k=1,limit do
    local winner,best=nil,-1e9
    for j,q in ipairs(candidates)do
     local spacing=width
     local free=true
     for _,v in ipairs(selected)do
      if q.start<v.finish and q.finish>v.start or abs(q.peak-v.peak)<p.gap then free=false;break end
      spacing=min(spacing,abs(q.peak-v.peak))
     end
     if free then local val=q.confidence+.09*min(1,spacing/max(.1,width*.5))+(q.respondsTo1178 and .16 or 0);if val>best then best=val;winner=j end end
    end
    if not winner then break end
    selected[#selected+1]=table.remove(candidates,winner)
   end
   table.sort(selected,function(a,b)return a.peak<b.peak end)
   for _,q in ipairs(selected)do insert(out.parts[role],q,plan) end
  end
 end
 return assignMelodic506(assignRoles505(developCounterline502(developMemory501(develop(out)),s),plan),plan)
end
-- Only the private story reader uses the read-only empty voices. All
-- authoring, dynamic role loans and public samples keep isolated records.
local idle1175={}
for i=1,3 do idle1175[i]={role=i,weight=0,pan=0,reach=0,tilt=0} end
function M.sample(book,t,amount,dynamic505,dynamic506,storyReader)
 local compact=storyReader and not dynamic505 and not dynamic506
 if not book or not finite(t) or not finite(amount) or amount<=0 or t<0 or t>=book.duration then return nil end
 local amp=clamp(amount,0,1);local active={nil,nil,nil};local weights={nil,nil,nil};local any=false
 for i=1,3 do
  local q=interval(book.parts[i],t)
  if q then
   -- Rhythmic targets complete earlier within the existing lease to let the real pan servo settle.
   local arrival=i==1 and q.arrival or max(q.start+.18,q.arrival-0.14);local u=t<arrival and smooth((t-q.start)/(arrival-q.start)) or (t<=q.hold and 1 or smooth((q.finish-t)/(q.finish-q.hold)))
   if u>0 then active[i]=q;weights[i]=u;any=true end
  end
 end
 if not any then return nil end
 local result={time=t,source=book.source,sha=book.sha,events=active,banks={nil,nil,nil,nil,nil,nil,nil,nil},allowFlash=false,allowHit=false}
 for i=1,8 do
  local role=book.roles[i];local e=active[role];local w=weights[role] or 0;local side=i%2==0 and 1 or -1
  local pan,reach,tilt=0,0,0
  if e then
   local g=e.amp*w*amp
   local cfg=book.phrasing500;local rank=book.ranks500[i] or 1
   -- Stable ranks within each role are world-space performers, not screen
   -- ordering. Use distinct partner movement without inventing new fixtures.
   local leader=rank==1;local partner=leader and 1 or cfg.partner
   local polarity=rank%2==0 and -1 or 1
   side=polarity*cfg.turn
   if role==1 then
    local contour=0;local knots=e.knots500;local a=knots[1];contour=a.contour;local strength=a.amp
    for j=2,#knots do
     local b=knots[j]
     if t<b.begin then break end
     if t<b.arrival then
      local u=smooth((t-b.begin)/max(.001,b.arrival-b.begin))
      contour=a.contour+(b.contour-a.contour)*u;strength=a.amp+(b.amp-a.amp)*u;break
     end
     a=b;contour=b.contour;strength=b.amp
    end
    -- Interpolate the same motif-relative pose through the *existing* knots.
    -- This keeps a returning transposed contour recognizable across leases.
    local motif=e.motif501
    if motif then
     local function pose(k)
      local anchor=clamp((motif.anchor-book.pitchCenter500)/18,-1,1)*.18
      return anchor+.64*clamp((k.pitch-motif.anchor)/motif.range,-1,1)
     end
     local k=knots[1];local m=pose(k)
     for j=2,#knots do
      local b=knots[j];if t<b.begin then break end
      if t<b.arrival then m=m+(pose(b)-m)*smooth((t-b.begin)/max(.001,b.arrival-b.begin));break end
      m=pose(b)
     end
     contour=contour*.35+m*.65
    end
    local develop=e.recalledContour and (e.variation or 1) or 1
    -- Dynamics affect supporting geometry, not lamp intensity. A recalled
    -- phrase develops only as its measured relative strength changes.
    g=min(.18,strength*develop)*w*amp
    -- Pitch displacement is cumulative, so repeated rising steps actually
    -- continue rising. Counter-moving partners trace complementary arcs.
    local spread=.45+.30*abs(contour)
    pan=side*g*spread*partner + polarity*g*.25*contour*cfg.arc
    local expression=motif and (1+(motif.dynamics-1)*(leader and .25 or .8)) or 1
    reach=g*(.20+.25*contour)*partner*expression
    tilt=g*(.12+.50*contour)*cfg.arc
    if not leader and rank%2==0 then
     local counter,weight=counterAt502(e,t)
     if weight>0 then
      -- The counter-performer interprets a distinct measured pitch path,
      -- with style-specific scale. Preserve original pose on boundaries.
      local blend=weight*cfg.partner*(motif and .48 or .68)
      tilt=tilt+blend*(g*(.12+.50*counter)*cfg.arc-tilt)
      reach=reach+blend*(g*(.20+.25*counter)*partner*expression-reach)
      pan=pan+blend*(side*g*(.45+.30*abs(counter))*partner+polarity*g*.25*counter*cfg.arc-pan)
     end
    end
   else
    local isLead=rank==e.turn500
    local emphasis=isLead and 1 or cfg.partner
    local direction=e.direction500 or cfg.turn
    -- A reply complements the preceding register gesture. Unison shares
    -- its direction, but lower/upper register retain different depth paths.
    local turn=e.answer500 and cfg.dialogue or .78
    local arrival=max(e.start+.18,e.arrival-0.14);local arrive=smooth((t-e.start)/max(.001,arrival-e.start))
    -- At the measured event complete a directional accent rather than
    -- merely holding the same prepared pose for the entire interval.
    local articulation=.76+.24*arrive
    if role==2 then
     pan=side*g*.78*emphasis*direction*articulation
     reach=-g*.74*emphasis*(.80+.20*arrive)
     tilt=-g*.26*emphasis
    else
     pan=side*g*.85*emphasis*direction*articulation
     reach=g*(.25+.14*arrive)*emphasis
     tilt=g*(.16+.13*arrive)*emphasis*turn
    end
    if e.cadence501 then
     -- Complementary spatial depth as the musical answer passes between
     -- banks; no added accent, and zero extra displacement at lease edges.
     local phase=e.cadence501.phase==1 and -1 or 1
     local tail=smooth((t-e.hold)/max(.001,e.finish-e.hold))
     local contrast=(.12+.16*tail)*cfg.dialogue*emphasis
     reach=reach+phase*g*contrast
     pan=pan*(1-.12*tail*cfg.dialogue)
    end
   end
  end
  result.banks[i]=(compact and not e and idle1175[role]) or {role=role,weight=w*amp,pan=pan,reach=reach,tilt=tilt,event=e and e.id or nil,peak=e and e.peak or nil}
 end
 -- Role loans enter and leave with the original event's C1 envelope.
 -- The old fixed-role sample remains available to the independent critic.
 if dynamic505==true then
  for role=2,3 do
   local e=active[role];local loan=e and e.borrow505
   if loan and not active[loan.donor] then
    local ref=nil
    for i,b in ipairs(result.banks)do if b.role==role and (book.ranks500[i]or 0)==1 then ref=b;break end end
    local old=result.banks[loan.bank]
    if ref and old and old.weight==0 then
     local strength=.65*book.phrasing500.partner
     result.banks[loan.bank]={role=role,weight=ref.weight*strength,pan=-ref.pan*strength,reach=ref.reach*strength,tilt=-ref.tilt*strength,event=e.id,peak=e.peak,loan505=true,originalRole505=loan.donor}
     result.dynamic505=true
    end
   end
  end
 end
 -- Only a supporting performer gains a complementary contour. It inherits
 -- the existing C1 event envelope, not a new hit or flash. Counterline
 -- interpretation is used only where 502 already qualified independent evidence.
 if dynamic506==true and dynamic505==true then
  local e=active[1];local loan=e and e.borrow506
  if loan and not active[loan.donor] then
   local ref=nil
   for i,b in ipairs(result.banks)do if b.role==1 and (book.ranks500[i]or 0)==1 then ref=b;break end end
   local old=result.banks[loan.bank]
   if ref and old and old.weight==0 then
    local strength=.62*book.phrasing500.partner
    local pan,reach,tilt=-ref.pan*strength,ref.reach*strength,ref.tilt*strength
    local contour,w=counterAt502(e,t)
    if w>0 then
     local blend=w*.65;local g=e.amp*weights[1]*amp*strength
     tilt=tilt+(g*(.12+.50*contour)*book.phrasing500.arc-tilt)*blend
     reach=reach+(g*(.20+.25*contour)-reach)*blend
    end
    result.banks[loan.bank]={role=1,weight=ref.weight*strength,pan=pan,reach=reach,tilt=tilt,event=e.id,peak=e.peak,loan506=true,originalRole506=loan.donor}
    result.dynamic506=true
   end
  end
 end
 return result
end
-- Actual stable eight-bank WORLD mapping from DirectorMotionStory871.bank.
function M.bank(ix,iz,lane)
 if not finite(ix) or not finite(iz) or not finite(lane) then return nil end
 return ((floor(ix)*17+floor(iz)*31+floor(lane)*7)%8+8)%8+1
end
-- Retain the older sparse eight-beat window and at most four accents, with
-- no closer than two beats. Onsets are measured, not regular slot guesses.
function M.soloAt(book,t,sectionStart,beat)
 if not book or not finite(t) or not finite(sectionStart) or not finite(beat) or beat<=0 or t<sectionStart then return nil end
 local block=floor((t-sectionStart)/(128*beat));local start=sectionStart+block*128*beat+beat;local finish=start+8*beat
 if t<start or t>=finish then return nil end
 local a=book.solo;local lo,hi=1,#a
 while lo<=hi do local mid=floor((lo+hi)/2);if a[mid].start<start then lo=mid+1 else hi=mid-1 end end
 local previous=-100;local count=0
 for i=lo,#a do local q=a[i];if q.start>=finish or count>=4 then break end
  if q.start-previous>=2*beat then
   count=count+1;previous=q.start
   local stop=min(q.finish,q.start+beat*.58,finish)
   if t>=q.start and t<stop then return q,count,block,stop,true end
  end
 end
 -- The existing one-head sparse plan retains a real rest between selected
 -- notes, but does not impose a blackout on a window with no candidates.
 if count>0 then return nil,0,block,nil,true end
end
return M
