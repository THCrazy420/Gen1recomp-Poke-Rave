-- Pass1160. Musical dynamics only alter committed aim. A gentle cue is
-- excluded from the optical cue list, flash reservations and payoff bus.
local V=...
local atlas=V.require('DirectorReturns607').tracks
local Concert=V.require('DirectorConcert1175')
local M={}
local Exits=V.require('DirectorExits616')
local abs,min,max=math.abs,math.min,math.max
-- Pick once per phrase. Gentle returns use the first three movements, and
-- hard lifts use the last three. Deliberate overlap gives shared motifs.
local palettes={
 headliner={'wings','terraces','canopy','split','cascade','crown'},
 laser_architect={'diamond','gates','ribbon','diamond','scissor','gates'},
 cinematic={'canopy','terraces','curtain','canopy','wings','terraces'},
 bass_destroyer={'rake','split','gates','rake','split','scissor'},
 trance_dream={'ribbon','wings','canopy','ribbon','cascade','wings'},
 underground={'curtain','gates','rake','curtain','rake','diamond'},
 chaos={'cascade','scissor','diamond','crown','scissor','cascade'}}
-- Each row gives the order of the four banks, stagger, sweep in radians,
-- lift in fractions of installation height, and release direction offset.
local moves={
 terraces={{0,1,2,3},.24,.23,.12,-.06},
 wings={{0,2,3,1},.32,.38,.09,.06},
 canopy={{2,0,1,3},.25,.20,.16,-.03},
 split={{0,3,1,2},.39,.43,.07,.12},
 cascade={{3,2,1,0},.43,.39,.13,.05},
 crown={{1,0,3,2},.36,.35,.17,.16},
 diamond={{1,3,0,2},.35,.32,.11,.10},
 gates={{2,3,0,1},.30,.29,.07,.08},
 ribbon={{0,2,1,3},.27,.36,.13,-.03},
 scissor={{3,0,2,1},.46,.48,.12,.16},
 rake={{0,1,3,2},.38,.42,.04,.14},
 curtain={{2,1,0,3},.19,.21,.09,-.04}}
-- Source-relative motion. Each row is a three-leg path with signed angular
-- travel and height, a reply timing bias, and width of the resting corridor.
-- Soft landings keep the first silhouette for most of the first bar.
local style={
 headliner={{{.16,.04},{-.15,-.12},{.42,.20}},{{.60,.14},{-.29,-.10},{.44,.26}},0,.55},
 laser_architect={{{.20,-.10},{-.34,.21},{.33,.04}},{{.50,-.17},{-.44,.20},{.54,.10}},-.13,.71},
 cinematic={{{.10,.16},{.34,.05},{-.09,.22}},{{.40,.26},{.54,.05},{-.17,.23}},.32,.87},
 bass_destroyer={{{.15,-.08},{-.23,.08},{.30,-.05}},{{.64,-.20},{-.35,.14},{.58,-.12}},-.31,.31},
 trance_dream={{{.19,.14},{.36,-.11},{-.23,.24}},{{.43,.25},{.55,-.13},{-.22,.24}},.26,.84},
 underground={{{.09,-.03},{-.16,.09},{.20,0}},{{.32,-.09},{-.25,.13},{.27,.02}},-.07,.17},
 chaos={{{.23,.10},{-.32,-.10},{.35,.16}},{{.61,.19},{-.46,-.12},{.61,.24}},-.22,.64}}
-- Screen-space preferences for the existing finite *world* exit candidates.
-- The selected plans stay fixed through camera turns. This does not bypass
-- travel, clip, exclusion or visibility checks and creates no new rays.
-- Values: width at outer and inner ranks, upper and lower offsets.
local exits={
 terraces={.76,.39,.26,-.10},wings={.85,.52,.27,.02},canopy={.69,.35,.12,.38},
 split={.87,.66,.17,-.32},cascade={.72,.45,.31,-.27},crown={.83,.39,.38,.09},
 diamond={.80,.18,.02,.33},gates={.72,.55,.35,-.25},ribbon={.64,.36,.26,-.15},
 scissor={.83,.38,.35,-.31},rake={.84,.54,-.12,-.28},curtain={.72,.46,.30,-.13}}
