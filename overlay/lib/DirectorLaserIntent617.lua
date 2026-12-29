-- Write the accompaniment against a committed four-bank arrangement.
-- No head selection, cue birth, exposure, timing or camera authority.
local M={}
local abs,min,max=math.abs,math.min,math.max
-- Preferred voices, reserve horizon in bars, tendency to delay or
-- anticipate an answer, and the order of the three supporting ranks.
local house={
 headliner={7,6,4,.03,{.78,.78,-.92}},
 laser_architect={6,9,3,0,{.93,-.22,-.91}},
 cinematic={10,1,6,.14,{-.93,-.46,.88}},
 bass_destroyer={3,5,2,-.12,{.98,-.71,.68}},
 trance_dream={2,10,5,.09,{.87,.08,-.84}},
 underground={4,1,4,.17,{-.68,0,.83}},
 chaos={9,6,3,-.05,{-.97,.92,-.25}}
}
-- Relative movement only. The words below are shared by the score and QA.
local function part(title,why,amount,delay,relay,a,b)
 return {title=title,why=why,amount=amount,delay=delay,relay=relay,a=a,b=b}
end
local wait=part('Leave room','A confirmed build is ahead. Reduce the supporting sweep so the gathering beams can take over.',.51,.18,.28,1,10)
local hush=part('Frame the turn','A quiet return is coming. Keep an open middle so a small change of direction will read.',.54,.16,.27,1,2)
local ebb=part('Let go','A withdrawal is coming. Finish the answer early and leave space for the reduction in energy.',.57,-.26,.24,4,1)
local settle=part('Let it land','The last arrival needs a tail. Let the wings settle before another large move.',.62,-.14,.35,10,4)
local breathe=part('Make space','The passage is quiet or receding. Draw in the supporting motion so the next rise has contrast.',.60,.13,.31,1,10)
local stretch=part('Raise tension','Pressure accompanies a rise in energy. Delay the answer so the movement has somewhere to go.',.84,.28,.68,5,6)
local open=part('Open the room','A section gains energy. Open the shoulders and let the rear bank complete the reveal.',.99,-.16,.48,7,8)
local peak=part('Crest','A strong unreserved phrase follows a smaller gesture. Give its supporting sweep the full stage.',1,-.09,.61,8,7)
local quote=part('Recall','A theme returns. Repeat its outline with the response reversed so the earlier statement is recognizable.',.86,.06,.42)
local vary=part('Pass the line','The theme is familiar. Keep its outline and move the answer to opposing banks.',.93,.21,-.79)
local restate=part('Pull back','A familiar phrase has returned without a strong lift. Thin its reply before another full statement.',.66,-.16,.28)
local arrival=part('Complete the arc','A returning theme gains weight or reaches a strong final statement. Let the full reply resolve it.',1,-.21,.67)
local room=part('Protect the lead','A measured lead has the floor. Make its line easier to follow by drawing back the answering banks.',.78,.18,.34,1,10)
local talk=part('Answer','The phrase hands the line across. Let the response travel from the opposite bank.',.88,.2,-.72,4,6)
local save=part('Save the peak','A more energetic passage lies ahead. Keep the current theme legible without spending its full sweep yet.',.71,.14,.42,10,4)
local contrast=part('Reset contrast','Two large statements have filled the stage. Use a narrower answer to make the next change readable.',.64,-.07,.32,4,1)
local flow=part('Carry the line','The groove can continue. Sustain the motion without forcing another reveal.',.81,.07,.43,10,2)
local idiom={
 headliner=part('Stage the hook','Give the opening a clear headline. Pair the wings and let the middle answer last.',.93,.04,.76,7,6),
 laser_architect=part('Separate planes','The exchange needs depth. Trade front and rear diagonals so their paths can be read separately.',.95,.07,.88,6,9),
 cinematic=part('Reveal depth','A textural or upper-register change opens the background. Lead with the distant bank.',.75,.16,.77,10,7),
 bass_destroyer=part('Drive the floor','A strong low register gives the sweep weight. Keep the first response early and the recoil distinct.',.98,-.18,.83,3,5),
 trance_dream=part('Float the line','The upper register carries the phrase. Overlap the answers to sustain its contour.',.91,.09,.53,2,10),
 underground=part('Cut a pocket','The groove carries the phrase. Leave a strip of space and let the sides answer late.',.66,.18,.48,4,1),
 chaos=part('Turn the figure','A marked change earns one reversal of the handoff. Keep that decision for the whole phrase.',.95,.08,-.94,9,6)
}
local function accent(d,r,s,change)
 local drive,air=r.drive606,r.air606
 if d=='bass_destroyer' then return drive>=.56 and drive>=air-.09 end
 if d=='trance_dream' then return air>=.50 and air>=drive-.12 end
 if d=='laser_architect' then return s.gesture=='exchange' and s.energy>=.40 end
 if d=='cinematic' then return s.novelty>=.16 or air>drive+.19 end
 if d=='underground' then return drive>.46 and s.energy<.8 end
 if d=='chaos' then return s.novelty>=.22 or abs(change)>=.16 end
 return s.action=='open' or change>.10
