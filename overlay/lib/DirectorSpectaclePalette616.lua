-- Variations on the permitted outdoor effect. This module cannot schedule
-- a birth, enlarge a budget, change exposure or modify a surface witness.
local M={}
M.library={
 fireworks={'Saturn shells','palm breaks'},sparks={'silver comb','twin sprays'},
 water={'crossing jets','fountain bowl'},waterfall={'arched falls','split cascade'},
 comets={'crosswind','sky fan'},confetti={'paper wings','paper spiral'},
 streamers={'corkscrew','ribbon gate'},curtain={'folded screen','rain arch'},
 sphere={'orbital cage','breathing lens'},swarm={'butterfly','double helix'},
 celestial={'spiral galaxy','star flower'},gravity={'lift grid','anti-rain rings'},
 vortex={'twin funnels','hourglass'},fracture={'rift crown','forked spire'},
 plasma={'magnetic bridge','twisted ladder'},aurora={'polar bowl','crossing veils'},
 portal={'infinity gate','satellite rings'},crystal={'ice staircase','orbiting shards'}}
local casts={headliner=1,laser_architect=3,cinematic=2,bass_destroyer=4,trance_dream=5,underground=0,chaos=6}
local phrases={hard_release=1,bass_release=3,delayed=2,percussive=5,secondary_drop=4,euphoric=6,climax=7,finale=8,full_release=9}
function M.design(e,q)
 local d=casts[q.book.director]
 local c=q.cue
 local phrase=phrases[c.delivery608]
 local list=M.library[e.id]
 if not list or not d or not phrase or not c.move607 then return end
 -- Credit a recurring figure with the opposite answer. The original
 -- remains one of three choices, and always owns restrained arrivals.
 local v=(phrase+d+math.floor(e.seed/251)+(c.echo608 and 1 or 0))%3
 if v~=0 then e.cast616=v;e.title616=list[v] end
end
local sin,cos,pi=math.sin,math.cos,math.pi
local tau=pi*2
-- Aerial geometry in the admission-time plane. The axes belong to the
-- installed shot, and are independent of any subsequent camera change.
function M.shell(e,v,id,i,n,s,u,x,y,z)
 local f=i/n
 local ang=f*tau
 local side,up,depth
 if id=='sphere' then
  if v==1 then
   local a=ang+u*1.4
   local k=(i%3)*pi/3+.7*u
   side,up,depth=cos(a)*cos(k),sin(a)*.86,cos(a)*sin(k)
  else
   side,up,depth=x*(.7+.30*u),y*(.27+.62*u),z*(1-.55*u)
  end
 elseif id=='swarm' then
  if v==1 then
   local wing=sin(ang)*(.57+.42*math.abs(sin(ang*3)))
   side,up,depth=wing,cos(ang)*.75,.6*sin(ang*2+u*3)
  else
   local k=f*tau*1.25+u*3+(i%2)*pi
   side,up,depth=.62*cos(k),1.48*(f-.5),.62*sin(k)
  end
  -- Begin on the parent torus, finish in the drawn figure.
  local w=u*(2-u)
  side=side*w+x*(1-w);up=up*w+y*(1-w);depth=depth*w+z*(1-w)
 else
  if v==1 then
   local k=f*tau+u*1.3+s*tau/3
   side,up,depth=cos(k)*f,.43*sin(k)*f+.18*y,sin(k)*f
  else
   local k=ang+u*.68+s*.37
   local a=.68+.29*cos(5*ang)
   side,up,depth=a*cos(k),.76*a*sin(k),.31*sin(ang*5+s)
  end
 end
 return side*e.rx-depth*e.rz,up,side*e.rz+depth*e.rx
end
function M.field(e,v,id,f,u,i)
 local angle=f*tau+1.8*u
 local side,up,depth
 if id=='portal' then
  if v==1 then side,up,depth=30*cos(angle),28+13*sin(2*angle),8*sin(angle)
  else
   local k=i%2==0 and -1 or 1
   side,up,depth=k*(14+3*u)+11*cos(angle),29+12*sin(angle)+k*5,7*k*cos(angle)
  end
 elseif id=='plasma' then
  if v==1 then side,up,depth=(f-.5)*65,19+24*sin(f*pi),9*sin(angle*2)
  else
   local k=i%2==0 and -1 or 1
   side,up,depth=k*15*cos(angle),8+46*f,k*15*sin(angle)
  end
 elseif v==1 then
  side,up,depth=40*cos(angle),46+9*sin(2*angle+u),19*sin(angle)
 else
  local k=i%2==0 and -1 or 1
  side,up,depth=(f-.5)*81,47+k*(f-.5)*30,9*k*cos(angle)
 end
 return e.origin.x+side*e.rx-depth*e.rz,e.origin.y+up,e.origin.z+side*e.rz+depth*e.rx
end
return M
