-- Focused unit tests against production cohort, release and flash functions.
-- The release planner delegates bank geometry to the production dynamics module.
local V,modules={},{}
function V.require(name)
 if not modules[name] then modules[name]=assert(loadfile('lib/'..name..'.lua'))(V) end
 return modules[name]
end
local S=assert(loadfile('lib/DirectorLaserStory556.lua'))({require=function(k)
 if k=='DirectorDynamics607' then return V.require(k) end
 return {}
end})
local F=assert(loadfile('lib/DirectorFlashBudget674.lua'))()
local P=assert(loadfile('lib/ProfessionalLighting454.lua'))({require=function(n)if n=='DirectorFlashBudget674' then return F end;error(n)end})
local n=0;local function ck(v,m)n=n+1;assert(v,m)end
local view={valid=true,ex=200,ey=8,ez=90,fx=0,fy=0,fz=1,rx=1,ry=0,rz=0,ux=0,uy=1,uz=0,halfX=.67,halfY=.48}
local stage={maxX=420,maxZ=450,y=0}
local points={{x=176,y=32,z=194},{x=224,y=32,z=194}}
local q={cue={phase='drop',arrival=40,id='test'},phase='pre_drop',t=36,amount=1,key='test',focuses=points,book={director='chaos'},releaseView=view,stage=stage}
local mounts={};for i=1,12 do mounts[#mounts+1]={id=i,bank=(i%2)+1,x=100+i*15,y=85,z=250}end
local function identity(v)return v.id,1 end
for quota=0,6 do
 local st=S.cloudCohort570(q,mounts,quota,0,identity,nil);ck(st and st.count==quota*2,'quota by bank')
 local reverse={};for i=#mounts,1,-1 do reverse[#reverse+1]=mounts[i]end
 local fresh=S.cloudCohort570(q,reverse,quota,0,identity,nil)
 for i=1,#mounts do ck(S.cloudReserved570(q,st,i,1)==S.cloudReserved570(q,fresh,i,1),'order independent')end
 q.t=39.8;ck(S.cloudCohort570(q,{},quota,0,identity,st)==st,'stable lease');ck(S.cloudCohort570(q,mounts,quota,0,identity,nil)==nil,'no late lease');q.t=36
end
q.amount=.5;ck(S.cloudCohort570(q,mounts,4,0,identity,nil)==nil,'manual partial veto');q.amount=1
q.phase='drop_release';ck(S.cloudCohort570(q,mounts,4,0,identity,nil)==nil,'no release enrollment');q.phase='pre_drop'
local d={points=points,right={x=1,z=0},view=view};local sites={}
for i=1,6 do local x,y,z,rx,rz,half,w,front=P.dropBlinderLayout570(d,i,6,function(x,z)return x>=0 and z>=0 and x<=420 and z<=450 end);ck(front and x>=0 and z>=0 and half<=5 and w<=8.4,'world front row');ck(not sites[x..':'..z],'distinct fixture faces');sites[x..':'..z]=true;local a,b,c,_,_,_,_,f=P.dropBlinderLayout570(d,i,6,function()return false end);ck(not f and a and b and c,'invalid front uses focal fallback')end
local a=40
local f={songId='test',serial=1,directorSharedConductor=true,decoderQualified577=true,decoderAuthority576='source',raveEnabled=true,laserBusGate=1,directorDropLease568=true,audienceBlinderEnabled877=true,directorDropPayoff568={roomProof='witnessed_shared_drop_568',sourceClock='original_song_seconds',arrival=a}}
local last=.7
for i=0,331 do local t=a+i/1000;f.time=t;f.worldTourTime=t;f.directorDropPayoff568.time=t;local v=F.blinder(f,t,'standard',1);ck(v>=0 and v<=.7 and v<=last+1e-8,'monotone capped pulse');ck(F.blinder(f,t,'reduced',1)==0 and F.blinder(f,t,'no_flash',1)==0,'no reduced/no flash');ck(F.room(f,t,'standard',1)==0,'one owner');if i==230 then ck(v>0 and v<.15,'existing late frame decay preserved')end;if i>330 then ck(v==0,'no extended pulse')end;last=v end
f.time=a+1;f.worldTourTime=f.time;f.directorDropPayoff568.time=f.time;ck(F.blinder(f,f.time,'standard',1)==0,'post-drop no flash')
-- Exercise visible release candidates for varied mount and shared-point geometry.
local function dist(p,sx,sy,sz,v)local dx,dy,dz=v.x-sx,v.y-sy,v.z-sz;local u=math.max(0,math.min(1,((p.x-sx)*dx+(p.y-sy)*dy+(p.z-sz)*dz)/(dx*dx+dy*dy+dz*dz)));return math.sqrt((p.x-sx-dx*u)^2+(p.y-sy-dy*u)^2+(p.z-sz-dz*u)^2)end
local base,extra=0,0
for _,hx in ipairs({.25,.40,.67}) do view.halfX=hx;for x=60,340,20 do for z=110,410,20 do for _,h in ipairs({68,90,120})do local p=points[1];local normal=S.visibleReleasePlan569(q,q.cue,1,x,z,x,h,z,0,p,1,x+95,18,z,false);local plan=normal or S.visibleReleasePlan569(q,q.cue,1,x,z,x,h,z,0,p,1,x+95,18,z,true);if normal then base=base+1 elseif plan then extra=extra+1 end;if plan then ck(#plan==4,'four destinations');for _,v in ipairs(plan)do ck(v.x>=8 and v.x<=420 and v.z>=8 and v.z<=450,'world bounds');ck(math.abs(v.px)<=.94 and math.abs(v.py)<=.84,'locked view bounds');for _,fp in ipairs(points)do ck(dist(fp,x,h,z,v)>=23-1e-6,'clear every focal point')end end end end end end end
ck(base>0 and extra>0,'adaptive fallback adds valid geometry');print('PASS DEV570 COHORT AND BLINDER',n,'assertions',base,'normal plans',extra,'additional adaptive plans')