end
local function objective(d,r,s,prev,parent,count,again,goal,post)
 local delta=prev and s.energy-prev.energy or 0
 if goal then return goal end
 if post then return settle end
 if parent and parent.gesture616 then
  if (delta>.14 and s.energy>=.60 and s.energy>parent.energy+.07) or (not again and s.energy>=.72 and s.energy>=parent.energy-.035) then return arrival end
  if count<=2 then return quote end
  if s.energy<parent.energy-.07 or (abs(delta)<.055 and parent.intent617==vary.title) then return restate end
  if parent.intent617==vary.title then return quote end
  return vary
 end
 if s.energy<.38 or delta<-.13 then return breathe end
 if r.press606>=.63 and r.press606>r.air606 and delta>.025 then return stretch end
 if s.energy>=.78 and delta>.07 and not (s.reserveFor and s.reserveFor>s.finish) then return peak end
 if accent(d,r,s,delta) then return idiom[d] end
 if s.action=='open' and delta>.04 then return open end
 if r.reply606<0 or delta<-.055 then return talk end
 return flow
end
-- Sample the fitted formation in its local coordinates. Rate a proposed
-- support mark by the room it leaves beside the lead, the work it asks
-- from the three wings, and what that musical voice is trying to do.
-- This is staging, not visibility prediction. The physical motor still
-- owns reach, clipping, blinding protection and the world-space solution.
local function fit(p,g,role)
 local lift,reach,separation,depth=0,0,0,0
 for j=1,3 do
  local dx,ds,dy=g[j*9-5],g[j*9-4],g[j*9-3]
  reach=reach+abs(dx)+abs(ds)+.6*abs(dy)
  depth=depth+abs(ds)
  lift=lift+dy
 end
 for t=1,3 do
  local u=t*.25
  local x=p[1]+u*(p[2]+u*p[3])
  local z=p[4]+u*(p[5]+u*p[6])
  for rank=1,3 do
   local k=rank*9
   local m=k+t*3-11
   local dx=p[k+1]+u*(p[k+2]+u*p[k+3])-x
   local dz=p[k+4]+u*(p[k+5]+u*p[k+6])-z
   local nx,nz=dx+.008*g[m],dz+.008*g[m+1]
   local before=abs(dx)+.6*abs(dz)
   local after=abs(nx)+.6*abs(nz)
   if before<.47 or after<.47 then
    separation=separation+min(.47,after)-min(.47,before)
    if before>.12 and after<.08 then separation=separation-.18 end
   end
  end
 end
 local score=separation*1.35
 if role==save or role==contrast or role==hush or role==wait or role==ebb or role==breathe or role==settle then
  return score-.004*reach
 end
 if role==peak or role==open or role==idiom.headliner then return score+.003*reach+.003*lift end
 if role==idiom.cinematic or role==idiom.laser_architect then return score+.008*depth end
 if role==idiom.bass_destroyer then return score-.008*lift end
 if role==idiom.trance_dream then return score+.007*lift end
 if role==idiom.underground then return score-.005*reach end
 return score
end
-- Evaluate only compatible proposals. Preserve a recognisable motif and
-- any spare-rank instruction even if a fresh path would win on geometry.
local function cast(row,role,opts,style,prior,prev)
 local g,p=row.gesture616,row.curve608
 local a,b=opts[role.a or style[1]],opts[role.b or style[2]]
 if not (a and b and p) then return g end
 local bias=(role==wait or role==hush or role==ebb) and .38 or .15
 local base=fit(p,g,role)+(g==prior and -.35 or g==prev and -.14 or .19)
 local winner=g
 if a~=g then
  local score=fit(p,a,role)+bias-(a==prior and .60 or a==prev and .23 or 0)
  if score>base then base,winner=score,a end
 end
 if b~=g and b~=a then
  local score=fit(p,b,role)+bias-.07-(b==prior and .60 or b==prev and .23 or 0)
  if score>base then winner=b end
 end
 return winner
end
-- Three forward-only cursors, plus a reverse motif pass. Event queues
-- may contain accents; only an actual structural move can demand space.
local function ahead(rows,index,r,drop)
 if not rows then return index end
 while rows[index] do
  local c=rows[index]
  if (not drop or (c.phase=='drop' and c.move607)) and (c.followFinish or c.finish)>r.start then return index,c end
  index=index+1
 end
 return index
