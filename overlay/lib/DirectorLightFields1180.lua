-- Existing world receivers only. Each function describes one travelling shade
-- field, in fractions of a 272-unit repeat. 0 keeps the incoming light intact,
-- 1 carves the permitted depth from it. No light source or color ownership.
local V=...
local M={}
local min,max,abs,floor=math.min,math.max,math.abs,math.floor
local function ease(x)
 if x<=0 then return 0 end
 if x>=1 then return 1 end
 return x*x*(3-2*x)
end
local function lane(x)return abs(x-floor(x)-.5)end
local function bar(x)return ease(2*lane(x))end
local function pin(x)local a=bar(x);return a*a end
local function lens(x,z)
 local a,b=lane(x),lane(z)
 return a*a+b*b
end
local function pool(x,z)return ease(1-5*lens(x,z))end
local function arch(x)return 4*x*(1-x) end
local function mix(a,b,u)return a+(b-a)*u end
local function pass(a,b,u)return mix(a,b,ease((u-.27)/.46)) end
local function outside(d,r)return ease((d-r)*4+.48) end
local function fan(x,z,open)return outside(lane(x),.06+open*(.18+.59*lane(z))) end
-- Four rotating lobes without per-site atan2. The mix follows a quarter-turn
-- through both diagonals and stops short of the next identical orientation.
local function petals(x,z,u)
 local a,b=x-floor(x)-.5,z-floor(z)-.5
 local d=a*a+b*b
 local axis=a*a-b*b
 local cross=2*a*b
 local turn=axis*(1-.92*u)+cross*u
 return 1-max(ease(1-7*d)*ease(15*d),ease(30*d)*ease((turn*turn/(.001+d*d)-.20)*1.4)*ease(1.12-3*d))
end
-- u reaches .5 precisely at the registered arrival. Keep the contraction
-- until that time, then open over more of a soft tail than a hard one.
local function aperture(u)
 return .54*(1-ease(2*u))+ease((u-.50)/.39)
end
local function throw(u)
 return .82*(1-ease((u-.06)/.42))+ease((u-.50)/.21)
end
local function shadow(x,z,u)
 return pin(x+.16*z-.86*u)
end
local function missing(x,z,u,b)
 if b==3 then return 1-arch(ease((u-.56)/.44)) end
 return 1-pin(x-.86*ease(u/.70)+z*.18)*(1-ease((u-.62)/.22))
end
local function duet(x,z,u)
 local a=pool(x-.50*u,z-.13*arch(u))
 local b=pool(x+.48*u+.24,z+.22)
 return 1-pass(a,b,u)
end
local function drift(x,z,u)
 local a=pin(1.64*x+.34*z-.50*u)
 local b=pin(1.65*z-.44*x+.61*u)
 return 1-a*b
end
local function haze(x,z,u,bank,bed)
 local a=bar(.68*z+.28*bar(x)-.41*u)
 return bed and a*(1-ease((u-.22)/.62)) or (1-a)*ease(u/.68)
