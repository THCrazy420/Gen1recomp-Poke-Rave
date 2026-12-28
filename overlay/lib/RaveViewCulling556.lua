-- Pass556 private: geometry-only camera frustum culling with a 15 degree
-- angular guard band OUTSIDE each actual visible edge. The show, motors,
-- world fixture identities, audio, sources, leases, and contact authority
-- always continue while an item is out of view. CPU-side raster admission only.
-- Invalid/missing/pole-degenerate camera -> draw normally (fail open).
local M={VERSION='PASS558_CAMERA_POSE_AND_FAST_NORMALS',MARGIN_DEGREES=15}
local sin,cos,tan,atan,sqrt,abs=math.sin,math.cos,math.tan,math.atan,math.sqrt,math.abs
local rad=math.pi/180
local function finite(n) return type(n)=='number' and n==n and n>-1e12 and n<1e12 end
function M.update(v,ctx,margin)
 ctx=ctx or {};ctx.valid=false
 -- Reusing a view context must invalidate its most recent ribbon on every
 -- pose update, including any early exit from a missing or invalid camera.
 if ctx._ribbonProjection then ctx._ribbonProjection[1]=nil end
 if type(v)~='table' then return ctx end
 local e,f=v.eye,v.focus
 if type(e)~='table' or type(f)~='table' then return ctx end
 local ex,ey,ez=tonumber(e[1]),tonumber(e[2]),tonumber(e[3])
 local fx,fy,fz=tonumber(f[1]),tonumber(f[2]),tonumber(f[3])
 local vfov=tonumber(v.fovY)
 if not(ex and ey and ez and fx and fy and fz and vfov) then return ctx end
 if not(finite(ex) and finite(ey) and finite(ez) and finite(fx) and finite(fy) and finite(fz) and vfov>.15 and vfov<2.7) then return ctx end
 local dx,dy,dz=fx-ex,fy-ey,fz-ez
 local dl=sqrt(dx*dx+dy*dy+dz*dz);if dl<1e-5 then return ctx end
 dx,dy,dz=dx/dl,dy/dl,dz/dl
 -- Pass557: use the authoritative up from Battle Art's actual, already
 -- completed viewProjection() rather than guessing WORLD UP. The original
 -- diorama camera is top-down at zero pitch and has no `camera` object;
 -- its up is NEGATIVE Z. Using world Y made the cross product singular,
 -- previously disabling culling precisely in overhead camera views.
 -- Require a pose/FOV match, otherwise treat the candidate as stale.
 local up=nil;local poseSource='implicit_world_y'
 local ac=v.atmosphereCameraCandidate
 if type(ac)=='table' and type(ac.up)=='table' and type(ac.eye)=='table' and type(ac.focus)=='table'
    and abs((tonumber(ac.fov) or -99)-vfov)<.002
    and abs((tonumber(ac.eye[1]) or -99)-ex)+abs((tonumber(ac.eye[2]) or -99)-ey)+abs((tonumber(ac.eye[3]) or -99)-ez)<.005
    and abs((tonumber(ac.focus[1]) or -99)-fx)+abs((tonumber(ac.focus[2]) or -99)-fy)+abs((tonumber(ac.focus[3]) or -99)-fz)<.005 then
   up=ac.up;poseSource='matched_native_view_projection'
 elseif v.camera and type(v.camera.up)=='table' then
   up=v.camera.up;poseSource='explicit_camera_up'
 end
 local ux,uy,uz=type(up)=='table' and tonumber(up[1]) or 0,type(up)=='table' and tonumber(up[2]) or 1,type(up)=='table' and tonumber(up[3]) or 0
 if not(finite(ux) and finite(uy) and finite(uz)) then return ctx end
 local rx,ry,rz=dy*uz-dz*uy,dz*ux-dx*uz,dx*uy-dy*ux
 local rl=sqrt(rx*rx+ry*ry+rz*rz)
 if rl<.00001 and up==nil then
   -- Conservative physically correct implicit-orbit pole fallback. The
   -- original flat camera points down Y with north = screen-up (-Z).
   -- For a nearly vertical camera with no attested up, require Y to be
   -- nearly the entire look vector; other degenerate cameras fail open.
   if abs(dy)>.9999 then
     ux,uy,uz=0,0,dy<0 and -1 or 1
     rx,ry,rz=dy*uz-dz*uy,dz*ux-dx*uz,dx*uy-dy*ux
     rl=sqrt(rx*rx+ry*ry+rz*rz)
     poseSource='implicit_vertical_orbit_fallback'
   end
 end
 if rl<.00001 then return ctx end
 rx,ry,rz=rx/rl,ry/rl,rz/rl
 ux,uy,uz=ry*dz-rz*dy,rz*dx-rx*dz,rx*dy-ry*dx
 local w,h
 if type(v.size)=='function' then local ok,a,b=pcall(v.size);if ok then w,h=tonumber(a),tonumber(b) end end
 if not(w and h and h>0) and love and love.graphics and type(love.graphics.getDimensions)=='function' then
  local ok,a,b=pcall(love.graphics.getDimensions);if ok then w,h=tonumber(a),tonumber(b) end
 end
 if not(w and h and w>0 and h>0) then return ctx end
 local aspect=math.max(.35,math.min(3,w/h))
 local halfY=vfov*.5;local halfX=atan(tan(halfY)*aspect)
 local pad=math.max(0,math.min(15,tonumber(margin) or 15))*rad
 -- Never permit a >=90 degree half-angle: a backwards ray can't be drawn
 -- with the ordinary forward near-plane frustum.
 ctx.tx=tan(math.min(1.5533,halfX+pad));ctx.ty=tan(math.min(1.5533,halfY+pad))
 -- Pass558: the edge plane norms are invariant over ALL beam segments and
 -- volume candidates within the frame. Two square roots per laser segment
 -- were wasted thousands of times on native high-load frames.
 ctx.nx=sqrt(1+ctx.tx*ctx.tx);ctx.ny=sqrt(1+ctx.ty*ctx.ty)
 ctx.ex,ctx.ey,ctx.ez=ex,ey,ez
 ctx.fx,ctx.fy,ctx.fz=dx,dy,dz
 ctx.rx,ctx.ry,ctx.rz=rx,ry,rz
 ctx.ux,ctx.uy,ctx.uz=ux,uy,uz
 ctx.aspect=aspect;ctx.halfX=halfX;ctx.halfY=halfY;ctx.marginDegrees=margin or 15
 ctx.poseSource=poseSource
 ctx.valid=true
 return ctx