local function bound(x,l,h)return min(h,max(l,x))end
local floor,sqrt=math.floor,math.sqrt
-- The analysis bank was already expanded by sourcePhases for this track.
-- Compare complete bars on either side. These are descriptive preferences,
-- never a replacement for a recorded arrival or evidence of a named stem.
local function design(book,c,soft,prev,older,rows,history)
 local id=book.director
 local cfg,pool=style[id],palettes[id]
 if not cfg then return end
 local first=floor(c.arrival/(book.bar or c.bar))
 local before=rows and rows[first]
 local nextBar=rows and rows[first+2]
 if c.source612 then before,nextBar=c.source612.pre,c.source612.post end
 local low,air,pulse,flux=.33,.12,.45,.35
 if before and nextBar then
  -- Absolute bass shares are often above .9 even outside a build.
  -- Measure the return itself and expand small upper-band shares.
  low=bound(.24+.96*(nextBar[2]-before[2]),0,1)
  air=sqrt(bound(nextBar[4]*6.5,0,1))
  pulse=bound(nextBar[7],0,1)
  flux=bound(nextBar[5]+.5*(nextBar[5]-before[5]),0,1)
 end
 local b=c.build575
 local rising=b and b.late-b.early or 0
 local confidence=soft and c.score or c.strength
 local role=c.dramaticRole
 local kind
 if soft then kind='soft_return'
 elseif role=='climax' or role=='finale' then kind=role
 elseif b and b.quiet and pulse<.63 then kind='delayed'
 elseif pulse>.58 and flux>.44 then kind='percussive'
 elseif c.aggressive607 and pulse>.48 and low>.46 then kind='hard_release'
 elseif role=='secondary_drop' then kind=role
 elseif low>.56 and low>air then kind='bass_release'
 elseif air>.49 or rising>.17 then kind='euphoric'
 elseif c.aggressive607 then kind='hard_release'
 elseif confidence<.72 then kind='restrained'
 else kind='full_release' end
 c.delivery608=kind
 -- The music chooses a silhouette. On an immediate repeat, hand the
 -- second statement to the complementary pair in the same vocabulary.
 local spacious=soft or kind=='restrained'
 local offset=spacious and 0 or 3
 local a=.85*low+.10*(1-flux)
 local d=.52*pulse+.52*flux+.22*max(0,rising)
 local h=.84*air+.18*(1-pulse)+.10*confidence
 if kind=='climax' or kind=='finale' then h=h+.22 end
 if kind=='delayed' or kind=='percussive' then d=d+.18 end
 if kind=='hard_release' or kind=='bass_release' then a=a+.16 end
 if kind=='euphoric' then h=h+.12 end
 -- A close third option can win over a second consecutive A-B-A cycle.
 -- Strong recurrence remains legal and exchanges the approaching ranks.
 if older then
  if pool[offset+1]==older.figure607 then a=a-.20
  elseif pool[offset+2]==older.figure607 then d=d-.20
  elseif pool[offset+3]==older.figure607 then h=h-.20 end
 end
 local pick=a>=d and a>=h and 1 or d>=h and 2 or 3
 if prev and pool[offset+pick]==prev.figure607 then
  if pick==1 then pick=d>h and 2 or 3
  elseif pick==2 then pick=a>h and 1 or 3
  else pick=a>d and 1 or 2 end
 end
 c.figure607=pool[offset+pick]
 c.move607=moves[c.figure607]
 c.profile608=cfg[spacious and 1 or 2]
 Exits.select(c,book,pick,spacious,prev,older,a,d,h)
 -- Invert the answering rank on the second, fourth, ... statement
 -- of the same figure. The stored cue list is our memory, even on a seek.
 local echo=false
 for i=1,#history do
  local prior=history[i];if prior==c then break end
  if prior.figure607==c.figure607 then echo=not echo end
 end
 c.echo608=echo or nil
 -- Keep the opening duration fixed, put the answer between pulses, and
 -- reserve the cadence. Independent of frame interval and time of entry.
 local rush=.36*(pulse-.5)+.28*(flux-.5)+.32*rising
 local shift=cfg[3]-rush+(kind=='delayed' and .25 or 0)
 c.exchange608=bound((spacious and 3.85 or c.aggressive607 and 2.82 or 3.14)+shift,2.25,4.45)
 c.answer608=bound((spacious and 6.28 or 5.48)+shift+.28*(air-low),4.74,6.75)
 c.bias608=spacious and .09+.12*(confidence-.65) or
   c.aggressive607 and bound(-.45-.16*rising,-.53,-.36) or -.19