end
-- Each row is a musical function, not an alternate name for the same motion.
-- Choices are made once from recording, phrase and Director, never frame order.
local library={
 open={
  {'curtain rise',function(x,z,u)return outside(lane(x),.44*u+.09*bar(z))end},
  {'diagonal blinds',function(x,z,u)return bar(x-z-.47*u)*(1-ease(u+.2*bar(x+z)))end},
  {'horizon wash',function(x,z,u)return ease(.95+.26*bar(x)-1.15*u)*bar(.65*z-.63*u)end},
  {'pulse lanterns',function(x,z,u)return 1-pool(x-.16*u,z)*ease(1.54*u)end},
  {'prism sunrise',function(x,z,u)return bar(1.76*lane(x)+z-.58*u)*(1-ease(u))end},
  {'rim trace',function(x,z,u)return pin(1.8*lens(x,z)+.58*u)end},
  {'folding strip',function(x,z,u)return pass(bar(x-.6*u+z),bar(x-.6*u-z),u)end},
  {'three plane reveal',function(x,z,u,b)return 1-ease(1.4*u-.36*bar(x+z+(b or 1)*.25))end}
 },
 groove={
  {'missing beat',missing},
  {'tessellated step',function(x,z,u)return pin(x+z-u)*bar(x-z+.45*u)end},
  {'swing pockets',function(x,z,u)return pool(x-u*.72,z+.35*bar(x-.56*u))end},
  {'kick stagger',function(x,z,u,b)return pin(1.3*z-u+((b==1 or b==4) and .31 or 0))end},
  {'rolling glints',drift},
  {'afterbeat',function(x,z,u)return .65*pin(x-u)+.35*pin(x-u+.32+.15*bar(z))end},
  {'spoke and rim',function(x,z,u)return max(pin(x+.57*u)*pin(z-.57*u),.64*bar(1.4*lens(x,z)-u))end},
  {'counterweight',function(x,z,u)return mix(bar(z-.75*u),bar(x+.75*u),bar(x+z))end}
 },
 flow={
  {'turning petals',petals},
  {'parallel scroll',function(x,z,u)return bar(z+.25*bar(x+.30*u)-.47*u)*bar(z-.45*u)end},
  {'color rising in haze',haze},
  {'rolling basin',function(x,z,u)return ease(4*lens(x-.57*u,z+.22*arch(u)))end},
  {'gauze spiral',function(x,z,u)return bar(2*lens(x,z)+.21*bar(x-z+.34*u)-.65*u)end},
  {'slow refraction',function(x,z,u)return bar(x+.57*bar(z+.2*bar(x+.28*u))-.56*u)end},
  {'double bend',function(x,z,u)return bar(z+.32*bar(x-u)+.19*bar(x+u))end},
  {'halo trail',function(x,z,u)return .72*pool(x-.65*u,z)+.28*pool(x-.65*u+.29,z-.23)end}
 },
 space={
  {'shadow sweep',shadow},
  {'window slit',function(x,z,u)return 1-pin(z+.19*u)*bar(x-.45*u)end},
  {'eclipse',function(x,z,u)return ease(6*lens(x,z))*pool(x-.42+.76*u,z)end},
  {'submerged pulse',function(x,z,u)return 1-pin(z+x*.39-.52*u)*arch(u)end},
  {'distant haze',function(x,z,u)return .5+.5*bar(.63*z+.26*lane(x)-.5*u)end},
  {'negative square',function(x,z,u)return 1-pin(max(lane(x),lane(z))+.48*u)end},
  {'amber edge',function(x,z,u)return ease(2.4*lane(x+.15*bar(z)-.47*u))end},
  {'quiet stars',function(x,z,u)return 1-pool(x+z-.21*u,z-x+.18*u)^2 end}
 },
 dialogue={
  {'two wings',function(x,z,u)return pass(fan(x,z,u),fan(z,x,1-u),u)end},
  {'facing mirrors',function(x,z,u)return pass(bar(x+z-.64*u),bar(x-z+.64*u),u)end},
  {'near and far',function(x,z,u)return pass(pin(z-.36*u),pin(z+.67-.36*u),u)end},
  {'alternating peaks',function(x,z,u,b)return pin((b==1 or b==3) and x+lane(z)-u or z+lane(x)+u)end},
  {'roundelay',function(x,z,u)return pass(pool(x-.41*u,z),pool(x+.1,z+.45*u),u)end},
  {'silent partner',function(x,z,u,b)return bar(z-u)*ease((b==2 and u or 1-u)*1.8)end},
  {'crossed pedals',function(x,z,u)return mix(bar(x-u)*bar(z),bar(z+u)*bar(x),arch(u))end},
  {'outgoing echo',function(x,z,u)return .53*bar(1.8*lens(x,z)-u)+.47*bar(1.6*lens(x-.34,z+.17)-.58*u)end}
 },
 recall={
  {'crown reprise',function(x,z,u)return pin(z+2*lane(x)^2+.55*u)end},
  {'inverted chevron',function(x,z,u)return bar(z+mix(lane(x),-lane(x),ease(u)))end},
  {'long exposure',function(x,z,u)return max(pool(x+.53*u,z),.6*pool(x+.36*u,z-.19))end},
  {'receding kick',function(x,z,u)return pin(1.7*lens(x,z)+.84*u)*(.5+.5*bar(z))end},
  {'petal reprise',function(x,z,u)return mix(petals(x,z,1-u),bar(lens(x,z)-.72*u),.33)end},
  {'return channel',function(x,z,u)return 1-bar(x-.23*u)*pin(z+.65*u+.19*lane(x))end},
  {'corner inversion',function(x,z,u)return pass(bar(x+z),1-bar(x+z-.85*u),u)end},
  {'doubled reflection',function(x,z,u)return abs(bar(x+u*.4)-bar(z-u*.56))end}
 },
 answer={
  {'closing fan',function(x,z,u)return fan(x,z,1-u)*(.5+.5*bar(z-.4*u))end},
  {'quilt cadence',function(x,z,u)return pin(min(lane(x),lane(z))-.55*u)end},
  {'final glimmer',function(x,z,u)return 1-pool(x+.24*u,z+.18*arch(u))*(1-ease(u))end},
  {'reverse plunger',function(x,z,u)return bar(z+u-.64*lane(x))*ease(2.5*lane(x+.47*u))end},
  {'lengthening tail',function(x,z,u)return bar(x+.16*z+u*.62)*ease(.3+.72*u)end},
  {'skip and hold',function(x,z,u,b)return bar(z+.84*ease(1.45*u)+(b==4 and .41 or 0))end},
  {'orthogonal reply',function(x,z,u)return bar(lane(x+u*.53)+lane(z-u*.46))end},
  {'restoring line',function(x,z,u)return ease(1.3*bar(x+z-.41*u)-.7*u)end}
 },
 pressure={
  {'rising fins',function(x,z,u)return bar(x-z+.48*u)*ease(.31+u)end},
  {'narrowing iris',function(x,z,u)return outside(max(lane(x),lane(z)),.51-.44*u)end},
  {'shadow front',function(x,z,u)return pin(z+.38*lens(x,z)-.85*u)end},
  {'compression trough',function(x,z,u)return pin(lane(x)+lane(z)+u*.84)end},
  {'dense caustics',function(x,z,u)return max(bar(z+.4*bar(x)-u),bar(x+.4*bar(z)+.42*u))end},
  {'weighted line',function(x,z,u)return 1-bar(z+u*.61)*ease(1-.76*u)end},
  {'folded blades',function(x,z,u)return min(bar(x+z*.73-u),bar(z-x*.64+u))end},
  {'pulse train',function(x,z,u)return max(pin(z-u),.68*pin(z-u+.42)*bar(x+.25*u))end}
 },
 solo={
  {'spotlight duet',duet},
  {'solo frame',function(x,z,u)return outside(max(lane(x-.53*u),lane(z+.19*u)),.13)end},
  {'breath and hold',function(x,z,u)return 1-pool(x-.42*ease(1.8*u),z+.29*arch(u))end},
  {'syncopated shadow',function(x,z,u)return 1-pin(z+.16*bar(x)-.7*u)*ease(.34+.6*arch(u))end},
  {'trailing silk',function(x,z,u)return 1-bar(x+.36*bar(z-.42*u)-.43*u)end},
  {'pinpoint',function(x,z,u)return 1-pool(x+.27*arch(u),z-.22*u)^2 end},
  {'switchback solo',function(x,z,u)return 1-pool(x-.4*arch(u),z+.53*u)end},
  {'suspended line',function(x,z,u)return outside(lane(z+.35*ease(u/.72)),.08+.27*arch(u))end}
 },
 ['break']={
  {'light retreat',function(x,z,u)return outside(lane(z),.5-.45*ease(u/.72))end},
  {'closing lattice',function(x,z,u)return 1-min(bar(x-.23*u),bar(z+.22*u))end},
  {'dusk fade',function(x,z,u)return ease(.24+.72*u-.45*bar(z+.48*u))end},
  {'hollow bass',function(x,z,u)return ease(.38+1.8*lens(x,z)-.54*bar(u*.82))end},
  {'fog veil',function(x,z,u)return .5*bar(z+.2*bar(x)-.34*u)+.5*ease(u)end},
  {'vanishing floor',function(x,z,u)return 1-pin(x+.42*u)*(1-ease(u/.79))end},
  {'shattered reflection',function(x,z,u)return 1-abs(bar(x+z-.47*u)-bar(x-z+.34*u))end},
  {'single survivor',function(x,z,u,b)return 1-pool(x,z-.34*u)*(b==2 and 1 or 1-ease(1.7*u))end}
 },
 gentle={
  {'wash bloom',function(x,z,u)return outside(lane(x),.065+.47*aperture(u))end},
  {'folding diamond',function(x,z,u)return outside(lane(x)+lane(z),.24+.6*aperture(u))end},
  {'opening horizon',function(x,z,u)return outside(lane(z+.12*bar(x)),.045+.45*aperture(u))end},
  {'bass bloom',function(x,z,u)return outside(1.7*lens(x,z),.04+.50*aperture(u))end},
  {'petal bloom',function(x,z,u)return petals(x,z,u)*(1-.78*aperture(u))end},
  {'feathered slit',function(x,z,u)return outside(lane(x-.24*z),.06+.3*aperture(u))end},
  {'crossfade prism',function(x,z,u)return outside(min(lane(x+z),lane(x-z)),.02+.34*aperture(u))end},
  {'gentle fan',function(x,z,u)return fan(x,z,aperture(u))end}
 },
 release={
  {'curtain throw',function(x,z,u)return outside(lane(x)+.21*bar(z),.12+.55*throw(u))end},
  {'box breakaway',function(x,z,u)return outside(max(lane(x+z),lane(x-z)),.12+.46*throw(u))end},
  {'backlight release',function(x,z,u)return outside(lane(z)+.3*lens(x,z),.08+.53*throw(u))end},
  {'pressure burst',function(x,z,u)return outside(lane(x)+lane(z),.16+.72*throw(u))end},
  {'wave crest',function(x,z,u)return outside(lane(z+.24*bar(x)),.12+.46*throw(u))end},
  {'split gate',function(x,z,u)return outside(min(lane(x),lane(z)),.02+.35*throw(u))end},
  {'cascade fan',function(x,z,u,b)return fan(x,z,throw(u-.026*((b or 1)-1)))end},
  {'flashless prism',function(x,z,u)return pin(x-z*.68+u*.28)*(1-.94*throw(u))end}
 }
}
-- Overlay timing is held per Director, not reselected with a field variant.
-- These delays only apply to sustained fields. On scored arrivals we align
-- all planes to the cue time and delay their openings by a fraction of the tail.
local styles={
 headliner={1,0,.08,.16,.25,.12},
 laser_architect={2,.09,.04,.17,.24,0},
 cinematic={3,.25,.13,.07,0,.21},
 bass_destroyer={4,0,.15,.05,.23,.11},
 trance_dream={5,.20,.15,.08,0,.12},
 underground={6,0,.17,.20,.26,.06},
 chaos={7,.13,0,.19,.10,.07}
}
local roles={'groove','open','pressure','flow','space','dialogue','recall','answer'}
local Direction=V.require('DirectorLightDirection1181')
local Dynamics=V.require('DirectorDynamics607')
local Solo=V.require('DirectorInstrumentSolo607')
local function active(list,t)
 if not list then return end
 local lo,hi=1,#list
 while lo<=hi do
  local mid=floor((lo+hi)*.5)
  local c=list[mid]
  if t<c.start then hi=mid-1 elseif t>=c.finish then lo=mid+1 else return c end
 end