end
function M.attach(book,plan,opts)
 local d=book.director
 local style=house[d]
 if not style or not opts or not book.bar or book.bar<=0 or not plan.scenes or
  book.sha~=plan.identity or plan.grid~='existing_grid' or
  (not book.import612 and plan.source~='original_stereo_pcm') then return end
 local scenes,scores=plan.scenes,book.sceneScores
 if #scenes~=#scores then return end
 -- Count the full motif chain even if a recall refers to its first use.
 local later,visits,previous={},{},{}
 for i,s in ipairs(scenes)do if s.motif then later[s.motif]=i end end
 -- Sliding maximum over 32 bars. Each scene enters and leaves once.
 local span=32*book.bar
 local stack,first,last,scan={},1,0,2
 local large=0
 local prior,prev
 local di,si,bi=1,1,1
 local drop,soft,br
 local finish=-1e6
 for i,r in ipairs(scores)do
  local s=scenes[i]
  local motif=s.motif or i
  visits[motif]=(visits[motif] or 0)+1
  while first<=last and stack[first]<=i do first=first+1 end
  while scenes[scan] and scenes[scan].start<=s.finish+span do
   local nx=scenes[scan]
   if scan>i and nx.confidence>=.55 then
    while last>=first and scenes[stack[last]].energy<=nx.energy do last=last-1 end
    last=last+1;stack[last]=scan
   end
   scan=scan+1
  end
  di,drop=ahead(book.cues,di,r,true)
  si,soft=ahead(book.gentle607,si,r)
  bi,br=ahead(book.breaks,bi,r)
  local nextcue,role=drop,wait
  if soft and (not nextcue or soft.start<nextcue.start) then nextcue,role=soft,hush end
  if br and (not nextcue or br.start<nextcue.start) then nextcue,role=br,ebb end
  local after=r.start-finish
  if drop and drop.start<r.finish then finish=max(finish,drop.followFinish or drop.finish) end
  if soft and soft.start<r.finish then finish=max(finish,soft.finish) end
  if r.gesture616 and r.drive606 and r.curve608 and not r.fold604 and r.confidence>=.55 then
   local parent=s.action=='reprise' and s.recursFrom and scores[s.recursFrom]
   local count=visits[motif]
   local distance=nextcue and nextcue.start-r.finish
   if distance and distance<0 and nextcue.start>=r.start+3.5 and
      (nextcue.followFinish or nextcue.finish)>r.finish-3.5 then distance=0 end
   local goal=distance and distance>=0 and distance<=book.bar*style[3] and role or nil
   local post=after>=0 and after<book.bar*1.8
   local voice=parent and parent.gesture616 and previous[motif] or parent
   local task=objective(d,r,s,scenes[i-1],voice,count,later[motif] and later[motif]>i,goal,post)
   local high=first<=last and scenes[stack[first]]
   if not goal and not post and s.energy>=.55 and task~=stretch then
    if high and high.energy>=s.energy+.15 and high.start>s.finish+book.bar and
       (task==arrival or task==peak or task==open or task==idiom[d]) then
     task=save
    elseif large>=2 and task.amount>=.9 and task~=arrival and s.energy<=scenes[i-1].energy+.035 then
     task=contrast
    end
   end
   local chosen=r.gesture616
   if parent and parent.gesture616 then
    chosen=parent.gesture616
   elseif s.gesture~='still' then
    chosen=cast(r,task,opts,style,prior,prev)
   end
   if chosen~=r.gesture616 then r.original617=r.gesture616 end
   r.gesture616=chosen
   r.intent617,r.reason617=task.title,task.why
   r.pass617=count
   r.goal617=goal and distance or nil
   r.support617=task.amount
   r.answer617=task.delay+style[4]
   r.relay617=task.relay
   prev,prior=prior,chosen
   previous[motif]=r
   large=task.amount>=.90 and large+1 or 0
  else large=0 end
 end
end
-- Smoothly bias the reply within its own window. The polynomial's
-- derivative stays positive for all authored biases, with fixed endpoints.
-- A trusted solo can take additional space only via its own eased envelope.
function M.phrase(q,r,hand)
 local style=house[q.book.director]
 if not r.intent617 or not style then return hand,1 end
 local gain,lag=r.support617,r.answer617
 local clear=q.clear608
 if clear and clear>0 then
  clear=min(1,clear)
  gain=gain*(1-.57*clear)
  lag=lag+.16*clear
  q.intent617,q.reason617=room.title,room.why
 else
  q.intent617,q.reason617=r.intent617,r.reason617
 end
 q.support617=gain
 return hand-hand*(1-hand)*lag,gain
end
function M.relay(d)return house[d][5]end
return M