end
local function coordinates(c,x,y,z)
 local xx,yy,zz=x-c.ex,y-c.ey,z-c.ez
 return xx*c.rx+yy*c.ry+zz*c.rz,xx*c.ux+yy*c.uy+zz*c.uz,xx*c.fx+yy*c.fy+zz*c.fz
end
-- Conservative sphere vs five padded camera planes; skips only entirely
-- out-of-frustum volumes. Radius supports large true 3D fog and cloud volumes.
function M.sphere(c,x,y,z,r)
 if not(c and c.valid) then return true end
 if not(finite(x) and finite(y) and finite(z)) then return true end
 local sx,sy,sz=coordinates(c,x,y,z);r=math.max(0,tonumber(r) or 0)
 if sz+r<.015 then return false end
 local nx=r*(c.nx or sqrt(1+c.tx*c.tx));local ny=r*(c.ny or sqrt(1+c.ty*c.ty))
 return sx+c.tx*sz>=-nx and -sx+c.tx*sz>=-nx
    and sy+c.ty*sz>=-ny and -sy+c.ty*sz>=-ny
end
-- No nested closure allocation: this is called thousands of times every native
-- frame. Scalar-only plane clipping avoids transient Lua closures and GC.
local function clipPlane556(v0,v1,a,b,extra)
 v0=v0+extra;v1=v1+extra
 if v0<0 and v1<0 then return false,a,b end
 if v0>=0 and v1>=0 then return true,a,b end
 local u=v0/(v0-v1)
 if v0<0 then if u>a then a=u end else if u<b then b=u end end
 return a<b,a,b
end
-- Liang-Barsky clipping of a line against five view planes, expanded by the
-- *physical beam radius*. Only disposable GPU centerline vertices are clipped,
-- NEVER world laser segments, collision contacts or physical moving heads.
function M.segment(c,ax,ay,az,bx,by,bz,width)
 if not(c and c.valid) then return true,ax,ay,az,bx,by,bz,false end
 -- Share only camera-space projections for successive ribbons of a beam.
 -- The physical width and every clip plane still apply to each ribbon.
 local p=c._ribbonProjection
 local x0,y0,z0,x1,y1,z1
 if p and p[1]~=nil and p[1]==ax and p[2]==ay and p[3]==az then
  x0,y0,z0=p[7],p[8],p[9]
  if p[4]==bx and p[5]==by and p[6]==bz then
   x1,y1,z1=p[10],p[11],p[12]
  else
   -- A short source bloom shares only the start with the longer beam.
   -- Keep the full beam cached for the next layer.
   if not(finite(bx) and finite(by) and finite(bz)) then
    return true,ax,ay,az,bx,by,bz,false
   end
   x1,y1,z1=coordinates(c,bx,by,bz)
  end
 else
  if not(finite(ax) and finite(ay) and finite(az) and finite(bx) and finite(by) and finite(bz)) then
   return true,ax,ay,az,bx,by,bz,false
  end
  x0,y0,z0=coordinates(c,ax,ay,az);x1,y1,z1=coordinates(c,bx,by,bz)
  -- Zero-width Director visibility probes do not share ribbon layers.
  if width~=0 then
   if not p then p={};c._ribbonProjection=p end
   p[1],p[2],p[3],p[4],p[5],p[6]=ax,ay,az,bx,by,bz
   p[7],p[8],p[9],p[10],p[11],p[12]=x0,y0,z0,x1,y1,z1
  end
 end
 local buffer=math.max(0,math.min(200,tonumber(width) or 0))*.5
 local a,b,ok=0,1,true
 ok,a,b=clipPlane556(z0-.015,z1-.015,a,b,buffer)
 if not ok then return false end
 local wX=buffer*(c.nx or sqrt(1+c.tx*c.tx));local wY=buffer*(c.ny or sqrt(1+c.ty*c.ty))
 ok,a,b=clipPlane556(x0+c.tx*z0,x1+c.tx*z1,a,b,wX)
 if not ok then return false end
 ok,a,b=clipPlane556(-x0+c.tx*z0,-x1+c.tx*z1,a,b,wX)
 if not ok then return false end
 ok,a,b=clipPlane556(y0+c.ty*z0,y1+c.ty*z1,a,b,wY)
 if not ok then return false end
 ok,a,b=clipPlane556(-y0+c.ty*z0,-y1+c.ty*z1,a,b,wY)
 if not ok then return false end
 local clipped=a>1e-7 or b<1-1e-7
 if not clipped then return true,ax,ay,az,bx,by,bz,false end
 local dx,dy,dz=bx-ax,by-ay,bz-az
 return true,ax+dx*a,ay+dy*a,az+dz*a,ax+dx*b,ay+dy*b,az+dz*b,true
end
return M