end
local function event(book,t,focal)
 if focal then
  local c=Dynamics.at(book,t)
  if c then return c,c.bold1175 and 'release' or 'gentle' end
  c=active(book.cues,t)
  if c and c.phase=='drop' then return c,'release' end
 end
 local br=active(book.breaks,t)
 if br then return br,'break' end
 local solo,x,z,_,trust=Solo.at(book,t,focal)
 if solo and trust and trust>0 and solo.finish-solo.start>=3.5 then
  return solo,'solo',x*trust,z*trust
 end
end
local function ordinary(scene,plot)
 if scene.action=='establish' then return 'open' end
 if scene.action=='resolve' then return 'answer' end
 if scene.action=='thin' or scene.action=='hold' then return 'space' end
 if scene.action=='reprise' then return 'recall' end
 return roles[plot.column]
end
-- A scored window can begin or end inside an ordinary scene. Fade the
-- ordinary look to neutral over the adjoining half second on either side.
-- These are read-only score lookups, so a seek lands on the same envelope.
function M.shoulder(book,t,focal)
 local b=event(book,t+.52,focal)
 local a=t>=.52 and event(book,t-.52,focal)
 local gap=.52
 if b and b.start>=t then gap=b.start-t end
 if a and a.finish<=t then gap=min(gap,t-a.finish) end
 return ease(gap/.52)
