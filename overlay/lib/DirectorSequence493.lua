-- dev493: deterministic, bounded whole-song rehearsal. This is a creative
-- decision layer: no source-time, shutter, flash, topology, or render authority.
local M={VERSION='dev493-committed-sequence-1'}
local abs,min,max,floor=math.abs,math.min,math.max,math.floor
local function finite(x)return type(x)=='number' and x==x and abs(x)<1e8 end
local function n(x,d)return finite(x) and x or d end
local function cap(x,a,b)return min(b,max(a,n(x,a))) end
local gestures={'reveal','exchange','arc','pressure','wave','still','fracture','reserve','recall','resolve'}
local id={};for i,k in ipairs(gestures)do id[k]=i end
local intensity={reveal=.76,exchange=.70,arc=.50,pressure=.96,wave=.59,still=.19,fracture=.93,reserve=.26,recall=.68,resolve=.18}
local family={reveal='expansion',exchange='response',arc='sustain',pressure='impact',wave='sustain',still='restraint',fracture='impact',reserve='restraint',recall='response',resolve='restraint'}
-- Deliberate style-specific tolerances: a Cinematic held arc is not a failed
-- Chaos transition. No universal "always change" reward.
local style={headliner={change=.18,repeatCost=.21,prepare=.31,returnBias=.36},laser_architect={change=.12,repeatCost=.26,prepare=.22,returnBias=.38},cinematic={change=.27,repeatCost=.10,prepare=.39,returnBias=.38},bass_destroyer={change=.12,repeatCost=.23,prepare=.30,returnBias=.30},trance_dream={change=.24,repeatCost=.07,prepare=.32,returnBias=.43},underground={change=.29,repeatCost=.06,prepare=.43,returnBias=.34},chaos={change=.08,repeatCost=.34,prepare=.25,returnBias=.27}}
local function windowStats(w)
 if type(w)~='table' or #w~=4 then return nil end
 local mean={0,0,0,0,0};local coverage=1
 for i=1,4 do
  local r=w[i];if type(r)~='table' or not finite(r.coverage) then return nil end
  coverage=min(coverage,cap(r.coverage,0,1))
  for j=1,5 do if not finite(r[j]) then return nil end;mean[j]=mean[j]+cap(r[j],0,1)/4 end
 end
 if coverage<.75 then return nil end
 local centered,variation,activity={},0,0
 for i=1,4 do for j=1,5 do
  local v=cap(w[i][j],0,1);centered[#centered+1]=v-mean[j];variation=variation+abs(v-mean[j])/20
 end;activity=activity+cap(w[i][5],0,1)/4 end
 if activity<.045 then return nil end
 local first,last={},{};for j=1,5 do first[j]=(w[1][j]+w[2][j])/2;last[j]=(w[3][j]+w[4][j])/2 end
 return {mean=mean,centered=centered,variation=variation,coverage=coverage,activity=activity,
  energySlope=last[5]-first[5],registerSlope=(last[3]-first[3])-(last[1]-first[1]),
  attackSlope=last[4]-first[4],attack=mean[4],range=variation}
end
M.windowStats=windowStats
-- Corroborate a PREEXISTING non-adjacent texture relation using ordered
-- acoustic observations. Constant levels, a reversed contour, or a short tail
-- cannot establish a strong recall. Never label a melody or instrument.
function M.compare(a,b,ratio)
 if not a or not b or not finite(ratio) or ratio<.80 or ratio>1.25 or min(a.variation,b.variation)<.018 then return nil end
 local dot,aa,bb,dist,meanDist=0,0,0,0,0
 for i=1,20 do local x,y=a.centered[i],b.centered[i];dot=dot+x*y;aa=aa+x*x;bb=bb+y*y;dist=dist+abs(x-y)/20 end
 for i=1,5 do meanDist=meanDist+abs(a.mean[i]-b.mean[i])/5 end
 if aa<.001 or bb<.001 then return nil end
 local sim=dot/math.sqrt(aa*bb);local scale=math.sqrt(aa/bb)
 if sim<.72 or scale<.5 or scale>2 or dist>.11 or meanDist>.13 then return nil end
 return {agreement=sim,meanDistance=meanDist,contourDistance=dist,source='corroborated_ordered_acoustic_texture_not_melody'}
end
local function allowed(s,p,verified)
 if s.action=='resolve' then return {'resolve'} end
 if not verified or s.confidence<.50 or s.action=='hold' or s.finish-s.start<2 then
  -- Preserve the pre-existing safe decision, including a partial end scene.
  return {s.gesture}
 end
 local out,seen={},{}
 local function add(g)if id[g] and not seen[g] then out[#out+1]=g;seen[g]=true end end
 add(s.gesture);for _,g in ipairs(p.gestures)do add(g)end;add('reserve');add('still')
 if s.action=='reprise' then add('recall') end
 return out
end
local function build(plan,profile,windows)
 local q=style[plan.director];if not q then return nil end
 local rows,groups,verified={}, {}, plan.grid~='source_seconds_only'
 local strong,texture,preparations=0,0,0
 for i,s in ipairs(plan.scenes)do
  local w=windowStats(windows and windows.rows and windows.rows[i]);local prev=plan.scenes[i-1];local nexts=plan.scenes[i+1]
  local r={scene=s,stats=w,allowed=allowed(s,profile,verified),scores={},baseline=s.gesture}
  local root=s.recursFrom and rows[s.recursFrom]
  if root and s.recurrenceSimilarity and s.recurrenceSimilarity>=.88 then
   r.relation='texture_only';texture=texture+1
   if verified and s.confidence>=.55 and root.scene.confidence>=.55 and s.action=='reprise' then
    r.contour=M.compare(w,root.stats,(s.finish-s.start)/(root.scene.finish-root.scene.start))
    if r.contour then strong=strong+1;r.relation='ordered_texture';r.root=s.recursFrom end
   end
  end
  -- A confirmed future event creates an opportunity for restraint; these are
  -- just the existing source-identified peaks, never invented or retimed.
  local prep=verified and not s.payoff and s.reserveFor and s.reserveFor>=s.finish and s.reserveFor-s.finish<=s.finish-s.start+.25
  local arrival=s.payoff~=nil
  r.prep=not not prep;r.arrival=arrival
  if prep then preparations=preparations+1 end
  local de=prev and s.energy-prev.energy or 0;local nextde=nexts and nexts.energy-s.energy or 0
  local novelty=cap(s.novelty,0,1);local slope=w and w.energySlope or 0
  local register=w and w.registerSlope or 0;local flux=w and w.attack or 0
  local sustained=prev and abs(de)<.08 and novelty<.14 and (not w or abs(slope)<.10) or false
  r.sustained=not not sustained
  if not verified or s.confidence<.50 or s.action=='hold' then r.intent='hold'
  elseif s.action=='resolve' then r.intent='resolve'
  elseif s.action=='thin' then r.intent='withdraw'
  elseif arrival then r.intent='arrival'
  elseif prep then r.intent='prepare'
  elseif r.contour then r.intent='theme_return'
  elseif s.action=='reprise' then r.intent='texture_return'
  elseif s.action=='open' then r.intent='expand'
  elseif sustained then r.intent='sustain'
  elseif nextde<-.16 then r.intent='settle'
  else r.intent='develop' end
  for _,g in ipairs(r.allowed)do
   local v=0;local a=intensity[g]
   for k,p in ipairs(profile.gestures)do if p==g then v=v+.19-(k-1)*.035 end end
   -- A small tie preference for the proven baseline. New choices must earn it.
   if g==s.gesture then v=v+.04 end
   if r.intent=='hold' or r.intent=='withdraw' then v=v+(1-a)*.66
   elseif r.intent=='resolve' then v=v+(g=='resolve' and .8 or -.5)
   elseif r.intent=='prepare' then v=v+(1-a)*q.prepare+(g=='reserve' and .12 or 0)
   elseif r.intent=='arrival' then v=v+a*.24
   elseif r.intent=='expand' then v=v+a*.16+(g=='reveal' and .20 or 0)+(g=='wave' and .09 or 0)
   elseif r.intent=='sustain' then v=v+(family[g]=='sustain' and .22 or 0)+(g=='still' and .10 or 0)
   elseif r.intent=='settle' then v=v+(1-a)*.22
   elseif r.intent=='texture_return' then v=v+(g=='recall' and .14 or 0)
   else v=v+.08*a end
   -- Match an acoustic contour, not a synthetic instrument classifier.
   if w then
    if g=='arc' then v=v+max(0,register)*.43+max(0,slope)*.24
    elseif g=='reveal' then v=v+max(0,slope)*.50
    elseif g=='exchange' then v=v+abs(register)*.40+abs(w.attackSlope)*.22
    elseif g=='pressure' or g=='fracture' then v=v+flux*.13+max(0,de)*.20
    elseif g=='wave' then v=v+(1-min(1,abs(slope)*3))*.12
    elseif g=='still' or g=='reserve' then v=v+max(0,-slope)*.36 end
   end
   r.scores[g]=v
  end
  rows[i]=r
  if r.root then
   local g=groups[r.root] or {r.root};groups[r.root]=g;g[#g+1]=i
  end
 end
 -- A theme anchor is chosen with knowledge of all corroborated appearances.
 -- It is a soft shared objective, not a forced override of a quieter variation.
 for root,members in pairs(groups)do
  local best,bestScore=nil,-1e9
  for _,g in ipairs(rows[root].allowed)do
   if g~='resolve' then
    local score=rows[root].scores[g]
    for _,i in ipairs(members)do if i~=root then
     local r=rows[i];local v=-1e9
     for _,x in ipairs(r.allowed)do
      v=max(v,r.scores[x]+(x==g and q.returnBias or family[x]==family[g] and q.returnBias*.40 or 0))
     end;score=score+v
    end end
    if score>bestScore then best,bestScore=g,score end
   end
  end
  if best then for _,i in ipairs(members)do
   -- Do not attach multiple inconsistent anchors to a chained texture return.
   -- Prefer the earlier root; the actual root relation remains unchanged.
   local r=rows[i];if not r.anchorRoot or root<r.anchorRoot then r.anchor=best;r.anchorRoot=root end
  end end
 end
 for _,r in ipairs(rows)do
  if r.anchor then for _,g in ipairs(r.allowed)do
   r.scores[g]=r.scores[g]+(g==r.anchor and q.returnBias or family[g]==family[r.anchor] and q.returnBias*.40 or 0)
  end end
 end
 return rows,q,{strongReturns=strong,textureRelations=texture,preparations=preparations,verifiedGrid=verified}
end
local function transition(rows,q,i,g,previous,before)
 if not previous then return 0 end
 local r=rows[i];local prior=rows[i-1];local a,b=intensity[previous],intensity[g]
 -- Preserve every existing pre-arrival contrast opportunity. A new
 -- treatment must not spend its prepared contrast before the scored payoff.
 if prior.prep and r.arrival and intensity[r.baseline]>intensity[prior.baseline] and b<=a then return nil end
 -- No new unmotivated three-chapter repeat. Sustained music, deliberate
 -- withdrawal and corroborated theme recall are explicit exceptions.
 if g==previous and g==before and not r.sustained and r.intent~='hold' and r.intent~='withdraw' and not r.anchor then
  if not (i>=3 and g==r.baseline and g==prior.baseline and g==rows[i-2].baseline) then return nil end
 end
 local cost=abs(a-b)*q.change*(r.sustained and 1.7 or .55)
 -- A sustained musical phrase may intentionally hold its visual vocabulary.
 -- Unrelated repeated high-energy gestures are penalized, not every repeat.
 if previous==g then
  if r.sustained or r.intent=='hold' or r.intent=='withdraw' or r.anchor and r.anchor==g then cost=cost-.12
  else cost=cost+q.repeatCost*.35 end
  if before==g and not r.sustained and r.intent~='hold' and r.intent~='withdraw' and not r.anchor then cost=cost+q.repeatCost end
 end
 if prior.prep and r.arrival then cost=cost-max(0,b-a)*q.prepare*.65 end
 if prior.intent=='arrival' and (r.intent=='withdraw' or r.intent=='settle') then cost=cost-max(0,a-b)*.15 end
 return -cost
end
local function score(rows,q,seq)
 local v=0;for i,g in ipairs(seq)do if rows[i].scores[g]==nil then return nil end;local tr=transition(rows,q,i,g,seq[i-1],seq[i-2]);if tr==nil then return nil end;v=v+rows[i].scores[g]+tr end;return v
end
local function counts(rows,seq)
 local a={intentMatch=0,anchorMatches=0,unjustifiedRuns=0,sustainedContinuity=0,preparationContrast=0,gestures={}}
 for i,g in ipairs(seq)do
  local r=rows[i];local last=seq[i-1];local prev=seq[i-2];local z=intensity[g]
  a.gestures[g]=(a.gestures[g]or 0)+1
  if r.anchor and r.anchor==g then a.anchorMatches=a.anchorMatches+1 end
  if r.sustained and last==g then a.sustainedContinuity=a.sustainedContinuity+1 end
  if g==last and g==prev and not r.sustained and r.intent~='hold' and r.intent~='withdraw' and not r.anchor then a.unjustifiedRuns=a.unjustifiedRuns+1 end
  if i>1 and rows[i-1].prep and r.arrival and z>intensity[last] then a.preparationContrast=a.preparationContrast+1 end
  if r.intent=='prepare' and z<=.50 or r.intent=='withdraw' and z<=.50 or r.intent=='expand' and z>=.59 or r.intent=='resolve' and g=='resolve' or r.intent=='sustain' and (family[g]=='sustain' or g==last) then a.intentMatch=a.intentMatch+1 end
 end
 return a
end
-- Dynamic programming over previous TWO gestures. Full sequence is committed
-- before any sampling; O(chapters * <=100 states * <=10 choices). No random
-- seed, no clock history, no renderer invocation, no unbounded search.
function M.rehearse(plan,profile,windows)
 if type(plan)~='table' or type(profile)~='table' or #plan.scenes<1 or #plan.scenes>384 then return nil end
 local rows,q,report=build(plan,profile,windows);if not rows then return nil end
 local baseline={};for i,r in ipairs(rows)do baseline[i]=r.baseline end
 -- Only the two most recent gesture IDs affect the next decision.
 -- Keep costs in two rotating rows. Each predecessor fits in a byte
 -- (0..120). No search nodes, score records or scenes escape this call.
 local unpackRow=table.unpack or unpack
 local states,nextStates,prev,prices,links={[0]=0},{},{},{},{}
 for k=1,120 do prev[k]=0 end
 local evaluated=0
 local peak,marked={},{}
 for i,r in ipairs(rows)do
  for k=1,120 do prices[k]=nil end
  -- In transition(), the older gesture only matters for a third
  -- identical gesture. Reuse all other pair costs within this row.
  -- Preserve ascending predecessor order, addition order and the tie
  -- threshold, even when several paths have nearly the same score.
  for k=0,120 do
   local value=states[k]
   if value then
    states[k]=nil
    local last=k%11
    local previous=gestures[last]
    local base=last*11
    local repeatPair=last==floor(k/11)
    -- An earlier non-repeated pair ending on the same gesture has the
    -- same outgoing costs, or a better cost for the third repeat. If
    -- its accumulated score was at least as high, the current path
    -- cannot win a strict tie. Preserve the logical transition count.
    evaluated=evaluated+#r.allowed
    if marked[last]~=i or value>peak[last] then
     if not repeatPair then marked[last],peak[last]=i,value end
     for j=1,#r.allowed do
      local g=r.allowed[j]
      local key=base+id[g]
      local tr
      if repeatPair and previous==g then
       tr=transition(rows,q,i,g,previous,previous)
      else
       tr=prices[key]
       if tr==nil then
        tr=transition(rows,q,i,g,previous,nil) or false
        prices[key]=tr
       end
      end
      if tr then
       local v=value+r.scores[g]+tr
       local old=nextStates[key]
       if not old or v>old+1e-10 then nextStates[key]=v;prev[key]=k end
      end
     end
    end
   end
  end
  links[i]=string.char(unpackRow(prev,1,120))
  states,nextStates=nextStates,states
 end
 local best,key
 for k=1,120 do local v=states[k];if v and (not best or v>best+1e-10) then best,key=v,k end end
 if not key then return nil end
 local selected={}
 for i=#rows,1,-1 do
  selected[i]=gestures[key%11]
  key=links[i]:byte(key)
 end
 local oldScore,newScore=score(rows,q,baseline),score(rows,q,selected)
 if not oldScore or not newScore then return nil end
 -- Strict baseline fallback; same objective, no claim of external artistic QA.
 local bc,sc=counts(rows,baseline),counts(rows,selected)
 local used=report.verifiedGrid and newScore>oldScore+.000001 and sc.unjustifiedRuns<=bc.unjustifiedRuns and sc.preparationContrast>=bc.preparationContrast
 if not used then selected=baseline;newScore=oldScore end
 report.version=M.VERSION;report.evaluated=evaluated;report.baselineScore=oldScore;report.selectedScore=newScore;report.accepted=used;report.changed=0
 report.baseline=bc;report.selected=used and sc or bc
 for i,s in ipairs(plan.scenes)do
  local r=rows[i];local g=selected[i];if g~=s.gesture then report.changed=report.changed+1 end
  s.sequence493={intent=r.intent,baseline=s.gesture,selected=g,localScore=r.scores[g],relation=r.relation,contour=r.contour,anchor=r.anchor,anchorRoot=r.anchorRoot,sustained=r.sustained,preparation=r.prep,authority='relative_choreography_only'}
  if g~=s.gesture then s.gesture=g;s.reason=s.action..': '..g..' ('..r.intent..'; rehearsed sequence)' end
 end
 return report
end
return M
