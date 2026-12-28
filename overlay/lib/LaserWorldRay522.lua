-- Pass522 world-ray continuation. This only extends ordinary optical RAYS,
-- not the intentionally finite lines in laser sculptures or cloud art.
-- No camera vectors, beat triggers or opacity changes. Actual 8px world first
-- contact and all manual/safety shutters remain with CinematicAtmos.
local M={VERSION='522-visible-world-first-contact'}
local abs,max,min,sqrt=math.abs,math.max,math.min,math.sqrt
local function finite(x) local n=tonumber(x);if not n or n~=n or abs(n)>1000000 then return nil end;return n end
-- Preserve X-before-Z clipping and the original parallel-axis tolerance.
-- Keep all rectangle reads live, in order, but avoid building two axis
-- arrays and their enclosing table for every ray/rectangle pair.
local function interval(r,ax,az,ux,uz)
 local x0,x1,z0,z1=r.x0,r.x1,r.z0,r.z1
 if not(ax and ux and x0 and x1 and az and uz and z0 and z1) then return nil end
 local lo,hi=0,math.huge
 if abs(ux)<1e-9 then
  if ax<x0-1e-6 or ax>x1+1e-6 then return nil end
 else
  local t1,t2=(x0-ax)/ux,(x1-ax)/ux
  lo=max(lo,min(t1,t2));hi=min(hi,max(t1,t2))
 end
 if abs(uz)<1e-9 then
  if az<z0-1e-6 or az>z1+1e-6 then return nil end
 else
  local t1,t2=(z0-az)/uz,(z1-az)/uz
  lo=max(lo,min(t1,t2));hi=min(hi,max(t1,t2))
 end
 if hi<0 or hi<lo then return nil end
 return max(0,lo),hi
end
function M.domain(map,rendered,cellDims)
 local rects={}
 if type(rendered)=='table' and #rendered>0 then
  for _,r in ipairs(rendered)do if type(r)=='table' then
   rects[#rects+1]={x0=finite(r.x0),x1=finite(r.x1),z0=finite(r.z0),z1=finite(r.z1)} end end
 end
 if #rects==0 and type(cellDims)=='function' then
  local w,h=cellDims(map)
  if (tonumber(w)or 0)>0 and (tonumber(h)or 0)>0 then
   rects[1]={x0=.5,x1=w*16-.5,z0=.5,z1=h*16-.5} end
 end
 return rects
end
local function earlier(a,b) return a[1]<b[1] end
function M.exitDistance(ax,az,ux,uz,rects)
 if not rects then return nil end
 -- Most rays intersect just the home map or one neighbor as well.
 -- Keep those intervals on the stack. Only a third intersection needs
 -- the full sorted list. No scratch aliasing or scene lifetime.
 local a,b,c,d,spans
 for _,r in ipairs(rects)do
  local lo,hi=interval(r,ax,az,ux,uz)
  if lo and hi<math.huge then
   if not a then a,b=lo,hi
   elseif not c then c,d=lo,hi
   else
    if not spans then spans={{a,b},{c,d}} end
    spans[#spans+1]={lo,hi}
   end
  end
 end
 if not spans then
  if not a then return nil end
  if c and c<a then a,b,c,d=c,d,a,b end
  if not (a<=1e-5) then return nil end
  local covered=max(0,b)
  if c and c<=covered+1.01 then covered=max(covered,d) end
  return covered
 end
 table.sort(spans,earlier)
 local covered,entered=0,false
 -- 1 unit gap bridges the two half-cell-inset boundaries of CONNECTED maps.
 -- Never continue through an unrendered, disconnected map or imaginary wall.
 for _,s in ipairs(spans)do
  if s[1]<=covered+(entered and 1.01 or 1e-5) then
   covered=max(covered,s[2]);entered=true
  else break end
 end
 return entered and covered or nil
end
function M.extendOne(ss,rects)
 if not(ss and (tonumber(ss[10])or 0)>.001) then return false,'unlit' end
 -- Explicit emitter classification, not signed integer world coordinates.
 -- Ordinary stage/voxel fixtures can have NEGATIVE X/Z IDs, and sculptural
 -- line segments can have POSITIVE IDs. Only the real emitted ray is extended.
 -- Pass712: slot 34 is the frame-epoch ownership token of Pass680,
 -- NOT a persistent boolean ray classifier. A valid beam becomes invisible
 -- to this extender as soon as the build epoch advances beyond 1 if we test
 -- ss[34]==1. Slot 35 is exclusively the current-build RAY identity.
 -- Keep legacy literal 34==1 for old test/archive inputs; never infer from a
 -- positive fixture ID (finite sculpture lines can use those IDs as well).
 if ss[35]~=1 and ss[34]~=1 then return false,'finite_art_or_unclassified' end
 local ax,ay,az=finite(ss[1]),finite(ss[2]),finite(ss[3]);local bx,by,bz=finite(ss[4]),finite(ss[5]),finite(ss[6])
 if not(ax and ay and az and bx and by and bz) then return false,'nonfinite' end
 local dx,dy,dz=bx-ax,by-ay,bz-az
 local horizontal=sqrt(dx*dx+dz*dz)
 if horizontal<.0001 then return false,'vertical_preserve' end
 local ux,uz=dx/horizontal,dz/horizontal
 local boundary=M.exitDistance(ax,az,ux,uz,rects)
 if not boundary then return false,'no_visible_world_domain' end
 if boundary<=horizontal+.01 then return false,'already_at_world_boundary' end
 local ratio=boundary/horizontal
 -- No motor pan or tilt adjustment: proportional extension preserves direction.
 ss[4],ss[5],ss[6]=ax+dx*ratio,ay+dy*ratio,az+dz*ratio
 return true,'world_domain_extended'
end
function M.extend(segs,n,rects,first)
 local changed=0;local skipped={}
 for i=math.max(1,tonumber(first)or 1),tonumber(n)or 0 do
  local ok,why=M.extendOne(segs[i],rects)
  if ok then changed=changed+1 else skipped[why]=(skipped[why]or 0)+1 end
 end
 return changed,skipped
end
return M