end
function M.select(book,scene,t,plot,focal,only)
 local style=styles[book.director]
 local cue,role,x,z=event(book,t,focal)
 -- A verified arrival overrides a normal phrase until the complete release.
 -- Each Director keeps their established signature fields for occasional
 -- statements. The other planes still hear the same musical instruction.
 if only then
  local rec=book.sceneScores and book.sceneScores[scene.index]
  if rec and rec.light1181 then
   local plan,why,lens
   if cue then
    plan,why=Direction.event(book,cue,role)
   else
    plan,why,lens=rec.light1181,rec.motive1181,rec.echoLens1181
    role=plan.role
    if rec.signature1181 then return plot,role,nil,nil,nil,nil,plan,why,lens end
   end
   return library[role][plan.column],role,style,cue,x,z,plan,why,lens
  end
 end
 local start=cue and cue.start or scene.start
 local index=scene.recursFrom or scene.index
 -- A live, undigested stream has a short session key. Never depend on
 -- its memory address for a selection, or assume it has digest bytes.
 local seed=#book.sha==64 and (book.sha:byte(1)+3*book.sha:byte(9)+book.sha:byte(31))
    or floor(book.duration*1000)
 -- Keep a projected motif recognizable through reprise. Every style gets
 -- access to every shape, with its signature axis and order of responses.
 local key=(seed+index*5+floor(index/4)*3)
 if cue then
  -- Do not change the chosen scene, origin or facing across a scene boundary
  -- inside an established cue. First soft arrival states the Director theme.
  local first=book.gentle607 and book.gentle607[1]==cue
  key=first and 0 or seed+floor(start*10)
 else
  role=ordinary(scene,plot)
  if key%5==0 or not only and key%3~=0 then
   return plot,role
  end
 end
 local v=1+(style[1]-1+key)%8
 return library[role][v],role,style,cue,x,z
end
-- Distinct response for projected masks. Never change the renderer's UV,
-- pattern, speed, stencil or clipping. One gain at the physical projector.
function M.projection(index,x,z,u,bank)
 if index==1 then return pin(lane(x)+.36*lane(z)-.6*u)
 elseif index==2 then return bar(x+z-u)*bar(x-z+.63*u)
 elseif index==3 then return ease(.74*bar(z-.52*u)+.26*lane(x))
 elseif index==4 then return pin(lens(x,z)*1.56-.84*u)
 elseif index==5 then return petals(x,z,1-u)
 elseif index==6 then return shadow(x,z,1-u)
 elseif index==7 then return pass(bar(z-.39*u),pin(x+.49*u),u)
 end
 return drift(x,z,u)
end
function M.bind(sampler)
 for role,row in pairs(library)do
  for j,p in ipairs(row)do
   p.name=p[1];p.sample=sampler;p.intent=role;p.column=j
  end
 end
end
M.library=library
return M