end
function M.attach(book,plan)
 local pcm=not book.import612 and V.require('DirectorPCMEvidence483')
 pcm=pcm and pcm.tracks and pcm.tracks[book.path]
 local rows=pcm and pcm.sha256==book.sha and pcm.rows
 local prev,older
 for _,c in ipairs(book.cues)do
  if c.phase=='drop' and c.kind=='lift' then
   if c.strength>=.85 and c.arrival-c.start>=c.bar*1.5 then c.aggressive607=true end
   design(book,c,false,prev,older,rows,book.cues)
   older,prev=prev,c
  end
 end
 local cfg=style[book.director]
 for _,br in ipairs(book.breaks)do
  local loss=bound(1-br.after/max(.01,br.before),0,1)
  local short=br.finish-br.arrival<3*book.bar
  br.delivery608=short and 'suspension' or 'breakdown'
  br.spread608=bound((cfg and cfg[4] or .4)+.24*(loss-.5),.08,.96)
  br.delay608=short and .13 or .28
  br.reverse608=loss>.6
 end
 prev,older=nil,nil
 local r=not book.import612 and atlas[book.path]
 if r and book.sha==r.sha and abs(book.duration-r.duration)<=.06 then
 local list={}
 for _,v in ipairs(r.rows)do
  local start,arrival,finish=v[1],v[2],v[3]
  local bar=(finish-arrival)/2
  local function reserve(from,to)
   if to<=start or from>=finish then return end
   if to<=arrival-2*bar then start=max(start,to)
   elseif from>=arrival+bar then finish=min(finish,from)
   else start=arrival end
  end
  local partner
  for _,c in ipairs(book.cues)do
   if Concert.pair(c,arrival) then partner=c else reserve(c.start,c.followFinish or c.finish) end
  end
  -- Join only the motion. Require space for the entire original accent.
  if partner then arrival=partner.arrival end
  for _,c in ipairs(book.breaks)do reserve(c.start,c.finish) end
  if start<=arrival-2*bar+.031 and finish<=book.duration and (not partner or (start<=partner.start and finish>=partner.finish)) then
   for _,s in ipairs(book.sceneScores)do if arrival>=s.start and arrival<s.finish then
    local c={start=start,arrival=arrival,finish=finish,settle=arrival-.09,
     bar=bar,axis=s.axis,look=book.cfg.look,lead=s.lead,strength=.55,score=v[4],
     phase='drop',kind='gentle_return',id=v[5],gentle607=true,block=s.block}
    if partner then c.pair1175=partner.id;partner.return1175=c end
    list[#list+1]=c;break
   end end
  end
 end
 if #list>0 then book.gentle607=list end
 end
 Concert.prepare(book)
 for _,c in ipairs(book.gentle607 or {})do
  design(book,c,true,prev,older,rows,book.gentle607)
  older,prev=prev,c
 end
 Concert.compile(book,rows)
end
function M.at(book,t)
 local list=book.gentle607
 if list then for i=1,#list do
  local c=list[i];if t<c.start then return end;if t<c.finish then return c end
 end end
end
-- Re-time the existing physical arc, with strictly positive derivative.
-- Gentle banks arrive in sequence. Hard builds hold width longer then close
-- faster. The last 8 percent of focus travel is unchanged.
function M.gather(c,rank,x)
 if not c.move607 or x>=.92 or x<=0 then return x end
 local u=x/.92
 local k=c.move607[1][rank%4+1]/3-.5
 if c.echo608 then k=-k end
 local bias=c.bias608 or (c.gentle607 and .04 or -.31)
 return Concert.gather(c,rank,x+(bias+k*c.move607[2])*x*(1-u)^2)
end
function M.open(c,rank,x)
 if not c.move607 or x<=0 or x>=1 then return x end
 local order=c.move607[1][rank%4+1]/3
 if c.echo608 then order=1-order end
 return x^(1.31+.48*(1-order))
end
-- The answering banks sweep on a single phrase length arc and rejoin the
-- original endpoints. Each pair is held in world space across camera turns.
function M.answer(c,rank,t,turn,lift,high)
 local f=c.figure607;local m=c.move607
 local u=min(1,max(0,(t-c.start)/(c.arrival-c.start)))
 local r=rank%4;if c.echo608 then r=3-r end
 local side=r%2==0 and 1 or -1;local group=r<2 and 1 or -1
 local p=4*u*(1-u);local rise=2*u-1
 local pan,y=0,0
 if c.exit616 then
  pan,y=Exits.lean(c.exit616,r,u);pan=pan*p;y=y*p
 elseif f=='terraces' then pan=group*p;y=(r-1.5)*.5*p
 elseif f=='wings' then pan=side*p;y=rise*p
 elseif f=='canopy' then pan=side*p*.5;y=p*(group==1 and 1 or .45)
 elseif f=='split' then pan=group*p;y=-side*p*.5
 elseif f=='cascade' then pan=p*(rise+(r-1.5)/3);y=p*(r/3)
 elseif f=='crown' then pan=side*group*p;y=p*(side==1 and 1 or .2)
 elseif f=='diamond' then pan=r<2 and side*p or 0;y=r>=2 and side*p or 0
 elseif f=='gates' then pan=side*p;y=group*p*.45
 elseif f=='ribbon' then pan=p*rise*1.5;y=p*side*.7
 elseif f=='scissor' then pan=side*rise*p*1.7;y=group*p*.65
 elseif f=='rake' then pan=p;y=-p*(r+1)/4
 elseif f=='curtain' then pan=group*p*.44;y=p*(.8-u) end
 local gain=c.gentle607 and (.48+.28*(c.score or .55)) or c.aggressive607 and 1 or .76
 return turn+m[3]*pan*gain,(lift or 0)+m[4]*y*gain*(high or 32)
end
function M.turn(c,rank,turn)
 local sign=turn<0 and -1 or 1
 local delta=c.move607[5]+(c.move607[1][rank%4+1]-1.5)*.042
 return sign*max(.72,min(1.78,abs(turn)+(c.gentle607 and -.02 or c.aggressive607 and .18 or .06)+delta))
end

-- The motor path and its visible fallback must use identical knots.
function M.reply(c,beat,start)
 local a,b=c.exchange608 or 3,c.answer608 or 5.5
 if beat<a then return 1,start,a end
 if beat<b then return 2,a,b end
 return 3,b,8
end
function M.frame(c,rank,preferred,jy)
 if c.exit616 then return Exits.frame(c,rank,preferred,jy) end
 local g=exits[c.figure607];if not g then return preferred,jy end
 local i=rank%4
 local side=i%2==0 and -1 or 1
 if c.echo608 then i=(i+2)%4 end
 local outer=i==0 or i==3
 local y=outer and g[3] or g[4]
 if c.figure607=='diamond' and i==2 then y=-y
 elseif c.figure607=='cascade' or c.figure607=='terraces' then y=g[3]+(g[4]-g[3])*i/3
 elseif c.figure607=='ribbon' or c.figure607=='scissor' then y=side*y end
 -- Preserve station variation within the two opposing half-planes.
 return side*((outer and g[1] or g[2])+.22*(abs(preferred)-.69)),jy+y
end
-- Hand out the withdrawal over successive banks, finishing all at the
-- measured reduction. No reset of an established state on a slow frame.
function M.withdraw(v,rank,t)
 local d=(v.delay608 or 0)*(rank%4)/3
 if v.reverse608 then d=(v.delay608 or 0)-d end
 local u=bound(((t-v.start)/max(.01,v.arrival-v.start)-d)/(1-d),0,1)
 return u*u*(3-2*u)
end
return M
