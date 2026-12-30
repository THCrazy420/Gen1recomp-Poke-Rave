-- Native high-resolution production-release-candidate workstation rendering path, reference /mnt/data/19360.png.
-- This draws individual approved screens, NEVER the collage or a screenshot texture.
-- Native HUD-space rendering intentionally bypasses the Game Boy 160x144 canvas.
-- All existing workstation tabs have a native-resolution surface. Exact approved visual fidelity remains unqualified.
local V=...
local U={}
function U.resolveWorkbench1073(mod)
 -- The original host supplies V.require. Isolated historical Lua tests sometimes
 -- pass an empty module resolver; rehydrate the actual local implementation,
 -- never a fake state object, so the same source-facing contract gets tested.
 if type(mod)=="table" and type(mod.require)=="function" then
  local ok,result=pcall(mod.require,"BeatMakerWorkbench1073")
  if ok and type(result)=="table" and type(result.sync)=="function" then return result end
 end
 if type(debug)=="table" and type(debug.getinfo)=="function" and type(loadfile)=="function" then
  local info=debug.getinfo(1,"S")
  local dir=info and type(info.source)=="string" and info.source:match("^@(.+[\\/])[^\\/]+$")
  if dir then
   local chunk=loadfile(dir.."BeatMakerWorkbench1073.lua")
   if chunk then local ok,result=pcall(chunk)
    if ok and type(result)=="table" and type(result.sync)=="function" then return result end
   end
  end
 end
 error("Poke DAW Workbench1073 source module unavailable")
end
U.Workbench1073=U.resolveWorkbench1073(V)
local G=nil
local fontCache={}
local W,H=1200,675
U.DESKTOP43_H=900
local s,ox,oy=1,0,0
-- The user's approved hand-drawn logo is extracted ONLY as a brand-art asset.
-- No screenshots are blitted as panel backgrounds or used for clickable UI.
local approvedLogo,logoTried=nil,false
local function branding(x,y,w,h,fallback)
 local g=love and love.graphics
 if g and not logoTried then
  logoTried=true
  local mod=V and V.mod
  local p=mod and mod.path and (mod.path.."/assets/ui/beatmaker/approved_logo.png")
  if mod and mod.assets and type(mod.assets.path)=="function" then
   local ok,r=pcall(function()return mod.assets:path("assets/ui/beatmaker/approved_logo.png")end)
   if ok and r then p=r end
  end
  if p and g.newImage then
   local ok,r=pcall(g.newImage,p)
   if ok and r then approvedLogo=r end
  end
 end
 if approvedLogo and g and g.draw then
  g.setColor(1,1,1,1)
  local iw,ih=approvedLogo:getWidth(),approvedLogo:getHeight()
  local fit=math.min(w*s/iw,h*s/ih)
  local dx=ox+x*s+(w*s-iw*fit)/2
  local dy=oy+y*s+(h*s-ih*fit)/2
  g.draw(approvedLogo,math.floor(dx+.5),math.floor(dy+.5),0,fit,fit)
  return true
 end
 return false
end
local hits={}
-- Kanto display palette
local C={
 bg={.072,.093,.172},top={.119,.157,.258},panel={.105,.137,.236},
 panel2={.137,.18,.29},panel3={.207,.262,.385},stroke={.265,.326,.457},
 text={.982,.98,.946},muted={.737,.794,.89},shadow={.041,.065,.139},
 purple={.378,.308,.702},cyan={.065,.404,.474},blue={.209,.349,.63},
 pink={.631,.246,.445},orange={.632,.345,.169},green={.098,.41,.307},
 red={.702,.169,.241},white={1,1,1},aqua={.388,.892,.893},
 mint={.486,.922,.654},rose={1,.479,.585},amber={1,.796,.422},
 edge={.065,.068,.153},ink={.124,.15,.235},cream={1,.975,.869},
 yellow={1,.87,.348},case={.91,.177,.27},sheen={1,.482,.526},rim={.56,.065,.178},
 glass={.04,.63,.97},glassDark={.03,.26,.63},sky={.20,.85,1},
 lcd={.766,.909,.79},lcdShade={.442,.623,.549},lcdInk={.084,.196,.216},
 rubber={.606,.077,.158},pianoKey={.942,.932,.86},go={.575,.923,.597}
}
-- Distinct paint and text colors. Narrow text uses the higher contrast
-- variant on dark panels without making active button faces overly bright.
U.studioInk={cyan="aqua",orange="amber",green="mint",red="rose",purple={.745,.672,1},blue={.55,.771,1},pink={1,.588,.781}}
-- Pixel-align glyph origins at native display resolution to avoid the previous
-- low-resolution canvas interpolation and fractional-position text softness.
local function px(v)return math.floor(ox+v*s+.5) end
local function py(v)return math.floor(oy+v*s+.5) end
local function scale(v)return v*s end
local function color(c,a)local t=C[c] or c or C.text;G.setColor(t[1],t[2],t[3],a or t[4] or 1)end
local function rect(x,y,w,h,c,r,stroke)
 color(c);G.rectangle("fill",px(x),py(y),scale(w),scale(h),scale(r or 0),scale(r or 0))
 if stroke then color(stroke);G.rectangle("line",px(x)+.5,py(y)+.5,scale(w)-1,scale(h)-1,scale(r or 0),scale(r or 0))end
end
-- Pass100: raster-font-independent vectors for the existing, approved micro-icons.
-- Drawn inside the ORIGINAL button rectangles; pointer geometry and menu layout
-- are unchanged. Gen1Recomp's default font omits some Unicode symbol glyphs.
local ICON={ ["■"]="stop",["▶"]="play",["●"]="record",["↻"]="loop",
 ["☰"]="menu",["☷"]="menu",["‹"]="left",["›"]="right",
 ["×"]="close",["−"]="minus",["→"]="right",["✦"]="spark",
 ["◯"]="radio",["◉"]="selected",["⌂"]="home",["♫"]="music",
 ["▣"]="panel",["★"]="star",["☆"]="staroutline",["▾"]="down" }
local function vectorIcon(glyph,cx,cy,size,tint)
 local kind=ICON[glyph]
 if not kind or not(G.line and G.polygon) then return false end
 local k=size/16
 local function p(x,y)return px(cx+x*k),py(cy+y*k)end
 local function line(x1,y1,x2,y2)local ax,ay=p(x1,y1);local bx,by=p(x2,y2);G.line(ax,ay,bx,by)end
 local function iconRect(mode,x,y,w,h)local ax,ay=p(x,y);G.rectangle(mode,ax,ay,w*size*s/16,h*size*s/16)end
 local function iconCircle(mode,x,y,r)local ax,ay=p(x,y);G.circle(mode,ax,ay,r*size*s/16)end
 local function polygon(...)local a={...};local points={};for i=1,#a,2 do
  local x,y=p(a[i],a[i+1]);points[#points+1]=x;points[#points+1]=y
 end;G.polygon("fill",points)end
 color(tint or "text")
 if G.setLineWidth then G.setLineWidth(math.max(1,1.7*s))end
 if kind=="stop" then iconRect("fill",-5,-5,10,10)
 elseif kind=="play" then polygon(-4,-6,6,0,-4,6)
 elseif kind=="record" then iconCircle("fill",0,0,5.6)
 elseif kind=="loop" then
  local pts={};for i=0,10 do local a=(-.68+i/10*1.67)*math.pi
   local x,y=p(math.cos(a)*5,math.sin(a)*5);pts[#pts+1]=x;pts[#pts+1]=y
  end;G.line(pts);polygon(2,-7,7,-6,5,-1)
 elseif kind=="menu" then for y=-5,5,5 do line(-6,y,6,y)end
 elseif kind=="left" then line(2,-6,-4,0);line(-4,0,2,6)
 elseif kind=="right" then line(-2,-6,4,0);line(4,0,-2,6)
 elseif kind=="close" then line(-5,-5,5,5);line(-5,5,5,-5)
 elseif kind=="minus" then line(-6,0,6,0)
 elseif kind=="spark" then polygon(0,-7,2,-2,7,0,2,2,0,7,-2,2,-7,0,-2,-2)
 elseif kind=="radio" or kind=="selected" then
  iconCircle("line",0,0,5.12)
  if kind=="selected" then iconCircle("fill",0,0,2.72)end
 elseif kind=="home" then
  line(-6,0,0,-6);line(0,-6,6,0);line(-4,-1,-4,6);line(4,-1,4,6);line(-4,6,4,6)
 elseif kind=="music" then
  line(0,-5,0,5);line(0,-5,6,-7);line(6,-7,6,3)
  iconCircle("fill",-2,5,3.52);iconCircle("fill",4,3,3.52)
 elseif kind=="star" or kind=="staroutline" then
  local points={}
  for i=0,9 do
   local radius=i%2==0 and 7 or 3.15
   local angle=i*math.pi/5-math.pi/2
   local sx,sy=p(radius*math.cos(angle),radius*math.sin(angle))
   points[#points+1]=sx;points[#points+1]=sy
  end
  if kind=="staroutline" then
   G.polygon("line",points)
  else
   -- LÖVE fills convex polygons; triangulate the five-point star around its centre.
   local mx,my=p(0,0)
   for i=1,#points,2 do
    local j=i+2;if j>#points then j=1 end
    G.polygon("fill",mx,my,points[i],points[i+1],points[j],points[j+1])
   end
  end
 elseif kind=="down" then polygon(-5,-2,5,-2,0,4)
 elseif kind=="panel" then
  iconRect("line",-6,-6,12,12)
  iconRect("fill",-3,-3,6,6)
 end
 return true
end
local function text(v,x,y,size,c,maxW)
 c=U.studioInk[c] or c
 -- A label may not draw beyond the real workbench, even when its caller
 -- neglects to pass maxW. At narrow host sizes, repair the font bounds first
 -- rather than letting an ellipsis cross a button or leave the screen.
 local label=tostring(v or "");local sz=math.max(W==1200 and s<.60 and 8 or 10,math.floor(size*s+.5))
 if x<0 or y<0 or x>=W-2 or y>=H-2 then return end
 if ICON[label] and vectorIcon(label,x+size*.42,y+size*.46,size*.7,c) then return end
 if not fontCache[sz] then local ok,f=pcall(G.newFont,sz);if ok then fontCache[sz]=f else return end end
 local f=fontCache[sz];G.setFont(f)
 local allowed=math.max(0,math.min(tonumber(maxW)or(W-x-5),W-x-4))
 if allowed<3 then return end
 if f:getWidth(label)>allowed*s then
  local full=label
  local ellipsis=f:getWidth("...")<=allowed*s and "..." or ""
  while #label>0 and f:getWidth(label..ellipsis)>allowed*s do
   local n=#label
   while n>1 do local byte=label:byte(n);if byte<128 or byte>=192 then break end;n=n-1 end
   label=label:sub(1,n-1)
  end
  if label~=full then label=label..ellipsis end
 end
 if U._auditText then U._auditText[#U._auditText+1]={original=tostring(v or ""),shown=label,x=x,y=y,width=f:getWidth(label)/math.max(.01,s),height=f:getHeight()/math.max(.01,s),available=allowed}end
 color(c or "text");G.print(label,px(x),py(y))
end
local function paragraph(value,x,y,size,c,maxW,lineHeight,maxLines)
 local current="";local lines=0
 local sz=math.max(12,math.floor(size*s+.5))
 if not fontCache[sz] then local ok,f=pcall(G.newFont,sz);if ok then fontCache[sz]=f else return end end
 local font=fontCache[sz]
 for word in tostring(value or""):gmatch("%S+") do
  local nextLine=current==""and word or(current.." "..word)
  if current~=""and font:getWidth(nextLine)>maxW*s then
   text(current,x,y+lines*lineHeight,size,c,maxW);lines=lines+1;current=word
   if lines>=maxLines then return end
  else current=nextLine end
 end
 if current~=""and lines<maxLines then text(current,x,y+lines*lineHeight,size,c,maxW)end
end
local function strictRouteHit(id)
 id=tostring(id or"")
 if id=="home"or id=="mode"or id=="ai"or id=="mybeats"or id=="sampler"or id=="settings"or id=="grid"or id=="synth"or id=="pads"or id=="mixernav"or id=="projectnav"or id=="workspacemenu"or id=="workspacetools"or id=="wtoolsclose"or id=="wtoolsprev"or id=="wtoolsnext"or id=="wtoolsgroupprev"or id=="wtoolsgroupnext"or id=="wtoolschoose"or id=="wtoolssearch"or id=="wtoolsclear"or id=="arrpaneltoggle"or id=="arrphoneinspector"or id=="mobilecreate"or id=="mobilemore"or id=="smartcreate"or id=="ideas"or id=="addtrack"or id=="addtrackclose"or id=="studio_back"or id=="studio_exit"or id=="menuclose"or id=="menuprev"or id=="menunext"or id=="flowcontinue"or id=="flowaudio"or id=="flowtakes"or id=="workflowmode"or id=="returnarrange"or id=="arrsourceprev"or id=="arrsourcenext"or id=="arrsourceedit"or id=="arrtoolpageprev"or id=="arrtoolpagenext"or id=="recordsetup"or id=="recordsetupclose"or id=="recordautomodeprev"or id=="recordautomodenext"then return true end
 if id:sub(1,9)=="addtrack:"then return true end
 if id=="wtoolsscope" or id:sub(1,11)=="wtoolsgoto:" or id:sub(1,11)=="wtoolsfind:" then return true end
 return id:sub(1,7)=="advnav:"
end
local function control(id,label,x,y,w,h,style,disabled)
 style=style or"panel2"
 rect(x,y,w,h,disabled and "panel" or (id and style or "shadow"),4,"stroke")
 text(label,x+11,y+(h-16)/2,14,disabled and"muted"or"text",w-18)
 if id and not disabled then hits[#hits+1]={id=id,x=x,y=y,w=w,h=h,strictTouch=strictRouteHit(id)}end
end
-- Center by the REAL raster font width, never the byte length of a string.
-- An emoji / icon label can occupy three UTF-8 bytes but render as one glyph.
-- Pass885: action labels must be legible, not silently replaced with "...".
-- Measure with the *actual* active LÖVE font, then fit single-line or wrap
-- complete words within the button face. Never change click/hit geometry.
-- Pass1173. All drawing stays in the native HUD's design coordinates.
-- No project/transport references persist in the artwork cache.
do
 local art,fonts={},{}
 local function path(key)
  local m=V and V.mod
  local file="assets/ui/beatmaker/kanto/"..key
  if m and m.assets and type(m.assets.path)=="function" then
   local ok,p=pcall(function()return m.assets:path(file)end)
   if ok and p then return p end
  end
  return m and m.path and m.path.."/"..file
 end
 function U.tile(k,x,y,w,h,opacity)
  if not (G.draw and G.newImage and w>0 and h>0)then return false end
  if art[k]==nil then
   local p=path(k..".png")
   local ok,v=pcall(function()
    if p then local t=G.newImage(p);if t.setFilter then t:setFilter("nearest","nearest")end;return t end
   end)
   art[k]=ok and v or false
  end
  local img=art[k];if not img then return false end
  G.setColor(1,1,1,opacity or 1)
  G.draw(img,px(x),py(y),0,scale(w)/img:getWidth(),scale(h)/img:getHeight())
  return true
 end
 -- Pass1174. Keep the original hit boxes and fit each sprite to a
 -- physical pixel rectangle inside the old 26 by 24 slot.
 local partnerRenderer
 function U.pet(i,x,y,size,ground)
  if not (G.draw and G.newImage and size>0) then return false end
  if partnerRenderer==nil then
   local ok,renderer=pcall(function()return V.require('DawPartners1174') end)
   partnerRenderer=ok and renderer or false
  end
  if partnerRenderer then
   local left,top=px(x),py(y)
   local ok,result=pcall(partnerRenderer.draw,G,U.partnerData,i,left,top,
    px(x+size)-left,py(y+size*24/26)-top,ground)
   if ok and result then return true end
  end
  return U.tile('partner'..i,x,y,size,size*24/26)
 end
 local labels={drums=1,beat=1,pads=2,arrange=3,synth=4,piano=5,mixer=6,assist=7,master=8,export=8}
 function U.partner(kind)return labels[kind] or 8 end
 function U.trackPet(t,i)
  if not t then return 8 end
  local n=tostring(t.name or ''):lower()
  if n:find('drum')or n:find('kick')or t.type=='drum'then return 1
  elseif n:find('snare')or n:find('hat')or n:find('perc')or n:find('clap')then return 2
  elseif n:find('bass')then return 3
  elseif n:find('arp')or n:find('chord')or n:find('keys')then return 4
  elseif n:find('lead')or n:find('melod')then return 5
  elseif n:find('pad')or n:find('air')then return 6
  elseif n:find('vocal')or t.type=='audio'then return 7 end
  return ((i or 1)-1)%7+1
 end
 U.pigments={{1,.51,.39},{1,.77,.34},{.27,.86,.67},{.34,.8,1},{.71,.58,1},{.51,.61,1},{1,.53,.76},{.39,.88,.86}}
 function U.dial(str,x,y,size,ink,limit)
  local sz=math.max(9,math.floor(size*s+.5))
  if fonts[sz]==nil then
   local p=path("PocketDial.ttf")
   if p then
    local ok,f=pcall(G.newFont,p,sz)
    fonts[sz]=ok and f and f.getWidth and pcall(f.getWidth,f,"0") and f or false
   else fonts[sz]=false end
  end
  local f=fonts[sz]
  if not f or (limit and f:getWidth(str)>scale(limit)) then return text(str,x,y,size*.8,ink,limit)end
  G.setFont(f);color(ink);G.print(str,px(x),py(y))
 end
 function U.frame(x,y,w,h)
  rect(x,y,w,h,"edge",5);rect(x+2,y+2,w-4,h-4,"cream",4)
  rect(x+4,y+4,w-8,h-8,"cream",3,"ink")
 end
 function U.case(w,h)
  rect(0,0,w,h,"case");rect(0,0,w,2,"sheen");rect(0,h-4,w,4,"rim")
  rect(0,h-1,w,1,"edge")
 end
 function U.lens(x,y,w)
  local r=w*.142
  local cx=x+r+2;local cy=y
  local function bead(dx,dy,radius,tint)
   color(tint);G.circle('fill',px(dx),py(dy),scale(radius))
  end
  bead(cx,cy,r*1.16,'edge');bead(cx,cy,r*1.08,'cream');bead(cx,cy,r*.97,'ink')
  bead(cx,cy,r*.88,'glassDark');bead(cx,cy-r*.09,r*.72,'glass')
  bead(cx-r*.12,cy-r*.25,r*.46,'sky')
  bead(cx-r*.34,cy-r*.43,r*.18,'white')
  for i=0,2 do
   local dx=x+w*(.39+.105*i);local dy=y-r*.59
   bead(dx,dy,r*.21,'edge');bead(dx,dy,r*.166,i==0 and'rose'or i==1 and'yellow'or'mint')
   bead(dx-r*.045,dy-r*.06,r*.065,'white')
  end
  U.dial('POKÉ DAW',x+w*.35,y-r*.09,w*.13,'edge',w*.65)
  U.dial('POKÉ DAW',x+w*.35,y-r*.18,w*.13,'yellow',w*.65)
 end
 function U.screen(x,y,w,h)
  rect(x,y,w,h,"edge",5)
  rect(x+2,y+2,w-4,h-4,"lcdShade",4)
  rect(x+2,y+4,w-4,h-6,"lcd",3)
 end
 function U.card(p,x,y,w,h)
  rect(x,y,w,h,'edge',6)
  local thumb=math.min((h-6)*1.45,w*.36)
  if #U.projectName(p)<=16 then U.tile('town',x+w-thumb-3,y+3,thumb,h-6)end
  local title=U.projectName(p)
  local slim=#title>16
  if slim then
   text(title,x+8,y+5,11,'text',w-16)
   U.tile('town',x+w-thumb-3,y+22,thumb,h-25)
  else text(title,x+8,y+6,13,'text',w-thumb-16) end
  text(p.dirty and 'Unsaved' or 'Saved',x+8,y+h-19,11,p.dirty and 'amber' or 'mint',w-thumb-15)
 end
 -- Bounded silhouettes of real notes or drum steps. No extra project model.
 -- Legacy generated phrases can extend past the nominal step count.
 -- The source preview uses the same quarter-beat scale as the piano roll.
 function U.previewSpan1173(pat)
  local len=math.max(.25,(tonumber(pat.steps) or 16)*.25,tonumber(pat.lengthBeats)or 0)
  local notes=pat.notes or {}
  for i=1,math.min(40,#notes) do
   local v=notes[i];len=math.max(len,(tonumber(v.start)or 0)+(tonumber(v.length)or .25))
  end
  return math.ceil(len*4)/4
 end
 function U.patternTrace(pat,x,y,w,h,ink,large)
  if not pat or w<26 or h<4 then return end
  local notes=pat.notes
  local lanes=pat.lanes
  local len=U.previewSpan1173(pat)
  if notes and #notes>0 then
   local hi,lo=0,127;local count=math.min(#notes,40)
   for i=1,count do local v=tonumber(notes[i].pitch)or 60;hi=math.max(hi,v);lo=math.min(lo,v)end
   for i=1,count do
    local note=notes[i]
    local t=math.max(0,tonumber(note.start)or 0)/len
    local wid=math.min((1-t)*w,math.max(1,(tonumber(note.length)or .25)*w/len-1))
    if wid>0 then rect(x+w*t,y+(hi-(tonumber(note.pitch)or 60))*(h-(large and 6 or 2))/math.max(1,hi-lo),wid,large and 6 or 2,ink,1)end
   end
  elseif lanes then
   local n=math.min(#lanes,3)
   for i=1,n do
    local events=lanes[i].steps or{}
    local steps=math.min(64,math.max(1,tonumber(pat.steps)or tonumber(pat.stepCount)or 16))
    for j=1,steps do
     local st=events[j]
     if type(st)=='table' and st.on then rect(x+(j-1)*w/steps,y+(i-1)*(h-1)/n,math.max(.5,w/steps*.68),large and 8 or 1.5,ink,1)end
    end
   end
  end
 end
end

local function getButtonFont(designSize)
 local pixels=math.max(W==1200 and s<.60 and 8 or 9,math.floor(designSize*s+.5))
 if not fontCache[pixels] then local ok,f=pcall(G.newFont,pixels);if ok then fontCache[pixels]=f end end
 return fontCache[pixels]
end
local function wrapButtonWords(body,font,innerW,maxLines)
 local words={};for word in tostring(body):gmatch("%S+")do words[#words+1]=word end
 if #words<2 then return nil end
 local memo={}
 local function search(i,remaining)
  if i>#words then return {},0 end
  if remaining==0 then return nil end
  local key=i..":"..remaining;if memo[key]~=nil then return memo[key][1],memo[key][2] end
  local best,bestPenalty=nil,math.huge;local line=""
  for j=i,#words do
   line=(j==i)and words[j]or(line.." "..words[j])
   local measured=font:getWidth(line)
   if measured>innerW then break end
   local rest,penalty=search(j+1,remaining-1)
   if rest then
    local candidate={line};for k=1,#rest do candidate[#candidate+1]=rest[k] end
    local score=penalty+(innerW-measured)^2+200*(#candidate-1)
    if score<bestPenalty then best,bestPenalty=candidate,score end
   end
  end
  memo[key]={best,bestPenalty};return best,bestPenalty
 end
 local lines=search(1,maxLines)
 if lines and #lines>0 then return lines end
 return nil
end
local buttonFitCache,buttonFitCount={},0
local function fitButtonLines(body,innerW,h)
 -- Cache bounded measured layouts: a real workbench redraws the same controls
 -- every frame, and remeasuring/rewrapping them every frame wastes CPU.
 local key=body.."\0"..math.floor(innerW+.5)..":"..math.floor(h*s+.5)..":"..math.floor(s*1000+.5)
 local cached=buttonFitCache[key]
 if cached then if cached[1]==false then return nil,nil,nil end;return cached[1],cached[2],cached[3] end
 -- Measure the fallback once per layout when a font lacks the minus sign.
 if body:find(" −$") then
  local f=getButtonFont(14)
  if f and f.hasGlyphs and not f:hasGlyphs("−") then body=body:gsub("−$","-") end
 end
 local function remember(lines,font,lineH)
  if buttonFitCount>=1024 then buttonFitCache={};buttonFitCount=0 end
  buttonFitCache[key]={lines or false,font,lineH};buttonFitCount=buttonFitCount+1
  return lines,font,lineH
 end
 -- A readable wrapped label is better than a tiny single line. Upper rows
 -- stay single-line when practical; 2 lines need genuine vertical clearance.
 for sz=14,10,-1 do
  local f=getButtonFont(sz)
  if f then
   local lineH=(f.getHeight and f:getHeight()or math.max(9,math.floor(sz*s+.5)))
   if f:getWidth(body)<=innerW and lineH<=h*s-4*s then return remember({body},f,lineH) end
   if 2*lineH<=h*s-4*s then
    local lines=wrapButtonWords(body,f,innerW,2)
    if lines and #lines>1 then return remember(lines,f,lineH) end
   end
  end
 end
 for sz=9,8,-1 do
  local f=getButtonFont(sz)
  if f then
   local lineH=f.getHeight and f:getHeight()or math.max(9,math.floor(sz*s+.5))
   if f:getWidth(body)<=innerW and lineH<=h*s-2*s then return remember({body},f,lineH) end
   if 2*lineH<=h*s-2*s then
    local lines=wrapButtonWords(body,f,innerW,2)
    if lines and #lines>1 then return remember(lines,f,lineH) end
   end
  end
 end
 return remember(nil,nil,nil)
end
-- Pass1173. Short captions on compact desktop. Preserve action IDs and original user names.
U.compactCommands1173={
 ['advnav:7']={['SONG / ARRANGE']='ARRANGE'},
 ['workspacetools']={['FIND COMMAND']='TOOLS',['ALL COMMANDS']='TOOLS'},
 ['arrsceneunique']={['UNIQUE']='ID'},
 ['arrnewloop']={['NEW LOOP']='+LOOP'},
 ['arrangeripple']={['RIPPLE OFF']='RPL OFF',['RIPPLE ON']='RPL ON'},
 ['arrmarkprev']={['‹ MARK']='‹ M'},
 ['arrmarknext']={['MARK ›']='M ›'},
 ['arrmarkadd']={['+ MARK']='+ M'},
 ['recordsetup']={['RECORD SETUP']='REC SETUP'},
 ['patterntools']={['PATTERN TOOLS']='PATTERN'},
 ['flowcontinue']={['NEXT: PERFORM']='PERFORM ›',['NEXT: MASTER']='MASTER ›',['NEXT: FX / AUTO']='FX ›'},
 ['lightworktab1015:MOTION']={['AIM / COLOR']='AIM + HUE'},
 ['lightworktab1015:INSPECT']={['CUE DETAIL']='DETAIL'},
 ['lightworktab1015:CAMERA']={['3D PREVIEW']='3D VIEW'},
 ['advaction:19']={['PARAMETER']='PARAM'},
 ['advaction:20']={['+ POINT @ PLAY']='+ POINT'},
 ['musicaltools']={['MUSICAL TOOLS']='MUSICAL'},
 ['pianolock']={['LOCK OFF']='L OFF',['LOCK ON']='L ON'},
 ['exportreceipt']={['EXPORT DETAILS']='DETAILS'},
 ['masterquicksettings']={['MASTER SETTINGS']='SETTINGS'},
 ['grid']={['Drum Sequencer']='Drums'},
 ['advnav:9']={['FX / Automation']='FX / Auto'},
 ['sampler']={['Sampler / Browser']='Sampler'},
 ['lightfullscreen995']={['FULL CANVAS 3D ›']='FULL 3D ›'},
 ['proworkfocus']={['LARGE METER VIEW']='METERS',['FULL MASTER TOOLS']='MASTER'},
 ['cliplauncher']={['CLIP LAUNCHER']='CLIPS'},
 ['takecomp']={['COMP RANGE']='COMP'},
 ['takeapply']={['APPLY TAKE']='APPLY'},
 ['takecompsave']={['SAVE RANGE TO MAP']='SAVE RANGE'},
 ['takecompmapapply']={['APPLY MAP']='USE MAP'},
 ['takecompmapdelete']={['DELETE MAP']='DEL MAP'},
 ['workspacemenu']={['WORKSPACES']='SPACES'},
 ['studio_exit']={['EXIT STUDIO']='EXIT'},
 ['mixgotoeq431']={['MASTER EQ']='EQ'},
 ['export_rate']={['44.1 KHZ']='44.1k',['48 KHZ']='48k'},
 ['multiadd']={['+ SELECTED SAMPLE']='+ SAMPLE'},
 ['pianotooltab:TRANSFORM']={['TRANSFORM']='CHANGE'},
 ['pianotooltab:EXPRESSION']={['EXPRESSION']='EXPR.'},
 ['pianotrackprev']={['TRACK −']='TRK −'},
 ['pianotracknext']={['TRACK +']='TRK +'},
 ['pianopage:next']={['ADD BAR']='+ BAR'},
 ['pianoghost']={['GHOST ON']='G ON',['GHOST OFF']='G OFF'},
 ['pianoscaleprev']={['SCALE −']='SC −'},
 ['pianoscalenext']={['SCALE +']='SC +'},
 ['lightcameralive']={['RE-ARM LIVE WORLD']='RE-ARM LIVE'},
 ['lightfullclose995']={['EXIT FULL CANVAS']='EXIT FULL'},
}
local function button(id,label,x,y,w,h,accent,disabled,pressed)
 if s<.64 and W==1200 and U.compactCommands1173[id] then label=U.compactCommands1173[id][label] or label end
 local down=pressed and not disabled
 local faceY=y
 local transport=id=="play"or id=="loop"or id=="record"or id=="stop"
 local nav=U.kNav
 local shellKey=id=='studio_exit'or id=='studio_back'
 local call=id=='project_save'or id=='workspacemenu'or id=='mobilemore'or id=='project_new'
 local face=disabled and"panel"or(accent or"panel2")
 local ink=disabled and "muted"or"text"
 local raised=false
 if not disabled then
  if transport then
   raised=true
   if id=="play"then face=down and "green" or "go";ink=down and "text"or"ink"
   elseif id=="record"then face=down and "red"or"ink";ink=down and "text"or"rose"
   elseif id=="loop"and down then face="ink";ink="yellow"
   else face="cream";ink="ink" end
  elseif shellKey then face="rubber";raised=true
  elseif nav then face=down and "panel3"or"top";ink=down and "yellow"or"muted"
  elseif call then face="yellow";ink="ink";raised=true
  elseif down and face=="panel3" then face="cyan" end
 end
 rect(x,y,w,h,face,5,raised and "edge" or down and "yellow" or (nav and face or disabled and "panel2" or "stroke"))
 if raised then
  color("white",.24);G.rectangle("fill",px(x+4),py(y+2),scale(w-8),scale(1))
  color("edge",.36);G.rectangle("fill",px(x+3),py(y+h-4),scale(w-6),scale(3))
 end
 if down then rect(x+3,y+h-3,math.max(1,w-6),nav and 3 or 2,"yellow",0) end
 local fullX,fullW=x,w
 local partner=U.kButtonPet
 if partner and w>52 then
  local sz=math.min(h-4,w*.28,36)
  if U.pet(partner,x+3,y+(h-sz*.92)*.5,sz)then x=x+sz+2;w=w-sz-2 end
 end
 label=tostring(label or"")
 local icon=ICON[label] and label
 if icon and vectorIcon(icon,x+w/2,faceY+h/2,math.min(20,h*.49),ink) then
  if U.buttonLabelAudit then U.buttonLabelAudit[#U.buttonLabelAudit+1]={id=id,label=label,shown=label,kind="icon",w=w,h=h}end
 else
  local leading,body,trailing=nil,label,nil
  for _,symbol in ipairs({"▶","■","●","◯","◉","‹"})do
   if body:sub(1,#symbol+1)==symbol.." "then leading=symbol;body=body:sub(#symbol+2);break end
  end
  for _,symbol in ipairs({"›","▾"})do
   if body:sub(-#symbol-1)==" "..symbol then trailing=symbol;body=body:sub(1,-#symbol-2);break end
  end
  local iconWidth=(leading and math.min(18,h*.42)or 0)+(trailing and math.min(15,h*.38)or 0)
  local innerW=math.max(2,(w-8-iconWidth)*s)
  local lines,font,lineH=fitButtonLines(body,innerW,h-(down and 2 or 0))
  local fallback=false
  if not lines then
   -- Source/asset names are unbounded and cannot fit inside tiny chooser
   -- rows. Keep the selection action explicit rather than showing "...".
   local ident=tostring(id or "")
   local sample=ident:match("^sample_select:(%d+)$")
   local scene=ident:match("^arrscene:(%d+)$")
   local lane=ident:match("^lane:(%d+)$")
   local replacement=sample and("SAMPLE "..sample)or scene and("SCENE "..scene)or lane and("LANE "..lane)or nil
   if replacement then lines,font,lineH=fitButtonLines(replacement,innerW,h);fallback=true end
  end
  local marquee=false
  if not lines then
   -- An unusually long user-defined label can exceed any finite button.
   -- Unlike "LABEL ERROR" or a permanent ellipsis, a clipped horizontal
   -- marquee shows the entire original name in turn. Normal action labels
   -- must still be enlarged/fixed at the source and pass the QA fallback gate.
   lines={body};font=getButtonFont(10);lineH=font and(font.getHeight and font:getHeight()or 10)or 10
   fallback=true;marquee=true
  end
  if font then
   G.setFont(font);color(ink)
   local realWidth=w*s;local offset=(leading and math.min(18,h*.42)or 0)*s
   local left=px(x)+(realWidth-innerW)/2+offset/2
   local top=py(faceY)+(h*s-#lines*lineH)/2
   if marquee and G.setScissor and G.getScissor then
    local oldX,oldY,oldW,oldH=G.getScissor()
    local start=math.floor(left+.5);local length=math.max(1,math.floor(innerW+.5))
    G.setScissor(start,py(faceY+2),length,math.max(1,math.floor((h-4)*s+.5)))
    local overflow=math.max(0,font:getWidth(body)-innerW)
    local elapsed=(love and love.timer and love.timer.getTime and love.timer.getTime())or 0
    local cycle=math.max(3,(overflow/28)+2)
    local progress=math.max(0,math.min(1,((elapsed%cycle)-.7)/math.max(.2,cycle-1.4)))
    G.print(body,math.floor(left-progress*overflow+.5),math.floor(top+.5))
    if oldX then G.setScissor(oldX,oldY,oldW,oldH)else G.setScissor()end
   else
    for i,line in ipairs(lines)do
     local measured=font:getWidth(line)
     G.print(line,math.floor(left+(innerW-measured)/2+.5),math.floor(top+(i-1)*lineH+.5))
    end
   end
   if leading then vectorIcon(leading,x+5+math.min(18,h*.42)/2,faceY+h/2,math.min(15,h*.40),ink)end
   if trailing then vectorIcon(trailing,x+w-math.max(8,(w-innerW/s)/2)+3,faceY+h/2,math.min(12,h*.35),ink)end
  end
  if U.buttonLabelAudit then
   U.buttonLabelAudit[#U.buttonLabelAudit+1]={id=id,label=label,shown=table.concat(lines," / "),kind=fallback and"fallback"or"fit",w=w,h=h,leading=leading,trailing=trailing}
  end
 end
 if down then
  color("white",.22);G.rectangle("fill",px(x+4),py(faceY+2),scale(math.max(2,w-8)),scale(1))
 end
 if id and not disabled then hits[#hits+1]={id=id,x=fullX,y=y,w=fullW,h=h,strictTouch=strictRouteHit(id)}end
end
local function homeButton(id,label,x,y,w,h,accent,disabled,pressed)
 button(id,label,x,y,w,h,accent,disabled,pressed)
 local a=hits[#hits]
 if a and a.id==id then a.touchPadPx=5 end
end
local function transportActive(sc,kind)
 local state=sc and sc.transport and tostring(sc.transport.state or"stopped")or"stopped"
 local recording=sc and(sc.recording or sc.synthRecording or sc.performRecording or sc.automationRecording)or false
 if kind=="play"then return (sc and sc.approvedTab=="PERFORM" and sc.performActive)or state=="playing"or state=="preparing" end
 if kind=="stop"then return state=="stopped"and not recording and not(sc and sc.performActive) end
 if kind=="record"then return recording end
 if kind=="loop"then return sc and((sc.transport and sc.transport.loopEnabled)or(sc.project and sc.project.loop and sc.project.loop.enabled))or false end
 return false
end
local function transportButton(sc,id,label,x,y,w,h,disabled)
 local active=transportActive(sc,id)
 local accent=id=="record"and(active and"red"or"panel2")or id=="play"and(active and"green"or"panel2")or id=="stop"and(active and"cyan"or"panel2")or id=="loop"and(active and"purple"or"panel2")or"panel2"
 button(id,label,x,y,w,h,accent,disabled,active)
end
local function flowNextLabel(sc)
 local tab=sc and sc.approvedTab or"HOME"
 local map={HOME="DRUMS",BEAT="KEYS / BASS",PADS="KEYS / BASS",SAMPLER="DRUMS",SYNTH="IDEAS",MELODY="IDEAS",ARRANGE="MIXER",MIXER="FX / AUTO",FX="MASTER",MASTER="EXPORT",PERFORM="ARRANGE",LIGHTSHOW="PERFORM",PROJECT="DONE"}
 return map[tab]or"DRUMS"
end

-- Fixed top-bar controls use separate visible faces on every workstation
-- and phone page. Back never exits; Exit is the ONLY return-to-game hit.
-- Pass916 single workstation frame: persistent project, transport, navigation,
-- and selection-aware shortcuts. No page may replace the song while navigating.
-- Pass1014: Song-first primary navigation, including a DIRECT Light FX route.
-- All 20 detailed workspaces remain available through WORKSPACES/COMMANDS.
-- The transport stays in one header; these are navigation, not another tool row.
U._proNav={
 {"advnav:7","Arrange","ARRANGE",152},
 {"grid","Drums","BEAT",105},
 {"advnav:5","Piano Roll","MELODY",105},
 {"mixernav","Mixer","MIXER",105},
 {"advnav:9","FX / Auto","FX",119},
 {"advnav:10","Master","MASTER",105},
 {"advnav:11","Light FX","LIGHTSHOW",124},
 {"workspacemenu","Workspaces",nil,139}
}
U._proQuick={
 BEAT={{"patterntools","PATTERN TOOLS"},{"generator","GENERATE"},{"steplocks","STEP LOCKS"}},
 PADS={{"padtools","PAD TOOLS"},{"recordsetup","RECORD SETUP"}},
 SAMPLER={{"sample_preview","AUDITION"},{"sample_assign","ASSIGN SOUND"},{"browserfilters","FILTER SOUNDS"}},
 SYNTH={{"synthdesign","SOUND DESIGN"},{"synthpatches","PATCH LIBRARY"}},
 MELODY={{"proquick:quantize","QUANTIZE"},{"proquick:humanize","HUMANIZE"},{"proquick:harmony","HARMONY"},{"proquick:chords","CHORDS"}},
 MIXER={{"mixsnapshots","A / B SNAPSHOTS"},{"mixquick","QUICK MIX"},{"advnav:9","EFFECTS"}},
 FX={{"fxquick:eq","ADD EQ"},{"fxquick:compressor","COMPRESSOR"},{"fxmacros","MACROS"}},
 MASTER={{"masterquickanalyze","ANALYZE"},{"masterquicksettings","MASTER SETTINGS"}},
 LIGHTSHOW={{"lightquickcue","ADD CUE"},{"workspacetools","CUE EDITOR"}},
 PERFORM={{"cliplauncher","CLIP LAUNCHER"},{"recordsetup","RECORD SETUP"}},
 PROJECT={{"project_save","SAVE"},{"project_export","EXPORT"},{"exportreceipt","EXPORT DETAILS"}},
 ["MY BEATS"]={{"projectnav","SAVE / EXPORT"},{"project_recent","RECENT"}},
 SETTINGS={{"settingstab:1","AUDIO"},{"settingstab:2","MIDI"},{"settingstab:3","APPEARANCE"}}
}
local function studioChrome(sc,phone)
 if sc.exitConfirm or sc.projectSwitchConfirm or sc.approvedExportDetails then return end
 if phone then
  U.case(360,47);U.lens(5,22,85)
  if not(U.hasBlockingInput and U.hasBlockingInput(sc))then hits[#hits+1]={id="home",x=3,y=1,w=89,h=44,strictTouch=true}end
  button("studio_back","‹",97,1,46,44,"panel2")
  if sc.project and not(U.hasBlockingInput and U.hasBlockingInput(sc))then button("workspacetools","COMMANDS",148,2,107,42,"panel3")
  elseif sc.project then text("Editing paused",152,16,12,"muted",100) else button("project_import","Import",148,2,107,42,"panel3",U.hasBlockingInput and U.hasBlockingInput(sc)) end
  button("studio_exit","EXIT",261,1,94,44,"panel2")
 else
  local focused=U.desktopEditView(sc)
  button("studio_back","‹ BACK",961,focused and 3 or 12,96,focused and 32 or 40,"panel2")
  button("studio_exit","EXIT STUDIO",1067,focused and 3 or 12,114,focused and 32 or 40,"panel2")
 end
end
function U._proQuickBar(sc)
 if not(sc and sc.project)then return end
 local tab=sc.approvedTab or"HOME"
 if tab=="HOME"or tab=="ARRANGE"or tab=="MY BEATS"or tab=="SETTINGS"or tab=="SAMPLER"or tab=="SYNTH"or tab=="MIXER"then return end
 local options=U._proQuick[tab]
 if not options then return end
 text(s<.64 and "EDIT" or "TOOLS",27,184,10,"muted",59)
 local x=91;local maxx=1135
 for _,it in ipairs(options)do
  local ww=math.min(190,math.max(100,107+#it[2]*2))
  if x+ww<=maxx then
   local tint=it[1]=="masterquickanalyze"and"green"or"panel2"
   button(it[1],it[2],x,178,ww,27,tint)
   x=x+ww+7
  end
 end
 button("workspacetools","ALL COMMANDS",1038,178,142,27,"panel3")
end
-- PASS1048: Source-aware breadcrumb follows the *existing* track, bus or cue.
-- It is never allowed to manufacture a scene or change the selected object.
function U.shellSourceBreadcrumb(sc,p)
 if not(sc and p)then return 'NO PROJECT' end
 local tab=tostring(sc.approvedTab or'HOME');local tracks=p.tracks or{}
 local tr
 if tab=='MELODY' then
  for _,v in ipairs(tracks)do if v.id==sc.melodyTrackId then tr=v;break end end
 elseif tab=='MIXER' then tr=tracks[math.floor(tonumber(sc.mixerTrack)or 1)]
 elseif tab=='FX' and sc.fxTargetType=='bus' then
  return 'SOURCE / BUS '..tostring(sc.fxBusName or'MASTER')
 elseif tab=='FX' then tr=tracks[math.floor(tonumber(sc.fxTrackIndex)or 1)]
 elseif tab=='ARRANGE' then
  local rows=p.arrangement or{};local q=rows[math.floor(tonumber(sc.arrangeIndex)or 1)]
  if q then
   local index=math.floor(tonumber(sc.arrangeIndex) or 1)
   return "Section "..index.."   /   Bar "..tostring((tonumber(q.startBar) or 0)+1)
  end
 elseif tab=='LIGHTSHOW' then
  local cues=(p.lightshow or{}).cues or{};local cue=cues[math.floor(tonumber(sc.lightCueIndex)or 1)]
  return cue and ('LIGHT CUE / '..tostring(cue.type or cue.id or'EDIT')) or 'LIGHT CUES / NONE'
 end
 if tr then return 'TRACK / '..tostring(tr.name or tr.id or'UNNAMED') end
 return 'PROJECT / '..tostring(p.title or'UNTITLED')
end
function U.performClockLabel(sc)
 local state=sc.performActive and "LIVE" or tostring(sc.transport and sc.transport.state or "stopped"):upper()
 local meter=sc.approvedPerformMeter or sc.project.meter or "4/4"
 local bpm=sc.approvedPerformBpm or sc.project.bpm or 128
 local bar=sc.approvedPerformBar or sc.approvedTransportBar or 0
 return state.."  |  "..U.Workbench1073.barBeat(bar,meter).."  |  "..bpm.." BPM  |  "..meter
end
function U.clockText(sc)
 local live=sc.approvedTab=="PERFORM"
 local meter=live and sc.approvedPerformMeter or sc.approvedTransportMeter or (sc.project and sc.project.meter)
 return U.Workbench1073.barBeat(live and sc.approvedPerformBar or sc.approvedTransportBar,meter)
end
function U.studioStatus(status)
 local s=tostring(status or "")
 if s:sub(1,12)=="WORKSPACE / " then return "" end
 if s=="READY" or s=="SAVED" or s=="PROJECT CREATED" then return "" end
 if s=="TAKES / ALTERNATIVES / PADS" then return "Pad takes" end
 if s=="AUDIO CLIPS / ADD SOURCE" then return "Add audio" end
 return s
end
local function shell(title,project,full,sc)
 rect(0,0,W,H,"bg")
 U.case(W,66);U.lens(15,31,145)
 hits[#hits+1]={id="home",x=15,y=5,w=145,h=54,strictTouch=true}
 if project then
  local live=sc.approvedTab=="PERFORM"
  local meter=live and sc.approvedPerformMeter or sc.approvedTransportMeter or project.meter or "4/4"
  local bpm=live and sc.approvedPerformBpm or sc.approvedTransportBpm or project.bpm
  local position=U.Workbench1073.barBeat(live and sc.approvedPerformBar or sc.approvedTransportBar,meter)
  U.card(project,174,7,196,50)
  transportButton(sc,"stop","■",379,13,38,39,false)
  transportButton(sc,"play","▶",422,11,45,43,false)
  transportButton(sc,"record","●",472,13,38,39,false)
  transportButton(sc,"loop","↻",515,13,38,39,false)
  U.screen(562,7,157,50)
   U.dial(position,572,14,17,"lcdInk",139)
   text(tostring(bpm or "-").." BPM",572,36,12,"lcdInk",85)
   text(meter,671,36,12,"lcdInk",42)
  rect(725,7,228,50,"top",5,"edge")
  local target=U.shellSourceBreadcrumb(sc,project)
  if target:sub(1,10)=="PROJECT / " then target="PROJECT / "..#(project.tracks or {}).." tracks" end
  if sc.approvedTab=="HOME" then
   text("SESSION",734,10,11,"muted",211)
   text(target,734,30,11,"aqua",211)
  else text(target,734,12,12,"aqua",214) end
 else
  rect(174,8,295,48,"top",5,"edge")
  U.tile("town",351,10,115,44)
  text("Poke DAW",187,21,18,"text",155)
  branding(794,13,145,38)
 end
 -- Pass1034-1035: FX, Mixer and Light FX share compact desktop chrome. The 3rd
 -- global toolbar / duplicate shortcut row previously consumed 52px of the
 -- actual editing surface at native 1200x675. This only changes rendering;
 -- the same controls and source-linked route IDs are retained.
 local active=sc and sc.approvedTab or "HOME"
 local dense=not full and(active=="MIXER"or active=="FX"or active=="LIGHTSHOW")
 if active~="HOME" then rect(0,66,W,dense and 43 or 55,"top");rect(0,dense and 109 or 120,W,1,"stroke")end
 if active~="HOME"and active~="MY BEATS"and active~="SETTINGS"then
  U.kNav=true
  local cursor=22
  for i,entry in ipairs(U._proNav)do
   local width=entry[4] or 115;local chosen=active==entry[3]
   button(entry[1],entry[2],cursor,dense and 73 or 74,width,dense and 30 or 39,
     chosen and"panel3"or"panel2",not project and i~=#U._proNav,chosen)

   cursor=cursor+width+6
  end
  U.kNav=nil
  button("workspacetools","Find command",1041,dense and 73 or 82,137,dense and 30 or 29,"panel3",not project)
 else
  -- Pass930: Home owns the large page heading at y=79. Painting the shell's
  -- PROJECT HUB label under it caused two titles to collide in original native
  -- desktop frames. Leave that home canvas to its selected workspace.
  if active~="HOME" then
   text("Project",240,77,14,"muted",360)
   button("workspacetools","FIND COMMAND",742,80,165,37,"panel3",not project)
  end
 end
 if not full then
  text(title or"WORKSPACE",27,dense and 113 or 133,dense and 18 or 21,"text",411)
  if project then
   if dense then
    -- A source readout is never an edit and never creates a phantom track.
    -- The source type is visible even when the inspected track has no FX.
    local tracks=project.tracks or{}
    local tr=nil;local source='MASTER BUS'
    if active=="MIXER" then
     local idx=math.max(1,math.min(#tracks+1,math.floor(tonumber(sc.mixerTrack)or 1)))
     tr=tracks[idx]
    elseif active=="LIGHTSHOW" then
     local cues=(project.lightshow or{}).cues or{}
     local idx=math.max(1,math.min(#cues,math.floor(tonumber(sc.lightCueIndex)or 1)))
     local cue=cues[idx]
     source=cue and('CUE / '..tostring(cue.type or'UNNAMED'))or'NO SELECTED CUE'
    elseif sc.fxTargetType~='bus' then
     local idx=math.max(1,math.min(#tracks,math.floor(tonumber(sc.fxTrackIndex)or 1)))
     tr=tracks[idx];if not tr then source='NO SOURCE TRACK' end
    else
     local names={'MASTER'}
     for name in pairs(project.buses or{})do if name~='MASTER'then names[#names+1]=name end end
     table.sort(names,function(a,b)if a=='MASTER'then return true elseif b=='MASTER'then return false else return a<b end end)
     local idx=math.max(1,math.min(#names,math.floor(tonumber(sc.fxBusIndex)or 1)))
     source='BUS / '..tostring(names[idx]or'MASTER')
    end
    if tr then source=tostring(tr.name or tr.id or'TRACK')end
    text('EDITING / '..source,28,139,10,'cyan',310)
   if active=='LIGHTSHOW'or active=='FX'then
    text(active=='FX'and'SELECT  /  Rack Map'or'SELECT  /  Finder',340,124,11,'muted',133)
   end
   else
    if active=="PERFORM"then
    text(U.performClockLabel(sc),28,157,12,"aqua",435)
   else
    text(tostring(project.key or"C").." "..tostring(project.scale or"Chromatic").."  |  "..tostring(sc.approvedTransportMeter or project.meter or"4/4"),28,159,11,"muted",340)
   end
   end
   local yBar=dense and 112 or 130
   local hBar=dense and 35 or 40
   button("gridundo","Undo",477,yBar,94,hBar,"panel2",#(project.undo or {})==0)
   button("gridredo","Redo",578,yBar,94,hBar,"panel2",#(project.redo or {})==0)
   button("recordsetup","RECORD SETUP",680,yBar,133,hBar,"panel2")
   local rec=transportActive(sc,'record')
   local playing=transportActive(sc,'play')
   rect(820,yBar,115,hBar,"shadow",4)
   text(rec and 'Recording' or playing and 'Playing' or active=="PERFORM" and sc.performActive and 'Performing' or tostring(sc.transport and sc.transport.state or 'stopped'):upper(),830,yBar+(hBar-14)/2,13,rec and 'rose' or playing and 'mint' or 'muted',96)
   button("project_save","SAVE",944,yBar,91,hBar,"panel2")
   if active=="ARRANGE"then button("arrpaneltoggle","PANEL VIEW",1043,yBar,136,hBar,"panel2")
   elseif sc.arrangeReturn and (not sc.arrangeReturn.project or sc.arrangeReturn.project==project)then
    button('returnarrange','BACK TO SONG',1043,yBar,136,hBar,'cyan')
   else button("flowcontinue","NEXT: "..flowNextLabel(sc),1043,yBar,136,hBar,"panel2")end
   if not dense then U._proQuickBar(sc)end
  else text("NO PROJECT",380,dense and 126 or 147,12,"muted",530)end
  -- Musically meaningful canvas is always the darkest, largest surface.
  rect(20,dense and 154 or 207,W-40,H-(dense and 173 or 226),"panel",7,"stroke")
 end
end
local NAV={
 {"home","Home"},
 {"grid","Drum Sequencer"},
 {"pads","Live Pads"},
 {"synth","Synth / Keys"},
 {"advnav:5","Piano Roll"},
 {"advnav:7","Arrange"},
 {"mixernav","Mixer"},
 {"advnav:9","FX / Automation"},
 {"sampler","Sampler / Browser"},
 {"advnav:11","Lightshow"},
 {"mybeats","My Beats"},
 {"projectnav","Project / Export"},
 {"settings","Settings"},
}
-- Pass193: one authoritative workstation directory feeds desktop, portrait,
-- and compact-landscape navigation. Keep every top-level production surface
-- reachable from every layout; never let one layout silently lose a route.
local WORKSPACE_GROUPS={
 {name="CREATE",items={{"mode","Instruments"},{"grid","Drum Sequencer"},{"pads","Live Pads"},{"synth","Synth / Keys"},{"sampler","Sampler"}}},
 {name="EDIT / ARRANGE",items={{"advnav:5","Piano Roll"},{"ideas","Ideas / Scenes"},{"advnav:7","Arrange"},{"flowaudio","Audio Clips"},{"flowtakes","Takes"}}},
 {name="MIX / SHOW",items={{"recordsetup","Record Setup"},{"mixernav","Mixer"},{"advnav:9","FX and automation"},{"advnav:10","Master"},{"advnav:11","Light FX"}}},
 {name="PROJECT",items={{"advnav:12","Perform"},{"ai","Compose"},{"mybeats","My Beats"},{"projectnav","Save / Export"},{"settings","Settings"}}},
}
local WORKSPACE_CHOICES={}
for _,group in ipairs(WORKSPACE_GROUPS)do for _,item in ipairs(group.items)do WORKSPACE_CHOICES[#WORKSPACE_CHOICES+1]=item end end
function U.workspacePageCount(pageSize)
 pageSize=math.max(1,math.floor(tonumber(pageSize)or 8))
 return math.max(1,math.ceil(#WORKSPACE_CHOICES/pageSize))
end
local function sidebar(active)
 color("shadow",.9);G.rectangle("fill",px(27),py(95),scale(181),scale(550),scale(9),scale(9));rect(24,91,181,550,"panel",9,"stroke");color("purple",.10);G.rectangle("fill",px(25),py(92),scale(179),scale(3),scale(8),scale(8));if not branding(43,108,115,32)then text("POKE RAVE",43,108,20,"text")end
 text("QUICK NAV",42,145,11,"muted",145)
 for i,row in ipairs(NAV)do
  local y=163+(i-1)*36
  button(row[1],row[2],40,y,150,35,row[1]==active and"purple"or"panel2")
 end
end
-- Pass216 Home uses a deliberately smaller rail.  The full workstation list
-- remains one click away in ALL WORKSPACES, but the landing page should teach
-- the production flow instead of presenting thirteen equal-priority modules.
local function homeSidebar()
 color("shadow",.9);G.rectangle("fill",px(27),py(95),scale(181),scale(550),scale(9),scale(9));rect(24,91,181,550,"panel",9,"stroke");color("purple",.10);G.rectangle("fill",px(25),py(92),scale(179),scale(3),scale(8),scale(8));if not branding(43,108,115,32)then text("POKE RAVE",43,108,20,"text")end
 hits[#hits+1]={id="home",x=34,y=102,w=137,h=42,strictTouch=true}
 text("START HERE",42,151,11,"muted",145)
 local rows={{"home","Home"},{"arrangehome","Arrange"},{"mixernav","Mix"},{"mybeats","Library"},{"sampler","Sounds"},{"workspacemenu","All Workspaces"}}
 for i,row in ipairs(rows)do button(row[1],row[2],40,174+(i-1)*48,150,42,row[1]=="home"and"purple"or"panel2")end
 text("SIMPLE HOME",42,488,10,"green",145);text("Specialist tools stay",42,508,10,"muted",145);text("inside Workspaces.",42,524,10,"muted",145)
end
-- Desktop entry reference section 1: entire preview card is the mode selection,
-- not an unrelated OPEN button. Preview graphics are individually drawn UI elements.
local function modeThumbnail(kind,x,y,w,h)
 rect(x,y,w,h,"shadow",5,"stroke")
 if kind=="grid" then
  rect(x+7,y+7,w-14,14,"panel2",2)
  for row=0,3 do
   for col=0,9 do
    local lit=(row==0 and (col==1 or col==5 or col==8)) or
              (row==1 and (col==2 or col==6)) or
              (row==2 and (col==0 or col==4 or col==9)) or
              (row==3 and (col==3 or col==7))
    rect(x+8+col*17,y+27+row*17,13,12,lit and"purple"or"panel2",1)
   end
  end
 elseif kind=="synth" then
  rect(x+9,y+10,w-18,43,"panel2",3)
  for k=1,4 do
   color("stroke");G.circle("fill",px(x+30+k*33),py(y+31),scale(10))
   color("panel");G.circle("fill",px(x+30+k*33),py(y+31),scale(8))
  end
  for k=0,9 do
   rect(x+9+k*17,y+61,16,40,"text",1)
  end
  for _,k in ipairs({1,2,4,5,6,8})do
   rect(x+9+k*17-6,y+61,11,24,"shadow",1)
  end
 elseif kind=="pads" then
  for n=0,11 do
   local palette={"pink","purple","cyan","orange"}
   rect(x+16+(n%4)*42,y+10+math.floor(n/4)*31,34,25,palette[(n%4)+1],3)
  end
 else
  local cx,cy=x+w/2,y+h/2
  local pitch=math.min(12,(w-16)/11);local amp=math.min(40,(h-10)/2)
  for k=-5,5 do
   local v=({.17,.43,.22,.68,.39,1,.39,.68,.22,.43,.17})[k+6]
   rect(cx+k*pitch-pitch*.25,cy-amp*v,pitch*.5,2*amp*v,"purple",2)
  end
 end
end
local WORKSPACE_META={
 ["mode"]={"beat","Choose an editor","purple"},
 ["grid"]={"drums","Program steps","purple"},
 ["pads"]={"pads","Play samples","orange"},
 ["synth"]={"synth","Build patches","cyan"},
 ["sampler"]={"sampler","Find and trim","cyan"},
 ["advnav:5"]={"piano","Notes and velocity","pink"},
 ["ideas"]={"scenes","Try variations","purple"},
 ["advnav:7"]={"arrange","Sequence clips","cyan"},
 ["flowaudio"]={"audio","Trim and warp","pink"},
 ["flowtakes"]={"takes","Compare takes","blue"},
 ["recordsetup"]={"record","Arm and monitor","red"},
 ["mixernav"]={"mixer","Route and balance","cyan"},
 ["advnav:9"]={"fx","Automate effects","purple"},
 ["advnav:10"]={"master","Check loudness","green"},
 ["advnav:11"]={"lightshow","Design cues","pink"},
 ["advnav:12"]={"perform","Launch scenes","orange"},
 ["ai"]={"assist","Chords and motifs","purple"},
 ["mybeats"]={"library","Manage songs","blue"},
 ["projectnav"]={"export","WAV, stems, MIDI","green"},
 ["settings"]={"settings","Studio preferences","cyan"},
}
local function premiumPanel(x,y,w,h,accent)
 color("shadow",.92);G.rectangle("fill",px(x+3),py(y+4),scale(w),scale(h),scale(9),scale(9))
 rect(x,y,w,h,"panel",9,"stroke")
 if accent then
  color(accent,.14);G.rectangle("fill",px(x+1),py(y+1),scale(w-2),scale(3),scale(8),scale(8))
  color(accent,.08);G.rectangle("fill",px(x+1),py(y+4),scale(3),scale(h-7))
 end
 color("white",.08);G.rectangle("fill",px(x+11),py(y+2),scale(math.max(2,w-22)),scale(1))
end
local function previewWave(x,y,w,h,a,b)
 local mid=y+h/2;local steps=18;local dx=w/(steps-1)
 -- Pass267: nonessential waveform strokes must not prevent browsing and
 -- exporting in a reduced/partially mocked graphics runtime. Draw a tiny
 -- deterministic bar waveform if line drawing is unavailable.
 if not G.line then
  for i=0,steps-1 do
   local amp=((i*7)%11)/10
   local bh=math.max(1,h*.11+amp*h*.45)
   color(a or"purple",.9)
   G.rectangle("fill",px(x+i*dx),py(mid-bh*.5),math.max(1,scale(w/steps*.43)),scale(bh))
  end
  return
 end
 color(a or"purple",.9);if G.setLineWidth then G.setLineWidth(math.max(1,1.4*s))end
 local pts={};for i=0,steps-1 do local amp=((i*7)%11)/10;local yy=mid+((i%2==0)and-1 or 1)*amp*h*.37;pts[#pts+1]=px(x+i*dx);pts[#pts+1]=py(yy)end;G.line(pts)
 if b then color(b,.55);local pts2={};for i=0,steps-1 do local amp=((i*5+3)%9)/8;local yy=mid+((i%2==0)and 1 or-1)*amp*h*.24;pts2[#pts2+1]=px(x+i*dx);pts2[#pts2+1]=py(yy)end;G.line(pts2)end
end
local function workspacePreview(kind,x,y,w,h)
 rect(x,y,w,h,"shadow",5,"stroke")
 local size=math.min(w-4,h-4)
 if size>=16 and U.tile(w>230 and 'stage' or 'town',x+2,y+2,w-4,h-4,.87) then
  U.pet(U.partner(kind),x+(w-size)/2,y+h-size*.92-2,size,true)
  return
 end
 -- Preview thumbnails must NEVER leak graphics into neighbouring rows.
 local oldClip=nil
 if G.setScissor and G.getScissor then
  oldClip={G.getScissor()}
  G.setScissor(px(x+1),py(y+1),math.max(1,math.floor(scale(w-2))),math.max(1,math.floor(scale(h-2))))
 end
 color("white",.035);G.rectangle("fill",px(x+1),py(y+1),scale(w-2),scale(math.max(2,h*.24)),scale(4),scale(4))
 if kind=="beat"then
  for r=0,2 do for c=0,7 do rect(x+7+c*(w-14)/8,y+8+r*13,(w-18)/9,9,((r+c*2)%5==0)and"purple"or"panel2",1)end end;previewWave(x+8,y+h-17,w-16,10,"pink","cyan")
 elseif kind=="drums"then
  for r=0,3 do for c=0,9 do local on=(c+r*2)%4==0 or(r==1 and c==7);rect(x+6+c*(w-12)/10,y+6+r*(h-12)/4,(w-17)/11,(h-17)/5,on and(r%2==0 and"purple"or"pink")or"panel2",1)end end
 elseif kind=="pads"or kind=="perform"then
  local pal={"pink","purple","cyan","orange"};for n=0,11 do local cols=kind=="perform"and 6 or 4;local rows=kind=="perform"and 2 or 3;rect(x+7+(n%cols)*(w-14)/cols,y+6+math.floor(n/cols)*(h-12)/rows,(w-20)/cols,(h-18)/rows,pal[(n%4)+1],2)end
 elseif kind=="synth"then
  previewWave(x+7,y+7,w-14,h*.27,"cyan","purple");for k=0,7 do rect(x+7+k*(w-14)/8,y+h*.58,(w-17)/8,h*.30,"text",1)end;for _,k in ipairs({1,2,4,5,7})do rect(x+7+k*(w-14)/8-3,y+h*.58,7,h*.18,"shadow",1)end
 elseif kind=="sampler"then
  previewWave(x+w*.31,y+8,w*.64,h*.58,"cyan","purple");for i=0,3 do rect(x+7,y+8+i*12,w*.22,8,i==1 and"purple"or"panel2",1)end
 elseif kind=="piano"then
  rect(x+6,y+5,w*.18,h-10,"panel2",2);for i=0,4 do rect(x+7,y+7+i*(h-14)/5,w*.15,(h-19)/6,"text",1)end;for n=0,6 do rect(x+w*.27+(n%3)*w*.18,y+8+math.floor(n/3)*13,w*.15,7,n%2==0 and"purple"or"pink",1)end
 elseif kind=="scenes"then
  local pal={"purple","pink","cyan","orange"};for n=0,5 do rect(x+7+(n%3)*(w-18)/3,y+7+math.floor(n/3)*(h-18)/2,(w-24)/3,(h-24)/2,pal[(n%4)+1],2)end
 elseif kind=="arrange"then
  for r=0,3 do for c=0,4 do local widths={.18,.28,.12,.24,.15};local xx=x+7+c*(w-14)/5;rect(xx,y+7+r*(h-14)/4,(w-20)*widths[(c%5)+1],(h-20)/5,({"purple","cyan","pink","green"})[(r%4)+1],1)end end
 elseif kind=="audio"then previewWave(x+7,y+7,w-14,h-14,"pink","cyan");rect(x+w*.49,y+5,2,h-10,"white",0)
 elseif kind=="takes"then for r=0,2 do previewWave(x+25,y+6+r*(h-10)/3,w-31,(h-14)/4,({"cyan","purple","pink"})[r+1]);text("T"..(r+1),x+6,y+4+r*(h-10)/3,9,"muted",15)end
 elseif kind=="record"then
  rect(x+7,y+7,w*.26,h-14,"panel2",4);color("red",.9);G.circle("fill",px(x+w*.20),py(y+h*.49),scale(math.min(9,h*.18)));for i=0,9 do rect(x+w*.38+i*(w*.055),y+h*.56-(i%5)*3,w*.035,6+(i%5)*6,i>7 and"orange"or"green",1)end
 elseif kind=="mixer"then
  for i=0,7 do local xx=x+8+i*(w-16)/8;rect(xx,y+6,3,h-12,"stroke",1);local lev=(i*3)%7;rect(xx-2,y+h-13-lev*4,7,9,i%3==0 and"pink"or(i%3==1 and"cyan"or"purple"),2)end
 elseif kind=="fx"then
  for i=0,3 do color(({"purple","cyan","pink","orange"})[i+1],.75);G.circle("line",px(x+18+i*(w-36)/3),py(y+15),scale(7))end;color("purple");if G.setLineWidth then G.setLineWidth(math.max(1,1.5*s))end;G.line(px(x+7),py(y+h-9),px(x+w*.30),py(y+h*.55),px(x+w*.55),py(y+h*.66),px(x+w-7),py(y+h*.30))
 elseif kind=="master"then
  for i=0,5 do rect(x+7+i*8,y+h-8-(i%4+1)*8,5,(i%4+1)*8,i<2 and"green"or(i<4 and"orange"or"red"),1)end;previewWave(x+60,y+7,w-67,h-14,"purple","cyan")
 elseif kind=="lightshow"then
  color("purple",.8);G.line(px(x+7),py(y+h-6),px(x+w*.35),py(y+5));color("cyan",.8);G.line(px(x+w-7),py(y+h-6),px(x+w*.60),py(y+5));color("pink",.8);G.line(px(x+w*.5),py(y+h-6),px(x+w*.48),py(y+6));for i=0,8 do rect(x+4+i*(w-8)/9,y+h-9-(i%3)*3,(w-16)/12,4,"panel2",1)end
 elseif kind=="assist"then
  for i=0,5 do rect(x+8+(i%3)*w*.20,y+8+math.floor(i/3)*13,w*.16,7,i%2==0 and"purple"or"cyan",1)end;vectorIcon("✦",x+w*.82,y+h*.45,19,"purple")
 elseif kind=="library"then
  for i=0,2 do rect(x+7,y+6+i*(h-12)/3,w*.23,(h-18)/4,({"purple","cyan","pink"})[i+1],2);rect(x+w*.30,y+8+i*(h-12)/3,w*.61,4,"panel3",1);rect(x+w*.30,y+15+i*(h-12)/3,w*.41,3,"stroke",1)end
 elseif kind=="export"then
  previewWave(x+7,y+7,w*.47,h-14,"purple","cyan");for i=0,2 do rect(x+w*.58,y+7+i*12,w*.34,8,i==0 and"green"or"panel2",2)end
 elseif kind=="settings"then
  -- At 29px high use a real miniature: no 4-row text extending 45px past it.
  local rows=h<41 and 2 or 4
  local gap=(h-11)/rows
  for i=0,rows-1 do
   local yy=y+5+i*gap
   rect(x+7,yy,w*.24,math.max(2,gap*.40),"panel3",1)
   rect(x+w*.38,yy,w*.39,math.max(2,gap*.36),"stroke",1)
   rect(x+w*(.62+.04*(i%3)),yy-1,math.max(4,w*.09),math.max(3,gap*.58),i%2==0 and"purple"or"cyan",2)
  end
 end
 if oldClip then
  if oldClip[1]~=nil then G.setScissor(unpack(oldClip))else G.setScissor()end
 end
end
local function workspaceCard(id,title,x,y,w,h,actionId)
 local m=WORKSPACE_META[id]or{"beat","Open workspace","purple"};local accent=m[3]or"purple";local target=actionId or id
 premiumPanel(x,y,w,h,accent);workspacePreview(m[1],x+7,y+7,w-14,math.max(34,h-47))
 text(title,x+9,y+h-34,12,"text",w-34);text("›",x+w-20,y+h-35,15,accent)
 hits[#hits+1]={id=target,x=x,y=y,w=w,h=h,strictTouch=strictRouteHit(target),touchPadPx=4}
end
local HOME_ROUTE_ALIAS={["advnav:7"]="arrangehome",["advnav:10"]="masterhome",["advnav:12"]="performhome",["projectnav"]="exporthome",["ai"]="compositionassist"}
local function flowCard(id,title,kind,desc,x,y,w,h,accent,disabled)
 premiumPanel(x,y,w,h,accent);workspacePreview(kind,x+9,y+9,w-18,66)
 text(title,x+12,y+84,16,"text",w-38);text("›",x+w-25,y+82,18,accent)
 text(desc,x+12,y+108,11,"muted",w-24)
 if not disabled then hits[#hits+1]={id=id,x=x,y=y,w=w,h=h,strictTouch=strictRouteHit(id),touchPadPx=7}end
end
-- A session browser with real project metadata. Never resolve a row by a
-- potentially stale display index. Dispatch verifies the painted project ID.
U.homeLanes={
 {"grid","Drum sequencer","drums","purple","Program a beat"},
 {"advnav:5","Piano roll","piano","pink","Write notes and chords"},
 {"pads","Live pads","pads","orange","Play and record"},
 {"synth","Synth and keys","synth","cyan","Shape a sound"},
}
U.homeStages={
 {"arrangehome","Arrange","arrange","cyan","Clips and scenes"},
 {"mixernav","Mixer","mixer","blue","Channels and sends"},
 {"masterhome","Master","master","green","Levels and reference"},
 {"exporthome","Export","export","orange","WAV, MIDI and stems"},
}
function U.sessionTile(q,x,y,w,h,small)
 local ink=q[4]
 rect(x,y,w,h,"panel2",5,"stroke")
 rect(x+1,y+5,3,h-10,ink,1)
 if small then
  workspacePreview(q[3],x+11,y+10,45,h-20)
  text(q[2],x+66,y+(h-16)/2,14,"text",w-73)
 else
  local iconW=math.min(108,math.floor(w*.34))
  workspacePreview(q[3],x+13,y+12,iconW,h-24)
  text(q[2],x+iconW+27,y+h*.23,18,"text",w-iconW-40)
  text(q[5],x+iconW+27,y+h*.57,13,"muted",w-iconW-36)
 end
 hits[#hits+1]={id=q[1],x=x,y=y,w=w,h=h,strictTouch=true}
end
function U.projectName(p)
 return tostring(p and p.title or "Untitled")
end
function U.projectReadout(p)
 return tostring(p.bpm or 128).." BPM   /   "..tostring(p.meter or "4/4").."   /   "..tostring(p.key or "C").." "..tostring(p.scale or "")
end
function U.recentSessions(sc,x,y,w,limit)
 local n=0
 for _,row in ipairs(sc.recent or {}) do
  if row.id and (not sc.project or row.id~=sc.project.id) then
   local yy=y+n*61
   rect(x,yy,w,55,"panel2",4)
   rect(x+9,yy+11,3,33,"cyan",1)
   text(row.title or "Untitled",x+22,yy+6,15,"text",w-51)
   text(tostring(row.bpm or "-").." BPM    "..tostring(row.key or "").." "..tostring(row.scale or ""),x+22,yy+30,12,"muted",w-46)
   text("›",x+w-24,yy+19,17,"text")
   hits[#hits+1]={id="sessionopen:"..row.id,x=x,y=yy,w=w,h=55,strictTouch=true}
   n=n+1
   if n>=limit then break end
  end
 end
 if n==0 then
  rect(x,y,w,55,"top",4)
  text("No other saved projects",x+12,y+8,14,"muted",w-20)
  text("Saved sessions appear here.",x+12,y+30,12,"muted",w-20)
 end
end
function U.sessionHome(sc)
 local p=sc.project
 -- A stable project rail replaces identical navigation in multiple places.
 rect(19,83,310,568,"panel",6,"stroke")
 text("Projects",37,100,22,"text",158);branding(186,96,121,37)
 homeButton("project_new","+  New project",36,143,276,45,"purple")
 homeButton("mybeats","My Beats",36,198,134,40,"panel3")
 homeButton("project_import","Import",178,198,134,40,"panel3")
 text("RECENT",37,263,12,"muted")
 U.recentSessions(sc,36,288,276,4)
 homeButton("sampler","Sound browser",36,550,276,38,"panel2")
 homeButton("settings","Studio settings",36,598,276,38,"panel2")
 U.tile("stage",341,78,839,104,.78)
 rect(351,86,550,87,{.059,.077,.166,.89},5)
 text(p and "CURRENT PROJECT" or "START A SESSION",364,93,12,"yellow")
 text(p and U.projectName(p) or "Choose your instrument",364,113,26,"text",528)
 text(p and (U.projectReadout(p).."   /   "..#(p.tracks or {}).." tracks") or "Open an editor or start with a template.",364,149,14,"muted",526)
 if p then
  homeButton("project_save",p.dirty and "Save changes" or "Save",918,100,123,42,"purple")
  homeButton("workflowmode",p.mode=="advanced" and "Pro mode" or "Beginner",1051,100,125,42,"panel3")
 else
  homeButton("templates","Templates",925,103,117,42,"panel3")
  homeButton("smartcreate","Smart Create",1052,103,124,42,"purple")
 end
 text("INSTRUMENTS",354,195,12,"muted")
 for i,q in ipairs(U.homeLanes)do
  U.sessionTile(q,354+((i-1)%2)*417,220+math.floor((i-1)/2)*100,405,89)
 end
 text(p and "PRODUCTION" or "MORE WAYS TO START",354,432,12,"muted")
 if p then
  for i,q in ipairs(U.homeStages)do U.sessionTile(q,354+(i-1)*208,456,198,59,true) end
  homeButton("addtrack","+ Add track",354,536,156,43,"purple")
  homeButton("smartcreate","Smart Create",519,536,157,43,"panel3")
  homeButton("ideas","Ideas",685,536,157,43,"panel3")
  homeButton("performhome","Perform",851,536,157,43,"panel3")
  homeButton("advnav:11","Light FX",1017,536,159,43,"panel3")
 else
  U.sessionTile({"ai","Composition Assist","assist","blue","Develop chords and motifs"},354,456,405,89)
  U.sessionTile({"mode","Instrument setup","beat","green","Explore playing modes"},771,456,405,89)
 end
 homeButton("workspacemenu","All workspaces",354,598,260,42,"cyan")
 homeButton("mode","Instruments",625,598,190,42,"panel2")
 if p then
  homeButton("workspacetools","Find command",826,598,199,42,"panel2")
  homeButton("templates","Templates",1036,598,140,42,"panel2")
 else
  text("20 workspaces share one project.",844,611,14,"muted",327)
 end
end

local function home(sc)
 shell("",sc.project,true,sc)
 if sc.approvedMobileMode then homeSidebar() end
 if sc.approvedMobileMode then
  text("INSTRUMENTS / EDITORS",224,79,25,"text");text("CHOOSE WHAT YOU WANT TO PLAY OR EDIT",224,116,12,"muted",500)
  local q={{"grid","DRUM SEQUENCER","drums","Program beats and rhythms","purple"},{"pads","LIVE PADS","pads","Play and record samples live","orange"},{"synth","SYNTH / KEYS","synth","Play keys and design sounds","cyan"},{"advnav:5","PIANO ROLL","piano","Edit notes, chords and expression","pink"}}
  for i,v in ipairs(q)do local col=(i-1)%2;local row=math.floor((i-1)/2);flowCard(v[1],v[2],v[3],v[4],224+col*462,157+row*177,444,155,v[5],false)end
  button("home","‹ BACK TO HOME",224,532,214,42,"panel2");button("addtrack","+ ADD TRACK",448,532,190,42,"purple",not sc.project);button("workspacemenu","ALL WORKSPACES",648,532,220,42,"cyan")
  text("Every editor works on the same project. No exporting or transferring is required between them.",224,592,11,"green",820)
  return
 end
 U.sessionHome(sc)
end

-- Composition Assist uses Poke Rave's deterministic editable production tools.
-- It is deliberately not labeled as AI until a real authorized model is connected.
local AI_IDEAS={"Dark trap with 808s","Upbeat rave beat","Chill lo-fi vibes","Experimental glitch","Pokemon battle remix","Future bass anthem"}
local AI_TABS={"PROMPT STARTER","SESSION STARTER","MELODY TOOLS","AUDIO TO MIDI"}
local function aiAssist(sc)
 shell("Composition Assist",sc.project,false,sc)
 premiumPanel(35,191,1090,437,"purple")
 local active=math.max(1,math.min(4,tonumber(sc.approvedAITab)or 1))
 for i,v in ipairs(AI_TABS)do
  button(i==1 and "ai_tab:1" or nil,v,45+(i-1)*267,202,253,38,i==active and"purple"or"panel2",i~=1)
 end
 rect(48,248,778,365,"shadow",7,"stroke")
 text("✦",396,263,47,"purple")
 text("Describe the beat you want",229,327,26,"text")
 text("Builds normal editable drums, bass, chords and lead material.",179,368,14,"muted",610)
 text("Describe your beat",70,400,15,"muted")
 control("ai_prompt",sc.approvedAIPrompt~="" and sc.approvedAIPrompt or"e.g. a dark trap beat with heavy 808s and a melancholic melody",70,425,730,86)
 button("assist_generate","CREATE EDITABLE STARTER",71,551,728,46,"purple",not sc.approvedAIPrompt or sc.approvedAIPrompt=="")
 text("Try these ideas",850,264,16,"text")
 for i,v in ipairs(AI_IDEAS)do button("ai_idea:"..i,v,845,299+(i-1)*50,256,42,"panel2")end
 text("RULE-BASED COMPOSITION ASSIST • NO AI MODEL CONNECTED",73,607,12,"muted",730)
end
local function wizard(sc)
 shell("NEW BEAT",sc.project,true,sc);sidebar("home")
 local w=sc.wizard or{};local x,y=318,106
 premiumPanel(x,y,556,515,"purple");text("New Beat",x+25,y+20,24,"text");button("wizard_cancel","×",x+489,y+12,41,40)
 text("Name Your Beat",x+30,y+74,14,"muted")
 button("wizard_mode",w.mode=="advanced"and"PRO WORKFLOW"or"BEGINNER FLOW",x+343,y+64,175,30,w.mode=="advanced"and"cyan"or"green")
 control("wizard_name",w.title or"My First Beat",x+30,y+97,488,45)
 text("Tempo (BPM)",x+30,y+163,14,"muted");text("Time Signature",x+275,y+163,14,"muted")
 button("wizard_bpm_minus","−",x+30,y+190,50,44);control(nil,tostring(w.bpm or 128),x+89,y+190,75,44);button("wizard_bpm_plus","+",x+172,y+190,47,44)
 button("wizard_meter",w.meter or"4/4",x+274,y+190,242,44)
 text("Choose a Key (Optional)",x+30,y+250,14,"muted")
 button("wizard_key",w.key or"C",x+30,y+274,220,45);button("wizard_scale",w.scale or"Natural Minor",x+263,y+274,253,45)
 text("Start with a Template (Optional)",x+30,y+337,14,"muted")
 -- Six actual supported project templates occupy the compact image tiles
 -- shown in approved Project Setup; IDs are real MusicMaker.TEMPLATES keys.
 local templates={{"Empty Project","Empty","grid"},{"Trap","Trap","pads"},
  {"Techno","Techno","grid"},{"Chill","Lo-fi","ai"},
  {"Drum & Bass","DnB","pads"},{"House","House","synth"}}
 for i,t in ipairs(templates)do
  local tx=x+30+(i-1)*82
  rect(tx,y+366,77,76,w.template==t[1] and"panel2"or"panel",5,w.template==t[1]and"purple"or"stroke")
  -- Draw miniatures from controls, never paste a screenshot over hidden buttons.
  if t[3]=="ai"then modeThumbnail(t[3],tx+5,y+371,67,41)
  elseif t[3]=="synth"then
   rect(tx+7,y+376,61,15,"panel2",2)
   for k=0,5 do rect(tx+8+k*10,y+396,9,15,"text",1)end
  elseif t[3]=="pads"then
   for k=0,7 do rect(tx+9+(k%4)*15,y+377+math.floor(k/4)*18,12,14,({"pink","purple","orange","cyan"})[(k%4)+1],2)end
  else
   for k=0,11 do rect(tx+8+(k%6)*10,y+378+math.floor(k/6)*15,8,12,k%3==0 and"purple"or"panel2",1)end
  end
  text(t[2],tx+6,y+416,12,"text",68)
  hits[#hits+1]={id="wizard_template:"..t[1],x=tx,y=y+366,w=77,h=76}
 end
 button("wizard_create","Create Beat",x+30,y+447,486,47,"purple")
end
local lanesNames={"Kick","Snare","Hi-Hat","Open Hat","Clap","Perc","Bass","Lead"}
local laneColors={"pink","pink","cyan","purple","pink","purple","purple","cyan"}
-- Explicit focus temporarily covers the shared docks. Closing every dock
-- also gives a desktop editor the full canvas, leaving a live restore bar.
function U.desktopMixerView(sc)
 if not sc.project or sc.wizard or sc.approvedTab~='MIXER' then return end
 if H~=675 and H~=U.DESKTOP43_H then return end
 if sc.proMixFocus then return 'focus' end
 if H==U.DESKTOP43_H then
  local wb=U.Workbench1073.state(sc)
  if wb.pane=='all' and not(wb.docks.browser or wb.docks.inspector or wb.docks.devices)
   and sc.mixerChannelDetailEpoch~=wb.layoutEpoch then return 'collapsed' end
 end
end
function U.desktopSynthView(sc)
 if sc.approvedTab~='SYNTH' or not sc.project or sc.wizard or (H~=675 and H~=U.DESKTOP43_H) then return end
 if sc.proSynthFocus then return 'focus' end
 if H==U.DESKTOP43_H then
  local wb=U.Workbench1073.state(sc)
  if wb.pane=='all' and not(wb.docks.browser or wb.docks.inspector or wb.docks.devices) then return 'collapsed' end
 end
end
function U.desktopEditView(sc)
 if sc.approvedTab=='MIXER' then return U.desktopMixerView(sc) end
 local synthView=U.desktopSynthView(sc);if synthView then return synthView end
 if not sc.project or sc.wizard or (H~=675 and H~=U.DESKTOP43_H) then return end
 local tab=sc.approvedTab
 if tab~='BEAT' and tab~='MELODY' then return end
 if (tab=='BEAT' and sc.proDrumFocus) or (tab=='MELODY' and sc.proPianoFocus) then return 'focus' end
 if H==U.DESKTOP43_H then
  local wb=U.Workbench1073.state(sc)
  if wb.pane=='all' and not(wb.docks.browser or wb.docks.inspector or wb.docks.devices) then return 'collapsed' end
 end
end
function U.editHeader(sc,title,view,focusAction)
 U.case(W,39);U.lens(9,17,89);text(title,104,12,12,'text',70)
 button('workspacemenu','WORKSPACES',179,3,112,32,'panel2')
 button('workspacetools','COMMANDS',297,3,97,32,'panel2')
 transportButton(sc,'play','PLAY',400,3,62,32)
 transportButton(sc,'stop','STOP',468,3,62,32)
 button('gridundo','UNDO',536,3,62,32,'panel2')
 button('gridredo','REDO',604,3,62,32,'panel2')
 button('project_save','SAVE',672,3,65,32,'panel2')
 button(focusAction or 'procanvasfocus',view=='focus' and 'EXIT FOCUS' or 'FULL FOCUS',744,3,124,32,'cyan')
end
-- Each layout has its own zoom, so a rotation cannot reinterpret a page
-- index as a different number of steps. Keep selection in the displayed page.
function U.beatGridPage(sc,phone)
 local columns=phone and (sc.approvedMobileGridDensity==8 and 8 or 4)
  or (sc.desktopGridColumns==8 and 8 or 16)
 local count=math.max(1,tonumber(sc.approvedGridStepCount) or 16)
 local last=math.floor((count-1)/columns)
 local page=phone and sc.approvedMobileStepPage or nil
 if not phone then page=sc.desktopGridPage end
 page=math.min(last,math.max(0,math.floor(tonumber(page) or 0)))
 return page,columns,last,count
end
function U.setBeatGridPage(sc,phone,page)
 local _,columns,last,count=U.beatGridPage(sc,phone)
 page=math.max(0,math.min(last,page))
 if phone then sc.approvedMobileStepPage=page else sc.desktopGridPage=page end
 local first=page*columns+1
 local step=sc.step or 1
 if step<first or step>=first+columns or step>count then
  sc.step=math.min(count,first+(step-1)%columns)
 end
end
function U.drumCell(sc,ln,i,step,x,y,w,h)
 local st=ln and ln.steps and ln.steps[step]
 local on=st and st.on
 local live=step==sc.approvedGridPlayStep
 local selected=i==(sc.gridLane or 1) and step==(sc.step or 1)
 local tint=laneColors[(i-1)%#laneColors+1]
 local body=(math.floor((step-1)/4)%2==0) and "panel2" or "shadow"
 local active=on and not ln.mute
 rect(x,y,w,h,active and tint or (live and "panel3" or body),3,
      selected and "cyan" or live and "orange" or on and tint or "stroke")
 if on then
  -- Width shows the saved velocity, independent of the audio meter.
  local v=tonumber(st.velocity)
  if v and v>0 then
   rect(x+4,y+h-7,(w-8)*math.min(1,v),3,active and "shadow" or tint,1)
  end
  if st.accent then rect(x+4,y+6,6,5,active and "shadow" or tint,1)end
  if type(st.locks)=="table" and next(st.locks) then
   rect(x+w-8,y+6,4,7,active and "shadow" or "cyan",1)
  end
 end
 if selected then
  rect(x+2,y+5,2,h-10,"text",1)
  rect(x+w-4,y+5,2,h-10,"text",1)
 end
 if live then rect(x+1,y,w-2,4,"orange",1) end
end
function U.drumRuler(sc,step,x,y,w)
 local live=step==sc.approvedGridPlayStep
 local beat=(step-1)%4==0
 if live then rect(x,y,w,15,"orange",2)
 elseif beat then rect(x,y+1,2,13,"cyan",1) end
 text(string.format("%02d",step),x+math.max(4,(w-15)*.5),y,11,
      live and "shadow" or beat and "text" or "muted",w-4)
end
local function grid(sc)
 local view=U.desktopEditView(sc)
 if view then U.editHeader(sc,'DRUM SEQUENCER',view)
 else shell("Drum sequencer",sc.project,false,sc)
  button('procanvasfocus','FOCUS GRID',785,602,136,40,'panel2',not sc.project)
 end
 local laneList=sc.approvedGridRows or {}
 local page,columns,last,count=U.beatGridPage(sc,false)
 local x0=294;local y0=view and 74 or 226;local cw=(view and 880 or 784)/columns
 local bottom=H-(view=='collapsed' and 44 or 4)
 local rowStep=view and (bottom-y0)/8 or 46
 local faceH=view and rowStep-4 or 33
 if view then
  text(tostring(sc.approvedGridPatternName or 'PATTERN 1'),209,41,11,'muted',78)
  button('sampler','SOUNDS',15,36,83,27,'panel2')
  button('patterns','PATTERNS',105,36,99,27,'panel2')
 else text(tostring(sc.approvedGridPatternName or "PATTERN 1"),48,207,12,"muted",230)
 end
 local pagerX,pagerY=view and 294 or 927,view and 35 or 602
 button("grid_density",columns==16 and "8 STEPS" or "16 STEPS",pagerX,pagerY,77,view and 23 or 40)
 button("gridpageprev","‹",pagerX+83,pagerY,34,view and 23 or 40,nil,page==0)
 control(nil,(page+1).." / "..(last+1),pagerX+121,pagerY,57,view and 23 or 40)
 button("gridpagenext","›",pagerX+183,pagerY,34,view and 23 or 40,nil,page==last)
 for n=1,columns do
  local step=page*columns+n
  if step<=count then U.drumRuler(sc,step,x0+(n-1)*cw,view and 59 or 207,cw-3)end
 end
 for i=1,8 do
  local yy=y0+(i-1)*rowStep;premiumPanel(view and 12 or 39,yy,view and 1176 or 1090,view and rowStep-2 or 41,i==(sc.gridLane or 1)and"purple"or nil)
  local ln=laneList[i]
  local labelY=view and yy+(rowStep-38)/2 or yy+1
  U.kButtonPet=U.trackPet(ln,i)
  button("lane:"..i,ln and ln.name or lanesNames[i],48,labelY,138,38,i==(sc.gridLane or 1) and"purple"or"panel2")
  U.kButtonPet=nil
  button("mute:"..i,"M",196,labelY,41,38,ln and ln.mute and"orange"or"panel2",false,ln and ln.mute)
  button("solo:"..i,"S",244,labelY,41,38,ln and ln.solo and"green"or"panel2",false,ln and ln.solo)
  for n=1,math.min(columns,count-page*columns) do
   local step=page*columns+n
   local xx=x0+(n-1)*cw
   U.drumCell(sc,ln,i,step,xx,yy+(view and 1 or 4),cw-3,faceH)
   hits[#hits+1]={id="step:"..i..":"..step,x=xx,y=yy+(view and 1 or 4),w=cw-3,h=faceH}
  end
 end
 if view then return end
 button("sampler","ADD SOUND",42,602,200,40);button("patterns","PATTERNS",256,602,200,40)
 button("gridundo","UNDO",473,602,138,40);button("gridredo","REDO",625,602,138,40)
end
-- Native rotary controls must expose a real drag target, not a one-shot '+' button.
-- These values are READ from the project synth; dragging writes via MusicMakerStudio.
local function synthKnobValue(sc,field)
 local sy=sc.approvedSynth
 if not sy then return .5 end
 local filter,env=sy.filter or {},sy.env or {}
 if field=="CUTOFF"then
  local hz=math.max(40,math.min(18000,tonumber(filter.cutoff)or 9000))
  return (math.log(hz)-math.log(40))/(math.log(18000)-math.log(40))
 elseif field=="RESONANCE"then return math.max(0,math.min(1,(tonumber(filter.resonance)or .1)/.95))
 elseif field=="ATTACK"then return math.max(0,math.min(1,(tonumber(env.attack)or .005)/2))
 elseif field=="DECAY"then return math.max(0,math.min(1,(tonumber(env.decay)or .12)/3))
 elseif field=="SUSTAIN"then return math.max(0,math.min(1,tonumber(env.sustain)or .68))
 elseif field=="RELEASE"then return math.max(0,math.min(1,(tonumber(env.release)or .22)/5))end
 return .5
end
local function synthKnob(sc,field,cx,cy,r)
 local n=synthKnobValue(sc,field)
 color("cyan",.09);G.circle("fill",px(cx),py(cy),scale(r+7))
 color("stroke");G.circle("fill",px(cx),py(cy),scale(r+3));color("panel2");G.circle("fill",px(cx),py(cy),scale(r))
 if G.setLineWidth then G.setLineWidth(math.max(1,1.35*s))end
 for i=0,8 do local ta=(-.75+i/8*1.5)*math.pi;local ix,iy=math.cos(ta),math.sin(ta);color(i/8<=n and"cyan"or"stroke",i/8<=n and.9 or.62);G.line(px(cx+ix*(r+6)),py(cy+iy*(r+6)),px(cx+ix*(r+10)),py(cy+iy*(r+10)))end
 local a=(-.75+n*1.5)*math.pi;local dx,dy=math.cos(a),math.sin(a);color("cyan");if G.setLineWidth then G.setLineWidth(math.max(1,2*s))end;G.line(px(cx),py(cy),px(cx+dx*r*.72),py(cy+dy*r*.72));color("white",.82);G.circle("fill",px(cx),py(cy),scale(3.2))
 hits[#hits+1]={id="synthknob:"..field,kind="knob",x=cx-r-7,y=cy-r-7,w=2*(r+7),h=2*(r+7),cx=cx,cy=cy,r=r+7}
end
-- Pass919: responsive musical keybed. Seven white keys are a complete
-- playable octave, not a cropped twelve-key keyboard. Native semitone IDs
-- preserve the existing instrument/recording pipeline on every viewport.
function U.synthFocusKeys(x,y,w,h,seven,sc)
 local performance=sc and not seven
 local held={}
 for _,voice in pairs(sc and sc.synthTouchKeys or{})do held[voice.pitch]=true end
 local white=seven and {0,2,4,5,7,9,11}or{0,2,4,5,7,9,11,12,14,16,17,19}
 local black=seven and {{1,1},{2,3},{4,6},{5,8},{6,10}}or{{1,1},{2,3},{4,6},{5,8},{6,10},{8,13},{9,15},{11,18}}
 local kw=w/#white;local bw=math.max(11,math.min(42,kw*.47))
 for i,semi in ipairs(white)do
  local xx=x+(i-1)*kw
  local pitch=sc and math.min(127,(sc.approvedSynthBasePitch or 60)+semi)
  rect(xx,y,kw-2,h,held[pitch] and 'green' or performance and sc.synthKey==pitch and 'cyan' or 'text',3,'stroke')
  if performance then
   local names={'C','C#','D','Eb','E','F','F#','G','Ab','A','Bb','B'}
   text(names[pitch%12+1]..(math.floor(pitch/12)-1),xx+8,y+h-26,15,'shadow',kw-16)
  end
  hits[#hits+1]={id='synthkey:'..semi,x=xx,y=y,w=kw-2,h=h,strictTouch=true,synthPerformance=performance==true,trackId=sc and sc.approvedSynthTrackId,project=sc and sc.project}
 end
 for _,pair in ipairs(black)do
  local xx=x+pair[1]*kw-bw/2
  local pitch=sc and math.min(127,(sc.approvedSynthBasePitch or 60)+pair[2])
  rect(xx,y,bw,h*.61,held[pitch] and 'green' or performance and sc.synthKey==pitch and 'purple' or 'shadow',3,'stroke')
  hits[#hits+1]={id='synthkey:'..pair[2],x=xx,y=y,w=bw,h=h*.61,strictTouch=true,synthPerformance=performance==true,trackId=sc and sc.approvedSynthTrackId,project=sc and sc.project}
 end
end
function U.padLabel(label,x,y,w,h,compact)
  local title=label:gsub("_"," "):upper()
  local body,number=title:match("^(.-)%s+(%d+)$")
  local first,qualifier=(body or title):match("^(%S+)%s+(.+)$")
  if compact and qualifier then
   qualifier=qualifier:gsub("PROGRESSIVE","PROG."):gsub("HOUSE","HS")
  end
  local main=first or body or title
  if number then main=main.." "..number end
  text(main,x+6,y+h*.5-(qualifier and 16 or 7),compact and 11 or 14,"text",w-12)
  if qualifier then text(qualifier,x+6,y+h*.5+3,compact and 10 or 12,"text",w-12) end
end
local padColors={"pink","purple","cyan","cyan","green","orange","purple","pink","purple","cyan","pink","orange","pink","green","orange","purple"}
local function gridStepDialog(sc)
 local rows=sc.approvedGridRows or{};local lane=rows[sc.gridLane or 1]or{};local st=(lane.steps or{})[sc.step or 1]or{}
 local velocity=math.floor((st.velocity or .9)*100+.5);local chance=math.floor((st.probability or 1)*100+.5);local condition=tostring(st.condition or"ALWAYS");local laneSteps=tonumber(lane.length)or tonumber(sc.approvedGridStepCount)or 16
 local x,y=344,154
 premiumPanel(x,y,514,433,"purple")
 text("STEP / LANE DETAILS",x+23,y+17,25,"text")
 button("step_close","×",x+455,y+17,35,34)
 text((lane.name or"LANE").."  /  STEP "..tostring(sc.step or 1),x+24,y+57,16,"muted",460)
 local function chooser(label,value,yy,minus,plus)text(label,x+24,y+yy+12,16,"text");button(minus,"−",x+240,y+yy,43,43);text(tostring(value),x+296,y+yy+13,16,"cyan",122);button(plus,"+",x+431,y+yy,43,43)end
 chooser("VELOCITY",velocity.."%",96,"stepvelocity:-","stepvelocity:+")
 chooser("CHANCE",chance.."%",158,"stepchance:-","stepchance:+")
 chooser("CYCLE CONDITION",condition,220,"stepcondition:-","stepcondition:+")
 chooser("LANE CYCLE",laneSteps.." STEPS",282,"lanelength:-","lanelength:+")
 button("lanephase","AT PATTERN BOUNDARY: "..(lane.cycleMode or "RESTART"),x+24,y+332,450,35,"panel2")
 button("steplocks","PARAMETER LOCKS",x+24,y+376,215,40,"cyan");button("step_close","DONE",x+259,y+376,215,40,"purple")
end
local function pads(sc)
 shell("LIVE PADS MODE",sc.project,false,sc)
 local x0,y0,edge,gap=55,220,155,9
 for i=1,16 do local x=x0+((i-1)%4)*(edge+gap);local y=y0+math.floor((i-1)/4)*(98)
  color("shadow",.86);G.rectangle("fill",px(x+4),py(y+5),scale(edge),scale(86),scale(10),scale(10));rect(x,y,edge,86,padColors[i],10,"stroke");color("white",.18);G.rectangle("fill",px(x+9),py(y+5),scale(edge-18),scale(2),scale(2),scale(2));color("white",.06);G.rectangle("fill",px(x+7),py(y+9),scale(edge-14),scale(19),scale(6),scale(6))
  local path=sc.approvedPadSamples and sc.approvedPadSamples[i] or"";local name=tostring(path):match("([^/]+)%.wav$")or tostring(path):match("([^/]+)$")or"EMPTY"
  name=name:gsub("_"," "):upper()
  -- Pad faces stay instrument-like: only the assigned sound name is printed.
  -- Recording/step telemetry remains available in the surrounding workstation.
  U.padLabel(name,x,y,edge,86,false)
  hits[#hits+1]={id="pad:"..i,x=x,y=y,w=edge,h=86}
 end
 text("PAD BANK",780,222,15,"muted")
 for i,v in ipairs({"A","B","C","D"})do button("bank:"..i,v,781+(i-1)*84,259,74,38,(sc.padBank or 1)==i and"purple"or"panel2")end
 button("padrecord",sc.recording and"STOP RECORDING"or"RECORD PERFORMANCE",782,329,321,50,sc.recording and"red"or"purple",false,sc.recording)
 button("padtools","EDIT SELECTED PAD",782,393,321,50,"cyan")
 button("takemanager","TAKES / OVERDUB",782,455,321,50,"panel2")
 text("LOOP, QUANTIZE, MODES: EDIT / TOOLS",784,538,12,"muted",316)
 text("Pad mode, quantize, loop, clear and click",782,585,12,"muted",325)
 local ms=sc.project and sc.project.metronome or{};local mode=not ms.enabled and"OFF"or(ms.recordClicks and"ON"or"COUNT-IN")
 button("recordclick","CLICK: "..mode,782,606,158,35,"panel2")
 local remain=math.max(0,(sc.recordStart or 0)-(love and love.timer and love.timer.getTime and love.timer.getTime()or 0))
 local phase=sc.recording and(remain>0 and("COUNT-IN "..math.ceil(remain*(sc.project.bpm or 128)/60).." BEATS")or("RECORDING "..#(sc.recordedHits or{}).." HITS"))or("LAST TAKE "..(sc.lastRecordedPadHits or 0).." HITS")
 text(phase,945,615,13,sc.recording and"orange"or"cyan",157)
end
local function synth(sc)
 local view=U.desktopSynthView(sc)
 if view then
  U.editHeader(sc,'SYNTH / KEYS',view,'proworkfocus')
  local top=46;local bottom=H-(view=='collapsed' and 44 or 6)
  premiumPanel(9,top,238,bottom-top,'cyan')
  text('TRACK',22,top+12,11,'muted',200)
  button('synthperformtrack:-','‹',20,top+32,33,32,'panel2')
  text(tostring(sc.approvedSynthTrackName or 'Select a synth'),60,top+41,14,'text',138)
  button('synthperformtrack:+','›',203,top+32,33,32,'panel2')
  text('PATCH',22,top+78,11,'muted',185)
  button('synthprofileprev','‹',20,top+97,33,32,'panel2')
  text(tostring(sc.approvedSynth and sc.approvedSynth.preset or 'INIT PATCH'),59,top+106,13,'text',138)
  button('synthprofilenext','›',203,top+97,33,32,'panel2')
  button('synthpatchlibrary','SOUND LIBRARY',19,top+143,218,33,'panel2')
  button('synthdesign','SOUND DESIGN',19,top+182,218,33,'purple')
  for i,f in ipairs({'CUTOFF','RESONANCE','ATTACK','DECAY','SUSTAIN','RELEASE'})do
   local cx=71+((i-1)%2)*113;local cy=top+254+math.floor((i-1)/2)*76
   synthKnob(sc,f,cx,cy,17);text(f,cx-42,cy+25,11,'muted',88)
  end
  local function selector(label,value,at,prev,nextId)
   text(label,21,at+9,11,'muted',57)
   button(prev,'‹',80,at,36,32,'panel2');text(tostring(value),127,at+8,14,'text',50)
   button(nextId,'›',199,at,36,32,'panel2')
  end
  selector('KEY',sc.project.key or 'C',top+447,'synthkeyprev','synthkeynext')
  selector('OCTAVE',sc.synthOctave or 4,top+485,'synthoctaveprev','synthoctavenext')
  button('synthperformrecord',sc.synthRecording and 'STOP RECORD' or 'RECORD KEYS',19,top+530,131,37,sc.synthRecording and 'red' or 'panel2')
  button('takemanager','TAKES',157,top+530,80,37,'cyan')
  text('Velocity rises toward the front',21,top+581,11,'muted',222)
  U.synthFocusKeys(255,top,936,bottom-top,false,sc)
  return
 end
 shell("Synth and keys",sc.project,false,sc)
 for i,v in ipairs({"SYNTH","DRUMS","BASS","LEAD","FX"})do button("synthcat:"..v,v,41+(i-1)*220,190,203,35,(sc.synthCategory or"SYNTH")==v and"purple"or"panel2")end
 premiumPanel(35,241,1090,374,"cyan");premiumPanel(54,259,377,119,"purple")
 button('proworkfocus','PERFORMANCE KEYS',899,245,201,28,'cyan',not sc.project)
 text("POKE RAVE",75,268,22,"cyan")
 text("PROFILE",75,300,11,"muted",55)
 button("synthprofileprev","‹",135,297,35,35)
 text(tostring(sc.approvedSynth and sc.approvedSynth.preset or "INIT PATCH"),181,306,16,"text",180)
 button("synthprofilenext","›",370,297,35,35)
 button("synthpatchlibrary","OPEN MY SOUNDS",75,340,333,35,"purple")
 text("KEY",58,397,12,"muted",36);button("synthkeyprev","‹",95,389,35,34);control(nil,tostring(sc.project and sc.project.key or "C"),137,389,53,34);button("synthkeynext","›",197,389,35,34)
 text("OCTAVE",250,397,12,"muted",55);button("synthoctaveprev","‹",309,389,35,34);control(nil,tostring(sc.synthOctave or 4),351,389,42,34);button("synthoctavenext","›",400,389,35,34)
 text("LIVE PREVIEW",449,399,10,"green",91)
 button("synthdesign","SOUND DESIGN",58,431,218,34,"cyan")
 button("takemanager","TAKES",285,431,120,34,"cyan")
 for i,v in ipairs({"CUTOFF","RESONANCE","ATTACK","DECAY","SUSTAIN","RELEASE"})do
  local x=512+((i-1)%3)*204;local y=276+math.floor((i-1)/3)*123
  -- The approved KORG contains the rotary control and its caption only.
  -- Remove the invented stepper buttons: every parameter is a real drag knob.
  synthKnob(sc,v,x+45,y+35,26)
  text(v,x-4,y+77,14,"muted",118)
 end
 text("SEQUENCER",58,482,14,"muted")
 for n=1,16 do
  local x=58+(n-1)*63
  rect(x,504,57,35,n==(sc.synthStep or 1) and"purple"or"shadow",2,"stroke")
  hits[#hits+1]={id="synthstep:"..n,x=x,y=504,w=57,h=35}
 end
 local whites={0,2,4,5,7,9,11,12,14,16,17,19}
 for i,semi in ipairs(whites)do local x=57+(i-1)*84
  rect(x,554,82,55,"text",1,"stroke")
  hits[#hits+1]={id="synthkey:"..semi,x=x,y=554,w=82,h=55}
 end
 -- Black keys use the original synth pitch map and receive hit precedence.
 for _,q in ipairs({{1,1},{2,3},{4,6},{5,8},{6,10},{8,13},{9,15},{11,18}})do
  local x=57+q[1]*84-21;rect(x,554,40,31,"shadow",2,"stroke")
  hits[#hits+1]={id="synthkey:"..q[2],x=x,y=554,w=40,h=31}
 end
end
function U.beatFavoriteButton(row,x,y,w,h)
 local id=row.id or row.projectId
 if not id then return end
 local action=row.favorite and "remove" or "add"
 local label=row.favorite and "★" or "☆"
 button("beatfavorite:"..action..":"..id,label,x,y,w,h,row.favorite and "purple" or "panel2")
end
local function mybeats(sc)
 shell("",sc.project,false,sc);sidebar("mybeats");text("My Beats",242,112,31,"text")
 button("new","+ New Beat",933,84,190,38,"purple")
 local tags={"All","Drafts","Published","Favorites"};for i,v in ipairs(tags)do local key=string.upper(v);button("beatfilter:"..key,v,240+(i-1)*213,180,195,40,(sc.beatsFilter or"ALL")==((key=="PUBLISHED")and"FINISHED"or key)and"purple"or"panel2")end
 local rows=sc.approvedBeats or{}
 if #rows==0 then local title,hint=U.beatsEmptyState465(sc);text(title,395,310,26,"text",430);text(hint,395,366,17,"muted",430)end
 local per=7;local pages=math.max(1,math.ceil(#rows/per));local page=math.max(1,math.min(tonumber(sc.approvedBeatsPage)or 1,pages));local first=(page-1)*per+1
 for i=first,math.min(#rows,first+per-1)do
  local r=rows[i];local y=250+(i-first)*52
  premiumPanel(246,y,853,45,({"purple","cyan","pink","orange"})[((i-1)%4)+1])
  workspacePreview("library",254,y+5,78,35)
  hits[#hits+1]={id="beatopen:"..i,x=246,y=y,w=779,h=45}
  button("beatselect:"..i,"▶",340,y+6,38,32)
  text(r.title or "MY BEAT",389,y+6,16,"text",390)
  text(tostring(r.bpm or "--").." BPM",825,y+9,14,"muted",100)
  U.beatFavoriteButton(r,1032,y+3,57,39)
 end
 button("beatsprev","‹",790,613,61,27,nil,page<=1)
 text(page.." / "..pages,867,619,12,"muted",100)
 button("beatsnext","›",1025,613,61,27,nil,page>=pages)
end
-- Native Sound Packs browser keeps the approved dark workstation chrome while
-- making each entry an actual MusicMakerLibrary / user-WAV row. No 160x144 return.
local SAMPLE_CATEGORIES={"ALL","DRUMS","BASS","SYNTHS","LEADS","FX","VOCALS","LOOPS","PATTERNS","USER SAMPLES","FAVORITES"}
-- Pass1033: Sound Browser has its OWN navigation hierarchy. The old thirteen-
-- workspace sidebar obscured the global SONG tab and duplicated the toolbar.
-- Keep the upper global navigation clear; use the left rail for source filters.
function U.sampleCategoryRail1033(sc)
 premiumPanel(24,226,181,418,'blue')
 text('SOUND TYPES',36,239,14,'text',156)
 for i,category in ipairs(SAMPLE_CATEGORIES)do
  button('sample_cat_direct1033:'..i,category,34,262+(i-1)*31,161,28,
    (sc.sampleCategoryIndex or 1)==i and'purple'or'panel2')
 end
 text('PREVIEW BEFORE ASSIGN',36,614,9,'muted',163)
end
-- Source-authentic 16-bit PCM min/max overview. No synthesized / decorative waveform.
local function sampleWave886(sc,x,y,w,h)
 rect(x,y,w,h,'shadow',4,'stroke')
 local q=sc.approvedSelectedSampleWave
 if not(q and type(q.bins)=='table'and #q.bins>0)then
  text('SELECT A WAV SAMPLE TO SEE ITS WAVEFORM',x+8,y+math.max(9,h/2-9),12,'muted',w-16);return
 end
 local bins=q.bins;local center=y+h/2;local height=h*.43
 for i,v in ipairs(bins)do
  local xx=x+3+(i-1)*(w-6)/#bins
  local a=center-(tonumber(v[2])or 0)*height;local b=center-(tonumber(v[1])or 0)*height
  color('cyan');G.setLineWidth(math.max(.85,s));G.line(px(xx),py(a),px(xx),py(b))
 end
 -- Pass899: read the *assigned* lane's real sampler boundaries. The shaded
 -- tails are deliberately non-destructive: M.setSampler owns the edit/undo.
 -- The source waveform is not sliced, rewritten, or re-rendered here.
 if sc.approvedSamplerEditMatches then
  local a=math.max(0,math.min(.999,tonumber(sc.approvedSamplerStart) or 0))
  local b=math.max(a+.001,math.min(1,tonumber(sc.approvedSamplerFinish) or 1))
  local wx,ww=x+3,w-6;local xa,xb=wx+ww*a,wx+ww*b
  local ytop=y+25;local visualH=math.max(10,h-28)
  color('shadow',.73)
  if xa>wx then G.rectangle('fill',px(wx),py(ytop),scale(xa-wx),scale(visualH))end
  if wx+ww>xb then G.rectangle('fill',px(xb),py(ytop),scale(wx+ww-xb),scale(visualH))end
  color('green');G.setLineWidth(math.max(1.6,s*2))
  G.line(px(xa),py(ytop),px(xa),py(y+h-2))
  color('orange');G.line(px(xb),py(ytop),px(xb),py(y+h-2))
  text(string.format('IN %.1f%%',a*100),x+9,y+h-18,10,'green',w*.48-14)
  text(string.format('OUT %.1f%%',b*100),x+w*.56,y+h-18,10,'orange',w*.43-9)
  -- One painted waveform face; direct touch uses the source sample, not a
  -- duplicated UI-only marker. Metadata above y+25 remains unclickable.
  hits[#hits+1]={id='samplerwave',kind='sampler-trim',x=wx,y=ytop,w=ww,h=visualH,strictTouch=true,
   trackId=sc.approvedSamplerTrackId,patternId=sc.approvedSamplerPatternId,laneId=sc.approvedSamplerLaneId,sample=sc.approvedSamplerWaveRel}
 end
 -- The preview cursor and sample metadata are sourced from the actual WAV.
 text(string.format('%.2fs / %sHz / %dCH',q.duration or 0,tostring(q.rate or'?'),q.channels or 1),x+9,y+6,10,'muted',w-16)
end
-- Keep the selected source in the rows this layout actually paints.
function U.sampleWindowFirst(sc,count,visible)
 local last=math.max(1,count-visible+1)
 local first=math.max(1,math.min(last,sc.approvedSampleFirst or 1))
 local selected=math.max(1,math.min(count,sc.sampleIndex or 1))
 first=math.max(selected-visible+1,math.min(first,selected))
 sc.approvedSampleFirst=first
 return first
end
local function sampler(sc)
 shell("",sc.project,false,sc);U.sampleCategoryRail1033(sc)
 text("Sound Packs",245,195,25,"text")
 text("SELECT / PREVIEW / ASSIGN  •  "..tostring(sc.sampleIndex or 1).." / "..tostring(#(sc.approvedSampleRows or{})),787,208,12,"muted",342)
 local cat=SAMPLE_CATEGORIES[sc.sampleCategoryIndex or 1] or "ALL"
 button("sample_cat_prev","‹",229,240,45,42)
 control(nil,cat,281,240,204,42)
 button("sample_cat_next","›",492,240,45,42)
 button("sample_search","Search Samples",547,240,205,42)
 button("sample_filters","Filters",762,240,112,42,"cyan")
 button('proctx1030:MIXER','TO MIX',886,240,75,42,'panel2')
 button('proctx1030:MELODY','PIANO',968,240,75,42,'panel2')
 button('proctx1030:FX','FX',1050,240,75,42,'panel2')
 local rows=sc.approvedSampleRows or{}
 if sc.sampleIndexError then text("MY SAMPLES INDEX ERROR",412,310,22,"red",695)
 elseif #rows==0 then text("NO MATCHING CONTENT",412,312,22,"muted",695)end
 local visible=4;local first=U.sampleWindowFirst(sc,#rows,visible)
 for slot=1,math.min(visible,#rows)do
  local i=first+slot-1;local q=rows[i]
  if q then
   local yy=307+(slot-1)*64
   local selected=i==(sc.sampleIndex or 1);premiumPanel(230,yy,478,58,selected and'purple'or'blue');workspacePreview('audio',238,yy+9,73,35)
   hits[#hits+1]={id='sample_select:'..i,x=230,y=yy,w=478,h=58}
   text(q.title or q.path,321,yy+8,14,'text',368)
   text(q.subtitle or'',321,yy+32,11,'muted',368)
  end
 end
 text('SELECTED SAMPLE / WAVEFORM',727,297,13,'text',401)
 local source=sc._proContext1030
 local assigned=source and source.project==sc.project and source.trackId
 local sourceName=nil
 if assigned then for _,tr in ipairs(sc.project and sc.project.tracks or{})do
  if tr.id==assigned then sourceName=tostring(tr.name or'UNNAMED');break end
 end end
 text(sourceName and ('WORKING WITH: '..sourceName) or 'PREVIEW FIRST / ASSIGN EXPLICITLY',
  733,309,10,sourceName and'cyan'or'muted',383)
 sampleWave886(sc,727,323,399,162)
 text(sc.approvedSamplerEditMatches and'ASSIGNED LANE / TRIM / LOOP'or'PREVIEW ONLY / ASSIGN TO EDIT',731,493,12,sc.approvedSamplerEditMatches and'cyan'or'muted',386)
 button('samplereditstartminus','START −',730,516,93,33,'panel2',not sc.approvedSamplerEditMatches)
 button('samplereditstartplus','START +',830,516,93,33,'panel2',not sc.approvedSamplerEditMatches)
 button('samplereditendminus','END −',930,516,93,33,'panel2',not sc.approvedSamplerEditMatches)
 button('samplereditendplus','END +',1030,516,93,33,'panel2',not sc.approvedSamplerEditMatches)
 button('samplereditmode',sc.approvedSamplerEditMatches and('MODE / '..tostring(sc.approvedSamplerMode or'ONE SHOT'))or'ASSIGN TO EDIT',730,558,396,36,'purple',not sc.approvedSamplerEditMatches)
 local chosen=(sc.approvedSampleRows or{})[sc.sampleIndex or 1]
 if chosen then text((sc.padReplaceTarget and("ASSIGN PAD "..tostring(sc.pad or 1)..": ")or"SELECTED: ")..tostring(chosen.title or""),236,581,13,"cyan",860)end
 button("sample_prev","‹ Previous",231,602,109,40,nil,(sc.sampleIndex or 1)<=1)
 button("sample_next","Next ›",348,602,109,40,nil,(sc.sampleIndex or 1)>=#rows)
 button("sample_preview","▶ Preview",465,602,120,40,nil,#rows==0 or sc.sampleIndexError~=nil)
 button("sample_assign",sc.padReplaceTarget and "Assign Pad" or "Assign / Open",593,602,130,40,"purple",#rows==0 or not sc.project or sc.sampleIndexError~=nil)
 text("INSTRUMENTS, ANALYSIS & IMPORT: EDIT / TOOLS",732,614,12,"muted",395)
end
local function projectPage(sc)
 shell("PROJECT / EXPORT",sc.project,false,sc)
 text("Project & Export",43,200,26,"text")
 local q=sc.project or{}
 premiumPanel(39,247,738,238,"purple")
 text(q.title or "Create a beat to begin",62,270,22,"text",665)
 text("Tempo   "..tostring(q.bpm or "--").." BPM",62,325,16,"muted")
 text("Tracks   "..tostring(#(q.tracks or {})),62,358,16,"muted")
 text(q.dirty and "UNSAVED CHANGES" or "PROJECT SAVED",62,408,16,q.dirty and "orange" or "green")
 button("exportreceipt","LAST EXPORT DETAILS",365,423,178,42,"cyan",not sc.lastExportReceipt)
 button("looplibrary","REUSABLE LOOPS",550,423,203,42,nil,not sc.project)
 premiumPanel(796,247,343,238,"green")
 text("Save / Export",819,273,21,"text")
 button("project_save","Save Project",815,315,307,45,"purple",not sc.project)
 button("project_export","Export Beat",815,369,307,45,nil,not sc.project)
 button("project_recent","Open Recent",815,423,149,44)
 button("project_import","Import Project",973,423,149,44)
 button("project_new","+ New Beat",45,533,283,48,"purple")
 button("mybeats","My Beats",357,533,283,48)
 button("mode","Poke DAW",667,533,283,48)
 button("project_publish","Publish",967,533,174,48,"purple",not sc.project or sc.publishJob~=nil)
end
-- Based on approved Mixer & FX desktop panel (reference section 7), not
-- the unrelated tiny legacy mixer. Each fader and toggle owns a real project
-- control. On longer projects seven visible strips can be paged without
-- hiding the master bus or discarding any underlying tracks.
local mobileHeader, mobileFooter -- forward declared: native phone Mixer is before the mobile shell
local function gainDb(g)
 g=tonumber(g)or 0
 if g<=.00001 then return "-INF dB"end
 return string.format("%+.1f dB",20*math.log(g)/math.log(10))
end
U.mixStripColors={"pink","cyan","purple","orange","green","blue","pink"}
U.mixStripTicks={"+3","0","-6","-12","-24"}
U.mixStripOffsets={}
for i,label in ipairs(U.mixStripTicks) do U.mixStripOffsets[i]=1-10^(tonumber(label)/20)/1.5 end
function U.hasMeterTrace(sc)
 local tr=sc.transport
 local trace=tr and tr.render and tr.render.meterTrace
 return tr and tr.source and type(trace)=="table" and trace.version==1
end
local function mixerStrip(sc,index,x,w,top,height,tall)
 local tracks=(sc.project and sc.project.tracks) or{}
 local master=index>#tracks
 local tr=tracks[index]
 if not(master or tr) then return end
 local name=master and "MASTER" or (tr.name or ("Track "..index))
 local target=tr or (sc.project.buses and sc.project.buses.MASTER)
 local val=math.max(0,math.min(1.5,tonumber(target and target.volume) or (master and 1 or .82)))
 local meter=math.max(0,math.min(1,tonumber(sc.meterLevels and sc.meterLevels[index]) or 0))
 local peak=math.max(0,math.min(1,tonumber(sc.meterPeaks and sc.meterPeaks[index]) or 0))
 local measured=U.hasMeterTrace(sc)
 local selected=(sc.mixerTrack or 1)==index
 local accent=U.pigments[U.trackPet(tr,index)]
 premiumPanel(x,top,w,height,accent)
 rect(x+4,top,w-8,3,accent,1)
 if selected then rect(x+1,top+5,2,height-10,"cyan",1) end
 U.kButtonPet=U.trackPet(tr,index)
 button("mixselect:"..index,name,x+6,top+(tall and 4 or 8),w-12,tall and 29 or 26,
  selected and "purple"or"panel2")
 U.kButtonPet=nil
 local fy=top+(tall and 39 or 69);local fh=height-(tall and 47 or 153)
 local faderX=x+(tall and 44 or math.floor(w*.53))
 local mx=x+7
 rect(mx,fy,8,fh,"shadow",2,"stroke")
 if meter>0 then
  -- Stack only the occupied part of each range, with no floating caps.
  -- The activity fallback has no calibrated dBFS or peak information.
  if measured then
   rect(mx+1,fy+fh*(1-math.min(meter,.8)),6,math.min(meter,.8)*fh,"green")
   if meter>.8 then
    rect(mx+1,fy+fh*(1-math.min(meter,.95)),6,(math.min(meter,.95)-.8)*fh,"orange")
   end
   if meter>.95 then rect(mx+1,fy+fh*(1-meter),6,(meter-.95)*fh,"red") end
  else rect(mx+1,fy+fh*(1-meter),6,fh*meter,"cyan") end
 end
 if measured and peak>.001 then rect(mx-1,fy+fh*(1-peak)-1,10,2,"text",1)end
 rect(faderX-2,fy,6,fh,"shadow",2,"stroke")
 for j,offset in ipairs(U.mixStripOffsets)do
  local yy=fy+fh*offset
  local tint=j==2 and "cyan" or "muted"
  local right=faderX+7
  rect(right,yy,j==2 and 13 or 6,1,tint)
  if tall then
   if s<.64 then
    local f=getButtonFont(10); local label=U.mixStripTicks[j]
    if f then
     local squash=math.min(1,20*s/math.max(1,f:getWidth(label)))
     G.setFont(f);color(tint);G.print(label,px(x+16),py(yy-6),0,squash,1)
    end
   else text(U.mixStripTicks[j],x+17,yy-6,10,tint,19) end
  else
   text(U.mixStripTicks[j],right+15,yy-6,10,tint,w-(right-x)-18)
  end
 end
 local handleY=fy+(1-val/1.5)*fh
 local hw=tall and 19 or 27
 local hx=faderX+1-hw*.5
 rect(hx,handleY-5,hw,11,"text",2,"stroke")
 rect(hx+2,handleY,hw-4,2,"shadow")
 -- Continuous native fader: U.pointer returns a value derived from the
 -- actual hit coordinate; dragging keeps updating this same control.
 hits[#hits+1]={id="mixerfader:"..index,x=faderX-(tall and 24 or 18),y=fy,w=tall and 51 or 39,h=fh,kind="fader",
  project=sc.project,source=tr or (sc.project.buses and sc.project.buses.MASTER),trackId=tr and tr.id,master=master,
  sourceSerial=sc.project._changeSerial}
 local pan=tonumber(target and target.pan)or 0
 local panLabel=math.abs(pan)<.005 and 'PAN C'
  or (pan<0 and ('PAN L'..math.floor(-pan*100+.5)) or ('PAN R'..math.floor(pan*100+.5)))
 if tall then
  -- Channel controls have their own column, outside the fader's capture area.
  local cx=x+73;local cw=w-79
  text(gainDb(val),cx,fy+6,13,'text',cw)
  text(measured and 'PCM' or 'ACTIVITY',cx,fy+191,11,'muted',cw)
  text(master and 'OUT' or tostring(tr.bus or 'MASTER'),cx,fy+216,11,'cyan',cw)
  text(panLabel,cx,fy+27,11,master and 'muted' or 'cyan',cw)
  if master then button('mixmasterfx','FX',cx,fy+55,cw,35,'purple')
  else
   button('mixroute:'..index,'ROUTE',cx,fy+55,cw,35,'cyan')
   button('mixmute:'..index,'MUTE',cx,fy+96,cw,35,tr.mute and 'orange' or 'panel2',false,tr.mute)
   button('mixsolo:'..index,'SOLO',cx,fy+137,cw,35,tr.solo and 'green' or 'panel2',false,tr.solo)
  end
  return
 end
 text(gainDb(val),x+6,top+height-74,11,"text",w-45)
 text(measured and "PCM" or "EST",x+17,top+height-96,10,"muted",s<.64 and 46 or 24)
 text(panLabel:sub(5),x+w-36,top+height-74,11,"cyan",33)
 if master then button("mixmasterfx","FX",x+7,top+height-57,w-14,52,"purple")
 else
  button("mixroute:"..index,"ROUTE",x+7,top+35,w-14,27,"cyan")
  button("mixmute:"..index,"M",x+4,top+height-57,math.floor((w-14)/2),52,tr.mute and "orange"or"panel2",false,tr.mute)
  button("mixsolo:"..index,"S",x+10+math.floor((w-14)/2),top+height-57,math.floor((w-14)/2),52,tr.solo and "green"or"panel2",false,tr.solo)
 end
end
-- Pass891: the selected channel is the main working surface, not an
-- isolated +/- routing dialog. Every slider writes the original project
-- mixer values; the host owns gesture undo/automation, never this renderer.
local function mixerSelected(sc)
 local tracks=sc.project and sc.project.tracks or{}
 local idx=math.max(1,math.min(math.floor(tonumber(sc.mixerTrack)or 1),#tracks+1))
 return idx,tracks[idx],idx>#tracks
end
local function mixerSlider(sc,index,field,label,x,y,w)
 local _,tr,master=mixerSelected(sc)
 local b=sc.project and sc.project.buses and sc.project.buses.MASTER or{}
 local target=master and b or tr or{}
 local sends=target.sends or{}
 local value=field=="PAN"and (tonumber(target.pan)or 0)or (tonumber(sends[field:lower()])or 0)
 value=field=="PAN"and math.max(-1,math.min(1,value))or math.max(0,math.min(1,value))
 local n=field=="PAN"and (value+1)*.5 or value
 local displayed=field=="PAN"and (math.abs(value)<.005 and"CENTER"or(value<0 and ("L "..math.floor(-value*100+.5).."%")or ("R "..math.floor(value*100+.5).."%")))or
  (math.floor(value*100+.5).."%")
 text(label,x+9,y,11,"text",w-100)
 text(displayed,x+w-91,y,11,"cyan",80)
 local lineX,lineY,lineW=x+13,y+29,w-26
 rect(lineX,lineY,lineW,7,"shadow",3,"stroke")
 local base=field=="PAN" and .5 or 0
 if n~=base then rect(lineX+lineW*math.min(n,base),lineY,lineW*math.abs(n-base),7,"cyan",3)end
 if field=="PAN"then rect(lineX+lineW*.5-1,lineY-3,2,13,"muted",1)end
 rect(lineX+lineW*n-5,lineY-6,11,19,"text",4,"stroke")
 hits[#hits+1]={id="mixslider:"..index..":"..field,x=lineX,y=y+17,w=lineW,h=26,
  kind="mixer-slider",field=field,index=index,sliderX=lineX,sliderW=lineW,strictTouch=true}
end
local function mixerInspector(sc,x,y,w,h,layout)
 if not sc.project then return end
 local idx,tr,master=mixerSelected(sc)
 local compact=layout=="landscape";local phone=layout=="portrait"
 local opts=compact and {nav=28,level=58,slider={72,111,150},bus=191,preview=226,tools=241,auto=269}or
  (phone and {nav=43,level=96,slider={114,181,248},bus=327,preview=381,tools=412,auto=464}or
  {nav=36,level=78,slider={101,147,193},bus=245,preview=285,tools=315,auto=357})
 local target=master and (sc.project.buses and sc.project.buses.MASTER)or tr
 local name=master and "MASTER" or tostring(tr and tr.name or("TRACK "..idx))
 local bus=master and "STEREO OUTPUT"or tostring(tr and tr.bus or"MASTER")
 local fx=target and target.effects or{}
 premiumPanel(x,y,w,h,master and"purple"or"cyan")
 text(master and "MASTER BUS" or "CHANNEL "..idx,x+13,y+8,compact and 10 or 12,"muted",w-146)
 if tr and tr.mute then text("MUTE",x+w-113,y+8,11,"orange",50) end
 if tr and tr.solo then text("SOLO",x+w-60,y+8,11,"green",49) end
 local nw=compact and 33 or(phone and 40 or 38)
 button("mixselectprev","‹",x+12,y+opts.nav,nw,compact and 27 or(phone and 39 or 32),nil,idx<=1)
 text(name,x+nw+19,y+opts.nav+(compact and 6 or 8),compact and 12 or(phone and 16 or 17),"text",w-2*nw-42)
 button("mixselectnext","›",x+w-nw-12,y+opts.nav,nw,compact and 27 or(phone and 39 or 32),nil,idx>=#(sc.project.tracks or{})+1)
 text("FADER  "..gainDb(tonumber(target and target.volume) or (master and 1 or .82)),x+15,y+opts.level,compact and 10 or(phone and 14 or 12),"green",w-30)
 mixerSlider(sc,idx,"PAN","STEREO PAN",x+5,y+opts.slider[1],w-10)
 mixerSlider(sc,idx,"REVERB","REVERB SEND",x+5,y+opts.slider[2],w-10)
 mixerSlider(sc,idx,"DELAY","DELAY SEND",x+5,y+opts.slider[3],w-10)
 local busY=y+opts.bus
 text(master and"OUTPUT"or"ROUTE TO",x+15,busY+8,compact and 10 or 12,"muted",compact and 62 or 100)
 if master then text(bus,x+(compact and 90 or 111),busY+8,compact and 11 or 12,"cyan",w-(compact and 103 or 122))
 else
  local bx=x+(compact and 75 or 117)
  button("mixbusprev","‹",bx,busY,compact and 26 or 34,compact and 27 or 33)
  text(bus,bx+(compact and 33 or 40),busY+7,compact and 11 or 12,"cyan",w-(compact and 148 or 207))
  button("mixbusnext","›",x+w-(compact and 40 or 47),busY,compact and 28 or 35,compact and 27 or 33)
 end
 local names={};for i=1,math.min(2,#fx)do local q=fx[i];names[#names+1]=(q.enabled==false and"[OFF] "or"")..tostring(q.type or"FX"):upper()end
 local overview=#fx==0 and"NO INSERT FX"or(table.concat(names," · ")..(#fx>2 and(" +"..(#fx-2))or""))
 text("INSERTS: "..overview,x+15,y+opts.preview,compact and 9 or 11,"muted",w-(compact and 125 or 141))
 button('mixgotoeq431',master and'MASTER EQ' or 'EDIT EQ',x+w-(compact and 104 or 115),y+opts.preview-6,compact and 94 or 105,compact and 25 or 28,'cyan')
 local actionY=y+opts.tools;local half=math.floor((w-33)/2)
 button("mixopenfx","FX / AUTOMATION",x+12,actionY,half,compact and 26 or(phone and 43 or 33),"purple")
 button("mixrouteopen",master and"MASTER FX"or"ROUTING / GROUPS",x+21+half,actionY,half,compact and 26 or(phone and 43 or 33),"panel2")
 local mode=(sc.project.automationSettings or{}).mode or"READ"
 local autoY=y+opts.auto
 button("mixautomode","AUTO "..tostring(mode),x+12,autoY,half,compact and 21 or(phone and 35 or 29),"panel2")
 button("mixautorec",sc.automationRecording and"STOP AUTO"or"RECORD AUTO",x+21+half,autoY,half,compact and 21 or(phone and 35 or 29),sc.automationRecording and"orange"or"panel2")
end
local function mixer(sc)
 local view=U.desktopMixerView(sc)
 if view then
  U.editHeader(sc,'MIXER',view,'proworkfocus')
  local p=sc.project;local tracks=p.tracks or{};local span=6
  local first=math.max(1,math.min(tonumber(sc.approvedMixerFirst)or 1,math.max(1,#tracks-span+1)))
  local visible=math.max(0,math.min(span,#tracks-first+1));local slots=visible+1
  local top=39;local height=H-top-(view=='collapsed' and 44 or 4)
  local left,bankW,gap=182,1007,6
  local stripW=math.min(238,(bankW-(slots-1)*gap)/slots)
  local stripX=left+(bankW-slots*stripW-(slots-1)*gap)/2
  for slot=1,visible do mixerStrip(sc,first+slot-1,stripX+(slot-1)*(stripW+gap),stripW,top,height,true)end
  mixerStrip(sc,#tracks+1,stripX+visible*(stripW+gap),stripW,top,height,true)
  premiumPanel(9,top,164,height,'cyan')
  local idx,selected,master=mixerSelected(sc)
  text(master and 'MASTER BUS' or 'CHANNEL '..idx,19,top+12,12,'cyan',145)
  text(master and 'MASTER' or tostring(selected and selected.name or 'CHANNEL'),19,top+36,16,'text',145)
  button('mixchannel','CHANNEL EDITOR',16,top+67,149,36,'panel2')
  button('mixsnapshots','A/B SNAPSHOTS',16,top+111,149,36,'panel2')
  local auto=(p.automationSettings or{}).mode or 'READ'
  button('mixautomode','AUTO '..auto,16,top+163,149,35,'panel2')
  button('mixautorec',sc.automationRecording and 'STOP AUTO' or 'RECORD AUTO',16,top+204,149,35,sc.automationRecording and 'orange' or 'panel2')
  button('proctx1030:MELODY','TO PIANO',16,top+257,149,35,'panel2',master)
  button('proctx1030:FX','TO FX',16,top+298,149,35,'panel2')
  button('proctx1030:SAMPLER','SOUNDS',16,top+339,149,35,'panel2',master)
  if #tracks>span then
   text('TRACKS '..first..'–'..(first+visible-1)..' / '..#tracks,19,top+397,12,'muted',145)
   button('mixpageprev','‹',16,top+422,72,35,'panel2',first==1)
   button('mixpagenext','›',93,top+422,72,35,'panel2',first+visible-1>=#tracks)
  elseif visible==0 then button('addtrack','+ ADD TRACK',16,top+398,149,35,'cyan')end
  local measured=U.hasMeterTrace(sc)
  text(measured and 'PCM RMS / PEAK' or 'ACTIVITY ESTIMATE',19,top+height-49,11,'muted',145)
  text('FADER SCALE / dB',19,top+height-28,10,'muted',145)
  return
 end
 shell('MIXER & FX',sc.project,false,sc)
 if not sc.project then return end
 button('proworkfocus','FULL FADER BANK',960,160,201,30,'cyan')
 local tracks=sc.project.tracks or{}
 local span=4
 local first=math.max(1,math.min(tonumber(sc.approvedMixerFirst)or 1,math.max(1,#tracks-span+1)))
 local measured=U.hasMeterTrace(sc)
 text(measured and "CHANNELS / PCM RMS + PEAK" or "CHANNELS / ACTIVITY ESTIMATE",39,175,12,"muted",490)
 button('proctx1030:MELODY','TO PIANO',557,160,119,30,'panel2')
 button('proctx1030:FX','TO FX',682,160,111,30,'panel2')
 button('proctx1030:SAMPLER','SOUNDS',799,160,111,30,'panel2')
 -- Reflow a short project rather than drawing empty, nonfunctional strips.
 -- Page boundaries and the master selection remain identical to Pass1033.
 local visible=math.max(0,math.min(span,#tracks-first+1))
 local slots=visible+1;local gap=8;local bankW=704
 local stripW=math.min(202,(bankW-gap*(slots-1))/slots)
 local startX=39+(bankW-(slots*stripW+gap*(slots-1)))/2
 for slot=1,visible do
  mixerStrip(sc,first+slot-1,startX+(slot-1)*(stripW+gap),stripW,198,424)
 end
 mixerStrip(sc,#tracks+1,startX+visible*(stripW+gap),stripW,198,424)
 if visible==0 then
  text('NO SOURCE TRACKS YET',45,251,16,'text',202)
  button('addtrack','+ ADD TRACK',45,288,204,38,'cyan')
 end
 mixerInspector(sc,755,198,401,424,"desktop")
 if #tracks>span then
  button("mixpageprev","‹ PREV",39,629,122,30,nil,first==1)
  text(first.."–"..math.min(#tracks,first+span-1).." / "..#tracks,175,635,12,"muted",90)
  button("mixpagenext","NEXT ›",286,629,122,30,nil,first+span-1>=#tracks)
 end
 button("mixsnapshots","MIX SNAPSHOTS / A-B",477,629,264,30,"panel2")
end
local function mobileMixer(sc)
 mobileHeader(sc.approvedMixerPhoneDetail and 'Selected Channel'or 'Mixer & FX',sc,false)
 if not sc.project then mobileFooter(3);return end
 if sc.proMixFocus then
  button('proworkfocus','CHANNEL VIEW',15,99,161,46,'cyan')
  button('mixsnapshots','A/B SNAPSHOTS',184,99,160,46,'panel2')
  local tracks=sc.project.tracks or{};local span=2
  local first=math.max(1,math.min(tonumber(sc.approvedMixerFirst)or 1,math.max(1,#tracks-span+1)))
  for slot=1,span do local i=first+slot-1
   if tracks[i] then mixerStrip(sc,i,14+(slot-1)*117,108,149,413)end
  end
  mixerStrip(sc,#tracks+1,248,108,149,413)
  if #tracks>2 then
   button('mixpageprev','‹ TRACKS',14,570,110,36,'panel2',first==1)
   text(first..'–'..math.min(#tracks,first+1)..' / '..#tracks,137,579,12,'muted',79)
   button('mixpagenext','TRACKS ›',231,570,113,36,'panel2',first+1>=#tracks)
  end
  button('mixchannel','EDIT SELECTED CHANNEL',15,611,330,40,'purple')
  mobileFooter(3);return
 end
 if not sc.approvedMixerPhoneDetail then
  button('mixsnapshots','A/B SNAPSHOTS',12,99,178,46,'panel2')
  button('proworkfocus','FADER FOCUS',198,99,150,46,'cyan')
 end
 local tracks=sc.project.tracks or{}
 if sc.approvedMixerPhoneDetail then
  button("mixstrips","‹ CHANNEL STRIPS",12,99,171,44,"panel2")
  button("mixsnapshots","A/B SNAPSHOTS",191,99,157,44,"panel2")
  mixerInspector(sc,12,145,336,513,"portrait")
 else
  local first=math.max(1,math.min(tonumber(sc.approvedMixerFirst)or 1,math.max(1,#tracks-1)))
  for slot=1,2 do local i=first+slot-1
   if tracks[i]then mixerStrip(sc,i,12+(slot-1)*116,108,148,382)end
  end
  mixerStrip(sc,#tracks+1,244,108,148,382)
  if #tracks>2 then
   button("mixpageprev","‹ PREV",22,545,110,43,nil,first==1)
   text(first.."–"..math.min(#tracks,first+1).." / "..#tracks,143,557,12,"muted",76)
   button("mixpagenext","NEXT ›",228,545,110,43,nil,first+1>=#tracks)
  end
  button("mixchannel","SELECTED CHANNEL / PAN / SENDS / FX",17,603,326,48,"cyan")
 end
 mobileFooter(3)
end
-- A click on the approved Master FX list opens a native-resolution editor
-- using the same panel/modal vocabulary; no 160x144 FX fall-through.
local function mixerDialog(sc)
 local fx=tostring(sc.approvedMixerEffect or "")
 local fields={
  compressor={{"COMP THRESH","COMP THRESH"},{"COMP RATIO","COMP RATIO"}},
  eq={{"LOW EQ","LOW EQ"},{"MID EQ","MID EQ"},{"HIGH EQ","HIGH EQ"}},
  reverb={{"REVERB","REVERB"}}, delay={{"DELAY","DELAY"}},
  limiter={{"LIMITER","LIMITER"}}
 }
 local items=fields[fx]
 if not items then return end
 premiumPanel(327,179,551,362,"purple")
 text("MASTER FX / "..fx:upper(),348,199,23,"text")
 button("mixfxclose","×",819,200,33,33)
 local master=(sc.project and sc.project.master) or{}
 local b=(sc.project and sc.project.buses and sc.project.buses.MASTER)or{}
 local eq=master.eq or{};local comp=master.compressor or{};local lim=master.limiter or{}
 local values={
  ["COMP THRESH"]=string.format("%.1f dB",comp.threshold or -8),
  ["COMP RATIO"]=string.format("%.2f : 1",comp.ratio or 2),
  ["LOW EQ"]=string.format("%+.1f dB",eq.low or 0),
  ["MID EQ"]=string.format("%+.1f dB",eq.mid or 0),
  ["HIGH EQ"]=string.format("%+.1f dB",eq.high or 0),
  ["REVERB"]=string.format("%.0f %%",((b.sends or{}).reverb or 0)*100),
  ["DELAY"]=string.format("%.0f %%",((b.sends or{}).delay or 0)*100),
  ["LIMITER"]=string.format("%.2f",lim.ceiling or .92),
 }
 for i,entry in ipairs(items)do
  local yy=261+(i-1)*68
  text(entry[1],348,yy+11,16,"text")
  button("mixfxadjust:"..entry[2]..":-", "−",602,yy,42,39)
  text(values[entry[2]],652,yy+10,14,"muted",104)
  button("mixfxadjust:"..entry[2]..":+", "+",792,yy,45,39)
 end
end
-- Pass184: professional per-track routing surface.  This exposes routing that
-- already exists in the project graph instead of creating a second mixer model.
-- Track output, pan and sends remain live-linked to the same channel everywhere.
function U.mixerRouteDialog(sc,phone)
 local tracks=(sc.project and sc.project.tracks)or{}
 local idx=math.floor(tonumber(sc.approvedMixerRoute)or 0)
 local tr=tracks[idx]
 if not tr then sc.approvedMixerRoute=nil;return end
 tr.sends=tr.sends or{reverb=0,delay=0}
 local x,y,w,h=phone and 9 or 309,phone and 145 or 132,phone and 342 or 582,phone and 456 or 450
 hits={};premiumPanel(x,y,w,h,"cyan")
 text("TRACK ROUTING",x+18,y+18,phone and 20 or 24,"text",w-78)
 text(tostring(tr.name or("Track "..idx)),x+18,y+50,phone and 13 or 15,"cyan",w-78)
 button("mixrouteclose","×",x+w-57,y+15,40,40)
 local function row(label,value,yy,field)
  text(label,x+18,yy+10,phone and 13 or 15,"muted",phone and 113 or 160)
  button("mixrouteadjust:"..field..":-","−",x+(phone and 135 or 205),yy,40,39)
  control(nil,value,x+(phone and 182 or 254),yy,phone and 92 or 184,39)
  button("mixrouteadjust:"..field..":+","+",x+w-58,yy,40,39)
 end
 row("OUTPUT BUS",tostring(tr.bus or"MASTER"),y+92,"BUS")
 row("PAN",string.format("%+.2f",tonumber(tr.pan)or 0),y+145,"PAN")
 row("REVERB SEND",string.format("%.0f%%",(tonumber(tr.sends.reverb)or 0)*100),y+198,"REVERB")
 row("DELAY SEND",string.format("%.0f%%",(tonumber(tr.sends.delay)or 0)*100),y+251,"DELAY")
 local groupName="NONE";for _,g in ipairs((sc.project and sc.project.trackGroups)or{})do if g.id==tr.groupId then groupName=g.name or"GROUP";break end end
 text("TRACK GROUP",x+18,y+314,phone and 12 or 14,"muted",phone and 100 or 130)
 button("mixroutegroupnext",groupName,x+(phone and 119 or 154),y+304,phone and 101 or 180,39,"panel2")
 button("mixroutenewgroup","+ GROUP",x+(phone and 226 or 344),y+304,phone and 98 or 220,39,"cyan")
 button("mixroutenewbus","+ NEW AUX BUS",x+18,y+353,phone and 145 or 250,42,"panel2")
 button("mixroutefx","TRACK FX / AUTO",x+(phone and 174 or 286),y+353,phone and 150 or 278,42,"purple")
 text("Groups route many tracks through one bus • same graph in Arrange, FX and Export",x+18,y+407,phone and 10 or 12,"muted",w-36)
end
-- PASS1046: Task-first discovery with a direct command-search entry and
-- project-preserving navigation. The 20 routes are still the original actions.
U._studioTab={grid="BEAT",pads="PADS",synth="SYNTH",sampler="SAMPLER",["advnav:5"]="MELODY",["advnav:7"]="ARRANGE",mixernav="MIXER",["advnav:9"]="FX",["advnav:10"]="MASTER",["advnav:11"]="LIGHTSHOW",["advnav:12"]="PERFORM",ai="AI",mybeats="MY BEATS",projectnav="PROJECT",settings="SETTINGS"}
local function workspaceMenu(sc,wide)
 local compact=wide or s<.76
 local x0=wide and 18 or 40
 local y0=wide and 7 or 78
 local width=wide and 808 or 1120
 local height=wide and 376 or 570
 if not wide then
  color("shadow",.80);G.rectangle("fill",px(0),py(66),scale(W),scale(H-66))
 end
 rect(x0,y0,width,height,"top",7,"stroke")
 text("Workspaces",x0+18,y0+(wide and 15 or 18),wide and 21 or 26,"text",255)
 if not wide then text(sc.project and U.projectName(sc.project) or "Choose a starting point",x0+19,y0+56,14,"muted",550) end
 button("workspacetools","Find command",x0+width-260,y0+12,192,wide and 39 or 46,"cyan",not sc.project)
 button("menuclose","×",x0+width-57,y0+12,43,wide and 39 or 46,"panel3")
 local colW=(width-26)/4
 for col,group in ipairs(WORKSPACE_GROUPS)do
  local xx=x0+13+(col-1)*colW
  local yy=y0+(wide and 60 or 94)
  text(group.name,xx+6,yy,wide and 12 or 15,"aqua",colW-12)
  for row,item in ipairs(group.items)do
   local rh=wide and 51 or 79
   local ry=yy+(wide and 24 or 32)+(row-1)*(rh+(wide and 6 or 8))
   local meta=WORKSPACE_META[item[1]]
   local active=U._studioTab[item[1]]==sc.approvedTab and sc.approvedTab~=nil
   rect(xx+3,ry,colW-7,rh,active and "panel3" or "panel",4,active and "aqua" or "stroke")
   rect(xx+4,ry+6,3,rh-12,meta[3],1)
   local indent=compact and 15 or 91
   if not compact then workspacePreview(meta[1],xx+14,ry+12,66,54) end
   local avail=colW-indent-13
   text(item[2],xx+indent,ry+(wide and 7 or 14),wide and 14 or 16,"text",avail)
   text(meta[2],xx+indent,ry+(wide and 28 or 42),wide and 11 or 13,"muted",avail)
   hits[#hits+1]={id=item[1],x=xx+3,y=ry,w=colW-7,h=rh,strictTouch=true}
  end
 end
end

-- PASS1047: This page is local storage, not an unsupported account service.
local function settingsRows(sc)
 local st=sc.settings or{}
 return {{"UI Scale",tostring(st.uiScale or 1),4},{"Grid Contrast",tostring(st.gridContrast or 1),5},
  {"Animation",tostring(st.animationAmount or 1),6},{"Reduced Motion",st.reducedMotion and"ON"or"OFF",7},
  {"Track Colours",tostring(st.trackColorIntensity or 1),8},{"Touch Sensitivity",tostring(st.touchSensitivity or 1),9}}
end
function U.settingsGroupHint(sc)
 local input=sc.game and sc.game.input
 local bindings=input and input.padBindings
 local key
 for button,action in pairs(bindings or {})do
  if action=="select" and type(button)=="string" and (not key or button<key)then key=button end
 end
 local names={leftshoulder="Left shoulder",rightshoulder="Right shoulder",leftstick="Left stick",rightstick="Right stick",dpup="D-pad up",dpdown="D-pad down",dpleft="D-pad left",dpright="D-pad right"}
 local label=key and (names[key] or key:sub(1,1):upper()..key:sub(2)) or "Select"
 return "Next settings tab  ·  "..label
end
local function settings(sc)
 shell("",sc.project,false,sc);sidebar("settings")
 -- Leave the transport through y=170 unobstructed. Match the tab and
 -- control edges to a common 18px inset in the desktop panel.
 local x,y,w,h=230,180,852,460
 local left,right=x+18,x+w-18
 local gap=12
 local tabWidth=(right-left-3*gap)/4
 text("Settings",left,130,28,"text",210)
 premiumPanel(x,y,w,h,"cyan")
 text(U.settingsGroupHint(sc),right-344,y+63,13,"muted",344)
 local tab=math.max(1,math.min(4,tonumber(sc.approvedSettingsTab)or 1))
 for i,v in ipairs({"Audio","MIDI","Appearance","Local Data"})do
  button("settingstab:"..i,v,left+(i-1)*(tabWidth+gap),y+16,tabWidth,40,tab==i and"purple"or"panel2")
 end
 local st=sc.settings or{}
 if tab==1 then
  for i,label in ipairs({"Output Device","Sample Rate","Buffer Size"})do
   local top=y+87+(i-1)*77
   text(label,left,top,16,"muted")
   control(nil,i==1 and"Default (System) - controlled by host"or"Host managed",left,top+24,right-left,38,nil,true)
  end
  for i,v in ipairs({{"Metronome",sc.project and sc.project.metronome and sc.project.metronome.enabled},{"Count-In",st.countIn},{"Auto Save",st.autoSave}})do
   local top=y+h-18-36-(3-i)*42
   text(v[1],left,top+7,16,"text")
   button("setting:"..i,v[2]and"ON"or"OFF",right-115,top,115,36,v[2]and"purple"or"panel2",i==1 and not sc.project)
  end
 elseif tab==3 then
  for i,row in ipairs(settingsRows(sc))do
   local top=y+87+(i-1)*55
   text(row[1],left,top+9,17,"text",490)
   button("setting:"..row[3],row[2],right-180,top,180,39,"panel2")
  end
 elseif tab==2 then
  text("MIDI DEVICE ACCESS",left,y+87,22,"text")
  paragraph("The current game host does not provide a MIDI device connection to Poke DAW. External MIDI input is unavailable.",left,313,16,"muted",795,26,4)
  text("Pad Sensitivity",258,450,17,"text")
  button("setting:10",tostring(st.padSensitivity or 1),879,442,180,40,"panel2")
  text("Haptic Feedback",258,512,17,"text")
  button("setting:11",st.hapticFeedback and"ON"or"OFF",879,504,180,40,"panel2")
 else
  text("LOCAL PROJECTS / NO CLOUD ACCOUNT",left,y+87,21,"text")
  paragraph("Poke DAW projects and My Beats are stored locally. No account service or cloud sign-in is connected in this build.",left,313,16,"muted",795,26,4)
  button("projectnav","Project / Export",260,451,353,48,"purple")
  button("mybeats","Open My Beats",636,451,353,48,"panel2")
 end
end
-- Pass103: one native modal, same desktop/portrait page, for existing portable projects.
-- It lists the mod-owned export/import folders; it is not an OS or Android picker.
local function projectImportDialog(sc,phone)
 local m=sc.projectImportModal or{};local rows=m.files or{};local n=#rows
 local x,y,w,h=phone and 9 or 307,phone and 175 or 154,phone and 342 or 586,phone and 380 or 390
 rect(x,y,w,h,"panel",11,"stroke")
 text("Import Project or MIDI",x+19,y+19,phone and 20 or 25,"text",w-38)
 text("OWNED EXPORTS / IMPORTS",x+19,y+61,phone and 12 or 15,"muted",w-38)
 local first=math.max(1,math.min(m.first or 1,math.max(1,n-3)))
 if n==0 then
  text("NO PROJECT OR MIDI FILES FOUND",x+19,y+116,phone and 15 or 19,"muted",w-38)
  text("Place a .prbeat, .mid or .midi file",x+19,y+150,phone and 12 or 15,"muted",w-38)
  text("in imports/PokeRaveProjects.",x+19,y+174,phone and 12 or 15,"muted",w-38)
 else
  for slot=1,3 do
   local i=first+slot-1;local row=rows[i]
   if row then
    local label=tostring(row.title or row.path or"PROJECT")
    button("project_import_select:"..i,(i==m.selected and "SELECTED  " or "")..label,x+17,y+91+(slot-1)*56,w-34,47,i==m.selected and "purple"or"panel2")
   end
  end
 end
 local info=m.preview
 if info then
  text(info.kind=="midi" and string.format("%d NOTES / %d OTHER MESSAGES",info.notes or 0,info.unsupported or 0) or tostring(info.title or"PROJECT"),x+19,y+267,phone and 12 or 15,"muted",w-38)
 elseif n>0 then text("SELECT A PROJECT",x+19,y+267,phone and 12 or 15,"muted",w-38)end
 button("project_import_prev","Previous",x+18,y+h-80,phone and 80 or 113,36,nil,first==1)
 button("project_import_next","Next",x+(phone and 107 or 139),y+h-80,phone and 73 or 110,36,nil,first+2>=n)
 button("project_import_cancel","Cancel",x+18,y+h-40,phone and 133 or 253,37)
 button("project_import_confirm","Import Copy",x+(phone and 165 or 279),y+h-40,phone and 158 or 287,37,"purple",n==0 or not m.selected)
end
-- Pass895: make the legacy buffered WAV/stem limit readable INSIDE the dialog.
-- The underlying detailed error stays in sc.status for diagnostics; the modal
-- uses a concise, non-ellipsized summary on desktop and portrait screens.
function U.exportLegacyStorageWarning(e,phone)
 local raw=tostring(e and e.error or "")
 if not raw:find("legacy buffered filesystem",1,true) and not raw:find("No verified true-streaming WAV destination",1,true) then return false end
 local requested,limit=raw:match("needs%s+([%d%.]+)%s+MB.-safe%s+([%d%.]+)%s+MB")
 local x=phone and 28 or 328
 local y=phone and 391 or 350
 local w=phone and 304 or 530
 rect(x,y,w,phone and 101 or 132,"panel2",7,"stroke")
 text("EXPORT BLOCKED / STORAGE LIMIT",x+10,y+8,phone and 13 or 17,"orange",w-20)
 if requested and limit then
  text("WAV requires "..requested.." MB; limit "..limit.." MB",x+10,y+32,phone and 12 or 15,"text",w-20)
 else
  text("Full-song WAV/stems exceed this host limit",x+10,y+32,phone and 12 or 15,"text",w-20)
 end
 text("Earlier exports are unchanged",x+10,y+53,phone and 12 or 15,"text",w-20)
 if e and(e.format=="WAV"or e.format=="STEMS")then
  button("export_parts_toggle","USE SAFE PARTS / ASSEMBLY REQUIRED",x+9,y+75,w-18,phone and 24 or 34,"cyan")
 else text("Use a shorter selection or streaming storage",x+10,y+74,phone and 12 or 15,"muted",w-20)end
 return true
end
function U.collectionSummary(e)
 local q=e.collectPlan
 if not q then return "Collects project, lighting and referenced user media."end
 if #q.missing>0 then return "Missing "..#q.missing.." media: "..tostring(q.missing[1]):match("[^/]+$") end
 return string.format("%d user assets / %.2f MiB media / %.2f MiB encoded plus project data. Large collections use verified parts.",q.assets,q.bytes/1048576,q.encodedBytes/1048576)
end
local function exportDialog(sc)
 local e=sc.exportModal or{}
 -- Pass925: the real high-resolution HUD must agree with the legacy
 -- single-action export state.  Never paint stale format/options controls
 -- over a running render, even if those controls have been input-disabled.
 if e.job then
  rect(298,142,604,407,"panel",12,"stroke")
  local progress=math.max(0,math.min(1,tonumber(e.progress)or 0))
  text("EXPORT IN PROGRESS",327,165,26,"text",535)
  text(tostring(e.format or"AUDIO").." / "..tostring(e.job.stageLabel or"RENDERING"),328,250,19,"cyan",527)
  rect(327,318,546,35,"panel2",7,"stroke")
  if progress>0 then rect(331,322,538*progress,27,"cyan",5) end
  text(string.format("%d%% COMPLETE",math.floor(progress*100+.5)),328,366,18,"text",522)
  text("Editing controls are locked during the export.",328,414,14,"muted",533)
  button("export_cancel","Cancel Export",423,473,355,60,"purple")
  return
 end
 rect(298,142,604,407,"panel",12,"stroke")
 text("Export Beat",327,166,28,"text");text("Format",328,221,15,"muted")
 button("export_project","PROJECT",328,246,124,45,e.format=="PROJECT"and"purple"or"panel2")
 button("export_wav","WAV",462,246,124,45,e.format=="WAV"and"purple"or"panel2")
 button("export_stems","STEMS",596,246,124,45,e.format=="STEMS"and"purple"or"panel2")
 button("export_midi","MIDI",730,246,128,45,e.format=="MIDI"and"purple"or"panel2")
 local audio=e.format=="WAV"or e.format=="STEMS";text("Effects Tail  "..tostring(e.effectTail or 2).." sec",328,312,16,audio and"muted"or"stroke")
 button("export_tail_minus","−",586,305,38,34,nil,not audio);button("export_tail_plus","+",630,305,38,34,nil,not audio);button("export_rate",string.format("%.1f KHZ",(e.sampleRate or 44100)/1000),676,305,84,34,audio and"cyan"or"panel2",not audio);button("export_depth",tostring(e.bitDepth or 16).."-BIT",768,305,90,34,audio and"cyan"or"panel2",not audio)
 if U.exportLegacyStorageWarning(e,false)then
  -- No controls are masked: changing format clears the warning, then restores
  -- the regular stem selection and audio options on the next frame.
 elseif e.format=="STEMS"then
  local rows=e.stemTargets or{};local idx=math.max(1,math.min(e.stemIndex or 1,math.max(1,#rows)));local q=rows[idx];local selected=e.stemSelected or{};local count=0;for _,r in ipairs(rows)do if selected[r.key]then count=count+1 end end
  button("export_daw_toggle",e.dawDelivery and "DAW folder: ON" or "DAW folder",684,340,173,25,e.dawDelivery and"cyan"or"panel2");text("Stem Selection  "..count.." / "..#rows,328,348,14,"muted")
  button("export_stem_prev","‹",328,369,42,37,nil,#rows==0);control(nil,q and(string.upper(q.kind).."  /  "..tostring(q.name))or"NO STEMS",380,369,348,37);button("export_stem_next","›",738,369,42,37,nil,#rows==0)
  button("export_stem_toggle",q and((selected[q.key]and"✓ INCLUDE  "or"○ EXCLUDE  ")..tostring(q.name))or"NO STEMS",328,414,452,36, q and selected[q.key]and"cyan"or"panel2",not q)
  text("Stem Mode",328,460,13,"muted");button("export_stem_mode_prev","‹",430,452,38,34);control(nil,tostring(e.stemMode or"PROCESSED"),476,452,180,34);button("export_stem_mode_next","›",664,452,38,34)
  button("export_parts_toggle",e.multipartExport and"PARTS: ON"or"PARTS: OFF",712,452,145,34,e.multipartExport and"cyan"or"panel2")
 else
  local desc=e.format=="PROJECT"and U.collectionSummary(e)or(e.format=="MIDI"and"Standard MIDI file with project tempo/meter map, editable notes, drum triggers and expression data."or(string.format("%d-bit / %.1f kHz PCM stereo master using the normal mixer, effects and master chain.",e.bitDepth or 16,(e.sampleRate or 44100)/1000)))
  text(desc,328,374,14,"muted",530)
  if e.format=="MIDI" then button("export_expression",e.expressive and "EXPRESSION: MPE MEMBER CHANNELS" or "EXPRESSION: STANDARD MIDI",328,422,530,39,"cyan") end
  if e.format=="WAV"then
   button("export_parts_toggle",e.multipartExport and"SAFE WAV PARTS: ON"or"SAFE WAV PARTS: OFF",328,426,270,41,e.multipartExport and"cyan"or"panel2")
   text("Parts require external assembly; no single WAV yet",608,434,12,"muted",248)
  end
 end
 button("export_cancel","Cancel",328,499,231,43)
 button("export_confirm",e.job and"Exporting..."or(e.format=="STEMS"and(e.dawDelivery and"Export DAW folder"or"Export Stems")or"Export"),579,499,279,43,"purple",e.job~=nil)
end
-- Pass898: export provenance, transfer limitation and assembly requirement
-- remain visible after the job's original modal closes. This is a READ-ONLY
-- receipt; it never claims that Gen1Recomp's virtual cache is a phone file.
function U.exportReceiptDialog(sc,phone)
 local r=sc.lastExportReceipt or{}
 local x,y,w,h=phone and 17 or 320,phone and 177 or 170,phone and 326 or 560,phone and 380 or 358
 rect(x,y,w,h,"panel",11,"stroke")
 text("LAST EXPORT RECEIPT",x+18,y+17,phone and 19 or 23,"text",w-36)
 local fmt=tostring(r.format or"UNKNOWN"):upper()
 local storage=tostring(r.storage or"UNKNOWN")
 text(fmt.."  /  "..storage,x+18,y+57,phone and 14 or 17,"cyan",w-36)
 if storage~="FILE"then
  rect(x+14,y+91,w-28,phone and 100 or 95,"panel2",7,"stroke")
  local location=storage=="SANDBOX"and"HOST SANDBOX / TRANSFER NOT VERIFIED"or(storage=="MIXED"and"FILES AND CACHE / CHECK BOTH LOCATIONS"or"CACHE ONLY / TRANSFER NOT VERIFIED")
  text(location,x+24,y+105,phone and 12 or 15,"orange",w-47)
  text("The game does not guarantee that your",x+24,y+130,phone and 11 or 14,"text",w-46)
  text("phone or PC can retrieve these files.",x+24,y+151,phone and 11 or 14,"text",w-46)
 else
  text("FILE PATH REPORTED BY GAME",x+18,y+104,phone and 12 or 15,"green",w-36)
  text("Verify access in your host's export folder.",x+18,y+131,phone and 11 or 13,"muted",w-36)
 end
 local yy=y+(fmt=="STEMS"and 225 or 203)
 if fmt=="STEMS"then
  local state=tostring(r.batchStatus or"UNVERIFIED")
  local line=state=="VERIFIED"and"BATCH VERIFIED / TRANSFER UNPROVEN"or(state=="INCOMPLETE"and"INCOMPLETE STEM SET / NOT DELIVERABLE"or"STEM BATCH NOT VERIFIED")
  -- Keep the batch status BELOW the host warning panel (ends at y+186).
  text(line,x+18,y+196,phone and 10 or 12,state=="VERIFIED"and"green"or"orange",w-36)
 end
 if r.multipart then
  if fmt=="STEMS"then
   local selected=tonumber(r.count)or #(r.files or{})
   local parts=0
   for _,stem in ipairs(r.files or{})do parts=parts+math.max(0,tonumber(stem.partCount)or 0)end
   text(string.format("STEMS: %d  /  WAV PARTS: %d",selected,parts),x+18,yy,phone and 13 or 16,"text",w-36)
   text(phone and "PC transfer only; phone download unsupported" or "DESKTOP: run Python recovery tool outside game",x+18,yy+28,phone and 10 or 12,"muted",w-36)
   text(phone and (storage=="SANDBOX"and"Stems are in the host sandbox"or"See file locations on your PC") or "tools/export_pokerave_desktop.py",x+18,yy+47,phone and 10 or 12,"muted",w-36)
  else
   text("SAFE PARTS: "..tostring(r.partCount or #(r.parts or{})).." PARTS",x+18,yy,phone and 13 or 16,"text",w-36)
   text(phone and "PC export requires user-run desktop tool" or "DESKTOP: verified external WAV recovery",x+18,yy+29,phone and 11 or 13,"muted",w-36)
   text(phone and "Host sandbox; no phone download" or "tools/export_pokerave_desktop.py",x+18,yy+49,phone and 11 or 13,"muted",w-36)
  end
 else
  local fileCount=r.count or(r.format=="STEMS"and #(r.files or{})or 1)
  text("FILES: "..tostring(fileCount),x+18,yy,phone and 13 or 16,"text",w-36)
  text(phone and "PC transfer only; no phone download" or "DESKTOP: use tools/export_pokerave_desktop.py",x+18,yy+28,phone and 11 or 13,"muted",w-36)
  local path=tostring(r.path or "")
  if #path>42 then path="..."..path:sub(-39)end
  text((r.batchStatus=="INCOMPLETE"and"FIRST SAVED: "or"PATH: ")..path,x+18,yy+52,phone and 10 or 12,"muted",w-36)
 end
 if r.indexWarning then text("FILE INDEX UPDATE WARNING",x+18,y+h-94,phone and 11 or 13,"orange",w-36)end
 button("exportreceiptclose","CLOSE / RETURN",x+18,y+h-58,w-36,43,"purple")
end
local function keyboardDialog(sc)
 rect(310,174,575,343,"panel",11,"stroke")
 text(sc.keyboardTitle or sc.keyboardLabel or"EDIT TEXT",331,201,22,"text")
 control(nil,tostring(sc.keyboardBuffer or""),331,250,522,56)
 text("Type using your keyboard, then confirm.",331,337,16,"muted")
 button("keyboard_cancel","Cancel",331,432,248,46)
 button("keyboard_done","Done",606,432,247,46,"purple")
end
local function exitDialog(sc)
 local switching=sc.projectSwitchConfirm~=nil
 rect(352,213,496,259,"panel",12,"stroke")
 text(switching and"UNSAVED SONG"or"UNSAVED CHANGES",380,240,23,"text")
 text(switching and"Save edits before switching projects?"or"Save before leaving Poke DAW?",381,289,17,"muted")
 button(switching and"switch_save"or"exit_save",switching and"Save & Switch"or"Save & Exit",380,349,139,51,"purple")
 button(switching and"switch_discard"or"exit_discard",switching and"Discard & Switch"or"Exit No Save",533,349,141,51)
 button(switching and"switch_cancel"or"exit_cancel","Cancel",683,349,137,51)
end
-- Portrait surfaces derive their layout from the approved phone panels (reference
-- 19360.png); unlike the game-space fallback all text is rasterized at host pixels.
-- Do not expand the desktop art into a cramped square viewport.
local MOBILE_W,MOBILE_H=360,740
-- Pass188: phones held sideways are a first-class native layout, never a
-- rejected viewport that exposes the old 160x144 Beat Maker underneath.
-- 844x390 matches the common Android landscape class while still scaling
-- cleanly to smaller/larger compact-wide displays.
local LANDSCAPE_W,LANDSCAPE_H=844,390
local function landscapeViewport(w,h)
 return w and h and w>=580 and h>=300 and w/h>=1.45 and w<1000 and h<600
end
-- Pass1061: a dedicated native 4:3 workstation surface. The 16:9 layout,
-- portrait touch and 844x390 Android landscape surface are untouched.
function U.desktop43Viewport(w,h)
 return w and h and w>=640 and h>=480 and (w<760 or h>=620) and w/h<=1.48 and w/h>=1.13
end
mobileHeader=function(name,sc,transport)
 rect(0,0,360,740,"bg");rect(0,0,360,46,"top")
 rect(0,47,360,51,"top");rect(0,97,360,1,"stroke")
 if transport then
  button("mode","‹",9,52,40,39,"panel2")
  U.screen(55,52,183,39)
  text(sc.project and U.projectName(sc.project) or "Untitled",62,55,10,"lcdInk",171)
  U.dial(U.clockText(sc),62,70,14,"lcdInk",109)
  text(sc.project and sc.project.meter or "4/4",188,70,13,"lcdInk",44)
  if sc.arrangeReturn and sc.project and
   (not sc.arrangeReturn.project or sc.arrangeReturn.project==sc.project)then
   button('returnarrange','SONG',246,52,106,39,'cyan')
  else control(nil,tostring(sc.project and sc.project.bpm or 140).." BPM",246,52,106,39,"panel2")end
 else
  local returning=sc.arrangeReturn and sc.project and
   (not sc.arrangeReturn.project or sc.arrangeReturn.project==sc.project)
  local pocket=sc.project and not returning and (sc.approvedTab=="ARRANGE"or sc.approvedTab=="FX"or sc.approvedTab=="LIGHTSHOW"or sc.approvedTab=="MIXER"or sc.approvedTab=="MASTER")
  if pocket then
   transportButton(sc,"stop","■",263,49,42,40,false)
   transportButton(sc,"play","▶",309,49,42,40,false)
  end
  text(string.upper(tostring(name or sc.approvedTab or"STUDIO")),16,54,18,"text",pocket and 238 or returning and 255 or 312)
  if returning then button('returnarrange','SONG',282,53,69,39,'cyan') end
  if sc.project then
   local note=U.studioStatus(sc.status)
   if pocket then
    U.screen(139,54,116,31)
    U.dial(U.clockText(sc),149,62,15,'lcdInk',98)
    text(note~=""and note or U.projectName(sc.project),16,77,10,"muted",118)
    return
   end
   text(U.projectName(sc.project),18,80,10,"muted",returning and 249 or (note=="" and 217 or 188))
   if not returning then
    if note=="" then text(U.clockText(sc),244,78,12,"aqua",101)
    else text(note,211,80,10,"cyan",134) end
   end
  end
 end
end
local mobileTabs={{"arrangehome","Song","ARRANGE"},{"advnav:5","Piano","MELODY"},{"grid","Drums","BEAT"},{"mixernav","Mix","MIXER"},{"advnav:11","Light FX","LIGHTSHOW"},{"mobilemore","More",nil}}
mobileFooter=function(active)
 rect(0,673,360,67,"top");rect(0,673,360,1,"stroke")
 local tab=U._drawTab or "HOME"
 for i,row in ipairs(mobileTabs) do
  local xx=1+(i-1)*60;local chosen=tab==row[3]
  if chosen then rect(xx,676,58,59,"panel3",3);rect(xx+1,676,56,3,"yellow",0)end
  local icons={"▣","♫","◯","◉","✦","☷"}
  text(icons[i],xx+21,685,18,chosen and"yellow"or"muted")
  text(row[2],xx+(i==5 and 7 or i==3 and 10 or 14),710,11,chosen and"yellow"or"text",51)
  hits[#hits+1]={id=row[1],x=xx,y=676,w=58,h=59,strictTouch=true}
 end
end
-- Use the same approved workstation language; only expose the existing modes,
-- never draw a smaller 160x144 screen behind a phone action.
local PHONE_WORKSPACES=WORKSPACE_CHOICES
-- PASS1045: The original centered action button occupied the same pixels as its
-- secondary description, and the fourth row clipped at the bottom of the modal.
-- This view is source-neutral: selecting a track type is the only authoring act.
local function addTrackDialog(sc,phone)
 local x,y,w,h
 if phone then x,y,w,h=10,94,340,548 else x,y,w,h=333,108,534,460 end
 premiumPanel(x,y,w,h,'purple')
 text('ADD TRACK / NEW SOURCE',x+19,y+16,phone and 17 or 22,'text',w-86)
 button('addtrackclose','×',x+w-55,y+12,40,37,'panel2')
 paragraph('Choose a source. It stays editable and linked to this song; simply opening this menu never creates tracks.',
   x+19,y+56,phone and 11 or 13,'muted',w-38,phone and 18 or 21,3)
 local rows={
  {'addtrack:drums','DRUM / BEAT TRACK','Step sequencer • kick, snare and hats','purple'},
  {'addtrack:synth','SYNTH / KEYS TRACK','Playable instrument • editable Piano Roll notes','cyan'},
  {'addtrack:sample','SAMPLE TRACK','One-shot, loop or user sample • audition first','pink'},
  {'addtrack:audio','AUDIO CLIP TRACK','Audio clips on the song timeline • non-destructive','orange'},
 }
 local rowY=y+(phone and 135 or 130);local rh=phone and 74 or 65;local gap=phone and 9 or 9
 for i,q in ipairs(rows)do
  local yy=rowY+(i-1)*(rh+gap)
  rect(x+18,yy,w-36,rh,'panel2',7,'stroke')
  rect(x+18,yy,4,rh,q[4],2)
  text(q[2],x+31,yy+9,phone and 14 or 16,'text',w-99)
  paragraph(q[3],x+31,yy+32,phone and 10 or 12,'muted',w-91,phone and 16 or 18,2)
  text('›',x+w-61,yy+19,24,q[4],27)
  hits[#hits+1]={id=q[1],x=x+18,y=yy,w=w-36,h=rh,strictTouch=true}
 end
 text('ONE UNDOABLE TRACK CREATION  •  NO BOUNCE OR EXPORT',x+19,y+h-24,
   phone and 9 or 11,'green',w-38)
end

local function mobileWorkspaceMenu(sc)
 hits={};rect(9,77,342,575,"panel",11,"stroke");text("STUDIO VIEWS & TOOLS",28,96,20,"text");button("menuclose","×",291,88,44,44);button("flowcontinue","NEXT: "..flowNextLabel(sc),24,136,312,39,"cyan",not sc.project)
 local pages=math.max(1,math.ceil(#PHONE_WORKSPACES/8));local page=math.max(1,math.min(pages,tonumber(sc.approvedWorkspacePage)or 1))
 for slot=1,8 do
  local item=PHONE_WORKSPACES[(page-1)*8+slot]
  if item then local y=182+(slot-1)*45;local meta=WORKSPACE_META[item[1]]or{"beat","","purple"};premiumPanel(24,y,312,39,meta[3]);workspacePreview(meta[1],30,y+5,54,29);text(item[2],93,y+6,12,"text",198);text("›",316,y+8,14,meta[3]);hits[#hits+1]={id=item[1],x=24,y=y,w=312,h=39,strictTouch=true}end
 end
 text("PAGE "..page.." / "..pages,143,552,13,"muted");button("menuprev","‹ Previous",24,576,149,44,nil,page==1);button("menunext","Next ›",186,576,150,44,nil,page>=pages)
end
local function mobileLanding(sc)
 local p=sc.project
 rect(0,0,360,740,"bg");rect(0,0,360,46,"top")
 rect(0,46,360,1,"stroke")
 text("Poke DAW",16,65,24,"text");U.tile("town",146,54,85,45)
 homeButton("project_new","+ New",242,57,102,43,"purple")
 if p then
  rect(15,114,330,105,"panel",6,"stroke")
  text(U.projectName(p),27,125,16,"text",303)
  text(U.projectReadout(p),27,150,12,"aqua",302)
  text(p.dirty and "Unsaved" or "Saved",27,185,12,p.dirty and "amber" or "mint",83)
  homeButton("workflowmode",p.mode=="advanced" and "Pro mode" or "Beginner",114,173,116,40,"panel3")
  homeButton("project_save","Save",237,173,98,40,"cyan")
  text("PRODUCTION",17,243,12,"muted")
  for i,q in ipairs(U.homeStages)do U.sessionTile(q,15+(i-1)%2*169,269+math.floor((i-1)/2)*70,161,61,true)end
  homeButton("addtrack","+ Add track",15,416,160,47,"purple")
  homeButton("smartcreate","Smart Create",184,416,160,47,"panel3")
  homeButton("ideas","Ideas",15,475,102,44,"panel2")
  homeButton("performhome","Perform",128,475,104,44,"panel2")
  homeButton("advnav:11","Light FX",243,475,102,44,"panel2")
 else
  text("INSTRUMENTS",16,124,12,"muted")
  for i,q in ipairs(U.homeLanes)do
   local x,y=15+(i-1)%2*169,151+math.floor((i-1)/2)*105
   rect(x,y,161,96,"panel2",6,"stroke")
   workspacePreview(q[3],x+9,y+7,143,52)
   text(q[2],x+11,y+66,14,"text",140)
   hits[#hits+1]={id=q[1],x=x,y=y,w=161,h=96,strictTouch=true}
  end
  homeButton("smartcreate","Smart Create",15,369,161,48,"purple")
  homeButton("templates","Templates",184,369,161,48,"panel3")
  text("RECENT",16,438,12,"muted")
  U.recentSessions(sc,15,464,330,1)
 end
 text("STUDIO",16,546,12,"muted")
 homeButton("mode","Instruments",15,572,161,46,"panel2")
 homeButton("sampler","Sound browser",184,572,161,46,"panel2")
 homeButton("mybeats","My Beats",15,628,161,46,"panel2")
 homeButton("settings","Settings",184,628,161,46,"panel2")
 homeButton("workspacemenu","All workspaces",15,684,330,45,"cyan")
end

local function mobileMode(sc)
 mobileHeader("Mode Select",sc,false)
 text("Choose your vibe",105,112,16,"muted")
 local choices={{"grid","GRID","purple"},{"synth","KEYS","cyan"},{"pads","LIVE PADS","orange"},{"advnav:5","PIANO ROLL","pink"}}
 for i,v in ipairs(choices)do
  local xx=19+((i-1)%2)*164;local yy=168+math.floor((i-1)/2)*188
  rect(xx,yy,158,172,"panel",11,"stroke")
  if i==1 then for n=0,11 do rect(xx+18+(n%6)*21,yy+24+math.floor(n/6)*27,15,18,n%3==0 and"purple"or"panel2",2)end
  elseif i==2 then for n=0,6 do rect(xx+14+n*18,yy+44,17,47,"text",1)end
  elseif i==3 then for n=0,11 do rect(xx+16+(n%4)*33,yy+18+math.floor(n/4)*30,28,24,padColors[n+1],3)end
  else text("✦",xx+60,yy+39,42,"purple")end
  text(v[2],xx+19,yy+119,15,"text",130)
  hits[#hits+1]={id=v[1],x=xx,y=yy,w=158,h=172}
 end
 mobileFooter(3)
end
-- Approved phone GRID shows exactly five visible rows, not six. Keep all eight
-- original lanes and every project step reachable by scrolling; never remap an
-- on-screen cell to the wrong underlying sample/step when a page changes.
-- Composition Assist phone layout stays native and touch-first.
local function mobileAI(sc)
 mobileHeader("Composition Assist",sc,false)
 text("Composition Assist",92,103,21,"text")
 text("Describe your beat",17,156,15,"muted")
 control("ai_prompt",sc.approvedAIPrompt~="" and sc.approvedAIPrompt or"Describe your beat...",17,184,326,153)
 button("assist_generate","CREATE EDITABLE STARTER",19,361,324,52,"purple",not sc.approvedAIPrompt or sc.approvedAIPrompt=="")
 text("Try these ideas",18,445,15,"text")
 for i=1,3 do button("ai_idea:"..i,AI_IDEAS[i],18,474+(i-1)*49,323,41,"panel2")end
 text("Rule-based assist • no AI model connected.",20,625,12,"muted",322)
 mobileFooter(3)
end
local function mobileLaneOrder(rows)
 local order,used={},{}
 for _,want in ipairs({"kick","snare","hi-hat","clap","bass"})do
  for i,ln in ipairs(rows)do
   local name=tostring(ln.name or ""):lower():gsub("[_ ]","-")
   if not used[i] and (name==want or (want=="hi-hat"and(name=="hat"or name=="hihat"))) then
    order[#order+1]=i;used[i]=true;break
   end
  end
 end
 for i=1,#rows do if not used[i] then order[#order+1]=i end end
 return order
end
local function mobileGrid(sc)
 mobileHeader("",sc,true)
 text("GRID",17,103,20,"text")
 local rows=sc.approvedGridRows or{}
 local order=mobileLaneOrder(rows)
 local first=math.max(1,math.min(tonumber(sc.approvedMobileLaneFirst) or 1,math.max(1,#order-4)))
 local columns=sc.approvedMobileGridDensity==8 and 8 or 4
 local page=math.max(0,math.floor(tonumber(sc.approvedMobileStepPage) or 0))
 local stepCount=math.max(1,tonumber(sc.approvedGridStepCount) or 16)
 local lastPage=math.floor((stepCount-1)/columns)
 page=math.min(page,lastPage)
 -- Four-step focus is the default for finger accuracy; eight-step overview is
 -- one explicit toggle away. Four-step cells are 54x46 on a 360px phone.
 button("grid_density",columns==4 and "8 STEP VIEW" or "4 STEP VIEW",77,99,117,44)
 button("gridpageprev","‹",199,99,45,44,nil,page==0)
 text(""..(page+1).."/"..(lastPage+1),251,113,12,"muted",44)
 button("gridpagenext","›",296,99,45,44,nil,page>=lastPage)
 for n=1,math.min(columns,stepCount-page*columns)do
  U.drumRuler(sc,page*columns+n,106+(n-1)*(columns==4 and 60 or 29),144,columns==4 and 54 or 24)
 end
 for visible=1,5 do
  local i=order[first+visible-1];local ln=i and rows[i]
  if ln then
   local yy=160+(visible-1)*75
  U.kButtonPet=U.trackPet(ln,i)
   button("lane:"..i,ln.name or "Lane",13,yy,84,46,i==(sc.gridLane or 1) and "purple" or "panel2")
  U.kButtonPet=nil
   for n=1,columns do
    local stepIndex=page*columns+n
    local xx=columns==4 and (106+(n-1)*60) or (106+(n-1)*29)
    local width=columns==4 and 54 or 24
    if stepIndex<=stepCount then
     U.drumCell(sc,ln,i,stepIndex,xx,yy,width,46)
     hits[#hits+1]={id="step:"..i..":"..stepIndex,x=xx,y=yy,w=width,h=46}
    end
   end
  end
 end
 transportButton(sc,"stop","■",14,555,49,46,false)
 transportButton(sc,"play","▶",77,555,78,46,false)
 button("patterns","PATTERNS",163,555,182,46)
 button("gridundo","UNDO",15,611,158,43);button("gridredo","REDO",187,611,158,43)
 mobileFooter(3)
end
-- This function is called by the native-touch router only after a deliberate
-- swipe, so scrolling never doubles as an unintended note edit.
function U.scrollMobileGrid(sc,axis,direction)
 if not(sc and sc._approvedOverlay and sc._approvedOverlay.phone and sc.approvedTab=="BEAT")then return false end
 -- Do not let a native touch, queued pointer or a direct action page the GRID
 -- behind *any* workspace sheet or committing task. The touch router gates
 -- these too; keep this public scrolling entry point equally fail-closed.
 if U.hasBlockingInput(sc) then return false end
 -- Reject a queued swipe from a superseded draw after tab, page or modal changed.
 if sc._approvedOverlay.modalSignature and type(U.modalSignature)=="function"
  and sc._approvedOverlay.modalSignature~=U.modalSignature(sc)then return false end
 direction=tonumber(direction)
 if direction~=1 and direction~=-1 then return false end
 local rows=sc.approvedGridRows or{}
 if axis=="vertical"then
  local last=math.max(1,#mobileLaneOrder(rows)-4)
  sc.approvedMobileLaneFirst=math.max(1,math.min(last,(sc.approvedMobileLaneFirst or 1)+direction))
 elseif axis=="horizontal"then
  local page=U.beatGridPage(sc,true)
  U.setBeatGridPage(sc,true,page+direction)
 else return false end
 return true
end
local function mobileSynth(sc)
 if sc.proSynthFocus and sc.project then
  mobileHeader('SYNTH / KEYS',sc,true)
  rect(14,144,332,459,'panel',8,'stroke')
  text('PLAYABLE OCTAVE / LARGE KEYS',24,159,14,'text',308)
  button('synthprofileprev','‹',23,187,36,35)
  text(tostring(sc.approvedSynth and sc.approvedSynth.preset or 'INIT PATCH'),67,194,13,'cyan',222)
  button('synthprofilenext','›',299,187,36,35)
  for i,q in ipairs({{'CUTOFF',65},{'RESONANCE',180},{'RELEASE',295}})do
   synthKnob(sc,q[1],q[2],279,25)
   text(q[1],q[2]-47,320,10,'muted',96)
  end
  U.synthFocusKeys(17,357,326,192,true,sc)
  button('synthoctaveprev','OCT −',18,558,78,38,'panel2')
  button('synthoctavenext','OCT +',104,558,78,38,'panel2')
  button('synthdesign','DESIGN',190,558,76,38,'purple')
  button('proworkfocus','FULL',274,558,70,38,'cyan')
  transportButton(sc,'record',sc.synthRecording and'REC ON'or'RECORD',15,618,78,42,false)
  transportButton(sc,'play','PLAY',100,618,70,42,false)
  button('takemanager','TAKES',178,618,70,42,'cyan')
  transportButton(sc,'stop','STOP',254,618,91,42,false)
  mobileFooter(3)
  return
 end
 mobileHeader("",sc,true)
 for i,v in ipairs({"SYNTH","DRUMS","BASS"})do
  button("synthcat:"..v,v,13+(i-1)*113,111,106,38,(sc.synthCategory or"SYNTH")==v and"purple"or"panel2")
 end
 rect(14,158,331,366,"panel",9,"stroke")
 button("synthprofileprev","‹",18,163,34,36)
 text(tostring(sc.approvedSynth and sc.approvedSynth.preset or "INIT PATCH"),61,171,15,"cyan",236)
 button("synthprofilenext","›",304,163,34,36)
 button("synthpatchsave","SAVE SOUND",33,203,142,36,"purple")
 button("synthpatchlibrary","MY SOUNDS",186,203,143,36)
 for i,v in ipairs({"CUTOFF","RESONANCE","ATTACK","DECAY","SUSTAIN","RELEASE"})do
  local x=27+((i-1)%3)*111;local y=244+math.floor((i-1)/3)*88
  synthKnob(sc,v,x+42,y+34,25)
  text(v,x+2,y+74,11,"muted",100)
 end
 text("KEY",18,433,11,"muted");button("synthkeyprev","‹",54,421,34,38);control(nil,tostring(sc.project and sc.project.key or"C"),94,421,48,38);button("synthkeynext","›",148,421,34,38)
 text("OCT",198,433,11,"muted");button("synthoctaveprev","‹",232,421,31,38);control(nil,tostring(sc.synthOctave or 4),269,421,34,38);button("synthoctavenext","›",309,421,31,38)
 button("synthdesign","SOUND DESIGN",18,471,197,38,"cyan")
 button("proworkfocus","LARGE KEYS",223,471,115,38,"cyan",not sc.project)
 -- Twelve white pitch controls; touch geometry stays below rotary controls.
 for n=0,11 do
  local xx=13+n*28;rect(xx,532,27,81,"text",1,"stroke")
  hits[#hits+1]={id="synthkey:"..({0,2,4,5,7,9,11,12,14,16,17,19})[n+1],x=xx,y=532,w=27,h=81}
 end
 for _,v in ipairs({{1,1},{2,3},{4,6},{5,8},{6,10},{8,13},{9,15},{11,18}})do
  local xx=13+v[1]*28-7;rect(xx,532,15,46,"shadow",2,"stroke")
  hits[#hits+1]={id="synthkey:"..v[2],x=xx,y=532,w=15,h=46}
 end
 -- Phone KORG had no visible recording control despite having a working
 -- synth-record handler. Keep it in a dedicated row, clear of piano keys.
 if sc.synthRecording then
  text("LIVE TAKE "..(sc.synthRecordedNotes or 0).." NOTES"..(sc.synthRecordPendingStart and" / MIX LOADING"or""),18,606,11,"cyan",319)
 end
 transportButton(sc,"record",sc.synthRecording and"REC ON"or"RECORD",14,620,78,42,false)
 transportButton(sc,"play","PLAY",99,620,70,42,false)
 button("takemanager","TAKES",176,620,70,42,"cyan")
 transportButton(sc,"stop","STOP",253,620,93,42,false)
 mobileFooter(3)
end
local function mobilePads(sc)
 mobileHeader("",sc,true)
 for i,v in ipairs({"A","B","C","D"})do
  button("bank:"..i,v,15+(i-1)*82,110,77,36,(sc.padBank or 1)==i and"purple"or"panel2")
 end
 for i=1,16 do
  local xx=17+((i-1)%4)*83;local yy=186+math.floor((i-1)/4)*88
  rect(xx,yy,77,79,padColors[i],6,"stroke")
  local path=sc.approvedPadSamples and sc.approvedPadSamples[i]or"";local label=tostring(path):match("([^/]+)%.wav$")or tostring(path):match("([^/]+)$")or"EMPTY"
  label=label:gsub("_"," "):upper()
  U.padLabel(label,xx,yy,77,79,true)
  hits[#hits+1]={id="pad:"..i,x=xx,y=yy,w=77,h=79}
 end
 -- Preserve the approved four-by-four pad grid. All desktop transport
 -- and pad recording operations remain accessible on the phone without
 -- invisible targets over the pads or the persistent bottom navigation.
 transportButton(sc,"stop","■",12,550,61,47,false)
 transportButton(sc,"play","▶",80,550,61,47,false)
 button("padrecord",sc.recording and"REC ON"or"RECORD",148,550,113,47,sc.recording and"red"or"panel2",false,sc.recording)
 button("takemanager","TAKES",268,550,80,47,"cyan")
 -- Shared header TOOLS is the only secondary-command entry in mobile Pads.
 -- Pad edit, quantize, loop and one-shot remain in that contextual menu.
 text("PAD EDIT · QUANTIZE · LOOPS: TOOLS ↑",18,616,11,"muted",325)
 local ms=sc.project and sc.project.metronome or{}
 button("recordclick",not ms.enabled and"CLICK OFF"or(ms.recordClicks and"CLICK ON"or"COUNT-IN"),246,148,98,36,"panel2")
 local rem=math.max(0,(sc.recordStart or 0)-(love and love.timer and love.timer.getTime and love.timer.getTime()or 0))
 local phase=sc.recording and(rem>0 and("COUNT-IN "..math.ceil(rem*(sc.project.bpm or 128)/60))or("REC "..#(sc.recordedHits or{}).." HITS"))or("LAST "..(sc.lastRecordedPadHits or 0).." HITS")
 text(phase,18,153,11,"text",223)
 mobileFooter(3)
end
local function mobileSampler(sc)
 mobileHeader("Sound Packs",sc,false)
 local cat=SAMPLE_CATEGORIES[sc.sampleCategoryIndex or 1] or "ALL"
 button("sample_cat_prev","‹",13,116,40,43)
 control(nil,cat,62,116,236,43)
 button("sample_cat_next","›",307,116,40,43)
 button("sample_search","Search",13,166,106,42)
 button("sample_filters","Filters",127,166,104,42,"cyan")
 button("sample_sync_preview",(sc.project and sc.project.projectSettings and sc.project.projectSettings.projectSyncedPreview==false)and"Sync OFF"or"Sync ON",239,166,108,42,"panel2",not sc.project)
 local rows=sc.approvedSampleRows or{}
 if sc.sampleIndexError then text("MY SAMPLES INDEX ERROR",18,221,17,"red",325)
 elseif #rows==0 then text("NO MATCHING CONTENT",18,221,17,"muted",325)end
 local visible=3;local first=U.sampleWindowFirst(sc,#rows,visible)
 for slot=1,math.min(visible,#rows)do
  local i=first+slot-1;local q=rows[i]
  if q then local y=214+(slot-1)*57
   rect(15,y,329,51,i==(sc.sampleIndex or 1) and "panel2" or "panel",6,i==(sc.sampleIndex or 1) and "purple" or "stroke")
   hits[#hits+1]={id="sample_select:"..i,x=15,y=y,w=329,h=51}
   button(nil,tostring(i),23,y+7,36,36,i==(sc.sampleIndex or 1) and "purple" or "panel2")
   paragraph(tostring(q.title or q.path or'SAMPLE'),72,y+4,11,'text',263,12,2)
   text(q.subtitle or '',72,y+33,9,'muted',257)
  end end
 text('SELECTED SOUND / REAL WAVEFORM',17,388,12,'cyan',324)
 sampleWave886(sc,15,402,329,81)
 if sc.approvedSamplerEditMatches then
  button('samplereditstartminus','START −',15,490,77,30,'panel2')
  button('samplereditstartplus','START +',97,490,77,30,'panel2')
  button('samplereditendminus','END −',179,490,77,30,'panel2')
  button('samplereditendplus','END +',261,490,82,30,'panel2')
 else text('ASSIGN SOUND TO ENABLE TRIM / LOOP',17,492,11,'muted',327)end
 button("sample_prev","‹",15,529,49,37,nil,(sc.sampleIndex or 1)<=1)
 button("sample_next","›",76,529,49,37,nil,(sc.sampleIndex or 1)>=#rows)
 button("sample_preview","▶",139,529,59,37,nil,#rows==0 or sc.sampleIndexError~=nil)
 button("sample_assign","Assign",208,529,136,37,"purple",#rows==0 or not sc.project or sc.sampleIndexError~=nil)
 local selected=(sc.approvedSampleRows or{})[sc.sampleIndex or 1]
 if selected then
  paragraph('SELECTED: '..tostring(selected.title or selected.path or'')..' ('..tostring(sc.sampleIndex or 1)..'/'..#rows..')',17,575,11,'cyan',323,14,2)
 end
 if sc.approvedSamplerEditMatches then
  button('samplereditmode','PLAYBACK MODE / '..tostring(sc.approvedSamplerMode or'ONE SHOT'),17,604,327,39,'purple')
 else button('workspacetools','SAMPLE TOOLS / IMPORT / ANALYSIS',17,604,327,39,'cyan')end
 mobileFooter(3)
end
local function mobileProject(sc)
 mobileHeader("Project / Export",sc,false)
 local q=sc.project or{}
 rect(16,130,329,216,"panel",8,"stroke")
 text(q.title or "No project",32,152,21,"text",287)
 text(tostring(q.bpm or "--").." BPM",33,211,17,"muted")
 text(tostring(#(q.tracks or {})).." TRACKS",33,242,17,"muted")
 text(q.dirty and "UNSAVED" or "SAVED",33,295,16,q.dirty and "orange" or "green")
 button("exportreceipt","LAST EXPORT",171,292,155,36,"cyan",not sc.lastExportReceipt)
 button("looplibrary","LOOPS / PATTERNS",17,348,325,36,nil,not sc.project)
 button("project_save","Save Project",17,392,325,52,"purple",not sc.project)
 button("project_export","Export Beat",17,452,325,52,nil,not sc.project)
 button("project_recent","Open Recent",17,512,157,52)
 button("project_import","Import Project",184,512,158,52)
 button("project_new","+ New Beat",17,572,157,52)
 button("project_publish","Publish",184,572,158,52,"purple",not sc.project or sc.publishJob~=nil)
 mobileFooter(3)
end
-- Candidate My Beats filtered-empty-state correction (Pass1073 follow-up).
function U.beatsEmptyState465(sc)
 local filter=tostring((sc and sc.beatsFilter)or"ALL"):upper()
 if filter=="FAVORITES" then return "NO FAVORITES YET","FAVORITE A BEAT FROM ALL" end
 if filter=="DRAFTS" then return "NO DRAFTS YET","SWITCH TO ALL TO VIEW OTHER BEATS" end
 if filter=="FINISHED" or filter=="PUBLISHED" then return "NO FINISHED BEATS","SWITCH TO ALL TO VIEW OTHER BEATS" end
 return "NO BEATS YET","CREATE A BEAT TO GET STARTED"
end
local function mobileBeats(sc)
 mobileHeader("My Beats",sc,false)
 -- Phone must expose the same real library filters as workstation My Beats.
 -- Keep these visible button faces above the first song row; never extend an
 -- invisible hitbox into a song's Play/Open surface.
 local filters={{"ALL","All"},{"DRAFTS","Drafts"},{"PUBLISHED","Done"},{"FAVORITES","Favs"}}
 for i,f in ipairs(filters)do
  local active=(sc.beatsFilter or"ALL")==((f[1]=="PUBLISHED")and"FINISHED"or f[1])
  button("beatfilter:"..f[1],f[2],15+(i-1)*84,94,78,38,active and"purple"or"panel2")
 end
 local rows=sc.approvedBeats or{}
 local per=6;local pages=math.max(1,math.ceil(#rows/per));local page=math.max(1,math.min(tonumber(sc.approvedBeatsPage)or 1,pages));local first=(page-1)*per+1
 for i=first,math.min(#rows,first+per-1)do
  local r=rows[i];local yy=137+(i-first)*72
  rect(14,yy,331,63,"panel",6,"stroke")
  hits[#hits+1]={id="beatopen:"..i,x=14,y=yy,w=274,h=63}
  button("beatselect:"..i,"▶",21,yy+10,43,43)
  text(r.title or "MY BEAT",79,yy+9,15,"text",201)
  U.beatFavoriteButton(r,294,yy+9,44,45)
  text(tostring(r.bpm or "--").." BPM",80,yy+34,12,"muted",124)
 end
 if #rows==0 then local title,hint=U.beatsEmptyState465(sc);text(title,35,272,17,"text",300);text(hint,26,313,11,"muted",310)end
 button("beatsprev","‹",19,588,67,41,nil,page<=1)
 text(page.." / "..pages,147,600,14,"muted",85)
 button("beatsnext","›",272,588,67,41,nil,page>=pages)
 mobileFooter(4)
end
local function mobileSettings(sc)
 mobileHeader("Settings",sc,false)
 text(U.settingsGroupHint(sc),20,631,13,"muted",320)
 local tab=sc.approvedSettingsTab or 1
 for i,v in ipairs({{"AUDIO",15,62},{"MIDI",83,60},{"APPEARANCE",149,100},{"LOCAL DATA",255,90}})do
  button("settingstab:"..i,v[1],v[2],114,v[3],42,tab==i and"purple"or"panel2")
 end
 local st=sc.settings or{}
 if tab==2 then
  text("MIDI DEVICE ACCESS",20,173,16,"cyan")
  paragraph("External MIDI input is unavailable in this host. Touch, keyboard and built-in instruments remain available.",20,213,14,"muted",318,22,5)
  text("Pad Sensitivity",20,358,16,"text")
  button("setting:10",tostring(st.padSensitivity or 1),252,348,90,42,"panel2")
  text("Haptic Feedback",20,428,16,"text")
  button("setting:11",st.hapticFeedback and"ON"or"OFF",252,418,90,42,"panel2")
 elseif tab==4 then
  text("LOCAL PROJECTS",20,173,16,"cyan")
  paragraph("Poke DAW projects and My Beats are stored locally.",20,213,14,"muted",318,22,4)
  button("projectnav","Project / Export",20,324,322,46,"purple")
  button("mybeats","Open My Beats",20,393,322,46,"panel2")
 elseif tab==3 then
  for i,row in ipairs(settingsRows(sc))do
   local yy=175+(i-1)*72
   text(row[1],20,yy+9,15,"text",231)
   button("setting:"..row[3],row[2],270,yy,72,41,"panel2")
  end
 else
  text("AUDIO DEVICE / HOST CONTROLLED",20,170,14,"cyan")
  rect(17,204,326,49,"panel",5,"stroke")
  text("SYSTEM DEFAULT · READ ONLY",27,218,13,"muted",300)
  text("SAMPLE RATE / BUFFER",20,271,14,"cyan")
  rect(17,304,326,45,"panel",5,"stroke")
  text("MANAGED BY GEN1RECOMP",27,317,13,"muted",300)
  for i,v in ipairs({{"Metronome",sc.project and sc.project.metronome and sc.project.metronome.enabled},{"Auto Save",st.autoSave},{"Count-In",st.countIn}})do
   local yy=404+(i-1)*69
   text(v[1],21,yy+10,17,"text")
   button("setting:"..({1,3,2})[i],v[2]and"ON"or"OFF",270,yy,72,42,v[2]and"purple"or"panel2",i==1 and not sc.project)
  end
 end
 mobileFooter(5)
end
local function mobileWizard(sc)
 mobileHeader("New Beat",sc,false)
 local q=sc.wizard or{}
 text("Name Your Beat",17,130,14,"muted")
 control("wizard_name",q.title or "My First Beat",16,157,326,48)
 text("Tempo (BPM)",17,233,14,"muted")
 button("wizard_bpm_minus","−",17,260,66,44)
 text(tostring(q.bpm or 140),155,268,19,"text")
 button("wizard_bpm_plus","+",276,260,66,44)
 text("Time Signature",17,341,14,"muted")
 button("wizard_meter",q.meter or "4/4",17,368,325,43)
 text("Choose a Key (Optional)",17,440,14,"muted")
 button("wizard_key",q.key or "C",17,465,154,43)
 button("wizard_scale",q.scale or "Minor",187,465,155,43)
 button("wizard_mode",q.mode=="advanced"and"PRO WORKFLOW"or"BEGINNER FLOW",17,523,325,39,q.mode=="advanced"and"cyan"or"green")
 button("wizard_create","Create Beat",17,578,325,52,"purple")
 mobileFooter(3)
end
local function mobileMixerDialog(sc)
 local fx=tostring(sc.approvedMixerEffect or "")
 local fields={compressor={"COMP THRESH","COMP RATIO"},eq={"LOW EQ","MID EQ","HIGH EQ"},reverb={"REVERB"},delay={"DELAY"},limiter={"LIMITER"}}
 local items=fields[fx] or{}
 hits={};rect(9,176,342,377,"panel",11,"stroke")
 text("MASTER FX / "..fx:upper(),27,201,20,"text",254)
 button("mixfxclose","×",287,190,48,48)
 local master=(sc.project and sc.project.master)or{}
 local b=(sc.project and sc.project.buses and sc.project.buses.MASTER)or{}
 local eq=master.eq or{};local comp=master.compressor or{};local lim=master.limiter or{}
 local values={
  ["COMP THRESH"]=string.format("%.1f dB",comp.threshold or -8),
  ["COMP RATIO"]=string.format("%.2f : 1",comp.ratio or 2),
  ["LOW EQ"]=string.format("%+.1f dB",eq.low or 0),
  ["MID EQ"]=string.format("%+.1f dB",eq.mid or 0),
  ["HIGH EQ"]=string.format("%+.1f dB",eq.high or 0),
  ["REVERB"]=string.format("%.0f %%",((b.sends or{}).reverb or 0)*100),
  ["DELAY"]=string.format("%.0f %%",((b.sends or{}).delay or 0)*100),
  ["LIMITER"]=string.format("%.2f",lim.ceiling or .92)
 }
 for i,field in ipairs(items)do local yy=261+(i-1)*70
  text(field,23,yy+11,15,"text",137)
  button("mixfxadjust:"..field..":-","−",164,yy,36,40)
  text(values[field],205,yy+13,12,"muted",55)
  button("mixfxadjust:"..field..":+","+",283,yy,47,40)
 end
end
local function mobileModal(sc)
 -- Modals cannot be cropped desktop overlays or permit clicks behind them.
 hits={};local mh=sc.exportModal and(sc.exportModal.job and 335 or(sc.exportModal.format=="STEMS"and 520 or 470))or(sc.stepDetail and 440 or 380);rect(9,175,342,mh,"panel",11,"stroke")
 if sc.projectSwitchConfirm then
  text("UNSAVED PROJECT",28,208,21,"text")
  text("Save before switching songs?",29,283,17,"muted")
  button("switch_save","Save & Switch",26,397,306,43,"purple")
  button("switch_discard","Discard",26,449,145,44)
  button("switch_cancel","Cancel",187,449,145,44)
 elseif sc.projectImportModal then projectImportDialog(sc,true)
 elseif sc.exportModal then
  local e=sc.exportModal
  if e.job then
   -- Pass925 portrait/mobile view: only the progress meter and Cancel own hits.
   local progress=math.max(0,math.min(1,tonumber(e.progress)or 0))
   text("EXPORT IN PROGRESS",29,202,20,"text",294)
   text(tostring(e.format or"AUDIO").." / "..tostring(e.job.stageLabel or"RENDERING"),29,277,15,"cyan",294)
   rect(29,327,302,26,"panel2",6,"stroke")
   if progress>0 then rect(32,330,296*progress,20,"cyan",4)end
   text(string.format("%d%% COMPLETE",math.floor(progress*100+.5)),29,375,15,"text",290)
   button("export_cancel","Cancel Export",28,448,304,46,"purple")
   return
  end
  text("Export Beat",29,200,22,"text")
  button("export_project","PROJECT",28,251,70,44,e.format=="PROJECT"and"purple"or"panel2")
  button("export_wav","WAV",106,251,70,44,e.format=="WAV"and"purple"or"panel2")
  button("export_stems","STEMS",184,251,70,44,e.format=="STEMS"and"purple"or"panel2")
  button("export_midi","MIDI",262,251,70,44,e.format=="MIDI"and"purple"or"panel2")
  if e.format=="MIDI" then button("export_expression",e.expressive and "MIDI MODE: MPE" or "MIDI MODE: STANDARD",28,412,304,40,"cyan") end
  local audio=e.format=="WAV"or e.format=="STEMS";text("TAIL  "..tostring(e.effectTail or 2).." SEC",29,316,13,audio and"muted"or"stroke");button("export_tail_minus","−",232,306,42,36,nil,not audio);button("export_tail_plus","+",290,306,42,36,nil,not audio);text("PCM",29,361,12,audio and"muted"or"stroke");button("export_rate",string.format("%.1f KHZ",(e.sampleRate or 44100)/1000),81,350,118,36,audio and"cyan"or"panel2",not audio);button("export_depth",tostring(e.bitDepth or 16).."-BIT",214,350,118,36,audio and"cyan"or"panel2",not audio)
  if U.exportLegacyStorageWarning(e,true)then
   -- The warning is taller than phone status; do not draw stem buttons on top.
  elseif e.format=="STEMS"then local rows=e.stemTargets or{};local idx=math.max(1,math.min(e.stemIndex or 1,math.max(1,#rows)));local q=rows[idx];local selected=e.stemSelected or{};local count=0;for _,r in ipairs(rows)do if selected[r.key]then count=count+1 end end;button("export_daw_toggle",e.dawDelivery and "DAW folder: ON" or "DAW folder",185,389,146,26,e.dawDelivery and"cyan"or"panel2");text("STEMS  "..count.." / "..#rows,29,398,12,"muted");button("export_stem_prev","‹",28,418,38,38,nil,#rows==0);control(nil,q and tostring(q.name)or"NO STEMS",73,418,211,38);button("export_stem_next","›",291,418,41,38,nil,#rows==0);button("export_stem_toggle",q and((selected[q.key]and"INCLUDE  "or"EXCLUDE  ")..tostring(q.name))or"NO STEMS",28,464,304,36,q and selected[q.key]and"cyan"or"panel2",not q);text("MODE",29,515,11,"muted");button("export_stem_mode_prev","‹",81,506,38,36);control(nil,tostring(e.stemMode or"PROCESSED"),126,506,158,36);button("export_stem_mode_next","›",291,506,41,36)end
  if e.format=="PROJECT" then text(U.collectionSummary(e),29,402,13,"muted",299) end
  if audio then
   local y=e.format=="STEMS"and 550 or 414
   button("export_parts_toggle",e.multipartExport and"SAFE PARTS ON / ASSEMBLY NEEDED"or"SAFE PARTS OFF / STANDARD WAV",28,y,304,35,e.multipartExport and"cyan"or"panel2")
  end
  button("export_cancel","Cancel",28,e.format=="STEMS"and 607 or 492,137,47)
  button("export_confirm",e.format=="STEMS"and(e.dawDelivery and"Export DAW folder"or"Export Stems")or"Export",181,e.format=="STEMS"and 607 or 492,151,47,"purple",e.job~=nil)
 elseif sc.keyboard then
  text(sc.keyboardTitle or sc.keyboardLabel or "EDIT TEXT",29,210,22,"text")
  control(nil,sc.keyboardBuffer or "",29,271,302,52)
  button("keyboard_cancel","Cancel",28,472,135,47)
  button("keyboard_done","Done",177,472,155,47,"purple")
 elseif sc.exitConfirm then
  text("UNSAVED CHANGES",28,208,21,"text")
  text("Save before leaving?",29,283,17,"muted")
  button("exit_save","Save & Exit",26,397,306,43,"purple")
  button("exit_discard","Exit No Save",26,449,145,44)
  button("exit_cancel","Cancel",187,449,145,44)
 elseif sc.stepDetail then
  local rows=sc.approvedGridRows or{};local ln=rows[sc.gridLane or 1]or{};local st=(ln.steps or{})[sc.step or 1]or{}
  text("STEP / LANE DETAILS",27,198,21,"text");text((ln.name or"LANE").." / STEP "..tostring(sc.step or 1),29,233,14,"muted",292)
  local function mobileChoice(label,value,yy,minus,plus)text(label,29,yy+9,13,"muted",102);button(minus,"−",142,yy,43,39);control(nil,tostring(value),191,yy,82,39);button(plus,"+",279,yy,43,39)end
  mobileChoice("VELOCITY",math.floor((st.velocity or .9)*100+.5).."%",266,"stepvelocity:-","stepvelocity:+")
  mobileChoice("CHANCE",math.floor((st.probability or 1)*100+.5).."%",315,"stepchance:-","stepchance:+")
  mobileChoice("CONDITION",tostring(st.condition or"ALWAYS"),364,"stepcondition:-","stepcondition:+")
  mobileChoice("LANE CYCLE",tostring(ln.length or sc.approvedGridStepCount or 16),413,"lanelength:-","lanelength:+")
  button("lanephase","AT PATTERN BOUNDARY: "..(ln.cycleMode or "RESTART"),28,463,294,40,"panel2")
  button("steplocks","PARAMETER LOCKS",26,526,145,45,"cyan");button("step_close","Done",187,526,145,45,"purple")
 end
end
-- PASS70: The older advanced tabs must never dump users back onto a 160x144 canvas.
-- These screens reuse approved workstation chrome and are backed by existing project
-- timelines, notes, cues, mastering and actionRows callbacks. Their visual fidelity
-- is still INCOMPLETE and requires actual host framebuffer comparison.
local ADVANCED={MELODY="PIANO ROLL",ARRANGE="ARRANGE",FX="FX",MASTER="MASTER",LIGHTSHOW="LIGHTSHOW",PERFORM="PERFORM"}
local function pianoProjectSummary(sc,x,y,w,h,phone,desktopView)
 local p=sc.project or{};local shortEditor=(not phone)and h<340
 local focus=sc.proPianoFocus==true
 premiumPanel(x,y,w,h,"pink")
 local st=p.projectSettings or{}
 if desktopView then U.editHeader(sc,'PIANO ROLL',desktopView)
 else
 text(focus and (phone and "PIANO" or "PIANO / FOCUS") or "PIANO ROLL",x+15,y+13,phone and 17 or 21,"text",focus and (phone and 75 or 280) or w-26)
 if not focus and not shortEditor then text(tostring(p.title or"NO PROJECT"),x+15,y+43,phone and 12 or 15,"muted",w-30)end
 if not focus and phone then text("TRK "..tostring(sc.approvedPianoTrackIndex or 1).." "..tostring(sc.approvedPianoTrackName or"SYNTH"),x+15,y+60,9,"muted",67)end
 local toolW=phone and 82 or 126
 -- The music editor keeps source-linked, one-click routes in its top header.
 -- Small canvases retain their existing non-overlapping compact controls.
 if not phone and w>=850 then
  local start=x+294;local jumpY=y+12
  button('proctx1030:MIXER','TO MIXER',start,jumpY,111,32,'panel2')
  button('proctx1030:FX','TO FX',start+117,jumpY,97,32,'panel2')
  button('proctx1030:SAMPLER','SOUNDS',start+220,jumpY,112,32,'panel2')
 end
 local noteSelectedCount=0
 for _,yes in pairs(sc.melodySelected or{})do if yes then noteSelectedCount=noteSelectedCount+1 end end
 if focus then
  button("pianotools",noteSelectedCount>0 and "EDIT NOTES" or (phone and "NOTES" or "NOTE TOOLS"),x+w-(phone and 204 or 237),y+10,phone and 94 or 110,phone and 33 or 34,"panel2")
  button("procanvasfocus","EXIT FOCUS",x+w-(phone and 105 or 121),y+10,phone and 94 or 110,phone and 33 or 34,"cyan")
 elseif phone then
  button("musicaltools","MUSICAL",x+w-toolW*2-22,y+9,toolW,36,"cyan")
  button("pianotools",noteSelectedCount>0 and ("EDIT "..noteSelectedCount) or "NOTES",x+w-toolW-14,y+9,toolW,36,"purple")
 else
  button("procanvasfocus","FOCUS",x+w-2*toolW-133,y+11,100,34,"panel2")
  button("musicaltools","MUSICAL TOOLS",x+w-toolW*2-22,y+11,toolW,34,"cyan")
  button("pianotools",noteSelectedCount>0 and ("EDIT "..noteSelectedCount.." NOTES") or "PIANO TOOLS",x+w-toolW-14,y+11,toolW,34,"purple")
 end
 end
 -- Track context is always explicit; no ghost overlay can be mistaken for
 -- editable notes or change the project's selected sound behind the user's back.
 local ghostOn=sc.pianoGhostEnabled~=false
 local ghostLabel=ghostOn and("GHOST "..tostring(sc.approvedPianoGhostTracks or 0))or"GHOST OFF"
 if not desktopView and not shortEditor and not focus then
  local right=x+w
  local tw=phone and 73 or 89;local gw=phone and 83 or 98
  button("pianotrackprev","TRACK -",right-(2*tw+gw+18),y+49,tw,phone and 25 or 26,"panel2",(sc.approvedPianoTrackCount or 0)<2)
  button("pianotracknext","TRACK +",right-(tw+gw+13),y+49,tw,phone and 25 or 26,"panel2",(sc.approvedPianoTrackCount or 0)<2)
  button("pianoghost",ghostLabel,right-gw-8,y+49,gw,phone and 25 or 26,ghostOn and"cyan"or"panel2")
 end
 if not desktopView and focus then
  local trackName=tostring(sc.approvedPianoTrackName or "SYNTH")
  if phone then
   text(trackName,x+15,y+30,10,"muted",w-225)
  elseif shortEditor then
   text(trackName,x+180,y+17,14,"cyan",w-425)
  else
   text("TRACK "..tostring(sc.approvedPianoTrackIndex or 1).." / "..trackName,x+15,y+43,11,"muted",280)
  end
 end
 if not desktopView and not phone and not shortEditor and not focus then
  local trackLabel="TRACK "..tostring(sc.approvedPianoTrackIndex or 1).."/"..tostring(sc.approvedPianoTrackCount or 1).."  "..tostring(sc.approvedPianoTrackName or"SYNTH")
  text(trackLabel,x+15,y+63,11,"muted",w-320)
 end
 local pitches=sc.approvedPianoPitches or{};local names=sc.approvedPianoPitchNames or{};if #pitches==0 then text("NO PIANO DATA",x+15,y+86,13,"muted",w-28);return end
 local harmony=sc.approvedHarmonyLane;local slots=harmony and harmony.slots or{};local hasHarmony=#slots>0
 local compact=(not phone)and w<650
 local gridX=x+(phone and 57 or compact and 58 or 72)
 local gridY=y+(phone and (focus and (hasHarmony and 201 or 164) or (hasHarmony and 236 or 198))
  or (focus and (shortEditor and (hasHarmony and 148 or 103) or (hasHarmony and 150 or 110))
   or (shortEditor and (hasHarmony and 150 or 108) or (hasHarmony and 159 or 133))))
 if desktopView then gridX=x+219;gridY=y+54 end
 local gridW=desktopView and w-228 or w-(phone and 69 or compact and 74 or 92)
 local controlsH=phone and 40 or compact and 76 or shortEditor and 44 or 48
 -- PASS1049: Reserve a readable real velocity/expression lane.
 local velocityH=desktopView and 32 or phone and 66 or shortEditor and 34 or 88
 if desktopView then controlsH=0 end
 local gridH=math.max(46,h-(gridY-y)-controlsH-(desktopView and 3 or shortEditor and 8 or 14)-velocityH)
 local rowH=gridH/#pitches
 local pitchLabelStride=U.Workbench1073.pitchLabelStride(rowH,phone and 13 or 16)
 if phone then
  local playRow=y+(focus and 80 or 112)
  local bw=(w-37)/4
  transportButton(sc,"play","▶ PLAY",x+12,playRow,bw,28,not sc.project)
  transportButton(sc,"stop","■ STOP",x+16+bw,playRow,bw,28,not sc.project)
  local off=sc.pianoOffscreenNotes or 0
  button("pianoframe",off>0 and ("FRAME "..off) or "FRAME",x+20+bw*2,playRow,bw,28,"cyan")
  button("procanvasfocus",focus and "EXIT" or "FOCUS",x+24+bw*3,playRow,bw,28,"panel2")
  -- Contextual pitch/time navigation stays next to the active piano grid.
  -- The original input model already pages octaves and time; expose it to touch.
  local nW=(w-40)/4;local navY=y+(focus and 110 or 147)
  button('pianooctave:down','OCT -',x+10,navY,nW,29,'panel2')
  button('pianooctave:up','OCT +',x+15+nW,navY,nW,29,'panel2')
  local page=math.max(0,math.floor(tonumber(sc.melodyPage)or 0))
  local cols=math.max(1,math.floor((tonumber(sc.approvedPianoViewBeats)or 4)*4+.5))
  local patternSteps=math.max(1,tonumber(sc.approvedPianoPatternSteps)or 16)
  local atEnd=page>=math.max(1,math.ceil(patternSteps/cols))-1
  button('pianopage:prev','BAR <',x+20+nW*2,navY,nW,29,'panel2',page<=0)
  -- Beyond the current pattern, the action explicitly adds a bar rather than
  -- silently paging into notes the song's original pattern could not play.
  button('pianopage:next',atEnd and'ADD BAR'or'BAR >',x+25+nW*3,navY,nW,29,'cyan',atEnd and patternSteps>=256)
 end
 local labelX=desktopView and x+164 or x
 local scalePC=sc.approvedPianoScalePC or{};local rootPC=((tonumber(sc.approvedPianoScaleRoot)or 0)%12+12)%12;local pitchRow={}
 for i,v in ipairs(pitches)do
  pitchRow[v]=i;local yy=gridY+(i-1)*rowH;local pc=((v%12)+12)%12;local inScale=scalePC[pc]==true;local rowColor=(st.foldToScale or inScale)and"panel2"or"shadow"
  local black=pc==1 or pc==3 or pc==6 or pc==8 or pc==10
  local kh=math.max(.5,rowH-1)
  rect(labelX+10,yy,gridX-labelX-14,kh,black and 'shadow' or (rowH>=12/s and 'pianoKey' or 'panel3'),0)
  rect(gridX,yy,gridW,kh,rowColor,0)
  if pc==rootPC then
   color('cyan',.13);G.rectangle('fill',px(gridX),py(yy),scale(gridW),scale(kh))
   rect(labelX+10,yy,3,kh,'cyan',0)
  elseif black then rect(gridX-12,yy,8,kh,'bg',0)end
 end
 -- Paint labels after the row backgrounds so short rows cannot crop adjacent text.
 for i=1,#pitches,pitchLabelStride do
  local yy=gridY+(i-1)*rowH+math.max(0,(rowH-13)/2)
  yy=math.min(yy,gridY+gridH-14)
  text(names[i]or tostring(pitches[i]),labelX+15,yy,phone and 10 or 12,
   (rowH>=12/s and not (pitches[i]%12==1 or pitches[i]%12==3 or pitches[i]%12==6 or pitches[i]%12==8 or pitches[i]%12==10)) and 'ink' or 'text',gridX-labelX-20)
 end
 -- Local drawing tools are visible on entry; each action uses the original
 -- melody editing model (undo, snap, scale and note ownership), not a fake grid.
 local mode=({[1]='DRAW',[2]='SELECT',[3]='ERASE'})[sc.melodyTool or 1] or'DRAW'
 if desktopView then
  local xx=x+9;local yy=y+63
  text(tostring(sc.approvedPianoTrackName or 'TRACK'),xx,yy,13,'text',72)
  button('pianoframe',(sc.pianoOffscreenNotes or 0)>0 and ('FRAME '..sc.pianoOffscreenNotes) or 'FRAME',xx+74,yy-7,77,31,'cyan')
  local function pair(a,al,b,bl,disableA,disableB)
   yy=yy+39
   button(a,al,xx,yy,73,34,'panel2',disableA)
   button(b,bl,xx+78,yy,73,34,'panel2',disableB)
  end
  local single=(sc.approvedPianoTrackCount or 0)<2
  pair('pianotrackprev','TRACK −','pianotracknext','TRACK +',single,single)
  pair('pianooctave:down','OCT −','pianooctave:up','OCT +')
  local page=math.max(0,math.floor(sc.melodyPage or 0))
  local columns=math.max(1,math.floor((sc.approvedPianoViewBeats or 4)*4+.5))
  local steps=sc.approvedPianoPatternSteps or 16
  local atEnd=page>=math.ceil(steps/columns)-1
  pair('pianopage:prev','BAR ‹','pianopage:next',atEnd and 'ADD BAR' or 'BAR ›',page==0,atEnd and steps>=256)
  for _,kind in ipairs({'DRAW','SELECT','ERASE'})do
   yy=yy+39;button('pianomode:'..kind,kind,xx,yy,151,34,mode==kind and 'purple' or 'panel2')
  end
  pair('pianosnap',st.snap==false and 'FREE' or 'SNAP','pianogridstep',tostring(st.quantize or '1/16'))
  pair('pianoghost',ghostOn and 'GHOST ON' or 'GHOST OFF','pianotools','NOTES')
  pair('pianolock',st.scaleLock and 'LOCK ON' or 'LOCK','pianofold',st.foldToScale and 'FOLD ON' or 'FOLD')
  pair('pianokeyprev','KEY −','pianokeynext','KEY +')
  pair('pianoscaleprev','SCALE −','pianoscalenext','SCALE +')
  yy=yy+39;button('musicaltools','MUSICAL TOOLS',xx,yy,151,34,'panel2')
  text(tostring(p.key or '')..'  '..tostring(p.scale or ''),xx,yy+47,12,'muted',153)
  if hasHarmony then
   local num,den=tostring(p.meter or '4/4'):match('^(%d+)/(%d+)$')
   local measure=(tonumber(num) or 4)*4/(tonumber(den) or 4)
   local start=sc.approvedPianoPageStart or 0
   local finish=start+(sc.approvedPianoViewBeats or 4)
   local labels,bar={},0
   for _,chord in ipairs(slots)do
    local nextBar=bar+math.max(.25,tonumber(chord.bars) or 1)
    if nextBar*measure>start and bar*measure<finish then
     local pitch=({'C','C#','D','Eb','E','F','F#','G','Ab','A','Bb','B'})[(chord.rootPitch or 60)%12+1]
     labels[#labels+1]=pitch..' '..tostring(chord.chordType or '')
    end
    bar=nextBar
   end
   text('CHORDS',xx,yy+68,11,'cyan',151)
   text(table.concat(labels,' / '),xx,yy+84,12,'muted',151)
  end
 else
 local rowY=y+(focus and (phone and 46 or shortEditor and 50 or 57) or (phone and 77 or shortEditor and 55 or 78));local modeW=shortEditor and math.max(60,(w-80)/8)or math.max(47,(w-(phone and 40 or 52))/5)
 for i,kind in ipairs({'DRAW','SELECT','ERASE'})do
  button('pianomode:'..kind,kind,x+10+(i-1)*(modeW+3),rowY,modeW,phone and 30 or 32,mode==kind and'purple'or'panel2')
 end
 local noteSettings=p.projectSettings or{}
 button('pianosnap',noteSettings.snap==false and'SNAP OFF'or'SNAP ON',x+10+3*(modeW+3),rowY,modeW,phone and 30 or 32,noteSettings.snap==false and'panel2'or'cyan')
 button('pianogridstep',tostring(noteSettings.quantize or'1/16'),x+10+4*(modeW+3),rowY,modeW,phone and 30 or 32,'panel2')
 if shortEditor then
  button('pianotrackprev','TRACK -',x+10+5*(modeW+3),rowY,modeW,32,'panel2',(sc.approvedPianoTrackCount or 0)<2)
  button('pianotracknext','TRACK +',x+10+6*(modeW+3),rowY,modeW,32,'panel2',(sc.approvedPianoTrackCount or 0)<2)
  button('pianoghost',ghostLabel,x+10+7*(modeW+3),rowY,modeW,32,ghostOn and'cyan'or'panel2')
 end
 end
 local start=tonumber(sc.approvedPianoPageStart)or 0;local span=math.max(.25,tonumber(sc.approvedPianoViewBeats)or 4)
 -- Harmonic lane is a compact overview, not another permanent toolbar. It only
 -- appears when harmony exists and follows the visible piano page in beat time.
 if hasHarmony and not desktopView then
  local meterN,meterD=tostring(p.meter or"4/4"):match("^(%d+)%/(%d+)$");meterN,meterD=tonumber(meterN)or 4,tonumber(meterD)or 4;local qpb=math.max(.25,meterN*(4/meterD));local laneY=gridY-(phone and 44 or 45);text("CHORDS",x+10,laneY+(phone and 3 or 4),phone and 9 or 11,"muted",gridX-x-14)
  local cursorBars=0
  for _,q in ipairs(slots)do
   local bars=math.max(.25,tonumber(q.bars)or 1);local segStart=cursorBars*qpb;local segEnd=(cursorBars+bars)*qpb;cursorBars=cursorBars+bars
   if segEnd>start and segStart<start+span then
    local left=gridX+math.max(0,(segStart-start)/span)*gridW;local right=gridX+math.min(1,(segEnd-start)/span)*gridW;local ww=math.max(2,right-left);rect(left,laneY,ww-1,phone and 17 or 20,"purple",2)
    if ww>(phone and 34 or 46)then text((names[1]and ""or "")..tostring(({"C","C#","D","Eb","E","F","F#","G","Ab","A","Bb","B"})[((math.floor(tonumber(q.rootPitch)or 60)%12)+1)]).." "..tostring(q.chordType or""),left+3,laneY+(phone and 2 or 3),phone and 8 or 10,"text",ww-6)end
   end
  end
 end
 -- Pattern time is in quarter notes. A 6/8 bar has six eighths, with
 -- the second group starting on the fourth eighth. Keep insertion cells
 -- at their existing sixteenth-note resolution regardless of snap.
 do
  local meter=p.meter or '4/4'
  local barLength=meter=='4/4' and 4 or (meter=='6/8' or meter=='3/4') and 3 or 4
  local unit=meter=='6/8' and .5 or 1
  local rulerY=gridY-19
  local beatW=gridW*unit/span
  rect(gridX,rulerY,gridW,18,'panel2',0)
  text('BAR',labelX+12,rulerY+2,
    phone and 9 or 10,'muted',gridX-labelX-13)
  for q=0,math.floor(span*4)-1 do
   local beat=start+q/4
   local xx=gridX+q*.25/span*gridW
   local inBar=beat%barLength
   local major=inBar<.001
   local pulse=inBar%unit<.001
   local group=meter=='6/8' and math.abs(inBar-1.5)<.001
   local high=major and 12 or pulse and 6 or 3
   if pulse or scale(gridW/span)>=22 then
    color(major and 'cyan' or 'muted',major and .85 or group and .52 or pulse and .32 or .135)
    G.rectangle('fill',px(xx),py(gridY-high),math.max(1,scale(major and 1.6 or .8)),scale(gridH+high))
   end
   if pulse and (major or scale(beatW)>=26) then
    local room=math.min(scale(beatW)>=26 and beatW or gridW*barLength/span,gridX+gridW-xx)
    if scale(room)>=22 then
     local label=major and ('B'..tostring(math.floor(beat/barLength)+1)) or tostring(math.floor(inBar/unit)+1)
     text(label,xx+4,rulerY+1,phone and 9 or 11,major and 'text' or 'muted',room-5)
    end
   end
  end
 end
 local chosen=nil;for _,tr in ipairs(p.tracks or{})do if tr.id==sc.melodyTrackId then chosen=tr;break end;if not chosen and tr.type=="synth"then chosen=tr end end;local pat=nil;if chosen then for _,q in ipairs(chosen.patterns or{})do if q.id==sc.melodyPatternId then pat=q;break end end;pat=pat or(chosen.patterns and chosen.patterns[1])end
 -- Separate visible note geometry from the underlying insertion cells. The
 -- actual source note owns each drag/resize hit, including when note lengths
 -- cross bar boundaries. No extra clip, track or preview data is introduced.
 local noteHits={}
 -- Read-only references: subdued outline, zero hit faces, no sound or project
 -- writes. Paint FIRST so editable notes stay visibly on top, even at overlap.
 for _,n in ipairs(sc.approvedPianoGhostNotes or{})do
  local ns=tonumber(n.start)or 0;local ne=ns+(tonumber(n.length)or .25)
  local row=pitchRow[n.pitch]
  if row and ne>start and ns<start+span then
   local left=gridX+math.max(0,(ns-start)/span)*gridW
   local ww=math.max(2,math.min(gridX+gridW-left,(ne-math.max(start,ns))/span*gridW))
   local yy=gridY+(row-1)*rowH
   color('muted',.11);G.rectangle('fill',px(left+1),py(yy+1),scale(math.max(1,ww-2)),scale(math.max(2,rowH-2)))
   color('muted',.54);G.rectangle('line',px(left+1)+.5,py(yy+1)+.5,scale(math.max(1,ww-2))-1,scale(math.max(2,rowH-2))-1)
  end
 end
 for _,n in ipairs(pat and pat.notes or{})do
  local ns=tonumber(n.start)or 0;local ne=ns+(tonumber(n.length)or .25);local row=pitchRow[n.pitch]
  if row and ne>start and ns<start+span then
   local left=gridX+math.max(0,(ns-start)/span)*gridW
   local ww=math.max(3,math.min(gridX+gridW-left,(ne-math.max(start,ns))/span*gridW))
   local yy=gridY+(row-1)*rowH;local selected=(sc.melodySelected or{})[n.id]
   local fill=selected and 'cyan' or 'purple'
   local nw=math.max(1,ww-2)
   rect(left+1,yy+1,nw,math.max(2,rowH-2),fill,1)
   local edge=ww>=11 and math.min(12,math.max(6,ww*.26))or 0
   if rowH>=7 and nw>4 then
    color('white',selected and .92 or .44)
    G.rectangle('fill',px(left+2),py(yy+1),scale(nw-2),math.max(1,scale(1)))
   end
   if names[row] and scale(ww-edge)>=38 and scale(rowH)>=17 and rowH>=15 then
    text(names[row],left+4,yy+(rowH-12)/2,10,'text',ww-edge-6)
   end
   local moveW=ww-edge
   if moveW>1 then
    noteHits[#noteHits+1]={id='pianonote:'..n.id..':move',kind='piano-note',x=left,y=yy,w=moveW,h=rowH,noteId=n.id,trackId=chosen.id,patternId=pat.id,gridW=gridW,span=span,rowH=rowH,row=row,strictTouch=true}
   end
   if edge>0 then
    rect(left+ww-edge,yy+math.max(1,rowH*.18),2,math.max(2,rowH*.64),'text',0)
    noteHits[#noteHits+1]={id='pianonote:'..n.id..':resize',kind='piano-note',x=left+moveW,y=yy,w=edge,h=rowH,noteId=n.id,trackId=chosen.id,patternId=pat.id,gridW=gridW,span=span,rowH=rowH,row=row,strictTouch=true}
   end
  end
 end
 -- Native high-resolution pitch/time cells. Hit IDs encode a discrete
 -- 1/16 quarter-note editing cell, sharing the original piano tool path.
 local columns=math.max(1,math.floor(span*4+.5))
 for ri=1,#pitches do
  for ci=1,columns do
   local gx=gridX+(ci-1)*gridW/columns
   local gy=gridY+(ri-1)*rowH
   hits[#hits+1]={id='pianocell:'..ri..':'..ci,x=gx,y=gy,w=gridW/columns,h=rowH,strictTouch=true}
  end
 end
 -- Note faces take priority over their insertion cells. This is essential:
 -- pressing a drawn note must select/move it, never create a duplicate note.
 for _,hit in ipairs(noteHits)do hits[#hits+1]=hit end
 -- The active pitch is a thin guide, not an opaque full-row fill; otherwise
 -- it paints over the actual project note faces and hides their lengths.
 local cy=tonumber(sc.noteY)or 1
 if pitches[cy]then local yy=gridY+(cy-1)*rowH
  rect(gridX-3,yy,2,rowH,"cyan",0)
  rect(gridX,yy,gridW,1,"stroke",0);rect(gridX,yy+rowH-1,gridW,1,"stroke",0)
 end
 -- Real note velocities. Bars are sourced from the selected pattern, not decorative peaks.
 local velTop=gridY+gridH+5;rect(gridX,velTop,gridW,velocityH-7,"panel2",2)
 if velocityH>=50 then
  for tick=0,4 do
   local ey=velTop+4+(velocityH-16)*tick/4
   rect(gridX,ey,gridW,1,"panel3")
  end
  text("127",x+12,velTop+4,10,"muted",gridX-x-16)
  text("64",x+17,velTop+(velocityH-16)/2,10,"muted",gridX-x-16)
  text("0",x+23,velTop+velocityH-25,10,"muted",gridX-x-16)
 end
 -- Source-backed velocity tools remain part of the actual timeline. RAMP
 -- paints the current source pattern; the default DRAW keeps Pass889's
 -- single-note velocity brush unchanged. The narrow label column is itself
 -- an accessible control in portrait as well as landscape.
 local rampOn=sc.pianoVelocityRamp==true
 local rampW=math.max(34,gridX-x-10)
 button('pianovelmode',rampOn and 'RAMP ON' or 'RAMP',x+5,velTop+2,rampW,math.max(15,math.min(25,velocityH-10)),rampOn and 'orange' or 'panel2')
 -- Source-backed velocity editor, not a stylized meter. Tapping the lane
 -- edits the note at the chosen musical time and preserves normal undo.
 local velInnerH=velocityH-13
 for level=1,3 do rect(gridX,velTop+level*velInnerH/4,gridW,1,'stroke',0)end
 hits[#hits+1]={id='pianovel',kind='piano-velocity',x=gridX,y=velTop+1,w=gridW,h=velInnerH,strictTouch=true}
 for _,n in ipairs(pat and pat.notes or{})do
  local ns=tonumber(n.start)or 0
  if ns>=start and ns<start+span then
   local bx=gridX+(ns-start)/span*gridW
   local bh=math.max(2,velInnerH*math.max(0,math.min(1,tonumber(n.velocity)or .8)))
   local bw=math.min(gridX+gridW-bx,math.max(2,math.min(8,gridW/span*.165)))
   local vy=velTop+velInnerH+1-bh
   rect(bx,vy,bw,bh,sc.melodySelected and sc.melodySelected[n.id] and 'cyan' or 'purple',0)
   color('text',.68);G.rectangle('fill',px(bx),py(vy),scale(bw),scale(math.min(1.5,bh)))
  end
 end
 -- While painting, show the actual ramp endpoints ABOVE the velocity bars,
 -- never over the note grid. This preview adds no additional edit targets.
 local rd=sc._approvedPianoDrag
 if rd and rd.mode=='velocity-ramp' and rd.trackId==(chosen and chosen.id)
  and rd.patId==(pat and pat.id) and rd.rampEndU then
  local x1=gridX+rd.rampStartU*gridW;local x2=gridX+rd.rampEndU*gridW
  local y1=velTop+1+(1-rd.rampStartV)*velInnerH;local y2=velTop+1+(1-rd.rampEndV)*velInnerH
  color('orange',.9);G.line(px(x1),py(y1),px(x2),py(y2))
  rect(x1-2,y1-2,4,4,'orange',2);rect(x2-2,y2-2,4,4,'orange',2)
 end
 -- The transport is only drawn while the song is playing; its position comes
 -- from real project beat time, never from the animation/render frame count.
 local beat=tonumber(sc.approvedPianoPlayheadBeat)
 if beat and beat>=start and beat<start+span then
  local xx=gridX+(beat-start)/span*gridW
  local ink=sc.transport and sc.transport.state=='playing' and 'orange' or 'muted'
  rect(xx-1,gridY-3,2,gridH+velInnerH+9,ink,0)
  U.pet(8,xx-8,gridY-12,16)
 end
 if desktopView then return end
 local by=y+h-controlsH+2
 if phone and next(sc.melodySelected or{}) then
  local gap=4;local bw=(w-20-gap*3)/4
  for i,op in ipairs{{'length:-','LEN −'},{'length:+','LEN +'},{'velocity:-','VEL −'},{'velocity:+','VEL +'}}do
   button('pianoquick:'..op[1],op[2],x+10+(i-1)*(bw+gap),by,bw,34,'panel2')
  end
  return
 end
 if phone then button("pianokeyprev","‹",x+10,by,30,36);control(nil,tostring(p.key or"C"),x+45,by,47,36);button("pianokeynext","›",x+97,by,30,36);button("pianoscaleprev","‹",x+136,by,30,36);control(nil,({["Natural Minor"]="N.MIN",["Harmonic Minor"]="H.MIN",["Melodic Minor"]="M.MIN",["Major Pentatonic"]="MAJ P",["Minor Pentatonic"]="MIN P"})[p.scale] or tostring(p.scale or"Minor"),x+171,by,w-255,36);button("pianoscalenext","›",x+w-44,by,30,36)
 elseif compact then
  local gap=6;local arrowW=30;local keyW=66;local scaleW=math.max(92,w-(arrowW*4+keyW+gap*7+20));local xx=x+10
  button("pianokeyprev","‹",xx,by,arrowW,32);xx=xx+arrowW+gap;control(nil,"KEY "..tostring(p.key or"C"),xx,by,keyW,32);xx=xx+keyW+gap;button("pianokeynext","›",xx,by,arrowW,32);xx=xx+arrowW+gap
  button("pianoscaleprev","‹",xx,by,arrowW,32);xx=xx+arrowW+gap;control(nil,tostring(p.scale or"Natural Minor"),xx,by,scaleW,32);xx=xx+scaleW+gap;button("pianoscalenext","›",xx,by,arrowW,32)
  local half=(w-26)/2;button("pianolock",st.scaleLock and"LOCK ON"or"LOCK OFF",x+10,by+38,half,32,st.scaleLock and"purple"or"panel2");button("pianofold",st.foldToScale and"FOLD ON"or"FOLD OFF",x+16+half,by+38,half,32,st.foldToScale and"cyan"or"panel2")
 else button("pianokeyprev","‹",x+12,by,34,34);control(nil,"KEY "..tostring(p.key or"C"),x+52,by,92,34);button("pianokeynext","›",x+150,by,34,34);button("pianoscaleprev","‹",x+202,by,34,34);control(nil,tostring(p.scale or"Natural Minor"),x+242,by,188,34);button("pianoscalenext","›",x+436,by,34,34);button("pianolock",st.scaleLock and"LOCK ON"or"LOCK OFF",x+488,by,82,34,st.scaleLock and"purple"or"panel2");button("pianofold",st.foldToScale and"FOLD ON"or"FOLD OFF",x+578,by,w-590,34,st.foldToScale and"cyan"or"panel2")end
end
-- Pass886 research-led, project-backed full-size editing surfaces.  Every
-- interactive face below is routed to MusicMakerStudio's original edit model.
local function fxTarget886(sc)
 local p=sc.project or{};local target,source,label={},'','TRACK / NONE'
 if sc.fxTargetType=='bus' then
  local names={'MASTER'};for name in pairs(p.buses or{})do if name~='MASTER'then names[#names+1]=name end end
  table.sort(names,function(a,b)if a=='MASTER'then return true elseif b=='MASTER'then return false else return a<b end end)
  local name=names[math.max(1,math.min(#names,tonumber(sc.fxBusIndex)or 1))]or'MASTER'
  target=(p.buses or{})[name]or{};source='BUS:'..name;label='BUS / '..name
 else
  local tr=(p.tracks or{})[math.max(1,math.min(#(p.tracks or{}),tonumber(sc.fxTrackIndex)or 1))]
  target=tr or{};source=tr and tr.id or'';label='TRACK / '..tostring(tr and tr.name or'NONE')
 end
 local params={'volume','pan','reverb','delay','filter.cutoff'}
 local param=params[math.max(1,math.min(#params,tonumber(sc.autoParamIndex)or 1))]
 if sc.fxTargetType=='bus'and param=='filter.cutoff'then param='volume'end
 return target,source,label,param
end
-- Pass892: editable values share the same limits as the source FX commands.
-- Curves with wide ranges use logarithmic faders; bit depth is discrete.
U.FX_RANGE_892={cutoff={20,18000,'log'},threshold={-60,0},ratio={1,20},attack={.001,5,'log'},release={.001,5,'log'},makeup={-18,18},low={-18,18},mid={-18,18},high={-18,18},rate={.05,20,'log'},depth={0,1},mix={0,1},drive={.1,12},amount={0,1},bits={4,16,'integer'}}
function U.fxFieldNorm892(field,value)
 local q=U.FX_RANGE_892[field];if not q then return .5 end
 local lo,hi=q[1],q[2];value=math.max(lo,math.min(hi,tonumber(value)or lo))
 if q[3]=='log' then return math.max(0,math.min(1,(math.log(value)-math.log(lo))/(math.log(hi)-math.log(lo)))) end
 return math.max(0,math.min(1,(value-lo)/(hi-lo)))
end
function U.fxParamSlider892(fx,field,x,y,w,h)
 if not(fx and field and U.FX_RANGE_892[field]and w>35)then return end
 local unit=U.fxFieldNorm892(field,fx[field]);local sx=x+6;local sw=w-12
 rect(x,y,w,h,'panel2',5,'stroke');rect(sx,y+h*.48,sw,3,'shadow',1)
 rect(sx,y+h*.48,math.max(2,sw*unit),3,'cyan',1)
 rect(sx+sw*unit-3,y+h*.5-5,7,13,'orange',3)
 hits[#hits+1]={id='fxparam:'..tostring(fx.id)..':'..field,kind='fx-param-slider',x=x,y=y,w=w,h=h,sliderX=sx,sliderW=sw,strictTouch=true}
end
-- Pass1064-1068: response of the ACTUAL three-gain, two-one-pole EQ
-- in MusicMaker.processEffectPair; these are fixed crossover filters, not
-- an invented parametric EQ or fake audio spectrum. The 44.1 kHz internal
-- render rate is M.RENDER_RATE and both 220 Hz / 4200 Hz splits match DSP.
function U.eqResponseDb431(fx,freq,rate)
 rate=math.max(8000,tonumber(rate)or 44100)
 freq=math.max(0,math.min(rate*.45,tonumber(freq)or 0))
 local theta=2*math.pi*freq/rate
 local c,si=math.cos(theta),math.sin(theta)
 local function lowpass(cut)
  local a=1-math.exp(-2*math.pi*math.max(20,math.min(rate*.45,cut))/rate)
  local b=1-a;local denom=math.max(1e-12,1-2*b*c+b*b)
  return a*(1-b*c)/denom,-a*b*si/denom
 end
 local lr,li=lowpass(220);local hr,hi=lowpass(4200)
 local lo=10^(math.max(-18,math.min(18,tonumber(fx and fx.low)or 0))/20)
 local mid=10^(math.max(-18,math.min(18,tonumber(fx and fx.mid)or 0))/20)
 local high=10^(math.max(-18,math.min(18,tonumber(fx and fx.high)or 0))/20)
 local re=high+(mid-high)*hr+(lo-mid)*lr
 local im=(mid-high)*hi+(lo-mid)*li
 return math.max(-120,20*math.log(math.max(1e-9,math.sqrt(re*re+im*im)))/math.log(10))
end
function U.eqResponsePlot431(fx,x,y,w,h)
 if not(fx and fx.id and w>=95 and h>=72)then return end
 local gx,gy,gw,gh=x+25,y+11,math.max(65,w-40),math.max(34,h-38)
 rect(x,y,w,h,'shadow',5,'stroke')
 -- Horizontal dB grid and honest fixed-frequency reference ticks.
 for _,db in ipairs({-18,-12,-6,0,6,12,18})do
  local yy=gy+gh*(18-db)/36
  rect(gx,yy,gw,db==0 and 2 or 1,db==0 and'muted'or'panel2',0)
  if db==-12 or db==0 or db==12 then text(string.format('%+d',db),x+3,yy-7,9,'muted',22)end
 end
 local minHz,maxHz=40,16000;local span=math.log(maxHz/minHz)
 for _,hz in ipairs({100,1000,10000})do
  local xx=gx+gw*math.log(hz/minHz)/span
  rect(xx,gy,1,gh,'panel2',0)
  text(hz==100 and'100' or(hz==1000 and'1k'or'10k'),xx-13,gy+gh+9,9,'muted',36)
 end
 local lastX,lastY=nil,nil
 for i=0,96 do
  local frac=i/96;local freq=minHz*math.exp(span*frac)
  local dB=U.eqResponseDb431(fx,freq,44100)
  local xx,yy=gx+frac*gw,gy+gh*(18-math.max(-18,math.min(18,dB)))/36
  if lastX then color('cyan');G.setLineWidth(scale(1.7));G.line(px(lastX),py(lastY),px(xx),py(yy))end
  lastX,lastY=xx,yy
 end
 local bands={{'low',.14,'LOW'},{'mid',.49,'MID'},{'high',.85,'HIGH'}}
 for _,b in ipairs(bands)do
  local v=math.max(-18,math.min(18,tonumber(fx[b[1]])or 0))
  local xx=gx+gw*b[2];local yy=gy+gh*(18-v)/36
  rect(xx-11,yy-7,22,14,b[1]=='low'and'purple'or(b[1]=='high'and'green'or'orange'),5,'stroke')
  text(b[3],xx-19,math.max(y+1,yy-22),9,'text',38)
  -- Control gain node Y means -18..+18 dB, NOT a Q/frequency control.
  hits[#hits+1]={id='eqnode431:'..tostring(fx.id)..':'..b[1],
    kind='eq431-node',field=b[1],x=xx-17,y=yy-18,w=34,h=36,
    graphY=gy,graphH=gh,strictTouch=true}
 end
end
local FX_FIELDS_886={lowpass={'cutoff'},highpass={'cutoff'},eq={'low','mid','high'},compressor={'threshold','ratio','attack','release','makeup'},chorus={'rate','depth','mix'},distortion={'drive'},saturation={'amount'},bitcrusher={'bits'},sidechain={'amount','release'}}
local function fxNorm886(param,v)
 v=tonumber(v)or 0
 if param=='pan'then return math.max(0,math.min(1,(v+1)/2))end
 if param=='volume'then return math.max(0,math.min(1,v/1.5))end
 if param=='filter.cutoff'then return math.max(0,math.min(1,(math.log(math.max(20,v))-math.log(20))/(math.log(18000)-math.log(20))))end
 return math.max(0,math.min(1,v))
end
-- The approved full-resolution plot must use exactly the interpolation that
-- MusicMaker.automationAt() uses for playback.  Pass892 rendered every
-- automation type as a straight line, misleading for HOLD/EASE/SCURVE.
U.fxCurveCore893=nil
function U.fxCurveFraction893(a,frac)
 if not U.fxCurveCore893 and V and type(V.require)=='function' then
  local ok,core=pcall(V.require,'MusicMaker')
  if ok and core and type(core.automationCurveFraction)=='function' then U.fxCurveCore893=core end
 end
 if U.fxCurveCore893 then return U.fxCurveCore893.automationCurveFraction(a.curve,frac,a.tension)end
 return frac
end
function U.fxOrderControls893(selected,index,count,x,y,w,h)
 local gap=4;local side=math.max(36,math.floor(w*.26));local middle=w-2*side-2*gap
 button('fxorder:up','UP',x,y,side,h,'panel2',not selected or index<=1)
 button('advaction:29',selected and(selected.enabled==false and'ENABLE FX'or'BYPASS FX')or'BYPASS',x+side+gap,y,middle,h,'panel2',not selected)
 button('fxorder:down','DOWN',x+w-side,y,side,h,'panel2',not selected or index>=count)
end
function U.fxCurveControls893(sc,pts,x,y,w,h,phone)
 local gap=5
 local unit=math.floor((w-3*gap)/4)
 local q=pts[math.max(1,math.min(#pts,tonumber(sc.autoPointIndex)or 1))]
 local count=0
 if sc.autoPointSelected then
  for _,pt in ipairs(pts)do if sc.autoPointSelected[pt.id]then count=count+1 end end
 end
 local wide=unit>=106
 local label=sc.fxPointSelect593 and 'DONE' or 'SELECT'
 if count>0 then label=label..' '..count end
 button('advaction:19',wide and 'PARAMETER' or 'PARAM',x,y,unit,h,'panel2')
 button('advaction:20',wide and '+ POINT @ PLAY' or '+ POINT',x+unit+gap,y,unit,h,'cyan',false)
 button('fxcurve:next',q and ((wide and 'SHAPE ' or '')..tostring(q.curve or 'linear'):upper()) or 'SHAPE',x+2*(unit+gap),y,unit,h,q and 'purple' or 'panel2',not q)
 button('fxgroup:toggle593',label,x+3*(unit+gap),y,w-3*(unit+gap),h,sc.fxPointSelect593 and 'cyan' or 'panel2',#pts==0 and not sc.fxPointSelect593)
end
local function fxAutomationPlot886(sc,pts,param,x,y,w,h)
 rect(x,y,w,h,'shadow',4,'stroke')
 for i=1,4 do local xx=x+(i-1)*w/4;rect(xx,y,1,h,'panel2',0);local yy=y+(i-1)*h/4;rect(x,yy,w,1,'panel2',0)end
 -- A single duration is shared by drawing AND gesture time mapping. The
 -- old fallback counted only arrangement and drifted on audio/region songs.
 local dur=tonumber(sc.approvedSongDuration)
 if not (dur and dur>0 and dur<math.huge) then dur=1 end
 -- A click inserts a real automation point at the clicked time/value.
 hits[#hits+1]={id='fxgraph',kind='fx-graph',x=x,y=y,w=w,h=h,strictTouch=true}
 for i=1,#pts-1 do
  local a,b=pts[i],pts[i+1]
  local t1,t2=tonumber(a.time)or 0,tonumber(b.time)or 0
  local v1,v2=tonumber(a.value)or 0,tonumber(b.value)or 0
  local x1=x+math.max(0,math.min(1,t1/dur))*w
  local x2=x+math.max(0,math.min(1,t2/dur))*w
  local y1=y+(1-fxNorm886(param,v1))*h
  local y2=y+(1-fxNorm886(param,v2))*h
  local flat=(tostring(a.curve or'linear'):lower()=='linear'and math.abs(tonumber(a.tension)or 0)<.0001)
  local slices=flat and 1 or math.max(4,math.min(24,math.ceil(math.abs(x2-x1)/9)))
  color('cyan');G.setLineWidth(math.max(1.2,s*1.45))
  local lastx,lasty=x1,y1
  for step=1,slices do
   local f=step/slices;local unit=U.fxCurveFraction893(a,f)
   local xx=x1+(x2-x1)*f
   local yy=y+(1-fxNorm886(param,v1+(v2-v1)*unit))*h
   G.line(px(lastx),py(lasty),px(xx),py(yy));lastx,lasty=xx,yy
  end
  -- HOLD segments jump at the next breakpoint. A simple diagonal suggests
  -- a fade where the actual renderer holds the previous value.
  if tostring(a.curve or'linear'):lower()=='hold'and math.abs(y2-lasty)>.5 then
   G.line(px(x2),py(lasty),px(x2),py(y2))
  end
  local pid=type(a.id)=='string'and a.id or''
  if not sc.fxPointSelect593 and (i==(sc.autoPointIndex or 1)or(sc.autoPointSelected or{})[pid])and tostring(a.curve or'linear'):lower()~='hold' and x2>x1+5 then
   local midpoint=U.fxCurveFraction893(a,.5)
   local hx=x1+(x2-x1)*.5;local hy=y+(1-fxNorm886(param,v1+(v2-v1)*midpoint))*h
   color('orange');G.circle('line',px(hx),py(hy),scale(4))
   hits[#hits+1]={id='fxsegment:'..i,kind='fx-segment-handle',x=hx-8,y=hy-8,w=16,h=16,strictTouch=true}
  end
 end
 text('0s',x+5,y+h-15,9,'muted',24)
 local endLabel=dur<.001 and '<1ms' or dur<1 and string.format('%.0fms',dur*1000) or string.format('%.1fs',dur)
 text(endLabel,x+w-48,y+h-15,9,'muted',45)
 for i,q in ipairs(pts)do local xx=x+math.max(0,math.min(1,(tonumber(q.time)or 0)/dur))*w;local yy=y+(1-fxNorm886(param,q.value))*h
  local selected=sc.autoPointSelected and sc.autoPointSelected[q.id]
  if selected then
   G.setLineWidth(math.max(1.4,s*1.6));color('cyan');G.circle('line',px(xx),py(yy),scale(7.5))
  end
  color(selected and 'orange' or (not sc.fxPointSelect593 and i==(sc.autoPointIndex or 1) and 'orange' or 'purple'))
  G.circle('fill',px(xx),py(yy),scale(4.5))
  hits[#hits+1]={id='fxpoint:'..i,x=xx-8,y=yy-8,w=16,h=16,strictTouch=true}
 end
end
-- Rack Map is a source browser. The rack, bypass, routing and automation
-- objects belong to MusicMaker. A row uses the actual track ID or bus name.
function U.rackMap1173(sc,x,y,w,h,phone)
 local p=sc.project
 local tracks,buses=p.tracks or {},{"MASTER"}
 for name in pairs(p.buses or {}) do if name~="MASTER"then buses[#buses+1]=name end end
 table.sort(buses,function(a,b)return a~=b and (a=="MASTER"or b~="MASTER"and a<b)end)
 local cols=w>640 and 2 or 1
 local rows=math.max(1,math.min(6,math.floor((h-98)/52)))
 local n=rows*cols
 local pages=math.max(1,math.ceil((#tracks+#buses)/n))
 local page=math.min(pages,math.max(1,sc.fxRackPage1173 or 1))
 local cw=(w-24-8*(cols-1))/cols
 local rh=math.min(82,(h-92)/rows)
 local by=y+h-43
 text('Tracks and buses',x+14,y+10,phone and 14 or 18,'text',w-135)
 button('fxrack:toggle','Close map',x+w-119,y+6,107,32,'panel3')
 for j=1,n do
  local ix=(page-1)*n+j
  local bus=buses[ix-#tracks]
  local channel=tracks[ix] or (bus and (p.buses or {})[bus])
  if not (channel or bus) then break end
  channel=channel or {}
  local xx=x+12+((j-1)%cols)*(cw+8)
  local yy=y+44+math.floor((j-1)/cols)*rh
  local k=U.trackPet(not bus and channel or nil,ix)
  local pigment=U.pigments[k]
  rect(xx,yy,cw,rh-5,'panel2',5,'stroke')
  rect(xx,yy+4,3,rh-13,pigment,1)
  local sz=math.min(38,rh-14)
  U.pet(k,xx+8,yy+(rh-5-sz)/2,sz)
  local tx=xx+sz+14;local limit=cw-sz-64
  local name=tostring(bus or channel.name or channel.id)
  local out=bus and (bus=='MASTER' and 'Output' or 'Bus')or tostring(channel.bus or 'MASTER')
  local chain=channel.effects or {}
  local count=0;local broken=false
  for _,effect in ipairs(chain) do
   if effect.enabled~=false then count=count+1 end
   if effect.type=='sidechain'and effect.sourceTrackId then
    local found=false
    for _,tr in ipairs(tracks) do if tr.id==effect.sourceTrackId then found=true;break end end
    if not found then broken=true end
   end
  end
  local warning=broken and 'Missing key' or not bus and out~='MASTER' and not (p.buses or {})[out] and 'Missing bus'
  local label=warning or (channel.mute and 'Muted' or channel.solo and 'Solo' or out)
  text(name,tx,yy+5,phone and 13 or 15,'text',limit)
  text(label..(#chain>0 and ('   /   '..count..' of '..#chain..' FX on')or rh<67 and '   /   Dry' or ''),tx,yy+rh*.43,phone and 11 or 12,warning and 'rose' or pigment,limit)
  if rh>=67 then
   local line=''
   for i=1,math.min(4,#chain)do
    local q=chain[i]
    line=line..(i>1 and '  ›  'or'')..(q.enabled==false and '('..q.type..')'or q.type)
   end
   text(line==''and 'No inserts' or line,tx,yy+rh-23,11,'muted',limit)
  end
  text('›',xx+cw-27,yy+(rh-23)/2,18,'yellow',22)
  hits[#hits+1]={id='fxrack:'..(bus and 'bus:'..bus or 'track:'..channel.id),x=xx,y=yy,w=cw,h=rh-5,strictTouch=true}
 end
 button('fxrack:prev','‹ Prev',x+12,by,82,34,'panel2',page<=1)
 text(page..' / '..pages,x+w*.5-24,by+8,14,'yellow',66)
 button('fxrack:next','Next ›',x+w-94,by,82,34,'panel2',page>=pages)
end

local function fxWorkbench886(sc,x,y,w,h,phone)
 local p=sc.project or{};premiumPanel(x,y,w,h,'purple')
 if sc.project and sc.fxRackPage1173 then U.rackMap1173(sc,x,y,w,h,phone);return end
 local mapX=x+w-116-(not phone and w>=760 and 360 or 0)
 text(phone and 'FX / Automation' or 'FX / Automation editor',x+12,y+10,phone and 16 or 20,'text',mapX-x-17)
 button('fxrack:toggle','Rack Map',mapX,y+6,102,31,'purple',not sc.project)
 if not phone and w>=760 then
  local start=x+w-363
  button('proctx1030:MIXER','TO MIXER',start,y+7,112,30,'panel2')
  button('proctx1030:MELODY','TO PIANO',start+119,y+7,112,30,'panel2')
  button('proctx1030:SAMPLER','SOUNDS',start+238,y+7,112,30,'panel2')
 end
 if not sc.project then text('CREATE A PROJECT TO EDIT EFFECTS',x+12,y+68,14,'muted',w-24);return end
 local target,source,targetLabel,param=fxTarget886(sc);local fx=target.effects or{};local compact=not phone and h<320
 button('advaction:1',sc.fxTargetType=='bus'and'BUS TARGET'or'TRACK TARGET',x+12,y+42,phone and 137 or 150,phone and 30 or 32,'panel2')

 local selectX=x+(phone and 155 or 171);local routeW=phone and 72 or 112
 button('advaction:2',targetLabel,selectX,y+42,w-(selectX-x)-routeW-18,phone and 30 or 32,'cyan')
 button('mixrouting482',sc.fxRouting482 and 'CLOSE' or 'KEY / AUX',x+w-routeW-12,y+42,routeW,phone and 30 or 32,'purple')
 local index=math.max(1,math.min(#fx,tonumber(sc.fxEffectIndex)or 1));local selected=fx[index]
 if selected and tostring(selected.type or''):lower()=='eq' and sc.fxEqView431~='AUTO' then sc.fxPointSelect593=nil end
 if sc.fxRouting482 then
  local col=math.floor((w-33)/2);local xx=x+12;local yy=y+82;local row=compact and 28 or 39
  local function cell(id,label,c,r,disabled)
   button('mixrouting482:'..id,label,xx+c*(col+8),yy+r*row,col,row-3,'panel2',disabled)
  end
  local duck=selected and selected.type=='sidechain';local keyLabel='AUTO KICK'
  if duck and selected.sourceTrackId then
   keyLabel='MISSING TRACK'
   for _,tr in ipairs(sc.project.tracks or {})do if tr.id==selected.sourceTrackId then keyLabel=tr.name;break end end
  end
  cell('add','+ AUDIO SIDECHAIN',0,0);cell('mode',duck and ('MODE: '..(selected.detector or 'RHYTHM')) or 'MODE',1,0,not duck)
  cell('source','KEY: '..keyLabel,0,1,not duck);cell('tap','TAP: '..(duck and selected.keyTap or 'POST')..' FADER',1,1,not duck)
  cell('listen',(sc.beatsPreviewJob or sc.beatsPreview) and 'STOP KEY' or 'LISTEN TO KEY',0,2,not duck or not selected.sourceTrackId)
  local sent=target.sends or {};local busTarget=sc.fxTargetType=='bus'
  cell('return','SEND TO '..(sent.auxBus or 'AUX RETURN'),1,2,busTarget)
  local level=math.floor((sent.auxAmount or 0)*100+.5)
  cell('less','AUX −  '..level..'%',0,3,busTarget);cell('more','AUX +  '..level..'%',1,3,busTarget)
  if duck and selected.detector=='AUDIO' then
   local t=sc.transport;local trace=t and t.render and t.render.meterTrace
   local bins=trace and trace.reduction and trace.reduction[selected.id]
   if bins then
    local now=t:tell();local current=math.min(#bins,math.max(1,math.floor(now*trace.rate/trace.binFrames)+1))
    text(string.format('GAIN REDUCTION  %.1f dB',bins[current] or 0),xx,yy+4*row+2,12,'cyan',w-24)
    local baseY=yy+4*row+35;local width=w-24
    for i=1,48 do local idx=math.floor((i-1)*#bins/48)+1;local v=math.min(12,bins[idx] or 0)
     rect(xx+(i-1)*width/48,baseY-v,width/48-1,math.max(1,v),'cyan')
    end
   else text('PLAY ARRANGEMENT FOR GAIN REDUCTION',xx,yy+4*row+6,12,'muted',w-24) end
  end
  return
 end
 local fields=selected and FX_FIELDS_886[tostring(selected.type or''):lower()]or{}
 local field=fields[math.max(1,math.min(#fields,tonumber(sc.fxParamIndex)or 1))]
 if phone and not compact then
  text('EFFECT CHAIN',x+12,y+83,12,'muted',w-24)
  local page=math.max(1,tonumber(sc.fxChainFirst)or 1);page=math.min(page,math.max(1,#fx-1))
  for slot=1,2 do local i=page+slot-1;local q=fx[i]
   if q then button('fxselect:'..i,tostring(q.type or'FX'):upper()..(q.enabled==false and' OFF'or''),x+12+(slot-1)*(w-30)/2,y+102,(w-35)/2,38,i==index and'purple'or'panel2')end
  end
  if #fx>2 then button('fxchainprev','‹',x+12,y+143,37,25,'panel2',page==1);button('fxchainnext','›',x+w-49,y+143,37,25,'panel2',page+1>=#fx)end
  button('fxquick:eq','+ EQ',x+56,y+143,80,26,'purple');button('fxquick:compressor','+ COMP',x+143,y+143,100,26,'cyan')
  text(selected and(tostring(selected.type):upper()..' / PARAMETER')or'NO EFFECT SELECTED',x+12,y+178,12,'muted',w-24)
  button('advaction:15',field and field:upper()or'SELECT PARAM',x+12,y+198,w-121,33,'panel2',not selected)
  button('advaction:17','−',x+w-101,y+198,42,33,'panel2',not field);button('advaction:16','+',x+w-54,y+198,42,33,'cyan',not field)
  text(field and string.format('%s = %.2f',field:upper(),tonumber(selected[field])or 0)or'ADD AN EFFECT TO EDIT',x+12,y+233,12,'cyan',w-24)
  U.fxParamSlider892(selected,field,x+12,y+249,w-24,19)
  U.fxOrderControls893(selected,index,#fx,x+12,y+273,w-24,26)
  local eqMode=selected and tostring(selected.type or''):lower()=='eq'
  local showEq=eqMode and sc.fxEqView431~='AUTO'
  text(eqMode and(showEq and'EQ / FIXED 220 Hz + 4.2 kHz'or'AUTOMATION / '..param:upper())or'AUTOMATION / '..param:upper(),x+12,y+310,11,'text',w-137)
  if eqMode then button('fxeqmode:toggle431',showEq and'SHOW AUTO'or'SHOW EQ',x+w-118,y+303,106,32,'purple')end
  if not showEq then U.fxCurveControls893(sc,(target.automation or{})[param]or{},x+12,y+338,w-24,26,true)
  else
   text(selected.enabled==false and'BYPASS ON / SAVED CURVE' or 'DRAG LOW / MID / HIGH  •  GAIN ONLY',x+12,y+338,10,'muted',w-130)
   button('fxeqflat431','FLAT',x+w-88,y+331,76,29,'panel2')
  end
  local gy=y+375;local gh=math.max(44,h-(gy-y)-18)
  if showEq then U.eqResponsePlot431(selected,x+12,gy,w-24,gh)
  else fxAutomationPlot886(sc,(target.automation or{})[param]or{},param,x+12,gy,w-24,gh)end
  return
 end
 local left=math.max(150,math.floor(w*.27));local rightStart=x+left+15;local mid=math.max(165,math.floor(w*.29));local gX=rightStart+mid+9;local gW=math.max(70,x+w-11-gX)
 local top=y+87;local innerH=h-(top-y)-12
 text('EFFECT CHAIN',x+12,top-5,compact and 11 or 13,'muted',left-16)
 -- Short chains no longer reserve six inert button rows. Reserve one row
 -- for a real empty-chain explanation; existing +EQ/+COMP remain user actions.
 local maxRows=compact and 3 or math.max(3,math.min(6,math.floor((innerH-85)/37)))
 local listCount=math.max(1,math.min(maxRows,#fx))
 local page=math.max(1,math.min(tonumber(sc.fxChainFirst)or 1,math.max(1,#fx-listCount+1)))
 if #fx==0 then
  -- Keep the empty-chain explanation clear of the real +EQ/+COMP hit row;
  -- original Pass1035 evidence showed the second hint overlapping those buttons.
  rect(x+10,top+21,left-9,31,'shadow',5,'stroke')
  text('NO INSERTS YET',x+20,top+28,13,'text',left-27)
 end
 for slot=1,listCount do local i=page+slot-1;local q=fx[i];if q then
  button('fxselect:'..i,string.format('%02d %s%s',i,tostring(q.type or'FX'):upper(),q.enabled==false and' OFF'or''),x+10,top+21+(slot-1)*(compact and 31 or 38),left-9,compact and 27 or 34,i==index and'purple'or'panel2')
 end end
 local chainBottom=top+22+listCount*(compact and 31 or 38)
 if chainBottom+26<y+h then button('fxquick:eq','+ EQ',x+10,chainBottom,left*.46,compact and 25 or 30,'purple');button('fxquick:compressor','+ COMP',x+16+left*.46,chainBottom,left*.46,compact and 25 or 30,'cyan')end
 if #fx>listCount and chainBottom+58<y+h then button('fxchainprev','‹ PREV',x+10,chainBottom+35,(left-15)/2,26,'panel2',page==1);button('fxchainnext','NEXT ›',x+17+(left-15)/2,chainBottom+35,(left-15)/2,26,'panel2',page+listCount-1>=#fx)end
 text('SELECTED EFFECT',rightStart,top-5,compact and 11 or 13,'muted',mid-12)
 text(selected and tostring(selected.type or'FX'):upper()or'NONE',rightStart,top+20,compact and 13 or 17,selected and'cyan'or'muted',mid-14)
 if not compact then
  -- Reveal the whole selected plugin parameter rack at once, like a DAW's
  -- Device/FX inspector. The chosen row is still edited by original handlers.
  local selectedRow=tonumber(sc.fxParamIndex)or 1
  if not selected then
   rect(rightStart,top+48,mid-12,150,'shadow',6,'stroke')
   text('NO INSERT SELECTED',rightStart+10,top+60,14,'text',mid-32)
   text('01   ADD EQ OR COMP',rightStart+10,top+97,12,'cyan',mid-32)
   text('02   SELECT AN INSERT',rightStart+10,top+123,12,'muted',mid-32)
   text('03   SHAPE ITS SOUND',rightStart+10,top+149,12,'muted',mid-32)
   text('Automation stays available',rightStart+10,top+177,11,'muted',mid-32)
  end
  for i,fname in ipairs(fields)do
   local fy=top+47+(i-1)*34
   if fy+30<y+h-95 then
    local val=tonumber(selected and selected[fname])or 0
    button('fxfield:'..i,string.format('%s  %.3g',fname:upper(),val),rightStart,fy,mid-12,30,i==selectedRow and'cyan'or'panel2')
   end
  end
  if selected then
   local actionY=top+math.max(85,#fields*34+58)
   actionY=math.min(actionY,y+h-85)
   U.fxParamSlider892(selected,field,rightStart,actionY,mid-12,18)
   button('advaction:17','−',rightStart,actionY+22,(mid-20)/2,26,'panel2',not field)
   button('advaction:16','+',rightStart+(mid-20)/2+6,actionY+22,(mid-20)/2,26,'cyan',not field)
   U.fxOrderControls893(selected,index,#fx,rightStart,actionY+51,mid-12,27)
  end
 else
  button('advaction:15',field and field:upper()or'PARAMETER',rightStart,top+48,mid-12,29,'panel2',not field)
  local fieldV=field and tonumber(selected[field]);text(field and(string.format('%s / %.3g',field:upper(),fieldV or 0))or'ADD AN EFFECT',rightStart,top+85,10,'text',mid-10)
  U.fxParamSlider892(selected,field,rightStart,top+100,mid-12,17)
  button('advaction:17','−',rightStart,top+119,mid*.45,25,'panel2',not field)
  button('advaction:16','+',rightStart+mid*.47,top+119,mid*.45,25,'cyan',not field)
  if top+169<y+h then U.fxOrderControls893(selected,index,#fx,rightStart,top+148,mid-12,25)end
 end
 local isEq=selected and tostring(selected.type or''):lower()=='eq'
 local showEq=isEq and sc.fxEqView431~='AUTO'
 if isEq then
  text(showEq and '3-BAND DSP RESPONSE' or ('AUTOMATION / '..param:upper()),gX,top-5,compact and 10 or 12,'muted',gW-109)
  button('fxeqmode:toggle431',showEq and'SHOW AUTO' or 'SHOW EQ',gX+gW-105,top-11,102,compact and 24 or 28,'cyan')
 else text('AUTOMATION / '..param:upper(),gX,top-5,compact and 11 or 13,'muted',gW-4) end
 if showEq then
  text(selected.enabled==false and'BYPASSED / SAVED CURVE ONLY' or 'FIXED 220 Hz / 4.2 kHz SPLITS',gX,top+25,10,'muted',gW-83)
  button('fxeqflat431','FLAT',gX+gW-75,top+17,72,compact and 23 or 28,'panel2')
 else U.fxCurveControls893(sc,(target.automation or{})[param]or{},gX,top+19,gW,compact and 26 or 31,false)end
 local graphY=top+(compact and 57 or 63);local graphH=math.max(30,y+h-graphY-18)
 local points=(target.automation or{})[param]or{}
 if showEq then U.eqResponsePlot431(selected,gX,graphY,gW,graphH)
 else fxAutomationPlot886(sc,points,param,gX,graphY,gW,graphH)end
 if not showEq and #points==0 and graphH>=100 and gW>=200 then
  -- Read-only instructional overlay. The full graph hit rectangle below is
  -- deliberately retained: a click still writes through the original model.
  text('NO AUTOMATION POINTS',gX+13,graphY+25,14,'text',gW-28)
  text('Choose + POINT @ PLAY',gX+13,graphY+54,12,'cyan',gW-28)
  text('or click the graph to draw',gX+13,graphY+76,11,'muted',gW-28)
 end
end
function U.masterFocusMeters919(sc,x,y,w,h,phone)
 local p=sc.project or{};local mm=V.require('MusicMaker')
 local has,why=mm.masterAnalysisStatus(p);local a=has and p.masterAnalysis or{}
 local r=a.r128Standard;local compact=(not phone and h<330)
 local label=phone and'ANALYSIS VIEW'or'MASTER / METER FOCUS'
 text(label,x+14,y+13,phone and 15 or 20,'text',w-(phone and 129 or 190))
 button('proworkfocus',phone and'TOOLS'or'FULL MASTER TOOLS',x+w-(phone and 94 or 171),y+8,phone and 82 or 155,phone and 34 or 35,'cyan')
 text(not has and p.masterAnalysis and why or 'ESTIMATES / NOT CERTIFIED',x+14,y+50,phone and 10 or 12,not has and p.masterAnalysis and'orange'or'muted',w-28)
 local rows={
  {r and'INTEGRATED LUFS'or'LOUDNESS EST',r and r.integratedLUFS or a.loudnessEstimateDb,r and' LUFS'or' dB'},
  {r and(r.truePeakDbTPHi and'8X PEAK EST'or'4X PEAK EST')or'PEAK EST',r and(r.truePeakDbTPHi or r.truePeakDbTP4x)or a.truePeakEstimateDb,r and' dBTP*'or' dB'},
  {'DYNAMIC RANGE EST',a.dynamicRangeEstimateDb or a.crestDb,' dB'},
  {'LOUDNESS RANGE EST',a.loudnessRangeEstimateDb,' dB'}
 }
 local cols=phone and 2 or 4;local gap=7;local cardW=(w-28-(cols-1)*gap)/cols
 local cardH=compact and 60 or(phone and 71 or 82);local top=y+72
 for i,q in ipairs(rows)do
  local col=(i-1)%cols;local row=math.floor((i-1)/cols)
  local xx=x+14+col*(cardW+gap);local yy=top+row*(cardH+gap)
  rect(xx,yy,cardW,cardH,'panel2',6,'stroke')
  text(q[1],xx+7,yy+9,phone and 9 or 11,'muted',cardW-12)
  local v=has and tonumber(q[2]);local shown=v and string.format('%.1f%s',v,q[3])or'RUN ANALYSIS'
  text(shown,xx+7,yy+(compact and 30 or 35),phone and 14 or 18,v and'green'or'muted',cardW-12)
 end
 local plotY=top+(phone and 2*(cardH+gap)or cardH)+12
 local controlsY=y+h-(compact and 40 or 57)
 local plotH=math.max(28,controlsY-plotY-12)
 local gx=x+14;local gw=(w-36)*.6;local sx=gx+gw+8;local sw=w-36-gw
 rect(gx,plotY,gw,plotH,'shadow',5,'stroke')
 rect(sx,plotY,sw,plotH,'shadow',5,'stroke')
 local wave=a.waveform or{}
 if #wave==0 then text('WAVEFORM PENDING',gx+8,plotY+plotH*.42,phone and 10 or 12,'muted',gw-16)
 else
  local cy=plotY+plotH*.5;local amp=plotH*.42
  for i,v in ipairs(wave)do local bx=gx+4+(i-1)*(gw-8)/#wave
   color('green');G.setLineWidth(math.max(1,s))
   G.line(px(bx),py(cy-(tonumber(v[2])or 0)*amp),px(bx),py(cy-(tonumber(v[1])or 0)*amp))
  end
 end
 local spectrum=a.spectrum or{}
 if #spectrum==0 then text('SPECTRUM PENDING',sx+7,plotY+plotH*.42,phone and 9 or 11,'muted',sw-14)
 else for i,v in ipairs(spectrum)do local ww=(sw-8)/#spectrum;local amp=math.max(1,(plotH-12)*math.max(0,math.min(1,tonumber(v)or 0)))
  rect(sx+4+(i-1)*ww,plotY+plotH-5-amp,math.max(1,ww-2),amp,'cyan',1)
 end end
 local half=(w-35)/2
 button('masteraction:analyze',has and'RE-ANALYZE'or'ANALYZE MIX',x+12,controlsY,half,compact and 31 or 40,'green',sc.masterJob~=nil)
 button('masteraction:preview','PREVIEW PLAN',x+20+half,controlsY,half,compact and 31 or 40,'cyan',not has or sc.masterJob~=nil)
end
local function masterWorkbench886(sc,x,y,w,h,phone)
 local p=sc.project or{};premiumPanel(x,y,w,h,'green')
 if not sc.project then text('CREATE A PROJECT FIRST',x+13,y+72,13,'muted',w-26);return end
 if sc.proMasterFocus then U.masterFocusMeters919(sc,x,y,w,h,phone);return end
 text(phone and'MASTER'or'MASTER / ANALYSIS',x+13,y+12,phone and 17 or 22,'text',w-(phone and 132 or 205))
 button('proworkfocus',phone and'METER VIEW'or'LARGE METER VIEW',x+w-(phone and 111 or 172),y+8,phone and 98 or 157,phone and 34 or 35,'cyan')
 local mm=V.require('MusicMaker');local has,why=mm.masterAnalysisStatus(p)
 local a=has and p.masterAnalysis or{};local plan=has and sc.masterPlanPreview or nil
 local compactWide=not phone and h<330
 local top=y+(compactWide and 45 or 56)
 text(not has and p.masterAnalysis and why or 'SOURCE-BASED MASTER METRICS',x+14,top,phone and 11 or 13,not has and p.masterAnalysis and'orange'or'muted',w-28)
 -- Pass908: show real K-weighted/gated integrated LUFS separately from the
 -- old unweighted estimate. 4x FIR peak is an estimate, not certified dBTP.
 local r128=a.r128Standard
 local names={{r128 and'INTEGRATED LUFS'or'LOUDNESS EST',r128 and r128.integratedLUFS or(not r128 and(a.loudnessEstimateDb or a.rmsDb)),r128 and' LUFS'or' dB'},
  {r128 and(r128.truePeakDbTPHi and'8X TRUE PEAK EST'or'4X TRUE PEAK EST')or'TRUE PEAK EST',r128 and(r128.truePeakDbTPHi or r128.truePeakDbTP4x) or(not r128 and(a.truePeakEstimateDb or a.peakDb)),r128 and' dBTP*'or' dB'},
  {'DYNAMIC RANGE EST',a.dynamicRangeEstimateDb or a.crestDb,' dB'},{'LOUDNESS RANGE EST',a.loudnessRangeEstimateDb,' dB'}}
 local columns=phone and 2 or 4;local cardW=(w-32-(columns-1)*7)/columns;local cardH=compactWide and 58 or(phone and 70 or 90);local startY=top+(compactWide and 24 or 25)
 for i,q in ipairs(names)do local col=(i-1)%columns;local row=math.floor((i-1)/columns);local cx=x+14+col*(cardW+7);local cy=startY+row*(cardH+8);rect(cx,cy,cardW,cardH,'panel2',6,'stroke')
  text(q[1],cx+8,cy+9,compactWide and 10 or(phone and 9 or 11),'muted',cardW-14)
  text(has and q[2] and string.format('%.1f%s',q[2],q[3])or'ANALYZE',cx+8,cy+(compactWide and 31 or 35),compactWide and 13 or(phone and 14 or 19),has and q[2]and'green'or'muted',cardW-14)
 end
 local actionY=startY+(phone and 2*(cardH+8)or cardH+12)+(compactWide and 8 or 12)
 local bw=(w-35)/2;local actionH=compactWide and 32 or(phone and 40 or 43);local actionStep=compactWide and 38 or 49
 button('masteraction:analyze',has and'RE-ANALYZE MIX'or'ANALYZE MIX',x+12,actionY,bw,actionH,'green',sc.masterJob~=nil)
 button('masteraction:target','MASTER TARGET',x+19+bw,actionY,bw,actionH,'panel2',sc.masterJob~=nil)
 button('masteraction:preview','PREVIEW MASTER PLAN',x+12,actionY+actionStep,bw,actionH,'cyan',not has or sc.masterJob~=nil)
 button('masteraction:apply','APPLY REVIEWED PLAN',x+19+bw,actionY+actionStep,bw,actionH,plan and'orange'or'panel2',not plan or sc.masterJob~=nil)
 local infoY=actionY+(compactWide and 81 or 109)
 rect(x+12,infoY,w-24,math.max(60,y+h-infoY-13),'shadow',6,'stroke')
 text(plan and'MASTER PLAN READY / REVIEW BEFORE APPLY'or(has and'ANALYSIS COMPLETE / PREVIEW BEFORE APPLY'or(p.masterAnalysis and'HISTORICAL READING / RE-ANALYZE'or'NO ANALYSIS YET')),x+22,infoY+11,phone and 11 or 14,plan and'green'or(not has and p.masterAnalysis and'orange'or'muted'),w-44)
 local method=has and tostring(a.meterConfidence or a.meterMethod or'ESTIMATED')or'NOT ANALYZED'
 text(r128 and(phone and('BS.1770 / '..(r128.truePeakDbTPHi and'8X'or'4X')..' EST / UNCERTIFIED')or('METER: BS.1770-5 / '..(r128.truePeakDbTPHi and'8X'or'4X')..' PEAK EST / NOT CERTIFIED'))or('METER: '..method..' / NOT CERTIFIED LUFS'),x+22,infoY+36,phone and 10 or 12,'muted',w-44)
 local graphY=infoY+(phone and 60 or 55)
 local graphH=compactWide and 0 or math.min(phone and 77 or 55,math.max(0,y+h-graphY-12))
 if graphH>22 then
  local gx=x+22;local gw=(w-55)*.58;local sx=gx+gw+15;local sw=(w-55)*.42
  rect(gx,graphY,gw,graphH,'panel2',3);rect(sx,graphY,sw,graphH,'panel2',3)
  local wave=a.waveform or{};local bins=#wave
  if bins>0 then
   local cy=graphY+graphH*.5;local hh=graphH*.42
   for i,v in ipairs(wave)do
    local xx=gx+3+(i-1)*(gw-6)/bins;local lo=tonumber(v[1])or 0;local hi=tonumber(v[2])or 0
    color('green');G.setLineWidth(math.max(.8,s));G.line(px(xx),py(cy-hi*hh),px(xx),py(cy-lo*hh))
   end
  else text(phone and 'NO WAVEFORM' or 'WAVEFORM WAITING',gx+6,graphY+graphH*.40,9,'muted',gw-12)end
  local spectral=a.spectrum or{};local count=#spectral
  if count>0 then
   for i,v in ipairs(spectral)do local ww=(sw-7)/count;local bh=math.max(1,(graphH-11)*math.max(0,math.min(1,tonumber(v)or 0)))
    rect(sx+3+(i-1)*ww,graphY+graphH-4-bh,math.max(1,ww-2),bh,'cyan',1)
   end
  else text(phone and 'NO SPECTRUM' or 'SPECTRUM WAITING',sx+6,graphY+graphH*.4,9,'muted',sw-12)end
 end
 if not phone and infoY+145<y+h then
  text('A/B  •  ' ..tostring(p.master and p.master.preset or'BALANCED')..'  •  '..tostring(p.master and p.master.target or'PROJECT'),x+22,infoY+63,12,'cyan',w-44)
  button('masteraction:preset','CYCLE MASTER PRESET',x+22,infoY+90,math.min(245,w*.36),30,'panel2')
  button('masteraction:reference','REFERENCE SOURCE',x+277,infoY+90,math.min(215,w*.34),30,'panel2')
 end
end
-- Pass955: authoring and rehearsal surfaces operate on the original editable
-- lightshow project. The score is explicitly not a simulated world framebuffer.
function U.lightStudioInspector955(sc,x,y,w,h,phone)
 local p=sc.project;local cues=p.lightshow.cues or{};local selected=cues[math.max(1,math.min(#cues,tonumber(sc.lightCueIndex)or 1))]
 local compact=not phone and h<325;local bh=compact and 28 or(phone and 38 or 36)
 local a=x+12;local width=w-24;local gap=6
 local rowY=y+49;local item=(width-4*gap)/5
 button('lightstudio:prev','‹ CUE',a,rowY,item,bh,'panel2',#cues==0)
 button('lightstudio:next','CUE ›',a+(item+gap),rowY,item,bh,'panel2',#cues==0)
 button('lightstudio:lock',selected and(selected.manualLock and'UNLOCK CUE'or'PROTECT CUE')or'PROTECT',a+2*(item+gap),rowY,item,bh,'orange',not selected)
 button('lightstudio:duplicate',phone and 'CLONE CUE' or 'DUPLICATE',a+3*(item+gap),rowY,item,bh,'pink',not selected)
 button('lightstudio:mute',selected and(selected.muted and 'UNMUTE' or 'MUTE CUE')or'MUTE',a+4*(item+gap),rowY,item,bh,selected and selected.muted and'orange'or'panel2',not selected)
 rowY=rowY+bh+8
 if not selected then
  text('NO CUE SELECTED',a,rowY+8,phone and 15 or 18,'muted',width)
  text('ADD A LIGHT CUE IN TIMELINE VIEW',a,rowY+36,phone and 11 or 13,'muted',width)
  return
 end
 -- Keep cue edits below the navigation row, including compact and portrait layouts.
 local pinWidth=math.min(128,math.floor(width*.34))
 local summaryWidth=width-pinWidth-gap
 button('lighttimepin',selected.timelinePinned and 'TIME PINNED' or 'FOLLOW SECTION',
  a+width-pinWidth,rowY+(phone and 0 or 3),pinWidth,phone and 32 or bh,'cyan')
 text('CUE  '..tostring(selected.type or''):upper()..'  •  '..tostring(selected.fixtureRole or'ACCENT'):upper(),a,rowY+(phone and 6 or 0),phone and 12 or 15,'text',summaryWidth)
 text('BAR '..string.format('%.2f',(selected.bar or 0)+1)..'     '..string.format('%.2f',tonumber(selected.duration)or 0)..' SEC     '..(selected.muted and 'MUTED / SILENT' or (selected.manualLock and'PROTECTED FROM REGENERATION'or'EDITABLE SHOW CUE')),a,rowY+(phone and 35 or 22),phone and 10 or 12,selected.manualLock and'orange'or'cyan',phone and width or summaryWidth)
 rowY=rowY+(compact and 47 or 57)
 local part=(width-2*gap)/3
 local function row(items)
  if rowY+bh>y+h-10 then return false end
  for i,q in ipairs(items)do button(q[1],q[2],a+(i-1)*(part+gap),rowY,part,bh,q[3]or'panel2',q[4])end
  rowY=rowY+bh+7;return true
 end
 row({{'lightstudio:bar','BAR  '..string.format('%.2f',(selected.bar or 0)+1)}, {'lightstudio:duration','LENGTH  '..string.format('%.2fs',selected.duration or 0)}, {'lightstudio:amount','INTENSITY  '..math.floor((selected.amount or 0)*100)..'%','cyan'}})
 row({{'lightstudio:fadein','FADE IN  '..string.format('%.2fs',selected.fadeIn or 0)}, {'lightstudio:fadeout','FADE OUT  '..string.format('%.2fs',selected.fadeOut or 0)}, {'lightstudio:layer','LAYER  '..tostring(selected.layer or 1)}})
 row({{'lightstudio:movement','PATTERN  '..tostring(selected.movementPattern or'HOLD'):upper()}, {'lightstudio:speed','SPEED  '..string.format('%.2f',selected.movementSpeed or 1)}, {'lightstudio:spread','SPREAD  '..math.floor((selected.spread or 0)*100)..'%'}})
 row({{'lightstudio:shiftminus','NUDGE −¼ BAR'}, {'lightstudio:shiftplus','NUDGE +¼ BAR'}, {'lightstudio:sync','SYNC TO GRID','green'}})
 if rowY+20<y+h then text('PROTECT prevents regeneration from erasing this cue.  Rehearse in-game for actual beam/safety results.',a,rowY+4,phone and 9 or 11,'muted',width)end
 -- Source-derived single-cue intensity envelope, not a rendered fixture beam.
 local plotY=rowY+22;local plotH=math.min(phone and 72 or 56,y+h-plotY-12)
 if plotH>=34 then
  rect(a,plotY,width,plotH,'panel2',4)
  text('AUTHORED INTENSITY ENVELOPE',a+8,plotY+3,phone and 9 or 10,'muted',width-16)
  local dur=math.max(.001,tonumber(selected.duration)or .001)
  local fadeIn=math.max(0,tonumber(selected.fadeIn)or 0)
  local fadeOut=math.max(0,tonumber(selected.fadeOut)or 0)
  local amplitude=math.max(0,math.min(1,tonumber(selected.amount)or 0))
  local x0=a+9;local span=width-18;local graphTop=plotY+19;local gh=plotH-26
  color('muted');G.setLineWidth(math.max(.7,s))
  G.line(px(x0),py(graphTop+gh),px(x0+span),py(graphTop+gh))
  local ox,oy
  for index=0,32 do
   local t=dur*index/32
   local rise=(fadeIn>0)and math.min(1,t/fadeIn)or 1
   local fall=(fadeOut>0)and math.min(1,(dur-t)/fadeOut)or 1
   local value=amplitude*math.max(0,math.min(rise,fall))
   local ex=x0+span*index/32;local ey=graphTop+gh-value*gh
   if ox then color('cyan');G.setLineWidth(math.max(1.3,s*1.2));G.line(px(ox),py(oy),px(ex),py(ey))end
   ox,oy=ex,ey
  end
 end
end
-- Pass961: direct Light FX intensity automation. This draws *the real
-- authored keyframes*, and never invents an approximate 3D beam preview.
function U.lightStudioCurve961(sc,x,y,w,h,phone)
 local M=sc._lightScoreModel;local p=sc.project
 if not(M and p)then return end
 local cues=p.lightshow and p.lightshow.cues or{}
 local idx=math.max(1,math.min(#cues,tonumber(sc.lightCueIndex)or 1))
 local cue=cues[idx]
 local pad=x+12;local width=w-24
 if not cue then text('NO LIGHT CUE / ADD ONE IN TIMELINE',pad,y+63,phone and 12 or 15,'muted',width);return end
 local points=cue.intensityKeys or{{at=0,value=1,curve='LINEAR'},{at=1,value=1,curve='LINEAR'}}
 local selected=math.max(1,math.min(#points,tonumber(sc.lightCurveKeyIndex)or 1))
 sc.lightCurveKeyIndex=selected
 local key=points[selected]
 local visible={}
 sc.lightCurveRender={project=p,cueId=cue.id,serial=tonumber(p._changeSerial)or 0,
  selectedIndex=selected,visible=visible,dragFaces={}}
 local compact=h<365
 text('CUE INTENSITY / REAL SONG AUTOMATION',pad,y+(compact and 8 or 52),phone and 12 or 16,'text',width)
 text('CUE '..idx..'/'..#cues..'   •   '..tostring(cue.type or'LIGHT'):upper()..'   •   '..string.format('%.2fs',cue.duration or 0)..'   •   '..#points..' KEYS',pad,y+(compact and 26 or 78),phone and 9 or 12,'cyan',width)
 local graphY=y+(compact and 44 or 109)
 -- Reserve real space for all three control rows even on 844x390.
 -- The old tall plot consumed the controls and made automation read-only.
 local bhButton=compact and 23 or(phone and 33 or 31)
 local graphBudget=h-(graphY-y)-10-25-3*(bhButton+7)-12
 local graphH=math.max(40,math.min(compact and 160 or(phone and 200 or 180),graphBudget))
 local bx,by,bw,bh=pad+24,graphY+7,width-42,math.max(9,graphH-18)
 rect(pad,graphY,width,graphH,'shadow',5,'stroke')
 -- PASS1052: Explain absolute time and dimmer percentage on the real key curve.
 for j=0,4 do
  local xx=bx+bw*j/4;rect(xx,by,1,bh,'panel3')
  local yy=by+bh*j/4;rect(bx,yy,bw,1,'panel3')
  if j<4 then
   text(tostring(100-j*25)..'%',pad+2,yy-2,9,'muted',25)
   text(string.format('%.1fs',(tonumber(cue.duration)or 0)*j/4),xx+2,by+bh+2,9,'muted',52)
  end
 end
 local fromX,fromY=nil,nil
 local function valueAt(t)
  if not cue.intensityKeys then return 1 end
  local saved=cue.intensityKeys
  if t<=saved[1].at then return saved[1].value end
  for j=2,#saved do
   local a,b=saved[j-1],saved[j]
   if t<=b.at then
    local u=(t-a.at)/(b.at-a.at)
    if a.curve=='HOLD'then u=(t>=b.at-1e-9)and 1 or 0 elseif a.curve=='SMOOTH'then u=u*u*(3-2*u)end
    return a.value+(b.value-a.value)*u
   end
  end
  return saved[#saved].value
 end
 for i=0,80 do
  local t=i/80;local vx=bx+bw*t;local vy=by+bh*(1-valueAt(t))
  if fromX then color('cyan');G.setLineWidth(math.max(1.2,1.8*s));G.line(px(fromX),py(fromY),px(vx),py(vy))end
  fromX,fromY=vx,vy
 end
 -- Dense points may share visual space. Leave navigation buttons as a
 -- guaranteed way to select every point; never stack ambiguous touch faces.
 local pointFaces={}
 for i,pt in ipairs(points)do
  local xx=bx+bw*pt.at;local yy=by+bh*(1-pt.value)
  rect(xx-5,yy-5,10,10,i==selected and'orange'or'cyan',3,'stroke')
  local face={id='lightcurvepoint:'..i,x=math.max(pad+2,math.min(pad+width-26,xx-12)),y=math.max(graphY+3,math.min(graphY+graphH-26,yy-12)),w=24,h=24,strictTouch=true}
  local collision=false
  for _,f in ipairs(pointFaces)do
   if face.x<f.x+f.w and f.x<face.x+face.w and face.y<f.y+f.h and f.y<face.y+face.h then collision=true;break end
  end
  if not collision then
   hits[#hits+1]=face;pointFaces[#pointFaces+1]=face;visible[i]=true
   sc.lightCurveRender.dragFaces[i]={x=bx,y=by,w=bw,h=bh}
  end
 end
 local rowY=graphY+graphH+10
 text(string.format('KEY %d/%d    POSITION %5.1f%%    DIMMER %5.1f%%    SEGMENT %s',selected,#points,key.at*100,key.value*100,key.curve or'LINEAR'),pad,rowY,phone and 10 or 13,'text',width)
 rowY=rowY+25
 local gap=5;local tw=(width-3*gap)/4
 local function controls(rows)
  if rowY+bhButton>y+h-5 then return end
  for i,q in ipairs(rows)do button('lightcurve:'..q[1],q[2],pad+(i-1)*(tw+gap),rowY,tw,bhButton,q[3]or'panel2',q[4])end
  rowY=rowY+bhButton+7
 end
 controls({{'PREV','‹ KEY'}, {'NEXT','KEY ›'}, {'ADD','+ KEY','cyan'}, {'DELETE','DELETE','panel2',selected==1 or selected==#points}})
 controls({{'TIMELEFT','TIME −','panel2',selected==1 or selected==#points},{'TIMERIGHT','TIME +','panel2',selected==1 or selected==#points}, {'LEVELDOWN','DIM −'}, {'LEVELUP','DIM +','cyan'}})
 controls({{'TIME','EXACT TIME','panel2',selected==1 or selected==#points}, {'LEVEL','EXACT LEVEL','panel2'}, {'SHAPE','INTERPOLATE','panel2',selected==#points}, {'RESET','RESET CURVE','orange'}})
 if rowY+22<y+h then text('Drag keys for time/level; near-beat magnetic snap. Existing global OFF/blackout always wins.',pad,rowY+5,phone and 9 or 11,'muted',width)end
end
function U.lightStudioAudit955(sc,x,y,w,h,phone)
 local M=sc._lightScoreModel;if not M then text('REHEARSAL ENGINE UNAVAILABLE',x+12,y+55,13,'muted',w-24);return end
 local p=sc.project;local from=math.max(0,tonumber(sc.lightScroll)or 0);local span=math.max(4,tonumber(sc.lightSpan)or (sc.touchMode and 8 or 16))
 local serial=tonumber(p._changeSerial)or 0
 local cached=sc._lightStudioAuditCache
 if not(cached and cached.project==p and cached.serial==serial and cached.startBar==from and cached.spanBars==span and cached.analysis==p.analysis)then
  cached={project=p,serial=serial,startBar=from,spanBars=span,analysis=p.analysis,
   report=M.lightshowAuthoringAudit(p,from,from+span),score=M.lightshowScore(p,from,span,32)}
  sc._lightStudioAuditCache=cached
 end
 local r,score=cached.report,cached.score
 local compact=not phone and h<330;local yy=y+46;local pad=x+13;local width=w-26
 text('SHOW SCORE / SONG-TIMED CUE REHEARSAL',pad,yy,phone and 13 or 18,'text',width);yy=yy+(compact and 27 or 35)
 text('VISIBLE  '..r.cues..' CUES   •   '..r.locked..' LOCKED   •   '..r.flashCues..' FLASH EVENTS   •   '..r.overlaps..' SHARED ROLE OVERLAPS',pad,yy,phone and 10 or 12,'cyan',width)
 yy=yy+27
 local gh=compact and 44 or(phone and 75 or 88);rect(pad,yy,width,gh,'panel2',4)
 local bW=(width-15)/#score.bins
 for i,b in ipairs(score.bins)do
  local bx=pad+7+(i-1)*bW
  local laser=math.min(1,b.laser or 0);local fog=math.min(1,b.fog or 0);local flash=(b.flash or 0)>0
  if b.energy~=nil then rect(bx,yy+gh-(b.energy or 0)*(gh-10)-3,math.max(1,bW*.25),(b.energy or 0)*(gh-10),'purple',0)end
  if fog>0 then rect(bx+bW*.25,yy+gh-fog*(gh-11)-2,math.max(1,bW*.22),fog*(gh-11),'green',0)end
  if laser>0 then rect(bx+bW*.48,yy+gh-laser*(gh-11)-2,math.max(1,bW*.22),laser*(gh-11),'cyan',0)end
  if flash then rect(bx,yy+2,math.max(2,bW*.65),4,'red',0)end
 end
 yy=yy+gh+12;text('PURPLE: SONG ENERGY (WHEN ANALYZED)   GREEN: FOG   CYAN: LASERS   RED: FLASH CUES',pad,yy,phone and 9 or 10,'muted',width);yy=yy+22
 text('AUTHORING FINDINGS: '..r.issueCount..'   /   NOT A CERTIFIED PHOTOSENSITIVITY OR FIXTURE-HEAD TEST',pad,yy,phone and 9 or 12,r.issueCount>0 and'orange'or'green',width);yy=yy+28
 local maxRows=math.min(#r.issues,compact and 2 or(phone and 5 or 6))
 for i=1,maxRows do
  local issue=r.issues[i];text(i..'. '..issue.kind..': '..issue.message,pad+4,yy,phone and 10 or 12,'text',width-8);yy=yy+(phone and 23 or 24)
 end
 if #r.issues==0 and yy+26<y+h then text('NO AUTHORING-LEVEL WARNINGS IN THIS VIEW. GAMEPLAY SAFETY STILL REQUIRES NATIVE TESTS.',pad+4,yy,phone and 10 or 12,'green',width-8)end
 if yy+30<y+h then text('THIS IS A CUE/TEMPO SCORE, NOT LIVE 3D LIGHTING. ACTUAL HEAD PARTICIPATION AND GEOMETRY REMAIN UNVERIFIED.',pad+4,yy+19,phone and 9 or 10,'muted',width-8)end
end
-- Pass956: real saved fixture positions, editable through this in-game panel.
-- This is an accurate source/plane rig diagnostic, NOT a rendered 3D frame.
function U.lightStudioRig956(sc,x,y,w,h,phone)
 local M=sc._lightScoreModel;local p=sc.project
 if not(M and p)then text('RIG MODEL UNAVAILABLE',x+14,y+65,13,'muted',w-28);return end
 local fixtures=(p.lightshow or{}).fixtures or{}
 local at=math.max(1,math.min(#fixtures,tonumber(sc.lightRigIndex)or 1))
 local f=fixtures[at];local page=tostring(sc.lightRigPage or'POSITION')
 local compact=not phone and h<330;local bh=compact and 27 or(phone and 37 or 35)
 local pad=x+11;local width=w-22;local gap=6
 local yy=y+49;local unit=(width-2*gap)/3
 local nav=(width-3*gap)/4
 button('lightrig:prev','‹ FIXTURE',pad,yy,nav,bh,'panel2',#fixtures==0)
 button('lightrig:next','FIXTURE ›',pad+nav+gap,yy,nav,bh,'panel2',#fixtures==0)
 button('lightrig:add','+ FIXTURE',pad+2*(nav+gap),yy,nav,bh,'green',#fixtures>=64)
 local needsWorld=sc.status=='OPEN THE WORLD VIEW TO PLACE THIS RIG'
 if needsWorld then
  button('lightworktab1015:CAMERA','3D CAMERA',pad+3*(nav+gap),yy,nav,bh,'cyan')
 else
  button('lightrig:place','PLACE RIG',pad+3*(nav+gap),yy,nav,bh,'cyan',#fixtures==0)
 end
 yy=yy+bh+8
 local cu=(p.lightshow and p.lightshow.cues or{})[math.max(1,tonumber(sc.lightCueIndex)or 1)]
 local selected=cu and f and cu.fixtureId==f.id
 local pageUnit=(width-2*gap)/3
 button('lightrig:page',page..' ›',pad,yy,pageUnit,bh,'cyan')
 button('lightrig:patch',selected and'UNPATCH CUE'or'PATCH CUE',pad+pageUnit+gap,yy,pageUnit,bh,'pink',not(f and cu))
 button('lightrig:enabled',f and(f.enabled and'FIXTURE ON'or'FIXTURE OFF')or'NO FIXTURE',pad+2*(pageUnit+gap),yy,pageUnit,bh,f and(f.enabled and'green'or'orange')or'panel2',not f)
 yy=yy+bh+8
 if not f then
  text('NO VIRTUAL FIXTURES. ADD ONE TO PROGRAM A WORLD-FIXED LIGHT.',pad,yy+12,phone and 11 or 14,'muted',width)
  text('DEFAULT CUES REMAIN AVAILABLE WITHOUT ASSIGNED FIXTURES.',pad,yy+41,phone and 10 or 12,'muted',width)
  return
 end
 local cueText=selected and' / SELECTED CUE PATCHED'or''
 text('FIXTURE '..at..' / '..#fixtures..'   '..f.name:upper()..'   ['..f.role:upper()..']'..cueText,pad,yy,phone and 10 or 13,'text',width)
 yy=yy+(compact and 24 or 27)
 local function triple(items)
  if yy+bh>y+h-10 then return false end
  for i,q in ipairs(items)do button('lightrig:'..q[1],q[2],pad+(i-1)*(unit+gap),yy,unit,bh,q[3]or'panel2')end
  yy=yy+bh+8;return true
 end
 if page=='POSITION' then
  triple({{'x','X  '..string.format('%.1f',f.x)}, {'y','Y  '..string.format('%.1f',f.y)}, {'z','Z  '..string.format('%.1f',f.z)}})
  triple({{'targetX','AIM X  '..string.format('%.1f',f.targetX)}, {'targetY','AIM Y  '..string.format('%.1f',f.targetY)}, {'targetZ','AIM Z  '..string.format('%.1f',f.targetZ)}})
  if yy+22<y+h then text('WORLD-FIXED ON BIRTH MAP / MAP-LOCAL UNITS, NEVER CAMERA-ATTACHED.',pad,yy+4,phone and 9 or 11,'muted',width)end
  if yy+50<y+h then
   local help=needsWorld and 'TURN LIVE 3D ON, THEN RETURN HERE TO PLACE THE RIG.'
    or 'WORLD MAP AND OPTICAL AIM NEED NATIVE VALIDATION.'
   text(help,pad,yy+29,phone and 9 or 10,'muted',width)
  end
  -- PASS1054: one-click spatial map, no need to cycle through pages.
  -- Last 34px are a separate safe hit area; compact layouts keep their data.
  if not compact and yy+68<y+h then
   button('lightrig:showplan','OPEN WORLD PATCH MAP  ›',pad,y+h-38,width,29,'cyan')
  end
 elseif page=='OPTICS' then
  triple({{'beamAngle','CONE  '..string.format('%.1f°',f.beamAngle)}, {'range','RANGE  '..string.format('%.1f',f.range)}, {'role','ROLE  '..tostring(f.role):upper()}})
  triple({{'name','NAME  '..tostring(f.name):upper()}, {'mapId','MAP  '..tostring(f.mapId)}, {'delete',sc.lightRigDeleteConfirmId==f.id and'CONFIRM DELETE'or'DELETE FIXTURE',sc.lightRigDeleteConfirmId==f.id and'orange'or'panel2'}})
  local g=M.lightFixtureGeometry(f)
  if yy+20<y+h then text(g.floorHit and'PLANAR BEAM FLOOR WITNESS: INTERSECTS Y=0'or'PLANAR BEAM FLOOR WITNESS: MISSES Y=0',pad,yy+4,phone and 10 or 12,g.floorHit and'green'or'orange',width)end
  if yy+47<y+h then text('ACTUAL MAP COLLISION, OPTICS AND FLASH PARTICIPATION: UNVERIFIED.',pad,yy+30,phone and 9 or 11,'muted',width)end
 else
  local stageH=math.max(54,math.min(190,y+h-yy-38));local stageY=yy
  rect(pad,stageY,width,stageH,'panel2',5)
  text('PLAN  X/Z   •   TAP DOT TO SELECT FIXTURE',pad+8,stageY+5,phone and 9 or 11,'cyan',width-16)
  local rawSec=sc.transport and sc.transport.tell and sc.transport:tell()or 0
  local rehearsal=M.lightFixtureRehearsal(p,rawSec)
  local minX,maxX,minZ,maxZ=math.huge,-math.huge,math.huge,-math.huge
  for _,q in ipairs(fixtures)do
   minX=math.min(minX,q.x,q.targetX);maxX=math.max(maxX,q.x,q.targetX)
   minZ=math.min(minZ,q.z,q.targetZ);maxZ=math.max(maxZ,q.z,q.targetZ)
  end
  minX=minX-4;maxX=maxX+4;minZ=minZ-4;maxZ=maxZ+4
  local stageLeft=pad+10;local stageTop=stageY+24;local stageW=width-20;local stageInnerH=math.max(20,stageH-33)
  local function project(a,b)return stageLeft+((a-minX)/math.max(1,maxX-minX))*stageW,stageTop+((b-minZ)/math.max(1,maxZ-minZ))*stageInnerH end
  local selectedGeo
  for _,entry in ipairs(rehearsal.fixtures)do
   local q=entry.fixture;local srcX,srcY=project(q.x,q.z);local dstX,dstY=project(q.targetX,q.targetZ)
   color(q.id==f.id and'orange'or(entry.playing and'cyan'or'muted'))
   G.setLineWidth(math.max(.8,s*(q.id==f.id and 2 or 1)))
   G.line(px(srcX),py(srcY),px(dstX),py(dstY))
   G.circle('fill',px(srcX),py(srcY),math.max(2,s*(q.id==f.id and 4 or 2.5)))
   -- Pass1060: the exact painted map anchor is selectable without modifying
   -- world geometry, fixture IDs, cues, or project revision. No scene edit
   -- occurs until the player uses a real POSITION / OPTICS control.
   for idx,fixture in ipairs(fixtures)do
    if fixture.id==q.id then
     hits[#hits+1]={id='lightrig:select:'..idx,x=srcX-11,y=srcY-11,w=22,h=22,strictTouch=true}
     -- Pass1063: a readable fixture identity at each genuine source point,
     -- and a target reticle distinct from the fixture source. The reticle
     -- does not pretend to be a 3D map collision or a raycast hit.
     text(string.format('%02d',idx),srcX+7,srcY-15,10,q.id==f.id and'orange'or'muted',27)
     if q.id==f.id then
      color('cyan');G.circle('line',px(dstX),py(dstY),math.max(3,scale(4)))
      text('AIM',dstX+6,dstY-10,10,'cyan',32)
     end
     break
    end
   end
   if q.id==f.id then selectedGeo=entry.geometry end
  end
  local info=selectedGeo and selectedGeo.floorHit and'FLOOR PLANE: YES (NOT RAYCAST)'or'FLOOR PLANE: NO / TARGET CHECK'
  if stageY+stageH+14<y+h then text(string.format('PLAYHEAD %.2fs  •  ACTIVE %d  •  %s',rawSec,rehearsal.activeCues,info),pad,stageY+stageH+7,phone and 9 or 11,'cyan',width)end
  if stageY+stageH+37<y+h then text('SCHEMATIC ONLY. IN-GAME WORLD BEAMS, HAZE AND SURFACE HITS NEED NATIVE FRAMES.',pad,stageY+stageH+29,phone and 9 or 10,'muted',width)end
 end
end

-- Pass964: complete-source, song-clocked pan/tilt TARGET and color-mix key
-- programmer. The graph is a signed aim-offset/mix control visualization,
-- NOT an alternative to native GPU/first-surface light rehearsal.
function U.lightStudioMotion964(sc,x,y,w,h,phone)
 local p=sc.project;local M=sc._lightScoreModel
 if not(p and M)then return end
 local cues=p.lightshow and p.lightshow.cues or{}
 local idx=math.max(1,math.min(#cues,tonumber(sc.lightCueIndex)or 1))
 local cue=cues[idx];local pad=x+12;local width=w-24
 if not cue then text('SELECT A LIGHT CUE FIRST',pad,y+65,phone and 11 or 14,'muted',width);return end
 local fixture=cue.fixtureId and M.lightFixtureById(p,cue.fixtureId)
 if not(fixture and fixture.enabled and fixture.role=='laser_projector'and cue.anchorMode=='WORLD_FIXED')then
  text('WORLD-FIXED LASER PATCH REQUIRED',pad,y+67,phone and 12 or 16,'orange',width)
  text('Open FIXTURE RIG, assign an active laser to this cue.',pad,y+98,phone and 10 or 12,'muted',width)
  return
 end
 local points=cue.fixtureMotionKeys or M.FixtureMotion.defaults()
 local selected=math.max(1,math.min(#points,tonumber(sc.lightMotionKeyIndex)or 1))
 sc.lightMotionKeyIndex=selected
 local key=points[selected]
 -- Publish the first axis as well as displaying it. Drag ownership and the
 -- exact-value callback both compare against this saved axis.
 local axis=sc.lightMotionAxis
 if axis~='dx' and axis~='dy' and axis~='dz' and axis~='mix' then axis='dx';sc.lightMotionAxis=axis end
 sc.lightMotionRender={project=p,cueId=cue.id,serial=tonumber(p._changeSerial)or 0,keyIndex=selected,axis=axis,visible={},dragFaces={}}
 local compact=h<350;local buttonH=compact and 23 or(phone and 33 or 32)
 local yy=y+(compact and 49 or 56)
 text('WORLD TARGET + COLOR MIX / SONG AUTOMATION',pad,yy,phone and 11 or 15,'text',width)
 yy=yy+(compact and 22 or 30)
 text('CUE '..idx..'/'..#cues..'  •  '..tostring(fixture.name)..'  •  '..#points..' KEYS  •  '..string.format('%.2fs',cue.duration or 0),pad,yy,phone and 9 or 11,'cyan',width)
 yy=yy+(compact and 19 or 28)
 local reserve=3*(buttonH+6)+18
 local gh=math.max(36,math.min(compact and 56 or 136,y+h-yy-reserve-12))
 rect(pad,yy,width,gh,'shadow',4,'stroke')
 local gx,gy,gw=pad+9,yy+8,width-18;local gheight=math.max(6,gh-17)
 -- Auto-fit subtle aim moves: fixed ±24 rendered a 1-unit change as a
 -- nearly flat line. Bounds remain the real ±24 authoring limits; the view
 -- scale is temporary and never changes fixture data or song persistence.
 local zoom=2
 if axis~='mix' then
  for _,k in ipairs(points)do zoom=math.max(zoom,math.abs(k[axis])*1.5)end
  zoom=math.min(M.FixtureMotion.MAX_OFFSET,math.ceil(zoom*2)/2)
 end
 -- Keep one fixed vertical unit scale throughout a live gesture: otherwise
 -- auto-fit reacts to the first edit and the same pointer position changes
 -- the next sample's world target (a real native regression in Pass965).
 local drag=sc._approvedLightMotionDrag965
 if drag and drag.project==p and drag.cueId==cue.id and drag.axis==axis and
    drag.geometry and type(drag.geometry.zoom)=='number' then
  zoom=drag.geometry.zoom
 end
 for i=1,3 do rect(gx,gy+gheight*i/4,gw,1,'panel2',0)end
 local function graphY(value)
  return gy+gheight*(axis=='mix' and (1-value) or (.5-value/(2*zoom)))
 end
 local priorX,priorY
 for i=0,60 do
  local t=i/60;local dx,dy,dz,mix=M.FixtureMotion.evaluate(points,t)
  local raw=axis=='dx'and dx or axis=='dy'and dy or axis=='dz'and dz or mix
  local nx=gx+gw*t;local ny=graphY(raw)
  if priorX then color('cyan');G.setLineWidth(math.max(1,1.6*s));G.line(px(priorX),py(priorY),px(nx),py(ny))end
  priorX,priorY=nx,ny
 end
 -- The REAL curve's points are selectable and drag-editable. Dense points
 -- never receive overlapping ambiguous hit faces; PREV/NEXT always reaches
 -- the hidden handle, with step/exact controls for very small touch screens.
 local pointFaces={}
 for i,k in ipairs(points)do
  local bx=gx+gw*k.at;local by=graphY(k[axis])
  rect(bx-4,by-4,8,8,i==selected and'orange'or'purple',2)
  local fw,fh=24,24
  local face={id='lightmotionpoint:'..i,
   x=math.max(pad+1,math.min(pad+width-fw-1,bx-fw*.5)),
   y=math.max(yy+1,math.min(yy+gh-fh-1,by-fh*.5)),
   w=fw,h=fh,strictTouch=true}
  local collision=false
  for _,previous in ipairs(pointFaces)do
   if face.x<previous.x+previous.w and previous.x<face.x+face.w and
       face.y<previous.y+previous.h and previous.y<face.y+face.h then collision=true;break end
  end
  if not collision and gh>=26 and gw>=60 then
   hits[#hits+1]=face;pointFaces[#pointFaces+1]=face
   sc.lightMotionRender.visible[i]=true
   sc.lightMotionRender.dragFaces[i]={x=gx,y=gy,w=gw,h=gheight,zoom=zoom,axis=axis}
  end
 end
 -- Actual song-time playhead from the current conductor, not a guessed BPM.
 local rawSec=sc.transport and sc.transport.tell and sc.transport:tell()or nil
 if type(rawSec)=='number' and rawSec==rawSec then
  local begin=M.secondsAtBar(p,tonumber(cue.bar)or 0)
  local phase=(rawSec-begin)/math.max(.02,tonumber(cue.duration)or .02)
  if phase>=0 and phase<=1 then rect(gx+gw*phase,gy,2,gheight,'orange')end
 end
 local scaleCaption=axis=='mix' and'MIX 0-100%' or string.format('AUTO SCALE ±%.1f (LIMIT ±24)',zoom)
 text(scaleCaption..'  •  DRAG KEYS / BEAT SNAP',gx+2,gy+2,phone and 8 or 9,'muted',gw-4)
 yy=yy+gh+5
 local current=key[axis];text(string.format('KEY %d/%d  •  TIME %.1f%%  •  %s = %.2f  •  %s',selected,#points,key.at*100,axis:upper(),current,key.curve or'LINEAR'),pad,yy,phone and 9 or 11,'text',width)
 yy=yy+20
 local bw=(width-15)/4
 local function row(items)
  if yy+buttonH>y+h-5 then return end
  for i,b in ipairs(items)do
   button('lightmotion:'..b[1],b[2],pad+(i-1)*(bw+5),yy,bw,buttonH,b[3]or'panel2',b[4])
  end
  yy=yy+buttonH+6
 end
 row({{'PREV','‹ KEY'}, {'NEXT','KEY ›'}, {'ADD','+ KEY','cyan',#points>=M.FixtureMotion.MAX_KEYS}, {'DELETE','DELETE','panel2',selected==1 or selected==#points}})
 row({{'AXIS','AXIS '..axis:upper()}, {'MINUS','VALUE −'}, {'PLUS','VALUE +','cyan'}, {'EXACT','EXACT VALUE'}})
 row({{'TIMELEFT','TIME −','panel2',selected==1 or selected==#points}, {'TIMERIGHT','TIME +','panel2',selected==1 or selected==#points}, {'SHAPE','INTERPOLATE','panel2',selected==#points}, {'RESET','RESET','orange'}})
 if yy+24<y+h then text('Offsets are world/map-local; surface collision and OFF/blackout still gate beams.',pad,yy+3,phone and 9 or 11,'muted',width)end
end
-- Pass969: genuine camera preview workflow. A paused studio can show only
-- the last READ-BACK world framebuffer; changing a cue/view makes it stale.
-- Live, multi-angle visuals are obtained via 3D WORLD REHEARSAL, using the
-- player camera by default and temporary real-host camera offsets.
function U.lightFixtureGroupLabels(frame,x,y,w,h)
 for _,mark in ipairs(frame and frame.groupLabels or {}) do
  local cx,cy=x+w*mark.x,y+h*mark.y
  rect(cx-3,cy-3,6,6,'cyan',1)
  local tx=math.max(x,math.min(x+w-78,cx+5))
  text(mark.name,tx,math.max(y,math.min(y+h-11,cy-10)),9,'white',76)
 end
end
function U.lightStudioCamera969(sc,x,y,w,h,phone)
 local cam=sc._lightCamera969
 local pad=x+12;local width=w-24
 local state=cam and cam.status and cam.status(sc) or {view='PLAYER',playerMode='unknown'}
 -- Pass988: the professional editor must prioritize SEEING THE REAL SHOW.
 -- Keep SAVE A/B, LIVE and four essential angles visible while the optional
 -- full 11-view grid and advanced transport controls live behind a toggle.
 -- No fake optical render, no change to the live player's camera/fixtures.
 local largePreview=sc._raveCameraLargePreview988~=false
 -- Pass995: FULL CANVAS is an independent, immersive inspection view;
 -- the older LARGE PREVIEW toggle only changes the embedded panel layout.
 text(phone and '3D CAMERA / PLAYER VIEW' or '3D VIEW CAMERA / INHERIT PLAYER BY DEFAULT',
   pad,y+52,phone and 12 or 17,'text',math.max(65,width-(phone and 218 or 375)))
 button('lightfullscreen995',phone and 'FULL 3D ›' or 'FULL CANVAS 3D ›',
   pad+width-(phone and 213 or 350),y+48,phone and 102 or 154,
   phone and 23 or 27,'cyan')
 button('lightcamerafocus988',largePreview and (phone and 'TOOLS ›' or 'ALL VIEW TOOLS ›')
    or (phone and 'PREVIEW ›' or 'LARGE 3D PREVIEW ›'),
   pad+width-(phone and 107 or 190),y+48,phone and 107 or 190,
   phone and 23 or 27,'panel2')
 text('PLAYER CAMERA: '..tostring(state.playerMode):upper(),pad,y+77,phone and 10 or 13,'cyan',math.max(60,width-(phone and 126 or 190)))
 button('lightcameralive',sc._raveLiveCamera970 and'LIVE 3D: ON'or(phone and'RE-ARM 3D'or'RE-ARM LIVE 3D'),
  pad+width-(phone and 126 or 176),y+74,phone and 126 or 176,phone and 25 or 27,
  sc._raveLiveCamera970 and'green'or'panel2')
 local beamW=phone and math.min(112,width*.32) or math.min(164,width*.31)
 local capGap=4;local rest=width-beamW-3*capGap
 local capW=math.max(45,math.floor(rest*.27))
 button('lightpreview972', 'BEAMS '..tostring(sc.lightPreviewMode972 or 'ALL')..' ›',
  pad,y+99,beamW,phone and 23 or 26,'panel2')
 button('lightcapture975:A','SAVE A',pad+beamW+capGap,y+99,capW,phone and 23 or 26,'panel2')
 button('lightcapture975:B','SAVE B',pad+beamW+capGap+capW+capGap,y+99,capW,phone and 23 or 26,'panel2')
 button('lightcompare975','VIEW '..tostring(sc._raveCompareView975 or 'LIVE')..' ›',
  pad+beamW+2*(capW+capGap)+capGap,y+99,
  math.max(42,rest-2*capW),phone and 23 or 26,'panel2')
 local names={{'PLAYER','PLAYER LIVE'},{'FPV','FPV'},{'ANGLE35','35°'},{'LOOKUP','LOOK UP'},
  {'LOOKDOWN','LOOK DOWN'},{'LEFT','LEFT 90°'},{'RIGHT','RIGHT 90°'},
  {'BACK','BACK 180°'},{'LOW','LOW VIEW'},{'HIGH','HIGH VIEW'},{'OVERHEAD','OVERHEAD'}}
 if cam and cam.walkFor and cam.walkFor(sc) then names[#names+1]={'APPROACH','WALK ›'} end
 local compact=h<380
 sc._lightCameraCompact971=compact
 local cols=phone and 3 or 4;local gap=5
 local bh=phone and 27 or 31;local top=y+(compact and 125 or 140)
 local page=math.max(1,math.min(compact and 3 or 2,tonumber(sc.lightCameraPage)or 1))
 if compact then
  button('lightcamerapage','VIEWS '..page..'/3 ›',x+w-(phone and 124 or 154),y+48,
   phone and 110 or 140,compact and 25 or 30,'panel2')
 end
 local controls={{'prev','CUE ‹'},{'next','CUE ›'},{'minus','−0.25'},{'plus','+0.25'},
  {'focus','TO CUE'},{'play','PLAY'},{'stop','STOP'}}
 local previewY
 if largePreview then
  -- Most screen space belongs to the real 3D Canvas, not eleven identical
  -- camera-size buttons. Angle picker remains one tap away above.
  local essentials={{'PLAYER','PLAYER LIVE'},{'FPV','FPV'},{'ANGLE35','35°'},{'LOOKUP','LOOK UP'}}
  if cam and cam.walkFor and cam.walkFor(sc) then essentials[4]={'APPROACH','WALK ›'} end
  local qcols=phone and 2 or 4
  local unit=(width-gap*(qcols-1))/qcols
  local firstY=y+134
  for i,item in ipairs(essentials)do
   local k=i-1;local c=k%qcols;local rr=math.floor(k/qcols)
   button('lightcameraview:'..item[1],item[2],pad+c*(unit+gap),
    firstY+rr*(bh+gap),unit,bh,state.view==item[1]and'cyan'or'panel2')
  end
  previewY=firstY+math.ceil(#essentials/qcols)*(bh+gap)+3
 elseif compact and page==3 then
  local controlCols=4;local u=(width-gap*(controlCols-1))/controlCols
  for i,q in ipairs(controls)do
   local k=i-1;local c=k%controlCols;local rr=math.floor(k/controlCols)
   button('lightsource971:'..q[1],q[2],pad+c*(u+gap),top+rr*(bh+gap),u,bh,'panel2')
  end
  previewY=top+2*(bh+gap)+9
 else
  local first=compact and(1+(page-1)*6)or 1
  local last=compact and math.min(#names,first+5)or#names
  local unit=(width-gap*(cols-1))/cols
  for i=first,last do
   local item=names[i];local k=i-first;local c=k%cols;local rr=math.floor(k/cols)
   button('lightcameraview:'..item[1],item[2],pad+c*(unit+gap),top+rr*(bh+gap),unit,bh,
    state.view==item[1]and'cyan'or'panel2')
  end
  previewY=top+math.ceil((last-first+1)/cols)*(bh+gap)+9
 end
 -- The song ruler and optical key values use the SAME shared Beat Maker
 -- source grid as the real World Tour event authoring. These are NOT
 -- renderer pixels. Never label them as an approved live beam.
 local clock=sc._lightSourceClock971
 local cueState=clock and clock.snapshot and clock.snapshot(sc) or {valid=false,status='SOURCE CLOCK UNAVAILABLE'}
 local room=y+h-previewY
 local detailH=room>175 and 62 or room>115 and 36 or 0
 -- In focus mode the song/playhead receipt stays visible, while the seven
 -- detailed scrub keys are reachable under ALL VIEW TOOLS. The global
 -- transport and the large A/B capture controls remain active.
 if largePreview and detailH>0 then detailH=math.min(22,detailH)
 elseif compact and page==3 and detailH>0 then detailH=math.min(25,detailH) end
 if detailH>0 then
  local short=detailH<50
  local cs=cueState
  local tsec=cs.time and string.format('%0.2fs',cs.time) or '--'
  local pairedBeams=(largePreview and cam and cam.comparisonBeamChoices)
    and cam.comparisonBeamChoices(sc) or {}
  local showBeamPicker=largePreview and #pairedBeams>1 and width>355
  local pickerWidth=phone and 53 or 76
  local clockWidth=showBeamPicker and math.max(120,width-2*pickerWidth-12) or width
  text('SONG SOURCE / '..tsec..' / '..tostring(cs.clock or cs.status),
    pad,previewY+2,phone and 9 or 11,'cyan',clockWidth)
  if showBeamPicker then
   button('lightcomparebeam:-','‹ BEAM',pad+width-2*pickerWidth-4,
     previewY, pickerWidth,phone and 19 or 21,'panel2')
   button('lightcomparebeam:+','BEAM ›',pad+width-pickerWidth,
     previewY,pickerWidth,phone and 19 or 21,'panel2')
  end
  if not largePreview and not(compact and page==3) then
   local bw=(width-6*(#controls-1))/#controls
   for i,q in ipairs(controls)do
    button('lightsource971:'..q[1],q[2],pad+(i-1)*(bw+6),previewY+17,bw,short and 20 or 22,'panel2')
   end
  end
  if not short then
   local desc=cs.valid and string.format('CUE %d/%d %s / PHASE %d%% / LIGHT %d%%',
     cs.index,cs.cueCount,cs.active and 'ACTIVE' or 'INACTIVE',
     math.floor((cs.phase or 0)*100+.5),math.floor((cs.intensity or 0)*100+.5)) or tostring(cs.status)
   text(desc,pad,previewY+42,phone and 9 or 11,cs.active and 'green' or 'muted',cs.target and width*.52 or width)
   if cs.valid and cs.target then
    local data=string.format('AIM %.1f %.1f %.1f / COLOR %s',cs.target.x,cs.target.y,cs.target.z,
      cs.colorMix and string.format('%d%%',math.floor(cs.colorMix*100+.5)) or '--')
    text(data,pad+width*.52,previewY+42,phone and 9 or 11,'muted',width*.48)
   end
  end
  previewY=previewY+detailH
 end
 local availableH=math.max(35,y+h-previewY-26)
 if previewY<y+h-38 then
  rect(pad,previewY,width,availableH,'shadow',5)
  local frame,why=nil,'NO CAMERA FRAME'
  if cam and cam.liveFrameFor then frame,why=cam.liveFrameFor(sc)end
  -- Manual A/B captures are frozen NATIVE canvas textures. They are
  -- never used as LIVE evidence, even if the current optical frame is stale.
  local abView=sc._raveCompareView975
  if sc._raveLiveCamera970 and (abView=='A' or abView=='B') and
     cam and cam.comparisonFrame then
   local saved,reason=cam.comparisonFrame(sc)
   if saved then frame,why=saved,reason end
  end
  -- When LIVE is armed, never fall back to a frozen frame from an older
  -- rehearsal. A still image in this state could mask failed source-clock
  -- beam movement; show WAIT until a paired native scene actually finishes.
  if not frame and not sc._raveLiveCamera970 and cam and cam.frameFor then
   local frozen,reason=cam.frameFor(sc)
   if frozen then frame,why=frozen,reason end
  end
  if frame and frame.image and G and G.draw then
   local boxW,boxH=width-16,availableH-26
   local aspect=math.min(boxW/math.max(1,frame.width),boxH/math.max(1,frame.height))
   local tw,th=frame.width*aspect,frame.height*aspect
   G.setColor(1,1,1,1)
   G.draw(frame.image,px(pad+(width-tw)/2),py(previewY+20+(boxH-th)/2),0,s*aspect,s*aspect)
   U.lightFixtureGroupLabels(frame,pad+(width-tw)/2,previewY+20+(boxH-th)/2,tw,th)
   local title=frame.live and
     ('LIVE STUDIO 3D / '..tostring(frame.view)..' / '..tostring(frame.previewOptics or 'OPTICS WAIT'))
     or ('FROZEN NATIVE 3D FRAME / '..tostring(frame.view))
   text(title,pad+8,previewY+4,phone and 9 or 11,'green',width-16)
   if not frame.live and frame.sceneSerial and availableH>80 then
    if cam and cam.comparisonFocusLabel and sc._raveCompare975 and
       sc._raveCompare975.A and sc._raveCompare975.B then
     text(cam.comparisonFocusLabel(sc),pad+8,previewY+availableH-61,
       phone and 8 or 10,'cyan',width-16)
    end
    local sourceChanged=(sc.project and sc.project._changeSerial or 0)~=frame.sourceSerial
    if availableH>114 and cam and cam.comparisonReceipt and (abView=='A' or abView=='B') then
     text(cam.comparisonReceipt(sc,abView),pad+8,previewY+availableH-32,
      phone and 8 or 10,'cyan',width-16)
    end
    text(string.format('FROZEN A/B @ %.2fs / SCENE %d / %s',
      frame.time or 0,frame.sceneSerial,sourceChanged and 'HISTORICAL SOURCE' or 'CAPTURED SOURCE'),
      pad+8,previewY+availableH-15,phone and 8 or 10,'orange',width-16)
   end
   if frame.live and frame.pairedStudioScene974 and availableH>80 then
    text(string.format('SCENE %d PAIRED / %d REAL CONTACTS',
       tonumber(frame.serial)or 0,tonumber(frame.previewContacts)or 0),
      pad+8,previewY+availableH-15,phone and 8 or 10,'cyan',width-16)
   end
  else
   local detail=(not sc._raveLiveCamera970 and sc._raveLiveArmStatus440) or why
   text('3D PREVIEW: '..tostring(detail or 'NOT ARMED'),pad+8,previewY+8,phone and 10 or 13,'orange',width-16)
   text(sc._raveLiveCamera970 and 'ORIGINAL GAME 3D / WAIT FOR FRESH SCENE + OPTICAL FRAME' or 'USE LIVE 3D / FPV FIRST / REAL GAME WORLD REQUIRED',pad+8,previewY+29,phone and 9 or 12,'muted',width-16)
  end
 end
 if previewY+availableH+18<y+h then
  local review=cam and cam.comparisonSummary and cam.comparisonSummary(sc)
  text(review or 'REAL 3D / FPV FIRST / CAMERA NEVER MOVES FIXTURES',
   pad,previewY+availableH+4,phone and 9 or 11,'muted',width)
 end
 -- Pass980: when the preview is tall enough, add independent physical
 -- ray-hit movement diagnostics without replacing the actual GPU pixels.
 if availableH>190 and cam and cam.comparisonVectorDetail and
    sc._raveCompare975 and sc._raveCompare975.A and sc._raveCompare975.B then
  text(cam.comparisonVectorDetail(sc),pad+8,previewY+availableH-46,
   phone and 8 or 10,'cyan',width-16)
 end
end


-- Pass1019-1025: the full 3D desk has one actual song-source timeline.
-- It neither caches a separate cue list nor paints generated optical beams.
-- A click can select only a visible source cue in the exact rendered project
-- revision. Clip lengths use the conductor's real seconds/bar map.
function U.lightDeskLane1019(q)
 local name=tostring(q.type or q.lane or ''):lower()
 if name:find('laser',1,true) then return 1 end
 if name:find('color',1,true) or name:find('wash',1,true) then return 2 end
 if name:find('fog',1,true) or name:find('cloud',1,true) then return 3 end
 if name:find('blackout',1,true) or name:find('strobe',1,true) or
    name:find('flash',1,true) then return 4 end
 return 5
end
function U.lightDeskCueEnd1019(p,q,model)
 local bar=tonumber(q.bar) or 0
 local dur=tonumber(q.duration) or 0
 if dur<=0 or dur~=dur then return bar end
 if model and type(model.secondsAtBar)=='function' and
    type(model.barAtSeconds)=='function' then
  local ok,at=pcall(model.secondsAtBar,p,bar)
  if ok and type(at)=='number' and at==at then
   local good,last=pcall(model.barAtSeconds,p,at+dur)
   if good and type(last)=='number' and last==last then
    return math.max(bar,math.min(bar+128,last))
   end
  end
 end
 -- A fallback for isolated layout tests only; native source has MusicMaker.
 return bar+math.min(128,dur*math.max(40,math.min(260,tonumber(p.bpm)or 120))/240)
end
function U.lightDeskTimeline1019(sc,x,y,w,h,model)
 local p=sc.project or {};local show=p.lightshow or {};local cues=show.cues or{}
 local fixtures=show.fixtures or{}
 local rig=fixtures[math.floor(tonumber(sc.lightRigIndex)or 1)]
 local only=sc._raveTimelineFixtureOnly1022==true and rig~=nil
 local span=math.max(4,math.min(64,math.floor(tonumber(sc._raveTimelineZoom1020)or 16)))
 local cursor=sc._lightSourceClock971 and sc._lightSourceClock971.cursor
 local seconds=cursor and cursor(sc) or 0
 local playBar=nil
 if model and type(model.barAtSeconds)=='function' and type(seconds)=='number' then
  local ok,q=pcall(model.barAtSeconds,p,seconds)
  if ok and type(q)=='number' and q==q and q>=0 then playBar=q end
 end
 local first=tonumber(sc._raveTimelineFirstBar1020)
 if type(first)~='number' or first~=first or first<0 then
  first=math.max(0,math.floor((playBar or 0)/span)*span)
 end
 first=math.floor(math.max(0,math.min(131072,first)))
 rect(x,y,w,h,'panel',4,'stroke')
 text('SONG / LIGHT FX  •  '..#cues..' CUES  /  '..#fixtures..' WORLD FIXTURES',x+8,y+7,12,'cyan',math.max(100,w-364))
 local actions={{'lighttimeline1020:prev','BAR ‹'}, {'lighttimeline1020:next','BAR ›'},
  {'lighttimeline1020:zoomout','ZOOM −'}, {'lighttimeline1020:zoomin','ZOOM +'},
  {'lighttimeline1020:filter',only and'PATCH ONLY' or'ALL CUES'}}
 local aw=math.min(73,math.max(47,(w-180)/5-3))
 local controlsStart=x+w-(aw+3)*5-6
 for i,v in ipairs(actions)do
  button(v[1],v[2],controlsStart+(i-1)*(aw+3),y+3,aw,25,
    v[1]=='lighttimeline1020:filter' and only and 'cyan' or 'panel2')
 end
 local left=x+61;local totalWidth=w-73
 local lanes={'LASER','COLOR','ATMOS','ACCENT','OTHER'}
 local top=y+34;local laneH=math.max(9,math.min(13,(h-39)/5))
 local visible,drawn,interactive,conflicts={},{},{},0
 for lane=1,5 do
  local yy=top+(lane-1)*laneH
  if lane%2==1 then rect(x+4,yy-1,w-8,laneH,'panel2')end
  text(lanes[lane],x+8,yy,9,'muted',51)
 end
 for i=0,4 do
  local xx=left+totalWidth*i/4
  rect(xx,top,1,laneH*5,'stroke')
  text(tostring(first+math.floor(span*i/4)+1),xx+2,top-13,9,'muted',34)
 end
 local current=cues[math.max(1,math.min(#cues,math.floor(tonumber(sc.lightCueIndex)or 1)))]
 local cueId=current and current.id
 -- When many overlapping clips collapse into a single lane, render a
 -- density indicator for every 1/32 of the visible song, not 96 repeated
 -- textual labels that would collide with hit rectangles.
 -- PASS1051: source-measured cue density and fixture-group summary.
 local bins={};for b=1,32 do bins[b]=0 end
 for _,q in ipairs(cues)do
  local bar=tonumber(q.bar)
  if bar and bar>=first-16 and bar<first+span then
   if not only or (rig and q.fixtureId==rig.id) then
    local tail=U.lightDeskCueEnd1019(p,q,model)
    if tail>first then
     local lo=math.max(1,math.floor((math.max(first,bar)-first)/span*32)+1)
     local hi=math.min(32,math.ceil((math.min(first+span,tail)-first)/span*32))
     for b=lo,math.max(lo,hi)do bins[b]=bins[b]+1 end
    end
   end
  end
 end
 for b=1,32 do
  local height=math.min(7,bins[b]*1.7)
  if height>0 then rect(left+(b-1)*totalWidth/32,top+laneH*5+1,totalWidth/32-1,height,'cyan')end
 end
 if current then
  sc._raveTimelineSourceCaption1051={id=current.id,kind=current.type,
    fixture=current.fixtureId,bar=current.bar,duration=current.duration}
 else sc._raveTimelineSourceCaption1051=nil end
 for index,q in ipairs(cues)do
  local bar=tonumber(q.bar)
  if type(bar)=='number' and bar==bar and bar>=0 and bar<first+span then
   -- Cull before conductor calls; 2,048 cue projects must not require
   -- evaluating every distant cue's tempo map on every GPU frame.
   if bar>=first-16 and (not only or q.fixtureId==rig.id) then
    local last=U.lightDeskCueEnd1019(p,q,model)
    if last>first then
     local clipStart=math.max(first,bar);local clipEnd=math.min(first+span,last)
     local xx=left+totalWidth*(clipStart-first)/span
     local ww=math.max(2,totalWidth*(clipEnd-clipStart)/span)
     local lane=U.lightDeskLane1019(q);local yy=top+(lane-1)*laneH
     local selected=cueId and q.id==cueId
     local tint=q.muted and'muted'or(selected and'orange' or
       (lane==1 and'cyan' or lane==2 and'purple' or lane==3 and'blue' or'pink'))
     rect(xx,yy+1,ww,math.max(4,laneH-3),tint,2)
     drawn[#drawn+1]={id=q.id,x=xx,y=yy,w=ww,lane=lane,index=index}
     -- Reject overlapping pick surfaces rather than silently letting one
     -- cue's touch face steal selection from another.
     if ww>=14 and q.id and tostring(q.id):match('^[%w_%-]+$') then
      local face={x=xx,y=yy,w=ww,h=math.max(8,laneH-1)}
      local free=true
      for _,old in ipairs(interactive)do
       if face.x<old.x+old.w and old.x<face.x+face.w and
          face.y<old.y+old.h and old.y<face.y+face.h then free=false;break end
      end
      if free then
       hits[#hits+1]={id='lightdeskcue1020:'..q.id,x=face.x,y=face.y,
         w=face.w,h=face.h,strictTouch=true}
       interactive[#interactive+1]=face;visible[tostring(q.id)]=true
      else conflicts=conflicts+1 end
     end
    end
   end
  end
 end
 if playBar and playBar>=first and playBar<=first+span then
  local xx=left+totalWidth*(playBar-first)/span
  rect(xx,top,2,laneH*5,'orange')
 end
 -- Cue identity is concise and not repeated inside every 3px clip.
 if current and h>=110 then
  text('SELECTED  '..tostring(current.type or'LIGHT'):upper()..' / '..
    tostring(current.fixtureId or'GLOBAL')..' / BAR '..string.format('%.2f',(tonumber(current.bar)or 0)+1),
    x+9,y+h-15,10,'orange',math.max(40,w-18))
 end
 -- Read-only, project-bound view receipt: hit routing must verify the exact
 -- project pointer and change serial that were drawn.
 sc._raveDeskTimeline1020={project=p,serial=tonumber(p._changeSerial)or 0,
   first=first,span=span,selectedId=cueId,filtered=only,rigId=rig and rig.id,
   visible=visible,drawn=drawn,hitCount=#interactive,occluded=conflicts,
   bounds={x=x,y=y,w=w,h=h},playBar=playBar,cueCount=#cues}
end

-- Pass995-997: TRUE FULL-CANVAS Light FX studio, not a stretched snapshot or
-- an alternate optics renderer. This layer owns all hit faces and skips the
-- Beat Maker header, workspace bars and lower empty panel while active.
-- Use exactly the original host Canvas / captured textures. Readback remains
-- limited to the explicit SAVE A/B actions, never the live draw loop.
function U.lightStudioFullCanvas995(sc,phone,landscape)
 local cam=sc._lightCamera969
 local portrait=(W==360)
 local proDesk=not portrait and not landscape and sc._raveProDesk1014==true
 local dockWidth=proDesk and 286 or 0
 local editorWidth=W-(proDesk and dockWidth+4 or 0)
 local gap=4
 local titleH=landscape and 33 or 41
 rect(0,0,W,H,'bg')
 rect(0,0,W,titleH,'top')
 text(portrait and 'LIGHT FX / 3D' or 'LIGHT FX / WORLD STUDIO',12,
   landscape and 8 or 11,portrait and 16 or 19,'text',
   W-(portrait and 181 or 480))
 local exitW=portrait and 58 or (landscape and 115 or 163)
 local liveW=portrait and 87 or (landscape and 121 or 163)
 button('lightcameralive',sc._raveLiveCamera970 and (portrait and '3D ON' or 'LIVE WORLD: ON')
   or (portrait and 'ARM 3D' or 'RE-ARM LIVE WORLD'),
   W-12-exitW-gap-liveW,5,liveW,titleH-10,
   sc._raveLiveCamera970 and 'green' or 'panel2')
 button('lightfullclose995',portrait and 'CLOSE' or 'EXIT FULL CANVAS',
   W-12-exitW,5,exitW,titleH-10,'panel2')
 if not portrait and not landscape and sc._raveProDesk1014~=nil then
  button('lightprodesk1014',proDesk and'MAX VIEW'or'SHOW INSPECTOR',
    W-12-exitW-gap-liveW-gap-142,5,138,titleH-10,
    proDesk and'cyan'or'panel2')
 end
 local commands={{'lightcapture975:A','SAVE A'}, {'lightcapture975:B','SAVE B'},
  {'lightfocusview995:LIVE','VIEW LIVE'}, {'lightfocusview995:A','VIEW A'},
  {'lightfocusview995:B','VIEW B'}, {'lightfocuspair995','A/B WIPE'},
  {'lightreview1007','SHOW QA'}, {'lightissue1008:-','FIND ‹'},
  {'lightissue1008:+','FIND ›'}}
 local cols=portrait and 5 or 9
 local bh=landscape and 26 or (portrait and 33 or 34)
 local bw=(editorWidth-24-gap*(cols-1))/cols
 local toolTop=titleH+5
 for i,item in ipairs(commands)do
  local k=i-1;local col=k%cols;local row=math.floor(k/cols)
  local isWipe=item[1]=='lightfocuspair995'
  local active=isWipe and sc._raveFocusPair995 or
   (item[1]:find('lightfocusview995:',1,true) and not sc._raveFocusPair995 and
    (sc._raveCompareView975 or 'LIVE')==item[1]:sub(19))
  button(item[1],item[2],12+col*(bw+gap),toolTop+row*(bh+gap),bw,bh,
   active and 'cyan' or 'panel2')
 end
 local rows=math.ceil(#commands/cols)
 local viewportTop=toolTop+rows*(bh+gap)+5
 local botRows=portrait and 4 or 2
 local footer=portrait and 18 or 19
 local footerBH=landscape and 24 or (portrait and 31 or 29)
 local controlsTop=H-footer-botRows*(footerBH+gap)-5
 local previewBottom=controlsTop-21
 local viewX=12;local viewY=viewportTop
 local viewW=editorWidth-24
 local deskTimelineH=proDesk and 111 or 0
 local viewH=math.max(28,previewBottom-viewY-deskTimelineH)
 rect(viewX,viewY,viewW,viewH,'shadow',5,'stroke')
 local mode=sc._raveFocusPair995 and 'WIPE' or (sc._raveCompareView975 or 'LIVE')
 local frame,why=nil,'LIVE WORLD FRAME WAIT'
 if not sc._raveLiveCamera970 then
  why=tostring(sc._raveLiveArmStatus440 or 'SELECT ARM 3D / ORIGINAL GAME WORLD REQUIRED')
 end
 local a,b
 local eligible,eligibility=nil,'NO SAVED A/B FRAME'
 if sc._raveFocusPair995 then
  local saved=sc._raveCompare975
  a,b=saved and saved.A,saved and saved.B
  if a and b and a.image and b.image and a.width==b.width and a.height==b.height
    and a.width>=64 and a.height>=64 then
   if cam and cam.comparisonEligibility then eligible,eligibility=(cam.viewComparisonEligibility or cam.comparisonEligibility)(sc)end
   frame=a
  else
   why='A/B WIPE REQUIRES TWO SAME-SIZE SAVED FRAMES'
  end
 elseif mode=='A' or mode=='B' then
  if cam and cam.comparisonFrame then frame,why=cam.comparisonFrame(sc)end
 else
  if sc._raveLiveCamera970 and cam and cam.liveFrameFor then
   frame,why=cam.liveFrameFor(sc)
  elseif cam and cam.frameFor then
   frame,why=cam.frameFor(sc)
   if not frame and not sc._raveLiveCamera970 then
    why=tostring(sc._raveLiveArmStatus440 or why)
   end
  end
 end
 local imageRect=nil
 if frame and frame.image and G and G.draw and
  type(frame.width)=='number' and type(frame.height)=='number' and
  frame.width>=64 and frame.height>=64 then
  local inset=6
  local aw,ah=viewW-2*inset,viewH-2*inset
  local fit=math.min(aw/frame.width,ah/frame.height)
  local dw,dh=frame.width*fit,frame.height*fit
  local dx=viewX+(viewW-dw)/2;local dy=viewY+(viewH-dh)/2
  local function drawImage(img)
   G.setColor(1,1,1,1)
   G.draw(img,px(dx),py(dy),0,s*fit,s*fit)
  end
  if mode=='WIPE' and a and b and G.setScissor then
   local fraction=math.max(.08,math.min(.92,tonumber(sc._raveWipeSplit1002)or.5))
   local cut=dx+dw*fraction
   G.setScissor(px(dx),py(dy),math.max(1,px(cut)-px(dx)),math.max(1,py(dy+dh)-py(dy)))
   drawImage(a.image)
   G.setScissor(px(cut),py(dy),math.max(1,px(dx+dw)-px(cut)),math.max(1,py(dy+dh)-py(dy)))
   drawImage(b.image)
   G.setScissor()
   rect(cut-1,dy,2,dh,'orange')
  elseif mode~='WIPE' then
   drawImage(frame.image);U.lightFixtureGroupLabels(frame,dx,dy,dw,dh)
  else why='GPU SCISSOR UNAVAILABLE / CANNOT WIPE' end
  imageRect={x=dx,y=dy,w=dw,h=dh,scale=fit}
  local sceneNote=(mode=='WIPE' and ('A '..string.format('%.2fs',a.time or 0)..
     ' / B '..string.format('%.2fs',b.time or 0))) or
    (mode=='LIVE' and (frame.live and 'LIVE HOST 3D FRAME' or 'FROZEN HOST FRAME')) or
    ('FROZEN '..mode..' / '..string.format('%.2fs',frame.time or 0))
  rect(viewX+7,viewY+7,math.min(viewW-14,portrait and 195 or 295),23,'panel')
  text(sceneNote,viewX+12,viewY+11,portrait and 10 or 13,'text',
   math.min(viewW-24,portrait and 186 or 285))
  -- The review is an opt-in diagnostic overlay. It never replaces the
  -- original 3D image or computes synthetic beams. A stale audit is obvious.
  local showReview=sc._raveShowReview1007 and sc._lightReview1007
  local review,reviewWhy=showReview and sc._lightReview1007.current(sc)
  -- Pass1043: on desktop the QA result belongs in the source inspector,
  -- never across the live optical framebuffer where it hides actual beams.
  if showReview and not proDesk then
   local rx=viewX+7;local rw=math.min(viewW-14,portrait and 222 or 425)
   local ry=viewY+62
   rect(rx,ry,rw,48,'panel',3)
   if review then
    text(string.format('SOURCE QA  %d FINDINGS / %d LASER / %d FLASH',
      review.issueCount,review.laserCues,review.flashCues),rx+5,ry+4,
      portrait and 8 or 11,'cyan',rw-10)
    local index=sc._raveReviewSelected1008
    local finding=index and review.issues[index] or review.issues[1]
    local details=finding and (finding.kind..' / '..finding.message) or
      'NO AUTHORING FINDINGS / NOT A VISUAL APPROVAL'
    text(details,rx+5,ry+20,portrait and 8 or 10,'orange',rw-10)
   else
    text('SHOW QA STALE / REOPEN TO ANALYZE',rx+5,ry+8,
      portrait and 9 or 11,'orange',rw-10)
   end
  end
  if mode=='WIPE' then
   local truth=eligible and 'MATCHED SOURCE + CAMERA / GPU PIXELS FROM A AND B'
    or ('HISTORICAL INSPECTION ONLY / '..tostring(eligibility))
   -- Pass1002: true, adjustable host-texture wipe, with a complete-view
   -- horizontal hit track. Historical captures remain explicitly labelled.
   local trackX,trackY,trackW= viewX+7,previewBottom+2,viewW-14
   local split=math.max(.08,math.min(.92,tonumber(sc._raveWipeSplit1002)or.5))
   rect(trackX,trackY,trackW,13,'panel2',3)
   rect(trackX+trackW*split-2,trackY,4,13,'orange')
   text('A',trackX+5,trackY+1,9,'text',24)
   text('B',trackX+trackW-14,trackY+1,9,'text',12)
   -- The track is owned by the full-canvas widget, never by the underlying GB HUD.
   hits[#hits+1]={id='lightwipesplit1002',kind='wipe-track',
      x=trackX,y=trackY,w=trackW,h=13,strictTouch=true}
   sc._raveInspectTrack1004={x=trackX,y=trackY,w=trackW,h=13,kind='wipe-track'}
   text(truth,viewX+7,viewY+34,portrait and 9 or 11,
    eligible and 'green' or 'orange',viewW-14)
  elseif mode~='LIVE' then
   sc._raveInspectTrack1004=nil
   text('HISTORICAL CAPTURE / NOT A LIVE FRAME',viewX+7,previewBottom+3,
    portrait and 9 or 11,'orange',viewW-14)
  else
   local clock=sc._lightSourceClock971
   local total=clock and clock.duration and clock.duration(sc)
   local current=clock and clock.cursor and clock.cursor(sc)
   if frame.live and type(total)=='number' and total>.001 and
      type(current)=='number' and current==current then
    local tx,ty,tw=viewX+7,previewBottom+2,viewW-14
    local progress=math.max(0,math.min(1,current/total))
    rect(tx,ty,tw,13,'panel2',3)
    rect(tx,ty,math.max(2,tw*progress),13,'cyan',2)
    for i=1,7 do rect(tx+tw*i/8,ty,1,13,'stroke')end
    -- Show song-position authoring findings only after an explicit scan.
    -- The markers are cues to inspect, not evidence of unsafe flashing.
    if sc._raveShowReview1007 and sc._lightReview1007 then
     local review=sc._lightReview1007.current(sc)
     if review and total>0 then
      for i=1,math.min(#review.issues,64)do
       local item=review.issues[i]
       local marker=tx+tw*math.max(0,math.min(1,item.time/total))
       rect(marker,ty,2,13,item.level=='warning' and 'orange' or 'pink')
      end
     end
    end
    text('0',tx+4,ty+1,9,'text',18)
    text(string.format('SONG / %.1fs of %.1fs',current,total),tx+tw*.33,ty+1,9,'text',tw*.52)
    sc._raveInspectTrack1004={x=tx,y=ty,w=tw,h=13,kind='song-track'}
    hits[#hits+1]={id='lightsongseek1004',kind='song-track',x=tx,y=ty,w=tw,h=13,strictTouch=true}
   else
    sc._raveInspectTrack1004=nil
    text('REAL HOST 3D / GPU OPTICS RECEIPT',viewX+7,previewBottom+3,
     portrait and 9 or 11,'green',viewW-14)
   end
  end
 else
  sc._raveInspectTrack1004=nil
  text('3D FRAME: '..tostring(why),viewX+12,viewY+22,
    portrait and 11 or 16,'orange',viewW-24)
  text('No simulated optical image or stale LIVE fallback.',viewX+12,
    viewY+51,portrait and 10 or 13,'muted',viewW-24)
 end
 if proDesk then
  -- Timeline is part of the actual live music/lightshow source hierarchy.
  -- It sits outside the 3D image and its scissor, so the viewport remains
  -- the untouched original GPU rendering at every camera angle.
  local model=V and V.require and V.require('MusicMaker') or nil
  U.lightDeskTimeline1019(sc,viewX,viewY+viewH+7,viewW,
    math.max(40,deskTimelineH-12),model)
 else sc._raveDeskTimeline1020=nil end
 -- Bottom workbench: cue, source-clock, fixture, and real camera controls.
 -- All buttons remain in front of the preview and use existing guarded
 -- production action IDs. Buttons never edit fixture/map world positions.
 local actions=portrait and {
  {{'lightcomparebeam:-','BEAM ‹'},{'lightcomparebeam:+','BEAM ›'},
   {'lightsource971:prev','CUE ‹'},{'lightsource971:next','CUE ›'}},
  {{'lightsource971:minus','−0.25s'},{'lightsource971:plus','+0.25s'},
   {'lightsource971:barprev','BAR ‹'},{'lightsource971:barnext','BAR ›'}},
  {{'lightsource971:play','PLAY'},{'lightsource971:stop','STOP'},
   {'lightsource971:focus','TO CUE'},{'lightpreview972','BEAM MODE'}},
  {{'lightcameraview:PLAYER','PLAYER'},{'lightcameraview:FPV','FPV'},
   {'lightcameraview:ANGLE35','35°'},{'lightcameraview:LOOKUP','LOOK UP'}}
 } or {
  {{'lightcomparebeam:-','BEAM ‹'},{'lightcomparebeam:+','BEAM ›'},
   {'lightsource971:prev','CUE ‹'},{'lightsource971:next','CUE ›'},
   {'lightsource971:minus','−0.25s'},{'lightsource971:plus','+0.25s'},
   {'lightsource971:barprev','BAR ‹'},{'lightsource971:barnext','BAR ›'},
   {'lightsource971:play','PLAY'},{'lightsource971:stop','STOP'}},
  {{'lightcameraview:PLAYER','PLAYER LIVE'},{'lightcameraview:FPV','FPV'},
   {'lightcameraview:ANGLE35','35° VIEW'},{'lightcameraview:LOOKUP','LOOK UP'}}
 }
 if cam and cam.walkFor and cam.walkFor(sc) then
  local row=actions[#actions];row[#row]={'lightcameraview:APPROACH','WALK ›'}
 end
 for r,items in ipairs(actions)do
  local n=#items;local unit=(editorWidth-24-gap*(n-1))/n
  for i,item in ipairs(items)do
   local active=item[1]=='lightcameraview:'..tostring(sc.lightCameraView or 'PLAYER')
   button(item[1],item[2],12+(i-1)*(unit+gap),
    controlsTop+(r-1)*(footerBH+gap),unit,footerBH,active and 'cyan' or 'panel2')
  end
 end
 local cursor=sc._lightSourceClock971 and sc._lightSourceClock971.cursor
 local time,clock
 if cursor then time,clock=cursor(sc) end
 local receipt
 if mode=='LIVE' then
  local fixtures=sc.project and sc.project.lightshow and sc.project.lightshow.fixtures or {}
  local selected=fixtures[tonumber(sc.lightRigIndex) or 1]
  local optical='WAITING FOR LIVE FRAME'
  if frame and frame.live then
   optical=frame.gpuDrawn and (tostring(frame.previewSubmitted or 0)..' DRAWN') or 'NO VERIFIED BEAM'
  end
  receipt=(selected and ('PATCH '..tostring(selected.name or selected.id)) or 'NO PATCH')..' / '..optical
 else
  receipt=cam and cam.comparisonFocusLabel and cam.comparisonFocusLabel(sc) or 'NO PAIRED BEAMS'
 end
 local status=receipt..' / '..(time and string.format('%.2fs',time) or 'NO SONG CLOCK')..
   ' / '..tostring(clock or 'NO AUDIO')
 text(status,13,H-footer+3,portrait and 9 or 11,'cyan',editorWidth-26)
 -- Pass1014-1017: persistent pro-console inspector alongside the ORIGINAL
 -- renderer, never a second synthetic image. The dock owns disjoint hit faces
 -- and reads existing saved fixtures/cues. Only explicit navigation is mutable.
 if proDesk then
  local dx=editorWidth+1;local dw=W-dx-12
  local top=viewY;local dh=H-footer-top
  rect(dx,top,dw,dh,'panel',5,'stroke')
  rect(dx,top,dw,35,'panel2',4)
  text('INSPECTOR / SHOW',dx+12,top+9,17,'text',dw-24)
  local pane=sc._raveDeskPane1021 or 'CUE'
  if pane~='CUE' and pane~='PATCH' and pane~='OUTPUT' then pane='CUE' end
  local tabGap=4;local tabW=(dw-20-2*tabGap)/3
  for i,item in ipairs({'CUE','PATCH','OUTPUT'})do
   button('lightdeskpane1021:'..item,item,dx+10+(i-1)*(tabW+tabGap),top+39,
    tabW,27,item==pane and'cyan'or'panel2')
  end
  local p=sc.project or{}
  local show=p.lightshow or {};local fixtures=show.fixtures or{};local cues=show.cues or{}
  local rigIndex=math.max(1,math.min(#fixtures,math.floor(tonumber(sc.lightRigIndex)or 1)))
  local cueIndex=math.max(1,math.min(#cues,math.floor(tonumber(sc.lightCueIndex)or 1)))
  local chosen=fixtures[rigIndex];local cue=cues[cueIndex]
  local py1=top+74
  if pane=='CUE' then
   text('SELECTED SONG CUE',dx+12,py1,11,'cyan',dw-24)
   text(cue and tostring(cue.type or cue.lane or 'LIGHT CUE'):upper() or 'NO CUE SELECTED',
     dx+12,py1+17,14,'text',dw-24)
   local bar=cue and tonumber(cue.bar);local dur=cue and tonumber(cue.duration)
   text(bar and string.format('BAR %.2f  /  %.2fs',bar+1,dur or 0) or
    'ADD A CUE IN THE SONG ARRANGER',dx+12,py1+36,11,'muted',dw-24)
   text(cue and string.format('DIM %d%%  /  %s',
    math.floor((tonumber(cue.amount)or 0)*100+.5),cue.muted and'MUTED' or 'ACTIVE') or
    'NO CUE ATTRIBUTES',dx+12,py1+53,11,'cyan',dw-24)
   local bw=(dw-28)/3
   button('lightsource971:prev','‹ CUE',dx+10,py1+73,bw,28,'panel2')
   button('lightsource971:focus','TO CUE',dx+14+bw,py1+73,bw,28,'panel2')
   button('lightsource971:next','CUE ›',dx+18+2*bw,py1+73,bw,28,'panel2')
   button('lightdeskedit1023:INSPECT','EDIT CUE',dx+10,py1+106,
      (dw-24)/2,28,'cyan',not cue)
   button('lightdeskedit1023:MOTION','AIM/COLOR',dx+14+(dw-24)/2,py1+106,
      (dw-24)/2,28,'panel2',not cue)
   py1=py1+146
  elseif pane=='PATCH' then
   text('PATCH / WORLD-FIXED FIXTURES',dx+12,py1,12,'cyan',dw-24)
   text(chosen and ('ID '..tostring(chosen.id or'?')) or 'NO PATCH SELECTED',
    dx+12,py1+22,11,'text',dw-24)
   button('lightdeskedit1023:RIG','OPEN PATCH EDITOR',dx+10,py1+44,dw-20,29,
     'cyan',not chosen)
   py1=py1+87
  else
   text('SOURCE / GPU PROVENANCE',dx+12,py1,12,'cyan',dw-24)
   text('VIEW '..tostring(sc.lightCameraView or 'PLAYER'),dx+12,py1+20,11,'text',dw-24)
   text('A/B '..tostring(cam and cam.comparisonFocusLabel and
    cam.comparisonFocusLabel(sc) or 'NO CAPTURE'),dx+12,py1+42,10,'cyan',dw-24)
   text('SOURCE RECEIPTS ARE NOT PIXEL APPROVAL',dx+12,py1+64,10,'orange',dw-24)
   button('lightreview1007','RUN SHOW QA',dx+10,py1+88,(dw-24)/2,28,'panel2')
   button('lightdeskedit1023:CURVE','EDIT DIMMER',dx+14+(dw-24)/2,py1+88,
     (dw-24)/2,28,'panel2',not cue)
   py1=py1+128
  end
  rect(dx+8,py1,dw-16,1,'stroke')
  text('FIXTURE PATCH / '..#fixtures,dx+12,py1+8,11,'cyan',dw-24)
  local fy=py1+28
  local available=math.max(0,(top+dh-109)-fy)
  local maxRows=math.max(0,math.min(5,math.floor(available/32)))
  local first=math.max(1,math.min(rigIndex-2,math.max(1,#fixtures-maxRows+1)))
  local last=math.min(#fixtures,first+maxRows-1)
  for i=first,last do
   local f=fixtures[i];local selected=i==rigIndex
   local label=string.format('%02d  %s',i,tostring(f.name or f.id or ('HEAD '..i)))
   button('lightdeskfixture1014:'..i,label,dx+10,fy,dw-20,27,
     selected and'panel3'or'panel2')
   if selected then rect(dx+11,fy+4,3,19,'cyan')end
   fy=fy+32
  end
  if #fixtures==0 then text('NO PATCHED FIXTURES',dx+12,fy+4,11,'muted',dw-24)end
  local bottom=top+dh-89
  -- The lower inspector has a deliberately reserved gap after the visible
  -- patch rows. The source-only QA card uses that gap, not the rendered pixels.
  -- On constrained layouts where there is no gap, preserve the entire patch
  -- and footer instead of painting any panel across controls or the world.
  if sc._raveShowReview1007 and sc._lightReview1007 and fy<=bottom-47 then
   local audit=sc._lightReview1007.current(sc)
   local qy=bottom-45;local qw=dw-18
   rect(dx+9,qy,qw,42,'panel2',3)
   if audit then
    text(string.format('SOURCE QA / %d FINDINGS / %d LASER',
      tonumber(audit.issueCount)or 0,tonumber(audit.laserCues)or 0),
      dx+13,qy+3,10,'cyan',qw-8)
    local n=sc._raveReviewSelected1008
    local issue=n and audit.issues[n] or audit.issues[1]
    text(issue and (issue.kind..' / '..issue.message) or
      'SOURCE ONLY / NOT VISUAL APPROVAL',dx+13,qy+22,9,'orange',qw-8)
   else
    text('SOURCE QA STALE / RERUN SHOW QA',dx+13,qy+10,10,'orange',qw-8)
   end
  end
  rect(dx+8,bottom,dw-16,1,'stroke')
  text(chosen and ('MAP '..tostring(chosen.mapId or'?')..' / '..
    tostring(chosen.anchorMode or 'UNKNOWN'))or'NO WORLD PATCH',
    dx+12,bottom+9,10,'muted',dw-24)
  text('CAMERA '..tostring(sc.lightCameraView or'PLAYER'),dx+12,bottom+27,10,'cyan',dw-24)
  -- PASS1050: Source checks and native optical approval are distinct.
  text('SOURCE QA ONLY / NOT OPTICALLY APPROVED',dx+12,bottom+48,10,'orange',dw-24)
  sc._raveDeskGeometry1014={x=dx,y=top,w=dw,h=dh,pane=pane,viewportWidth=viewW,
    rigIndex=rigIndex,fixtureCount=#fixtures,cueCount=#cues}
 else sc._raveDeskGeometry1014=nil end
 -- This is a native UI geometry receipt only; not physical beam approval.
 sc._raveFocusInspect995={mode=mode,footer=status,view={x=viewX,y=viewY,w=viewW,h=viewH},
  image=imageRect,eligible=eligible,reason=eligibility,
  wipeSplit=math.max(.08,math.min(.92,tonumber(sc._raveWipeSplit1002)or.5)),
  inspectTrack=sc._raveInspectTrack1004,
  sourceSerial=sc.project and sc.project._changeSerial,
  reviewActive=sc._raveShowReview1007==true,
  reviewCount=(sc._lightReview1007 and sc._raveShowReview1007 and
    (function()local r=sc._lightReview1007.current(sc);return r and r.issueCount end)()) or nil}
end

-- Isolated editor readout. Neither this graph nor its source-color keys
-- represent a physical fixture receipt. No brightness animation or flash.
function U.lightSourcePreview596(sc,v,x,y,w,h)
 local elapsed=v:position()
 local progress=elapsed/v.duration
 local compact=w<430
 local power=v:power(elapsed)
 local function chip(hue,label,xx,yy,width)
  local t=tonumber(hue)
  local caption=label..' / --'
  if t and t==t and math.abs(t)<math.huge then
   local u=(t%1)*6
   local function channel(n)return .15+.5*math.max(0,math.min(1,math.abs((u+n)%6-3)-1))end
   rect(xx,yy+2,16,14,{channel(0),channel(4),channel(2)},3)
   caption=label..' / '..(math.floor(t*360+.5)%360)..' deg'
  end
  text(caption,xx+22,yy,12,'text',width-22)
 end
 rect(x,y,w,h,'shadow',6,'stroke')
 text((compact and '' or 'CUE SOURCE / ')..v.kind:gsub('_',' '),x+10,y+10,compact and 12 or 16,'text',w-140)
 button('lightpreview596:close','BACK TO CUES',x+w-124,y+5,116,30,'panel2')
 local caption=v.dark or (v.members and ('FIRST ACTIVE / '..v.members..' MEMBERS') or tostring(v.palette or 'PALETTE'))
 text((compact and 'SOURCE / ' or '')..caption,x+10,y+40,12,v.dark and 'orange' or 'muted',w-20)
 chip(v.hueA,'A',x+10,y+62,(w-20)/2)
 chip(v.hueB,'B',x+10+(w-20)/2,y+62,(w-20)/2)
 local gx,gy,gw,gh=x+11,y+90,w-22,h-181
 rect(gx,gy,gw,gh,'panel2',3)
 for j=1,3 do
  rect(gx+gw*j/4,gy,1,gh,'stroke')
  rect(gx,gy+gh*j/4,gw,1,'stroke')
 end
 color("cyan")
 for i=1,96 do
  G.line(px(gx+gw*(i-1)/96),py(gy+gh*(1-v.samples[i-1])),px(gx+gw*i/96),py(gy+gh*(1-v.samples[i])))
 end
 local cursor=gx+progress*gw
 rect(math.min(cursor,gx+gw-2),gy,2,gh,'orange')
 rect(cursor-3,gy+gh*(1-power)-3,6,6,'orange',3)
 hits[#hits+1]={id='lightpreview596:seek',kind='light-source596',x=gx,y=gy,w=gw,h=gh,strictTouch=true}
 local bottom=y+h
 text(string.format('%.3fs / %.3fs    POWER %.1f%%',elapsed,v.duration,power*100),x+10,bottom-83,compact and 11 or 13,'cyan',w-20)
 text(string.format('SONG %.3fs   /   TAP CURVE TO SEEK',v.start+elapsed),x+10,bottom-63,11,'muted',w-20)
 local bw=(w-32)/3
 local play=v.still and 'STEP ONLY' or elapsed>=v.duration and 'REPLAY' or v.started and 'PAUSE' or 'PLAY'
 button('lightpreview596:prev','-10%',x+10,bottom-40,bw,32,'panel2')
 button('lightpreview596:play',play,x+16+bw,bottom-40,bw,32,'purple',v.still)
 button('lightpreview596:next','+10%',x+22+bw*2,bottom-40,bw,32,'panel2')
end
local function lightWorkbench886(sc,x,y,w,h,phone)
 if sc.concert1175 then
  premiumPanel(x,y,w,h,'purple')
  return V.require('DirectorDesk1175').draw(sc,x,y,w,h,text,rect,button,function(frame,left,top,width,height)
   if frame.lines and frame.count then return V.require('DirectorStage1178').paint(frame,G,px(left),py(top),width*s,height*s,color,s) end
   if frame.plot then
    local stage=frame.stage
    local radius=math.max(105,stage.rx*1.5,stage.rz*1.5)
    local function point(x,y,z)
     local u=.5+(.38*(x-stage.x)+.12*(z-stage.z))/radius
     local v=.70-(y-stage.y)*.0032+.17*(z-stage.z)/radius
     return px(left+width*math.min(.99,math.max(.01,u))),py(top+height*math.min(.98,math.max(.02,v)))
    end
    local colors={'cyan','pink','orange','green'}
    local oldWidth=G.getLineWidth()
    G.setLineWidth(math.max(1,s))
    for i,aim in ipairs(frame.plot)do
     local x,y=point(aim.localX,aim.localY,aim.localZ)
     local a,b=point(aim.fixturePanTargetX,aim.fixturePanTargetY,aim.fixturePanTargetZ)
     color(colors[(i-1)%4+1],.8);G.line(x,y,a,b)
     G.circle('fill',x,y,2*s);G.circle('line',a,b,2*s)
    end
    G.setLineWidth(oldWidth)
    return
   end
   local fit=math.min(width/frame.width,height/frame.height)
   G.setColor(1,1,1,1)
   G.draw(frame.image,px(left+(width-frame.width*fit)/2),py(top+(height-frame.height*fit)/2),0,s*fit,s*fit)
  end)
 end
 local p=sc.project or{};premiumPanel(x,y,w,h,'pink')
 -- Portrait touch: the old title and four header controls did not fit a 360px
 -- virtual canvas; the 3D hit was actually drawn at x=-28 and unreachable.
 -- The parent workspace already labels this page LIGHTSHOW, so devote the
 -- compact first row to four real, entirely onscreen actions instead.
 local narrowTouch=phone and w<390
 if not narrowTouch then text(phone and'FX' or w<1050 and'LIGHT FX' or'LIGHT FX / STUDIO',x+12,y+10,phone and 16 or 18,'text',phone and 32 or 190)end
 if not sc.project then text('CREATE PROJECT FIRST',x+12,y+75,13,'muted',w-24);return end
 local cues=(p.lightshow or{}).cues or{};local page=math.max(1,math.min(2,tonumber(sc.lightCanvasPage)or 1))
 -- PASS1056: every regular CUES view reports the real complete song source;
 -- a selected cue shows its fixture and index instead of another anonymous label.
 if not phone then
  local n=#((p.lightshow or{}).fixtures or{})
  local caption=w<1050 and (#cues..' cues / '..n..' fixtures') or (#cues..' CUES / '..n..' WORLD FIXTURES')
  text(caption,x+12,y+29,10,'cyan',w<1050 and 115 or 185)
 end
 local mode=tostring(sc.lightStudioMode or'TIMELINE')
 if mode~='TIMELINE'and mode~='INSPECT'and mode~='CURVE'and mode~='MOTION'and mode~='CAMERA'and mode~='AUDIT'and mode~='RIG'and mode~='PROGRAM'then mode='TIMELINE';sc.lightStudioMode=mode end
 if phone then
  local quickMode=(mode=='TIMELINE'and'TIMELINE ›')or(mode=='INSPECT'and'CUE EDIT ›')or(mode=='CURVE'and'INTENSITY ›')or(mode=='MOTION'and'AIM/COLOR ›')or(mode=='CAMERA'and'3D CAMERA ›')or(mode=='AUDIT'and'SHOW SCORE ›')or(mode=='PROGRAM'and'PROGRAM ›')or'RIG / BACK ›'
  if narrowTouch then
   button('worldrehearse','3D',x+10,y+9,31,30,'orange')
   button('lightstudiorig',mode=='RIG'and'‹ TIMELINE'or'FIXTURE RIG',x+46,y+9,72,30,mode=='RIG'and'orange'or'panel2')
   button('lightstudiomode',quickMode,x+123,y+9,95,30,'cyan')
  else
   button('worldrehearse','3D',x+w-374,y+9,31,30,'orange')
   button('lightstudiorig',mode=='RIG'and'‹ TIMELINE'or'FIXTURE RIG',x+w-338,y+9,96,30,mode=='RIG'and'orange'or'panel2')
   button('lightstudiomode',quickMode,x+w-236,y+9,90,30,'cyan')
  end
 else
  -- Pass1015: explicit, predictable workspace tabs replace the previous
  -- repeatedly cycling single-button mode selector. Each has its own editor.
  local entries={{'TIMELINE','CUES'},{'RIG','FIXTURES'},{'MOTION','AIM / COLOR'},
   {'CURVE','DIMMER'},{'INSPECT','CUE DETAIL'},{'CAMERA','3D PREVIEW'},
   {'AUDIT','SHOW QA'},{'PROGRAM','PROGRAM'}}
  local tabOffset=w<1050 and 133 or 200;local start=x+tabOffset;local available=math.max(200,w-tabOffset-10)
  local gapTab=4;local step=(available-gapTab*(#entries-1))/#entries
  for i,q in ipairs(entries)do
   local xx=start+(i-1)*(step+gapTab)
   button('lightworktab1015:'..q[1],q[2],xx,y+7,step,34,
      q[1]==mode and'panel3'or'panel2',false,q[1]==mode)
   if q[1]==mode then rect(xx+5,y+38,step-10,2,'cyan')end
  end
 end
 if mode=='PROGRAM' and sc._showProgramming482 and sc._lightScoreModel then
  local desk=sc._showProgramming482
  local page=sc.programPage482 or 1
  local rows,g,f=desk.describe(sc,sc._lightScoreModel,sc._showClock482)
  local yy=y+48;local ww=(w-30)/2
  button('lightprogram:page',desk.pages[page]..' ›',x+10,yy,ww,30,'purple')
  button('lightprogram:cue','Select cue ›',x+17+ww,yy,ww,30,'pink')
  if page==5 then
   U.frame(x+10,yy+32,w-20,53)
   for i,line in ipairs(rows)do text(line,x+20,yy+37+(i-1)*14,phone and 10 or 11,'ink',w-40) end
  else
   for i,line in ipairs(rows)do text(line,x+12,yy+34+(i-1)*16,phone and 10 or 12,i==1 and 'text' or 'muted',w-24)end
  end
  local actions=desk.actions[page];local cols=w<520 and 2 or 3
  local rowCount=math.ceil(#actions/cols)
  local bh=math.max(17,math.min(40,(y+h-yy-88)/rowCount-4))
  local width=(w-20-5*(cols-1))/cols
  for i,q in ipairs(actions) do
   button('lightprogram:'..q[1],q[2],x+10+((i-1)%cols)*(width+5),
    yy+86+math.floor((i-1)/cols)*(bh+4),width,bh,'panel2')
  end
  return
 end
 if mode=='RIG' then U.lightStudioRig956(sc,x,y,w,h,phone);return end
 if mode=='INSPECT' then U.lightStudioInspector955(sc,x,y,w,h,phone);return end
 if mode=='CURVE' then U.lightStudioCurve961(sc,x,y,w,h,phone);return end
 if mode=='MOTION' then U.lightStudioMotion964(sc,x,y,w,h,phone);return end
 if mode=='CAMERA' then U.lightStudioCamera969(sc,x,y,w,h,phone);return end
 if mode=='AUDIT' then U.lightStudioAudit955(sc,x,y,w,h,phone);return end
 if sc.lightSourcePreview596 then
  U.lightSourcePreview596(sc,sc.lightSourcePreview596,x+10,y+48,w-20,h-58)
  return
 end
 local pages={{'LASER','COLOR','WASH','FOG','STROBE'},{'BLACKOUT','CLOUD','SEARCH','NPC','OTHER'}};local lanes=pages[page]
 local compact=not phone and h<330;local top=y+(compact and 88 or(phone and 83 or 85))
 -- The portrait mode selector ends at x+218. Give each painted button its
 -- own face and keep the same five-unit gap used by the other header controls.
 local lanePageX=narrowTouch and(x+223)or(phone and x+w-136 or x+w-137)
 local lanePageWidth=narrowTouch and(w-233)or(phone and 122 or 129)
 button('lightcanvaspage',page==1 and'LANES 1/2 ›'or'‹ LANES 2/2',
  lanePageX,phone and y+9 or y+45,lanePageWidth,phone and 30 or 27,'panel2')
 button('lighteditpage',(sc.lightEditPage or 1)==1 and'EDIT TIMING ›'or'‹ EDIT POWER',x+10,y+45,phone and 100 or 178,phone and 24 or 27,'panel2')
 local navX=x+(phone and 117 or 198);local navW=(w-(phone and 132 or 356))/4
 for j,q in ipairs({{'lightpan:prev','BAR ‹'},{'lightzoom:in','ZOOM +'},{'lightzoom:out','ZOOM −'},{'lightpan:next','BAR ›'}})do
  button(q[1],q[2],navX+(j-1)*(navW+1),y+45,navW-4,phone and 24 or 25,'panel2')
 end
 local laneGap=compact and 2 or 3;local laneH=compact and 20 or (phone and math.max(40,math.floor((h-(top-y)-126)/5)-laneGap) or 44);local labelW=phone and 66 or 95;local cx=x+labelW+7;local cw=w-labelW-22
 -- PASS1057: full songs with many fixtures get four spatial cue bands rather
 -- than 96 copies of a long type label painted on top of one another.
 local fList=((p.lightshow or{}).fixtures or{});local fRank={}
 for i,f in ipairs(fList)do if type(f.id)=='string' then fRank[f.id]=i end end
 local denseCues=#cues>24 and #fList>1 and laneH>=34
 sc._cueFixtureBands1057={enabled=denseCues,fixtureCount=#fList,count=#cues}
 -- Use the editor's zoom/pan default on touch, including landscape.
 local span=math.max(4,tonumber(sc.lightSpan)or (sc.touchMode and 8 or 16));local start=math.max(0,tonumber(sc.lightScroll)or 0)
 local rulerY=top-15
 for t=0,4 do local bx=cx+cw*t/4;rect(bx,top-4,1,laneH*5+12,'panel2',0);text('B'..math.floor(start+t*span/4+1),bx+3,rulerY,9,'muted',40)end
 -- PASS1056: a real 32-column overlap/occupancy index drawn below the bar
 -- ruler. Does NOT generate, reorder, quantize or reclassify any light cue.
 local cueBins={};for b=1,32 do cueBins[b]=0 end
 local scoreModel=sc._lightScoreModel
 -- Both the ruler and lane consume the same tempo/meter conversion. Keep
 -- minimum painted widths separate from the cue's actual time range.
 local function cueLane(q)
  local s=tostring(q.lane or'')..' '..tostring(q.type or'');s=s:upper()
  if s:find('BLACK',1,true)then return'BLACKOUT'end
  if s:find('LASER',1,true)or s:find('BEAM',1,true)then return'LASER'end
  if s:find('COLOR',1,true)or s:find('PALETTE',1,true)then return'COLOR'end
  if s:find('WASH',1,true)then return'WASH'end
  if s:find('FOG',1,true)or s:find('HAZE',1,true)then return'FOG'end
  if s:find('STROBE',1,true)then return'STROBE'end
  if s:find('CLOUD',1,true)then return'CLOUD'end
  if s:find('SEARCH',1,true)then return'SEARCH'end
  if s:find('NPC',1,true)then return'NPC'end
  return'OTHER'
 end
 local lengths,visibleLane={},{}
 for i,q in ipairs(cues)do
  local bar=tonumber(q.bar)or 0;local seconds=math.max(.01,tonumber(q.duration)or .25)
  local bars=scoreModel and (scoreModel.barAtSeconds(p,scoreModel.secondsAtBar(p,bar)+seconds)-bar)or seconds*(tonumber(p.bpm)or 128)/240
  if bar+bars>start and bar<start+span then
   lengths[i]=bars;visibleLane[i]=cueLane(q)
   local lo=math.max(1,math.min(32,math.floor((math.max(start,bar)-start)/span*32)+1))
   local hi=math.max(lo,math.min(32,math.ceil((math.min(start+span,bar+bars)-start)/span*32)))
   for b=lo,hi do cueBins[b]=cueBins[b]+1 end
  end
 end
 for b=1,32 do if cueBins[b]>0 then
  rect(cx+(b-1)*cw/32,rulerY+10,math.max(1,cw/32-1),math.min(4,cueBins[b]*1.25),'cyan')
 end end
 sc._sourceCueOccupancy1056={cueCount=#cues,fixtureCount=#((p.lightshow or{}).fixtures or{}),bins=cueBins,serial=p._changeSerial}
 local selectedFace,overlap
 for li,lane in ipairs(lanes)do local yy=top+(li-1)*(laneH+laneGap)
  rect(x+9,yy,w-20,laneH,'panel2',3);rect(cx,yy,cw,laneH,'shadow',2)
  text(lane,x+14,yy+math.max(3,(laneH-15)/2),phone and 10 or 12,'muted',labelW-9)
  local lastEnd={}
  for i,q in ipairs(cues)do if visibleLane[i]==lane then
   local bar=tonumber(q.bar)or 0;local bars=lengths[i]
   local bx=cx+math.min(cw-4,math.max(0,(bar-start)/span)*cw)
   local ex=cx+math.min(1,(bar+bars-start)/span)*cw;local width=math.max(4,ex-bx-2)
   local bandY,bandH=yy+2,laneH-4
   if denseCues and lane=='LASER' then
    local bands=4;local ix=(fRank[q.fixtureId] or (i-1))%bands
    local step=(laneH-4)/bands
    bandY=yy+2+ix*step;bandH=math.max(3,step-1)
   end
   if bx<(lastEnd[bandY] or cx) then overlap=true end
   lastEnd[bandY]=math.max(lastEnd[bandY] or cx,bx+width)
   rect(bx,bandY,width,bandH,i==(sc.lightCueIndex or 1)and'orange'or(q.manualLock and'green'or'pink'),2)
   -- Use a narrow onset marker to distinguish adjacent cues with the same
   -- fixture group. Direct hit still resolves the original full cue index.
   if denseCues and width>=5 then rect(bx,bandY,math.min(3,width),bandH,'cyan')end
   local face={id='lightcue:'..i,cueIndex=i,x=bx,y=bandY,w=width,h=bandH,strictTouch=true}
   hits[#hits+1]=face
   if i==(sc.lightCueIndex or 1) then selectedFace=face end
   if not denseCues and width>90 then
    local kind=tostring(q.type or'CUE'):upper():gsub('_ACTIVATION','')
    text('#'..i..' '..kind,bx+4,yy+6,phone and 8 or 10,'text',width-8)
   end
  end end
 end
 if #cues==0 then
  -- Venue postcard on the empty desk only. Camera and the real optical
  -- preview still own the entire image once rehearsing.
  local height=5*(laneH+laneGap)-laneGap
  -- Keep the moon round on both short and tall desks. A narrow
  -- display gets a letterboxed venue with the full roofline intact.
  local sw=math.min(cw,height*(phone and 204 or 416)/144)
  local sh=sw*144/(phone and 204 or 416)
  U.tile(phone and 'portrait' or 'stage',cx+(cw-sw)/2,top+(height-sh)/2,sw,sh,.92)
  local badge=math.min(cw-8,138)
  rect(cx+5,top+4,badge,22,'shadow',4)
  U.dial('PALLET TOWN',cx+13,top+8,14,'cream',badge-15)
 end
 -- Simultaneous fixture moves can cover an entire selected cue. Keep its
 -- underline visible and let repeated taps reach each layer at that point.
 if selectedFace then
  rect(selectedFace.x,selectedFace.y+selectedFace.h-2,selectedFace.w,2,'orange')
 end
 local play=tonumber(sc.approvedTransportBar)
 if play and play>=start and play<start+span then
  rect(cx+math.min(cw-2,(play-start)/span*cw),top,2,5*(laneH+laneGap)-laneGap,'text')
 end
 if overlap then text('TAP STACK',x+11,rulerY+3,9,'orange',labelW-4)end
 local selected=cues[math.max(1,math.min(#cues,tonumber(sc.lightCueIndex)or 1))]
 local controlsY=top+5*(laneH+laneGap)+8
 if compact then controlsY=math.min(controlsY,y+h-73)end
 text(selected and('SELECTED '..math.max(1,math.min(#cues,tonumber(sc.lightCueIndex)or 1))..' / '..#cues..'  '..tostring(selected.type):upper()..'  '..tostring(selected.fixtureId or'GLOBAL')..'  B'..string.format('%.2f',(selected.bar or 0)+1)..'  '..math.floor((selected.amount or 0)*100)..'%')or'Choose a cue to start',x+12,controlsY,phone and 10 or 12,'cyan',math.max(0,w-239))
 button('rehearse:open','Directors',x+w-216,controlsY-5,99,25,'cyan')
 button('lightfinder1173','Cue Finder',x+w-112,controlsY-5,100,25,'purple')
 local yb=controlsY+23;local unit=(w-29)/3;local bh=compact and 25 or 33
 if yb+bh<y+h then
  button('lightquickcue','+ LASER CUE',x+10,yb,unit,bh,'pink')
  button('advaction:8','+ COLOR',x+15+unit,yb,unit,bh,'purple')
  button('advaction:10','+ FOG',x+20+unit*2,yb,unit,bh,'cyan')
 end
 if yb+bh*2+7<y+h then
  if (sc.lightEditPage or 1)==1 then
   local part=(w-35)/4
   button('lightedit:barminus','BAR −',x+10,yb+bh+5,part,bh,'panel2',not selected)
   button('lightedit:barplus','BAR +',x+15+part,yb+bh+5,part,bh,'panel2',not selected)
   button('lightedit:durminus','LENGTH −',x+20+2*part,yb+bh+5,part,bh,'panel2',not selected)
   button('lightedit:durplus','LENGTH +',x+25+3*part,yb+bh+5,part,bh,'cyan',not selected)
  else
   button('advaction:17','DIM CUE',x+10,yb+bh+5,unit,bh,'panel2',not selected)
   button('advaction:18','BRIGHTEN CUE',x+15+unit,yb+bh+5,unit,bh,'panel2',not selected)
   button('advaction:32','PREVIEW CUE',x+20+unit*2,yb+bh+5,unit,bh,'cyan',not selected)
  end
 end
end
-- Use the successful Source snapshot for playing slots. A pending handoff
-- describes only lanes that the queued job will change at its boundary.
function U.performSlotDisplay(sc,scene,track)
 local id=track.id
 local active=sc.performActive and sc.performSceneId==scene.id
 local queue=sc.performQueue
 local queued=queue and queue.sceneId==scene.id and
  (not queue.isClip or (queue.queuedTracks and queue.queuedTracks[id]~=nil) or queue.clipTrackId==id)
 local snapshot
 if queued then snapshot=queue.job and queue.job.performSlots
 elseif active then snapshot=sc.performSlots end
 local slot
 if snapshot then slot=snapshot[id]
 else
  local patternId=scene.patterns and scene.patterns[id]
  local overrides
  if queued then overrides=queue.launcherOverrides or queue.queuedTracks
  elseif active then overrides=sc.performClipOverrides end
  if overrides and overrides[id]~=nil then patternId=overrides[id]
  elseif queued and queue.clipTrackId==id then
   if queue.clipStop then patternId=false else patternId=queue.clipPatternId or patternId end
  end
  if patternId==false then slot=false
  elseif patternId then
   local patterns=track.frozen and track.freezeSource and track.freezeSource.patterns or track.patterns
   for _,pat in ipairs(patterns or {})do
    if pat.id==patternId then slot={name=pat.name or "PATTERN",muted=track.mute};break end
   end
  end
 end
 if slot==false then
  if queued then return "STOP QUEUED","STOP QUEUED","orange" end
  if active then return "STOPPED","STOPPED","panel2" end
 end
 if not slot then
  if queued and active and sc.performSlots and sc.performSlots[id] then
   return "STOP QUEUED","STOP QUEUED","orange"
  end
  return "EMPTY","EMPTY","panel2"
 end
 if queued then return "QUEUED / "..slot.name,"QUEUED","orange" end
 if active then
  if slot.muted then return "MUTED / "..slot.name,"MUTED","panel2" end
  return "LIVE / "..slot.name,"PLAYING","green"
 end
 return slot.name,"ASSIGNED","purple"
end
local function performWorkbench886(sc,x,y,w,h,phone)
 local p=sc.project or{};premiumPanel(x,y,w,h,'orange')
 text('PERFORM / LIVE CLIP GRID',x+12,y+10,phone and 15 or 20,'text',w-24)
 if not sc.project then text('CREATE A PROJECT FIRST',x+12,y+68,13,'muted',w-24);return end
 local tracks=p.tracks or{};local scenes=p.scenes or{};local compact=not phone and h<330
 if phone then text(U.performClockLabel(sc),x+12,y+29,10,'cyan',w-24)
 elseif compact then text(U.performClockLabel(sc),x+280,y+12,12,'cyan',w-292)end
 local left=x+(phone and 78 or 108);local top=y+(compact and 90 or(phone and 140 or 105))
 local maxCols=phone and 3 or(compact and 4 or 6)
 local gap=5
 local minHeight=compact and 30 or(phone and 47 or 42)
 local rowBudget=h-(top-y)-45
 local maxRows=math.max(1,math.min(compact and 4 or 5,math.floor(rowBudget/(minHeight+gap))))
 local firstTr=math.max(1,math.min(tonumber(sc.performTrackFirst)or 1,math.max(1,#tracks-maxCols+1)))
 local firstScene=math.max(1,math.min(tonumber(sc.performSceneFirst)or 1,math.max(1,#scenes-maxRows+1)))
 local countCols=math.max(1,math.min(maxCols,#tracks));local cellW=(w-(left-x)-14)/countCols-4
 local visibleRows=math.max(1,math.min(maxRows,#scenes))
 local cellH=math.min(compact and 35 or(phone and 68 or 52),math.floor(rowBudget/visibleRows)-gap)
 sc.performTrackFirst,sc.performSceneFirst=firstTr,firstScene
 if phone then
  local half=(w-31)/2
  button('advaction:1',sc.performRecording and'STOP + CAPTURE'or'RECORD TO SONG',x+10,y+43,half,34,sc.performRecording and'red'or'cyan')
  button('advaction:2','QUANTIZE: '..tostring(sc.performQuantize or'BAR'),x+16+half,y+43,half,34,'panel2')
  text('VISIBLE TRACKS '..firstTr..'–'..math.min(#tracks,firstTr+countCols-1),x+12,y+92,10,'muted',w-125)
  button('performcolprev','TRK ‹',x+w-113,y+85,48,32,'panel2',firstTr==1)
  button('performcolnext','TRK ›',x+w-60,y+85,48,32,'panel2',firstTr+countCols>#tracks)
 else
  button('advaction:1',sc.performRecording and'STOP + CAPTURE'or'RECORD TO SONG',x+12,y+42,compact and 145 or 179,compact and 25 or 33,sc.performRecording and'red'or'cyan')
  button('advaction:2','QUANTIZE: '..tostring(sc.performQuantize or'BAR'),x+(compact and 160 or 200),y+42,compact and 140 or 188,compact and 25 or 33,'panel2')
  local navX=x+w-(compact and 139 or 168);local navW=compact and 60 or 76
  button('performcolprev','TRK ‹',navX,y+42,navW,compact and 25 or 33,'panel2',firstTr==1)
  button('performcolnext','TRK ›',navX+navW+4,y+42,navW,compact and 25 or 33,'panel2',firstTr+countCols>#tracks)
 end
 for col=1,countCols do local ti=firstTr+col-1;local tr=tracks[ti];if tr then text(tostring(tr.name or('TRACK '..ti)),left+(col-1)*(cellW+gap)+3,top-21,phone and 9 or 11,'muted',cellW-4)end end
 for r=1,math.min(maxRows,#scenes)do local si=firstScene+r-1;local scene=scenes[si];if scene then
  local yy=top+(r-1)*(cellH+gap)
  local name=tostring(scene.name or('SCENE '..si));if phone and name:upper()=='BREAKDOWN'then name='BREAK DOWN'end
  local sceneActive=sc.performActive and sc.performSceneId==scene.id
  local sceneQueued=sc.performQueue and not sc.performQueue.isClip and sc.performQueue.sceneId==scene.id
  local sceneLabel=(sceneQueued and 'QUEUED / ' or sceneActive and 'LIVE / ' or '')..name
  button('performscene:'..si,sceneLabel,x+9,yy,(left-x)-13,cellH,sceneQueued and 'orange' or sceneActive and 'green' or 'panel2')
  for col=1,countCols do local ti=firstTr+col-1;local tr=tracks[ti];if tr then
   local label,_,accent=U.performSlotDisplay(sc,scene,tr)
   button('performclip:'..si..':'..ti,label,left+(col-1)*(cellW+gap),yy,cellW,cellH,accent)
  end end
 end end
 -- An empty grid has no pages or clips to stop. Offer the same Ideas
 -- route used by Arrange without opening a transaction or adding a scene.
 if #scenes==0 then
  local buttonH=phone and 40 or (compact and 29 or 36)
  local yy=math.min(top+5,y+h-buttonH-6)
  local bw=math.min(184,math.floor(w*.47))
  text('NO SCENES YET',x+14,yy+math.floor((buttonH-14)/2),phone and 11 or 13,'muted',w-bw-34)
  button('ideas','OPEN IDEAS',x+w-bw-12,yy,bw,buttonH,'cyan')
  return
 end
 local by=top+math.min(maxRows,#scenes)*(cellH+gap)+5
 if by+34<y+h then
  button('performrowprev','SCENES -',x+12,by,(w-33)/3,32,'panel2',firstScene==1)
  button('performrownext','SCENES +',x+18+(w-33)/3,by,(w-33)/3,32,'panel2',firstScene+maxRows>#scenes)
  button('performselectedstop','STOP CLIP',x+24+2*(w-33)/3,by,(w-33)/3,32,'orange',#tracks==0 or #scenes==0)
 end

end

local function advancedProjectSummary(sc,x,y,w,h,phone)
 local tab=sc.approvedTab or"";local p=sc.project or{}
 if tab=="MELODY" and sc.project then pianoProjectSummary(sc,x,y,w,h,phone);return end
 if tab=="FX" then fxWorkbench886(sc,x,y,w,h,phone);return end
 if tab=="MASTER" then masterWorkbench886(sc,x,y,w,h,phone);return end
 if tab=="LIGHTSHOW" then lightWorkbench886(sc,x,y,w,h,phone);return end
 if tab=="PERFORM" then performWorkbench886(sc,x,y,w,h,phone);return end
 local accent=({ARRANGE="cyan",FX="purple",MASTER="green",LIGHTSHOW="pink",PERFORM="orange",MELODY="pink"})[tab]or"purple"
 premiumPanel(x,y,w,h,accent)
 text(ADVANCED[tab]or"WORKSPACE",x+15,y+13,phone and 17 or 21,"text",w-26)
 text(tostring(p.title or"NO PROJECT"),x+15,y+48,phone and 13 or 17,"muted",w-28)
 if not sc.project then text("CREATE A BEAT FIRST",x+15,y+87,phone and 13 or 17,"orange",w-28);return end
 local items,unit,emptyMessage={},"","NO EVENTS IN THIS WORKSPACE"
 if tab=="ARRANGE" then
  local names={};for i,scene in ipairs(p.scenes or{})do if scene.id then names[scene.id]=scene.name else names["__legacy_"..i]=scene.name end end
  local arrangeSelCount=0;for _,v in pairs(sc.arrangeSelected or{})do if v then arrangeSelCount=arrangeSelCount+1 end end
  for i,v in ipairs(p.arrangement or{})do local selected=(sc.arrangeSelected or{})[v.id]==true;local c=v.muted and"muted"or(selected and"orange"or(i==sc.arrangeIndex and"cyan"or"purple"))
   items[#items+1]={pos=tonumber(v.startBar)or 0,len=tonumber(v.bars)or 1,label=tostring(names[v.sceneId]or("SECTION "..i)),color=c,lane=1,hitId="arrangeitem:"..i,sourceId=v.id,clipType="section"}
  end
  local audioSelCount=0;for _,v in pairs(sc.audioClipSelected or{})do if v then audioSelCount=audioSelCount+1 end end
  local sectionCount=#items;for i,v in ipairs(p.audioClips or{})do local selected=(sc.audioClipSelected or{})[v.id]==true;local c=v.muted and"muted"or(selected and"orange"or(i==(sc.approvedAudioClipIndex or 1)and"cyan"or"cyan"));items[#items+1]={pos=tonumber(v.startBar)or 0,len=tonumber(v.bars)or 1,label=tostring(v.name or("AUDIO "..i)),color=c,lane=2,hitId="audioitem:"..i,sourceId=v.id,clipType="audio"}end
  local regionCount,regionSelected=0,0;for ri,v in ipairs(p.trackRegions or{})do regionCount=regionCount+1;local trName="TRACK";for _,tr in ipairs(p.tracks or{})do if tr.id==v.trackId then trName=tr.name or trName;break end end;local chosen=(sc.arrangeRegionSelected or{})[v.id]==true;if chosen then regionSelected=regionSelected+1 end;items[#items+1]={pos=tonumber(v.startBar)or 0,len=tonumber(v.bars)or 1,label=tostring(trName).." / "..tostring(v.name or"REGION"),color=v.muted and"muted"or(chosen and"orange"or"green"),lane=3,hitId="trackregion:"..ri,sourceId=v.id,sourceRef=v,clipType="region"}end
  unit="SECTIONS "..sectionCount.." / AUDIO "..#(p.audioClips or{}).." / SELECTED "..arrangeSelCount.."+"..audioSelCount.."+"..regionSelected.." / TRACK REGIONS "..regionCount;button("ideas","IDEAS / SCENES",x+w-(phone and 196 or 288),y+(phone and 10 or 12),phone and 100 or 138,phone and 36 or 34,"purple");if not phone then button("addtrack","+ ADD TRACK",x+w-442,y+12,136,34,"cyan")end
 elseif tab=="LIGHTSHOW" then
  for _,v in ipairs(p.lightshow and p.lightshow.cues or{})do
   items[#items+1]={pos=tonumber(v.bar)or 0,len=tonumber(v.duration)or .2,label=tostring(v.type or"CUE"),color="cyan"}
  end
  unit="AUTHORED CUES "..#items
 elseif tab=="MELODY" then
  local chosen=nil
  for _,tr in ipairs(p.tracks or{})do
   if tr.id==sc.melodyTrackId then chosen=tr;break end
   if not chosen and tr.type=="synth"then chosen=tr end
  end
  local pat=chosen and chosen.patterns and chosen.patterns[1]
  for _,v in ipairs(pat and pat.notes or{})do
   items[#items+1]={pos=tonumber(v.start)or 0,len=tonumber(v.length)or .25,label=tostring(v.pitch or""),color="purple"}
  end
  unit="NOTES "..#items.." / "..tostring(chosen and chosen.name or"NO SYNTH TRACK")
 elseif tab=="PERFORM" then
  for i,v in ipairs(p.scenes or{})do items[#items+1]={pos=i-1,len=1,label=tostring(v.name or"SCENE"),color="purple"}end
  unit="SCENES "..#items
 elseif tab=="MASTER"then
  local an=p.masterAnalysis or{}
  unit="LOUD EST "..tostring(an.loudnessEstimateDb and string.format("%.1f dB",an.loudnessEstimateDb)or"--").." / TP EST "..tostring(an.truePeakEstimateDb and string.format("%.1f dB",an.truePeakEstimateDb)or"--").." / "..tostring(an.meterConfidence or"--")
  local compactMaster=phone or(W==LANDSCAPE_W and H==LANDSCAPE_H)
  if sc.masterPlanPreview then emptyMessage=compactMaster and "PLAN READY / REVIEW THEN APPLY" or "PLAN PREVIEW READY / REVIEW THEN APPLY"
  elseif p.masterAnalysis then emptyMessage=compactMaster and "ANALYSIS READY / PREVIEW BEFORE APPLY" or "MASTER ANALYSIS READY / PREVIEW PLAN BEFORE APPLYING"
  else emptyMessage="ANALYZE MASTER TO BUILD A PLAN"end
 elseif tab=="FX" then
  -- A summary of the CURRENT editor target, not unrelated tracks.  The
  -- selected automation parameter controls the displayed point timeline;
  -- all parameters contribute to the target's total automation count.
  local target,label,parameter
  local autoParams={"volume","pan","reverb","delay","filter.cutoff"}
  parameter=autoParams[math.max(1,math.min(#autoParams,tonumber(sc.autoParamIndex) or 1))]
  if sc.fxTargetType=="bus" then
   local names={"MASTER"};for name in pairs(p.buses or{})do if name~="MASTER"then names[#names+1]=name end end
   table.sort(names,function(a,b)if a=="MASTER"then return true elseif b=="MASTER"then return false else return a<b end end)
   local name=names[math.max(1,math.min(#names,tonumber(sc.fxBusIndex) or 1))] or "MASTER"
   target=(p.buses or{})[name] or{};label="BUS "..name
   if parameter=="filter.cutoff"then parameter="volume"end
  else
   target=(p.tracks or{})[math.max(1,math.min(#(p.tracks or{}),tonumber(sc.fxTrackIndex) or 1))] or{}
   label="TRACK "..tostring(target.name or"NONE")
  end
  local count=#(target.effects or{});local total=0
  for _,points in pairs(target.automation or{})do if type(points)=="table"then total=total+#points end end
  unit=label.." / FX "..count.." / AUTO "..total.." / MACROS "..#(p.effectMacros or{})
  for _,v in ipairs((target.automation or{})[parameter] or{})do
   local curve=string.upper(tostring(v.curve or"linear"));local tension=tonumber(v.tension)or 0;local selected=sc.autoPointSelected and v.id and sc.autoPointSelected[v.id];local tag=(selected and"SEL "or"")..curve..(math.abs(tension)>.001 and string.format(" %+.0f%%",tension*100)or"")
   items[#items+1]={pos=math.max(0,tonumber(v.time)or 0),len=.06,label=tag,color=selected and"orange"or"cyan"}
  end
  if #items==0 then
   if total>0 then emptyMessage="NO "..string.upper(parameter).." POINTS / OTHER PARAMS ACTIVE"
   elseif count>0 then emptyMessage="FX CHAIN ACTIVE / NO AUTOMATION POINTS"
   else emptyMessage="NO FX OR AUTOMATION ON THIS TARGET"end
  end
 else
  unit="WORKSPACE READY"
 end
 text(unit,x+15,y+81,phone and 12 or 15,"cyan",w-28)
 if tab=="ARRANGE"then
  button("audiocliptools",phone and"AUDIO"or"AUDIO CLIPS",x+w-(phone and 88 or 132),y+(phone and 10 or 12),phone and 72 or 116,phone and 36 or 32,"panel2")
  local ps=p.projectSettings or{};local aset={arrangeRipple=ps.arrangeRipple==true,arrangeNudge=tonumber(ps.arrangeNudge)or 1}
  button("arrangeripple",phone and("RIP "..(aset.arrangeRipple and"ON"or"OFF"))or("RIPPLE "..(aset.arrangeRipple and"ON"or"OFF")),x+15,y+(phone and 47 or 51),phone and 72 or 96,phone and 25 or 28,aset.arrangeRipple and"green"or"panel2")
  button("arrangenudge",phone and("STEP "..tostring(aset.arrangeNudge))or("NUDGE "..tostring(aset.arrangeNudge).." BAR"),x+(phone and 92 or 119),y+(phone and 47 or 51),phone and 82 or 118,phone and 25 or 28,"panel2")
  local arrSel=0;for _,v in pairs(sc.arrangeSelected or{})do if v then arrSel=arrSel+1 end end
  button("arrselecttoggle",phone and"SEL +/-"or"TOGGLE SELECT",x+(phone and 180 or 245),y+(phone and 47 or 51),phone and 70 or 106,phone and 25 or 28,arrSel>0 and"orange"or"panel2",#(p.arrangement or{})==0)
  if phone then button("arrregionmode",sc.arrangeRegionMultiSelectMode and"REG ON"or"REG SEL",x+256,y+47,64,25,sc.arrangeRegionMultiSelectMode and"orange"or"panel2",#(p.trackRegions or{})==0)
  else button("arrregionmode",sc.arrangeRegionMultiSelectMode and"REGIONS ON"or"SELECT REGIONS",x+359,y+51,122,28,sc.arrangeRegionMultiSelectMode and"orange"or"panel2",#(p.trackRegions or{})==0)end
  -- Keep the section-to-source round trip visible instead of burying it in a
  -- paged action list. The selected pattern is the SAME object referenced by
  -- the section's Scene, so edits here immediately change every live-linked
  -- occurrence without rendering, importing, or duplicating material.
  local arr=p.arrangement or{};local a=arr[math.max(1,math.min(#arr,tonumber(sc.arrangeIndex)or 1))];local scene=nil
  if a then for _,q in ipairs(p.scenes or{})do if q.id==a.sceneId then scene=q;break end end end
  local sources={};if scene then for _,tr in ipairs(p.tracks or{})do local pid=scene.patterns and scene.patterns[tr.id];if pid then for _,pat in ipairs(tr.patterns or{})do if pat.id==pid then sources[#sources+1]={track=tr,pattern=pat};break end end end end end
  local si=math.max(1,math.min(#sources,tonumber(sc.arrangePartIndex)or 1));local src=sources[si]
  local sy=y+(phone and 78 or 105)
  if arrSel>0 then
   local gap=phone and 4 or 7;local bw=phone and 42 or 68;local xx=x+15
   button("arrbatchmove:-","←",xx,sy,bw,phone and 29 or 31,"panel2");xx=xx+bw+gap
   button("arrbatchmove:+","→",xx,sy,bw,phone and 29 or 31,"panel2");xx=xx+bw+gap
   button("arrbatchmute","MUTE",xx,sy,phone and 52 or 78,phone and 29 or 31,"orange");xx=xx+(phone and 52 or 78)+gap
   button("arrbatchduplicate",phone and"DUP"or"DUPLICATE",xx,sy,phone and 49 or 98,phone and 29 or 31,"purple");xx=xx+(phone and 49 or 98)+gap
   button("arrbatchdelete",phone and"DEL"or"DELETE",xx,sy,phone and 47 or 82,phone and 29 or 31,"red");xx=xx+(phone and 47 or 82)+gap
   button("arrselectclear",phone and"CLR"or("CLEAR "..arrSel),xx,sy,phone and 45 or 92,phone and 29 or 31,"panel2")
  elseif src then
   text("SOURCE",x+15,sy+(phone and 4 or 6),phone and 10 or 12,"muted",phone and 48 or 57)
   button("arrsourceprev","‹",x+(phone and 63 or 72),sy,phone and 30 or 34,phone and 29 or 31,"panel2")
   control(nil,tostring(src.track.name or"TRACK").." / "..tostring(src.pattern.name or"PATTERN"),x+(phone and 98 or 112),sy,phone and 134 or 246,phone and 29 or 31)
   button("arrsourcenext","›",x+(phone and 237 or 364),sy,phone and 30 or 34,phone and 29 or 31,"panel2")
   button("arrsourceedit",phone and"EDIT"or"EDIT SOURCE / LIVE LINK",x+(phone and 272 or 406),sy,phone and 45 or 208,phone and 29 or 31,"green")
  end
 end
 if tab=="PERFORM"then
  button("advaction:1",sc.performRecording and(phone and"STOP + CAPTURE"or"STOP + CAPTURE TO SONG")or(phone and"RECORD TO SONG"or"RECORD PERFORMANCE TO SONG"),x+w-(phone and 162 or 246),y+(phone and 10 or 12),phone and 146 or 230,phone and 36 or 32,sc.performRecording and"red"or"cyan",false,sc.performRecording)
 end
 if #items>0 then
  local maxEnd=1;for _,v in ipairs(items)do maxEnd=math.max(maxEnd,v.pos+v.len)end
  local span=math.max(1,maxEnd);local chartY=y+(phone and 111 or(tab=="ARRANGE"and 153 or 132));local cw=w-32;local hasRegions=tab=="ARRANGE"and#(p.trackRegions or{})>0;local chartH=(tab=="ARRANGE")and(phone and(hasRegions and 42 or 28)or(hasRegions and 70 or 48))or(phone and 18 or 31)
  rect(x+15,chartY,cw,chartH,"shadow",3,"stroke")
  if tab=="ARRANGE" then
   for tick=0,4 do
    local tx=x+18+tick*(cw-8)/4
    rect(tx,chartY-6,1,5,"stroke",0)
    if not phone then text(""..math.floor(span*tick/4+1),tx,chartY-24,12,"muted",38)end
   end
  end
  for i,v in ipairs(items)do
   if i>80 then break end
   local left=x+18+v.pos/span*(cw-8);local width=math.max(3,math.min(cw-(left-x-18),v.len/span*(cw-8)-2));local lane=tab=="ARRANGE"and(tonumber(v.lane)or 1)or 1;local rowH=tab=="ARRANGE"and(phone and 11 or 19)or(phone and 12 or 25);local top=chartY+3+(lane-1)*(rowH+(phone and 1 or 3))
   rect(left,top,width,rowH,v.color,2)
   if tab=="ARRANGE"and v.hitId then hits[#hits+1]={id=v.hitId,x=left,y=top,w=width,h=rowH,strictTouch=true,kind="arrange-clip",clipType=v.clipType,clipId=v.sourceId,sourceRef=v.sourceRef}end
   if tab=="ARRANGE"and width>(phone and 48 or 55)then text(v.label,left+3,top+2,phone and 10 or 11,"text",width-6)end
  end
  if tab=="ARRANGE"and sc.transport and sc.transport.state=="playing"then
   local bar=tonumber(sc.approvedTransportBar)or 0
   local head=x+18+math.min(1,math.max(0,bar/span))*(cw-8)
   rect(head,chartY+1,2,chartH+4,"orange",0)
  end
  -- Populated creative workspaces still need one obvious next action.
  if tab=="LIGHTSHOW"then
   button("lightquickcue","+ ADD CUE AT PLAYHEAD",x+16,y+(phone and 207 or 241),math.min(w-32,phone and 285 or 460),phone and 40 or 44,"pink")
  elseif tab=="PERFORM"then
   button("cliplauncher","OPEN CLIP LAUNCHER",x+16,y+(phone and 204 or 238),math.min(w-32,phone and 285 or 460),phone and 40 or 44,"orange")
  end
 else
  local compactWide=not phone and W==LANDSCAPE_W and H==LANDSCAPE_H
  local top=y+(compactWide and 116 or(phone and 136 or 148))
  local bw=math.min(w-32,phone and 290 or (compactWide and 380 or 480))
  if tab=="FX"then
   local chain,targetName={ },"TRACK"
   if sc.fxTargetType=="bus"then
    local busName=tostring(sc.fxBusName or"MASTER")
    local bus=((p.buses or{})[busName] or (p.buses or{}).MASTER)or{}
    targetName="BUS / "..busName;chain=bus.effects or{}
   else
    local tr=(p.tracks or{})[math.max(1,math.min(#(p.tracks or{}),tonumber(sc.fxTrackIndex)or 1))]or{}
    targetName="TRACK / "..tostring(tr.name or"SELECT TRACK");chain=tr.effects or{}
   end
   text("EFFECT CHAIN / "..targetName,x+16,top,phone and 14 or 19,"text",w-32)
   if #chain>0 then
    for i=1,math.min(2,#chain)do
     local fx=chain[i];local label=string.upper(tostring(fx.type or"EFFECT")):gsub("_"," ")
     text(string.format("%02d  %s  ·  %s",i,label,fx.enabled==false and"BYPASSED"or"ACTIVE"),x+19,top+21+i*(phone and 25 or 27),phone and 12 or 14,fx.enabled==false and"muted"or"cyan",w-35)
    end
    if #chain>2 then text("+ "..(#chain-2).." MORE EFFECTS IN TARGET",x+19,top+(phone and 91 or 100),11,"muted",w-35)end
   elseif compactWide then text("Empty chain · add an effect to get started.",x+16,top+32,12,"muted",w-32)
   else paragraph("Empty chain. Start with EQ or compression; each effect stays editable and automatable.",x+16,top+35,phone and 11 or 14,"muted",w-40,phone and 18 or 22,3)end
   button("fxquick:eq","ADD EQ",x+16,top+(compactWide and 65 or(phone and 110 or 128)),bw*.48,compactWide and 35 or(phone and 41 or 45),"purple")
   button("fxquick:compressor",phone and"ADD COMP"or"ADD COMPRESSOR",x+24+bw*.48,top+(compactWide and 65 or(phone and 110 or 128)),bw*.48,compactWide and 35 or(phone and 41 or 45),"cyan")
   button("fxmacros","OPEN EFFECT MACROS",x+16,top+(compactWide and 107 or(phone and 164 or 185)),bw,compactWide and 34 or(phone and 40 or 44),"panel2")
  elseif tab=="MASTER"then
   local analyzed=p.masterAnalysis
   text(analyzed and"MASTER ANALYSIS"or"PREPARE THE MASTER",x+16,top,phone and 15 or 21,"text",w-32)
   if analyzed then
    local est=tonumber(analyzed.loudnessEstimateDb);local peak=tonumber(analyzed.truePeakEstimateDb)
    text("LOUDNESS ESTIMATE: "..(est and string.format("%.1f dB",est)or"RUN ANALYSIS"),x+16,top+37,phone and 12 or 14,"cyan",w-32)
    text("TRUE PEAK ESTIMATE: "..(peak and string.format("%.1f dB",peak)or"RUN ANALYSIS"),x+16,top+65,phone and 12 or 14,"text",w-32)
   elseif compactWide then text("Measure peaks and dynamics; no changes without approval.",x+16,top+35,12,"muted",w-32)
   else paragraph("Analyze your full mix to reveal measured peaks, dynamics and a reviewable mastering plan. No changes are applied automatically.",x+16,top+37,phone and 11 or 14,"muted",w-40,phone and 18 or 22,4)end
   button("masterquickanalyze",analyzed and"RE-ANALYZE MASTER"or"ANALYZE MASTER",x+16,top+(compactWide and 70 or(phone and 138 or 141)),bw,compactWide and 35 or(phone and 43 or 48),"green",sc.masterJob~=nil)
   button("masterquicksettings","MASTER SETTINGS",x+16,top+(compactWide and 112 or(phone and 192 or 201)),bw,compactWide and 34 or(phone and 39 or 44),"panel2")
  elseif tab=="LIGHTSHOW"then
   text("LIGHTSHOW TIMELINE",x+16,top,phone and 15 or 20,"text",w-32)
   if compactWide then text("Create a cue at the playhead; keep your show editable.",x+16,top+35,12,"muted",w-32)
   else paragraph("Create a world-space cue at the playhead or review your Director choreography. Manual cues remain editable in this project.",x+16,top+36,phone and 11 or 14,"muted",w-40,phone and 18 or 22,4)end
   button("lightquickcue","ADD LASER CUE",x+16,top+(compactWide and 69 or(phone and 137 or 146)),bw,compactWide and 35 or(phone and 44 or 47),"pink")
   text("ADVANCED CUES: USE TOOLS IN THE HEADER",x+16,top+(compactWide and 114 or(phone and 195 or 209)),phone and 11 or 12,"muted",w-32)
  elseif tab=="PERFORM"then
   text("PERFORMANCE SCENES",x+16,top,phone and 15 or 20,"text",w-32)
   if compactWide then text("Launch scenes and capture them back to your song.",x+16,top+33,12,"muted",w-32)
   else paragraph("Launch a scene, record the performance back to your song, or open the clip launcher. Changes stay inside your editable project.",x+16,top+34,phone and 11 or 14,"muted",w-40,phone and 18 or 22,4)end
   button("cliplauncher","OPEN CLIP LAUNCHER",x+16,top+(compactWide and 84 or(phone and 135 or 144)),bw,compactWide and 36 or(phone and 44 or 47),"orange")
  else text(emptyMessage,x+15,top,phone and 12 or 15,"muted",w-28)end
 end
end
-- Pass140: a visible editor action must not pretend to work when its required
-- object has not been created.  Keep creation/navigation commands available;
-- disable only the selection-dependent actions until the object exists.
local function advancedSelectionUnavailable(sc,idx,rows)
 local p=sc.project
 if not p then return false end
 local tab=sc.approvedTab
 if tab=="MASTER" and sc.approvedAdvancedActions and sc.approvedAdvancedActions[idx] then return sc.approvedAdvancedActions[idx].enabled==false end
 if tab=="LIGHTSHOW" then
  local count=#(p.lightshow and p.lightshow.cues or{})
  return count==0 and (idx==7 or (idx>=14 and idx<=33))
 elseif tab=="ARRANGE" then
  local count=#(p.arrangement or{})
  return count==0 and idx>=1 and idx<=12 and idx~=11
 elseif tab=="FX" then
  local effects={}
  if (sc.fxTargetType or "track")=="bus" then
   local names={"MASTER"};for name in pairs(p.buses or{})do if name~="MASTER"then names[#names+1]=name end end
   table.sort(names,function(a,b)if a=="MASTER"then return true elseif b=="MASTER"then return false else return a<b end end)
   local name=names[math.max(1,math.min(#names,tonumber(sc.fxBusIndex)or 1))]or"MASTER"
   effects=((p.buses or{})[name]or{}).effects or{}
  else local tr=(p.tracks or{})[sc.fxTrackIndex or 1];effects=tr and tr.effects or{} end
  if p.mode~="advanced" then return idx==6 and #effects==0 end
  -- Rows 14-18 and 28-31 operate on the current effect. Row 32 opens
  -- FX Macros and intentionally remains available on an empty chain because
  -- the smart templates can create their own effect targets.
  if #effects==0 and ((idx>=14 and idx<=18)or(idx>=28 and idx<=31))then return true end
  local pointLabel=rows[21]
  if type(pointLabel)=="string" and (pointLabel=="NO POINTS / ADD AUTO" or pointLabel:match("^POINT %d+/0$")) then if idx>=21 and idx<=27 then return true end;local name=tostring(rows[idx]or"");if name:match("^TENSION ")or name:match("^AUTO SELECT")then return true end end
  local name=tostring(rows[idx]or"");local selected=0;for _,v in pairs(sc.autoPointSelected or{})do if v then selected=selected+1 end end;if selected==0 and(name:match("^BATCH ")or name=="DELETE SELECTED AUTO"or name=="AUTO SELECT CLEAR")then return true end
 end
 return false
end
local function advancedActionList(sc,x,y,w,pageSize,rowHeight,phone,compactFooter)
 local rows=sc.approvedAdvancedRows or{};local maxFirst=math.max(1,#rows-pageSize+1)
 local first=math.max(1,math.min(tonumber(sc.approvedAdvancedFirst)or 1,maxFirst))
 for slot=1,pageSize do
  local idx=first+slot-1;local name=rows[idx]
  if name then button("advaction:"..idx,name,x,y+(slot-1)*rowHeight,w,rowHeight-7,idx==sc.row and"purple"or"panel2",advancedSelectionUnavailable(sc,idx,rows))end
 end
 if #rows==0 then text("NO ACTIONS IN THIS VIEW",x+9,y+17,phone and 12 or 15,"muted",w-18)end
 local footerY=y+pageSize*rowHeight+(compactFooter and -5 or 2);local footerH=compactFooter and 30 or(phone and 36 or 34)
 button("advprev","‹ Previous",x,footerY,(w-12)/2,footerH,nil,first<=1)
 button("advnext","Next ›",x+(w+12)/2,footerY,(w-12)/2,footerH,nil,first+pageSize-1>=#rows)
end
-- Pass881: focused DAW view controls, inspired by Ableton/Logic/Bitwig inspector
-- toggles and REAPER toolbar docking. This is transient VIEW state, never project
-- data: closing the drawer cannot write, undo, quantize or change the soundtrack.
local WORKSPACE_TOOL_SHORTCUTS={
 BEAT={{"patterns","PATTERN LIBRARY","CREATE"},{"sampler","ADD / REPLACE SOUND","CREATE"},{"patterntools","PATTERN & GROOVE","EDIT"},{"velocity","VELOCITY","EDIT"},{"chance","PROBABILITY","EDIT"},{"generator","DRUM GENERATOR","CREATE"},{"gridundo","UNDO","EDIT"},{"gridredo","REDO","EDIT"},{"export","EXPORT BEAT","PROJECT"}},
 PADS={{"padtools","EDIT SELECTED PAD","EDIT"},{"takemanager","TAKES / OVERDUB","RECORD"},{"padloop","LOOP MODE","EDIT"},{"padquantize","QUANTIZE PADS","EDIT"},{"padoneshot","ONE SHOT / GATE","EDIT"},{"padclear","CLEAR SELECTED PAD","EDIT"},{"recordclick","METRONOME / CLICK","RECORD"},{"sampler","SOUND BROWSER","CREATE"}},
 SYNTH={{"proworkfocus","LARGE PERFORMANCE KEYS","VIEW"},{"synthdesign","SOUND DESIGN","INSTRUMENT"},{"synthpatchlibrary","SOUND PRESETS","INSTRUMENT"},{"synthpatchsave","SAVE SOUND PATCH","INSTRUMENT"},{"takemanager","TAKES / ALTERNATIVES","RECORD"},{"advnav:5","PIANO ROLL","EDIT"},{"recordsetup","RECORD SETUP","RECORD"}},
 SAMPLER={{"sample_search","SEARCH SAMPLES","BROWSE"},{"sample_filters","SOUND FILTERS","BROWSE"},{"sample_import","IMPORT WAVS","BROWSE"},{"sample_sync_preview","SYNC PREVIEW","BROWSE"},{"multisampler","MULTISAMPLER","INSTRUMENT"},{"masterreference","MASTER REFERENCE","ANALYZE"},{"audiointel","ANALYZE AUDIO","ANALYZE"},{"sample_preview","AUDITION SELECTED","BROWSE"},{"sample_assign","ASSIGN SELECTED SOUND","BROWSE"}},
 MIXER={{"mixgotoeq431","EDIT SELECTED CHANNEL EQ","PROCESS"},{"proworkfocus","FADER FOCUS / CHANNEL VIEW","VIEW"},{"mixsnapshots","MIX SNAPSHOTS / A-B","MIX"},{"mixquick","QUICK MIX START","MIX"},{"mixmasterfx","MASTER EFFECTS","PROCESS"},{"mixfx:compressor","MASTER COMPRESSOR","PROCESS"},{"mixfx:eq","MASTER EQ","PROCESS"},{"mixfx:reverb","MASTER REVERB","PROCESS"},{"mixfx:delay","MASTER DELAY","PROCESS"},{"mixfx:limiter","MASTER LIMITER","PROCESS"},{"advnav:9","FX / AUTOMATION","PROCESS"},{"advnav:10","MASTERING","PROCESS"},
  {"mixrouteopen","CHANNEL ROUTING / MASTER FX","MIX"}},
 ARRANGE={{"procanvasfocus","FOCUS / EXPAND TIMELINE","VIEW"},{"arrzoomfit","FIT ENTIRE SONG","VIEW"},{"arrangeripple","RIPPLE EDIT","EDIT"},{"arrangesongtime","SONG TIME / SECTIONS ONLY","EDIT"},{"arrangeimpact","PREVIEW AFFECTED LANES","EDIT"},{"arrangenudge","NUDGE SIZE","EDIT"},{"arrpaneltoggle","SHOW / HIDE SIDE PANELS","VIEW"},{"arrstudiosounds","SOUND BROWSER PANEL","VIEW"},{"arrstudiotools","SECTION TOOLS PANEL","VIEW"},{"arrstudioedit","SECTION / LOCATOR EDIT","VIEW"},{"ideas","IDEAS / SCENES","CREATE"},{"audiocliptools","AUDIO CLIP EDITOR","EDIT"},{"timingtools","TEMPO / METER LANE","EDIT"},{"cliplauncher","CLIP LAUNCHER","PERFORM"},{"addtrack","ADD TRACK","CREATE"},{"arrselectall","SELECT ALL SECTIONS","EDIT"},{"arrselectclear","CLEAR SELECTION","EDIT"},{"arrchords","CHORD GUIDE","CREATE"},
  {"recordsetup","RECORD SETUP","RECORD"}},
 MELODY={{"pianoframe","FRAME NOTES","VIEW"},{"procanvasfocus","FOCUS / EXPAND EDITOR","VIEW"},{"pianotrackprev","PREVIOUS MELODY TRACK","VIEW"},{"pianotracknext","NEXT MELODY TRACK","VIEW"},{"pianoghost","GHOST NOTES ON / OFF","VIEW"},{"pianotools","PIANO TOOLS","EDIT"},{"musicaltools","MUSICAL PROCESSORS","EDIT"}},
 MASTER={{"proworkfocus","LARGE MASTER METERS","ANALYZE"},{"masteraction:analyze","ANALYZE MASTER","ANALYZE"},{"masteraction:preview","PREVIEW MASTER PLAN","PROCESS"}},
 FX={{"fxmacros","FX MACROS","PROCESS"},{"modulation","MODULATION","PROCESS"}},
 PERFORM={{"cliplauncher","CLIP LAUNCHER","PERFORM"},{"recordsetup","RECORD SETUP","RECORD"}},
 PROJECT={{"project_save","SAVE PROJECT","PROJECT"},{"project_export","EXPORT AUDIO / MIDI","PROJECT"},{"exportreceipt","LAST EXPORT DETAILS","PROJECT"},{"looplibrary","REUSABLE LOOPS","PROJECT"},{"project_import","IMPORT PROJECT","PROJECT"},{"project_recent","OPEN RECENT","PROJECT"},{"project_new","NEW BEAT","PROJECT"}},
 ["MY BEATS"]={{"projectnav","SAVE / EXPORT","PROJECT"},{"mode","INSTRUMENTS","CREATE"},{"advnav:7","ARRANGE SONG","EDIT"}},
 SETTINGS={{"settingstab:1","AUDIO SETTINGS","SETTINGS"},{"settingstab:2","MIDI SETTINGS","SETTINGS"},{"settingstab:3","APPEARANCE","SETTINGS"},{"settingstab:4","LOCAL DATA","SETTINGS"}},
 AI={{"assist_generate","CREATE EDITABLE STARTER","CREATE"},{"mode","INSTRUMENTS","CREATE"}}
}
-- Pass922: ranked, order-independent, all-word command search. No edit command
-- ever runs from these results: global entries navigate to the owning studio,
-- where the original command and its selection/disabled guards remain intact.
-- Bounded, deterministic ASCII keyword index; no Lua-pattern interpretation.
U._globalWorkspaces={"HOME","BEAT","PADS","SAMPLER","MELODY","SYNTH","ARRANGE","MIXER","FX","MASTER","LIGHTSHOW","PERFORM","PROJECT","MY BEATS","SETTINGS"}
U._globalLabels={HOME="PROJECT HOME",BEAT="DRUM GRID",PADS="LIVE PADS",SAMPLER="SOUND BROWSER",MELODY="PIANO ROLL",SYNTH="SYNTH / KEYS",ARRANGE="ARRANGEMENT",MIXER="MIXER",FX="FX / AUTOMATION",MASTER="MASTERING",LIGHTSHOW="LIGHTSHOW",PERFORM="CLIP LAUNCHER",PROJECT="PROJECT / EXPORT",["MY BEATS"]="BEAT LIBRARY",SETTINGS="SETTINGS"}
U._globalResultPrefix={HOME="HOME",BEAT="DRUMS",PADS="PADS",SAMPLER="SAMPLER",MELODY="PIANO",SYNTH="SYNTH",ARRANGE="ARRANGE",MIXER="MIXER",FX="FX",MASTER="MASTER",LIGHTSHOW="LIGHTSHOW",PERFORM="PERFORM",PROJECT="PROJECT",["MY BEATS"]="MY BEATS",SETTINGS="SETTINGS"}
-- Real host supplies V.require; direct-source QA loads this module through
-- the supplied source root, with no dependency on a host-side require shim.
U._search=(V and type(V.require)=="function" and V.require("BeatMakerCommandSearch922"))
 or dofile(assert(arg and arg[1],"source root required for direct UI QA").."/lib/BeatMakerCommandSearch922.lua")
U.commandSearchScore=U._search.score
function U.globalWorkspaceItems(sc)
 local query=tostring(sc.approvedWorkspaceSearch or ""):sub(1,48)
 local result={}
 for idx,tab in ipairs(U._globalWorkspaces)do
  local label="OPEN "..(U._globalLabels[tab] or tab)
  if query=="" then
   result[#result+1]={id="wtoolsgoto:"..idx,label=label,group="NAVIGATE",destination=tab}
  else
   local context=(U._globalLabels[tab] or tab).." "..tab
   local navRank=U._search.score(query,label,context,U._search.workspaceAliases[tab])
   if navRank then
    if query:upper()==tab or query:upper()==(U._globalLabels[tab] or tab)then navRank=navRank+100 end
    result[#result+1]={id="wtoolsgoto:"..idx,label=label,group="NAVIGATE",destination=tab,searchScore=navRank,searchOrder=#result+1}
   end
   for actionIndex,it in ipairs(WORKSPACE_TOOL_SHORTCUTS[tab]or{})do
    local combined=(U._globalResultPrefix[tab] or tab).." / "..it[2]
    local aliases=(U._search.toolAliases[tab]or{})[it[1]]
    local score=U._search.score(query,it[2],context.." "..it[3],aliases)
    if score then
     -- Prefer the precise tool over its parent workspace for action-like
     -- queries, while exact workspace-name searches still lead with navigation.
     score=score+16
     result[#result+1]={id="wtoolsfind:"..idx..":"..actionIndex,label=combined,group="FIND",destination=tab,
     targetLabel=it[2],targetGroup=it[3],searchScore=score,searchOrder=#result+1}
    end
   end
  end
 end
 if query~=""then table.sort(result,U._search.sort)end
 return result
end
-- The candidate ID is not enough: each target must still be present in the
-- current, freshly-painted allowlist and match this exact query and page.
function U.workspaceGlobalTarget(sc,id)
 if sc.approvedWorkspaceScope~="ALL"then return nil end
 for _,it in ipairs(U.globalWorkspaceItems(sc))do if it.id==id then
  for i,tab in ipairs(U._globalWorkspaces)do if tab==it.destination then
   return i,tab,it.targetLabel,it.targetGroup
  end end
 end end
end
-- Pass883: action groups replace the 9/18-page flattened advanced menu.
-- These are only VIEW filters. The original advaction indices, backend actions,
-- selection guards and undo semantics remain identical to Pass882.
local TOOL_GROUP_ORDER={"CREATE","EDIT","VIEW","BROWSE","INSTRUMENT","RECORD","MIX","PROCESS","AUTOMATION","CUES","PERFORM","ANALYZE","PROJECT","SETTINGS","ADVANCED"}
local TOOL_DEFAULT={BEAT="CREATE",PADS="EDIT",SYNTH="INSTRUMENT",SAMPLER="BROWSE",MIXER="MIX",ARRANGE="EDIT",MELODY="EDIT",FX="PROCESS",MASTER="ANALYZE",LIGHTSHOW="CUES",PERFORM="PERFORM",PROJECT="PROJECT",SETTINGS="SETTINGS",AI="CREATE"}
-- Pass943: actionRows IDs are stable even when captions contain track names,
-- tempo values or selection counts. Unknown actions stay in ADVANCED; they
-- never move groups because a user renamed a track "AUDIO" or "VIEW".
U._commandCatalog=(V and type(V.require)=='function'and V.require('BeatMakerCommandCatalog943'))
 or dofile(assert(arg and arg[1],'source root required for direct QA')..'/lib/BeatMakerCommandCatalog943.lua')
local function advancedToolMeta(tab,index,sc)
 local n=#(sc.project and sc.project.scenes or{})
 return U._commandCatalog.advanced(tab,index,n)
end
local function workspaceAllToolItems(sc)
 local tab=tostring(sc.approvedTab or "")
 local items={}
 for _,it in ipairs(WORKSPACE_TOOL_SHORTCUTS[tab]or{})do
  items[#items+1]={id=it[1],label=it[2],group=it[3],disabled=not sc.project and it[1]~="project_new" and it[1]~="project_import" and it[1]~="project_recent" and it[1]~="settingstab:3" and it[1]~="settingstab:4" and it[1]~="mode"}
 end
 if tab=="MELODY"or tab=="ARRANGE"or tab=="FX"or tab=="MASTER"or tab=="LIGHTSHOW"or tab=="PERFORM" then
  for i,name in ipairs(sc.approvedAdvancedRows or{})do
   local meta=advancedToolMeta(tab,i,sc)
   local disabled=advancedSelectionUnavailable(sc,i,sc.approvedAdvancedRows)
   items[#items+1]={id="advaction:"..i,label=tostring(name),group=meta and meta.group or"ADVANCED",
    impact=meta and meta.impact or"EDIT",help=meta and meta.help or"INSPECT SELECTED OBJECT BEFORE APPLYING",
    stableId=meta and meta.stableId or(tab..":"..i),
    disabled=disabled,disabledReason=disabled and"REQUIRED SONG OBJECT OR AUTOMATION POINT IS NOT SELECTED"or nil}
  end
 end
 if tab~="PROJECT"and tab~="MY BEATS"and tab~="SETTINGS"and tab~="AI"then
  items[#items+1]={id="projectnav",label="SAVE / EXPORT PROJECT",group="PROJECT",disabled=not sc.project}
 end
 return items
end
local function toolGroupNames(sc)
 local present={};for _,it in ipairs(workspaceAllToolItems(sc))do present[it.group]=true end
 local names={};for _,name in ipairs(TOOL_GROUP_ORDER)do if present[name]then names[#names+1]=name end end
 return names
end
function U.workspaceToolGroupNames(sc)return toolGroupNames(sc)end
local function selectedToolGroup(sc)
 local groups=toolGroupNames(sc)
 local requested=tostring(sc.approvedWorkspaceToolsGroup or TOOL_DEFAULT[sc.approvedTab]or(groups[1]or"EDIT"))
 for _,name in ipairs(groups)do if name==requested then return name,groups end end
 return groups[1]or"EDIT",groups
end
function U.workspaceToolCycleGroup(sc,direction)
 local group,groups=selectedToolGroup(sc)
 if #groups==0 then return ""end
 local idx=1;for i,name in ipairs(groups)do if name==group then idx=i;break end end
 idx=((idx-1+(tonumber(direction)or 1))%#groups)+1
 sc.approvedWorkspaceToolsGroup=groups[idx];sc.approvedWorkspaceToolsPage=1;sc.approvedWorkspaceKeyboardSelection=1;sc.approvedWorkspaceSearch="";sc.approvedWorkspaceCategoryChooser=false
 return groups[idx]
end
function U.workspaceToolReset(sc)
 sc.approvedWorkspaceToolsGroup=TOOL_DEFAULT[sc.approvedTab]
 sc.approvedWorkspaceToolsPage=1;sc.approvedWorkspaceSearch="";sc.approvedWorkspaceCategoryChooser=false
 sc.approvedWorkspaceScope="THIS";sc.approvedWorkspaceKeyboardSelection=1
end
function U.workspaceToolToggleScope(sc)
 sc.approvedWorkspaceScope=sc.approvedWorkspaceScope=="ALL"and"THIS"or"ALL"
 sc.approvedWorkspaceToolsPage=1;sc.approvedWorkspaceKeyboardSelection=1
 sc.approvedWorkspaceCategoryChooser=false
 return sc.approvedWorkspaceScope
end
local function workspaceToolItems(sc)
 if sc.approvedWorkspaceScope=="ALL" then return U.globalWorkspaceItems(sc) end
 local search=tostring(sc.approvedWorkspaceSearch or ""):sub(1,48)
 local group=selectedToolGroup(sc)
 local items={}
 local tab=tostring(sc.approvedTab or "")
 for _,it in ipairs(workspaceAllToolItems(sc))do
  if search=="" then
   if it.group==group then items[#items+1]=it end
  else
   local aliases=(U._search.toolAliases[tab]or{})[it.id]
   local score=U._search.score(search,it.label,it.group,aliases)
   if score then
    local ranked={};for k,v in pairs(it)do ranked[k]=v end
    ranked.searchScore=score;ranked.searchOrder=#items+1
    items[#items+1]=ranked
   end
  end
 end
 if search~=""then table.sort(items,U._search.sort)end
 return items
end
function U.workspaceToolPageSize(sc)
 local ov=sc._approvedOverlay or{}
 return ov.landscape and 8 or(ov.phone and 7 or 8)
end
-- Pass926: a listed command is not necessarily a *painted* command. A
-- category chooser, a newly-entered filter, a different page or a covered
-- dialog can hide a row while leaving it in the underlying workspace list.
-- Authorize only a current, non-disabled hit in this modal's actual pointer
-- table. The same gate applies to mouse, touch and keyboard dispatch.
function U.workspaceToolIds(sc,id)
 if not(sc and sc.approvedWorkspaceTools and type(id)=="string")then return false end
 local ov=sc._approvedOverlay or{}
 if sc.approvedWorkspaceCategoryChooser
   or ov.inputOwner~="modal:approvedWorkspaceTools"
   or ov.modalSignature~=U.modalSignature(sc) then return false end
 local painted=false
 for _,hit in ipairs(ov.hits or{})do
  if hit.id==id then
   painted=not hit.disabled
   break
  end
 end
 if not painted then return false end
 local rows=U.workspaceToolPageSize(sc)
 local page=math.max(1,math.min(U.workspaceToolPageCount(sc,rows),tonumber(sc.approvedWorkspaceToolsPage)or 1))
 local first=(page-1)*rows+1
 local items=workspaceToolItems(sc)
 for i=first,math.min(#items,first+rows-1)do
  local it=items[i]
  if it.id==id then return not it.disabled end
 end
 return false
end
function U.workspaceToolPageCount(sc,pageSize)
 pageSize=math.max(1,math.floor(tonumber(pageSize)or 7))
 return math.max(1,math.ceil(#workspaceToolItems(sc)/pageSize))
end
function U.workspaceToolKeyboardSelectedId(sc)
 local items=workspaceToolItems(sc)
 if #items==0 then return nil end
 local per=U.workspaceToolPageSize(sc)
 local page=math.max(1,math.min(U.workspaceToolPageCount(sc,per),tonumber(sc.approvedWorkspaceToolsPage)or 1))
 local first=(page-1)*per+1;local last=math.min(#items,first+per-1)
 local idx=math.max(first,math.min(last,tonumber(sc.approvedWorkspaceKeyboardSelection)or first))
 -- A disabled first row must not trap keyboard users if another visible row
 -- can be selected.  Never activate off-page or disabled actions.
 for i=idx,last do if not items[i].disabled then return items[i].id end end
 for i=first,idx-1 do if not items[i].disabled then return items[i].id end end
 return nil
end
function U.workspaceToolMoveSelection(sc,step)
 local items=workspaceToolItems(sc)
 if #items==0 then return nil end
 local idx=math.max(1,math.min(#items,tonumber(sc.approvedWorkspaceKeyboardSelection)or 1))
 local dir=(tonumber(step)or 1)<0 and -1 or 1
 for _=1,#items do
  idx=((idx-1+dir)%#items)+1
  if not items[idx].disabled then break end
 end
 sc.approvedWorkspaceKeyboardSelection=idx
 local ov=sc._approvedOverlay or{}
 local rows=U.workspaceToolPageSize(sc)
 sc.approvedWorkspaceToolsPage=math.floor((idx-1)/rows)+1
 return items[idx].id
end
function U.workspaceToolAllCount(sc)return #workspaceAllToolItems(sc)end
-- Pass923: context in otherwise empty filtered-command space. Global
-- results only NAVIGATE; local commands run only after direct selection.
-- Read-only labels, never a second hidden action or a replacement hit.
function U.workspaceToolContextPanel(sc,items,first,x,y,w,h,phone)
 local visible=math.max(0,math.min(#items-first+1,U.workspaceToolPageSize(sc)))
 if visible<1 or visible>4 or h<70 then return false end
 local chosen=nil
 local currentId=U.workspaceToolKeyboardSelectedId(sc)
 for i=first,math.min(#items,first+visible-1)do
  if items[i].id==currentId then chosen=items[i];break end
 end
 chosen=chosen or items[first]
 if not chosen then return false end
 rect(x,y,w,h,"panel2",7,"stroke")
 local mode=sc.approvedWorkspaceScope=="ALL"and"NAVIGATION ONLY"or"CURRENT VIEW"
 local hint=sc.approvedWorkspaceScope=="ALL"
  and"NO EDIT IS APPLIED. OPEN THE DESTINATION TO USE THIS TOOL."
  or"RUNS IN THIS EDITOR. CHECK YOUR SELECTION BEFORE APPLYING."
 local dest=tostring(chosen.destination or sc.approvedTab or "STUDIO")
 local category=tostring(chosen.targetGroup or chosen.group or "COMMAND")
 local chosenLabel=tostring(chosen.targetLabel or chosen.label or "COMMAND")
 text("COMMAND DETAILS  /  "..mode,x+13,y+10,phone and 11 or 12,"cyan",w-26)
 text(chosenLabel,x+13,y+36,phone and 11 or 13,"text",w-26)
 if h>=100 then text("DESTINATION  /  "..dest.."  -  "..category,x+13,y+61,phone and 10 or 11,"muted",w-26)end
 if h>=132 then
  local explanation=chosen.disabled and (chosen.disabledReason or 'UNAVAILABLE IN CURRENT SONG CONTEXT')
   or (chosen.help or hint)
  text(explanation,x+13,y+87,phone and 9 or 11,chosen.disabled and'orange'or'muted',w-26)
 end
 if h>=162 then text(chosen.impact and('IMPACT / '..chosen.impact..'  •  '..tostring(chosen.stableId or chosen.id))or hint,x+13,y+114,phone and 9 or 10,'muted',w-26)end
 return true
end
local function workspaceToolsDialog(sc,phone,landscape)
 hits={}
 local tab=tostring(sc.approvedTab or"HOME")
 local x,y,w,h,maxRows,rowY,rowH
 if landscape then x,y,w,h,maxRows=383,55,451,323,3
 elseif phone then x,y,w,h,maxRows=9,86,342,568,7
 else x,y,w,h,maxRows=582,109,586,535,8 end
 -- Make small result sets a concise, centered command palette rather than
 -- a full-height empty phone sheet. Keep full-size panels for long lists.
 local query=tostring(sc.approvedWorkspaceSearch or "")
 if query~="" then
  local results=#workspaceToolItems(sc)
  if phone and results<=4 then
   h=results==0 and 322 or (370+math.max(0,results-1)*43)
   y=math.floor((740-h)/2)
  elseif not phone and not landscape and results<=4 then
   h=results<=2 and 400 or 457
   y=math.floor((675-h)/2)
  end
 end
 rowY=y+(landscape and 138 or(phone and 168 or 162))
 rowH=landscape and 44 or(phone and 43 or 48)
 rect(x,y,w,h,"panel",11,"stroke");rect(x+1,y+1,w-2,5,"purple",4)
 text("COMMANDS / "..tab,x+15,y+12,landscape and 16 or(phone and 18 or 21),"text",w-74)
 button("wtoolsclose","×",x+w-49,y+8,34,34,"panel2")
 local all=sc.approvedWorkspaceScope=="ALL"
 local group,groups=selectedToolGroup(sc)
 text(all and(phone and"ALL 15 WORKSPACES"or"ALL PRODUCTION WORKSPACES")or("CATEGORY  "..#groups.." AVAILABLE"),x+16,y+49,landscape and 10 or 11,"muted",w-178)
 button("wtoolsscope",all and"THIS VIEW"or"ALL WORKSPACES",x+w-151,y+42,136,23,"purple")
 button("wtoolsgroupprev","‹",x+15,y+69,40,32,"panel2",all or #groups<=1)
 button("wtoolschoose",all and"GLOBAL / NAVIGATE + FIND"or(group.."  ▾"),x+61,y+69,w-121,32,"cyan",all or #groups<=1)
 button("wtoolsgroupnext","›",x+w-54,y+69,40,32,"panel2",all or #groups<=1)
 if sc.approvedWorkspaceCategoryChooser and not all then
  local cols=phone and 2 or 4
  local gap=phone and 9 or 6
  local ww=(w-30-gap*(cols-1))/cols
  local rowHeight=phone and 43 or(landscape and 37 or 45)
  text("CHOOSE A TASK GROUP",x+16,y+115,phone and 12 or 13,"muted",w-32)
  for i,name in ipairs(groups)do
   local col=(i-1)%cols;local rr=math.floor((i-1)/cols)
   local bx=x+15+col*(ww+gap);local by=y+139+rr*rowHeight
   button("wtoolsgroup:"..name,name,bx,by,ww,rowHeight-5,name==group and"purple"or"panel2")
  end
  return
 end
 local query=tostring(sc.approvedWorkspaceSearch or"")
 button("wtoolssearch",query~=""and("FIND: "..query)or(all and"SEARCH EVERY WORKSPACE"or"SEARCH THIS WORKSPACE"),x+15,y+108,w-105,28,"panel2")
 button("wtoolsclear","CLEAR",x+w-83,y+108,68,28,"panel2",query=="")
 local items=workspaceToolItems(sc);local pages=U.workspaceToolPageCount(sc,maxRows)
 local page=math.max(1,math.min(pages,tonumber(sc.approvedWorkspaceToolsPage)or 1));local first=(page-1)*maxRows+1
 if #items==0 then text("NO MATCHES • TRY VOLUME, EXPORT, OR TIMELINE",x+17,rowY+13,12,"muted",w-32)end
 for slot=1,maxRows do local it=items[first+slot-1];if it then
  local yy,xx,ww,hh
  if not phone and not landscape then
   local col=(slot-1)%2;local rr=math.floor((slot-1)/2)
   xx=x+15+col*((w-38)/2+8);ww=(w-38)/2
   yy=y+161+rr*69;hh=62
  else xx=x+15;ww=w-30;yy=rowY+(slot-1)*rowH;hh=rowH-6 end
  local display=it.label:gsub("^TARGET: ","TARGET  "):gsub("^REFERENCE: ","REFERENCE  "):gsub("^LANE PAGE ","LANE  ")
  button(it.id,display,xx,yy,ww,hh,it.id==U.workspaceToolKeyboardSelectedId(sc)and"panel3"or"panel2",it.disabled)
 end end
 -- A short filtered list must not leave an unexplained blank workbench.
 -- Keep the action grid and its hit rectangles unchanged.
 local visible=math.max(0,math.min(#items-first+1,maxRows))
 if visible>0 and visible<=4 then
  local start=not phone and (y+161+math.ceil(visible/2)*69+6) or (rowY+visible*rowH+7)
  U.workspaceToolContextPanel(sc,items,first,x+15,start,w-30,(y+h-49)-start,phone)
 end
 local by=y+h-41
 button("wtoolsprev","‹",x+14,by,43,32,"panel2",page<=1)
 text(string.format("%s  •  %d/%d  •  %d RESULTS",all and"ALL"or(query~=""and"SEARCH"or group),page,pages,#items),x+68,by+8,10,"muted",w-134)
 button("wtoolsnext","›",x+w-57,by,43,32,"panel2",page>=pages)
end
-- Pass921 original-host review: landscape desktop-sheet reuse at 844x390
-- shrank the 1440x675 modal to ~256px, rendering labels too tiny to read.
-- This uses the actual 844x390 hit and text coordinates, never a miniature
-- rescaled desktop sheet. It is a deliberate full-height landscape workbench.
function U.landscapeWorkspaceToolsDialog(sc)
 hits={}
 local x,y,w,h=137,8,697,374
 local tab=tostring(sc.approvedTab or "HOME")
 local all=sc.approvedWorkspaceScope=="ALL"
 local group,groups=selectedToolGroup(sc)
 rect(x,y,w,h,"panel",10,"stroke");rect(x+1,y+1,w-2,4,"purple",3)
 text("COMMANDS / "..tab,x+15,y+10,18,"text",w-85)
 button("wtoolsclose","×",x+w-47,y+8,32,31,"panel2")
 text(all and "ALL WORKSPACES  •  TYPE TO SEARCH" or ("CATEGORY  "..#groups.." AVAILABLE"),x+16,y+48,11,"muted",w-205)
 button("wtoolsscope",all and "THIS VIEW" or "ALL WORKSPACES",x+w-164,y+42,149,27,"purple")
 button("wtoolsgroupprev","‹",x+15,y+76,38,30,"panel2",all or #groups<=1)
 button("wtoolschoose",all and "GLOBAL / NAVIGATE + FIND" or (group.."  ▾"),x+59,y+76,w-116,30,"cyan",all or #groups<=1)
 button("wtoolsgroupnext","›",x+w-52,y+76,37,30,"panel2",all or #groups<=1)
 if sc.approvedWorkspaceCategoryChooser and not all then
  local cols=3;local gap=8;local bw=(w-30-gap*(cols-1))/cols
  text("CHOOSE A TASK GROUP",x+16,y+114,12,"muted",w-32)
  for i,name in ipairs(groups)do
   local col=(i-1)%cols;local rr=math.floor((i-1)/cols)
   button("wtoolsgroup:"..name,name,x+15+col*(bw+gap),y+142+rr*44,bw,39,name==group and "purple" or "panel2")
  end
  return
 end
 local query=tostring(sc.approvedWorkspaceSearch or "")
 button("wtoolssearch",query~="" and ("FIND: "..query) or (all and "SEARCH EVERY WORKSPACE" or "SEARCH THIS WORKSPACE"),x+15,y+113,w-105,28,"panel2")
 button("wtoolsclear","CLEAR",x+w-84,y+113,68,28,"panel2",query=="")
 local items=workspaceToolItems(sc);local per=8
 local pages=U.workspaceToolPageCount(sc,per)
 local page=math.max(1,math.min(pages,tonumber(sc.approvedWorkspaceToolsPage)or 1));local first=(page-1)*per+1
 if #items==0 then text("NO MATCHES • TRY VOLUME, EXPORT, OR TIMELINE",x+18,y+174,13,"muted",w-36)end
 local gap=8;local bw=(w-30-gap)/2;local bh=40;local rowH=45
 for slot=1,per do
  local it=items[first+slot-1]
  if it then
   local col=(slot-1)%2;local rr=math.floor((slot-1)/2)
   local label=it.label:gsub("^TARGET: ","TARGET  "):gsub("^REFERENCE: ","REFERENCE  "):gsub("^LANE PAGE ","LANE  ")
   button(it.id,label,x+15+col*(bw+gap),y+150+rr*rowH,bw,bh,it.id==U.workspaceToolKeyboardSelectedId(sc) and "panel3" or "panel2",it.disabled)
  end
 end
 local visible=math.max(0,math.min(#items-first+1,per))
 if visible>0 and visible<=4 then
  local start=y+150+math.ceil(visible/2)*rowH+7
  U.workspaceToolContextPanel(sc,items,first,x+15,start,w-30,(y+h-48)-start,false)
 end
 local fy=y+h-40
 button("wtoolsprev","‹",x+15,fy,40,31,"panel2",page<=1)
 text(string.format("%s  •  %d/%d  •  %d RESULTS",all and "ALL" or(query~="" and "SEARCH" or group),page,pages,#items),x+66,fy+8,12,"muted",w-155)
 button("wtoolsnext","›",x+w-55,fy,40,31,"panel2",page>=pages)
end
-- Pass217 persistent song-canvas UI.  Arrange owns the studio shell; the
-- surrounding panels follow selection rather than replacing the song.
local function arrangeSceneStrip(sc,x,y,w,phone)
 local p=sc.project or{};local rows=p.scenes or{};local st=sc.approvedArrangeStudio or{};local slots=phone and 3 or 5;local selected=math.max(1,math.min(#rows,tonumber(st.sceneIndex)or 1));local first=math.floor((selected-1)/slots)*slots+1
 local compactPhone=phone and w<390 and not sc.arrangePhonePanel
 local hh=compactPhone and 47 or(phone and 64 or 72)
 rect(x,y,w,hh,"panel",7,"stroke");text(s<.64 and W==1200 and "IDEA" or "SCENES",x+8,y+(phone and 5 or 7),phone and 9 or 11,"muted",phone and 54 or 54)
 -- Pass884: reserve actual raster-glyph width for the category name instead
 -- of asking a minimum 12px font to fit in a 42px box ("SCEN...").
 local left=x+(phone and 60 or 62);local gap=phone and 3 or 5;local opW=phone and 34 or 48;local opsW=compactPhone and 40 or(opW*3+gap*2);local opsX=x+w-opsW-4;local avail=math.max(slots*20,opsX-gap-left);local bw=(avail-gap*(slots-1))/slots
 for slot=1,slots do local i=first+slot-1;local q=rows[i];if q then button("arrscene:"..i,tostring(q.name or("SCENE "..i)),left+(slot-1)*(bw+gap),y+(phone and 4 or 6),bw,phone and 31 or 34,i==selected and"purple"or"panel2")end end
 local ox=opsX
 if not compactPhone then
  button("arrscenedup","DUP",ox,y+(phone and 4 or 6),opW,phone and 31 or 34,"panel2",#rows==0);ox=ox+opW+gap
  button("arrsceneunique",phone and"UNIQ"or"UNIQUE",ox,y+(phone and 4 or 6),opW,phone and 31 or 34,"green",#rows==0);ox=ox+opW+gap
 end
 button("arrsceneadd","+",x+w-(compactPhone and 37 or 4+opW),y+(phone and 4 or 6),compactPhone and 33 or opW,phone and 31 or 34,"cyan",#rows==0)
 if compactPhone then return end
 local cy=y+(phone and 39 or 44);local capW=phone and 64 or 92;button("arrcapture",phone and"CAP"or"CAPTURE",x+8,cy,capW,phone and 21 or 24,"cyan",not st.track);local loop=tostring(sc.arrangeLoopBars or(st.scene and st.scene.bars)or 4)..(phone and"B"or" BAR");button("arrloopbars",loop,x+12+capW,cy,phone and 48 or 65,phone and 21 or 24,"panel2",not st.scene);button("arrnewloop",phone and"NEW"or"NEW LOOP",x+16+capW+(phone and 48 or 65),cy,phone and 45 or 72,phone and 21 or 24,"green",not(st.scene and st.track))
 local perfX=x+20+capW+(phone and 93 or 137);local remain=x+w-perfX-8;local pw=math.max(phone and 52 or 84,remain/2-2);button("arrperformmode",sc.arrangeScenePerformance and(phone and"PLAY ON"or"PLAY ON")or(phone and"PLAY"or"PLAY SCENE"),perfX,cy,pw,phone and 21 or 24,sc.arrangeScenePerformance and"purple"or"panel2",#rows==0);button("arrperformrecord",sc.performRecording and(phone and"STOP"or"STOP + SAVE")or(phone and"REC"or"REC SCENE"),perfX+pw+4,cy,math.max(48,remain-pw-4),phone and 21 or 24,sc.performRecording and"red"or"orange",#rows==0,false,sc.performRecording)
end
-- Pass886: each instrument owns its own editable lane. The thin scene ruler
-- is an overview, not a substitute for individual pattern/clip workspaces.
-- Desktop Arrange can use the space actually released by the workbench.
-- Keep auxiliary panels and their saved preferences intact when they are open.
function U.fullHeightArrange(sc)
 if not sc.project or sc.approvedTab~="ARRANGE" or sc.wizard then return false end
 if sc.kantoTracks1173 and not sc.proArrangeFocus then return false end
 if H==U.DESKTOP43_H then
  local wb=U.Workbench1073.state(sc)
  if wb.pane~="all" or wb.docks.browser or wb.docks.inspector or wb.docks.devices then return false end
  local pane=sc.proArrangePanel or (sc.arrangeFocusPanels and "ALL" or "CANVAS")
  return sc.proArrangeFocus==true or (pane=="CANVAS" and not sc.arrangeDockOpen)
 end
 return H==675 and sc.proArrangeFocus==true
end
local function arrangeTimeline(sc,x,y,w,h,phone,fullHeight)
 local p=sc.project or{};local tracks=p.tracks or{};local arr=p.arrangement or{}
 local compact=phone and (h<200 or (w>520 and h<265));local baseLane=compact and 15 or(phone and 23 or 30);local gap=2
 -- A proper arranger spends its height on tracks, not on a blank panel.
 -- Keep minimum lane/touch sizes and increase them only when all rows fit.
 local headerH=compact and 66 or(phone and 75 or 77)
 local labelW=compact and 95 or(phone and 84 or 135)
 local chartX=x+labelW;local chartW=math.max(25,w-labelW-10)
 local sceneById={};for _,q in ipairs(p.scenes or{})do sceneById[q.id]=q end
 local endBar=4;for _,collection in ipairs({arr,p.audioClips or{},p.trackRegions or{}})do
  for _,q in ipairs(collection)do endBar=math.max(endBar,(tonumber(q.startBar)or 0)+(tonumber(q.bars)or 1))end
 end
 -- A marker beyond the last clip must remain reachable by scroll, fit and
 -- marker jump; the older clipping bound ignored song markers entirely.
 for _,q in ipairs(p.markers or{})do endBar=math.max(endBar,(tonumber(q.bar)or 0)+1)end
 -- Pass898: start with an EDITABLE time range rather than squeezing a
 -- 100+ bar song into a dozen tiny, unselectable clip rectangles.  The
 -- FIT SONG command always restores a full-arrangement overview.
 local fitted=math.max(4,math.ceil(endBar/4)*4)
 local layoutKind=phone and(w<400 and"portrait"or"landscape")or"desktop"
 -- A desktop-wide FIT SONG is not a usable note/clip view on a phone.
 -- Reset only when moving TO a narrower viewport, never when the user
 -- explicitly selects FIT SONG while already in that phone layout.
 if sc._arrangeViewportKind and sc._arrangeViewportKind~=layoutKind and layoutKind=="portrait"
     and (tonumber(sc.arrangeViewBars)or 0)>16 then
  sc.arrangeViewBars=math.min(fitted,8)
  sc.arrangeViewStart=0
 end
 sc._arrangeViewportKind=layoutKind
 local defaultBars=phone and (w<400 and 8 or 16) or 16
 local view=tonumber(sc.arrangeViewBars)or math.min(fitted,defaultBars)
 local span=math.max(2,math.min(256,view));local start=math.max(0,math.min(tonumber(sc.arrangeViewStart)or 0,math.max(0,endBar-span)))
 local top=y+headerH;local available=math.max(0,h-headerH-7)
 local totalRows=2+#tracks;local slots=math.max(3,math.floor(available/(baseLane+gap)))
 local visibleRows=math.max(1,math.min(totalRows,slots));local laneH=baseLane
 if fullHeight then
  laneH=(available-gap*(visibleRows-1))/visibleRows
 elseif totalRows<=slots then
  local maxLane=compact and 22 or(phone and 44 or 50)
  laneH=math.max(baseLane,math.min(maxLane,math.floor((available-gap*math.max(0,visibleRows-1))/visibleRows)))
 end
 local trackSlots=math.max(1,slots-2);local first=math.max(1,math.min(tonumber(sc.arrTrackFirst)or 1,math.max(1,#tracks-trackSlots+1)))
 -- Professional layer cycling: an overlap is selectable from the lane label
 -- instead of trapping every lower clip underneath the front-most hit target.
 -- The list is viewport-derived only; no musical/project state is rewritten.
 sc._proLayerRows={}
 local function layerBadge(kind,collection,yy,trackId)
  if laneH<19 or chartW<=20 then return end
  -- Pass932: enumerate every distinct *visible* active clip set with a
  -- deterministic endpoint sweep. Unlike the old A peak-only island sweep,
  -- this keeps nested stacks; unlike the B endpoint rescan, active membership
  -- is maintained between interval boundaries. Pure VIEW state, no song edits.
  local spans,events={},{}
  local function finite(n)return n and n==n and n>-100000000 and n<100000000 end
  for i,q in ipairs(collection)do
   local pos,len=tonumber(q.startBar),tonumber(q.bars)
   if q.id~=nil and finite(pos)and finite(len)and len>0 and finite(pos+len)then
    local left=math.max(start,pos);local right=math.min(start+span,pos+len)
    if right-left>.015 then
     local k=#spans+1
     spans[k]={id=q.id,index=i,startBar=pos,bars=len,
      label=tostring(q.name or(kind:upper()..' '..i)),kind=kind}
     events[#events+1]={at=left,k=k,delta=1}
     events[#events+1]={at=right,k=k,delta=-1}
    end
   end
  end
  if #spans<2 then return end
  table.sort(events,function(a,b)
   if a.at~=b.at then return a.at<b.at end
   if a.delta~=b.delta then return a.delta<b.delta end
   return a.k<b.k
  end)
  local groups,seen,active={}, {},{}
  local count,cursor=0,1
  while cursor<=#events do
   local at=events[cursor].at
   while cursor<=#events and events[cursor].at==at do
    local e=events[cursor]
    if e.delta==1 and not active[e.k]then active[e.k]=true;count=count+1
    elseif e.delta==-1 and active[e.k]then active[e.k]=nil;count=count-1 end
    cursor=cursor+1
   end
   local nextAt=events[cursor]and events[cursor].at
   if nextAt and nextAt-at>.015 and count>=2 then
    local options,keys={},{}
    for i,q in ipairs(spans)do if active[i]then
     options[#options+1]={id=q.id,index=q.index,label=q.label,kind=kind,
      startBar=q.startBar,bars=q.bars}
     -- Length-prefix prevents ambiguous IDs with separators from colliding.
     local id=tostring(q.id);keys[#keys+1]=tostring(#id)..':'..id
    end end
    table.sort(keys)
    local signature=table.concat(keys,'|')
    if not seen[signature]then
     seen[signature]=true
     groups[#groups+1]={at=(at+nextAt)/2,options=options,idKey=signature}
    end
   end
  end
  if #groups==0 then return end
  local key=kind..':'..tostring(trackId or 0)
  -- The legacy mirror is preserved for existing native QA, while this state
  -- stores each lane independently. Explicitly clearing the mirror resets all.
  if sc._proLayerKey==nil then sc._proLayerViews=nil end
  local state=sc._proLayerViews and sc._proLayerViews[key]
  if not(state and state.project==p)then
   state=(sc._proLayerKey==key)and{project=p,groupKey=sc._proLayerGroupKey,
    cursor=sc._proLayerCursor}or nil
  end
  local selectedGroup=1
  if state and state.groupKey then
   for i,g in ipairs(groups)do if g.idKey==state.groupKey then selectedGroup=i;break end end
  end
  local group=groups[selectedGroup]
  local current=(state and state.groupKey==group.idKey)
   and math.max(0,math.floor(tonumber(state.cursor)or 0))or 0
  current=math.min(current,#group.options)
  local row={project=p,kind=kind,trackId=trackId,groups=groups,groupIndex=selectedGroup,
   at=group.at,options=group.options,key=key,compactChooser=labelW<120}
  sc._proLayerRows[#sc._proLayerRows+1]=row
  local id=#sc._proLayerRows
  if labelW>=120 then
   local bw=math.floor((labelW-13)/2)
   button('prooverlap:'..id,'OV '..selectedGroup..'/'..#groups,x+6,yy+2,bw,laneH-4,
    #groups>1 and'panel3'or'panel2',#groups==1)
   button('prolayer:'..id,'L '..(current>0 and current or 1)..'/'..#group.options,
    x+8+bw,yy+2,labelW-13-bw,laneH-4,'panel3')
  else
   -- Portrait combines group and stack navigation into a single wide target.
   -- After the last layer it advances to the next overlapping group.
   button('prolayer:'..id,'OV '..selectedGroup..'/'..#groups..' L '..
    (current>0 and current or 1)..'/'..#group.options,x+6,yy+2,labelW-10,laneH-4,'panel3')
  end
  -- Small non-interactive timeline ticks show where each overlap group lives.
  -- They do not obstruct any clip or its resize/fade hitface.
  local last=-10000
  for i,g in ipairs(groups)do
   local atX=chartX+(g.at-start)/span*chartW
   if atX-last>=7 then
    rect(atX-2,yy+laneH-2,4,2,i==selectedGroup and'orange'or'muted',0)
    last=atX
   end
  end
 end

 premiumPanel(x,y,w,h,'cyan')
 text('SONG / TRACKS',x+9,y+8,phone and 11 or 15,'text',labelW+85)
 local btnW=compact and 28 or(phone and 32 or 38);local btnH=compact and 22 or 26
 local zoomX=x+w-btnW*4-24-(fullHeight and 240 or 0)
 if fullHeight then
  button('workspacemenu','WORKSPACES',x+150,y+4,108,33,'panel2')
  button('workspacetools','COMMANDS',x+264,y+4,98,33,'panel2')
  transportButton(sc,'play','PLAY',x+368,y+4,70,33)
  transportButton(sc,'stop','STOP',x+444,y+4,70,33)
  button('project_save','SAVE',x+520,y+4,72,33,'panel2')
  button('arrquicktrack','+ TRACK',x+550,y+39,88,23,'panel2')
  if sc.proArrangeFocus then button('procanvasfocus','EXIT FOCUS',x+645,y+39,108,23,'cyan')
  else button('proarrall','PANELS',x+645,y+39,108,23,'cyan') end
 end
 button('arrpanprev','‹',zoomX,y+5,btnW,btnH,'panel2',start<=0)
 button('arrpanext','›',zoomX+btnW+3,y+5,btnW,btnH,'panel2',start+span>=endBar)
 button('arrzoomout','−',zoomX+(btnW+3)*2,y+5,btnW,btnH,'panel2')
 button('arrzoomin','+',zoomX+(btnW+3)*3,y+5,btnW,btnH,'cyan')
 if not phone or chartW>410 then button('arrzoomfit',phone and'FIT'or'FIT SONG',zoomX-(phone and 83 or 104),y+5,phone and 77 or 97,btnH,'panel2')end
 text('BAR '..tostring(math.floor(start+1))..'–'..tostring(math.floor(start+span)),x+10,y+33,phone and 8 or 10,'muted',labelW+80)
 -- Pass898: place the real Ripple and Nudge controls on the timeline,
 -- not only in the transient Edit drawer.  Keep them visible when the drawer
 -- is closed (especially on a portrait phone).  Unlike a gesture hint,
 -- these IDs are routed to the existing project setting/undo handlers.
 local editSettings=p.projectSettings or{}
 local rowY=y+(fullHeight and 39 or 33)
 if phone then
  local toolW=compact and 64 or 65
  local bh=compact and 18 or 20
  button('arrangeripple',editSettings.arrangeRipple and'RIP ON'or'RIP OFF',chartX+3,rowY,toolW,bh,editSettings.arrangeRipple and'green'or'panel2')
  button('arrangenudge','STEP '..tostring(editSettings.arrangeNudge or 1),chartX+8+toolW,rowY,toolW,bh,'panel2')
  if #tracks<=trackSlots and chartW<=410 then
   button('arrzoomfit','FIT SONG',chartX+13+toolW*2,rowY,math.max(52,chartW-18-toolW*2),bh,'cyan')
  end
  if #tracks>trackSlots then
   -- Paging remains available when the arrangement contains more tracks
   -- than can fit in this particular real viewport.
   local px1=chartX+13+toolW*2
   local pw=math.max(22,math.min(43,(chartW-18-toolW*2-4)/2))
   button('arrtrackpageprev','‹',px1,rowY,pw,bh,'panel2',first==1)
   button('arrtrackpagenext','›',px1+pw+4,rowY,pw,bh,'panel2',first+trackSlots>#tracks)
  end
 else
  button('arrangeripple',editSettings.arrangeRipple and'RIPPLE ON'or'RIPPLE OFF',chartX+4,rowY,91,22,editSettings.arrangeRipple and'green'or'panel2')
  button('arrangenudge','STEP '..tostring(editSettings.arrangeNudge or 1),chartX+100,rowY,91,22,'panel2')
  if #tracks>trackSlots then
   button('arrtrackpageprev','PREV TRACKS',chartX+198,rowY,82,22,'panel2',first==1)
   button('arrtrackpagenext','NEXT TRACKS',chartX+285,rowY,82,22,'panel2',first+trackSlots>#tracks)
  end
 end
 -- Pass890: native clip hits use the *same* rendered geometry as the
 -- painted project timeline. The metadata is used by the real pointer/undo
 -- handlers; linked pattern previews remain open-on-tap, not fake clips.
 local function clip(id,label,pos,bars,yy,c,selected,clipType,clipId,sourceRef,trace)
  local stop=pos+bars
  if stop<=start or pos>=start+span then return end
  local left=chartX+math.max(0,(pos-start)/span)*chartW
  local right=chartX+math.min(1,(stop-start)/span)*chartW
  local ww=math.max(1,right-left-1);if ww<2 then return end
  -- Opaque backing keeps overlapping takes legible. The rail always
  -- retains the clip's role, including during multi-selection.
  local boxH=laneH-4
  rect(left,yy+2,ww,boxH,'panel2',1)
  color(c,c=='muted' and .13 or clipType=='section' and .55 or .39)
  G.rectangle('fill',px(left),py(yy+2),scale(ww),scale(boxH))
  rect(left,yy+2,ww,compact and 1 or 2,c,0)
  if selected and ww>=4 then
   color('orange')
   G.rectangle('line',px(left)+.5,py(yy+2)+.5,math.max(1,scale(ww)-1),math.max(1,scale(boxH)-1))
   rect(left,yy+2,math.min(3,ww),boxH,'orange',0)
  end
  local interactive=clipType=='section'or clipType=='audio'or clipType=='region'
  local edgeW=interactive and ww>=15 and math.min(8,math.max(4,ww*.20))or 0
  if edgeW>0 then rect(left+ww-math.max(2,edgeW*.44),yy+4,math.max(2,edgeW*.44),math.max(4,laneH-8),'text',1)end
  hits[#hits+1]={id=id,x=left,y=yy+2,w=ww,h=laneH-4,strictTouch=true,
   kind=interactive and'arrange-clip'or nil,clipType=clipType,clipId=clipId,sourceRef=sourceRef,
   pixelsPerBar=chartW/span,edgeWidth=edgeW}
  local fadePad=clipType=='audio' and ww>=40 and laneH>=23 and clipId and
    math.min(10,math.max(7,math.floor(laneH*.30))) or 0
  local usable=ww-9-fadePad*2-(fadePad==0 and edgeW or 0)
  if usable>14 and scale(boxH)>=10 then
   local size=compact and 8 or (phone and 10 or 12)
   if trace and ww>76 and pos>=start and stop<=start+span then
    local spanW=math.min(usable*.46,200)
    U.patternTrace(trace,left+ww-spanW-4,yy+6,spanW,boxH-8,c)
    usable=usable-spanW-4
   end
   text(label,left+5+fadePad,yy+math.max(2,(laneH-math.max(size,10/s)*1.15)/2),
    size,c=='muted' and 'muted' or 'text',usable)
  end
  -- Pass930: audio fades can be dragged directly from the upper clip corners.
  -- Keep the existing lower-right length handle fully usable. Do not draw
  -- miniature fade handles on compact lanes where the targets would overlap.
  if clipType=='audio' and ww>=40 and laneH>=23 and clipId then
   local size=math.min(10,math.max(7,math.floor(laneH*.30)))
   for _,edge in ipairs({'in','out'})do
    local hx=edge=='in' and(left+2)or(left+ww-size-2)
    rect(hx,yy+3,size,size,edge=='in'and'cyan'or'orange',1,'stroke')
    hits[#hits+1]={id='arrfade:'..tostring(clipId)..':'..edge,
     x=hx,y=yy+3,w=size,h=size,strictTouch=true,
     kind='arrange-fade',clipType='audio',clipId=clipId,fadeSide=edge,
     clipLeft=left,pixelsPerBar=chartW/span}
   end
  end
 end
 -- Paint row backgrounds before the guides. All columns share the same
 -- absolute bar transform as the editable clips, including a fractional pan.
 local bottom=top
 for li=1,math.min(slots,totalRows)do
  local yy=top+(li-1)*(laneH+gap);if yy+laneH>y+h-3 then break end
  rect(x+5,yy,w-11,laneH,li%2==0 and 'panel2' or 'panel',2)
  rect(chartX,yy,chartW,laneH,li%2==0 and 'bg' or 'shadow',0)
  bottom=yy+laneH
 end
 do
  local unit=chartW/span
  local step=1
  while step*scale(unit)<30 do step=step*2 end
  local meter=p.meter or '4/4'
  local changes=p.meterAutomation
  local idx=1
  local guideH=bottom-top
  rect(chartX,top-14,chartW,14,'panel2',0)
  for bar=math.floor(start),math.floor(start+span) do
   while changes and changes[idx] and (tonumber(changes[idx].bar) or 0)<=bar do
    meter=changes[idx].meter;idx=idx+1
   end
   local xx=chartX+(bar-start)*unit
   local major=bar%math.max(4,step)==0
   if major and guideH>0 and scale(4*unit)>=16 then
    local a,b=math.max(chartX,xx),math.min(chartX+chartW,xx+4*unit)
    if bar%8==0 and b>a then
     color('blue',.075);G.rectangle('fill',px(a),py(top),scale(b-a),scale(guideH))
    end
   end
   if xx>=chartX and xx<chartX+chartW and (bar%step==0 or scale(unit)>=6) then
    local tick=major and 12 or 7
    color('muted',major and .60 or .32)
    G.rectangle('fill',px(xx),py(top-tick),math.max(1,scale(1)),scale(guideH+tick))
    if bar%step==0 and scale(chartX+chartW-xx)>=26 then
     text(tostring(bar+1),xx+4,top-14,phone and 9 or 10,major and 'text' or 'muted',
       math.min(unit*step,chartX+chartW-xx)-5)
    end
   end
   local count=meter=='3/4' and 3 or meter=='6/8' and 6 or 4
   if scale(unit/count)>=8 then
    for j=1,count-1 do
     local bx=xx+j*unit/count
     if bx>=chartX and bx<chartX+chartW then
      local half=count==6 and j==3
      color('muted',half and .28 or .135)
      G.rectangle('fill',px(bx),py(top-4),math.max(1,scale(.8)),scale(guideH+4))
     end
    end
   end
  end
 end
 local prior=-1e9
 for i,m in ipairs(p.markers or{})do local v=tonumber(m.bar)or 0;if v>=start and v<=start+span then
  local xx=chartX+(v-start)/span*chartW;rect(xx-2,top-10,4,6,'orange',0)
  if xx-prior>=15 then hits[#hits+1]={id='arrangemarker:'..i,x=xx-5,y=top-13,w=10,h=12,strictTouch=true};prior=xx end
 end end
 -- The first row shows sections at their song positions. Source patterns live
 -- in the separate rows underneath, just like a conventional DAW playlist.
 for li=1,math.min(slots,totalRows)do
  local yy=top+(li-1)*(laneH+gap);if yy+laneH>y+h-3 then break end
  local tr=li>2 and tracks[first+li-3]
  local tint=li==1 and 'purple' or li==2 and 'cyan' or tr and
   (tr.muted and 'muted' or tr.type=='synth' and 'blue' or tr.type=='sample' and 'green' or
     tr.type=='audio' and 'cyan' or 'pink') or 'stroke'
  if tr and tr.mute then tint='muted' elseif tr and not tr.muted then tint=U.pigments[U.trackPet(tr,first+li-3)]end
  rect(x+5,yy,3,laneH,tint,0)
  local labelY=yy+math.max(1,(laneH-math.max(compact and 9 or 12,10/s)*1.12)/2)
  if li==1 then
   text('SECTIONS',x+12,labelY,compact and 8 or 10,'muted',labelW-15)
   -- Foreground the selected clip; an overlapping neighbour must not hide
   -- its right resize handle or steal its pointer hit.
   for pass=0,1 do for i,q in ipairs(arr)do local selected=(sc.arrangeSelected or{})[q.id]==true
    if selected==(pass==1)then local name=sceneById[q.sceneId];clip('arrangeitem:'..i,tostring(name and name.name or('SECTION '..i)),tonumber(q.startBar)or 0,math.max(.01,tonumber(q.bars)or 1),yy,q.muted and'muted'or'purple',selected,'section',q.id)end
   end end
   layerBadge('section',arr,yy)
  elseif li==2 then
   text('AUDIO',x+12,labelY,compact and 8 or 10,'muted',labelW-15)
   for pass=0,1 do for i,q in ipairs(p.audioClips or{})do local selected=(sc.audioClipSelected or{})[q.id]==true
    if selected==(pass==1)then clip('audioitem:'..i,tostring(q.name or('AUDIO '..i)),tonumber(q.startBar)or 0,math.max(.01,tonumber(q.bars)or 1),yy,q.muted and'muted'or'cyan',selected,'audio',q.id)end
   end end
   layerBadge('audio',p.audioClips or{},yy)
  else
   local trackIdx=first+li-3
   if tr then
    local name=tostring(tr.name or('TRACK '..trackIdx))
    local ps=math.min(33,laneH-2,labelW*.28)
    if (phone and #name>8) or ps<13 or not U.pet(U.trackPet(tr,trackIdx),x+10,yy+(laneH-ps*.92)/2,ps)then ps=0 end
    if sc.arrangeStudioFocus=="TRACK" and sc.arrangeStudioTrackIndex==trackIdx then
     rect(x+5,yy,4,laneH,"yellow",0)
    end
    text(name,x+12+ps,labelY,compact and 8 or(phone and 10 or 12),tr.muted and 'muted' or 'text',labelW-15-ps)
    hits[#hits+1]={id='arrtrackname:'..trackIdx,x=x+7,y=yy,w=labelW-10,h=laneH,strictTouch=true}
    for i,q in ipairs(arr)do local scene=sceneById[q.sceneId];local patId=scene and scene.patterns and scene.patterns[tr.id]
     if type(q.patternOverrides)=='table'and q.patternOverrides[tr.id]~=nil then patId=q.patternOverrides[tr.id] end
     if patId then
      local patName,trace='PATTERN',nil;for _,pat in ipairs(tr.patterns or{})do if pat.id==patId then patName=tostring(pat.name or'PATTERN');trace=pat;break end end
      clip('arrtrackclip:'..i..':'..trackIdx,patName,tonumber(q.startBar)or 0,math.max(.01,tonumber(q.bars)or 1),yy,tint,false,nil,nil,nil,trace)
     end
    end
    -- Selected regions paint last so a neighbouring clip cannot cover their
    -- resize handles or steal the native pointer hit target.
    for pass=0,1 do for i,q in ipairs(p.trackRegions or{})do if q.trackId==tr.id then
     local chosen=(sc.arrangeRegionSelected or{})[q.id]==true
     if chosen==(pass==1)then clip('trackregion:'..i,tostring(q.name or'REGION'),tonumber(q.startBar)or 0,math.max(.01,tonumber(q.bars)or 1),yy,q.muted and'muted'or'cyan',chosen or sc.arrangeRegionFocusId==q.id,'region',q.id,q)end
    end end end
    -- Pass938: the overview AUDIO row is not the audio-track editor. Paint
    -- each actual recorded clip in its OWN source track, retaining original
    -- audioitem:N edit/drag/resize/fade hitfaces and selected-last priority.
    -- This fixes stacked imported recordings appearing as a single thumbnail
    -- above otherwise empty tracks in the real Yellow/Crystal arranger.
    local laneAudio={}
    for i,q in ipairs(p.audioClips or{})do
     if q.trackId==tr.id then laneAudio[#laneAudio+1]=q end
    end
    for pass=0,1 do for i,q in ipairs(p.audioClips or{})do
     if q.trackId==tr.id then
      local chosen=(sc.audioClipSelected or{})[q.id]==true
      if chosen==(pass==1)then
       clip('audioitem:'..i,tostring(q.name or('AUDIO '..i)),
        tonumber(q.startBar)or 0,math.max(.01,tonumber(q.bars)or 1),
        yy,q.muted and'muted'or'cyan',chosen,'audio',q.id)
      end
     end
    end end
    local laneRegions={};for _,q in ipairs(p.trackRegions or{})do if q.trackId==tr.id then laneRegions[#laneRegions+1]=q end end
    -- A mixed pattern/audio track has only one compact badge slot. Keep the
    -- existing region picker, while the global AUDIO overview still supplies
    -- audio-layer selection; pure audio tracks get the per-track picker.
    if #laneRegions>0 then layerBadge('region',laneRegions,yy,tr.id)
    else layerBadge('audio',laneAudio,yy,tr.id) end
   end
  end
 end
 if sc.project then
  local bar=tonumber(sc.approvedTransportBar)
  if bar and bar>=start and bar<start+span then
   local xx=chartX+(bar-start)/span*chartW
   rect(xx-.75,top-4,1.5,bottom-top+4,'cream',0)
   U.pet(8,xx-8,top-10,16)
  end
 end
 if #tracks==0 then text('ADD A TRACK TO ARRANGE ITS PATTERNS',chartX+10,top+2,phone and 9 or 11,'muted',chartW-18)end
end
-- Pass946 dedicated compact inline track FX / automation, sharing the song Inspector.
-- Preserve the same track/FX/automation objects used by the full workspace.
function U.arrangeInlineTrackPanel(sc,tr,x,y,w,h,phone,compact)
 local page=sc.arrangeInlineTrackPage
 if page~='FX'and page~='AUTO'then return false end
 local Studio=V.require("MusicMakerStudio")
 local tiny=compact and h<190
 local headY=y+(tiny and 66 or(compact and 69 or 74))
 local tabHeight=tiny and 18 or(compact and 22 or 27)
 local tabW=(w-26)/3
 for i,row in ipairs({{'MIX','MIX'},{'FX','FX CHAIN'},{'AUTO','AUTO'}})do
  button('arrtrackinline:'..row[1],row[2],x+10+(i-1)*(tabW+3),headY,tabW,tabHeight,page==row[1]and'cyan'or'panel2',false,page==row[1])
 end
 local top=headY+tabHeight+(compact and 4 or 10)
 local step=tiny and 20 or(compact and 25 or(phone and 39 or 41))
 local bh=tiny and 18 or(compact and 22 or(phone and 29 or 30))
 local third=(w-28)/3;local half=(w-23)/2
 local function bi(id,label,row,col,cols,color,disabled)
  local width=cols==3 and third or half
  local xx=x+10+(col-1)*(width+(cols==3 and 4 or 3))
  button(id,label,xx,top+(row-1)*step,width,bh,color or'panel2',disabled)
 end
 if page=='FX'then
  if sc.arrangeInlineFxDeletePending then
   text('REMOVE SELECTED EFFECT?',x+10,top+5,compact and 9 or 12,'orange',w-20)
   button('arrfxconfirm','DELETE EFFECT',x+10,top+step,w-20,bh,'red')
   button('arrfxcancel','CANCEL',x+10,top+step*2,w-20,bh,'cyan')
   return true
  end
  local info=Studio.arrangeInlineFxInfo(sc)or{}
  local fx=info.effect
  local caption=fx and (tostring(info.index or 1)..'/'..tostring(info.total or 1)..' '..tostring(fx.type or'FX'):upper())or'NO TRACK EFFECTS'
  button('arrfxselnext',caption,x+10,top,w-20,bh,'cyan',not fx)
  bi('arrfxbypass',fx and(fx.enabled==false and'ENABLE'or'BYPASS')or'BYPASS',2,1,3,'panel2',not fx)
  bi('arrfxup','UP',2,2,3,'panel2',not fx or info.index==1)
  bi('arrfxdown','DOWN',2,3,3,'panel2',not fx or info.index==info.total)
  local field=info.field
  bi('arrfxparamnext',field and field[1]:upper()or'PARAM',3,1,3,'panel2',not field)
  bi('arrfxvalue',field and string.format('%.2f',tonumber(fx[field[1]])or 0)or'VALUE',3,2,3,'cyan',not field)
  bi('arrfxdelete','DEL',3,3,3,'orange',not fx)
  bi('arrfxnewnext',tostring(info.addType or'EQ'):upper(),4,1,2,'panel2')
  bi('arrfxadd','+ FX',4,2,2,'green',info.total and info.total>=16)
 else
  if sc.arrangeInlineAutoDeletePending then
   text('REMOVE AUTOMATION POINT?',x+10,top+5,compact and 9 or 12,'orange',w-20)
   button('arrautoconfirm','DELETE POINT',x+10,top+step,w-20,bh,'red')
   button('arrautocancel','CANCEL',x+10,top+step*2,w-20,bh,'cyan')
   return true
  end
  local info=Studio.arrangeInlineAutoInfo(sc)or{}
  bi('arrautolane','LANE '..tostring(info.param or'volume'):upper(),1,1,2,'panel2')
  bi('arrautowrite','+ POINT',1,2,2,'green')
  button('arrautopointnext',info.point and('POINT '..tostring(info.index)..'/'..tostring(info.total))or'NO POINTS / WRITE ONE',x+10,top+step,w-20,bh,'cyan',not info.point)
  bi('arrautotime',info.point and string.format('T %.2fs',tonumber(info.point.time)or 0)or'TIME',3,1,2,'panel2',not info.point)
  bi('arrautovalue',info.point and string.format('V %.3f',tonumber(info.point.value)or 0)or'VALUE',3,2,2,'panel2',not info.point)
  bi('arrautocurve',info.point and tostring(info.point.curve or'linear'):upper()or'CURVE',4,1,2,'panel2',not info.point)
  bi('arrautodelete','DEL POINT',4,2,2,'orange',not info.point)
 end
 return true
end
local function arrangeInspector(sc,x,y,w,h,phone)
 local st=sc.approvedArrangeStudio or{};local tr=st.track;local audio=st.audio;local compact=phone and h<280
 local arr=sc.project and sc.project.arrangement or{}
 local selected=0
 for _,section in ipairs(arr)do if (sc.arrangeSelected or{})[section.id]==true then selected=selected+1 end end
 local regionSelected=0;for _,r in ipairs(sc.project and sc.project.trackRegions or{})do if (sc.arrangeRegionSelected or{})[r.id]==true then regionSelected=regionSelected+1 end end
 local audioSelected=0;for _,c in ipairs(sc.project and sc.project.audioClips or{})do if (sc.audioClipSelected or{})[c.id]==true then audioSelected=audioSelected+1 end end
 local audioBatch=audioSelected>1 or (audioSelected>0 and sc.audioClipMultiSelectMode==true)
 local audioPending=sc.arrangeAudioBatchDeleteConfirm~=nil
 local clipboard=sc.arrangeRegionClipboard
 local copied=(clipboard and clipboard.project==sc.project and clipboard.regions and #clipboard.regions>0)and #clipboard.regions or 0
 premiumPanel(x,y,w,h,audio and"cyan"or"purple")
 -- Pass444: earlier Advanced Summary buttons were absent from the actual
 -- Arrange studio.  The persistent Inspector is shared by desktop, portrait,
 -- and landscape, so selection/edits are accessible without replacing the song.
 local tight=w<240;local narrow=w<205;local headW=tight and(narrow and 48 or 93)or 154
 local heading='INSPECTOR'
 if audioPending then heading='DELETE AUDIO'
 elseif regionSelected>0 then heading=narrow and('REG '..regionSelected)or('REGIONS / '..regionSelected)
 elseif audioBatch then heading=narrow and('AUD '..audioSelected)or('AUDIO CLIPS / '..audioSelected)
 elseif copied>0 then heading=narrow and('CLIP '..copied)or('COPIED / '..copied)
 elseif selected>0 then heading=narrow and('BATCH '..selected)or('BATCH / '..selected)
 elseif audio then heading=narrow and'AUDIO'or'AUDIO CLIP'
 elseif narrow then heading='TRACK' end
 if audio and not audioBatch and regionSelected==0 and not sc.arrangeClipDeleteConfirm then
  -- The clip title itself is an edit affordance, including on the phone.
  local width=math.max(30,w-(tight and 111 or 161))
  button('arrcliprename',narrow and'NAME'or tostring(audio.name or'RENAME CLIP'):sub(1,16),x+10,y+5,width,25,'panel2')
 else text(heading,x+10,y+10,phone and 11 or 14,'text',headW)end
 if audioPending then
  text("DELETE "..audioSelected.." AUDIO CLIP"..(audioSelected==1 and"?"or"S?"),x+10,y+52,phone and 11 or 13,"orange",w-20)
  button('arraudiobatchconfirm','CONFIRM DELETE',x+10,y+88,w-20,34,'red')
  button('arraudiobatchcancel','CANCEL / KEEP AUDIO',x+10,y+133,w-20,34,'cyan')
  return
 end
 local bw=tight and 44 or 68
 local first=x+w-(tight and 101 or 151)
 if not sc.arrangeBatchDeleteConfirm and not sc.regionBatchDeleteConfirm then
  if audio and regionSelected==0 then button('arraudiobatchall',tight and'ALL'or'ALL AUDIO',first,y+5,bw,25,'cyan',#(sc.project and sc.project.audioClips or{})==0)
  else button("arrselecttoggle",selected>0 and(tight and"SEL"or"SEL +/-")or(tight and"SEL"or"SELECT"),first,y+5,bw,25,selected>0 and"orange"or"panel2",#arr==0)end
  if audio and regionSelected==0 then button('arraudioselmode',sc.audioClipMultiSelectMode and(tight and'AUD ON'or'AUDIO ON')or(tight and'AUD SEL'or'AUDIO SELECT'),first+bw+5,y+5,bw,25,sc.audioClipMultiSelectMode and'orange'or'panel2',#(sc.project and sc.project.audioClips or{})==0)
  elseif regionSelected>0 or selected==0 then button("arrregionmode",sc.arrangeRegionMultiSelectMode and(tight and"REG ON"or"REGIONS ON")or(tight and"REG SEL"or"SELECT REGIONS"),first+bw+5,y+5,bw,25,sc.arrangeRegionMultiSelectMode and"orange"or"panel2",#(sc.project and sc.project.trackRegions or{})==0)
  elseif selected>0 then button("arrselectall","ALL",first+bw+5,y+5,bw,25,"cyan")end
 end
 if regionSelected>0 and sc.regionBatchDeleteConfirm then
  text("DELETE "..regionSelected.." REGIONS?",x+10,y+51,phone and 10 or 12,"orange",w-20)
  button("arrregbatchconfirm","CONFIRM DELETE",x+10,y+82,w-20,32,"red")
  button("arrregbatchcancel","CANCEL / KEEP REGIONS",x+10,y+121,w-20,32,"cyan")
  return
 end
 if regionSelected>0 or copied>0 then
  local cols=tight and 2 or 3;local gap=tight and 5 or 7
  local bw2=(w-20-(cols-1)*gap)/cols
  local rows={{"arrregmove:-","MOVE -"},{"arrregmove:+","MOVE +"},{"arrregmute","MUTE"},
   {"arrregduplicate","DUP"},{"arrregdelete","DELETE"},{"arrregclear","CLEAR"},
   {"arrregcopy","COPY"},{"arrregpaste","PASTE"},{"arrregsplit","SPLIT"}}
  if tight then
   -- Pass943 landscape 160px inspector: keep Select All in the compact
   -- header, not on top of the fifth row's Split button.
   button('arrregselectall','ALL',x+10,y+28,44,23,'green')
  else text("REGION TOOLS / ALL LANES",x+10,y+41,phone and 9 or 11,"muted",w-20)end
  local by=y+(tight and 56 or 65)
  local nRows=math.ceil(#rows/cols)
  local rowStep=tight and math.min(30,math.max(24,math.floor((h-121)/math.max(1,nRows-1))))or 38
  for i,q in ipairs(rows)do local col=(i-1)%cols;local row=math.floor((i-1)/cols)
   local disabled=(q[1]=="arrregpaste"and copied==0)or(q[1]~="arrregpaste"and regionSelected==0)
   button(q[1],q[2],x+10+col*(bw2+gap),by+row*rowStep,bw2,tight and 25 or(phone and 29 or 31),q[1]=="arrregdelete"and"orange"or"panel2",disabled)
  end
  if not tight then button("arrregselectall","ALL REGIONS",x+10,y+h-34,w-20,27,"green")end
  return
 end
 if audioBatch then
  -- Pass945: three selection-aware pages make fade shaping, pitch/tuning,
  -- and audio flags accessible without leaving the Arrange timeline.
  local page=sc.arrangeAudioBatchPage or'EDIT'
  local tabs={{'EDIT','EDIT'},{'SHAPE','FADES'},{'PITCH','PITCH'}}
  local tabW=(w-26)/3
  for i,q in ipairs(tabs)do button('arraudiobatchtab:'..q[1],q[2],x+10+(i-1)*(tabW+3),y+35,tabW,tight and 21 or 25,page==q[1]and'cyan'or'panel2',false,page==q[1])end
  local actions
  if page=='SHAPE' then
   actions={{'arraudiobatchadjust:FADE_IN:-','IN −'},{'arraudiobatchadjust:FADE_IN:+','IN +'},
    {'arraudiobatchadjust:FADE_OUT:-','OUT −'},{'arraudiobatchadjust:FADE_OUT:+','OUT +'},
    {'arraudiobatchtoggle:NORMALIZE','NORMALIZE'},{'arraudiobatchtoggle:REVERSE','REVERSE'}}
  elseif page=='PITCH' then
   actions={{'arraudiobatchadjust:PITCH:-','ST −'},{'arraudiobatchadjust:PITCH:+','ST +'},
    {'arraudiobatchadjust:TUNE:-','CT −'},{'arraudiobatchadjust:TUNE:+','CT +'},
    {'arraudiobatchtoggle:TEMPO_SYNC','SYNC'},{'arraudiobatchtoggle:LOOP','LOOP'}}
  else
   actions={{'arraudiobatchmove:-','MOVE −'},{'arraudiobatchmove:+','MOVE +'},
    {'arraudiobatchgain:-','GAIN −'},{'arraudiobatchgain:+','GAIN +'},
    {'arraudiobatchmute','MUTE'},{'arraudiobatchdup','DUPLICATE'}}
  end
  local cols=tight and 2 or 3;local gap=tight and 5 or 7
  local width=(w-20-(cols-1)*gap)/cols
  local top=y+(tight and 67 or 75)
  local stride=tight and 28 or(phone and 36 or 38)
  for i,q in ipairs(actions)do
   local col=(i-1)%cols;local row=math.floor((i-1)/cols)
   button(q[1],q[2],x+10+col*(width+gap),top+row*stride,width,tight and 24 or(phone and 30 or 31),'panel2')
  end
  local fy=y+h-(tight and 29 or(phone and 37 or 39))
  local fw=(w-26)/3
  for i,q in ipairs({{'arraudiobatchdelete','DELETE'},{'arraudiobatchclear','CLEAR'},{'arraudiobatchall','ALL'}})do
   button(q[1],q[2],x+10+(i-1)*(fw+3),fy,fw,tight and 24 or(phone and 29 or 30),i==1 and'orange'or'panel2')
  end
  return
 end
 if selected>0 and sc.arrangeBatchDeleteConfirm then
  -- A multi-section delete is never committed by a single stray phone tap.
  -- This exclusive confirmation face blocks all old batch hit targets.
  text("DELETE "..selected.." SECTION"..(selected==1 and"?"or"S?"),x+10,y+51,phone and 10 or 12,"orange",w-20)
  button("arrbatchdeleteconfirm","CONFIRM DELETE",x+10,y+82,w-20,32,"red")
  button("arrbatchdeletecancel","CANCEL / KEEP SONG",x+10,y+121,w-20,32,"cyan")
  return
 end
 if selected>0 then
  local cols=tight and 2 or 3
  local gap=tight and 5 or 7
  local bw2=(w-20-(cols-1)*gap)/cols
  local rows={{"arrbatchmove:-","MOVE -"},{"arrbatchmove:+","MOVE +"},{"arrbatchmute","MUTE"},
   {"arrbatchduplicate","DUP"},{"arrbatchdelete","DELETE"},{"arrselectclear","CLEAR"}}
  text("SECTION TOOLS",x+10,y+41,phone and 9 or 11,"muted",w-20)
  local by=y+(tight and 61 or 65)
  for i,q in ipairs(rows)do
   local col=(i-1)%cols;local row=math.floor((i-1)/cols)
   button(q[1],q[2],x+10+col*(bw2+gap),by+row*(tight and 35 or 38),bw2,phone and 29 or 31,q[1]=="arrbatchdelete"and"orange"or"panel2")
  end
  -- + Track remains discoverable even when selections are active.  Clearing
  -- the selection restores the original track and audio Inspector unchanged.
  button("addtrack","+ TRACK",x+10,y+h-34,w-20,27,"green")
  return
 end
 if audio then
  -- Pass944: four connected pages, preserving the current clip, song position,
  -- transport and undo state. Small inspectors are NOT miniaturized full tabs.
  local page=sc.arrangeAudioInspectorPage or'FADES'
  if page~='MIX'and page~='TIME'and page~='FADES'and page~='PITCH'then page='FADES';sc.arrangeAudioInspectorPage=page end
  if sc.arrangeClipDeleteConfirm then
   text('DELETE CLIP / '..tostring(audio.name or'AUDIO'),x+10,y+47,phone and 10 or 12,'orange',w-20)
   text('THIS REMOVES ONE SOURCE CLIP',x+10,y+75,phone and 9 or 10,'muted',w-20)
   button('arrclipdeleteconfirm','CONFIRM DELETE',x+10,y+105,w-20,compact and 26 or 32,'red')
   button('arrclipdeletecancel','CANCEL / KEEP',x+10,y+(compact and 138 or 145),w-20,compact and 25 or 31,'cyan')
   return
  end
  local tabs={{'MIX','MIX'},{'TIME','TIME'},{'FADES','FADES'},{'PITCH','PITCH'}}
  local gap=3;local tw=(w-20-3*gap)/4;local tabY=y+(compact and 32 or 39)
  for i,item in ipairs(tabs)do
   button('arrcliptab:'..item[1],item[2],x+10+(i-1)*(tw+gap),tabY,tw,compact and 21 or 26,
    page==item[1]and'cyan'or'panel2',false,page==item[1])
  end
  local lh=compact and 23 or(phone and 29 or 29)
  local top=y+(compact and 61 or(phone and 77 or 77))
  local stride=compact and 27 or(phone and 40 or 39)
  local labelW=compact and 34 or (w<240 and 44 or 60)
  local arrowW=compact and 22 or 29
  local function adj(n,label,value,minus,plus,exactField)
   local yy=top+(n-1)*stride
   local valueX=x+10+labelW+arrowW+3
   local valueW=math.max(25,w-20-labelW-2*arrowW-7)
   text(label,x+10,yy+(compact and 6 or 8),compact and 8 or(phone and 10 or 11),'muted',labelW-3)
   button(minus,'−',x+10+labelW,yy,arrowW,lh,'panel2')
   if exactField then button('arrclipnumeric:'..exactField,value,valueX,yy,valueW,lh,'panel2')
   else control(nil,value,valueX,yy,valueW,lh)end
   button(plus,'+',x+w-10-arrowW,yy,arrowW,lh,'panel2')
  end
  local function duo(n,id1,label1,id2,label2,color1,color2)
   local yy=top+(n-1)*stride;local bw=(w-25)/2
   button(id1,label1,x+10,yy,bw,lh,color1 or'panel2')
   button(id2,label2,x+15+bw,yy,bw,lh,color2 or'panel2')
  end
  local function full(n,id,label,color)
   button(id,label,x+10,top+(n-1)*stride,w-20,lh,color or'panel2')
  end
  if page=='MIX' then
   adj(1,'GAIN',string.format('%.2f',tonumber(audio.gain)or .9),'arraudiogain:-','arraudiogain:+','GAIN')
   duo(2,'arraudiomute',audio.muted and'MUTED'or'MUTE','arraudioloop',audio.loop and'LOOP ON'or'LOOP',audio.muted and'orange'or'panel2',audio.loop and'green'or'panel2')
   duo(3,'arraudioreverse',audio.reverse and'REVERSED'or'REVERSE','arraudionormalize',audio.normalize and'NORM ON'or'NORMAL',audio.reverse and'orange'or'panel2',audio.normalize and'cyan'or'panel2')
   if not compact then
    full(4,'arrcliproute',w<250 and'NEXT BUS / ROUTE'or'ROUTE TO NEXT BUS / '..tostring((sc.approvedArrangeStudio or{}).track and(sc.approvedArrangeStudio.track.bus)or'MASTER'),'purple')
   end
  elseif page=='TIME' then
   adj(1,'BAR',string.format('%.2f',tonumber(audio.startBar)or 0),'arraudiopos:-','arraudiopos:+','POSITION')
   adj(2,'BARS',string.format('%.2f',tonumber(audio.bars)or 1),'arraudiolen:-','arraudiolen:+','LENGTH')
   adj(3,'SLIP',string.format('%.2f',tonumber(audio.start)or 0),'arrclipslip:-','arrclipslip:+','SLIP')
   duo(4,'arrclipstart:+','TRIM IN +','arrclipend:-','TRIM OUT −')
   if not compact then full(5,'arrclipzoom','ZOOM TO SELECTED CLIP','cyan')end
  elseif page=='FADES' then
   adj(1,'FADE IN',string.format('%.2fs',tonumber(audio.fadeIn)or 0),'arrclipfadein:-','arrclipfadein:+','FADE_IN')
   adj(2,'FADE OUT',string.format('%.2fs',tonumber(audio.fadeOut)or 0),'arrclipfadeout:-','arrclipfadeout:+','FADE_OUT')
   full(3,'arrclipcrossfade','CROSSFADE WITH NEXT CLIP','cyan')
   if not compact then
    text('ADJUST REAL AUDIO ENVELOPES · UNDO SUPPORTED',x+10,top+3*stride+2,phone and 9 or 10,'muted',w-20)
   end
  else
   adj(1,'PITCH',string.format('%+d ST',math.floor(tonumber(audio.pitch)or 0)),'arrclippitch:-','arrclippitch:+','PITCH')
   adj(2,'TUNE',string.format('%+d CT',math.floor(tonumber(audio.tune)or 0)),'arrcliptune:-','arrcliptune:+','TUNE')
   full(3,'arrclippitchmode','MODE / '..tostring(audio.pitchMode or'RESAMPLE'),'purple')
   full(4,'arrcliptemposync',audio.tempoSync and'TEMPO SYNC ON'or'TEMPO SYNC OFF',audio.tempoSync and'cyan'or'panel2')
  end
  -- Four actions fit even in the compact 152x205 inspector. Destructive
  -- single-clip delete has its own guarded confirmation and exclusive face.
  local footerY=y+h-(compact and 30 or(phone and 35 or 39))
  local footGap=3;local fw=(w-20-3*footGap)/4
  local actions={{'arrclipprevious','‹'},{'arrclipnext','›'},{'arrfocusedduplicate','DUP'},
    {'arraudioedit',compact and'EDIT'or'FULL'},{'arrclipdelete','DEL'}}
  fw=(w-20-4*footGap)/5
  for i,action in ipairs(actions)do
   button(action[1],action[2],x+10+(i-1)*(fw+footGap),footerY,fw,compact and 24 or(phone and 29 or 30),
    action[1]=='arrclipdelete'and'orange'or(action[1]=='arraudioedit'and'purple'or'panel2'))
  end
  -- A separate NEXT control is exposed as part of the timeline focus menu
  -- and keyboard/command route, so this footer remains finger-sized.
  return
 end
 if not tr then text("SELECT A SECTION / TRACK",x+10,y+38,phone and 9 or 12,"muted",w-20);button("addtrack","+ ADD TRACK",x+10,y+h-(phone and 37 or 42),w-20,phone and 29 or 32,"cyan");return end
 button("arrtrackprev","‹",x+10,y+(phone and 34 or 39),phone and 30 or 34,phone and 29 or 31);button("arrtracknext","›",x+w-(phone and 40 or 44),y+(phone and 34 or 39),phone and 30 or 34,phone and 29 or 31);button('arrtrackrename',tostring(tr.name or"RENAME TRACK"),x+(phone and 45 or 50),y+(phone and 34 or 39),w-(phone and 90 or 100),phone and 29 or 31,'panel2')
 if U.arrangeInlineTrackPanel(sc,tr,x,y,w,h,phone,compact)then return end
 local yy=y+(phone and 70 or 81);button("arrtrackmute",tr.mute and"MUTE ON"or"MUTE",x+10,yy,(w-25)/2,phone and 28 or 30,tr.mute and"orange"or"panel2");button("arrtracksolo",tr.solo and"SOLO ON"or"SOLO",x+15+(w-25)/2,yy,(w-25)/2,phone and 28 or 30,tr.solo and"green"or"panel2")
 yy=yy+(phone and 35 or 39);text("VOL",x+10,yy+7,phone and 9 or 11,"muted",32);button("arrtrackvol:-","−",x+45,yy,phone and 29 or 32,phone and 28 or 30);button("arrtracknumeric:VOLUME",string.format("%.2f",tonumber(tr.volume)or .82),x+(phone and 78 or 82),yy,w-(phone and 121 or 128),phone and 28 or 30,"panel2");button("arrtrackvol:+","+",x+w-(phone and 38 or 42),yy,phone and 28 or 32,phone and 28 or 30)
 if compact then
  local small=h<190
  yy=yy+(small and 28 or 35)
  local split=(w-25)/2
  if not small then
   button("arrtracksound",tr.type=="synth"and"INSTR"or"SOUND",x+10,yy,split,25,"cyan")
   button("arrtrackfx","FULL FX",x+15+split,yy,split,25,"purple")
   yy=yy+31
  end
  -- Compact inspectors cannot fit Sound, FX, Auto and Add Track together.
  -- Prioritize the two persistent editing panels; Add Track remains in the
  -- main Arrange timeline so these controls do not overlap or route falsely.
  button('arrfxinline','FX HERE',x+10,yy,split,22,'panel2')
  button('arrautoinline','AUTO HERE',x+15+split,yy,split,22,'panel2')
  return end
 yy=yy+(phone and 35 or 39);text("PAN",x+10,yy+7,phone and 9 or 11,"muted",32);button("arrtrackpan:-","−",x+45,yy,phone and 29 or 32,phone and 28 or 30);button("arrtracknumeric:PAN",string.format("%+.2f",tonumber(tr.pan)or 0),x+(phone and 78 or 82),yy,w-(phone and 121 or 128),phone and 28 or 30,"panel2");button("arrtrackpan:+","+",x+w-(phone and 38 or 42),yy,phone and 28 or 32,phone and 28 or 30)
 yy=yy+(phone and 37 or 42);button("arrtracksound",tr.type=="synth"and"INSTRUMENT"or"SOUND",x+10,yy,w-20,phone and 29 or 32,"cyan");yy=yy+(phone and 35 or 39)
 local fxW=(w-28)/3
 button("arrtrackfx","FULL FX",x+10,yy,fxW,phone and 29 or 32,"purple")
 button('arrfxinline','FX HERE',x+14+fxW,yy,fxW,phone and 29 or 32,'panel2')
 button('arrautoinline','AUTO HERE',x+18+2*fxW,yy,fxW,phone and 29 or 32,'cyan')
 local autoY=yy+(phone and 40 or 44)
 if autoY+(phone and 29 or 32)<y+h-(phone and 41 or 45)then
  local half=(w-25)/2
  button('arrautovol','AUTO VOL',x+10,autoY,half,phone and 27 or 29,'cyan')
  button('arrautopan','AUTO PAN',x+15+half,autoY,half,phone and 27 or 29,'cyan')
 end
 -- Pass953: fast track creation and safe duplication share the persistent
 -- Inspector footer; they never cover the FX/automation row above it.
 local footY=y+h-(phone and 36 or 39);local half=(w-25)/2
 button("addtrack","+ TRACK",x+10,footY,half,phone and 28 or 30,"green")
 button("arrtrackduplicate","DUP TRACK",x+15+half,footY,half,phone and 28 or 30,"panel2")
 sc.arrangeDuplicateTrackContext={project=sc.project,trackId=tr.id,serial=tonumber(sc.project._changeSerial)or 0}
end
-- Pass950: a true in-song mixer dock, sharing the original track objects.
-- Its column count and page are view-only; no second mixer model is created.
function U.arrangeDockMixer(sc,x,y,w,h,phone)
 local p=sc.project or{};local tracks=p.tracks or{}
 local columns=w<390 and 2 or(w<670 and 3 or 4)
 local first=tonumber(sc.arrangeDockMixerFirst)or 1
 first=math.max(1,math.min(#tracks>0 and (math.floor((#tracks-1)/columns)*columns+1)or 1,math.floor((first-1)/columns)*columns+1))
 sc.arrangeDockMixerCols=columns;sc.arrangeDockMixerFirst=first
 if #tracks==0 then text('ADD TRACKS TO MIX THE SONG HERE',x+10,y+43,11,'muted',w-20);return end
 local gap=5;local sw=(w-20-gap*(columns-1))/columns
 local top=y+(phone and 38 or 39);local room=h-(top-y)-5
 local linked=sc.arrangeDockMixPage=='LINK'
 if linked then
  if sc.arrangeDockLinkProject~=sc.project then sc.arrangeDockLinkProject=sc.project;sc.arrangeDockLinkSelected={}end
  local map=sc.arrangeDockLinkSelected or{}
  for i=first,math.min(#tracks,first+columns-1)do
   local tr=tracks[i];local xx=x+10+(i-first)*(sw+gap);local id=tostring(tr.id or'')
   button('arrdockmixselect:'..id,(map[id]and'● 'or'○ ')..tostring(tr.name or('TRACK '..i)):sub(1,sw<95 and 7 or 13),
    xx,top,sw,23,map[id]and'cyan'or'panel2')
   text(string.format('VOL %.2f / PAN %+.1f',tonumber(tr.volume)or .82,tonumber(tr.pan)or 0),
    xx+2,top+29,phone and 8 or 9,'muted',sw-4)
  end
  local count=0;for _,tr in ipairs(tracks)do if map[tr.id]then count=count+1 end end
  if h>=162 then text(count..' TRACKS LINKED / SELECT ACROSS PAGES',x+10,top+66,phone and 9 or 11,'cyan',w-20)end
  local actions={{'V−','arrdocklinkadjust:VOLUME:-'}, {'V+','arrdocklinkadjust:VOLUME:+'},
   {'P−','arrdocklinkadjust:PAN:-'}, {'P+','arrdocklinkadjust:PAN:+'},
   {'MUTE','arrdocklinkadjust:MUTE'}, {'SOLO','arrdocklinkadjust:SOLO'},
   {count==#tracks and'CLEAR'or'ALL','arrdocklinkall'}}
  local bw=(w-20-(#actions-1)*3)/#actions
  for j,q in ipairs(actions)do button(q[2],q[1],x+10+(j-1)*(bw+3),y+h-29,bw,24,
   j==7 and'cyan'or'panel2',count==0 and j~=7)end
  return
 end
 local buttonH=room<69 and 20 or 22;local rowStep=room<69 and 24 or 26
 for i=first,math.min(#tracks,first+columns-1)do
  local tr=tracks[i];local xx=x+10+(i-first)*(sw+gap);local selected=i==(sc.arrangeStudioTrackIndex or 1)
  local id=tostring(tr.id or'');local label=tostring(tr.name or('TRACK '..i)):sub(1,sw<95 and 9 or 16)
  button('arrdockmixselect:'..id,label,xx,top,sw,buttonH,selected and'cyan'or'panel2',false,selected)
  local vy=top+rowStep;local side=math.max(18,math.min(30,sw*.25));local valueW=math.max(22,sw-2*side-4)
  button('arrdockmixadjust:'..id..':VOLUME:-','−',xx,vy,side,buttonH,'panel2')
  button('arrdockmixnumeric:'..id..':VOLUME',string.format('%.2f',tonumber(tr.volume)or .82),xx+side+2,vy,valueW,buttonH,'panel2')
  button('arrdockmixadjust:'..id..':VOLUME:+','+',xx+sw-side,vy,side,buttonH,'panel2')
  if room>=78 then
   local ay=top+rowStep*2;local quarter=(sw-9)/4
   for j,row in ipairs({{'PAN:-','P−'},{'PAN:+','P+'},{'MUTE',tr.mute and'M ON'or'M'},{'SOLO',tr.solo and'S ON'or'S'}})do
    button('arrdockmixadjust:'..id..':'..row[1],row[2],xx+(j-1)*(quarter+3),ay,quarter,buttonH,
      row[1]=='MUTE'and tr.mute and'orange'or(row[1]=='SOLO'and tr.solo and'green'or'panel2'))
   end
  end
  if room>=121 then
   button('arrdockmixnumeric:'..id..':PAN','PAN '..string.format('%+.2f',tonumber(tr.pan)or 0),xx,top+rowStep*3,sw,buttonH,'panel2')
  end
  if room>=163 then
   local half=(sw-3)/2
   button('arrdockmixopen:'..id..':FX','FX',xx,top+rowStep*4,half,buttonH,'purple')
   button('arrdockmixopen:'..id..':AUTO','AUTO',xx+half+3,top+rowStep*4,half,buttonH,'cyan')
  end
  if room>=184 then
   local third=(sw-6)/3;local by=top+rowStep*5
   button('arrdockmixmove:'..id..':-','←',xx,by,third,buttonH,'panel2',i==1)
   button('arrdockmixmove:'..id..':+','→',xx+third+3,by,third,buttonH,'panel2',i==#tracks)
   button('arrdockmixarm:'..id,tr.arm and'ARM ON'or'ARM',xx+(third+3)*2,by,third,buttonH,tr.arm and'orange'or'panel2')
  end
 end
end
-- Pass951: snapshots are rendered as a true song-connected dock page.
function U.arrangeDockMixSnapshots(sc,x,y,w,h,phone)
 local rows=sc.project and sc.project.mixSnapshots or{}
 local idx=math.max(1,math.min(tonumber(sc.arrangeDockSnapIndex)or 1,math.max(1,#rows)))
 sc.arrangeDockSnapIndex=idx
 local q=rows[idx]
 local top=y+38
 if h>=185 then
  local visible=math.min(4,#rows)
  local first=math.max(1,math.min(idx,#rows-visible+1))
  for n=first,first+visible-1 do local snap=rows[n];local yy=top+(n-first)*31
   button('arrdocksnapselect:'..n,(idx==n and'● 'or'○ ')..tostring(snap.name or'MIX'),x+10,yy,w-20,26,
    idx==n and'cyan'or'panel2')
  end
  if #rows==0 then text('NO SAVED MIXES / CAPTURE TO CREATE A/B',x+12,top+16,phone and 10 or 12,'muted',w-24)end
 else
  button('arrdocksnapprev','‹',x+10,top,30,25,'panel2',#rows==0)
  text(q and(tostring(idx)..'/'..#rows..'  '..tostring(q.name))or'NO MIX SNAPSHOTS',x+47,top+5,phone and 9 or 12,
   q and'cyan'or'muted',w-96)
  button('arrdocksnapnext','›',x+w-40,top,30,25,'panel2',#rows==0)
 end
 local controls={{'arrdocksnapcapture','CAPTURE'}, {'arrdocksnapapply','APPLY'},
  {'arrdocksnapundo','UNDO'}, {'arrdocksnapdelete',sc.arrangeDockSnapConfirm and'CONFIRM'or'DELETE'}}
 local gap=4;local bw=(w-20-3*gap)/4;local by=y+h-32
 for i,a in ipairs(controls)do
  button(a[1],a[2],x+10+(i-1)*(bw+gap),by,bw,26,
   i==4 and'orange'or(i==1 and'purple'or'panel2'),(i==2 or i==4)and not q)
 end
end
-- Pass954: actual time-signature and tempo automation at the song level.
-- The ruler, points and selected time are all drawn from MusicMaker's project.
function U.arrangeDockTiming(sc,x,y,w,h,phone)
 local M=V.require('MusicMaker')
 local p=sc.project or{};local lane=sc.arrangeTimeLane=='METER'and'METER'or'TEMPO'
 local pts=lane=='TEMPO'and(p.tempoAutomation or{})or(p.meterAutomation or{})
 local idx=math.max(0,math.min(#pts,math.floor(tonumber(sc.arrangeTimePointIndex)or 0)))
 sc.arrangeTimePointIndex=idx
 local point=idx>0 and pts[idx]or nil
 local play=math.max(0,M.barAtSeconds(p,sc.transport and sc.transport:tell()or 0))
 local bar=point and point.bar or play
 local value=lane=='TEMPO'and M.bpmAtBar(p,bar)or M.meterAtBar(p,bar)
 sc.arrangeTimeDrawContext={project=p,lane=lane,index=idx,point=point,serial=tonumber(p._changeSerial)or 0}
 local countLabel=idx==0 and('PLAYHEAD / BAR '..string.format('%.2f',play+1))or
   ('POINT '..idx..'/'..#pts..' / BAR '..string.format('%.2f',bar+1))
 if h>=175 then text(countLabel,x+11,y+93,phone and 10 or 12,'cyan',w-22)end
 if h<128 then
  -- Compact landscape dock: two short rows, not three overlapping rows.
  -- Keep the essential timing actions visible without hiding the Arranger.
  local val=lane=='TEMPO'and string.format('%.1f',value)or tostring(value)
  local top=y+35;local gap=3;local names={{'arrtimepage:TEMPO','BPM'},
   {'arrtimepage:METER','METER'},{'arrtimeprev','‹'},{'arrtimenext','›'},
   {'arrtimeadjust:-','−'},{'arrtimevalue',val},{'arrtimeadjust:+','+'},
   {'arrtimeadd','+ HERE'}}
  local aw=(w-20-(#names-1)*gap)/#names
  for i,q in ipairs(names)do button(q[1],q[2],x+10+(i-1)*(aw+gap),top,aw,22,
   i==6 and'cyan'or'panel2',i>=3 and i<=4 and #pts==0)end
  if h>=90 then
   local by=y+h-25;local more={{'arrtimemove','MOVE'},
    {'arrtimedelete',sc.arrangeTimeDeletePending and'CONFIRM'or'DELETE'},
    {'arrtimemetro',p.metronome and p.metronome.enabled~=false and'METRO ON'or'METRO OFF'},
    {'arrtimesnap','SNAP '..tostring(p.projectSettings and p.projectSettings.quantize or'1/16')}}
   local bw=(w-20-3*gap)/4
   for i,q in ipairs(more)do button(q[1],q[2],x+10+(i-1)*(bw+gap),by,bw,21,
    i==2 and'orange'or'panel2',i<=2 and not point)end
  end
  return
 end
 local by=y+35;local gap=4;local width=(w-20-3*gap)/4
 local row={{'arrtimepage:TEMPO','BPM','TEMPO'},{'arrtimepage:METER','METER','METER'},
  {'arrtimeprev','‹','PREV'},{'arrtimenext','›','NEXT'}}
 for i,q in ipairs(row)do
  button(q[1],q[2],x+10+(i-1)*(width+gap),by,width,24,
   i<=2 and(lane==q[3]and'cyan'or'panel2')or'panel2',i>2 and #pts==0)
 end
 local valueY=by+28;local side=(w-28)/5
 button('arrtimeadjust:-','−',x+10,valueY,side,24,'panel2')
 button('arrtimevalue',lane=='TEMPO'and(string.format('%.2f BPM',value))or('METER '..value),
  x+14+side,valueY,side*3,24,'cyan')
 button('arrtimeadjust:+','+',x+18+side*4,valueY,side,24,'panel2')
 local footerY=y+h-29;local actions={
  {'arrtimeadd','+ HERE'}, {'arrtimemove','MOVE'},
  {'arrtimedelete',sc.arrangeTimeDeletePending and'CONFIRM'or'DELETE'},
  {'arrtimemetro',(p.metronome and p.metronome.enabled~=false)and'METRO ON'or'METRO OFF'},
  {'arrtimesnap','SNAP '..tostring(p.projectSettings and p.projectSettings.quantize or'1/16')}}
 local fw=(w-20-4*gap)/5
 for i,q in ipairs(actions)do
  button(q[1],q[2],x+10+(i-1)*(fw+gap),footerY,fw,24,
   i==3 and'orange'or(i==1 and'green'or'panel2'),(i==2 or i==3)and not point)
 end
 local graphY=h>=175 and(y+111)or(valueY+29);local gh=footerY-graphY-8
 if gh>=21 then
  local x0=x+15;local x1=x+w-15;local ww=x1-x0
  rect(x0,graphY,ww,gh,'shadow',3,'stroke')
  local maxBar=math.max(8,play+2)
  for _,q in ipairs(pts)do maxBar=math.max(maxBar,tonumber(q.bar)or 0)end
  maxBar=math.max(8,math.ceil(maxBar/4)*4)
  for q=0,math.min(32,math.floor(maxBar/4))do
   local bx=x0+(4*q)/maxBar*ww
   rect(bx,graphY,1,gh,'panel2')
  end
  local function heightFor(v)
   if lane=='TEMPO'then return graphY+gh-6-(math.max(40,math.min(260,v))-40)/220*(gh-12)end
   return graphY+(v=='3/4'and gh*.65 or (v=='6/8'and gh*.28 or gh*.48))
  end
  local prev=lane=='TEMPO'and(p.bpm or 128)or(p.meter or'4/4');local begin=0
  for i=1,#pts+1 do
   local q=pts[i];local stop=q and(math.max(0,tonumber(q.bar)or 0))or maxBar
   local ax=x0+math.min(begin,maxBar)/maxBar*ww;local bx=x0+math.min(stop,maxBar)/maxBar*ww
   if bx>ax then rect(ax,heightFor(prev),bx-ax,2,'cyan')end
   if q then prev=lane=='TEMPO'and q.bpm or q.meter;begin=stop end
  end
  local px0=x0+math.min(play,maxBar)/maxBar*ww
  rect(px0,graphY,2,gh,'orange')
  local pointFaces={}
  for i,q in ipairs(pts)do
   local bx=x0+math.min(math.max(0,q.bar or 0),maxBar)/maxBar*ww
   local yy=heightFor(lane=='TEMPO'and q.bpm or q.meter)
   local yy2=math.max(graphY+2,math.min(graphY+gh-22,yy-10))
   rect(bx-5,yy-5,10,10,i==idx and'orange'or'cyan',2,'stroke')
   local hx=math.max(x0,bx-10);local overlapping=false
   for _,v in ipairs(pointFaces)do
    if hx<v.x+v.w and v.x<hx+20 and yy2<v.y+v.h and v.y<yy2+20 then overlapping=true;break end
   end
   -- Dense tempo points can be almost coincident on a small screen. Keep
   -- visible marks but never stack ambiguous pointer faces: Prev/Next always
   -- selects every source point, including those too dense for direct tapping.
   if not overlapping then
    local face={id='arrtimepoint:'..i,x=hx,y=yy2,w=20,h=20,strictTouch=true}
    hits[#hits+1]=face;pointFaces[#pointFaces+1]=face
   end
  end
 end
end

-- Pass962: in-song authored intensity curve, evaluated with the same helper
-- used by World Tour. This is source-visible automation, NOT fake 3D optics.
function U.arrangeDockLightCurve962(sc,c,p,x,y,w,h)
 local M=V.require('MusicMaker')
 local shown=sc.arrangeDockLightRender
 if not(c and shown and shown.selectedId==c.id)then return end
 local points,why=M.LightCurve.copy(c.intensityKeys)
 if not points and c.intensityKeys~=nil then
  text('INVALID ENVELOPE / FULL EDIT',x+5,y+4,10,'orange',w-10)
  return
 end
 points=points or M.LightCurve.defaults()
 local index=math.max(1,math.min(#points,math.floor(tonumber(sc.arrangeDockLightKeyIndex)or 1)))
 sc.arrangeDockLightKeyIndex=index
 shown.keyIndex=index
 local key=points[index]
 local boxX,boxW=x+11,math.max(10,w-22)
 local boxY,boxH=y+3,math.max(8,h-6)
 -- Keep the true curve visible even when a native dock is only 24px high.
 for j=0,4 do
  local vx=boxX+boxW*j/4
  rect(vx,boxY,1,boxH,'panel3')
 end
 local ax,ay=nil,nil
 for j=0,48 do
  local phase=j/48
  local pyv=boxY+boxH*(1-M.LightCurve.evaluate(points,phase))
  local pxv=boxX+boxW*phase
  if ax then
   color('cyan');G.setLineWidth(math.max(1,s*1.25))
   G.line(px(ax),py(ay),px(pxv),py(pyv))
  end
  ax,ay=pxv,pyv
 end
 -- Actual song playhead marker: absolute seconds -> selected cue phase.
 if sc.transport and type(sc.transport.tell)=='function' then
  local ok,sec=pcall(sc.transport.tell,sc.transport)
  if ok and type(sec)=='number'and sec==sec and sec<math.huge and sec>-math.huge then
   local t0=M.secondsAtBar(p,tonumber(c.bar)or 0)
   local phase=(sec-t0)/math.max(.02,tonumber(c.duration)or .02)
   if phase>=0 and phase<=1 then
    rect(boxX+phase*boxW,boxY,2,boxH,'orange')
   end
  end
 end
 local used={}
 for i,pt in ipairs(points)do
  local vx=boxX+boxW*pt.at;local vy=boxY+boxH*(1-pt.value)
  rect(vx-3,vy-3,6,6,i==index and'orange'or'cyan',2,'stroke')
  local face={id='arrdocklightkey:'..i,
   x=math.max(x+1,math.min(x+w-21,vx-10)),
   y=math.max(y+1,math.min(y+h-21,vy-10)),w=20,h=20,strictTouch=true}
  local collision=false
  for _,q in ipairs(used)do
   if face.x<q.x+q.w and q.x<face.x+face.w and face.y<q.y+q.h and q.y<face.y+face.h then collision=true;break end
  end
  if not collision and h>=23 and w>=24 then
   hits[#hits+1]=face;used[#used+1]=face;shown.visibleKeys[i]=true
   shown.dragFaces[i]={x=boxX,y=boxY,w=boxW,h=boxH}
  end
 end
 -- The key navigation buttons provide an unambiguous path for dense points.
 -- This label reports actual normalized values, never a generated sample.
 if h>=42 then
  text(string.format('KEY %d/%d  %d%% TIME  %d%% DIM  %s',index,#points,
   math.floor(key.at*100+.5),math.floor(key.value*100+.5),key.curve or'LINEAR'),
   x+5,y+4,9,'text',math.max(10,w-10))
 end
 sc.arrangeDockLightCurveMetrics={painted=#points,visible=#used,selected=index,
  height=h,view='CURVE'}
end

-- Pass960: the song's lighting cues can be edited without opening the
-- separate Lightshow workspace. This is the SAME saved project, tempo map,
-- transport and stable cue IDs used by the full programmer; it is a source
-- score preview, not a claim of an in-game volumetric 3D camera preview.
function U.arrangeDockLight960(sc,x,y,w,h,phone)
 local M=V.require('MusicMaker')
 local p=sc.project
 local all=p and p.lightshow and p.lightshow.cues or{}
 if sc.arrangeDockLightProject~=p then
  -- Project changes must release the prior song's temporary editor split.
  if sc.arrangeDockLightSavedSplit~=nil then
   if sc.arrangeDockHeightStep==2 then sc.arrangeDockHeightStep=sc.arrangeDockLightSavedSplit end
   sc.arrangeDockLightSavedSplit=nil
  end
  sc.arrangeDockLightProject=p;sc.arrangeDockLightCueId=nil
  sc.arrangeDockLightView='SCORE';sc.arrangeDockLightKeyIndex=1
 end
 local c,idx=nil,0
 if sc.arrangeDockLightCueId then c,idx=M.lightCueById(p,sc.arrangeDockLightCueId)end
 if not c and #all>0 then
  idx=math.max(1,math.min(#all,tonumber(sc.lightCueIndex)or 1))
  c=all[idx];sc.arrangeDockLightCueId=c.id
 end
 local visible={}
 -- SCORE and CURVE are two views of the SAME cue in the same Arranger.
 -- Switching is view-only; never publish or mutate a separate automation copy.
 local curveView=sc.arrangeDockLightView=='CURVE'
 local actions={PREV=true,NEXT=true,ADD=true}
 local shown={project=p,serial=tonumber(p._changeSerial)or 0,
  mode='LIGHT',view=curveView and'CURVE'or'SCORE',selectedId=c and c.id,
  visible=visible,visibleKeys={},dragFaces={},actions=actions}
 sc.arrangeDockLightRender=shown
 local gap=4;local top=y+35;local small=phone and 9 or 11
 text(c and('CUE '..idx..'/'..#all..'  '..tostring(c.type or'LIGHT'):upper())or
  'NO LIGHT CUES',x+10,top+5,small,'text',math.max(48,w*.43))
 local navigX=x+w-math.min(228,w*.54);local cw=(x+w-10-navigX-2*gap)/3
 button('arrdocklight:PREV','‹ PREV',navigX,top,cw,24,'panel2',#all==0)
 button('arrdocklight:NEXT','NEXT ›',navigX+cw+gap,top,cw,24,'panel2',#all==0)
 button('arrdocklight:ADD','+ CUE',navigX+2*(cw+gap),top,cw,24,'green')
 local by=top+28
 local controls
 if curveView then
  controls={
   {'KEYPREV','KEY ‹','panel2'}, {'KEYNEXT','KEY ›','panel2'},
   {'KEYADD','+ KEY','green'}, {'KEYDEL','− KEY','panel2'},
   {'KEYDOWN','LEVEL −','panel2'}, {'KEYUP','LEVEL +','panel2'},
   {'KEYSHAPE','SHAPE','panel2'}, {'SCORE','CUES','orange'}}
 else
  controls={
   {'MUTE',c and(c.muted and'UNMUTE'or'MUTE')or'MUTE',c and c.muted and'orange'or'panel2'},
   {'PROTECT',c and(c.manualLock and'UNLOCK'or'PROTECT')or'PROTECT','panel2'},
   {'EARLIER','−¼ BAR','panel2'}, {'LATER','+¼ BAR','panel2'},
   {'DIMDOWN','DIM −','panel2'}, {'DIMUP','DIM +','panel2'},
   {'INSPECT',phone and'EDIT' or'CUE EDIT','cyan'},
   {'GRAPH','CURVE','panel2'}}
 end
 local bw=(w-20-(#controls-1)*gap)/#controls
 for i,q in ipairs(controls)do
  local invalid=not c
  if q[1]=='MUTE'and c and c.muted and c.orphanedFixtureId then invalid=true end
  button('arrdocklight:'..q[1],q[2],x+10+(i-1)*(bw+gap),by,bw,24,q[3],invalid)
  actions[q[1]]=true
 end
 local yScore=by+31
 if h>=180 and not(curveView and h<215) then
  local extras=curveView and {{'KEYLEFT','TIME −'},{'KEYRIGHT','TIME +'},{'KEYRESET','RESET CURVE'},{'KEYFULL','FULL EDIT'}}
   or {{'PLACE','MOVE TO PLAYHEAD'},{'JUMP','AUDITION FROM CUE'},
   {'DUPLICATE','DUP +1 BAR'},{'CURVE','FULL KEYFRAMES'},
   {'MOTION',phone and'AIM/COL'or'AIM/COLOR'}, {'WORLD','3D WORLD'}}
  local ew=(w-20-(#extras-1)*gap)/#extras
  for i,q in ipairs(extras)do
   button('arrdocklight:'..q[1],q[2],x+10+(i-1)*(ew+gap),yScore,ew,25,
    i==1 and'cyan'or'panel2',not c)
   actions[q[1]]=true
  end
  yScore=yScore+31
 end
 local graphH=math.max(0,y+h-yScore-8)
 -- Compact-landscape split can leave fewer than 18px below its controls.
 -- Buttons must still edit the rendered selected key; never create a UI
 -- control that rejects its own hit because the waveform is too small.
 if curveView and c then
  local keys=M.LightCurve.copy(c.intensityKeys)or M.LightCurve.defaults()
  shown.keyIndex=math.max(1,math.min(#keys,math.floor(tonumber(sc.arrangeDockLightKeyIndex)or 1)))
 end
 if graphH<18 then
  if curveView and graphH>=9 then
   U.arrangeDockLightCurve962(sc,c,p,x+10,yScore,w-20,graphH)
  end
  return
 end
 local barStart=math.max(0,tonumber(sc.arrangeViewStart)or 0)
 local span=math.max(2,math.min(256,tonumber(sc.arrangeViewBars)or 16))
 local rulerX=x+10;local rulerW=w-20
 rect(rulerX,yScore,rulerW,graphH,'shadow',3,'stroke')
 if curveView then
  -- This graph evaluates the same source curve used by World Tour. Unlike
  -- the cue score, it is interactive and read/write with source undo history.
  U.arrangeDockLightCurve962(sc,c,p,rulerX,yScore,rulerW,graphH)
  return
 end
 -- In the normal 1024x768 game viewport the shared dock may only have
 -- 24 px for this score. The original 15 px label displaced *all* beam bars
 -- outside the clipped score, making authored lighting appear completely blank.
 -- Use an actual compact waveform-like timeline lane in that case, not an
 -- invisible full-size score. This is still a SOURCE score, never fake 3D.
 local compactScore=graphH<38
 if compactScore then
  text('CUES / NOT 3D',rulerX+rulerW-104,yScore+2,8,'muted',98)
 else
  text('SONG CUE SCORE / NOT 3D',rulerX+6,yScore+3,9,'muted',math.min(160,rulerW*.36))
 end
 -- Keep an actual visible strip per cue even in 24px-tall song docks;
 -- overlapping event touch faces must remain disjoint.
 local laneTop=yScore+(compactScore and 3 or 15)
 local laneSpace=math.max(7,graphH-(compactScore and 6 or 19))
 local hitRects={};local painted=0
 for i,q in ipairs(all)do
  local b=tonumber(q.bar)or 0
  -- A 10s maximum cue at 260 BPM reaches less than 12 common-time bars.
  -- Cull far-away cues BEFORE conductor time integration per rendered frame.
  if b>=barStart-16 and b<barStart+span then
   local e=math.max(b,M.barAtSeconds(p,M.secondsAtBar(p,b)+math.max(.02,tonumber(q.duration)or .25)))
   if e>barStart then
   local bx=rulerX+math.max(0,(b-barStart)/span)*rulerW
   local ex=rulerX+math.min(1,(e-barStart)/span)*rulerW
   local ww=math.max(2,ex-bx)
   local bandH=compactScore and math.max(4,math.min(8,laneSpace/2))or math.max(2,laneSpace/4)
   local yy=laneTop+((i-1)%(compactScore and 2 or 3))*math.max(3,(laneSpace-4)/(compactScore and 2 or 3))
   local selected=c and q.id==c.id
   if yy+bandH<=yScore+graphH-1 then
    rect(bx,yy,ww,bandH,q.muted and'muted'or(selected and'orange'or'purple'),1)
    painted=painted+1
   end
   if ww>=20 and laneSpace>=24 and yy+math.max(20,bandH+4)<=yScore+graphH then
    -- Overlapping clips are drawn, but never given overlapping hit faces.
    local face={id='arrdocklightcue:'..q.id,x=bx,y=yy,w=ww,h=math.max(20,bandH+4),strictTouch=true}
    local overlap=false
    for _,v in ipairs(hitRects)do
     if face.x<v.x+v.w and v.x<face.x+face.w and face.y<v.y+v.h and v.y<face.y+face.h then overlap=true;break end
    end
    if not overlap then visible[q.id]=true;hits[#hits+1]=face;hitRects[#hitRects+1]=face end
   end
   end
  end
 end
 local play=M.barAtSeconds(p,sc.transport and sc.transport:tell() or 0)
 if play>=barStart and play<=barStart+span then
  rect(rulerX+(play-barStart)/span*rulerW,yScore+1,2,graphH-2,'orange')
 end
 sc.arrangeDockLightScoreMetrics={height=graphH,compact=compactScore,painted=painted}
end

function U.clipCaption(st,x,y,w,h)
 local tr=st.track
 local obj=st.audio or st.pattern or st.scene or tr
 local name=obj and (obj.name or obj.title) or 'Choose a clip'
 local size=math.min(36,h-4)
 if h<22 then text(name,x+9,y+2,11,'text',w-18);return end
 local art=math.min(w*.28,h*2.35)
 U.tile('town',x,y,art,h)
 U.pet(U.trackPet(tr,st.trackIndex or 1),x+art/2-size*.5,y+2,size)
 U.frame(x+art,y,w-art,h)
 text('›',x+art+9,y+(h-14)/2,13,'ink')
 text(name,x+art+25,y+(h-14)/2,12,'ink',w-art-37)
end
local function arrangeDock(sc,x,y,w,h,phone,fixedSplit)
 local st=sc.approvedArrangeStudio or{}
 if sc.arrangeDockOpen~=true and h<130 then st.dockOpen=false end
 premiumPanel(x,y,w,h,"green")
 local mix=sc.arrangeDockMode=='MIX'
 local timing=sc.arrangeDockMode=='TIME'
 local lighting=sc.arrangeDockMode=='LIGHT'
 local subpage=sc.arrangeDockMixPage or'TRACKS'
 local snapshots=mix and subpage=='SNAP'
 local count=#(sc.project and sc.project.tracks or{})
 local cols=w<390 and 2 or(w<670 and 3 or 4)
 local pages=math.max(1,math.ceil(count/cols))
 local page=math.floor((math.max(1,tonumber(sc.arrangeDockMixerFirst)or 1)-1)/cols)+1
 -- Header-left is a direct lighting-mode entry; the former title would
 -- overlap that touch face on compact landscape (and the mixer paging row).
 if w<260 then text('EDITOR DOCK',x+10,y+8,phone and 10 or 13,'text',100)end
 if mix and not snapshots and h>=48 then
  button('arrdockmixpageprev','‹',x+74,y+5,23,25,'panel2',page<=1)
  button('arrdockmixpagenext','›',x+102,y+5,23,25,'panel2',page>=pages)
 end
 if h<48 then
  button("arrstudiodock",st.dockOpen and"HIDE"or"OPEN",x+w-82,y+2,72,23,"panel2")
  if w>320 then U.clipCaption(st,x+4,y+1,w-93,h-2)end
  return
 end
 button("arrstudiodock",st.dockOpen and(phone and"HIDE"or"COLLAPSE")or"OPEN",x+w-(phone and 77 or 92),y+5,phone and 68 or 82,phone and 25 or 27,"panel2")
 if not st.dockOpen then
  if phone and w<390 and not(st.track or st.audio or st.pattern or st.scene)then
   text("SELECT A SECTION OR CLIP TO EDIT",x+10,y+16,10,"muted",w-93)
  else U.clipCaption(st,x+3,y+2,w-88,h-4)end
  return
 end
 -- One source-linked lighting page alongside EDIT / MIX / TEMPO.
 -- 56px face ends before x+74 mixer paging, and remains outside the
 -- right-hand collapse control on narrow and wide layouts.
 button('arrdockmode:LIGHT',lighting and'SHOW ON'or'LIGHT FX',x+10,y+5,56,25,lighting and'orange'or'panel2')
 if w>=260 then
  -- Pass956 repair: compact 360px arranger docks previously overlapped mixer
  -- paging arrow with the TEMPO hit target. Reclaim title gutter by shortening
  -- labels, never stack controls or silently give touch priority to one.
  local narrow=w<400
  local modeW=narrow and 45 or 52
  local xTime=narrow and (x+w-220)or(x+w-257)
  local xEdit=narrow and (x+w-172)or(x+w-202)
  local xMix=narrow and (x+w-124)or(x+w-147)
  if narrow and mix and xTime<x+128 then
   -- Preserve 23px minimum hit faces even in very narrow embedded docks.
   -- Paging remains at x+74/x+102; panels under 348px give mode priority.
   xTime=x+128;xEdit=xTime+47;xMix=xEdit+47;modeW=math.max(23,math.min(45,x+w-(phone and 77 or 92)-xMix-4))
  end
  button('arrdockmode:TIME',narrow and'BPM'or'TEMPO',xTime,y+5,modeW,25,timing and'cyan'or'panel2',false,timing)
  button('arrdockmode:EDIT',narrow and'EDIT'or'MIDI / EDIT',xEdit,y+5,modeW,25,(mix or timing)and'panel2'or'cyan',false,not mix and not timing)
  button('arrdockmode:MIX',not mix and'MIX'or(subpage=='TRACKS'and'LINK'or(subpage=='LINK'and'A/B'or'MIX')),
   xMix,y+5,modeW,25,mix and'cyan'or'panel2')
 end
 -- Pass952: editor / timeline vertical split is adjustable without changing
 -- the saved project. Keep buttons outside the mixer paging and mode targets.
 -- A viewport change to landscape/portrait hides desktop-only controls.
 if not fixedSplit and not phone and w>=540 and h>=90 then
  local step=math.max(-1,math.min(2,math.floor(tonumber(sc.arrangeDockHeightStep)or 0)))
  button('arrdockheight:-','SPLIT −',x+w-375,y+5,50,25,'panel2',step<=-1)
  button('arrdockheight:+','SPLIT +',x+w-320,y+5,50,25,'panel2',step>=2)
 end
 if timing then U.arrangeDockTiming(sc,x,y,w,h,phone);return end
 if lighting then U.arrangeDockLight960(sc,x,y,w,h,phone);return end
 if mix then
  if snapshots then U.arrangeDockMixSnapshots(sc,x,y,w,h,phone)
  else U.arrangeDockMixer(sc,x,y,w,h,phone)end
  return
 end
 if st.audio then local a=st.audio;text(tostring(a.name or"AUDIO CLIP"),x+10,y+(phone and 32 or 37),phone and 9 or 11,"cyan",w-(phone and 88 or 120));button("arraudioedit",phone and"EDIT"or"FULL EDIT",x+w-(phone and 78 or 105),y+(phone and 34 or 33),phone and 69 or 95,phone and 27 or 29,"purple")
  local gy=y+(phone and 66 or 71);local gh=math.max(24,h-(gy-y)-8);rect(x+10,gy,w-20,gh,"shadow",3,"stroke");local stp=math.max(0,math.min(1,tonumber(a.start)or 0));local fn=math.max(stp+.01,math.min(1,tonumber(a.finish)or 1));local sx=x+12+stp*(w-24);local sw=math.max(4,(fn-stp)*(w-24));rect(sx,gy+5,math.min(sw,x+w-12-sx),math.max(6,gh-10),"cyan",3,"stroke");text("SOURCE RANGE",x+15,gy+8,phone and 8 or 9,"text",90)
  local by=gy+gh-(phone and 24 or 27);local bw=(w-28)/4;button("arraudiopos:-","←",x+10,by,bw,phone and 21 or 24,"panel2");button("arraudiopos:+","→",x+12+bw,by,bw,phone and 21 or 24,"panel2");button("arraudiolen:-","LEN−",x+14+bw*2,by,bw,phone and 21 or 24,"panel2");button("arraudiolen:+","LEN+",x+16+bw*3,by,bw,phone and 21 or 24,"panel2");return end
 local tr,pat=st.track,st.pattern;if not(tr and pat)then text("SELECT A SECTION WITH EDITABLE MATERIAL",x+10,y+40,phone and 9 or 11,"muted",w-20);return end
 text(tostring(tr.name or"TRACK").."  /  "..tostring(pat.name or"PATTERN"),x+10,y+(phone and 32 or 37),phone and 9 or 11,"cyan",w-(phone and 88 or 120));button("arrdockedit",phone and"EDIT"or"FULL EDIT",x+w-(phone and 78 or 105),y+(phone and 34 or 33),phone and 69 or 95,phone and 27 or 29,"purple")
 local gy=y+(phone and 63 or 69);local gh=h-(gy-y)-7
 if tr.type=="sample"and #(pat.lanes or{})>0 then local lanes=pat.lanes or{};local show=math.min(phone and 2 or 4,#lanes);local labelW=phone and 43 or 62;local cells=phone and 8 or 16;local cellW=(w-labelW-14)/cells;local rowH=gh/show
  for li=1,show do local ln=lanes[li];local yy=gy+(li-1)*rowH;text(tostring(ln.name or("L"..li)),x+7,yy+math.max(1,rowH/2-5),phone and 8 or 9,"muted",labelW-8)
   for si=1,cells do local stp=ln.steps and ln.steps[si]or{};local xx=x+labelW+(si-1)*cellW;rect(xx,yy+2,math.max(3,cellW-2),math.max(5,rowH-4),stp.on and"purple"or"panel2",2,"stroke");hits[#hits+1]={id="arrdockstep:"..li..":"..si,x=xx,y=yy+2,w=math.max(3,cellW-2),h=math.max(5,rowH-4),strictTouch=true}end
  end
 elseif tr.type=="synth"then
  -- Pass949: song-connected MIDI dock. Its selected note is the original
  -- project note, not a preview-only copy. The standalone Piano Roll remains
  -- available for full zoom, batch operations and per-note expression.
  local rows=pat.notes or{};local selected=nil
  if sc.arrangeDockNoteContext and sc.arrangeDockNoteContext.project==sc.project and
     sc.arrangeDockNoteContext.trackId==tr.id and sc.arrangeDockNoteContext.patternId==pat.id then
   for _,n in ipairs(rows)do if n.id==sc.arrangeDockNoteId then selected=n;break end end
  end
  if not selected then for _,n in ipairs(rows)do
   if not selected or (n.start or 0)<(selected.start or 0) or
     ((n.start or 0)==(selected.start or 0) and (n.pitch or 0)<(selected.pitch or 0))then selected=n end
  end end
  local field=sc.arrangeDockNoteField or'PITCH'
  local key=field:lower()
  local number=selected and (tonumber(selected[key])or 0)or 0
  if field=='VELOCITY'then number=selected and (tonumber(selected.velocity)or 0)*100 or 0 end
  local label=selected and string.format('%.3g',number)or'--'
  local compact=h<115;local footY=y+h-(compact and 26 or 31)
  local sep=3;local bw=(w-20-6*sep)/7
  local controls={{'arrdocknoteprev','‹'},{'arrdocknotenext','›'},
    {'arrdocknotefield',field},{'arrdocknoteadjust:-','−'},
    {'arrdocknotevalue',label},{'arrdocknoteadjust:+','+'},
    {'arrdocknoteundo','UNDO'}}
  for i,q in ipairs(controls)do
   button(q[1],q[2],x+10+(i-1)*(bw+sep),footY,bw,compact and 22 or 26,
    i==5 and'cyan' or'panel2',not selected and i~=3)
  end
  if compact then
   text(selected and ('MIDI '..tostring(selected.pitch)..' / '..string.format('%.2f',selected.start or 0)..' BEATS')or
    'EMPTY MIDI PATTERN',x+10,y+55,phone and 9 or 11,selected and'cyan'or'muted',w-20)
  else
   local minP,maxP=48,72;for _,n in ipairs(rows)do
    minP=math.min(minP,tonumber(n.pitch)or 60);maxP=math.max(maxP,tonumber(n.pitch)or 60)
   end
   local spanP=math.max(12,maxP-minP+1);local maxBeat=math.max(4,(tonumber(pat.steps)or 16)/4)
   local top=gy+2;local plotH=math.max(9,footY-gy-8)
   rect(x+8,top,w-16,plotH,'shadow',2,'stroke')
   for _,n in ipairs(rows)do
    local nx=x+10+((tonumber(n.start)or 0)/maxBeat)*(w-20)
    local nw=math.max(3,((tonumber(n.length)or .25)/maxBeat)*(w-20))
    local py=(maxP-(tonumber(n.pitch)or 60))/spanP
    local ny=top+2+py*math.max(1,plotH-8)
    local cellH=math.max(3,math.min(12,plotH/spanP*2))
    local dw=math.max(2,math.min(nw,x+w-10-nx))
    rect(nx,ny,dw,cellH,selected and n.id==selected.id and'orange'or'purple',2)
    -- No tiny invisible buttons in the small dock. Next/Prev always remain
    -- accessible and reach overlapping notes in deterministic source order.
    if plotH>=35 and dw>=16 then
     hits[#hits+1]={id='arrdocknote:'..n.id,x=nx,y=ny,w=dw,h=math.min(plotH-2,math.max(12,cellH)),strictTouch=true}
    end
   end
   if #rows==0 then text('EMPTY MIDI • FULL EDIT ADDS NOTES',x+13,top+9,phone and 9 or 11,'muted',w-26)end
  end

 else text("EDITOR AVAILABLE IN FULL VIEW",x+12,gy+8,phone and 9 or 11,"muted",w-24)end
end
-- Pass263: The persistent Arrange canvas must not strand the legacy
-- section/marker edit commands behind an invisible advanced action list.
-- These buttons invoke the SAME actionRows callbacks as native controls.
local function arrangeEditPane(sc,x,y,w,h,phone)
 local labels=sc.approvedAdvancedRows or{}
 local rowH=phone and 28 or 30
 local step=rowH+5
 local count=math.max(2,math.min(8,math.floor((h-117)/step)))
 local pages=math.max(1,math.ceil(#labels/count))
 local page=math.max(1,math.min(pages,tonumber(sc.arrangeEditPage)or 1))
 button("arrangesongtime",((sc.project and sc.project.projectSettings or{}).arrangeSongTime and "SONG TIME" or "SECTIONS ONLY"),x+8,y+32,(w-24)*.6,26,"cyan")
 button("arrangeimpact","PREVIEW",x+16+(w-24)*.6,y+32,(w-24)*.4,26,"panel2")
 if sc.arrangeImpact then
  local view=sc.arrangeImpact
  text("SECTION B"..string.format("%.2f",view.bar).." / "..view.op,x+9,y+67,phone and 10 or 12,"cyan",w-18)
  local names={"DUPLICATE","MOVE","DELETE"};local slot=(w-24)/3
  for i,k in ipairs(names)do button("arrangeimpact:"..k,k=="DUPLICATE"and"COPY"or k,x+8+(i-1)*(slot+4),y+92,slot,26,view.op==k and "cyan"or"panel2")end
  local yy=y+127;local count=0
  for _,k in ipairs{"Lights","Markers","Tempo","Meter","Pattern regions","Audio clips","Automation"}do
   if type(view.counts)=="table" and view.counts[k]then
    text(k.."  "..view.counts[k],x+10,yy,phone and 10 or 12,"text",w-20);yy=yy+17;count=count+1
   end
  end
  if count==0 then text("SECTIONS ONLY",x+10,yy,12,"muted",w-20)end
  button("arrangeimpactclose","BACK TO EDIT",x+8,y+h-39,w-16,30,"cyan");return
 end
 if sc.arrangeEditConfirm then
  text("DELETE? THIS CHANGES THE SONG",x+9,y+79,phone and 9 or 11,"orange",w-18)
  text(sc.arrangeAffectedLanes or "Selected sections",x+9,y+107,phone and 8 or 10,"muted",w-18)
  button("arrsectionconfirm","CONFIRM DELETE",x+8,y+139,w-16,34,"orange")
  button("arrsectioncancel","CANCEL",x+8,y+180,w-16,34,"cyan")
  return
 end
 for slot=1,count do
  local i=(page-1)*count+slot;local label=labels[i]
  if label then
   button("arrsectionaction:"..i,tostring(i).."  "..tostring(label),x+8,y+64+(slot-1)*step,w-16,rowH,i==sc.row and"cyan"or"panel2")
  end
 end
 local bottom=y+h-40;local btnW=(w-26)/2
 -- Portrait's Edit drawer replaces the timeline. Retain the two global
 -- edit-mode controls inside the drawer instead of making users close it.
 -- Other layouts still own these controls in the live timeline toolbar.
 if sc.arrangePhonePanel=="EDIT" then
  local settings=sc.project and sc.project.projectSettings or{}
  button("arrangeripple","RIP "..(settings.arrangeRipple and"ON"or"OFF"),x+8,bottom-32,btnW,25,settings.arrangeRipple and"green"or"panel2")
  button("arrangenudge","STEP "..tostring(settings.arrangeNudge or 1),x+18+btnW,bottom-32,btnW,25,"panel2")
 end
 button("arrsectionpage:prev","‹ PREV",x+8,bottom,btnW,30,"panel2",page<=1)
 button("arrsectionpage:next","NEXT ›",x+18+btnW,bottom,btnW,30,"panel2",page>=pages)
end
local function arrangeRight(sc,x,y,w,h,phone)
 local panel=sc.arrangeRightPanel or"SOUNDS";local sounds=panel=="SOUNDS";local editing=panel=="EDIT";local st=sc.approvedArrangeStudio or{};premiumPanel(x,y,w,h,sounds and"cyan"or(editing and"orange"or"purple"))
 local tabW=(w-32)/3
 -- The landscape right rail is just 176 logical pixels wide. Abbreviate
 -- labels here rather than silently ellipsizing essential navigation.
 local compactLabels=w<205
 button("arrstudiosounds","SOUNDS",x+8,y+8,tabW,phone and 27 or 29,sounds and"cyan"or"panel2")
 button("arrstudiotools",compactLabels and"TOOL"or"TOOLS",x+12+tabW,y+8,tabW,phone and 27 or 29,(not sounds and not editing)and"purple"or"panel2")
 button("arrstudioedit","EDIT",x+16+tabW*2,y+8,tabW,phone and 27 or 29,editing and"orange"or"panel2")
 if editing then arrangeEditPane(sc,x,y,w,h,phone);return end
 if sounds then local rows=sc.approvedSampleRows or{};button("sample_cat_prev","‹",x+8,y+(phone and(h<300 and 39 or 43)or 49),phone and 28 or 31,phone and 27 or 29);control(nil,SAMPLE_CATEGORIES[sc.sampleCategoryIndex or 1]or"ALL",x+(phone and 40 or 44),y+(phone and(h<300 and 39 or 43)or 49),w-(phone and 80 or 88),phone and 27 or 29);button("sample_cat_next","›",x+w-(phone and 36 or 39),y+(phone and(h<300 and 39 or 43)or 49),phone and 28 or 31,phone and 27 or 29)
  local fy=y+(phone and(h<300 and 68 or 74)or 83);local searchW=math.max(58,w-(phone and 96 or 116));button("arrbrowsersearch",(sc.sampleQuery and sc.sampleQuery~="")and("Q: "..tostring(sc.sampleQuery):sub(1,phone and 7 or 12))or"SEARCH",x+8,fy,searchW,phone and 25 or 27,"panel2");button("arrbrowserview",tostring(sc.sampleView or"ALL"):sub(1,phone and 3 or 5),x+12+searchW,fy,phone and 38 or 48,phone and 25 or 27,"cyan");button("arrbrowserfavorite","FAV",x+w-(phone and 38 or 44),fy,phone and 30 or 36,phone and 25 or 27,"panel2")
  local compactBrowser=phone and h<300;local compactDesk=(not phone)and h<325;local shown=phone and(h>350 and 4 or 2)or 3;local first=U.sampleWindowFirst(sc,#rows,shown);local rowStart=phone and(compactBrowser and 94 or 105)or(compactDesk and 114 or 116);local rowGap=phone and(compactBrowser and 28 or 34)or(compactDesk and 32 or 43);local rowH=phone and(compactBrowser and 26 or 29)or(compactDesk and 28 or 38);for slot=1,shown do local i=first+slot-1;local q=rows[i];if q then local yy=y+rowStart+(slot-1)*rowGap;button("sample_select:"..i,tostring(q.title or q.path),x+8,yy,w-16,rowH,i==(sc.sampleIndex or 1)and"purple"or"panel2")end end
  if compactBrowser then
   local left=x+8;local half=(w-24)/2;local right=left+half+8;local by=y+h-54
   button("arraudition",sc.arrangeAutoAudition==false and"AUTO OFF"or"AUTO ON",left,by,half,23,sc.arrangeAutoAudition==false and"panel2"or"cyan")
   button("sample_preview","PREVIEW",right,by,half,23,nil,#rows==0)
   button("arrbrowseradd","ADD",left,by+27,half,23,"green",#rows==0)
   button("sampler","OPEN",right,by+27,half,23,"cyan")
   return
  end
  local footer=phone and 95 or 104;local audH=phone and 23 or 25;local actH=phone and 27 or 30;local openH=phone and 25 or 28;local by=y+h-footer;button("arraudition",sc.arrangeAutoAudition==false and(phone and"AUTO OFF"or"AUTO AUDITION OFF")or(phone and"AUTO ON"or"AUTO AUDITION ON"),x+8,by,w-16,audH,sc.arrangeAutoAudition==false and"panel2"or"cyan");by=by+audH+4;button("sample_preview","PREVIEW",x+8,by,(w-24)/2,actH,nil,#rows==0);button("arrbrowseradd",phone and"ADD"or"ADD TO SONG",x+16+(w-24)/2,by,(w-24)/2,actH,"green",#rows==0);button("sampler","OPEN BROWSER",x+8,by+actH+4,w-16,openH,"cyan")
 else
  -- Pass885: the previous 176 x 228 landscape tool rail attempted to paint
  -- SECTION, KEY/CHORD and AUTOMATION together. The last two rows overlapped
  -- each other and the bottom status strip, hiding entire button labels.
  -- Three explicitly titled pages preserve every existing action at legible
  -- widths without shrinking text to an unrecognizable one-letter control.
  local compactTools=phone and h<300
  if compactTools then
   local page=math.max(1,math.min(3,tonumber(sc.arrangeToolPage)or 1))
   local pages={"SECTION", "KEYS", "AUTO"}
   button("arrtoolpageprev","‹",x+8,y+42,30,25,"panel2",page==1)
   text(pages[page].."  "..page.."/3",x+43,y+49,10,"text",w-86)
   button("arrtoolpagenext","›",x+w-38,y+42,30,25,"panel2",page==3)
   local top=y+79
   if page==1 then
    text("SECTION / VARIATION",x+9,top,10,"muted",w-18)
    button("arrsectionunique","MAKE UNIQUE",x+8,top+18,w-16,28,"green",not st.section)
    button("arrvarstrength","STRENGTH: "..tostring(sc.arrangeVariationStrength or"LIGHT"),x+8,top+52,w-16,28,"panel2",not st.section)
    button("arrmakevariation","CREATE VARIATION",x+8,top+86,w-16,29,"purple",not st.section)
   elseif page==2 then
    text("KEY / SCALE / CHORD",x+9,top,10,"muted",w-18)
    local half=(w-24)/2
    button("arrkeyprev","‹ KEY",x+8,top+18,half,25,"panel2")
    button("arrkeynext","KEY: "..tostring((sc.project and sc.project.key)or"C").." ›",x+16+half,top+18,half,25,"cyan")
    button("arrscaleprev","‹ SCALE",x+8,top+49,half,25,"panel2")
    button("arrscalenext",tostring((sc.project and sc.project.scale)or"SCALE").." ›",x+16+half,top+49,half,25,"panel2")
    local locked=sc.project and sc.project.projectSettings and sc.project.projectSettings.scaleLock
    button("arrscalelock",locked and"LOCK ON"or"SCALE LOCK",x+8,top+80,half,28,locked and"green"or"panel2")
    button("arrchords","CHORDS",x+16+half,top+80,half,28,"purple")
   else
    text("AUTOMATION WRITING",x+9,top,10,"muted",w-18)
    local half=(w-24)/2
    button("arrautovol","WRITE VOLUME",x+8,top+18,w-16,29,"cyan",not st.track)
    button("arrautopan","WRITE PAN",x+8,top+53,w-16,29,"cyan",not st.track)
    button("arrautofull","FULL FX / AUTOMATION",x+8,top+88,w-16,29,"purple",not st.track)
   end
   return
  end
  local yy=y+(phone and 45 or 50);text("SECTION / VARIATION",x+10,yy,phone and 8 or 10,"muted",w-20);yy=yy+(compactTools and 12 or(phone and 14 or 18));local th=compactTools and 23 or(phone and 25 or 29)
  button("arrsectionunique",compactTools and"UNIQUE"or(phone and"UNIQUE HERE"or"MAKE SECTION UNIQUE"),x+8,yy,w-16,th,"green",not st.section);yy=yy+(compactTools and 26 or(phone and 29 or 34));button("arrvarstrength",compactTools and tostring(sc.arrangeVariationStrength or"LIGHT") or ("VAR "..tostring(sc.arrangeVariationStrength or"LIGHT")),x+8,yy,(w-24)/2,th,"panel2",not st.section);button("arrmakevariation",compactTools and"VARIATE"or(phone and"MAKE VAR"or"CREATE VARIATION"),x+16+(w-24)/2,yy,(w-24)/2,th,"purple",not st.section)
  yy=yy+(compactTools and 27 or(phone and 31 or 37));text("KEY / CHORD GUIDE",x+10,yy,phone and 8 or 10,"muted",w-20);yy=yy+(compactTools and 12 or(phone and 14 or 18));local kh=compactTools and 22 or(phone and 24 or 27);local kw=(w-24)/4;button("arrkeyprev","‹",x+8,yy,kw,kh,"panel2");button("arrkeynext",tostring((sc.project and sc.project.key)or"C"),x+10+kw,yy,kw,kh,"cyan");button("arrscalelock",(sc.project and sc.project.projectSettings and sc.project.projectSettings.scaleLock)and"LOCK ON"or"LOCK",x+12+kw*2,yy,kw,kh,"green");button("arrchords",compactTools and"CHORD"or"CHORDS",x+14+kw*3,yy,kw,kh,"purple")
  yy=yy+(compactTools and 25 or(phone and 30 or 35));local sw=(w-20)/2;button("arrscaleprev",compactTools and"SCALE"or"SCALE ‹",x+8,yy,sw,kh,"panel2");button("arrscalenext",tostring((sc.project and sc.project.scale)or"SCALE"):sub(1,phone and 12 or 18),x+12+sw,yy,sw,kh,"panel2")
  yy=yy+(compactTools and 27 or(phone and 32 or 38));text("AUTOMATION",x+10,yy,phone and 8 or 10,"muted",w-20);yy=yy+(compactTools and 12 or(phone and 14 or 18));button("arrautovol",phone and"VOL POINT"or"WRITE VOL",x+8,yy,(w-24)/2,th,"cyan",not st.track);button("arrautopan",phone and"PAN POINT"or"WRITE PAN",x+16+(w-24)/2,yy,(w-24)/2,th,"cyan",not st.track);yy=yy+(compactTools and 26 or(phone and 29 or 34));button("arrautofull",compactTools and"FX / AUTO"or"FULL FX / AUTOMATION",x+8,yy,w-16,th,"purple",not st.track)

 end
end
-- A compact source view. The painted lanes, project identities, source
-- command and return token are shared with the full arranger.
function U.trackView1173(sc)
 shell("Arrange",sc.project,true,sc)
 arrangeTimeline(sc,10,126,1180,384,false)
 button("kanto:tracks","All tools",168,131,119,29,"panel3")
 button("arrquicktrack","+ Track",294,131,103,29,"panel2")
 button("gridundo","Undo",406,131,88,29,"panel2",#(sc.project.undo or {})==0)
 button("gridredo","Redo",501,131,88,29,"panel2",#(sc.project.redo or {})==0)
 button("project_save","Save",599,131,88,29,"panel2")
 local st=sc.approvedArrangeStudio or {}
 local tr,pat=st.track,st.pattern
 local obj=st.audio or pat or tr
 local id=U.trackPet(tr,st.trackIndex)
 local ink=U.pigments[id]
 local name=tr and tr.name or 'Select a track'
 U.tile("town",11,513,226,99)
 U.pet(id,72,514,104,true)
 U.frame(10,613,228,54)
 text(name,23,631,14,'ink',133)
 button(st.audio and 'arraudioedit'or'arrdockedit','Edit ›',159,624,67,31,'red',not (st.audio or pat))
 rect(242,513,948,152,'panel',4,'stroke')
 text(st.kind or "Track",257,524,15,ink,102)
 text((obj and obj.name or 'No pattern selected'),363,524,15,'text',395)
 button('arrtrackfx','Track FX',950,518,106,29,'panel2',not tr)
 button('arrtracksound','Sound',1063,518,113,29,'panel2',not tr or st.audio~=nil)
 if pat and not st.audio then
  local first=302
  local low,high=48,71
  local notes=pat.notes or {}
  if #notes>0 then
   local mn,mx=127,0
   for i=1,math.min(40,#notes)do local n=tonumber(notes[i].pitch)or 60;mn=math.min(mn,n);mx=math.max(mx,n)end
   low,high=mn,mx
  end
  local count=16
  local lanes=pat.lanes or {}
  if #notes==0 and #lanes>0 then
   local rows=math.min(3,#lanes)
   for i=1,rows do text(lanes[i].name or tostring(i),249,554+(i-1)*103/rows,10,'muted',50) end
  else
   local function pitch(m)return ({"C","C#","D","Eb","E","F","F#","G","Ab","A","Bb","B"})[m%12+1]..(math.floor(m/12)-1) end
   text(pitch(high),255,555,12,'text',42)
   if low~=high then text(pitch(low),255,641,12,'text',42)end
  end
  rect(first,551,872,108,'shadow',2)
  for i=1,7 do rect(first,551+i*13.5,872,1,"panel",0)end
  local span=U.previewSpan1173(pat)
  local tick=math.max(1,math.ceil(span/16))
  for i=0,math.min(count,math.ceil(span/tick))-1 do
   rect(first+i*tick*872/span,551,1,108,i*tick%4==0 and "stroke"or "panel2",0)
  end
  U.patternTrace(pat,first+1,555,869,98,ink,true)
  hits[#hits+1]={id='arrdockedit',x=302,y=551,w=872,h=108,strictTouch=true}
 else
  text(st.audio and "Open the source clip to edit its waveform." or "Choose a track name to inspect its source here.",261,580,16,"muted",840)
 end
end

local function arrangementStudioDesktop(sc)
 if sc.project and sc.kantoTracks1173 and not sc.proArrangeFocus then return U.trackView1173(sc)end
 if U.fullHeightArrange(sc) then
  local footer=H==U.DESKTOP43_H and 42 or 3
  arrangeTimeline(sc,12,1,1176,H-footer-1,false,true)
  return
 end
 shell("ARRANGE / SONG",sc.project,false,sc)
 local pane=sc.proArrangePanel or (sc.arrangeFocusPanels and "ALL" or "CANVAS")
 -- Pass930: one adjustable inspector/browser width across all desktop layouts.
 -- It is view-only (never duplicates, resizes or edits the song/project).
 local panelOffset=math.max(-72,math.min(88,tonumber(sc.arrangePaneWidthDelta)or 0))
 local focus=sc.proArrangeFocus==true
 -- Focus is an independent *view*, not an edit to the project or a replacement
 -- for the four existing persistent panel layouts.
 if focus then
  arrangeTimeline(sc,39,216,1122,385,false)
  button("procanvasfocus","EXIT FOCUS",1020,175,141,29,"cyan")
  text("SONG CANVAS  /  EDIT CLIPS DIRECTLY",43,608,12,"muted",650)
  return
 end
 -- Focus is a true single-surface timeline: do not paint the separate
 -- scene launcher underneath its hit areas. It caused buttons to overlap
 -- the zoom, ripple and track navigation controls on desktop and landscape.
 arrangeSceneStrip(sc,39,208,1122,false)
 -- The timeline always remains visible when inspecting clips or browsing sounds.
 -- Pass952: adjustable vertical split. A smaller dock leaves more visible
 -- timeline lanes; a larger dock fits expressive edits, FX and full mix rows.
 -- Leave a >=149px timeline when expanded in any desktop panel mode.
 local rawStep=tonumber(sc.arrangeDockHeightStep)or 0
 local splitStep=math.max(-1,math.min(2,math.floor(rawStep)))
 sc.arrangeDockHeightStep=splitStep
 local heightShift=splitStep*30
 if pane=="INSPECT" or pane=="BROWSER" then
  local expanded=sc.arrangeDockOpen==true
  local tx,tw=39,1122
  if pane=="INSPECT" then
   local iw=math.max(160,math.min(320,232+panelOffset))
   arrangeInspector(sc,39,288,iw,311,false)
   tx=39+iw+9;tw=1122-iw-9
  else
   local bw=math.max(180,math.min(355,268+panelOffset))
   tw=1122-bw-9
   arrangeRight(sc,39+1122-bw,288,bw,311,false)
  end
  arrangeTimeline(sc,tx,288,tw,expanded and (209-heightShift) or 311,false)
  if expanded then arrangeDock(sc,tx,504-heightShift,tw,135+heightShift,false,true)
  else arrangeDock(sc,39,606,1122,33,false)end
 elseif pane=="ALL" then
  local expanded=sc.arrangeDockOpen==true
  local iw=math.max(152,math.min(294,206+panelOffset))
  local bw=math.max(182,math.min(352,264+panelOffset))
  local tx=39+iw+12;local tw=1122-iw-bw-24
  arrangeInspector(sc,39,288,iw,311,false)
  arrangeTimeline(sc,tx,288,tw,expanded and (209-heightShift) or 308,false)
  arrangeRight(sc,tx+tw+12,288,bw,311,false)
  arrangeDock(sc,tx,expanded and (504-heightShift) or 603,tw,expanded and (135+heightShift) or 36,false)
 else
  local expanded=sc.arrangeDockOpen==true
  arrangeTimeline(sc,39,288,1122,expanded and (210-heightShift) or 308,false)
  arrangeDock(sc,39,expanded and (508-heightShift) or 601,1122,expanded and (129+heightShift) or 37,false)
 end
 -- Four real workspace layouts. Panels are views, never duplicated project data.
 local menu={{"proarrcanvas","CANVAS","CANVAS"},{"proarrinspector","INSPECTOR","INSPECT"},
   {"proarrbrowser","BROWSER","BROWSER"},{"proarrall","ALL PANELS","ALL"}}
 for i,m in ipairs(menu)do
  local xx=674+(i-1)*126
  button(m[1],m[2],xx,175,119,28,pane==m[3]and"panel3"or"panel2",false,pane==m[3])
 end
 -- Song markers: direct add, previous/next navigation and bounded
 -- loop-between-markers controls. Keep every hit left of panel-width tools.
 local selectedMark=(sc.project and sc.project.markers or{})[sc.arrangeMarkerIndex or 1]
 local markN=#(sc.project and sc.project.markers or{})
 button('arrmarkprev','‹ MARK',39,175,55,28,'panel2',markN==0)
 button('arrmarknext','MARK ›',99,175,55,28,'panel2',markN==0)
 button('arrmarkadd','+ MARK',159,175,56,28,'cyan')
 button('arrmarkloop','LOOP',220,175,58,28,'panel2',markN<2 or not selectedMark)
 button("arrquicktrack","+ TRACK",288,175,100,28,"cyan")
 button("procanvasfocus","FOCUS",548,175,119,28,"panel2")
 if pane=="CANVAS"then button("kanto:tracks","Track view",397,175,143,28,"purple") end
 if pane~="CANVAS" then
  button("proarrnarrow","PANEL −",395,175,64,28,"panel2",panelOffset<=-72)
  button("proarrwiden","PANEL +",466,175,66,28,"panel2",panelOffset>=88)
 end
end
local function arrangementStudioPhone(sc)
 mobileHeader("SONG",sc,false)
 if sc.proArrangeFocus then
  arrangeTimeline(sc,14,108,332,498,true)
  button("arrphoneinspector","INSPECT",14,612,104,36,"panel2")
  button("arrphonebrowser","SOUNDS",126,612,103,36,"panel2")
  button("procanvasfocus","FULL VIEW",237,612,109,36,"cyan")
  mobileFooter(3)
  return
 end
 arrangeSceneStrip(sc,14,92,332,true)
 if sc.arrangePhonePanel=="INSPECTOR"then arrangeInspector(sc,14,164,332,438,true)
 elseif sc.arrangePhonePanel then arrangeRight(sc,14,164,332,438,true)
 else
  local expanded=sc.arrangeDockOpen==true
  -- No selected object: the dock becomes a compact one-tap inspector.
  -- Do not reserve a large empty strip instead of showing instrument lanes.
  arrangeTimeline(sc,14,151,332,expanded and 196 or 386,true)
  arrangeDock(sc,14,expanded and 358 or 543,332,expanded and 239 or 51,true)
 end
 local footW=78
 button("arrphoneinspector",sc.arrangePhonePanel=="INSPECTOR"and"CLOSE"or"INSPECT",14,612,footW,36,sc.arrangePhonePanel=="INSPECTOR"and"orange"or"panel2")
 button("arrphonebrowser",sc.arrangePhonePanel=="SOUNDS"and"CLOSE"or"SOUNDS",99,612,footW,36,sc.arrangePhonePanel=="SOUNDS"and"orange"or"cyan")
 button("arrphoneedit",sc.arrangePhonePanel=="EDIT"and"CLOSE"or"EDIT",184,612,footW,36,sc.arrangePhonePanel=="EDIT"and"orange"or"panel2")
 button("procanvasfocus","FOCUS",269,612,77,36,"cyan")
 mobileFooter(3)
end
local function advancedDesktop(sc)
 local view=U.desktopEditView(sc)
 if view and sc.approvedTab=='MELODY' then
  pianoProjectSummary(sc,5,0,1190,H-(view=='collapsed' and 42 or 2),false,view)
  return
 end
 if sc.approvedTab=="ARRANGE"then arrangementStudioDesktop(sc);return end
 shell(ADVANCED[sc.approvedTab]or"WORKSPACE",sc.project,false,sc)
 if sc.approvedTab=="FX"or sc.approvedTab=="LIGHTSHOW"then
  advancedProjectSummary(sc,39,162,1122,475,false)
 else
  advancedProjectSummary(sc,39,212,1122,425,false)
 end

end
local function advancedPhone(sc)
 if sc.approvedTab=="ARRANGE"then arrangementStudioPhone(sc);return end
 mobileHeader(ADVANCED[sc.approvedTab]or"WORKSPACE",sc,false)
 advancedProjectSummary(sc,14,111,332,540,true)
 mobileFooter(3)
end
-- Reusable loops are another page within the locked Project/Export chrome,
-- not a second DAW design. Pages share native pointer and touchscreen hitboxes.
local function loopLibrary(sc,phone)
 hits={}
 local x,y,w=phone and 16 or 165,phone and 91 or 166,phone and 328 or 872
 rect(x,y,w,phone and 545 or 473,"panel",9,"stroke")
 text("REUSABLE LOOPS",x+13,y+14,phone and 19 or 25,"text",w-22)
 text("EDITABLE PATTERNS + SCENES",x+13,y+49,phone and 12 or 15,"muted",w-22)
 button("loopmanage",sc.approvedLoopManage and "SAVE"or"MANAGE",x+w-(phone and 105 or 127),y+8,phone and 92 or 111,38)
 local rows=sc.approvedSavedLoops or{}
 local pages=math.max(1,math.ceil(#rows/5));local page=math.max(1,math.min(sc.approvedLoopPage or 1,pages))
 for slot=1,5 do
  local i=(page-1)*5+slot;local row=rows[i]
  if row then
   local yy=y+85+(slot-1)*(phone and 62 or 52)
   button("loopselect:"..i,(i==sc.approvedLoopIndex and "● "or "")..tostring(row.name).."  "..tostring(row.kind),x+14,yy,w-28,phone and 53 or 44,i==sc.approvedLoopIndex and"purple"or"panel2")
  end
 end
 local yy=y+(phone and 401 or 368)
 button("loopprev","‹",x+12,yy,51,phone and 35 or 30,nil,page<=1)
 text("PAGE "..page.."/"..pages,x+77,yy+6,phone and 13 or 15,"muted",w-140)
 button("loopnext","›",x+w-63,yy,51,phone and 35 or 30,nil,page>=pages)
 local by=y+(phone and 446 or 408)
 if phone then
  button(sc.approvedLoopManage and"looprename"or"loopsavepattern",sc.approvedLoopManage and"RENAME LOOP"or"SAVE PATTERN",x+12,by,145,34,"purple",sc.approvedLoopManage and #rows==0)
  button(sc.approvedLoopManage and"loopdelete"or"loopsavescene",sc.approvedLoopManage and(sc.approvedLoopDeleteConfirm and"CONFIRM DELETE"or"DELETE LOOP")or"SAVE SCENE",x+171,by,145,34,"purple",sc.approvedLoopManage and #rows==0)
  button("loopinsert","INSERT INTO SONG",x+12,by+42,190,35,nil,#rows==0)
  button("loopclose","CLOSE",x+215,by+42,101,35)
 else
  button(sc.approvedLoopManage and"looprename"or"loopsavepattern",sc.approvedLoopManage and"RENAME SELECTED"or"SAVE PATTERN",x+12,by,190,37,"purple",sc.approvedLoopManage and #rows==0)
  button(sc.approvedLoopManage and"loopdelete"or"loopsavescene",sc.approvedLoopManage and(sc.approvedLoopDeleteConfirm and"CONFIRM DELETE"or"DELETE SELECTED")or"SAVE SCENE",x+212,by,190,37,"purple",sc.approvedLoopManage and #rows==0)
  button("loopinsert","INSERT AT PLAYHEAD",x+415,by,245,37,nil,#rows==0)
  button("loopclose","CLOSE",x+w-133,by,119,37)
 end
end
-- Within the approved KORG workspace, never cover existing rotary controls
-- with imaginary state: the named sound is the actual saved synth patch.
local function synthPatchLibrary(sc,phone)
 hits={}
 local x,y,w=phone and 16 or 340,phone and 138 or 152,phone and 328 or 520
 rect(x,y,w,phone and 488 or 472,"panel",9,"stroke")
 text("MY KORG SOUNDS",x+13,y+15,phone and 18 or 23,"text",w-30)
 local rows=sc.approvedSynthPatchRows or{}
 local pages=math.max(1,math.ceil(#rows/5));local page=math.max(1,math.min(sc.approvedSynthPatchPage or 1,pages))
 for slot=1,5 do
  local idx=(page-1)*5+slot;local item=rows[idx]
  if item then button("synthpatchselect:"..idx,(idx==sc.approvedSynthPatchIndex and "● " or "")..tostring(item.name),x+13,y+65+(slot-1)*56,w-26,49,idx==sc.approvedSynthPatchIndex and"purple"or"panel2")end
 end
 local yy=y+354
 button("synthpatchprev","‹",x+13,yy,40,35,nil,page<=1)
 text("PAGE "..page.."/"..pages,x+62,yy+6,phone and 13 or 16,"muted",w-124)
 button("synthpatchnext","›",x+w-53,yy,40,35,nil,page>=pages)
 button("synthpatchload","LOAD SOUND",x+13,y+410,phone and 141 or 210,42,"purple",#rows==0)
 button("synthpatchclose","CLOSE",x+(phone and 166 or 242),y+410,phone and 148 or 265,42)
end
local SYNTH_DESIGN_FIELDS={"OSC1 WAVE","OSC1 SHAPE","OSC1 LEVEL","OSC1 OCT","OSC1 FINE","OSC2 WAVE","OSC2 SHAPE","OSC2 LEVEL","OSC2 OCT","OSC2 FINE","OSC INTERACTION","OSC INTERACT AMT","FM","FM INDEX","FM RATIO","FILTER TYPE","CUTOFF","RESONANCE","ATTACK","DECAY","SUSTAIN","RELEASE","MOD ENV ATTACK","MOD ENV DECAY","MOD ENV SUSTAIN","MOD ENV RELEASE","MOD ENV PITCH","MOD ENV AMP","MOD ENV OSC1 SHAPE","MOD ENV OSC2 SHAPE","MOD ENV FM","SUPERSAW","VOICES","DETUNE","SPREAD","LFO SHAPE","LFO RATE","LFO FILTER","LFO PITCH","LFO AMP","LFO PAN","LFO OSC1 SHAPE","LFO OSC2 SHAPE","LFO FM","LFO PHASE"}
-- PASS1058: The previous seven equal-sized lists cut FILTER/ADSR and OSC
-- design into arbitrary pages. Eight semantic sections keep every one of the
-- 45 existing edit IDs (and hence every actual DSP parameter) unchanged.
U.synthDesignGroups1058={
 {name='OSCILLATOR 1',fields={'OSC1 WAVE','OSC1 SHAPE','OSC1 LEVEL','OSC1 OCT','OSC1 FINE'}},
 {name='OSCILLATOR 2',fields={'OSC2 WAVE','OSC2 SHAPE','OSC2 LEVEL','OSC2 OCT','OSC2 FINE'}},
 {name='OSC INTERACTION + FM',fields={'OSC INTERACTION','OSC INTERACT AMT','FM','FM INDEX','FM RATIO'}},
 {name='FILTER + AMPLITUDE ADSR',fields={'FILTER TYPE','CUTOFF','RESONANCE','ATTACK','DECAY','SUSTAIN','RELEASE'}},
 {name='MOD ENVELOPE + PITCH',fields={'MOD ENV ATTACK','MOD ENV DECAY','MOD ENV SUSTAIN','MOD ENV RELEASE','MOD ENV PITCH','MOD ENV AMP','MOD ENV OSC1 SHAPE'}},
 {name='MOD ROUTES + SUPERSAW',fields={'MOD ENV OSC2 SHAPE','MOD ENV FM','SUPERSAW','VOICES','DETUNE','SPREAD'}},
 {name='LFO CORE',fields={'LFO SHAPE','LFO RATE','LFO FILTER','LFO PITCH','LFO AMP'}},
 {name='LFO ROUTING',fields={'LFO PAN','LFO OSC1 SHAPE','LFO OSC2 SHAPE','LFO FM','LFO PHASE'}},
}
local function synthDesignValue(sy,f)
 sy=sy or{};local o1,o2,fm,fl,ev,ss,lfo,me,it=sy.osc1 or{},sy.osc2 or{},sy.fm or{},sy.filter or{},sy.env or{},sy.supersaw or{},sy.lfo or{},sy.modEnv or{},sy.interaction or{}
 if f=="OSC1 WAVE"then return tostring(o1.wave or"saw")elseif f=="OSC1 SHAPE"then return string.format("%.2f",o1.wave=="pulse"and(o1.pulseWidth or.5)or(o1.wavetable or.5))elseif f=="OSC1 LEVEL"then return math.floor((tonumber(o1.level)or.8)*100+.5).."%"elseif f=="OSC1 OCT"then return tostring(o1.octave or 0)elseif f=="OSC1 FINE"then return string.format("%+d ct",math.floor(tonumber(o1.fine)or 0))
 elseif f=="OSC2 WAVE"then return tostring(o2.wave or"saw")elseif f=="OSC2 SHAPE"then return string.format("%.2f",o2.wave=="pulse"and(o2.pulseWidth or.5)or(o2.wavetable or.5))elseif f=="OSC2 LEVEL"then return math.floor((tonumber(o2.level)or.55)*100+.5).."%"elseif f=="OSC2 OCT"then return tostring(o2.octave or 0)elseif f=="OSC2 FINE"then return string.format("%+d ct",math.floor(tonumber(o2.fine)or 0))
 elseif f=="OSC INTERACTION"then return tostring(it.mode or"MIX")elseif f=="OSC INTERACT AMT"then return math.floor((tonumber(it.amount)or 0)*100+.5).."%"
 elseif f=="FM"then return fm.enabled and"ON"or"OFF"elseif f=="FM INDEX"then return string.format("%.2f",tonumber(fm.index)or 0)elseif f=="FM RATIO"then return string.format("%.3g:1",tonumber(fm.ratio)or 2)
 elseif f=="FILTER TYPE"then return tostring(fl.type or"lowpass")elseif f=="CUTOFF"then local hz=tonumber(fl.cutoff)or 9000;return hz>=1000 and string.format("%.1f kHz",hz/1000)or(math.floor(hz).." Hz")elseif f=="RESONANCE"then return math.floor((tonumber(fl.resonance)or 0)*100+.5).."%"
 elseif f=="ATTACK"then return string.format("%.3fs",tonumber(ev.attack)or 0)elseif f=="DECAY"then return string.format("%.3fs",tonumber(ev.decay)or 0)elseif f=="SUSTAIN"then return math.floor((tonumber(ev.sustain)or 0)*100+.5).."%"elseif f=="RELEASE"then return string.format("%.3fs",tonumber(ev.release)or 0)
 elseif f=="MOD ENV ATTACK"then return string.format("%.3fs",tonumber(me.attack)or 0)elseif f=="MOD ENV DECAY"then return string.format("%.3fs",tonumber(me.decay)or 0)elseif f=="MOD ENV SUSTAIN"then return math.floor((tonumber(me.sustain)or 0)*100+.5).."%"elseif f=="MOD ENV RELEASE"then return string.format("%.3fs",tonumber(me.release)or 0)elseif f=="MOD ENV PITCH"then return string.format("%+.0f%%",(tonumber(me.pitch)or 0)*100)elseif f=="MOD ENV AMP"then return string.format("%+.0f%%",(tonumber(me.amp)or 0)*100)elseif f=="MOD ENV OSC1 SHAPE"then return string.format("%+.0f%%",(tonumber(me.osc1)or 0)*100)elseif f=="MOD ENV OSC2 SHAPE"then return string.format("%+.0f%%",(tonumber(me.osc2)or 0)*100)elseif f=="MOD ENV FM"then return string.format("%+.0f%%",(tonumber(me.fm)or 0)*100)
 elseif f=="SUPERSAW"then return ss.enabled and"ON"or"OFF"elseif f=="VOICES"then return tostring(ss.voices or 7)elseif f=="DETUNE"then return tostring(ss.detune or 16).." ct"elseif f=="SPREAD"then return math.floor((tonumber(ss.spread)or 0)*100+.5).."%"
 elseif f=="LFO SHAPE"then return tostring(lfo.shape or"SINE")elseif f=="LFO RATE"then return string.format("%.2f Hz",tonumber(lfo.rate)or 1.5)elseif f=="LFO FILTER"then return math.floor((tonumber(lfo.filter)or 0)*100+.5).."%"elseif f=="LFO PITCH"then return string.format("%.3f",tonumber(lfo.pitch)or 0)elseif f=="LFO AMP"then return math.floor((tonumber(lfo.amp)or 0)*100+.5).."%" elseif f=="LFO PAN"then return math.floor((tonumber(lfo.pan)or 0)*100+.5).."%" elseif f=="LFO OSC1 SHAPE"then return math.floor((tonumber(lfo.osc1)or 0)*100+.5).."%" elseif f=="LFO OSC2 SHAPE"then return math.floor((tonumber(lfo.osc2)or 0)*100+.5).."%" elseif f=="LFO FM"then return math.floor((tonumber(lfo.fm)or 0)*100+.5).."%" elseif f=="LFO PHASE"then return math.floor((tonumber(lfo.phase)or 0)*360+.5).."°" end
 return "--"
end
local function synthDesignDialog(sc,phone)
 hits={};local square=not phone and H==U.DESKTOP43_H
 local x,y,w,h=phone and 12 or(square and 174 or 245),phone and 72 or(square and 84 or 92),phone and 336 or(square and 852 or 710),phone and 596 or(square and 571 or 548)
 rect(x,y,w,h,'panel',11,'stroke');text('SOUND DESIGN',x+16,y+14,phone and 20 or 25,'text',w-32)
 local gp=math.max(1,math.min(#U.synthDesignGroups1058,math.floor(tonumber(sc.approvedSynthDesignPage)or 1)))
 text(phone and 'OSC / FM / FILTER / ENVELOPES / LFO' or ('DEVICE PAGE / '..U.synthDesignGroups1058[gp].name),x+16,y+47,phone and 10 or 13,'muted',w-32)
 -- Pass915: seven desktop parameter rows leave a full gutter above page navigation.
 -- Eight rows collided with the Next-page arrow on OSC2 LEVEL.
 local sy=sc.approvedSynth or{};local pageSize=phone and 6 or 7
 local pages=phone and math.max(1,math.ceil(#SYNTH_DESIGN_FIELDS/pageSize)) or #U.synthDesignGroups1058
 local page=math.max(1,math.min(sc.approvedSynthDesignPage or 1,pages));sc.approvedSynthDesignPage=page
 local semantic=not phone and U.synthDesignGroups1058[page]
 local fields=semantic and semantic.fields or SYNTH_DESIGN_FIELDS
 local first=semantic and 1 or (page-1)*pageSize+1
 -- PASS1053: fit seven real patch controls in the left column. The right
 -- column is a LIVE-PATCH GRAPH (schematic, not a measured audio waveform).
 -- Portrait remains a single-column touch panel with unchanged hit IDs.
 for slot=1,pageSize do
  local f=fields[first+slot-1]
  if f then
   local yy=y+82+(slot-1)*(phone and 65 or 51)
   text(f,x+16,yy+9,phone and 11 or 12,'muted',phone and 102 or 148)
   button('synthdesignfield:'..f..':-','−',x+(phone and 125 or 166),yy,35,35)
   control(nil,synthDesignValue(sy,f),x+(phone and 166 or 208),yy,phone and 113 or 95,35)
   button('synthdesignfield:'..f..':+','+',phone and x+w-51 or x+309,yy,35,35)
  end
 end
 if not phone then
  local gx,gy,gw,gh=x+369,y+78,w-386,338
  rect(gx,gy,gw,gh,'panel2',6,'stroke')
  text('LIVE SYNTH • DRAG ADSR NODES',gx+11,gy+9,12,'cyan',gw-20)
  text('SCHEMATIC • NOT RENDERED AUDIO',gx+11,gy+29,10,'muted',gw-20)
  local a=(semantic and semantic.name=='OSCILLATOR 2')and(sy.osc2 or{})or(sy.osc1 or{})
  local wave=tostring(a.wave or'saw'):lower()
  local oscLabel=semantic and semantic.name=='OSCILLATOR 2'and'OSC2 'or'OSC1 '
  local ox,oy,ow,oh=gx+14,gy+62,gw-28,87
  rect(ox,oy,ow,oh,'panel3',3)
  text(oscLabel..wave:upper(),ox+5,oy+4,10,'text',ow-8)
  rect(ox,oy+oh*.5,ow,1,'stroke')
  color('cyan')
  local wavePts={}
  for i=0,64 do
   local phase=(i/64*3.9)%1
   local v
   if wave=='sine' then v=math.sin(phase*2*math.pi)
   elseif wave=='triangle' then v=1-4*math.abs(phase-.5)
   elseif wave=='pulse' or wave=='square' then v=phase<(tonumber(a.pulseWidth)or.5)and 1 or -1
   else v=2*phase-1 end
   wavePts[#wavePts+1]=px(ox+i*ow/64)
   wavePts[#wavePts+1]=py(oy+oh*.55-v*oh*.3)
  end
  if G.line then G.line(wavePts)end
  local modEnv=semantic and(semantic.name=='MOD ENVELOPE + PITCH'or semantic.name=='MOD ROUTES + SUPERSAW')
  local e=modEnv and(sy.modEnv or{})or(sy.env or{})
  local attack=math.max(.001,tonumber(e.attack)or .05)
  local decay=math.max(.001,tonumber(e.decay)or .25)
  local sustain=math.max(0,math.min(1,tonumber(e.sustain)or .6))
  local release=math.max(.001,tonumber(e.release)or .3)
  local base=attack+decay+release
  local hold=math.max(.15,base*.3)
  local full=base+hold
  local ex,ey,ew,eh=gx+14,gy+177,gw-28,113
  rect(ex,ey,ew,eh,'panel3',3)
  text(modEnv and'MODULATION / ADSR'or'AMPLITUDE / ADSR',ex+5,ey+5,10,'text',ew-10)
  for step=1,3 do rect(ex,ey+23+step*(eh-33)/4,ew,1,'stroke')end
  local function envX(t)return px(ex+ew*t/full)end
  local function envY(v)return py(ey+eh-10-(eh-37)*v)end
  local peaks={{0,0},{attack,1},{attack+decay,sustain},{attack+decay+hold,sustain},{full,0}}
  color('green')
  if G.line then for i=2,#peaks do G.line(envX(peaks[i-1][1]),envY(peaks[i-1][2]),envX(peaks[i][1]),envY(peaks[i][2]))end end
  -- Pass1059: Four source-backed envelope gestures. The waveform remains a
  -- truthful schematic, never a fake measured DSP/waveform response. Unique
  -- readout hitfaces remain usable when short attack/decay knots overlap.
  local bank=modEnv and'mod'or'amp'
  local points={
   {'attack',attack,1}, {'decay',attack+decay,sustain},
   {'sustain',attack+decay+hold,sustain},
   {'release',attack+decay+hold+release*.52,sustain*.48},
  }
  for _,q in ipairs(points)do
   local hx=ex+ew*q[2]/full;local hy=ey+eh-10-(eh-37)*q[3]
   color('cyan');G.circle('fill',px(hx),py(hy),math.max(3,s*3.8))
   color('white');G.circle('line',px(hx),py(hy),math.max(4,s*5))
   hits[#hits+1]={id='synthenv429:'..bank..':'..q[1],x=hx-9,y=hy-9,w=18,h=18,strictTouch=true}
  end
  local readouts={
   {'attack','A '..synthDesignValue(sy,modEnv and'MOD ENV ATTACK'or'ATTACK'),0,0},
   {'decay','D '..synthDesignValue(sy,modEnv and'MOD ENV DECAY'or'DECAY'),.51,0},
   {'sustain','S '..synthDesignValue(sy,modEnv and'MOD ENV SUSTAIN'or'SUSTAIN'),0,21},
   {'release','R '..synthDesignValue(sy,modEnv and'MOD ENV RELEASE'or'RELEASE'),.51,21},
  }
  for _,r in ipairs(readouts)do
   local hx=gx+10+math.floor((gw-20)*r[3]);local hy=gy+298+r[4]
   local rw=math.floor((gw-22)*.48)
   rect(hx,hy,rw,19,'panel3',3)
   text(r[2],hx+5,hy+3,10,'cyan',rw-8)
   hits[#hits+1]={id='synthenv429:'..bank..':'..r[1],x=hx,y=hy,w=rw,h=19,strictTouch=true}
  end
 end
 if square then
  -- Pass1062: direct, explicit source banks; no hidden 7-page paging to get
  -- from amplitude to modulation. Route only; both retain real DSP controls.
  button('synthdesignbank430:amp','AMP / ADSR',x+16,y+h-134,(w-46)/2,33,page==4 and'cyan'or'panel2')
  button('synthdesignbank430:mod','MOD / ADSR',x+30+(w-46)/2,y+h-134,(w-46)/2,33,page==5 and'cyan'or'panel2')
 end
 local py=y+h-92;button("synthdesignprev","‹",x+16,py,43,35,nil,page<=1);text("PAGE "..page.."/"..pages,x+71,py+7,13,"muted",w-142);button("synthdesignnext","›",x+w-59,py,43,35,nil,page>=pages)
 button("synthdesigninit","INIT PATCH",x+16,y+h-47,phone and 128 or 190,35,"panel2");button("synthdesignclose","CLOSE",x+(phone and 156 or 218),y+h-47,phone and 164 or(w-234),35,"purple")
end
local function padToolsDialog(sc,phone)
 hits={};local x,y,w,h=phone and 12 or 265,phone and 72 or 105,phone and 336 or 670,phone and 596 or 520
 rect(x,y,w,h,"panel",11,"stroke");text("PAD TOOLS",x+16,y+14,phone and 20 or 25,"text",w-32)
 local ptw=(w-48)/3;button("padtooltab:PAD","PAD",x+16,y+52,ptw,36,(sc.approvedPadToolPage or"PAD")=="PAD"and"purple"or"panel2")
 button("padtooltab:TONE","TONE",x+20+ptw,y+52,ptw,36,(sc.approvedPadToolPage or"PAD")=="TONE"and"purple"or"panel2")
 button("padtooltab:KITS","KITS",x+24+ptw*2,y+52,ptw,36,(sc.approvedPadToolPage or"PAD")=="KITS"and"purple"or"panel2")
 if (sc.approvedPadToolPage or"PAD")=="TONE"then
  local st=sc.approvedPadToolState or{};text("PAD "..string.format("%02d",tonumber(st.pad)or 1).." / SAMPLER TONE",x+17,y+105,phone and 13 or 16,"cyan",w-34)
  local fields={{"FILTER","Low-pass",string.format("%d Hz",tonumber(st.filterCutoff)or 18000)},{"ATTACK","Attack",string.format("%.2fs",tonumber(st.attack)or 0)},{"DECAY","Decay",string.format("%.2fs",tonumber(st.decay)or 0)},{"SUSTAIN","Sustain",string.format("%d%%",(tonumber(st.sustain)or 1)*100)},{"RELEASE","Release",string.format("%.2fs",tonumber(st.release)or 0)},{"VELOCITY","Velocity",string.format("%d%%",(tonumber(st.velocitySensitivity)or 1)*100)}}
  local function toneRow(q,ry)local rw=w-32;text(q[2],x+16,ry+9,phone and 12 or 14,"muted",rw*.34);button("padtooladjust:"..q[1]..":-","−",x+16+rw*.42,ry,34,34);control(nil,q[3],x+16+rw*.42+39,ry,rw*.35,34);button("padtooladjust:"..q[1]..":".."+","+",x+w-50,ry,34,34)end
  for i,q in ipairs(fields)do toneRow(q,y+148+(i-1)*(phone and 52 or 48))end
  text("Filter + ADSR are non-destructive and render into export.",x+16,y+(phone and 474 or 444),phone and 10 or 12,"muted",w-32)
  button("padtoolclose","CLOSE",x+16,phone and(y+541)or(y+472),w-32,38)
 elseif (sc.approvedPadToolPage or"PAD")=="KITS"then
  local rows=sc.approvedKitRows or{};local pages=math.max(1,math.ceil(#rows/5));local page=math.max(1,math.min(sc.approvedKitPage or 1,pages));sc.approvedKitPage=page
  text("SAVED DRUM KITS",x+17,y+105,phone and 13 or 16,"muted")
  for slot=1,5 do local idx=(page-1)*5+slot;local kit=rows[idx];if kit then button("kitselect:"..idx,(idx==(sc.approvedKitIndex or 1)and"● "or"")..tostring(kit.name),x+16,y+132+(slot-1)*(phone and 53 or 48),w-32,phone and 45 or 40,idx==(sc.approvedKitIndex or 1)and"purple"or"panel2")end end
  local py=y+(phone and 411 or 382);button("kitprev","‹",x+16,py,42,34,nil,page<=1);text("PAGE "..page.."/"..pages,x+69,py+7,13,"muted",w-138);button("kitnext","›",x+w-58,py,42,34,nil,page>=pages)
  if phone then button("kitsave","SAVE CURRENT",x+16,py+47,145,38,"purple");button("kitload","LOAD",x+175,py+47,145,38,nil,#rows==0);button("kitdelete",sc.approvedKitDeleteConfirm and"CONFIRM DELETE"or"DELETE",x+16,py+94,145,38,nil,#rows==0);button("kitreset","RESET BANK",x+175,py+94,145,38);button("padtoolclose","CLOSE",x+16,py+141,w-32,38)
  else button("kitsave","SAVE CURRENT KIT",x+16,py+48,183,40,"purple");button("kitload","LOAD SELECTED",x+211,py+48,183,40,nil,#rows==0);button("kitdelete",sc.approvedKitDeleteConfirm and"CONFIRM DELETE"or"DELETE SELECTED",x+406,py+48,183,40,nil,#rows==0);button("kitreset","RESET BANK DEFAULTS",x+16,py+98,272,40);button("padtoolclose","CLOSE",x+w-206,py+98,190,40)end
 else
  local st=sc.approvedPadToolState or{};text("PAD "..string.format("%02d",tonumber(st.pad)or 1).." / BANK "..tostring(st.bank or"A"),x+17,y+104,phone and 13 or 16,"cyan",w-34);text(tostring(st.name or"EMPTY"),x+17,y+128,phone and 13 or 17,"text",w-34)
  local fields={{"PITCH","Pitch",string.format("%+d st",tonumber(st.pitch)or 0)},{"TUNE","Fine Tune",string.format("%+d ct",tonumber(st.tune)or 0)},{"START","Start",string.format("%d%%",(tonumber(st.start)or 0)*100)},{"END","End",string.format("%d%%",(tonumber(st.finish)or 1)*100)},{"FADE_IN","Fade In",string.format("%.2fs",tonumber(st.fadeIn)or 0)},{"FADE_OUT","Fade Out",string.format("%.2fs",tonumber(st.fadeOut)or 0)},{"MODE","Mode",tostring(st.mode or"ONE SHOT")},{"CHOKE","Choke",tostring(st.choke or"NONE")},{"MUTE","Mute",st.mute and"ON"or"OFF"},{"SOLO","Solo",st.solo and"ON"or"OFF"}}
  local function row(q,rx,ry,rw)
   text(q[2],rx,ry+9,phone and 12 or 14,"muted",rw*.36);if q[1]=="MUTE"or q[1]=="SOLO"then button("padtooltoggle:"..q[1],q[3],rx+rw*.58,ry,rw*.42,34,(q[3]=="ON")and"purple"or"panel2")else button("padtooladjust:"..q[1]..":-","−",rx+rw*.43,ry,34,34);control(nil,q[3],rx+rw*.43+39,ry,rw*.33,34);button("padtooladjust:"..q[1]..":+","+",rx+rw-34,ry,34,34)end
  end
  if phone then local page=math.max(1,math.min(sc.approvedPadToolFieldPage or 1,2));sc.approvedPadToolFieldPage=page;local first=(page-1)*5+1;for slot=1,5 do row(fields[first+slot-1],x+16,y+165+(slot-1)*55,w-32)end;button("padfieldprev","‹",x+16,y+448,44,34,nil,page==1);text("CONTROLS "..page.."/2",x+76,y+456,13,"muted",120);button("padfieldnext","›",x+w-60,y+448,44,34,nil,page==2);button("padreplace","REPLACE SOUND",x+16,y+494,145,38,"purple");button("padcapture","CAPTURE LAST",x+175,y+494,145,38,"cyan");button("padtooltab:KITS","KIT LIBRARY",x+16,y+541,145,38);button("padtoolclose","CLOSE",x+175,y+541,145,38)
  else for i=1,10 do local col=(i-1)%2;local rown=math.floor((i-1)/2);row(fields[i],x+16+col*(w/2),y+166+rown*53,w/2-25)end;button("padreplace","REPLACE SOUND",x+16,y+440,180,42,"purple");button("padcapture","CAPTURE LAST PLAY",x+206,y+440,180,42,"cyan");button("padtooltab:KITS","KIT LIBRARY",x+396,y+440,130,42);button("padtoolclose","CLOSE",x+w-128,y+440,112,42)end
 end
end
local function pianoToolsDialog(sc,phone,landscape)
 hits={};local x,y,w,h=phone and 12 or 245,phone and 72 or 104,phone and 336 or 710,phone and 596 or 526
 rect(x,y,w,h,"panel",11,"stroke");text("PIANO TOOLS",x+16,y+14,phone and 20 or 25,"text",w-32)
 local page=sc.approvedPianoToolPage or"HARMONY";local noteNames={"C","C#","D","Eb","E","F","F#","G","Ab","A","Bb","B"};local function noteName(v)local n=math.floor(tonumber(v)or 60);return noteNames[(n%12)+1]or"C"end
 local shortLabels=phone or landscape
 local tw=(w-72)/6;local heads={{'NOTES',shortLabels and'NOTES'or'NOTE INSPECT'},{'HARMONY',shortLabels and'CHORD'or'CHORD TRACK'},{'CHORDS',shortLabels and'PADS'or'CHORD PADS'},{'TRANSFORM',shortLabels and'EDIT'or'TRANSFORM'},{'EXPRESSION',shortLabels and'EXPR'or'EXPRESSION'},{'TIMING','TIMING'}}
 for i,q in ipairs(heads)do button('pianotooltab:'..q[1],q[2],x+16+(i-1)*(tw+8),y+52,tw,36,page==q[1]and'purple'or'panel2')end
 if page=='NOTES' then
  local tr=nil;for _,t in ipairs(sc.project and sc.project.tracks or{})do if t.id==sc.melodyTrackId then tr=t;break end end
  local pat=nil;for _,q in ipairs(tr and tr.patterns or{})do if q.id==sc.melodyPatternId then pat=q;break end end
  local sel=sc.melodySelected or{};local selected={}
  for _,n in ipairs(pat and pat.notes or{})do if sel[n.id]then selected[#selected+1]=n end end
  local count=#selected;local total=#(pat and pat.notes or{})
  local sub=sc.pianoNoteSubPage or'VALUES'
  text('SELECTED '..count..' / '..total..' NOTES  •  MIDI PATTERN',x+17,y+102,phone and 11 or 14,'cyan',w-34)
  local bw=(w-40)/3
  for i,q in ipairs{{'VALUES','VALUES'},{'OPERATIONS',phone and 'TOOLS' or 'BATCH TOOLS'},{'EXPRESSION',phone and 'EXPR' or 'EXPRESSION'}}do
   button('pianonotespage:'..q[1],q[2],x+16+(i-1)*(bw+4),y+127,bw,34,sub==q[1]and'purple'or'panel2')
  end
  local function value(field)
   local v=nil;for _,n in ipairs(selected)do local a=field=='START'and (n.start or 0) or field=='LENGTH'and (n.length or .25) or field=='PITCH'and (n.pitch or 60) or (n.velocity or .8)
    if not v or ((field=='START'or field=='PITCH')and a<v)then v=a end end
   return v
  end
  if sub=='VALUES' then
   text('Grouped start/pitch preserve spacing and chord intervals.',x+17,y+168,phone and 9 or 12,'muted',w-34)
   local fields={{'START','START BEAT'},{'LENGTH','LENGTH (BEATS)'},{'PITCH','LOWEST MIDI'},{'VELOCITY','VELOCITY %'}}
   for i,q in ipairs(fields)do
    local key=q[1];local v=value(key);local display='--'
    if v then display=(key=='PITCH')and tostring(v) or (key=='VELOCITY')and string.format('%.1f',v*100) or string.format('%.3f',v) end
    local ry=y+192+(i-1)*(phone and 59 or 57)
    text(q[2],x+16,ry+8,phone and 10 or 13,'muted',phone and 81 or 160)
    local a=x+(phone and 101 or 194)
    button('pianonoteadjust:'..key..':-','−',a,ry,phone and 35 or 44,35,nil,count==0)
    button('pianonotevalue:'..key,display,a+(phone and 41 or 52),ry,phone and 113 or 252,35,'panel2',count==0)
    button('pianonoteadjust:'..key..':+','+',x+w-(phone and 53 or 65),ry,phone and 37 or 46,35,nil,count==0)
   end
   local cy=y+(phone and 449 or 438);local gap=8;local sw=(w-32-2*gap)/3
   button('pianonoteselect:ALL','SELECT ALL',x+16,cy,sw,36,'panel2',total==0)
   button('pianonoteselect:CLEAR','CLEAR',x+16+sw+gap,cy,sw,36,'panel2',count==0)
   button('pianonoteselect:NEXT','NEXT NOTE',x+16+2*(sw+gap),cy,sw,36,'cyan',total==0)
  elseif sub=='OPERATIONS'then
   text('Atomic operations • one undo • no partial out-of-range edits',x+16,y+166,phone and 9 or 12,'muted',w-32)
   local fy=y+195;local ax=x+(phone and 101 or 194)
   text('COPY OFFSET',x+16,fy+9,phone and 11 or 14,'muted',phone and 85 or 164)
   button('pianonoteoffset:-','−',ax,fy,phone and 36 or 48,37,nil,count==0)
   button('pianonoteoffsetvalue',string.format('%.3g BEATS',tonumber(sc.piano948DuplicateBeats)or 1),ax+(phone and 42 or 54),fy,phone and 113 or 258,37,'panel2',count==0)
   button('pianonoteoffset:+','+',x+w-(phone and 53 or 65),fy,phone and 37 or 46,37,nil,count==0)
   local ops={{'DUPLICATE','DUPLICATE'},{'REVERSE','REVERSE TIME'},{'LEGATO','LEGATO'},{'OCTAVE_UP','OCTAVE +12'},{'OCTAVE_DOWN','OCTAVE -12'},{'MIRROR_PITCH','MIRROR PITCH'},{'REVERSE_VELOCITY','REVERSE VEL'},{'DELETE',sc.piano948DeleteConfirm and 'CONFIRM DELETE' or 'DELETE NOTES'}}
   local gap=8;local cw=(w-40)/2
   for i,q in ipairs(ops)do
    local column=(i-1)%2;local row=math.floor((i-1)/2)
    button('pianonoteop:'..q[1],q[2],x+16+column*(cw+8),y+256+row*(phone and 52 or 50),cw,39,q[1]=='DELETE'and'warn'or'panel2',count==0)
   end
   text('Copy keeps note expression; new notes become selected.',x+16,y+474,phone and 9 or 12,'muted',w-32)
  elseif sub=='EXPRESSION'then
   local side=sc.piano948ExprSide or'START'
   button('pianoexpr948side:START','START',x+16,y+165,(w-40)/2,34,side=='START'and'purple'or'panel2')
   button('pianoexpr948side:END','END',x+24+(w-40)/2,y+165,(w-40)/2,34,side=='END'and'purple'or'panel2')
   local fieldSet={{'PITCH',shortLabels and 'SEMITONES' or 'PITCH (SEMITONES)'},{'PRESSURE','PRESSURE %'},{'TIMBRE','TIMBRE %'}}
   local anchor=nil
   if #selected>0 then local e=selected[1].expression or{};anchor={pitch=e.pitch or 0,pitchEnd=e.pitchEnd or e.pitch or 0,pressure=e.pressure or 0,pressureEnd=e.pressureEnd or e.pressure or 0,timbre=e.timbre or 0,timbreEnd=e.timbreEnd or e.timbre or 0,release=e.release or 0,curve=e.curve or"LINEAR"}end
   for i,q in ipairs(fieldSet)do
    local key=q[1]..'_'..side;local ky=side=='START'and ({PITCH='pitch',PRESSURE='pressure',TIMBRE='timbre'})[q[1]] or ({PITCH='pitchEnd',PRESSURE='pressureEnd',TIMBRE='timbreEnd'})[q[1]]
    local v=anchor and anchor[ky];local d='--'
    if v~=nil then if q[1]~='PITCH'then v=v*100 end;d=string.format('%.3g',v)end
    local ry=y+218+(i-1)*59;local ax=x+(phone and 101 or 194)
    text(q[2],x+16,ry+9,phone and 10 or 14,'muted',phone and 82 or 173)
    button('pianoexpr948:'..key..':-','−',ax,ry,phone and 35 or 44,35,nil,count==0)
    button('pianoexpr948value:'..key,d,ax+(phone and 41 or 52),ry,phone and 113 or 252,35,'panel2',count==0)
    button('pianoexpr948:'..key..':+','+',x+w-(phone and 53 or 65),ry,phone and 37 or 46,35,nil,count==0)
   end
   local rel=anchor and string.format('%.0f%%',(anchor.release or 0)*100)or '--'
   local cy=y+404;local half=(w-40)/2
   button('pianoexpr948value:RELEASE','RELEASE '..rel,x+16,cy,half,38,'panel2',count==0)
   button('pianoexpr948value:CURVE','CURVE '..(anchor and anchor.curve or'--'),x+24+half,cy,half,38,'panel2',count==0)
   text('Edits preserve untouched note-expression parameters.',x+16,y+454,phone and 9 or 12,'muted',w-32)
  end
  local by=y+(phone and 505 or 483);local half=(w-40)/2
  button('pianonoteundo','UNDO NOTE EDIT',x+16,by,half,38,'panel2')
  button('pianotoolclose','BACK TO PIANO',x+24+half,by,half,38,'purple')
 elseif page=='TIMING'then
  local st=sc.project and sc.project.projectSettings or{};local scope=sc.pianoTimingScope or'PATTERN';local sel=0
  for _,yes in pairs(sc.melodySelected or{})do if yes then sel=sel+1 end end
  local strength=sc.pianoTimingStrength==nil and 1 or sc.pianoTimingStrength
  local mode=sc.pianoTimingMode=='FEEL'and'FEEL'or'GRID'
  local swing=sc.pianoTimingSwing or 0
  local grid=tostring(sc.pianoTimingGrid or st.quantize or'1/16')
  text('SOURCE NOTE TIMING / PREVIEW BEFORE APPLY',x+16,y+110,phone and 11 or 14,'cyan',w-32)
  local halfMode=(w-41)/2
  button('pianotiming:mode:GRID','QUANTIZE',x+16,y+140,halfMode,32,mode=='GRID'and'purple'or'panel2')
  button('pianotiming:mode:FEEL','HUMANIZE',x+25+halfMode,y+140,halfMode,32,mode=='FEEL'and'purple'or'panel2')
  button('pianotiming:scope',scope=='SELECTED'and('SCOPE: SELECTED / '..sel..' NOTES')or'SCOPE: ENTIRE PATTERN',x+16,y+183,w-32,37,scope=='SELECTED'and'purple'or'panel2')
  local function setting(label,field,value,yy)
   text(label,x+16,yy+8,phone and 11 or 14,'muted',phone and 82 or 170)
   local bx=x+(phone and 103 or 205);button('pianotiming:'..field..':-','−',bx,yy,phone and 37 or 43,38)
   control(nil,value,x+(phone and 146 or 258),yy,phone and 102 or 245,38)
   button('pianotiming:'..field..':+','+',x+(phone and 257 or 516),yy,36,38)
  end
  if mode=='FEEL'then
   setting('MAX TIME','TIME',tostring(sc.pianoFeelTimeMs or 15)..' ms',y+242)
   setting('VELOCITY','VEL',tostring(sc.pianoFeelVelocityPct or 6)..'%',y+296)
   setting('SEED','SEED',tostring(sc.pianoFeelSeed or 17),y+350)
  else
   setting('GRID','GRID',grid,y+242)
   setting('STRENGTH','STRENGTH',string.format('%d%%',math.floor(strength*100+.5)),y+296)
   setting('SWING','SWING',string.format('%+d%%',(swing>=0 and 1 or-1)*math.floor(math.abs(swing)*100+.5)),y+350)
  end
  local peek=sc.pianoTimingPreview
  local selectionKeys={};if scope=='SELECTED'then for id,yes in pairs(sc.melodySelected or{})do if yes then selectionKeys[#selectionKeys+1]=id end end;table.sort(selectionKeys)end
  if peek and sc.project and (peek.mode~=mode or peek.serial~=(tonumber(sc.project._changeSerial)or 0) or peek.trackId~=sc.melodyTrackId or peek.patId~=sc.melodyPatternId or peek.scope~=scope or (scope=='SELECTED'and peek.selectionSig~=table.concat(selectionKeys,'|')))then peek=nil end
  if peek then
   local bpm=tonumber(sc.project and sc.project.bpm)or 120
   if mode=='FEEL'then
    text(string.format('PREVIEW %d/%d  /  %.1f ms  /  %.1f%% vel',peek.changed,peek.targeted,peek.maxShiftBeats*60000/bpm,(peek.maxVelocityDelta or 0)*100),x+16,y+406,phone and 10 or 13,'cyan',w-32)
   else text(string.format('PREVIEW  %d/%d NOTES  /  MAX SHIFT %.1f ms',peek.changed,peek.targeted,peek.maxShiftBeats*60000/bpm),x+16,y+406,phone and 11 or 13,'cyan',w-32)end
  else text(mode=='FEEL'and(phone and'Chords stay aligned; pitch/length unchanged.'or'Chord timing stays together; pitch and length are unchanged.')or(phone and'Only start times change; note dynamics stay intact.'or'Starts only: lengths, velocities and note expression stay intact.'),x+16,y+406,phone and 10 or 12,'muted',w-32)end
  local half=(w-41)/2
  button('pianotiming:preview','PREVIEW',x+16,y+430,half,40,'cyan')
  button('pianotiming:apply','APPLY TO NOTES',x+25+half,y+430,half,40,'purple')
  local last=sc.project and sc.project.undo and sc.project.undo[#sc.project.undo]
  button('pianotiming:undo','UNDO LAST',x+16,y+479,half,38,nil,not(last and(last.label=='Piano Timing Quantize'or last.label=='Piano Timing Humanize')))
  button('pianotoolclose','CLOSE',x+25+half,y+479,half,38)
 elseif page=="EXPRESSION"then
  local es=sc.approvedPianoExpression or{count=0,pitch=0,pressure=0,timbre=0,pitchEnd=0,pressureEnd=0,timbreEnd=0,release=0,curve="LINEAR"};local mode=sc.approvedPianoExpressionMode or"START";if mode~="START"and mode~="END"and mode~="SHAPE"then mode="START"end;sc.approvedPianoExpressionMode=mode;text("SELECTED NOTES  "..tostring(es.count or 0),x+17,y+104,phone and 13 or 16,"cyan");text("Per-note performance stays attached to editable MIDI notes.",x+17,y+128,phone and 10 or 12,"muted",w-34);local mw=(w-40)/3;button("pianoexprmode:START","START",x+16,y+151,mw,31,mode=="START"and"purple"or"panel2");button("pianoexprmode:END","END",x+20+mw,y+151,mw,31,mode=="END"and"purple"or"panel2");button("pianoexprmode:SHAPE","SHAPE",x+24+mw*2,y+151,mw,31,mode=="SHAPE"and"purple"or"panel2")
  local rows;if mode=="END"then rows={{"PITCH_END","Pitch End",string.format("%+.2f st",tonumber(es.pitchEnd)or 0)},{"PRESSURE_END","Pressure End",string.format("%d%%",(tonumber(es.pressureEnd)or 0)*100)},{"TIMBRE_END","Timbre End",string.format("%+.0f%%",(tonumber(es.timbreEnd)or 0)*100)}}elseif mode=="SHAPE"then rows={{"CURVE","Curve",tostring(es.curve or"LINEAR")},{"RELEASE","Release Velocity",string.format("%d%%",(tonumber(es.release)or 0)*100)}}else rows={{"PITCH","Pitch Start",string.format("%+.2f st",tonumber(es.pitch)or 0)},{"PRESSURE","Pressure Start",string.format("%d%%",(tonumber(es.pressure)or 0)*100)},{"TIMBRE","Timbre Start",string.format("%+.0f%%",(tonumber(es.timbre)or 0)*100)}}end
  for i,q in ipairs(rows)do local yy=y+196+(i-1)*(phone and 61 or 63);text(q[2],x+17,yy+9,phone and 11 or 13,"muted",phone and 108 or 145);button("pianoexpr:"..q[1]..":-","−",x+(phone and 125 or 170),yy,38,34);control(nil,q[3],x+(phone and 169 or 216),yy,phone and 94 or 180,34);button("pianoexpr:"..q[1]..":".."+","+",x+(phone and 269 or 406),yy,38,34)end
  if mode=="SHAPE"then button("pianoexprcopyend","COPY START → END",x+16,y+(phone and 326 or 330),phone and 291 or 434,36,"cyan",(es.count or 0)==0)end;button("pianoexprreset","RESET EXPRESSION",x+16,y+(phone and 407 or 401),phone and 145 or 220,40,"panel2",(es.count or 0)==0);button("pianotoolclose","CLOSE",phone and(x+175)or(x+w-236),y+(phone and 407 or 401),phone and 145 or 220,40,"purple")
 elseif page=="CHORDS"then
  local pads=sc.approvedChordPads or{};text("PLAY A CHORD / INSERT IT AT THE PIANO CURSOR",x+17,y+105,phone and 11 or 14,"muted",w-34);local cols=phone and 2 or 4;for i,q in ipairs(pads)do local col=(i-1)%cols;local rown=math.floor((i-1)/cols);local gap=phone and 9 or 12;local bw=(w-32-gap*(cols-1))/cols;local bx=x+16+col*(bw+gap);local by=y+143+rown*(phone and 62 or 74);button("chordpad:"..i,(i==(sc.approvedChordPadIndex or 1)and"● "or"")..tostring(q.label),bx,by,bw,phone and 52 or 61,i==(sc.approvedChordPadIndex or 1)and"purple"or"panel2")end
  local by=phone and(y+423)or(y+318);text("Project key: "..tostring(sc.project and sc.project.key or"C").." "..tostring(sc.project and sc.project.scale or""),x+17,by,phone and 11 or 13,"cyan",w-34);button("chordpadinsert","INSERT SELECTED",x+16,by+31,phone and 145 or 205,40,"purple",#pads==0);button("chordpadharmony","USE IN CHORD TRACK",phone and(x+175)or(x+231),by+31,phone and 145 or 225,40,"cyan",#pads==0);if not phone then text("Tip: tap pads freely to audition. Insert only when the chord belongs in the song.",x+17,by+88,12,"muted",w-34)end;button("pianotoolclose","CLOSE",x+16,phone and(y+541)or(y+441),w-32,38)
 elseif page=="TRANSFORM"then
  local selected=0;for _,v in pairs(sc.melodySelected or{})do if v then selected=selected+1 end end;text("SELECTED NOTES  "..selected,x+17,y+108,phone and 13 or 16,"cyan")
  local actions={{"STRUM_UP","Strum Up"},{"STRUM_DOWN","Strum Down"},{"LEGATO","Legato"},{"SPLIT","Split Notes"},{"VELOCITY_UP","Velocity Rise"},{"VELOCITY_DOWN","Velocity Fall"},{"HUMANIZE","Humanize"},{"TRANSPOSE_UP","Octave Up"},{"TRANSPOSE_DOWN","Octave Down"}}
  for i,q in ipairs(actions)do local col=phone and 0 or((i-1)%2);local rown=phone and(i-1)or math.floor((i-1)/2);local bw=phone and(w-32)or((w-46)/2);local bx=x+16+(phone and 0 or col*(bw+14));local by=y+145+rown*(phone and 43 or 53);button("pianotransform:"..q[1],q[2],bx,by,bw,phone and 36 or 42,nil,selected==0)end
  local by=phone and(y+541)or(y+440);if phone then button("pianocapture","CAPTURE",x+16,by,96,40,"purple");button("pianofold",(sc.project and sc.project.projectSettings and sc.project.projectSettings.foldToScale)and"FOLD ON"or"FOLD OFF",x+120,by,96,40,"cyan");button("pianotoolclose","CLOSE",x+224,by,96,40)else button("pianocapture","CAPTURE LAST PLAY",x+16,by,180,40,"purple");button("pianofold",(sc.project and sc.project.projectSettings and sc.project.projectSettings.foldToScale)and"FOLD TO SCALE: ON"or"FOLD TO SCALE: OFF",x+208,by,260,40,"cyan");button("pianotoolclose","CLOSE",x+w-158,by,142,40)end
 else
  local lane=sc.approvedHarmonyLane;local slots=lane and lane.slots or{};local moods={};text("CHORD LANE / GENERATORS FOLLOW THIS HARMONY",x+17,y+105,phone and 11 or 14,"muted",w-34)
  if #slots==0 then text("No chord lane yet.",x+17,y+160,phone and 15 or 18,"text");text("Create an 8-bar progression from your key and scale.",x+17,y+190,phone and 12 or 14,"muted",w-34)
  else
   local first=1;if phone then local hp=math.max(1,math.min(sc.approvedHarmonyPage or 1,math.max(1,math.ceil(#slots/4))));sc.approvedHarmonyPage=hp;first=(hp-1)*4+1 end;local count=phone and 4 or math.min(8,#slots)
   for slot=1,count do local idx=first+slot-1;local q=slots[idx];if q then local label=noteName(q.rootPitch).." "..tostring(q.chordType or"");local col=phone and 0 or((slot-1)%4);local rown=phone and(slot-1)or math.floor((slot-1)/4);local bw=phone and(w-32)or((w-62)/4);local bx=x+16+(phone and 0 or col*(bw+10));local by=y+145+rown*(phone and 47 or 58);button("harmonyslot:"..idx,(idx==(sc.approvedHarmonyIndex or 1)and"● "or"")..label,bx,by,bw,phone and 39 or 48,idx==(sc.approvedHarmonyIndex or 1)and"purple"or"panel2")end end
   if phone and #slots>4 then button("harmonyprev","‹",x+16,y+345,44,34,nil,(sc.approvedHarmonyPage or 1)<=1);button("harmonynext","›",x+w-60,y+345,44,34,nil,(sc.approvedHarmonyPage or 1)>=math.ceil(#slots/4))end
   local q=slots[math.max(1,math.min(sc.approvedHarmonyIndex or 1,#slots))]or{};text("ROOT",x+17,phone and(y+398)or(y+277),12,"muted");button("harmonyroot:-","−",x+76,phone and(y+389)or(y+267),38,36);control(nil,noteName(q.rootPitch),x+120,phone and(y+389)or(y+267),78,36);button("harmonyroot:+","+",x+204,phone and(y+389)or(y+267),38,36);text("TYPE",x+17,phone and(y+446)or(y+327),12,"muted");button("harmonytype:-","−",x+76,phone and(y+437)or(y+317),38,36);control(nil,tostring(q.chordType or"--"),x+120,phone and(y+437)or(y+317),144,36);button("harmonytype:+","+",x+270,phone and(y+437)or(y+317),38,36)
  end
  local cy=phone and(y+491)or(y+389);button("harmonymood:-","‹",x+16,cy,38,38);control(nil,"STYLE "..tostring(sc.harmonyMood or"FESTIVAL"),x+60,cy,phone and 177 or 250,38);button("harmonymood:+","›",phone and(x+243)or(x+316),cy,38,38);button("harmonygenerate",#slots==0 and"CREATE HARMONY"or"REGENERATE",phone and(x+16)or(x+370),cy+(phone and 48 or 0),phone and 145 or 155,38,"purple");button("harmonyapply","APPLY TO PIANO",phone and(x+175)or(x+535),cy+(phone and 48 or 0),phone and 145 or 159,38,nil,#slots==0);if phone then button("pianotoolclose","×",x+w-54,y+13,38,36,"purple")else button("pianotoolclose","CLOSE",x+w-144,y+441,128,38)end
 end
end
local function patternToolsDialog(sc,phone)
 hits={};local x,y,w,h=phone and 12 or 255,phone and 72 or 105,phone and 336 or 690,phone and 596 or 520
 rect(x,y,w,h,"panel",11,"stroke");text("PATTERN TOOLS",x+16,y+14,phone and 20 or 25,"text",w-32)
 local page=sc.approvedPatternToolPage or"PATTERN";local tw=(w-40)/3;button("patterntooltab:PATTERN","PATTERN",x+16,y+52,tw,36,page=="PATTERN"and"purple"or"panel2");button("patterntooltab:DRUMMER","DRUMMER",x+20+tw,y+52,tw,36,page=="DRUMMER"and"purple"or"panel2");button("patterntooltab:GROOVE","GROOVE",x+24+tw*2,y+52,tw,36,page=="GROOVE"and"purple"or"panel2")
 if page=="DRUMMER"then
  local st=sc.approvedDrummerState or{style="HOUSE",complexity=2,intensity=2,fills=1};local cn={"MINIMAL","SIMPLE","BALANCED","BUSY","COMPLEX"};local en={"SOFT","LIGHT","MEDIUM","HARD","MAX"};local fn={"NONE","LIGHT","MEDIUM","MORE","LOTS"}
  text("MAKE A GROOVE FAST / EVERYTHING BECOMES NORMAL EDITABLE GRID STEPS",x+16,y+103,phone and 9 or 13,"muted",w-32)
  local function adj(label,key,value,yy)text(label,x+16,yy+9,phone and 10 or 12,"muted",phone and 82 or 118);local bx=x+(phone and 102 or 145);button("drummeradjust:"..key..":-","‹",bx,yy,34,32);control(nil,tostring(value),bx+40,yy,phone and 139 or 250,32);button("drummeradjust:"..key..":".."+","›",bx+(phone and 185 or 296),yy,34,32)end
  adj("STYLE","STYLE",st.style or"HOUSE",y+128);adj("COMPLEXITY","COMPLEXITY",cn[(st.complexity or 2)+1]or"BALANCED",y+168);adj("ENERGY","INTENSITY",en[(st.intensity or 2)+1]or"MEDIUM",y+208);adj("FILLS","FILLS",fn[(st.fills or 1)+1]or"LIGHT",y+248)
  button("drummergenerate","GENERATE EDITABLE GROOVE",x+16,y+292,w-32,42,"purple");text("VARIATIONS / UNDOABLE",x+16,y+347,phone and 10 or 12,"muted")
  local vars={{"B VARIATION","B VARIATION"},{"SIMPLIFY","SIMPLIFY"},{"BUSIER","BUSIER"},{"FILL","ADD FILL"},{"HALF-TIME","HALF-TIME"},{"DOUBLE-TIME","DOUBLE-TIME"},{"HUMANIZE","HUMANIZE"},{"BUILD","BUILD"},{"BREAKDOWN","BREAKDOWN"}};local cols=3;local gap=phone and 7 or 10;local bw=(w-32-gap*(cols-1))/cols
  for i,q in ipairs(vars)do local col=(i-1)%cols;local rown=math.floor((i-1)/cols);button("drummervariation:"..q[1],q[2],x+16+col*(bw+gap),y+370+rown*(phone and 43 or 45),bw,phone and 35 or 37,"panel2")end
  local by=phone and(y+506)or(y+462);button("drummerundo","UNDO LAST",x+16,by,phone and 145 or 220,38,"cyan");button("patterntoolclose","CLOSE",phone and(x+175)or(x+w-236),by,phone and 145 or 220,38)
 elseif page=="GROOVE"then
  local rows=sc.approvedGrooveRows or{};local idx=math.max(1,math.min(sc.approvedGrooveIndex or 1,math.max(1,#rows)));local selected=rows[idx];local state=sc.approvedCurrentGroove or{}
  text("GROOVE LIBRARY",x+16,y+104,phone and 12 or 15,"muted");local visible=phone and 4 or 5;local first=math.max(1,math.min(sc.approvedGrooveFirst or 1,math.max(1,#rows-visible+1)));sc.approvedGrooveFirst=first
  for slot=1,visible do local n=first+slot-1;local q=rows[n];if q then button("grooveselect:"..n,(n==idx and"● "or"")..tostring(q.name)..(q.custom and"  / USER"or""),x+16,y+130+(slot-1)*(phone and 45 or 42),w-32,phone and 37 or 35,n==idx and"purple"or"panel2")end end
  local gy=y+(phone and 324 or 354);local function adjust(label,key,value,row)
   local yy=gy+row*(phone and 43 or 40);text(label,x+16,yy+9,phone and 11 or 13,"muted",phone and 96 or 142);button("grooveadjust:"..key..":-","−",x+(phone and 112 or 175),yy,34,32);control(nil,string.format("%d%%",math.floor((tonumber(value)or 0)*100+.5)),x+(phone and 151 or 215),yy,phone and 78 or 92,32);button("grooveadjust:"..key..":+","+",x+(phone and 235 or 313),yy,34,32)
  end
  adjust("SWING","SWING",state.swing,0);adjust("PUSH / PULL","GROOVE",state.groove,1);if not phone then adjust("TIMING HUMANIZE","TIMING",state.timingHumanize,2);adjust("VELOCITY HUMANIZE","VELOCITY",state.velocityHumanize,3)end
  local by=phone and(y+500)or(y+458);if phone then button("grooveapply","APPLY",x+16,by,95,38,"purple",not selected);button("groovesave","SAVE",x+120,by,95,38);button("groovedelete",sc.approvedGrooveDeleteConfirm and"CONFIRM"or"DELETE",x+224,by,96,38,nil,not(selected and selected.custom));button("patterntoolclose","CLOSE",x+16,by+48,w-32,38)
  else button("grooveapply","APPLY SELECTED",x+16,by,160,40,"purple",not selected);button("groovesave","SAVE CURRENT",x+187,by,160,40);button("groovedelete",sc.approvedGrooveDeleteConfirm and"CONFIRM DELETE"or"DELETE USER",x+358,by,160,40,nil,not(selected and selected.custom));button("patterntoolclose","CLOSE",x+w-144,by,128,40)end
 else
  text(tostring(sc.approvedGridPatternName or"PATTERN"),x+16,y+108,phone and 16 or 20,"cyan",w-32);text("Organize patterns here; the Grid stays focused on making beats.",x+16,y+139,phone and 11 or 13,"muted",w-32)
  local bw=phone and 145 or 190;local gap=phone and 14 or 15;local bx1=x+16;local bx2=x+16+bw+gap
  button("patternprev","‹ PREVIOUS",bx1,y+178,bw,40);button("patternnext","NEXT ›",bx2,y+178,bw,40)
  button("patterncopy","COPY",bx1,y+230,bw,40);button("patternpaste","PASTE",bx2,y+230,bw,40)
  button("patternduplicate","DUPLICATE",bx1,y+282,bw,40);button("patternclear","CLEAR",bx2,y+282,bw,40)
  button("patternlength:-","LENGTH −",bx1,y+334,bw,40);button("patternlength:+","LENGTH +",bx2,y+334,bw,40)
  local fill=sc.project and sc.project.projectSettings and sc.project.projectSettings.fillMode==true;button("fillmode",fill and"FILL MODE: ON"or"FILL MODE: OFF",x+16,y+386,phone and 304 or 395,40,fill and"orange"or"panel2")
  if not phone then button("patterntooltab:GROOVE","OPEN GROOVE LAB",x+422,y+386,w-438,40,"purple")end
  button("patterntoolclose","CLOSE",x+16,phone and(y+541)or(y+448),w-32,40)
 end
end
local function takeManagerDialog(sc,phone,landscape)
 hits={}
 local x,y,w,h=300,76,600,520
 if phone then x,y,w,h=12,76,336,574 end
 if landscape then x,y,w,h=12,8,820,374 end
 rect(x,y,w,h,"panel",11,"stroke")
 local st=sc.approvedTakeState or{kind=sc.approvedTakeKind or"PADS",mode="OVERDUB",rows={},index=1,compFrom=0,compTo=1,compSpan=4}
 local rows=st.rows or{}
 local empty=#rows==0
 local idx=math.max(1,math.min(st.index or 1,math.max(1,#rows)))
 local leftWidth=landscape and 354 or(w-32)
 text((st.kind or"PADS").." TAKE MANAGER",x+16,y+15,phone and 20 or 25,"text",leftWidth)
 local busy=(st.kind=="SYNTH" and sc.synthRecording) or (st.kind=="PADS" and sc.recording)
 local spaceWarning=st.mode=="NEW TAKE" and not busy and (st.freeSlots or 16)<2
 text(spaceWarning and "New Take needs 2 free slots." or "Comp a beat range from a saved take.",x+16,y+48,phone and 10 or 13,"muted",w-32)
 text(landscape and "MODE" or "Mode",x+16,y+84,phone and 11 or 13,"muted",90)
 button("takemode",st.mode=="NEW TAKE"and"NEW TAKE"or"OVERDUB",x+108,y+75,(phone or landscape) and 111 or 150,36,st.mode=="NEW TAKE"and"orange"or"purple")
 button("takerecord",(st.kind=="SYNTH"and sc.synthRecording or st.kind=="PADS"and sc.recording)and"STOP RECORD"or"RECORD NOW",x+((phone or landscape)and 229 or 270),y+75,(phone or landscape)and 91 or 142,36,"cyan")
 if not landscape then
  text(st.mode=="NEW TAKE"and"Keep the original and record a new take."or"Add notes to the current pattern.",x+16,y+120,phone and 10 or 12,"muted",w-32)
 end
 button("takecapture","SAVE CURRENT AS TAKE",x+16,y+(landscape and 120 or 151),leftWidth,36,"panel2")
 local visible=phone and 3 or 4
 local first=math.max(1,math.min(idx-1,math.max(1,#rows-visible+1)))
 local rowY=y+(landscape and 169 or 200)
 for slot=1,visible do
  local ri=first+slot-1
  local q=rows[ri]
  if q then
   local yy=rowY+(slot-1)*(phone and 49 or 43)
   local label=(ri==idx and"● "or"")..tostring(q.name or("TAKE "..ri))
   button("takeselect:"..ri,label,x+16,yy,leftWidth,phone and 41 or 36,ri==idx and"purple"or"panel2")
  end
 end
 if empty then
  text("NO SAVED TAKES YET",x+18,rowY+25,phone and 16 or 19,"cyan",leftWidth-4)
  text("Record a take or save this pattern.",x+18,rowY+60,phone and 11 or 13,"muted",leftWidth-4)
 end
 local rangeX=x+(landscape and 394 or 16)
 local rangeW=landscape and 410 or (w-32)
 local rangeY=y+(landscape and 77 or (phone and 349 or 373))
 local half=(rangeW-8)/2
 local function endpoint(label,command,value,left)
  text(label,left,rangeY,phone and 12 or 13,"cyan",half)
  local yy=rangeY+19
  local arrow=phone and 36 or 42
  local field=half-2*arrow-8
  button(command..":-","−",left,yy,arrow,36,nil,empty)
  control(nil,string.format("%.2f",value),left+arrow+4,yy,field,36)
  button(command..":+","+",left+half-arrow,yy,arrow,36,nil,empty)
 end
 endpoint("FROM (BEATS)","takecompfrom",tonumber(st.compFrom)or 0,rangeX)
 endpoint("TO (BEATS)","takecompto",tonumber(st.compTo)or 1,rangeX+half+8)
 local maps=st.compRecipes or{}
 local map=st.compRecipe
 local mapName=map and(tostring(map.name).." / "..#(map.ranges or{}).." R")or"NO MAP"
 if landscape then
  local by=y+145
  button("takecomp","COMP RANGE",rangeX,by,199,38,"cyan",empty)
  button("takeapply","APPLY TAKE",rangeX+209,by,201,38,"purple",empty)
  button("takerename","RENAME",rangeX,by+47,130,36,nil,empty)
  button("takeduplicate","COPY",rangeX+139,by+47,130,36,nil,empty)
  button("takedelete",sc.approvedTakeDeleteConfirm and"CONFIRM"or"DELETE",rangeX+278,by+47,132,36,nil,empty)
  text("COMP MAP",rangeX,y+251,13,"muted",95)
  button("takecompmapnext",mapName,rangeX+98,y+241,312,36,"panel2",#maps==0)
  button("takecompsave","SAVE RANGE",rangeX,y+285,130,36,"cyan",empty)
  button("takecompmapapply","APPLY MAP",rangeX+139,y+285,130,36,"purple",#maps==0)
  button("takecompmapdelete","DELETE MAP",rangeX+278,y+285,132,36,nil,#maps==0)
  button("takeclose","CLOSE",rangeX+278,y+330,132,36)
 elseif phone then
  local by=y+414
  button("takecomp","COMP RANGE",x+16,by,96,36,"cyan",empty)
  button("takeapply","APPLY TAKE",x+120,by,96,36,"purple",empty)
  button("takerename","RENAME",x+224,by,96,36,nil,empty)
  button("takeduplicate","COPY",x+16,by+44,96,36,nil,empty)
  button("takedelete",sc.approvedTakeDeleteConfirm and"CONFIRM"or"DELETE",x+120,by+44,96,36,nil,empty)
  button("takeclose","CLOSE",x+224,by+44,96,36)
  local ry=by+93
  text("COMP MAP",x+16,ry+7,10,"muted",63)
  button("takecompmapnext",mapName,x+83,ry,91,30,"panel2",#maps==0)
  button("takecompsave","SAVE RANGE",x+179,ry,76,30,"cyan",empty)
  button("takecompmapapply","APPLY",x+260,ry,60,30,"purple",#maps==0)
 else
  local by=y+438
  local actions={{"takecomp","COMP RANGE","cyan"},{"takeapply","APPLY TAKE","purple"},{"takerename","RENAME"},{"takeduplicate","COPY"},{"takedelete",sc.approvedTakeDeleteConfirm and"CONFIRM"or"DELETE"},{"takeclose","CLOSE"}}
  local step=(w-32+5)/#actions
  for i,item in ipairs(actions)do
   button(item[1],item[2],x+16+(i-1)*step,by,step-5,34,item[3],empty and item[1]~="takeclose")
  end
  local ry=by+42
  text("COMP MAP",x+16,ry+7,11,"muted",68)
  button("takecompmapnext",mapName,x+88,ry,145,30,"panel2",#maps==0)
  button("takecompsave","SAVE RANGE TO MAP",x+243,ry,132,30,"cyan",empty)
  button("takecompmapapply","APPLY MAP",x+384,ry,92,30,"purple",#maps==0)
  button("takecompmapdelete","DELETE MAP",x+486,ry,98,30,nil,#maps==0)
 end
end
local function audioClipToolsDialog(sc,phone)
 hits={};local x,y,w,h=phone and 12 or 238,phone and 72 or 82,phone and 336 or 724,phone and 596 or 530
 rect(x,y,w,h,"panel",11,"stroke");text("AUDIO CLIP TOOLS",x+16,y+14,phone and 20 or 25,"text",w-32);text("Edits keep the source WAV intact.",x+16,y+46,phone and 10 or 13,"muted",w-32)
 if sc.audioClipBatchDeleteConfirm then
  local pending=sc.audioClipBatchDeleteConfirm
  local count=0;for _ in tostring(pending.ids or""):gmatch("[^|]+")do count=count+1 end
  text("DELETE "..count.." AUDIO CLIP"..(count==1 and"?"or"S?"),x+18,y+145,phone and 19 or 26,"orange",w-36)
  text("Only the exact selected clips will be removed.",x+18,y+194,phone and 11 or 15,"muted",w-36)
  text("This action changes the project, not the source WAVs.",x+18,y+222,phone and 11 or 15,"muted",w-36)
  button("audiobatchdeleteconfirm","CONFIRM DELETE",x+18,y+292,w-36,phone and 52 or 50,"red")
  button("audiobatchdeletecancel","CANCEL / KEEP CLIPS",x+18,y+359,w-36,phone and 52 or 50,"cyan")
  return
 end
 local st=sc.approvedAudioClipState or{count=0,index=0};local page=sc.approvedAudioClipToolPage or"CLIP"
 local tw=(w-64)/5;button("audiocliptab:CLIP","CLIP",x+16,y+72,tw,34,page=="CLIP"and"purple"or"panel2");button("audiocliptab:SOURCE","SOURCE",x+20+tw,y+72,tw,34,page=="SOURCE"and"purple"or"panel2");button("audiocliptab:SYNC","SYNC",x+24+tw*2,y+72,tw,34,page=="SYNC"and"purple"or"panel2");button("audiocliptab:WARP","WARP",x+28+tw*3,y+72,tw,34,page=="WARP"and"purple"or"panel2");button("audiocliptab:TUNE","TUNE",x+32+tw*4,y+72,tw,34,page=="TUNE"and"purple"or"panel2")
 if (st.count or 0)==0 then
  text("NO AUDIO CLIPS YET",x+18,y+145,phone and 17 or 21,"cyan",w-36);text("Add a WAV from the sound browser.",x+18,y+184,phone and 12 or 14,"muted",w-36)
  button("audioclipadd","ADD AUDIO CLIP",x+18,y+260,w-36,44,"purple");button("audioclipclose","CLOSE",x+18,phone and(y+533)or(y+466),w-36,40);return
 end
 local sy=y+120
 if phone then
  button("audioclipprev","‹",x+16,sy,32,36);control(nil,string.format("%d/%d %s",st.index or 1,st.count or 1,tostring(st.name or"AUDIO")),x+52,sy,120,36);button("audioclipselect",st.selected and"SEL ✓"or"SEL",x+178,sy,52,36,st.selected and"orange"or"panel2");button("audioclipselectall","ALL",x+236,sy,40,36,"panel2");button("audioclipnext","›",x+282,sy,38,36)
 else
  button("audioclipprev","‹",x+16,sy,38,36);control(nil,string.format("%d/%d  %s  /  %d SELECTED",st.index or 1,st.count or 1,tostring(st.name or"AUDIO CLIP"),st.selectedCount or 0),x+60,sy,w-300,36);button("audioclipselect",st.selected and"SELECTED"or"SELECT",x+w-232,sy,78,36,st.selected and"orange"or"panel2");button("audioclipselectall","ALL",x+w-146,sy,84,36,"panel2");button("audioclipnext","›",x+w-54,sy,38,36)
 end
 local wy=sy+47;rect(x+16,wy,w-32,phone and 62 or 72,"shadow",4,"stroke");local wave=sc.approvedAudioClipWave
 if wave and wave.bins and G and G.line then color("cyan");local mid=wy+(phone and 31 or 36);local hh=phone and 25 or 29;for i,b in ipairs(wave.bins)do local xx=x+20+(i-1)*(w-40)/math.max(1,#wave.bins-1);G.line(px(xx),py(mid-(b[2]or 0)*hh),px(xx),py(mid-(b[1]or 0)*hh))end end
 text(tostring(st.sample or""),x+19,wy+(phone and 65 or 76),phone and 9 or 11,"muted",w-38)
 local base=wy+(phone and 91 or 105);local function adjust(label,key,value,row)
  local yy=base+row*(phone and 42 or 43);text(label,x+16,yy+8,phone and 10 or 12,"muted",phone and 88 or 142);local bx=x+(phone and 104 or 174);button("audioclipadjust:"..key..":-","−",bx,yy,34,31);control(nil,tostring(value),bx+40,yy,phone and 92 or 118,31);button("audioclipadjust:"..key..":".."+","+",bx+(phone and 138 or 164),yy,34,31)
 end
 if page=="SOURCE"then
  adjust("TRIM START","START",string.format("%d%%",math.floor((st.start or 0)*100+.5)),0);adjust("TRIM END","END",string.format("%d%%",math.floor((st.finish or 1)*100+.5)),1);adjust("SLIP SOURCE","SLIP","move window",2)
  local ty=base+3*(phone and 42 or 43);button("audiocliptoggle:NORMALIZE",st.normalize and"NORMALIZE ON"or"NORMALIZE OFF",x+16,ty,phone and 145 or 170,34,st.normalize and"cyan"or"panel2");button("audiocliptoggle:REVERSE",st.reverse and"REVERSE ON"or"REVERSE OFF",x+(phone and 175 or 198),ty,phone and 145 or 170,34,st.reverse and"orange"or"panel2");button("audioclipreplace","REPLACE SOURCE",phone and(x+16)or(x+386),ty+(phone and 42 or 0),phone and 304 or(w-402),34,"purple")
 elseif page=="SYNC"then
  local syncOn=st.tempoSync==true;button("audiocliptoggle:TEMPO_SYNC",syncOn and"TEMPO SYNC ON"or"TEMPO SYNC OFF",x+16,base,w-32,36,syncOn and"cyan"or"panel2")
  adjust("SOURCE BPM","SOURCE_BPM",string.format("%.1f BPM",st.sourceBpm or st.targetBpm or 120),1)
  local iy=base+2*(phone and 42 or 43);text("PROJECT BPM",x+16,iy+8,phone and 10 or 12,"muted",phone and 88 or 142);control(nil,string.format("%.1f BPM",st.targetBpm or 120),x+(phone and 104 or 174),iy,phone and 218 or 198,31)
  local ry=base+3*(phone and 42 or 43);local ratio=st.stretchRatio or 1;local status=(not syncOn)and"OFF"or((not st.stretchNeeded)and"DIRECT / SAME BPM"or(st.stretchReady and"CACHE READY"or"BUILDS ON PLAY / EXPORT"));text("STRETCH",x+16,ry+8,phone and 10 or 12,"muted",phone and 88 or 142);control(nil,string.format("%.3fx  %s",ratio,status),x+(phone and 104 or 174),ry,phone and 218 or 300,31)
  local dy=base+4*(phone and 42 or 43);button("audioclipdetectbpm",phone and"DETECT LOOP BPM"or"DETECT / MATCH LOOP BPM",x+16,dy,w-32,34,"purple")
 elseif page=="WARP"then
  local count=#(st.warpMarkers or{});local split=phone and 150 or 330;button("audiowarptoggle",st.warpEnabled and"WARP ON"or"WARP OFF",x+16,base,split,34,st.warpEnabled and"cyan"or"panel2");button("audiowarpmode","MODE  "..tostring(st.warpMode or"AUTO"),x+22+split,base,w-38-split,34,"panel2")
  local my=base+(phone and 42 or 43);button("audiowarpprev","‹",x+16,my,34,31);control(nil,count>0 and(string.format("MARKER %d/%d",st.warpIndex or 1,count))or"NO MARKERS",x+56,my,phone and 214 or 300,31);button("audiowarpnext","›",x+(phone and 276 or 362),my,34,31)
  local m=st.warpMarker or{source=.5,target=.5};local function wadjust(label,key,value,row)local yy=base+row*(phone and 42 or 43);text(label,x+16,yy+8,phone and 10 or 12,"muted",phone and 88 or 142);local bx=x+(phone and 104 or 174);button("audiowarp:"..key..":-","−",bx,yy,34,31);control(nil,tostring(value),bx+40,yy,phone and 92 or 118,31);button("audiowarp:"..key..":".."+","+",bx+(phone and 138 or 164),yy,34,31)end;wadjust("SOURCE","SOURCE",string.format("%d%%",math.floor((m.source or.5)*100+.5)),2);wadjust("TARGET","TARGET",string.format("%d%%",math.floor((m.target or.5)*100+.5)),3)
  local wy2=base+4*(phone and 42 or 43);local gap=6;local bw=(w-32-gap*3)/4;button("audiowarpauto","AUTO",x+16,wy2,bw,34,"purple");button("audiowarpadd","ADD",x+16+bw+gap,wy2,bw,34,"purple");button("audiowarpdelete","DELETE",x+16+(bw+gap)*2,wy2,bw,34,nil,count==0);button("audiowarpprepare",st.warpReady and"READY"or"BUILD",x+16+(bw+gap)*3,wy2,bw,34,"cyan",count==0 or not st.warpEnabled)
 elseif page=="TUNE"then
  local tp=st.tunePage or"PITCH";local gap=6;local sw=(w-32-gap*2)/3;button("audiotunepage:PITCH","PITCH",x+16,base,sw,32,tp=="PITCH"and"purple"or"panel2");button("audiotunepage:NOTES","NOTES",x+16+sw+gap,base,sw,32,tp=="NOTES"and"purple"or"panel2");button("audiotunepage:FADES","FADES",x+16+(sw+gap)*2,base,sw,32,tp=="FADES"and"purple"or"panel2")
  if tp=="FADES"then
   adjust("FADE IN","FADE_IN",string.format("%.2fs",st.fadeIn or 0),1);adjust("FADE OUT","FADE_OUT",string.format("%.2fs",st.fadeOut or 0),2);button("audiocrossfade","CROSSFADE WITH NEXT OVERLAP",x+16,base+3*(phone and 42 or 43),w-32,34,"cyan")
  elseif tp=="NOTES"then
   local step=phone and 42 or 43;local count=st.pitchSegmentCount or 0;local row=st.pitchSegment;local y1=base+step;local bw=(w-38)/2;button("audiopitchdetect",count>0 and("RE-DETECT  "..count)or"DETECT NOTES",x+16,y1,bw,34,"purple");button("audiopitchclear","CLEAR",x+22+bw,y1,bw,34,nil,count==0)
   local y2=base+2*step;button("audiopitchsegprev","‹",x+16,y2,34,31,nil,count==0);control(nil,count>0 and string.format("NOTE %d/%d",st.pitchSegmentIndex or 1,count)or"NO DETECTED NOTES",x+56,y2,phone and 214 or 300,31);button("audiopitchsegnext","›",x+(phone and 276 or 362),y2,34,31,nil,count==0)
   local ep=st.pitchNoteEditPage or"TARGET";local y3=base+3*step;local eg=5;local ew=(w-32-eg*2)/3;button("audiopitcheditpage:TARGET","TARGET",x+16,y3,ew,31,ep=="TARGET"and"purple"or"panel2");button("audiopitcheditpage:TIMING","TIMING",x+16+ew+eg,y3,ew,31,ep=="TIMING"and"purple"or"panel2");button("audiopitcheditpage:SHAPE","SHAPE",x+16+(ew+eg)*2,y3,ew,31,ep=="SHAPE"and"purple"or"panel2")
   local names={"C","C#","D","D#","E","F","F#","G","G#","A","A#","B"};local function pitchName(v)v=math.max(0,math.min(127,math.floor(tonumber(v)or 0)));return names[v%12+1]..tostring(math.floor(v/12)-1)end
   local function pAdjust(label,minusId,plusId,value,rowNo)local yy=base+rowNo*step;text(label,x+16,yy+8,phone and 10 or 12,"muted",phone and 74 or 112);local bx=x+(phone and 86 or 132);button(minusId,"−",bx,yy,34,31,nil,count==0);control(nil,tostring(value),bx+40,yy,phone and 104 or 150,31);button(plusId,"+",bx+(phone and 150 or 196),yy,34,31,nil,count==0)end
   if ep=="TIMING"then pAdjust("START","audiopitchstartminus","audiopitchstartplus",row and string.format("%.2fs",row.start or 0)or"—",4);pAdjust("END","audiopitchfinishminus","audiopitchfinishplus",row and string.format("%.2fs",row.finish or 0)or"—",5)
   elseif ep=="SHAPE"then pAdjust("AMOUNT","audiopitchamountminus","audiopitchamountplus",row and string.format("%d%%",math.floor((row.strength or 1)*100+.5))or"—",4);pAdjust("TRANSITION","audiopitchtransitionminus","audiopitchtransitionplus",row and string.format("%d ms",math.floor((row.transition or .04)*1000+.5))or"—",5)
   else
    local cents=row and(row.targetCents or 0)or 0;pAdjust("TARGET","audiopitchtargetminus","audiopitchtargetplus",row and(pitchName(row.sourcePitch).." → "..pitchName(row.targetPitch)..string.format(" %+dct",cents))or"—",4)
    local y5=base+5*step;local gap5=4;local q=(w-32-gap5*3)/4;button("audiopitchcentsminus","−5 ct",x+16,y5,q,31,nil,count==0);button("audiopitchsnap","SNAP",x+16+q+gap5,y5,q,31,"cyan",count==0);button("audiopitchcentsplus","+5 ct",x+16+(q+gap5)*2,y5,q,31,nil,count==0);button("audiopitchsegtoggle",row and(row.enabled~=false and"ON"or"BYPASS")or"OFF",x+16+(q+gap5)*3,y5,q,31,row and row.enabled~=false and"purple"or"panel2",count==0)
   end
  else
   local my=base+(phone and 42 or 43);local mw=phone and 176 or 330;button("audiopitchmode","MODE  "..tostring(st.pitchMode or"RESAMPLE"),x+16,my,mw,34,(st.pitchMode=="SCALE")and"cyan"or"panel2");button("audiopitchprepare",st.pitchMode=="RESAMPLE"and"LIVE"or(st.pitchReady and"READY"or"BUILD"),x+22+mw,my,w-38-mw,34,"cyan",st.pitchMode~="RESAMPLE"and not st.pitchNeeded)
   adjust("PITCH","PITCH",string.format("%+d st",st.pitch or 0),2);adjust("FINE TUNE","TUNE",string.format("%+d ct",st.tune or 0),3)
   local sy2=base+4*(phone and 42 or 43);text("STRENGTH",x+16,sy2+8,phone and 10 or 12,"muted",phone and 88 or 142);local bx=x+(phone and 104 or 174);button("audioclipadjust:PITCH_STRENGTH:-","−",bx,sy2,34,31,nil,st.pitchMode~="SCALE");control(nil,string.format("%d%%",math.floor((st.pitchStrength or 1)*100+.5)),bx+40,sy2,phone and 92 or 118,31);button("audioclipadjust:PITCH_STRENGTH:+","+",bx+(phone and 138 or 164),sy2,34,31,nil,st.pitchMode~="SCALE")
  end
 else
  adjust("POSITION","POSITION",string.format("BAR %.2f",(st.startBar or 0)+1),0);adjust("LENGTH","LENGTH",string.format("%.2f bars",st.bars or 1),1);adjust("GAIN","GAIN",string.format("%d%%",math.floor((st.gain or .9)*100+.5)),2)
  if not phone then adjust("TRACK ROUTE","ROUTE",tostring(st.route or"MASTER"),3);button("audiocliptoggle:LOOP",st.loop and"LOOP ON"or"LOOP OFF",x+16,base+4*43,170,34,st.loop and"purple"or"panel2")
  else local ly=base+3*42;button("audiocliptoggle:LOOP",st.loop and"LOOP ON"or"LOOP OFF",x+16,ly,145,34,st.loop and"purple"or"panel2");button("audioclipadjust:ROUTE:+","ROUTE  "..tostring(st.route or"MASTER"),x+175,ly,145,34)end
 end
 local by=phone and(y+533)or(y+476);local sel=st.selectedCount or 0
 if sel>0 then
  if phone then local bw=56;local g=5;local xx=x+16;button("audiobatchmove:-","MOVE−",xx,by-45,bw,36);xx=xx+bw+g;button("audiobatchmove:+","MOVE+",xx,by-45,bw,36);xx=xx+bw+g;button("audiobatchgain:-","GAIN−",xx,by-45,bw,36);xx=xx+bw+g;button("audiobatchgain:+","GAIN+",xx,by-45,bw,36);xx=xx+bw+g;button("audiobatchmute","MUTE",xx,by-45,56,36,"orange")
   button("audiobatchduplicate","DUP",x+16,by,70,38,"purple");button("audiobatchdelete","DELETE",x+92,by,70,38,"red");button("audioclipselectclear","CLEAR",x+168,by,70,38);button("audioclipclose","CLOSE",x+244,by,76,38)
  else local g=5;local bw=(w-32-g*8)/9;local xx=x+16;local function bb(id,label,tone)button(id,label,xx,by,bw,38,tone);xx=xx+bw+g end;bb("audiobatchmove:-","MOVE −");bb("audiobatchmove:+","MOVE +");bb("audiobatchgain:-","GAIN −");bb("audiobatchgain:+","GAIN +");bb("audiobatchmute","MUTE","orange");bb("audiobatchduplicate","DUP","purple");bb("audiobatchdelete","DELETE","red");bb("audioclipselectclear","CLEAR");bb("audioclipclose","CLOSE") end
 elseif phone then button("audioclipduplicate","DUPLICATE",x+16,by-45,96,36);button("audioclipdelete",sc.approvedAudioClipDeleteConfirm and"CONFIRM"or"DELETE",x+120,by-45,96,36);button("audioclipadd","ADD",x+224,by-45,96,36,"purple");button("audioclipclose","CLOSE",x+16,by,w-32,38)
 else button("audioclipduplicate","DUPLICATE",x+16,by,126,38);button("audioclipdelete",sc.approvedAudioClipDeleteConfirm and"CONFIRM DELETE"or"DELETE",x+152,by,136,38);button("audioclipadd","ADD CLIP",x+298,by,126,38,"purple");button("audioclipclose","CLOSE",x+w-142,by,126,38)end
end
local function fxMacrosDialog(sc,phone)
 hits={};local x,y,w,h=phone and 12 or 270,phone and 72 or 90,phone and 336 or 660,phone and 596 or 500
 rect(x,y,w,h,"panel",11,"stroke");text("FX MACROS",x+16,y+14,phone and 20 or 25,"text",w-32);text("Move several effect parameters from one performance control.",x+16,y+46,phone and 10 or 13,"muted",w-32)
 local st=sc.approvedFxMacroState or{rows={},index=0,targetLabel="NO TARGET",template="FILTER"};local rows=st.rows or{};local macro=st.macro
 text(tostring(st.targetLabel or"NO TARGET"),x+16,y+72,phone and 11 or 13,"cyan",w-32)
 local sy=y+96
 if macro then
  button("fxmacroprev","‹",x+16,sy,38,36);control(nil,string.format("%d/%d  %s",st.index or 1,#rows,tostring(macro.name or"MACRO")),x+60,sy,w-120,36);button("fxmacronext","›",x+w-54,sy,38,36)
  local pct=math.floor(math.max(0,math.min(1,tonumber(macro.value)or 0))*100+.5);local mapCount=#(macro.mappings or{})
  text("VALUE  "..pct.."%   /   "..mapCount.." MAPPING"..(mapCount==1 and""or"S"),x+16,sy+51,phone and 12 or 14,"muted",w-32)
  local vy=sy+76;button("fxmacrovalue:-","−",x+16,vy,42,36);control(nil,pct.."%",x+64,vy,phone and 76 or 94,36);button("fxmacrovalue:+","+",x+(phone and 146 or 164),vy,42,36);button("fxmacrozero","0%",x+(phone and 200 or 230),vy,phone and 38 or 56,36);button("fxmacrohalf","50%",x+(phone and 242 or 292),vy,phone and 42 or 62,36);button("fxmacrofull","100%",x+(phone and 288 or 360),vy,phone and 32 or 66,36)
  local my=vy+50;text("MAPPING",x+16,my+8,phone and 10 or 12,"muted",74)
  local mp=st.mapping;local label="NO MAPPINGS"
  if mp then label=string.upper(tostring(mp.targetType or"")).." / "..string.upper(tostring(mp.param or""));if mp.kind=="effect"then label=label.." / FX"end end
  button("fxmacromapprev","‹",x+92,my,34,34,nil,mapCount==0);control(nil,label,x+132,my,phone and 126 or 260,34);button("fxmacromapnext","›",x+(phone and 264 or 398),my,34,34,nil,mapCount==0)
  local ay=my+46;button("fxmacromapcurrent","MAP CURRENT FX PARAM",x+16,ay,phone and 190 or 244,36,"purple");button("fxmacromapremove","REMOVE MAP",x+(phone and 214 or 270),ay,phone and 106 or 122,36,nil,mapCount==0)
  local ey=ay+48;button("fxmacrorename","RENAME",x+16,ey,phone and 92 or 112,36);button("fxmacroduplicate","DUPLICATE",x+(phone and 116 or 138),ey,phone and 100 or 122,36);button("fxmacrodelete",sc.approvedFxMacroDeleteConfirm and"CONFIRM"or"DELETE",x+(phone and 224 or 270),ey,phone and 96 or 112,36)
 else
  rect(x+16,sy,w-32,104,"shadow",5,"stroke");text("NO FX MACROS YET",x+30,sy+23,phone and 16 or 20,"cyan",w-60);text("Choose a smart template below. It can build the required effects and mappings on the current target.",x+30,sy+56,phone and 11 or 13,"muted",w-60)
 end
 local ty=phone and(y+430)or(y+370);text("SMART TEMPLATE",x+16,ty-22,phone and 10 or 12,"muted",120);button("fxmacrotemplateprev","‹",x+16,ty,38,36);control(nil,tostring(st.template or"FILTER"),x+60,ty,phone and 126 or 210,36);button("fxmacrotemplatenext","›",x+(phone and 192 or 276),ty,38,36);button("fxmacrocreate",phone and"CREATE"or"CREATE SMART MACRO",x+(phone and 238 or 328),ty,phone and 82 or(w-344),36,"purple")
 button("fxmacroclose","CLOSE",x+16,phone and(y+538)or(y+446),w-32,38)
end
local function mixSnapshotsDialog(sc,phone,landscape)
 hits={}
 local rows=sc.approvedMixSnapshotRows or{};local idx=math.max(1,math.min(sc.approvedMixSnapshotIndex or 1,math.max(1,#rows)));local visible=math.min(6,#rows)
 if landscape then
  if sc.keyboard then
   rect(108,59,628,271,"panel",11,"stroke")
   text(sc.keyboardLabel or "NAME SNAPSHOT",133,81,24,"text",578)
   control(nil,sc.keyboardBuffer or "",133,130,578,64)
   button("keyboard_cancel","CANCEL",133,235,248,61,"panel2")
   button("keyboard_done","SAVE SNAPSHOT",395,235,316,61,"purple")
   return
  end
  rect(15,8,814,374,"panel",11,"stroke")
  text("MIX SNAPSHOTS",34,20,25,"text",420)
  text("Choose a saved mix, then apply it to the song.",35,53,15,"muted",770)
  for slot=1,visible do
   local selected=slot==idx;local col=(slot-1)%2;local row=math.floor((slot-1)/2)
   button("mixsnapshotselect:"..slot,(selected and "● " or "")..tostring(rows[slot].name),
    33+col*393,81+row*70,383,61,selected and "purple" or "panel2")
  end
  if visible==0 then text("No saved mixes. Capture the current mix to create a snapshot.",35,112,16,"muted",760)end
  button("mixsnapshotcapture","CAPTURE",33,304,145,60,"purple")
  button("mixsnapshotapply","APPLY SELECTED",188,304,165,60,nil,visible==0)
  button("mixsnapshotundo","UNDO",363,304,123,60)
  button("mixsnapshotdelete",sc.approvedMixDeleteConfirm and "CONFIRM DELETE" or "DELETE",496,304,150,60,nil,visible==0)
  button("mixsnapshotclose","BACK TO MIXER",656,304,153,60,"panel2")
  return
 end
 local x,y,w,h=phone and 12 or 292,phone and 93 or 139,phone and 336 or 616,phone and 520 or 430
 rect(x,y,w,h,"panel",11,"stroke");text("MIX SNAPSHOTS",x+16,y+15,phone and 20 or 25,"text",w-32);text("Capture mixer balance, routing and sends for fast A/B decisions.",x+16,y+49,phone and 11 or 13,"muted",w-32)
 for slot=1,visible do
  local selected=slot==idx
  button("mixsnapshotselect:"..slot,(selected and "● " or "")..tostring(rows[slot].name),
   x+16,y+88+(slot-1)*(phone and 49 or 43),w-32,phone and 48 or 36,selected and "purple" or "panel2")
 end
 if #rows==0 then text("No snapshots yet. Capture the current mix when you have a balance worth keeping.",x+18,y+120,phone and 13 or 15,"muted",w-36)end
 local by=phone and(y+394)or(y+356);if phone then button("mixsnapshotcapture","CAPTURE",x+16,by,96,48,"purple");button("mixsnapshotapply","APPLY",x+120,by,96,48,nil,#rows==0);button("mixsnapshotdelete",sc.approvedMixDeleteConfirm and"CONFIRM"or"DELETE",x+224,by,96,48,nil,#rows==0);button("mixsnapshotundo","UNDO",x+16,by+55,145,48);button("mixsnapshotclose","CLOSE",x+175,by+55,145,48)
 else button("mixsnapshotcapture","CAPTURE CURRENT",x+16,by,165,40,"purple");button("mixsnapshotapply","APPLY SELECTED",x+192,by,165,40,nil,#rows==0);button("mixsnapshotdelete",sc.approvedMixDeleteConfirm and"CONFIRM DELETE"or"DELETE",x+368,by,110,40,nil,#rows==0);button("mixsnapshotundo","UNDO APPLY",x+489,by,111,40);button("mixsnapshotclose","CLOSE",x+w-128,y+15,112,34)end
end
local function browserFiltersDialog(sc,phone)
 hits={};local x,y,w,h=phone and 12 or 292,phone and 72 or 92,phone and 336 or 616,phone and 596 or 500
 rect(x,y,w,h,"panel",11,"stroke");text("BROWSER FILTERS",x+16,y+14,phone and 20 or 25,"text",w-32);text("Find the right sound without crowding the main browser.",x+16,y+46,phone and 10 or 13,"muted",w-32)
 local st=sc.approvedBrowserFilterState or{};local rows={{"TYPE","KIND",st.kind or"ANY"},{"SUBCATEGORY","SUBCATEGORY",st.subcategory or"ANY"},{"TEMPO MATCH","BPM",st.bpm or"OFF"},{"KEY MATCH","KEY",st.key or"OFF"},{"LIBRARY VIEW","VIEW",st.view or"ALL"},{"SORT","SORT",st.sort or"NAME"}}
 local ry=y+82;local step=phone and 45 or 46
 for i,q in ipairs(rows)do local yy=ry+(i-1)*step;text(q[1],x+16,yy+9,phone and 10 or 12,"muted",phone and 88 or 130);local bx=x+(phone and 105 or 160);button("browserfilter:"..q[2]..":-","‹",bx,yy,34,32);control(nil,tostring(q[3]),bx+40,yy,phone and 136 or 224,32);button("browserfilter:"..q[2]..":".."+","›",bx+(phone and 182 or 270),yy,34,32)end
 local ty=ry+6*step+4;text("TAG / STYLE",x+16,ty+8,phone and 10 or 12,"muted",phone and 88 or 130);button("browserfiltertag",tostring(st.tag or"ANY"),x+(phone and 105 or 160),ty,phone and 216 or 304,34,"panel2")
 local by=ty+44;button("browserfiltersimilar",st.similar and st.similar~="OFF"and("SIMILAR: "..tostring(st.similar))or"FIND SIMILAR",x+16,by,w-32,36,"cyan",not st.selected)
 by=by+45;button("browserfilterfavorite","★ FAVORITE / UNFAVORITE",x+16,by,phone and 145 or 190,36,nil,not st.selected);button("browserfilterclear","CLEAR FILTERS",x+(phone and 175 or 216),by,phone and 145 or 190,36)
 if phone then button("browserfilterclose","CLOSE",x+16,y+538,w-32,38,"purple")else button("browserfilterclose","CLOSE",x+w-128,y+14,112,34,"purple")end
end
local SMART_CREATE_MODES={"DRUMS","CHORDS","MELODY","SAMPLE","LOOPS","LIVE PADS","BLANK"}
local SMART_DESCRIPTIONS={
 DRUMS="Start on the Grid with a ready drum-focused project.",CHORDS="Start from harmony. Chord Pads and the global chord lane open first.",MELODY="Start in Piano Roll with key-aware harmony ready.",SAMPLE="Pick a sound first, then place it into the project.",LOOPS="Browse tempo-aware loops and build around them.",["LIVE PADS"]="Play first. Capture a performance instead of drawing steps.",BLANK="An empty canvas with no generated musical material."
}
local focusedSheetFrame
local MULTI_FIELDS={{"ROOT","Root key","Root key"},{"LOW","Key low","Key low"},{"HIGH","Key high","Key high"},{"VLOW","Velocity low","Vel low"},{"VHIGH","Velocity high","Vel high"},{"GAIN","Gain","Gain"},{"TUNE","Tune","Tune"},{"GROUP","RR group","RR group"},{"RR","RR index","RR index"},{"MODE","Mode","Mode"},{"FILTER","Filter","Filter"}}
local function multisamplerValue(z,field)
 if not z then return"--"end;if field=="ROOT"then return tostring(z.rootKey or 60)elseif field=="LOW"then return tostring(z.keyLow or 0)elseif field=="HIGH"then return tostring(z.keyHigh or 127)elseif field=="VLOW"then return math.floor((z.velLow or 0)*127+.5).." / 127"elseif field=="VHIGH"then return math.floor((z.velHigh or 1)*127+.5).." / 127"elseif field=="GAIN"then return math.floor((z.gain or 1)*100+.5).."%"elseif field=="TUNE"then return string.format("%+d ct",math.floor(z.tune or 0))elseif field=="GROUP"then return(z.roundRobinGroup~=""and z.roundRobinGroup or"OFF")elseif field=="RR"then return tostring(z.roundRobinIndex or 1)elseif field=="MODE"then return tostring(z.sampler and z.sampler.mode or"GATE")elseif field=="FILTER"then return tostring(math.floor(z.sampler and z.sampler.filterCutoff or 18000)).." Hz"end;return"--"
end
local function multisamplerDialog(sc,phone,landscape)
 hits={};local st=sc.approvedMultisamplerState or{};local zones=st.zones or{};local z=st.zone
 if landscape then
  local x,y,w,h=102,41,730,341;rect(x,y,w,h,"panel",9,"stroke");text("MULTISAMPLER",x+13,y+8,18,"text",200);text("KEY · VELOCITY · ROUND ROBIN",x+218,y+12,10,"muted",260)
  button("multienable",st.enabled and"ON"or"OFF",x+504,y+7,60,27,st.enabled and"green"or"panel2");button("multiadd","+ SAMPLE",x+572,y+7,72,27,"purple");button("multiauto","AUTO",x+652,y+7,62,27,"cyan")
  text("ZONE",x+14,y+50,10,"muted");button("multi:ZONE:-","‹",x+56,y+42,32,29,nil,#zones==0);control(nil,(z and tostring(st.index).."/"..#zones.."  "..tostring(z.name)or"NO ZONES"),x+94,y+42,258,29);button("multi:ZONE:+","›",x+358,y+42,32,29,nil,#zones==0);button("multipreview","▶",x+402,y+42,55,29,nil,#zones==0);button("multidelete","DELETE",x+465,y+42,77,29,"panel2",#zones==0)
  local first=math.max(1,math.min(sc.approvedMultisamplerFieldFirst or 1,11));for slot=1,6 do local i=first+slot-1;local q=MULTI_FIELDS[i];if q then local col=(slot-1)%2;local row=math.floor((slot-1)/2);local rx=x+16+col*347;local ry=y+89+row*58;text(q[3] or q[2],rx,ry+8,10,"muted",88);button("multi:"..q[1]..":-","−",rx+94,ry,29,29,nil,not z);control(nil,multisamplerValue(z,q[1]),rx+128,ry,122,29);button("multi:"..q[1]..":+","+",rx+255,ry,29,29,nil,not z)end end
  button("multifieldprev","‹ FIELDS",x+16,y+278,86,29,nil,first<=1);text("FIELDS "..first.."-"..math.min(11,first+5),x+111,y+286,10,"muted",100);button("multifieldnext","FIELDS ›",x+220,y+278,86,29,nil,first>=11);button("multiclose","CLOSE",x+w-112,y+278,96,29,"purple");return
 end
 local x,y,w,h=phone and 10 or 185,phone and 62 or 72,phone and 340 or 830,phone and 618 or 570;rect(x,y,w,h,"panel",11,"stroke");text("MULTISAMPLER",x+16,y+13,phone and 20 or 25,"text",w-32);text("KEY ZONES · VELOCITY LAYERS · ROUND ROBIN",x+16,y+45,phone and 10 or 12,"muted",w-32)
 button("multienable",st.enabled and"INSTRUMENT ON"or"INSTRUMENT OFF",x+16,y+72,phone and 142 or 170,34,st.enabled and"green"or"panel2");button("multiadd","+ SELECTED SAMPLE",x+(phone and 166 or 198),y+72,phone and 158 or 190,34,"purple");button("multiauto","AUTO MAP",x+(phone and 16 or 400),y+(phone and 112 or 72),phone and 142 or 145,34,"cyan");button("multipreview","▶ PREVIEW",x+(phone and 166 or 557),y+(phone and 112 or 72),phone and 158 or 120,34,nil,#zones==0)
 if phone then
  text("ZONE "..tostring(st.index or 1).." / "..tostring(#zones),x+17,y+160,12,"cyan",100);button("multi:ZONE:-","‹",x+118,y+151,38,35,nil,#zones==0);button("multi:ZONE:+","›",x+164,y+151,38,35,nil,#zones==0);button("multidelete","DELETE",x+214,y+151,110,35,"panel2",#zones==0)
  text(z and tostring(z.name or"ZONE")or"ADD A SAMPLE OR AUTO MAP",x+17,y+197,13,"text",306)
  local first=math.max(1,math.min(sc.approvedMultisamplerFieldFirst or 1,11));for slot=1,5 do local q=MULTI_FIELDS[first+slot-1];if q then local ry=y+230+(slot-1)*56;text(q[2],x+17,ry+9,11,"muted",89);button("multi:"..q[1]..":-","−",x+111,ry,34,34,nil,not z);control(nil,multisamplerValue(z,q[1]),x+151,ry,123,34);button("multi:"..q[1]..":+","+",x+280,ry,34,34,nil,not z)end end
  button("multifieldprev","‹ FIELDS",x+17,y+516,105,32,nil,first<=1);text(first.."-"..math.min(11,first+4).." / 11",x+132,y+525,11,"muted",72);button("multifieldnext","FIELDS ›",x+211,y+516,113,32,nil,first>=11);button("multiclose","CLOSE",x+17,y+h-46,w-34,34,"purple")
 else
  rect(x+16,y+119,300,h-181,"panel2",7,"stroke");text("ZONES",x+28,y+132,13,"muted");local selected=st.index or 1
  local firstZone=math.max(1,math.min(sc.approvedMultisamplerZoneFirst or 1,math.max(1,#zones-5),selected))
  firstZone=math.max(firstZone,selected-5);sc.approvedMultisamplerZoneFirst=firstZone
  for slot=1,6 do local i=firstZone+slot-1;local q=zones[i];if q then local ry=y+157+(slot-1)*51;button("multizone:"..i,(i==(st.index or 1)and"● "or"")..tostring(q.name or("ZONE "..i)),x+27,ry,277,42,i==(st.index or 1)and"purple"or"panel2")end end
  button("multi:ZONE:-","‹ PREV",x+27,y+467,82,34,nil,#zones<2)
  text(selected.." / "..#zones,x+121,y+476,12,"muted",75)
  button("multi:ZONE:+","NEXT ›",x+211,y+467,93,34,nil,#zones<2)
  local fx=x+335;text("ZONE EDIT",fx,y+121,15,"text");text(z and(tostring(z.sample):match("([^/]+)$")or tostring(z.sample))or"NO ZONE SELECTED",fx,y+148,12,"cyan",w-400);for i,q in ipairs(MULTI_FIELDS)do local col=(i-1)%2;local row=math.floor((i-1)/2);local rx=fx+col*238;local ry=y+181+row*52;text(q[2],rx,ry+8,11,"muted",84);button("multi:"..q[1]..":-","−",rx+88,ry,29,32,nil,not z);control(nil,multisamplerValue(z,q[1]),rx+122,ry,80,32);button("multi:"..q[1]..":+","+",rx+207,ry,29,32,nil,not z)end;button("multidelete","DELETE ZONE",fx,y+h-49,160,34,"panel2",not z);button("multiclose","CLOSE",x+w-176,y+h-49,160,34,"purple")
 end
end

local function audioIntelligenceDialog(sc,phone)
 hits={};local x,y,w,h=focusedSheetFrame("AUDIO INTELLIGENCE",phone);local st=sc.approvedAudioIntelState or{};local a=st.analysis
 text(tostring(st.title or"SELECTED AUDIO"),x+16,y+49,phone and 12 or 15,"cyan",w-32)
 text("Offline local analysis. Converts clear pitched audio into ordinary editable project data.",x+16,y+78,phone and 10 or 12,"muted",w-32)
 button("audiointelanalyze",a and"RE-ANALYZE"or"ANALYZE AUDIO",x+16,y+119,w-32,42,"purple")
 if a then
  text("DETECTED",x+16,y+179,phone and 10 or 12,"muted");text(tostring(st.notes or 0).." NOTES  /  "..tostring(st.chords or 0).." CHORDS",x+16,y+200,phone and 14 or 18,"text",w-32)
  text("KEY / SCALE",x+16,y+238,phone and 10 or 12,"muted");text(tostring(st.key or"--").."  "..tostring(st.scale or"--"),x+16,y+259,phone and 14 or 18,"cyan",w-32)
  text("KEY CONFIDENCE  "..string.format("%d%%",math.floor((tonumber(st.confidence)or 0)*100+.5)),x+16,y+292,phone and 10 or 12,"muted",w-32)
  button("audiointelpiano","SEND TO PIANO",x+16,y+(phone and 349 or 337),phone and 145 or 220,40,"purple")
  button("audiointelharmony","SEND TO HARMONY",x+(phone and 175 or 248),y+(phone and 349 or 337),phone and 145 or 220,40,"cyan")
  button("audiointelkey","USE DETECTED KEY",x+16,y+(phone and 399 or 387),w-32,38,"panel2")
  if st.truncated then text("Long source: analyzed the bounded opening window for phone-safe performance.",x+16,y+(phone and 454 or 438),phone and 9 or 11,"muted",w-32)end
 else
  text("Use this for melody/bass transcription, key detection and chord-lane suggestions.",x+16,y+190,phone and 11 or 13,"muted",w-32)
  text("For dense full mixes, an optional ML backend can later replace this fallback without changing your workflow.",x+16,y+240,phone and 10 or 12,"muted",w-32)
 end
 button("audiointelclose","CLOSE",x+16,y+(phone and 522 or 447),w-32,38)
end

local function smartCreateDialog(sc,phone)
 hits={};local x,y,w,h=phone and 12 or 258,phone and 62 or 92,phone and 336 or 684,phone and 610 or 516
 rect(x,y,w,h,"panel",11,"stroke");text(sc.project and"SESSION STARTER"or"SMART CREATE",x+16,y+14,phone and 21 or 27,"text",w-32)
 if sc.project then
  text("Build an editable starting idea inside this project / nothing is flattened or locked.",x+16,y+48,phone and 10 or 13,"muted",w-32)
  text("Creates normal Drum, Chord, Bass and Lead patterns using your project key/tempo.",x+16,y+82,phone and 10 or 12,"muted",w-32)
  text("STYLE",x+16,y+143,phone and 11 or 13,"muted",phone and 92 or 142);local sx=x+(phone and 119 or 170);button("smartstarter:-","‹",sx,y+134,34,34);control(nil,tostring(sc.approvedSessionStarterStyle or"FESTIVAL"),sx+40,y+134,phone and 132 or 250,34);button("smartstarter:+","›",sx+(phone and 178 or 296),y+134,34,34)
  rect(x+16,y+192,w-32,phone and 178 or 160,"shadow",5,"stroke");text("BEGINNER SAFE / PRO EDITABLE",x+30,y+210,phone and 13 or 16,"cyan",w-60);paragraph("Starter parts become ordinary Grid / Piano / Ideas / Arrangement material. Change every note, drum hit, sound, clip, effect and automation afterward.",x+30,y+242,phone and 11 or 13,"muted",w-60,16,6)
  button("smartstarterrun","CREATE EDITABLE STARTER IDEA",x+16,y+(phone and 406 or 382),w-32,44,"purple");button("smartclose","CLOSE",x+16,y+(phone and 522 or 447),w-32,38)
 else
  text("How do you want to start? You can use every workspace afterward.",x+16,y+48,phone and 10 or 13,"muted",w-32)
  local modes=sc.approvedSmartCreateModes or SMART_CREATE_MODES;for i,mode in ipairs(modes)do local col=phone and 0 or((i-1)%2);local row=phone and(i-1)or math.floor((i-1)/2);local bw=phone and(w-32)or((w-46)/2);local yy=y+86+row*(phone and 67 or 92);local xx=x+16+(phone and 0 or col*(bw+14));button("smartmode:"..mode,mode,xx,yy,bw,phone and 39 or 42,i==1 and"purple"or"panel2");if not phone then paragraph(SMART_DESCRIPTIONS[mode],xx+5,yy+49,10,"muted",bw-10,13,2)end end
  if phone then text("Pick a starting point. Project Setup opens next for BPM, key and template details.",x+18,y+557,10,"muted",w-36)end
  button("smartclose","CLOSE",phone and(x+16)or(x+w-130),phone and(y+568)or(y+h-48),phone and(w-32)or 114,36)
 end
end
local function ideasDialog(sc,phone)
 hits={};local x,y,w,h=phone and 12 or 244,phone and 62 or 82,phone and 336 or 712,phone and 610 or 538
 rect(x,y,w,h,"panel",11,"stroke");text("IDEAS / SCENES",x+16,y+14,phone and 20 or 26,"text",w-32);text("Develop ideas, then arrange them into a song.",x+16,y+47,phone and 10 or 13,"muted",w-32)
 local rows=sc.project and sc.project.scenes or{};local idx=math.max(1,math.min(sc.approvedIdeaIndex or 1,math.max(1,#rows)));local visible=phone and 5 or 6;local first=math.max(1,math.min(idx-2,math.max(1,#rows-visible+1)))
 for slot=1,visible do local ri=first+slot-1;local q=rows[ri];if q then local yy=y+82+(slot-1)*(phone and 46 or 43);button("ideaselect:"..ri,(ri==idx and"● "or"")..tostring(q.name or("IDEA "..ri)).."  ·  "..tostring(q.bars or 4).." bars",x+16,yy,w-32,phone and 38 or 36,ri==idx and"purple"or"panel2")end end
 if #rows==0 then text("NO IDEAS YET",x+18,y+126,17,"cyan");text("Create a project or make a first scene in Grid / Pads / Piano Roll.",x+18,y+160,12,"muted",w-36)end
 local by=phone and(y+327)or(y+352);if phone then
  button("ideaduplicate","DUPLICATE",x+16,by,145,38,nil,#rows==0);button("ideavariant","B VARIATION",x+175,by,145,38,"cyan",#rows==0)
  button("idearename","RENAME",x+16,by+47,145,38,nil,#rows==0);button("ideaplace","ADD TO SONG",x+175,by+47,145,38,"purple",#rows==0)
  text("SONG BUILDER",x+16,by+101,11,"muted");button("ideastyle:-","‹",x+16,by+120,38,36);control(nil,tostring(sc.approvedSongBuilderStyle or"EDM"),x+60,by+120,216,36);button("ideastyle:+","›",x+282,by+120,38,36)
  button("ideabuild","BUILD SONG",x+16,by+165,145,38,"purple",#rows==0);button("ideaopenperform","PERFORM",x+175,by+165,145,38,nil,#rows==0);button("scenesettings","SCENE SETTINGS",x+16,by+212,145,38,"cyan",#rows==0);button("ideaclose","CLOSE",x+175,by+212,145,38)
 else
  button("ideaduplicate","DUPLICATE IDEA",x+16,by,150,38,nil,#rows==0);button("ideavariant","MAKE B VARIATION",x+176,by,170,38,"cyan",#rows==0);button("idearename","RENAME",x+356,by,110,38,nil,#rows==0);button("ideaplace","ADD TO ARRANGE",x+476,by,220,38,"purple",#rows==0)
  text("SONG BUILDER",x+16,by+59,12,"muted");button("ideastyle:-","‹",x+118,by+50,38,36);control(nil,tostring(sc.approvedSongBuilderStyle or"EDM"),x+162,by+50,188,36);button("ideastyle:+","›",x+356,by+50,38,36);button("ideabuild","BUILD SONG FROM IDEAS",x+405,by+50,211,36,"purple",#rows==0);button("ideaopenperform","PERFORM IDEAS",x+16,by+100,170,36);button("scenesettings","SCENE SETTINGS",x+198,by+100,170,36,"cyan",#rows==0);button("ideaclose","CLOSE",x+w-130,by+100,114,36)
 end
end
focusedSheetFrame=function(titleText,phone,h)
 hits={};local x,y,w=phone and 12 or 270,phone and 72 or 94,phone and 336 or 660;h=h or(phone and 596 or 490);rect(x,y,w,h,"panel",11,"stroke");text(titleText,x+16,y+14,phone and 20 or 25,"text",w-32);return x,y,w,h
end
local function sheetChooser(label,value,x,y,w,phone,minus,plus)
 text(label,x,y+9,phone and 11 or 13,"muted",phone and 92 or 142);local bx=x+(phone and 103 or 154);button(minus,"‹",bx,y,34,34);control(nil,tostring(value),bx+40,y,phone and 136 or 250,34);button(plus,"›",bx+(phone and 182 or 296),y,34,34)
end
local function generatorDialog(sc,phone)
 local x,y,w,h=focusedSheetFrame("RHYTHM GENERATOR",phone);local st=sc.approvedGeneratorState or{};text("Generate ordinary editable Grid steps.",x+16,y+48,phone and 10 or 13,"muted",w-32);text("LANE  "..tostring(st.lane or"LANE").."  /  "..tostring(st.steps or 16).." STEPS",x+16,y+78,phone and 12 or 15,"cyan",w-32)
 sheetChooser("HITS",st.hits or 4,x+16,y+115,w-32,phone,"generator:HITS:-","generator:HITS:+");sheetChooser("ROTATION",st.rotation or 0,x+16,y+164,w-32,phone,"generator:ROTATION:-","generator:ROTATION:+");sheetChooser("DENSITY",tostring(st.density or 100).."%",x+16,y+213,w-32,phone,"generator:DENSITY:-","generator:DENSITY:+")
 text("EUCLIDEAN evenly distributes hits. MUTATE keeps the lane editable and creates a controlled variation.",x+16,y+272,phone and 10 or 12,"muted",w-32)
 button("generatorapply","APPLY EUCLIDEAN",x+16,y+(phone and 354 or 337),phone and 145 or 250,42,"purple");button("generatormutate","MUTATE CURRENT",x+(phone and 175 or 282),y+(phone and 354 or 337),phone and 145 or 250,42,"cyan");button("generatorclose","CLOSE",x+16,y+(phone and 522 or 397),w-32,38)
end
local function stepLocksDialog(sc,phone)
 local x,y,w,h=focusedSheetFrame("STEP PARAMETER LOCKS",phone);local st=sc.approvedStepLockState or{};local locks=st.locks or{};local param=st.param or"filter.cutoff";local v=locks[param];local shown=v==nil and"UNSET"or(param=="filter.cutoff"and string.format("%.0f Hz",v)or string.format("%.2f",v));text(tostring(st.laneName or"LANE").." / STEP "..tostring(st.stepIndex or 1),x+16,y+50,phone and 12 or 15,"cyan",w-32);text("One step can override the normal track/effect value without drawing a full automation lane.",x+16,y+79,phone and 10 or 12,"muted",w-32)
 sheetChooser("PARAMETER",param,x+16,y+135,w-32,phone,"lockparam:-","lockparam:+");sheetChooser("LOCK VALUE",shown,x+16,y+190,w-32,phone,"lockvalue:-","lockvalue:+")
 button("lockclear","CLEAR THIS STEP'S LOCKS",x+16,y+(phone and 294 or 270),w-32,42,"panel2");button("lockclose","CLOSE",x+16,y+(phone and 522 or 397),w-32,38,"purple")
end
local function sceneSettingsDialog(sc,phone)
 local x,y,w,h=focusedSheetFrame("SCENE SETTINGS",phone);local st=sc.approvedSceneSettingsState or{};local q=st.scene or{};text(tostring(q.name or"SCENE"),x+16,y+50,phone and 13 or 17,"cyan",w-32)
 button("scenetransitions",sc.transitionSettings and "SCENE SETTINGS" or "TRANSITIONS",x+w-157,y+42,141,32,"cyan")
 if sc.transitionSettings then
  local scenes=sc.project.scenes or{};local names={};local first
  for _,row in ipairs(scenes)do names[row.id]=row.name;if row.id~=q.id then first=first or row.id end end
  local dest=sc.transitionDestination
  if not names[dest] or dest==q.id then dest=q.followDestination or first end
  local rule=q.transitions and q.transitions[dest] or{}
  text("FROM "..tostring(q.name or "SCENE"),x+16,y+94,14,"cyan",w-32)
  sheetChooser("DESTINATION",names[dest]or "NO OTHER SCENE",x+16,y+131,w-32,phone,"transition:DEST:-","transition:DEST:+")
  sheetChooser("BRIDGE",names[rule.bridgeId]or "DIRECT",x+16,y+183,w-32,phone,"transition:BRIDGE:-","transition:BRIDGE:+")
  sheetChooser("LIGHT PICKUP",tostring(rule.light or "NONE"):upper(),x+16,y+235,w-32,phone,"transition:LIGHT:-","transition:LIGHT:+")
  button("transition:USE:+","FOLLOW "..tostring(names[dest] or "DESTINATION"),x+16,y+294,w-32,38,"purple",not dest)
  text("CURRENT FOLLOW / "..tostring(q.followAction=="NAMED" and names[q.followDestination] or q.followAction or "NONE"),x+16,y+349,12,"muted",w-32)
  button("scenesettingsclose","CLOSE",x+16,y+(phone and 541 or 397),w-32,38,"purple");return
 end
 local rows={{"SCENE",tostring(st.index or 1).." / "..tostring(st.count or 1),"SCENE"},{"LAUNCH",st.launch or"PROJECT","LAUNCH"},{"FOLLOW",st.follow or"NONE","FOLLOW"},{"REPEATS",st.repeats or 1,"REPEATS"},{"TEMPO",st.tempo and(string.format("%.1f BPM",st.tempo))or"PROJECT","TEMPO"},{"METER",st.meter or"PROJECT","METER"},{"ENERGY",string.format("%d%%",math.floor((st.energy or .5)*100+.5)),"ENERGY"}}
 local base=y+84;for i,row in ipairs(rows)do sheetChooser(row[1],row[2],x+16,base+(i-1)*(phone and 49 or 43),w-32,phone,"scenesetting:"..row[3]..":-","scenesetting:"..row[3]..":+")end
 local by=base+#rows*(phone and 49 or 43)+8;if phone then button("scenetempoproject","USE PROJECT TEMPO",x+16,by,w-32,34,"panel2");button("sceneclips","CLIP SLOTS / LAUNCHER",x+16,by+42,w-32,34,"cyan");button("scenesettingsclose","CLOSE",x+16,y+541,w-32,38,"purple")else button("scenetempoproject","USE PROJECT TEMPO",x+16,by,180,36,"panel2");button("sceneclips","CLIP SLOTS / LAUNCHER",x+206,by,250,36,"cyan");button("scenesettingsclose","CLOSE",x+w-132,by,116,36,"purple")end
end
local function clipLauncherDialog(sc,phone)
 local x,y,w,h=focusedSheetFrame("CLIP LAUNCHER",phone);local st=sc.approvedClipLauncherState or{};local scene=st.scene or{};local tr=st.track or{};local pat=st.pattern or{};local cfg=st.settings or{}
 text("Live-linked clip slots / launch state and Follow are stored per scene + track.",x+16,y+49,phone and 10 or 12,"muted",w-32)
 sheetChooser("SCENE",tostring(scene.name or"NO SCENE"),x+16,y+86,w-32,phone,"cliplauncher:SCENE:-","cliplauncher:SCENE:+")
 sheetChooser("TRACK",tostring(tr.name or"NO TRACK"),x+16,y+129,w-32,phone,"cliplauncher:TRACK:-","cliplauncher:TRACK:+")
 sheetChooser("PATTERN",tostring(pat.name or"NO PATTERN"),x+16,y+172,w-32,phone,"cliplauncher:PATTERN:-","cliplauncher:PATTERN:+")
 local state=tostring(st.clipStatus or"EMPTY");text("SLOT STATE",x+16,y+218,phone and 10 or 12,"muted",90);control(nil,state,x+(phone and 106 or 120),y+210,phone and 214 or 230,32);text("LINK  "..tostring(st.assigned or"UNASSIGNED"),x+16,y+247,phone and 9 or 11,"muted",w-32)
 sheetChooser("QUANTIZE",tostring(cfg.launchQuantize or"PROJECT"),x+16,y+272,w-32,phone,"cliplauncher:QUANT:-","cliplauncher:QUANT:+")
 sheetChooser("FOLLOW",tostring(cfg.followAction or"NONE"),x+16,y+315,w-32,phone,"cliplauncher:FOLLOW:-","cliplauncher:FOLLOW:+")
 sheetChooser("REPEATS",tostring(cfg.followRepeats or 1),x+16,y+358,w-32,phone,"cliplauncher:REPEATS:-","cliplauncher:REPEATS:+")
 button("cliplauncherassign","ASSIGN",x+16,y+407,phone and 92 or 150,38,"purple",not(st.scene and st.track and st.pattern));button("cliplauncherlaunch","LAUNCH",x+(phone and 116 or 176),y+407,phone and 94 or 150,38,"cyan",not(st.scene and st.track and(st.assigned or st.pattern)));button("cliplauncherstop","STOP",x+(phone and 218 or 336),y+407,phone and 102 or 150,38,"orange",not(st.scene and st.track))
 button("cliplauncherclose","CLOSE",x+16,y+(phone and 522 or 454),w-32,38)
end
local function timingToolsDialog(sc,phone)
 local x,y,w,h=focusedSheetFrame("TEMPO / METER LANE",phone);local st=sc.approvedTimingState or{};text("PLAYHEAD  BAR "..string.format("%.2f",(st.bar or 0)+1),x+16,y+52,phone and 12 or 15,"cyan",w-32);text("Timing points live in Arrange and are used by the real render/playback timeline.",x+16,y+82,phone and 10 or 12,"muted",w-32)
 sheetChooser("TEMPO",string.format("%.1f BPM",st.bpm or 120),x+16,y+137,w-32,phone,"timingtempo:-","timingtempo:+");sheetChooser("METER",st.meter or"4/4",x+16,y+190,w-32,phone,"timingmeter:-","timingmeter:+")
 button("timingcleartempo","CLEAR TEMPO POINT HERE",x+16,y+(phone and 278 or 267),w-32,38);button("timingclearmeter","CLEAR METER POINT HERE",x+16,y+(phone and 326 or 313),w-32,38);button("timingclose","CLOSE",x+16,y+(phone and 522 or 397),w-32,38,"purple")
end
local function modulationDialog(sc,phone)
 local x,y,w,h=focusedSheetFrame("MODULATION",phone);local st=sc.approvedModulationState or{};text(tostring(st.label or"NO TARGET"),x+16,y+50,phone and 12 or 15,"cyan",w-32);text("Sine / triangle / square / saw / deterministic random modulation renders into export.",x+16,y+79,phone and 10 or 12,"muted",w-32)
 sheetChooser("PARAMETER",st.param or"filter.cutoff",x+16,y+128,w-32,phone,"mod:PARAM:-","mod:PARAM:+");sheetChooser("SHAPE",st.shape or"SINE",x+16,y+177,w-32,phone,"mod:SHAPE:-","mod:SHAPE:+");sheetChooser("RATE",string.format("%.2f Hz",st.rate or .5),x+16,y+226,w-32,phone,"mod:RATE:-","mod:RATE:+");sheetChooser("DEPTH",string.format("%d%%",math.floor((st.depth or .25)*100+.5)),x+16,y+275,w-32,phone,"mod:DEPTH:-","mod:DEPTH:+")
 local count=st.count or 0;text("MODULATORS ON TARGET  "..count,x+16,y+331,phone and 11 or 13,"muted",w-32);if count>0 then button("mod:SELECT:-","‹",x+16,y+353,38,35);control(nil,tostring(st.currentLabel or("MOD "..tostring(st.index or 1))),x+60,y+353,phone and 180 or 390,35);button("mod:SELECT:+","›",x+w-54,y+353,38,35)end
 button("modadd","ADD MODULATOR",x+16,y+(phone and 419 or 400),phone and 145 or 244,39,"purple");button("modremove","REMOVE SELECTED",x+(phone and 175 or 276),y+(phone and 419 or 400),phone and 145 or 244,39,nil,count==0);button("modclose","CLOSE",x+16,y+(phone and 522 or 447),w-32,38)
end
local function musicalToolsDialog(sc,phone)
 local x,y,w,h=focusedSheetFrame("MUSICAL TOOLS CHAIN",phone);local st=sc.approvedMusicalToolsState or{};local rows=st.rows or{};text("Transform or generate MIDI, then COMMIT it to ordinary editable Piano Roll notes.",x+16,y+49,phone and 10 or 12,"muted",w-32)
 local yy=y+91;for i,q in ipairs(rows)do local active=i==(st.index or 1);button(active and nil or("musicalselect:"..i),(active and"● "or"")..tostring(q.type).."  "..(q.enabled==false and"OFF"or"ON"),x+16,yy+(i-1)*(phone and 46 or 43),w-32,phone and 38 or 36,active and"purple"or"panel2")end
 local by=yy+#rows*(phone and 46 or 43)+10;button("musicalprev","‹",x+16,by,40,36);button("musicaltoggle",st.tool and(st.tool.enabled==false and"ENABLE"or"DISABLE")or"TOGGLE",x+66,by,phone and 105 or 170,36,"cyan",not st.tool);button("musicalnext","›",x+(phone and 181 or 246),by,40,36);button("musicalup","MOVE UP",x+(phone and 231 or 302),by,phone and 89 or 100,36,nil,not st.tool)
 if not phone then button("musicaldown","MOVE DOWN",x+412,by,100,36,nil,not st.tool)else button("musicaldown","MOVE DOWN",x+16,by+46,145,36,nil,not st.tool)end
 button("musicalcommit","COMMIT TO EDITABLE NOTES",phone and(x+175)or(x+16),phone and(by+46)or(by+48),phone and 145 or 330,40,"purple",#rows==0);button("musicalclose","CLOSE",phone and(x+16)or(x+w-132),phone and(y+541)or(by+48),phone and(w-32)or 116,40)
end
local function recordSetupDialog(sc,phone)
 hits={};local x,y,w,h=phone and 12 or 252,phone and 68 or 72,phone and 336 or 696,phone and 600 or 548
 rect(x,y,w,h,"panel",11,"stroke");text("RECORD SETUP",x+16,y+14,phone and 20 or 25,"text",w-32);text("Auto records in the active editor.",x+16,y+46,phone and 10 or 12,"muted",w-32)
 local p=sc.project or{};local r=p.recordSettings or{target="AUTO",countInBars=1,preRollBars=0,punchEnabled=false,punchInBar=0,punchOutBar=4,loopTakes=true,retrospective=true};local a=p.automationSettings or{mode="TOUCH",thinMs=80,touchReturnMs=250}
 local function chooser(label,value,yy,minusId,plusId)
  text(label,x+16,yy+9,phone and 10 or 12,"muted",phone and 92 or 126);local bx=x+(phone and 104 or 150);button(minusId,"‹",bx,yy,36,34);control(nil,tostring(value),bx+42,yy,phone and 126 or 290,34);button(plusId,"›",x+w-52,yy,36,34)
 end
 chooser("TARGET",r.target or"AUTO",y+78,"recordtargetprev","recordtargetnext")
 chooser("AUTO MODE",a.mode or"TOUCH",y+116,"recordautomodeprev","recordautomodenext")
 chooser("COUNT-IN",tostring(r.countInBars or 1).." bars",y+154,"recordadj:COUNT:-","recordadj:COUNT:+")
 chooser("PRE-ROLL",tostring(r.preRollBars or 0).." bars",y+192,"recordadj:PREROLL:-","recordadj:PREROLL:+")
 button("recordadj:PUNCH:+",r.punchEnabled and"PUNCH ON"or"PUNCH OFF",x+16,y+234,phone and 98 or 126,32,r.punchEnabled and"orange"or"panel2")
 control(nil,string.format("IN %.2f / OUT %.2f",tonumber(r.punchInBar)or 0,tonumber(r.punchOutBar)or 4),x+(phone and 122 or 154),y+234,phone and 198 or 316,32)
 button("recordadj:PUNCH_IN:-","IN −",x+16,y+272,phone and 70 or 82,30);button("recordadj:PUNCH_IN:+","IN +",x+(phone and 92 or 106),y+272,phone and 70 or 82,30);button("recordadj:PUNCH_OUT:-","OUT −",x+(phone and 168 or 202),y+272,phone and 70 or 82,30);button("recordadj:PUNCH_OUT:+","OUT +",x+(phone and 244 or 298),y+272,phone and 76 or 82,30)
 button("recordadj:LOOP_TAKES:+",r.loopTakes~=false and"LOOP TAKES ON"or"LOOP TAKES OFF",x+16,y+308,phone and 145 or 220,32,r.loopTakes~=false and"purple"or"panel2");button("recordretro",r.retrospective~=false and"CAPTURE LAST PLAY"or"RETRO OFF",x+(phone and 175 or 250),y+308,phone and 145 or 220,32,"cyan")
 local tracks=p.tracks or{};local idx=math.max(1,math.min(#tracks>0 and#tracks or 1,tonumber(sc.approvedRecordTrackIndex)or 1));local tr=tracks[idx]
 text("TRACK ARM / MONITOR",x+16,y+350,phone and 11 or 13,"muted",w-32)
 if tr then
  button("recordtrackprev","‹",x+16,y+372,36,32,nil,idx<=1);control(nil,string.format("%d/%d  %s",idx,#tracks,tostring(tr.name or"TRACK")),x+58,y+372,phone and 178 or 330,32);button("recordtracknext","›",x+(phone and 242 or 396),y+372,36,32,nil,idx>=#tracks)
  button("recordarm:"..idx,tr.arm and"ARMED"or"ARM",x+16,y+410,phone and 112 or 154,34,tr.arm and"red"or"panel2");button("recordmonitor:"..idx..":+","MONITOR "..tostring(tr.monitor or"AUTO"),x+(phone and 142 or 184),y+410,phone and 178 or 250,34,"panel2")
 else text("NO TRACKS",x+18,y+382,phone and 13 or 15,"muted",w-36)end
 text(string.format("AUTOMATION %s / thinning %dms / touch return %dms",tostring(a.mode or"TOUCH"),tonumber(a.thinMs)or 80,tonumber(a.touchReturnMs)or 250),x+16,y+454,phone and 9 or 11,sc.automationRecording and"orange"or"muted",w-32)
 if (r.target or"AUTO")=="AUDIO"then text("HOST NOTE: external audio input is unavailable unless Gen1Recomp exposes a safe capture API.",x+16,y+474,phone and 9 or 11,"orange",w-32)else text(phone and "Touch returns. Latch holds. Write replaces." or "Read plays lanes. Touch returns. Latch holds. Write replaces.",x+16,y+474,phone and 9 or 11,"muted",w-32)end
 button("recordsetupclose","CLOSE",x+16,y+(phone and 526 or 496),w-32,38,"purple")
end

local function busyProgress(sc,phone)
 local job=sc.publishJob or sc.lightshowJob or sc.masterJob or sc.freezeJob or sc.preflightJob
 if not job then return end
 -- Do not expose editable controls while a long job is committing to storage.
 hits={}
 local x,y,w,h=phone and 17 or 339,phone and 245 or 225,phone and 326 or 523,phone and 180 or 220
 rect(x,y,w,h,"panel",10,"stroke")
 text("WORKING / PLEASE WAIT",x+16,y+20,phone and 17 or 22,"text",w-32)
 local pct=math.floor(math.max(0,math.min(1,tonumber(job.progress)or 0))*100)
 text(tostring(job.stageLabel or sc.status or"PROCESSING"),x+18,y+70,phone and 13 or 15,"muted",w-36)
 rect(x+18,y+120,w-36,14,"shadow",3)
 rect(x+18,y+120,(w-36)*pct/100,14,"purple",3)
 text(tostring(pct).."%",x+18,y+144,phone and 12 or 16,"muted")
end
-- One authoritative input owner for every blocking sheet/modal. The visual
-- compositor can draw the base workspace first, but none of those covered
-- controls are allowed to remain in the active pointer table. Keeping this
-- centralized prevents a new dialog from accidentally becoming click-through
-- just because its local draw function forgot `hits={}`.
local BLOCKING_INPUT_KEYS={
 "projectSwitchConfirm","exitConfirm","keyboard","projectImportModal","exportModal","approvedExportDetails","approvedWorkspaceMenu","approvedWorkspaceTools",
 "approvedAddTrack",
 "stepDetail","approvedMixerEffect","approvedMixerRoute","approvedRecordSetup","approvedLoopLibrary","approvedSynthPatchLibrary","approvedSynthDesign",
 "approvedSmartCreate","approvedIdeas","approvedBrowserFilters","approvedMultisampler","approvedAudioIntel",
 "approvedPadTools","approvedPianoTools","approvedPatternTools","approvedMixSnapshots",
 "approvedAudioClipTools","approvedTakeManager","approvedFxMacros","approvedGenerator",
 "approvedStepLocks","approvedSceneSettings","approvedClipLauncher","approvedTimingTools","approvedModulation",
 "approvedMusicalTools"
}
local function blockingInputOwner(sc)
 if not sc then return nil end
 if sc.publishJob or sc.lightshowJob or sc.masterJob or sc.freezeJob or sc.preflightJob then return "busyJob" end
 for i=1,#BLOCKING_INPUT_KEYS do local k=BLOCKING_INPUT_KEYS[i];if sc[k] then return k end end
 return nil
end
local function liveInputOwner(sc)
 local blocking=blockingInputOwner(sc)
 if blocking then return "modal:"..blocking end
 if sc and sc.wizard then return "page:wizard" end
 return "page:"..tostring(sc and(sc.approvedTab or sc.tab)or"")
end


-- Pass188 compact-landscape shell. This is intentionally not the desktop page
-- squeezed into a phone and not the portrait page rotated 90 degrees. Controls
-- are authored in an 844x390 virtual surface with finger-sized targets.
local function landscapeHeader(sc,title)
 rect(0,0,LANDSCAPE_W,LANDSCAPE_H,"bg");U.case(LANDSCAPE_W,54)
 U.lens(8,25,95)
 rect(112,3,383,46,"top",5,"edge")
 hits[#hits+1]={id="home",x=5,y=4,w=103,h=45,strictTouch=true}
 -- The old seven-button header had no room for project state and painted
 -- feedback across the bottom of the piano keyboard, mixer paging and FX.
 -- The new header gives status its own line while all four transport keys
 -- remain persistent. Record Setup lives in Commands / Record.
 text(title or "Poke DAW",121,7,17,"text",216)
 local p=sc.project
 if p then
  text(tostring(p.title or"MY BEAT"),121,31,11,"muted",99)
  text(tostring((sc.approvedTab=="PERFORM" and sc.approvedPerformBpm) or p.bpm or 128),224,31,11,"cyan",32)
  text(p.dirty and"UNSAVED"or"SAVED",264,31,11,p.dirty and"orange"or"green",74)
  local mixerBank=title=="MIXER / FX" and not sc.proMixFocus
  local status=U.studioStatus(sc.status)
  if status=="" and not mixerBank then U.screen(351,8,137,37);U.dial(U.clockText(sc),360,18,16,"lcdInk",119) end
  if status~="" then
   if mixerBank then text(status,224,9,10,"cyan",136) else text(status,346,31,10,"cyan",145)end
  end
  if mixerBank then button("mixsnapshots","A/B SNAPSHOTS",367,1,125,51,"panel2")end
  transportButton(sc,"stop","■",500,8,39,38,false)
  transportButton(sc,"play","▶",542,8,39,38,false)
  transportButton(sc,"record","●",584,8,39,38,false)
  transportButton(sc,"loop","↻",626,8,39,38,false)
 else
  text("WRITE  ·  ARRANGE  ·  MIX  ·  MASTER  ·  EXPORT",121,31,10,"muted",350)
 end
 button("workspacetools","☷",672,8,39,38,"cyan",not sc.project)
 if sc.arrangeReturn and sc.project and
  (not sc.arrangeReturn.project or sc.arrangeReturn.project==sc.project)then
   button('returnarrange','SONG',713,8,43,38,'cyan')
 else button("studio_back","‹",716,8,39,38,"panel2")end
 button("studio_exit","Exit",759,8,75,38,"panel2")
end
local LAND_NAV={{"advnav:7","SONG"},{"advnav:5","PIANO"},{"grid","DRUMS"},{"mixernav","MIXER"},{"advnav:9","FX"},{"sampler","SOUNDS"},{"workspacemenu","MORE"}}
local function landscapeRail(sc,active)
 rect(0,54,103,336,"top");rect(102,54,1,336,"stroke")
 for i,row in ipairs(LAND_NAV)do
  local yy=61+(i-1)*45
  button(row[1],row[2],8,yy,87,38,(active==row[1])and"purple"or"panel2")
 end
end
local function landscapeBase(sc,title,active)
 landscapeHeader(sc,title);landscapeRail(sc,active)
end
local function landscapeMode(sc)
 landscapeBase(sc,"INSTRUMENTS / EDITORS","mode")
 local cards={{"grid","DRUM SEQUENCER","purple"},{"pads","LIVE PADS","orange"},{"synth","SYNTH / KEYS","cyan"},{"advnav:5","PIANO ROLL","pink"}}
 for i,q in ipairs(cards)do local col=(i-1)%2;local row=math.floor((i-1)/2);local x=126+col*347;local y=82+row*130
  rect(x,y,326,111,"panel",10,"stroke");text(q[2],x+18,y+17,19,"text",284)
  text(({"PROGRAM RHYTHMS","PLAY / RECORD LIVE","DESIGN SOUNDS","EDIT NOTES / CHORDS"})[i],x+18,y+50,11,"muted",270)
  button(q[1],"OPEN",x+217,y+62,91,36,q[3])
 end
 text("Every editor works on the same project. Nothing needs exporting between workspaces.",126,352,11,"green",680)
end
local function landscapeHome(sc)
 if sc.approvedMobileMode then landscapeMode(sc);return end
 landscapeBase(sc,"Poke DAW","home")
 local p=sc.project
 text(p and U.projectName(p) or "Start a session",121,70,20,"text",390)
 if p then
  homeButton("workflowmode",p.mode=="advanced" and "Pro mode" or "Beginner",525,61,123,41,"panel2")
  homeButton("project_save","Save",656,61,82,41,"cyan")
 else
  homeButton("templates","Templates",607,61,131,41,"panel3")
 end
 homeButton("project_new","+ New",746,61,82,41,"purple")
 for i,q in ipairs(p and U.homeStages or U.homeLanes)do
  U.sessionTile(q,121+(i-1)%2*358,114+math.floor((i-1)/2)*79,348,71,false)
 end
 if p then
  homeButton("addtrack","+ Add track",121,278,171,43,"purple")
  homeButton("smartcreate","Smart Create",300,278,171,43,"panel2")
  homeButton("performhome","Perform",479,278,170,43,"panel2")
  homeButton("advnav:11","Light FX",657,278,171,43,"panel2")
 else
  homeButton("smartcreate","Smart Create",121,278,202,43,"purple")
  if sc.recent and sc.recent[1] then U.recentSessions(sc,333,269,495,1)
  else homeButton("project_import","Import project",333,278,495,43,"panel3") end
 end
 homeButton("mode","Instruments",121,334,171,43,"panel3")
 homeButton("mybeats","My Beats",300,334,171,43,"panel3")
 homeButton("settings","Settings",479,334,170,43,"panel3")
 homeButton("workspacemenu","All workspaces",657,334,171,43,"cyan")
end

local function landscapeGrid(sc)
 landscapeBase(sc,"DRUM SEQUENCER","mode")
 if sc.approvedMobileGridDensity==nil then sc.approvedMobileGridDensity=8 end
 local rows=sc.approvedGridRows or{};local order=mobileLaneOrder(rows);local first=math.max(1,tonumber(sc.approvedMobileLaneFirst)or 1)
 local columns=sc.approvedMobileGridDensity==4 and 4 or 8;local page=math.max(0,math.floor(tonumber(sc.approvedMobileStepPage)or 0));local count=math.max(1,tonumber(sc.approvedGridStepCount)or 16);local last=math.floor((count-1)/columns);page=math.min(page,last)
 text(tostring(sc.approvedGridPatternName or"PATTERN 1"),119,66,15,"text",210)
 button("grid_density",columns==8 and"4 STEP"or"8 STEP",335,62,84,34,"panel2");button("gridpageprev","‹",426,62,36,34,nil,page==0);control(nil,(page+1).." / "..(last+1),468,62,68,34);button("gridpagenext","›",542,62,36,34,nil,page>=last)
 button("patterns","PATTERNS",590,62,95,34);button("generator","GENERATE",692,62,110,34,"cyan")
 local sx0=218;local avail=590;local gap=5;local cw=(avail-gap*(columns-1))/columns
 for visible=1,6 do local idx=order[first+visible-1];local ln=idx and rows[idx];local yy=105+(visible-1)*40
  if ln then
  U.kButtonPet=U.trackPet(ln,idx)
   button("lane:"..idx,tostring(ln.name or("LANE "..idx)),112,yy,92,34,idx==(sc.gridLane or 1)and"purple"or"panel2")
  U.kButtonPet=nil
   for n=1,columns do local step=page*columns+n;local xx=sx0+(n-1)*(cw+gap);local st=ln.steps and ln.steps[step];local on=st and st.on
    rect(xx,yy,cw,34,on and"purple"or"shadow",4,step==sc.approvedGridPlayStep and "orange" or (idx==(sc.gridLane or 1) and step==(sc.step or 1)) and "cyan" or "stroke")
    if step<=count then hits[#hits+1]={id="step:"..idx..":"..step,x=xx,y=yy,w=cw,h=34}end
   end
  end
 end
 button("gridundo","UNDO",112,349,92,33);button("gridredo","REDO",211,349,92,33);button("sampler","ADD SOUND",310,349,110,33);button("export","EXPORT",692,349,110,33,"purple")
end
local function landscapePads(sc)
 landscapeBase(sc,"LIVE PADS","mode")
 local x0,y0=122,69;local pw,ph,g=82,59,8
 for i=1,16 do local x=x0+((i-1)%4)*(pw+g);local y=y0+math.floor((i-1)/4)*(ph+g);rect(x,y,pw,ph,padColors[i],7,"stroke")
  local path=sc.approvedPadSamples and sc.approvedPadSamples[i]or"";local name=tostring(path):match("([^/]+)%.wav$")or tostring(path):match("([^/]+)$")or"EMPTY";U.padLabel(name,x,y,pw,ph,true);hits[#hits+1]={id="pad:"..i,x=x,y=y,w=pw,h=ph}end
 local rx=506;text("PAD BANK",rx,71,12,"muted")
 for i,v in ipairs({"A","B","C","D"})do button("bank:"..i,v,rx+(i-1)*72,91,64,36,(sc.padBank or 1)==i and"purple"or"panel2")end
 button("padrecord",sc.recording and"STOP REC"or"RECORD",rx,139,140,42,sc.recording and"red"or"panel2",false,sc.recording);button("takemanager","TAKES",rx+150,139,140,42,"cyan")
 button("padtools","PAD TOOLS",rx,191,140,42,"purple");button("padquantize","QUANTIZE",rx+150,191,140,42);button("padloop","LOOP",rx,243,140,42);button("padoneshot","ONE SHOT",rx+150,243,140,42);button("padclear","CLEAR PAD",rx,295,290,42)
 local ms=sc.project and sc.project.metronome or{};text("CLICK  "..(not ms.enabled and"OFF"or(ms.recordClicks and"ON"or"COUNT-IN")),rx,348,11,"muted",290)
end
local function landscapeSynth(sc)
 if sc.proSynthFocus and sc.project then
  landscapeBase(sc,'SYNTH / PERFORMANCE','mode')
  text('PLAYABLE OCTAVE / DIRECT SOUND CONTROL',122,65,12,'text',460)
  button('proworkfocus','FULL SOUND VIEW',677,63,145,30,'cyan')
  button('synthprofileprev','‹',120,98,30,30)
  text(tostring(sc.approvedSynth and sc.approvedSynth.preset or 'INIT PATCH'),157,104,12,'cyan',212)
  button('synthprofilenext','›',377,98,30,30)
  button('synthpatchlibrary','MY SOUNDS',474,98,115,30,'panel2')
  button('synthdesign','DESIGN',598,98,101,30,'purple')
  for _,q in ipairs({{'CUTOFF',251},{'RESONANCE',466},{'RELEASE',674}})do
   synthKnob(sc,q[1],q[2],169,19)
   text(q[1],q[2]-47,192,10,'muted',95)
  end
  U.synthFocusKeys(115,212,705,127,true,sc)
  button('synthoctaveprev','OCT −',114,345,96,32,'panel2')
  button('synthoctavenext','OCT +',220,345,96,32,'panel2')
  transportButton(sc,'record',sc.synthRecording and'REC ON'or'RECORD',337,345,95,32,false)
  button('takemanager','TAKES',443,345,83,32,'cyan')
  return
 end
 landscapeBase(sc,"SYNTH / KEYS","mode")
 button('proworkfocus','LARGE KEYS',708,61,114,29,'cyan',not sc.project)
 local fields={{"CUTOFF",157,112},{"RESONANCE",258,112},{"ATTACK",359,112},{"DECAY",157,203},{"SUSTAIN",258,203},{"RELEASE",359,203}}
 for _,q in ipairs(fields)do synthKnob(sc,q[1],q[2],q[3],25);text(q[1],q[2]-42,q[3]+34,11,"muted",84)end
 local rx=474;text("SOUND",rx,71,11,"muted");button("synthprofileprev","‹",rx,91,35,36);control(nil,tostring(sc.approvedSynth and sc.approvedSynth.preset or"INIT PATCH"),rx+42,91,206,36);button("synthprofilenext","›",rx+255,91,35,36)
 button("synthpatchsave","SAVE SOUND",rx,139,140,38,"purple");button("synthpatchlibrary","MY SOUNDS",rx+150,139,140,38)
 text("KEY / OCTAVE",rx,194,11,"muted");button("synthkeyprev","‹",rx,214,34,36);control(nil,tostring(sc.project and sc.project.key or"C"),rx+41,214,54,36);button("synthkeynext","›",rx+102,214,34,36);button("synthoctaveprev","‹",rx+150,214,34,36);control(nil,tostring(sc.synthOctave or 4),rx+191,214,47,36);button("synthoctavenext","›",rx+245,214,34,36)
 transportButton(sc,"record",sc.synthRecording and"REC ON"or"RECORD",rx,264,91,39,false);button("takemanager","TAKES",rx+99,264,91,39,"cyan");button("synthdesign","DESIGN",rx+198,264,91,39,"purple")
 local white={0,2,4,5,7,9,11,12,14,16,17,19};local kx=119;local kw=57
 for i=1,12 do local x=kx+(i-1)*kw;rect(x,310,kw-2,65,"text",1,"stroke");hits[#hits+1]={id="synthkey:"..white[i],x=x,y=310,w=kw-2,h=65}end
 local black={{1,1},{2,3},{4,6},{5,8},{6,10},{8,13},{9,15},{11,18}};for _,q in ipairs(black)do local x=kx+q[1]*kw-11;rect(x,310,22,39,"shadow",2,"stroke");hits[#hits+1]={id="synthkey:"..q[2],x=x,y=310,w=22,h=39}end
end
local function landscapeMixer(sc)
 landscapeBase(sc,'MIXER / FX','mixernav')
 if not sc.project then return end
 if sc.proMixFocus then
  local tracks=sc.project.tracks or{};local span=4
  local first=math.max(1,math.min(tonumber(sc.approvedMixerFirst)or 1,math.max(1,#tracks-span+1)))
  local visible=math.min(span,#tracks-first+1);local slots=visible+1
  local stripW=math.min(135,(712-(slots-1)*9)/slots)
  for slot=1,visible do mixerStrip(sc,first+slot-1,112+(slot-1)*(stripW+9),stripW,67,271)end
  mixerStrip(sc,#tracks+1,112+visible*(stripW+9),stripW,67,271)
  if #tracks>span then
   button('mixpageprev','‹ TRACKS',112,346,116,31,'panel2',first==1)
   button('mixpagenext','TRACKS ›',236,346,116,31,'panel2',first+span-1>=#tracks)
  end
  button('mixsnapshots','A/B SNAPSHOTS',405,346,125,31,'panel2')
  button('proworkfocus','CHANNEL VIEW',687,346,136,31,'cyan')
  return
 end
 local tracks=sc.project.tracks or{};local span=3
 local first=math.max(1,math.min(tonumber(sc.approvedMixerFirst)or 1,math.max(1,#tracks-span+1)))
 for slot=1,span do local i=first+slot-1
  if tracks[i]then mixerStrip(sc,i,112+(slot-1)*111,103,70,294)end
 end
 mixerStrip(sc,#tracks+1,445,106,70,294)
 mixerInspector(sc,560,70,272,294,"landscape")
 -- The inspector panel MUST paint before this focus control; otherwise the
 -- button remains clickable but is visually covered by the panel background.
 -- Put the view switch in the otherwise-unused inspector header, safely above
 -- and separate from the RECORD AUTO control at the bottom of the panel.
 button('proworkfocus','FADER BANK',690,72,133,25,'cyan')
 if #tracks>span then
  button("mixpageprev","‹ TRACKS",112,365,124,21,nil,first==1)
  button("mixpagenext","TRACKS ›",424,365,124,21,nil,first+span-1>=#tracks)
 end
end
local function landscapeSampler(sc)
 landscapeBase(sc,'SAMPLE EDIT','sampler')
 local rows=sc.approvedSampleRows or{};local count=#rows
 local selected=rows[sc.sampleIndex or 1]
 text('SOUND LIBRARY',119,77,13,'text',330)
 button('sample_cat_prev','‹',118,99,32,28,'panel2')
 control(nil,SAMPLE_CATEGORIES[sc.sampleCategoryIndex or 1]or'ALL',154,99,186,28)
 button('sample_cat_next','›',344,99,32,28,'panel2')
 button('sample_filters','FILTERS',382,99,83,28,'cyan')
 button('sample_search','SEARCH',471,99,87,28,'panel2')
 if sc.sampleIndexError then text('SAMPLE INDEX ERROR',119,137,12,'red',430)
 elseif count==0 then text('NO MATCHING SAMPLES',119,137,12,'muted',430)end
 local visible=3;local first=U.sampleWindowFirst(sc,count,visible)
 for slot=1,visible do
  local i=first+slot-1;local q=rows[i]
  if q then
   local yy=133+(slot-1)*50
   rect(118,yy,440,46,i==(sc.sampleIndex or 1)and'panel2'or'panel',5,i==(sc.sampleIndex or 1)and'purple'or'stroke')
   hits[#hits+1]={id='sample_select:'..i,x=118,y=yy,w=440,h=46,strictTouch=true}
   paragraph(tostring(q.title or q.path or'SAMPLE'),130,yy+4,11,'text',416,13,2)
   text(tostring(q.subtitle or''),130,yy+33,9,'muted',415)
  end
 end
 button('sample_prev','‹ PREV',118,289,86,29,'panel2',(sc.sampleIndex or 1)<=1)
 button('sample_next','NEXT ›',211,289,91,29,'panel2',(sc.sampleIndex or 1)>=count)
 button('sample_preview','▶ PLAY',310,289,110,29,'cyan',count==0)
 button('sample_assign','ASSIGN',428,289,130,29,'purple',count==0 or not sc.project)
 button('sample_import','IMPORT',118,327,129,29,'panel2')
 button('multisampler','MULTISAMPLE',253,327,157,29,'panel2',not sc.project)
 button('audiointel','ANALYZE',416,327,142,29,'panel2',count==0)
 text('SELECTED SAMPLE',569,78,12,'text',241)
 if selected then paragraph(tostring(selected.title or selected.path or'SAMPLE'),569,95,10,'cyan',240,13,3)
 else text('SELECT A SAMPLE',569,102,11,'muted',240)end
 sampleWave886(sc,567,144,247,91)
 if sc.approvedSamplerEditMatches then
  text('ASSIGNED / EDIT TRIM',569,239,10,'cyan',241)
  button('samplereditstartminus','START −',569,253,117,28,'panel2')
  button('samplereditstartplus','START +',692,253,119,28,'panel2')
  button('samplereditendminus','END −',569,287,117,28,'panel2')
  button('samplereditendplus','END +',692,287,119,28,'panel2')
  button('samplereditmode','MODE / '..tostring(sc.approvedSamplerMode or'ONE SHOT'),569,323,242,33,'purple')
 else
  text('ASSIGN TO ENABLE TRIM / LOOP',569,247,10,'muted',242)
  button('workspacetools','EDIT / ASSIGN OPTIONS',569,283,242,35,'purple')
  button('sample_sync_preview','SYNC PREVIEW',569,324,242,30,'panel2',not sc.project)
 end
end

local function landscapeProject(sc)
 landscapeBase(sc,"PROJECT / EXPORT","projectnav");local p=sc.project or{}
 rect(122,76,334,264,"panel",9,"stroke");text(tostring(p.title or"NO PROJECT"),142,96,22,"text",290);text(tostring(p.bpm or"--").." BPM  ·  "..tostring(#(p.tracks or{})).." TRACKS",142,138,14,"cyan",285);text(p.dirty and"UNSAVED CHANGES"or"PROJECT SAVED",142,174,13,p.dirty and"orange"or"green")
 button("project_save","SAVE PROJECT",142,222,294,45,"purple",not sc.project);button("looplibrary","LOOPS / PATTERNS",142,276,294,45,nil,not sc.project)
 button("project_export","EXPORT BEAT",488,82,334,48,"purple",not sc.project);button("project_recent","OPEN RECENT",488,140,160,44);button("project_import","IMPORT",660,140,162,44);button("project_new","+ NEW BEAT",488,194,160,44);button("project_publish","PUBLISH",660,194,162,44,"purple",not sc.project or sc.publishJob~=nil);button("mybeats","MY BEATS",488,248,334,44);button("settings","SETTINGS",488,302,158,38);button("exportreceipt","LAST EXPORT",658,302,164,38,"cyan",not sc.lastExportReceipt)
end
local function landscapeBeats(sc)
 landscapeBase(sc,"MY BEATS","home");local filters={{"ALL","ALL"},{"DRAFTS","DRAFTS"},{"PUBLISHED","DONE"},{"FAVORITES","FAVS"}}
 for i,q in ipairs(filters)do button("beatfilter:"..q[1],q[2],118+(i-1)*106,68,98,34,"panel2")end
 local rows=sc.approvedBeats or{};local first=(math.max(1,tonumber(sc.approvedBeatsPage)or 1)-1)*4+1
 if #rows==0 then local title,hint=U.beatsEmptyState465(sc);text(title,256,177,22,"text",490);text(hint,236,217,13,"muted",520)end
 for slot=1,4 do
  local i=first+slot-1;local q=rows[i]
  if q then
   local y=112+(slot-1)*58
   rect(118,y,704,50,"panel",6,"stroke")
   button("beatselect:"..i,"▶",128,y+7,42,36)
   hits[#hits+1]={id="beatopen:"..i,x=176,y=y,w=578,h=50}
   text(tostring(q.title or "MY BEAT"),184,y+7,15,"text",430)
   text(tostring(q.bpm or "--").." BPM",650,y+8,12,"muted",98)
   U.beatFavoriteButton(q,765,y+4,49,42)
  end
 end
 button("beatsprev","‹ PREV",118,350,100,32,nil,first<=1);button("beatsnext","NEXT ›",722,350,100,32,nil,first+3>=#rows)
end
local function landscapeSettings(sc)
 landscapeBase(sc,"SETTINGS","workspacemenu");text(U.settingsGroupHint(sc),138,356,12,"muted",610);local tab=math.max(1,math.min(4,tonumber(sc.approvedSettingsTab)or 1));for i,v in ipairs({"AUDIO","MIDI","APPEARANCE","LOCAL DATA"})do button("settingstab:"..i,v,118+(i-1)*178,68,166,35,tab==i and"purple"or"panel2")end
 local st=sc.settings or{};if tab==3 then local rows=settingsRows(sc);for i,row in ipairs(rows)do local col=(i-1)%2;local rr=math.floor((i-1)/2);local x=126+col*344;local y=124+rr*68;text(row[1],x,y+9,13,"text",170);button("setting:"..row[3],row[2],x+184,y,142,38,"panel2")end
 elseif tab==1 then local rows={{"Metronome",sc.project and sc.project.metronome and sc.project.metronome.enabled,1},{"Count-In",st.countIn,2},{"Auto Save",st.autoSave,3}};for i,q in ipairs(rows)do text(q[1],138,126+(i-1)*62,15,"text");button("setting:"..q[3],q[2]and"ON"or"OFF",410,119+(i-1)*62,116,38,q[2]and"purple"or"panel2",i==1 and not sc.project)end;text("Audio device / sample rate / buffer are managed by the host.",138,326,12,"muted",650)
 elseif tab==2 then
  text("MIDI DEVICE ACCESS",134,126,18,"text")
  paragraph("The current host does not expose external MIDI device access. Touch, keyboard and built-in instruments remain fully available.",134,165,13,"muted",630,20,4)
  text("Pad Sensitivity",138,240,15,"text")
  button("setting:10",tostring(st.padSensitivity or 1),410,231,116,38,"panel2")
  text("Haptic Feedback",138,297,15,"text")
  button("setting:11",st.hapticFeedback and"ON"or"OFF",410,288,116,38,"panel2")
 else
  text("LOCAL DATA / OFFLINE",134,126,18,"text")
  paragraph("Poke DAW projects and My Beats are stored locally.",134,165,13,"muted",630,20,3)
  button("projectnav","Project / Export",134,241,300,45,"purple")
  button("mybeats","Open My Beats",450,241,300,45,"panel2")
 end
end
local function landscapeAI(sc)
 landscapeBase(sc,"COMPOSITION ASSIST","workspacemenu");text("DESCRIBE YOUR BEAT",126,75,14,"muted");control("ai_prompt",sc.approvedAIPrompt~=""and sc.approvedAIPrompt or"Describe your beat...",126,101,450,83);button("assist_generate","CREATE EDITABLE STARTER",126,196,450,44,"purple",not sc.approvedAIPrompt or sc.approvedAIPrompt=="");text("IDEAS",608,75,14,"muted");for i=1,5 do button("ai_idea:"..i,AI_IDEAS[i],600,101+(i-1)*50,224,41,"panel2")end;text("RULE-BASED ASSIST • NO AI MODEL CONNECTED",126,262,12,"muted",450)
end
local function landscapeAdvanced(sc)
 if sc.approvedTab=="ARRANGE"then
  landscapeBase(sc,"SONG / ARRANGE","advnav:7")
  if sc.proArrangeFocus then
   arrangeTimeline(sc,112,69,712,276,true)
   button("procanvasfocus","FULL VIEW",704,351,116,32,"cyan")
  else
   arrangeSceneStrip(sc,112,66,712,true)
   if sc.arrangeFocusPanels then
   arrangeInspector(sc,112,134,160,205,true)
   -- Pass950: a selected mixer dock earns real space instead of compressing
   -- four rows of track controls into the 95px source thumbnail slot.
   if sc.arrangeDockMode=='MIX' and sc.arrangeDockOpen==true then
    arrangeTimeline(sc,280,134,360,70,true);arrangeDock(sc,280,211,360,128,true)
   else
    arrangeTimeline(sc,280,134,360,102,true);arrangeDock(sc,280,244,360,95,true)
   end
   arrangeRight(sc,648,134,176,205,true)
  else
   if sc.arrangeDockOpen then
    -- Keep the selected source and its editing controls visible together,
    -- even when the independent side inspectors are collapsed.
    arrangeTimeline(sc,112,134,712,70,true)
    arrangeDock(sc,112,210,712,132,true)
   else
    arrangeTimeline(sc,112,134,712,199,true)
    arrangeDock(sc,112,337,470,27,true)
   end
   end
   -- Pass943: previously this landscape Inspector had NO on-screen entry.
   -- Its toolbar stays outside timeline hitfaces and the right-side panels.
   button('arrpaneltoggle',sc.arrangeFocusPanels and'HIDE INSPECT'or'INSPECT',589,348,112,30,'cyan')
   button("procanvasfocus","FOCUS",711,348,109,30,"panel2")
  end
  return
 end
 landscapeBase(sc,ADVANCED[sc.approvedTab]or"WORKSPACE","workspacemenu")
 advancedProjectSummary(sc,116,72,708,303,false)
end
local function landscapeDim()
 G.setColor(0,0,0,.62);G.rectangle("fill",px(0),py(0),scale(LANDSCAPE_W),scale(LANDSCAPE_H))
end
-- Reuse the complete desktop sheet logic inside a centered high-resolution
-- sub-layout. Hits are transformed back into landscape coordinates so modal
-- input remains exact; no game-space/legacy controls can receive clicks.
local function landscapeDesktopSheet(drawFn)
 local outerS,outerOx,outerOy=s,ox,oy;local outerW,outerH=W,H
 local physW,physH=outerW*outerS,outerH*outerS;local subVW,subVH=1440,675;local subS=math.min(physW/subVW,physH/subVH)*.985
 local subOx=outerOx+(physW-subVW*subS)/2;local subOy=outerOy+(physH-subVH*subS)/2
 hits={};s,ox,oy=subS,subOx,subOy;W,H=subVW,subVH
 drawFn();local raw=hits;local mapped={}
 for _,a in ipairs(raw)do local b={};for k,v in pairs(a)do b[k]=v end;b.x=(subOx+a.x*subS-outerOx)/outerS;b.y=(subOy+a.y*subS-outerOy)/outerS;b.w=a.w*subS/outerS;b.h=a.h*subS/outerS;if a.cx then b.cx=(subOx+a.cx*subS-outerOx)/outerS end;if a.cy then b.cy=(subOy+a.cy*subS-outerOy)/outerS end;if a.r then b.r=a.r*subS/outerS end;mapped[#mapped+1]=b end
 s,ox,oy=outerS,outerOx,outerOy;W,H=outerW,outerH;hits=mapped
end
local function landscapeBlockingSheet(sc,tab)
 local fn=nil
 if sc.projectSwitchConfirm then fn=function()exitDialog(sc)end
 elseif sc.keyboard and not(sc.approvedMixSnapshots and tab=="MIXER") then
  landscapeDim();hits={}
  rect(111,56,622,248,"panel",8,"stroke")
  text(sc.keyboardTitle or sc.keyboardLabel or "Edit text",133,80,21,"text",578)
  control(nil,tostring(sc.keyboardBuffer or ""),133,121,578,61)
  text("Type a name, then choose Done.",133,196,14,"muted",578)
  button("keyboard_cancel","Cancel",133,231,279,49,"panel3")
  button("keyboard_done","Done",431,231,280,49,"purple")
  return true
 elseif sc.wizard then fn=function()wizard(sc)end
 elseif sc.approvedSmartCreate then fn=function()smartCreateDialog(sc,false)end
 elseif sc.approvedIdeas and tab=="ARRANGE"then fn=function()ideasDialog(sc,false)end
 elseif sc.approvedPadTools and tab=="PADS"then fn=function()padToolsDialog(sc,false)end
 elseif sc.approvedPianoTools and tab=="MELODY"then fn=function()pianoToolsDialog(sc,false,true)end
 elseif sc.approvedPatternTools and tab=="BEAT"then fn=function()patternToolsDialog(sc,false)end
 elseif sc.approvedMixSnapshots and tab=="MIXER"then landscapeDim();mixSnapshotsDialog(sc,false,true);return true
 elseif sc.approvedAudioClipTools and tab=="ARRANGE"then fn=function()audioClipToolsDialog(sc,false)end
 elseif sc.approvedTakeManager and(tab=="PADS"or tab=="SYNTH")then landscapeDim();takeManagerDialog(sc,false,true);return true
 elseif sc.approvedFxMacros and tab=="FX"then fn=function()fxMacrosDialog(sc,false)end
 elseif sc.approvedBrowserFilters and tab=="SAMPLER"then fn=function()browserFiltersDialog(sc,false)end
 elseif sc.approvedMultisampler and tab=="SAMPLER"then fn=function()multisamplerDialog(sc,false,true)end
 elseif sc.approvedAudioIntel and tab=="SAMPLER"then fn=function()audioIntelligenceDialog(sc,false)end
 elseif sc.approvedGenerator and tab=="BEAT"then fn=function()generatorDialog(sc,false)end
 elseif sc.approvedStepLocks and tab=="BEAT"then fn=function()stepLocksDialog(sc,false)end
 elseif sc.approvedSceneSettings and(tab=="ARRANGE"or tab=="PERFORM")then fn=function()sceneSettingsDialog(sc,false)end
 elseif sc.approvedClipLauncher then fn=function()clipLauncherDialog(sc,false)end
 elseif sc.approvedTimingTools and tab=="ARRANGE"then fn=function()timingToolsDialog(sc,false)end
 elseif sc.approvedModulation and tab=="FX"then fn=function()modulationDialog(sc,false)end
 elseif sc.approvedMusicalTools and tab=="MELODY"then fn=function()musicalToolsDialog(sc,false)end
 elseif sc.approvedMixerEffect and tab=="MIXER"then fn=function()mixerDialog(sc)end
 elseif sc.approvedMixerRoute and tab=="MIXER"then fn=function()U.mixerRouteDialog(sc,false)end
 elseif sc.approvedRecordSetup then fn=function()recordSetupDialog(sc,false)end
 elseif sc.approvedAddTrack then fn=function()addTrackDialog(sc,false)end
 elseif sc.approvedWorkspaceTools then landscapeDim();hits={};U.landscapeWorkspaceToolsDialog(sc);return true
 elseif sc.approvedWorkspaceMenu then landscapeDim();hits={};workspaceMenu(sc,true);return true
 elseif sc.approvedLoopLibrary then fn=function()loopLibrary(sc,false)end
 elseif sc.approvedSynthPatchLibrary and tab=="SYNTH"then fn=function()synthPatchLibrary(sc,false)end
 elseif sc.approvedSynthDesign and tab=="SYNTH"then fn=function()synthDesignDialog(sc,false)end
 elseif sc.stepDetail and tab=="BEAT"then fn=function()gridStepDialog(sc)end
 elseif sc.exportModal then fn=function()exportDialog(sc)end
 elseif sc.approvedExportDetails then fn=function()U.exportReceiptDialog(sc,false)end
 elseif sc.projectImportModal then fn=function()projectImportDialog(sc,false)end
 elseif sc.exitConfirm then fn=function()exitDialog(sc)end
 elseif sc.publishJob or sc.lightshowJob or sc.masterJob or sc.freezeJob or sc.preflightJob then fn=function()busyProgress(sc,false)end end
 if fn then landscapeDim();landscapeDesktopSheet(fn);return true end
 return false
end
local function landscapeDraw(sc)
 local tab=sc.approvedTab or"HOME"
 if tab=="HOME"then landscapeHome(sc)elseif tab=="AI"then landscapeAI(sc)elseif tab=="BEAT"then landscapeGrid(sc)elseif tab=="PADS"then landscapePads(sc)elseif tab=="SYNTH"then landscapeSynth(sc)elseif tab=="MIXER"then landscapeMixer(sc)elseif tab=="SAMPLER"then landscapeSampler(sc)elseif tab=="PROJECT"then landscapeProject(sc)elseif tab=="MY BEATS"then landscapeBeats(sc)elseif tab=="SETTINGS"then landscapeSettings(sc)elseif ADVANCED[tab]then landscapeAdvanced(sc)else landscapeHome(sc)end
 landscapeBlockingSheet(sc,tab)
 -- Nothing is painted over the bottom row. The header owns messages;
 -- compact keyboard, track paging and workbench panels own the entire body.
end

local function mobileDraw(sc)
 local tab=sc.approvedTab or "HOME"
 U._drawTab=tab
 if sc.wizard then mobileWizard(sc)
 elseif tab=="HOME"then if sc.approvedMobileMode then mobileMode(sc) else mobileLanding(sc) end
 elseif tab=="AI"then mobileAI(sc)
 elseif tab=="BEAT"then mobileGrid(sc)
 elseif tab=="SYNTH"then mobileSynth(sc)
 elseif tab=="PADS"then mobilePads(sc)
 elseif tab=="MY BEATS"then mobileBeats(sc)
 elseif tab=="SETTINGS"then mobileSettings(sc)elseif tab=="MIXER"then mobileMixer(sc)
 elseif tab=="SAMPLER"then mobileSampler(sc)elseif tab=="PROJECT"then mobileProject(sc)
 elseif ADVANCED[tab]then advancedPhone(sc)end
 -- The base page remains visible under a blocking sheet, but it is never an
 -- input layer. Remove every background hit before any modal controls are added.
 if blockingInputOwner(sc) then hits={} end
 -- Modal covers visually dim the other buttons; those are intentionally
 -- absent from the active hit table. Never leave bright but dead controls
 -- underneath the sheet suggesting a second menu could also activate.
 if sc.approvedMixerEffect or sc.approvedMixerRoute or sc.approvedRecordSetup or sc.approvedMixSnapshots or sc.approvedAddTrack or sc.approvedWorkspaceMenu or sc.approvedWorkspaceTools or sc.approvedLoopLibrary
  or sc.approvedSynthPatchLibrary or sc.approvedSynthDesign or sc.approvedSmartCreate or sc.approvedIdeas or sc.approvedBrowserFilters or sc.approvedMultisampler or sc.approvedAudioIntel or sc.approvedPadTools or sc.approvedPianoTools or sc.approvedPatternTools or sc.approvedAudioClipTools or sc.approvedTakeManager or sc.approvedSynthDesign or sc.approvedFxMacros or sc.approvedGenerator or sc.approvedStepLocks or sc.approvedSceneSettings or sc.approvedClipLauncher or sc.approvedTimingTools or sc.approvedModulation or sc.approvedMusicalTools or sc.stepDetail or sc.exportModal
  or sc.approvedExportDetails or sc.projectImportModal or sc.keyboard or sc.exitConfirm or sc.projectSwitchConfirm then
  G.setColor(0,0,0,.55);G.rectangle("fill",px(0),py(0),scale(360),scale(740))
 end
 if sc.approvedMixerEffect and tab=="MIXER"then mobileMixerDialog(sc)end
 if sc.approvedMixerRoute and tab=="MIXER"then U.mixerRouteDialog(sc,true)end
 if sc.approvedRecordSetup then recordSetupDialog(sc,true)end
 if sc.approvedAddTrack then addTrackDialog(sc,true)end
 if sc.approvedWorkspaceMenu then mobileWorkspaceMenu(sc)end
 if sc.approvedWorkspaceTools then workspaceToolsDialog(sc,true,false)end
 if sc.approvedLoopLibrary then loopLibrary(sc,true)end
 if sc.approvedSynthPatchLibrary and tab=="SYNTH"then synthPatchLibrary(sc,true)end
 if sc.approvedSynthDesign and tab=="SYNTH"then synthDesignDialog(sc,true)end
 if sc.approvedSmartCreate then smartCreateDialog(sc,true)end
 if sc.approvedIdeas and tab=="ARRANGE"then ideasDialog(sc,true)end
 if sc.approvedPadTools and tab=="PADS"then padToolsDialog(sc,true)end
 if sc.approvedPianoTools and tab=="MELODY"then pianoToolsDialog(sc,true)end
 if sc.approvedPatternTools and tab=="BEAT"then patternToolsDialog(sc,true)end
 if sc.approvedMixSnapshots and tab=="MIXER"then mixSnapshotsDialog(sc,true)end
 if sc.approvedAudioClipTools and tab=="ARRANGE"then audioClipToolsDialog(sc,true)end
 if sc.approvedTakeManager and (tab=="PADS"or tab=="SYNTH")then takeManagerDialog(sc,true)end
 if sc.approvedFxMacros and tab=="FX"then fxMacrosDialog(sc,true)end
 if sc.approvedBrowserFilters and tab=="SAMPLER"then browserFiltersDialog(sc,true)end
 if sc.approvedMultisampler and tab=="SAMPLER"then multisamplerDialog(sc,true)end
 if sc.approvedAudioIntel and tab=="SAMPLER"then audioIntelligenceDialog(sc,true)end
 if sc.approvedGenerator and tab=="BEAT"then generatorDialog(sc,true)end
 if sc.approvedStepLocks and tab=="BEAT"then stepLocksDialog(sc,true)end
 if sc.approvedSceneSettings and (tab=="ARRANGE"or tab=="PERFORM")then sceneSettingsDialog(sc,true)end
 if sc.approvedClipLauncher then clipLauncherDialog(sc,true)end
 if sc.approvedTimingTools and tab=="ARRANGE"then timingToolsDialog(sc,true)end
 if sc.approvedModulation and tab=="FX"then modulationDialog(sc,true)end
 if sc.approvedMusicalTools and tab=="MELODY"then musicalToolsDialog(sc,true)end
 if sc.projectSwitchConfirm or sc.stepDetail or sc.exportModal or sc.projectImportModal or sc.keyboard or sc.exitConfirm then mobileModal(sc)end
 if sc.approvedExportDetails then hits={};U.exportReceiptDialog(sc,true)end
 busyProgress(sc,true)
 if not(sc.exportModal and sc.exportModal.job)then studioChrome(sc,true)end
 if sc.publishJob or sc.lightshowJob or sc.masterJob or sc.freezeJob or sc.preflightJob then hits={}end
 -- The footer is exclusively navigation; action feedback is in the
 -- header's second line. A bottom toast used to cross Piano/Synth controls.
end
-- Pass1061-1063: a full-height 4:3 source inspector. This is an actual
-- workstation dock, not a stretched/upscaled 16:9 screenshot. It never
-- manufactures cue, fixture, audio measurement, or master analysis data.
function U.desktop43Dock(sc)
 if H~=U.DESKTOP43_H then return end
 local wb=U.Workbench1073.state(sc)
 local editView=U.desktopEditView(sc)
 if editView=='focus' then return end
 local fullHeight=U.fullHeightArrange(sc) or editView=='collapsed'
 local top=fullHeight and H-40 or 682;local p=sc.project or{};local tab=tostring(sc.approvedTab or 'HOME')
 local blocked=U.hasBlockingInput(sc) or sc.approvedSynthDesign or sc.approvedWorkspaceMenu or sc.approvedWorkspaceTools
 -- On the first frame after full focus closes, the previous hitmap has no
 -- dock targets. The restored header paints Browser as its initial focus.
 local focusId=wb.keyboardNav435 and not wb.keyboardTarget435 and 'wb1073:dock:browser' or U.Workbench1073.focusedId(sc)
 local function kbButton(id,label,bx,by,bw,bh,style,disabled)
  button(id,label,bx,by,bw,bh,style,disabled)
  -- Active state (cyan fill) must not be mistaken for keyboard focus.
  -- A high-contrast inner border belongs to the *real painted hit face*;
  -- it neither changes pointer geometry nor shadows other controls.
  if focusId==id and not disabled then
   local previous=G.getLineWidth and G.getLineWidth() or 1
   if G.setLineWidth then G.setLineWidth(math.max(1.5,2*s))end
   color('white',.96)
   G.rectangle('line',px(bx)+2,py(by)+2,scale(bw)-4,scale(bh)-4,scale(3),scale(3))
   if G.setLineWidth then G.setLineWidth(previous)end
  end
 end
 if not fullHeight then rect(12,top,1176,204,'panel',9,'stroke') end
 rect(12,top,1176,38,'panel2',7)
 text('Workspace panels',25,top+10,15,'text',215)
 local tabs={{'browser','BROWSER'},{'inspector','INSPECTOR'},{'devices','TOOLS'}}
 for i,v in ipairs(tabs)do
  kbButton('wb1073:dock:'..v[1],v[2],245+(i-1)*112,top+2,106,34,
   wb.docks[v[1]]and'cyan'or'panel3',blocked)
 end
 kbButton('wb1073:reset','RESET DOCKS',590,top+2,138,34,'panel3',blocked)
 button('wb1073:keys','KEYS',735,top+2,67,34,wb.keyboardNav435 and'cyan'or'panel3',blocked)
 local options={{'all','ALL'},{'source','SOURCE'},{'editor','EDITOR'},{'workflow','FLOW'}}
 for i,v in ipairs(options)do
  kbButton('wb1073:focus:'..v[1],v[2],810+(i-1)*93,top+2,88,34,
   wb.pane==v[1]and'cyan'or'panel3',blocked)
 end
 if fullHeight then return end
 local y=top+49
 if wb.pane~='all' then
  rect(24,y,1152,151,'panel2',6,'stroke')
  local x=41
  text('FOCUS / '..tostring(wb.pane):upper(),x,y+11,14,'cyan',800)
  text('ACTIVE SOURCE / '..U.shellSourceBreadcrumb(sc,p),x,y+41,16,'text',1095)
  if wb.pane=='source' then
   text(string.format(tab=='PERFORM' and 'PROJECT  |  %s BPM  |  %s  |  %d TRACKS' or '%s BPM  |  %s  |  %d TRACKS',tostring(p.bpm or '--'),tostring(p.meter or '--'),#(p.tracks or{})),x,y+74,13,'muted',900)
  elseif wb.pane=='editor' then
   text('EDITOR / '..tab..'  ·  '..U.Workbench1073.barBeat(tab=="PERFORM" and sc.approvedPerformBar or sc.approvedTransportBar,tab=="PERFORM" and sc.approvedPerformMeter or sc.approvedTransportMeter or p.meter),x,y+74,14,'cyan',900)
  else
   text(blocked and 'MODAL OWNS INPUT' or 'COMMAND SEARCH / WORKSPACES / PROJECT TOOLS',x,y+74,13,'muted',930)
   if not blocked then
    button('workspacetools','FIND COMMAND',840,y+71,155,31,'cyan',not sc.project)
    button('workspacemenu','WORKSPACES',1004,y+71,159,31,'panel3')
   end
  end
  text(wb.keyboardNav435 and 'KEYBOARD DOCK MODE / TAB OR ARROWS / ENTER / ESC' or (sc._workbenchLayoutDurable435 and 'DOCK VIEW SAVED / SONG AND UNDO UNCHANGED' or 'SESSION VIEW ONLY / NOT SAVED TO DEVICE'),x,y+110,11,'green',1070)
  return
 end
 local panes=U.Workbench1073.dockRects(sc,24,y,1152,151)
 if #panes==0 then
  rect(24,y,1152,151,'panel2',6,'stroke')
  text('ALL DOCKS COLLAPSED',45,y+23,20,'cyan',850)
  text('The current editor remains active. Reopen any dock above when needed.',45,y+64,14,'muted',1060)
  text(sc._workbenchLayoutDurable435 and 'LAYOUT SAVED / NO SONG EDIT' or 'LAYOUT SESSION ONLY / NO SONG EDIT',45,y+96,12,'green',1060)
  return
 end
 for _,q in ipairs(panes)do
  local x,w=q.x,q.w
  rect(x,y,w,151,'panel2',6,'stroke')
  if wb.keyboardNav435 and focusId and focusId:find(':'..q.id..':',1,true)then rect(x+2,y+2,w-4,38,'cyan',6,'stroke')end
  text(q.id=='browser'and'PROJECT SOURCE'or(q.id=='inspector'and'SELECTED EDITOR'or'DEVICES / WORKFLOW'),x+12,y+10,13,'cyan',math.max(60,w-174))
  if not blocked then
   -- Each control is at least 34 virtual units; at native 1024x768
   -- this clears a 28-physical-pixel touch target instead of a 20px dot.
   local cx=x+w-155
   kbButton('wb1073:order:'..q.id..':-','<',cx,y+4,34,34,'panel3')
   kbButton('wb1073:order:'..q.id..':+','>',cx+37,y+4,34,34,'panel3')
   kbButton('wb1073:resize:'..q.id..':-','-',cx+74,y+4,34,34,'panel3')
   kbButton('wb1073:resize:'..q.id..':+','+',cx+111,y+4,34,34,'panel3')
  end
  if not sc.project and q.id~='devices' then
   local library=q.id=='browser'
   text(library and 'Project library' or 'Start creating',x+13,y+49,16,'text',w-26)
   text(library and (tostring(#(sc.recent or {}))..' saved projects') or 'Choose a starting point.',x+13,y+77,13,'muted',w-26)
   if not blocked then button(library and 'mybeats' or 'smartcreate',library and 'My Beats' or 'Smart Create',x+13,y+104,w-26,34,'panel3') end
  elseif q.id=='browser' then
   text(tostring(p.title or'No project open'),x+13,y+42,16,'text',w-26)
   text(string.format(tab=='PERFORM' and 'PROJECT  |  %s BPM  |  %s  |  %d TRACKS' or '%s BPM  |  %s  |  %d TRACKS',tostring(p.bpm or '--'),tostring(p.meter or '--'),#(p.tracks or{})),x+13,y+68,12,'muted',w-26)
   text(p.dirty and'UNSAVED SONG CHANGES'or'Saved project',x+13,y+93,12,p.dirty and'orange'or'green',w-26)
   text('SOURCE: '..U.shellSourceBreadcrumb(sc,p),x+13,y+119,11,'cyan',w-26)
  elseif q.id=='inspector' then
   local obj=U.Workbench1073.selected(sc)
   local selection=wb.selection or{}
   if obj then
    text('SELECTED '..tostring(selection.kind or''):upper()..' / '..tostring(selection.id or''),x+13,y+41,13,'text',w-26)
    text('Linked to the current source',x+13,y+65,11,'green',w-26)
   else
    text('ACTIVE '..tab,x+13,y+41,14,'text',w-26)
    text('Select a clip, note or track.',x+13,y+65,11,'muted',w-26)
   end
   if tab=='MIXER' then
    local tr=(p.tracks or{})[math.max(1,math.floor(tonumber(sc.mixerTrack)or 1))]
    text(tr and('FADER / '..gainDb(tr.volume or 1))or'MASTER / BUS ROUTING',x+13,y+90,12,'cyan',w-26)
    if not blocked then button('mixgotoeq431','EDIT SOURCE EQ',x+13,y+115,math.min(240,w-26),33,'panel3',not sc.project)end
   elseif tab=='LIGHTSHOW' then
    local fs=((p.lightshow or{}).fixtures or{})
    local ix=math.max(1,math.min(#fs,math.floor(tonumber(sc.lightRigIndex)or 1)))
    local fixture=fs[ix]
    text('WORLD-FIXED FIXTURES / '..#fs,x+13,y+77,12,'cyan',w-26)
    if sc.lightStudioMode=='RIG' then
     if fixture then
      text('PATCH / '..tostring(fixture.name or fixture.id or'?'),x+13,y+98,11,'text',w-26)
     else text('ADD A FIXTURE / EMPTY WORLD PATCH',x+13,y+98,11,'muted',w-26)end
     -- Preserve Pass1063 direct source-backed fixture pages when the inspector
     -- moves or resizes. Clicking these is purely a view command.
     if not blocked then
      local usable=math.max(60,w-26);local gap=4;local bw=(usable-2*gap)/3
      local choices={{'POSITION','POSITION','POS'},{'OPTICS','OPTICS','OPT'},{'PLAN','WORLD MAP','MAP'}}
      for i,v in ipairs(choices)do
       button('lightrig:directpage430:'..v[1],w>=365 and v[2]or v[3],
        x+13+(i-1)*(bw+gap),y+116,bw,34,sc.lightRigPage==v[1]and'cyan'or'panel3',not fixture)
      end
     end
    else
     text('LIVE CUE / '..tostring(sc.lightStudioMode or'TIMELINE'),x+13,y+104,11,'muted',w-26)
    end
   else
    text('TIME '..U.Workbench1073.barBeat(tab=="PERFORM" and sc.approvedPerformBar or sc.approvedTransportBar,tab=="PERFORM" and sc.approvedPerformMeter or sc.approvedTransportMeter or p.meter),x+13,y+91,12,'cyan',w-26)
    text('Use Commands to browse editing tools.',x+13,y+116,11,'muted',w-26)
   end
  else
   text(blocked and'ACTIVE DIALOG / EDIT INPUT LOCKED' or 'Project actions',x+13,y+40,11,blocked and'orange'or'cyan',w-26)
   if not blocked then
    button('workspacetools','FIND / RUN COMMAND',x+13,y+65,w-26,29,'cyan',not sc.project)
    local half=(w-31)/2
    button('project_save','SAVE',x+13,y+104,half,28,'panel3',not sc.project)
    button('workspacemenu','WORKSPACES',x+18+half,y+104,half-5,28,'panel3')
   else
    text('FINISH OR CLOSE THE OPEN SHEET',x+13,y+80,12,'muted',w-26)
   end
  end
 end
end
local supported={AI=true,HOME=true,BEAT=true,PADS=true,SYNTH=true,MIXER=true,SAMPLER=true,PROJECT=true,["MY BEATS"]=true,SETTINGS=true,MELODY=true,ARRANGE=true,FX=true,MASTER=true,LIGHTSHOW=true,PERFORM=true}
function U.isSupported(sc)
 if not sc then return false end
 if sc.wizard then return true end
 return supported[sc.approvedTab] or supported[sc.approvedTab or sc.tabName] or false
end

-- Keep the native Lua function-upvalue budget low. Gen1Recomp/LuaJIT rejects
-- closures with more than 60 upvalues, so the approved UI renderer routes its
-- many dialog helpers through one table instead of capturing each helper in
-- U.draw's protected render closure. This is behavior-preserving.
local APPROVED_DRAW={
 color=color,px=px,py=py,scale=scale,text=text,blockingInputOwner=blockingInputOwner,
 landscapeDraw=landscapeDraw,mobileDraw=mobileDraw,wizard=wizard,home=home,aiAssist=aiAssist,
 grid=grid,pads=pads,synth=synth,mybeats=mybeats,settings=settings,mixer=mixer,sampler=sampler,
 projectPage=projectPage,advancedDesktop=advancedDesktop,ADVANCED=ADVANCED,
 smartCreateDialog=smartCreateDialog,ideasDialog=ideasDialog,padToolsDialog=padToolsDialog,
 pianoToolsDialog=pianoToolsDialog,patternToolsDialog=patternToolsDialog,mixSnapshotsDialog=mixSnapshotsDialog,
 audioClipToolsDialog=audioClipToolsDialog,takeManagerDialog=takeManagerDialog,fxMacrosDialog=fxMacrosDialog,
 browserFiltersDialog=browserFiltersDialog,multisamplerDialog=multisamplerDialog,audioIntelligenceDialog=audioIntelligenceDialog,
 generatorDialog=generatorDialog,stepLocksDialog=stepLocksDialog,sceneSettingsDialog=sceneSettingsDialog,
 clipLauncherDialog=clipLauncherDialog,timingToolsDialog=timingToolsDialog,modulationDialog=modulationDialog,
 musicalToolsDialog=musicalToolsDialog,loopLibrary=loopLibrary,synthPatchLibrary=synthPatchLibrary,
 synthDesignDialog=synthDesignDialog,gridStepDialog=gridStepDialog,mixerDialog=mixerDialog,
 mixerRouteDialog=U.mixerRouteDialog,recordSetupDialog=recordSetupDialog,workspaceMenu=workspaceMenu,
 addTrackDialog=addTrackDialog,workspaceToolsDialog=workspaceToolsDialog,
 desktop43Dock=U.desktop43Dock,
 exportDialog=exportDialog,exportReceiptDialog=U.exportReceiptDialog,projectImportDialog=projectImportDialog,keyboardDialog=keyboardDialog,
 exitDialog=exitDialog,busyProgress=busyProgress,studioChrome=studioChrome,
 lightStudioFullCanvas995=U.lightStudioFullCanvas995
}
local function approvedDrawFrame(sc,phone,landscape,w,h)
 local D=APPROVED_DRAW
 G.origin();if G.setScissor then G.setScissor()end;if G.setShader then G.setShader()end
 if G.setBlendMode then G.setBlendMode("alpha")end
 D.color("bg");G.rectangle("fill",0,0,w,h)
 local tab=sc.approvedTab or"HOME"
 if tab~='FX' then sc.fxRackPage1173=nil end
 if sc._raveFullCanvas995 and tab=='LIGHTSHOW' and sc.project and
    sc.lightStudioMode=='CAMERA' and not sc.wizard and
    not D.blockingInputOwner(sc) then
  D.lightStudioFullCanvas995(sc,phone,landscape)
  return
 end
 if landscape then D.landscapeDraw(sc)
 elseif phone then D.mobileDraw(sc)
 elseif sc.wizard then D.wizard(sc)elseif tab=="HOME"then D.home(sc)elseif tab=="AI"then D.aiAssist(sc)elseif tab=="BEAT"then D.grid(sc)elseif tab=="PADS"then D.pads(sc)elseif tab=="SYNTH"then D.synth(sc)elseif tab=="MY BEATS"then D.mybeats(sc)elseif tab=="SETTINGS"then D.settings(sc)elseif tab=="MIXER"then D.mixer(sc)
 elseif tab=="SAMPLER"then D.sampler(sc)elseif tab=="PROJECT"then D.projectPage(sc)
 elseif D.ADVANCED[tab]then D.advancedDesktop(sc)end
 if not phone and not landscape and H==U.DESKTOP43_H then D.desktop43Dock(sc)end
 if not phone and not landscape and D.blockingInputOwner(sc) then hits={} end
 if not phone and (sc.approvedSmartCreate or sc.approvedIdeas or sc.approvedBrowserFilters or sc.approvedMultisampler or sc.approvedAudioIntel or sc.approvedPadTools or sc.approvedPianoTools or sc.approvedPatternTools or sc.approvedMixSnapshots or sc.approvedAudioClipTools or sc.approvedTakeManager or sc.approvedFxMacros or sc.approvedGenerator or sc.approvedStepLocks or sc.approvedSceneSettings or sc.approvedClipLauncher or sc.approvedTimingTools or sc.approvedModulation or sc.approvedMusicalTools or sc.approvedMixerRoute or sc.approvedRecordSetup or sc.approvedAddTrack)then G.setColor(0,0,0,.55);G.rectangle("fill",D.px(0),D.py(0),D.scale(1200),D.scale(675))end
 if not phone and sc.approvedSmartCreate then D.smartCreateDialog(sc,false)end
 if not phone and sc.approvedIdeas and tab=="ARRANGE"then D.ideasDialog(sc,false)end
 if not phone and sc.approvedPadTools and tab=="PADS"then D.padToolsDialog(sc,false)end
 if not phone and sc.approvedPianoTools and tab=="MELODY"then D.pianoToolsDialog(sc,false)end
 if not phone and sc.approvedPatternTools and tab=="BEAT"then D.patternToolsDialog(sc,false)end
 if not phone and sc.approvedMixSnapshots and tab=="MIXER"then D.mixSnapshotsDialog(sc,false)end
 if not phone and sc.approvedAudioClipTools and tab=="ARRANGE"then D.audioClipToolsDialog(sc,false)end
 if not phone and sc.approvedTakeManager and (tab=="PADS"or tab=="SYNTH")then D.takeManagerDialog(sc,false)end
 if not phone and sc.approvedFxMacros and tab=="FX"then D.fxMacrosDialog(sc,false)end
 if not phone and sc.approvedBrowserFilters and tab=="SAMPLER"then D.browserFiltersDialog(sc,false)end
 if not phone and sc.approvedMultisampler and tab=="SAMPLER"then D.multisamplerDialog(sc,false)end
 if not phone and sc.approvedAudioIntel and tab=="SAMPLER"then D.audioIntelligenceDialog(sc,false)end
 if not phone and sc.approvedGenerator and tab=="BEAT"then D.generatorDialog(sc,false)end
 if not phone and sc.approvedStepLocks and tab=="BEAT"then D.stepLocksDialog(sc,false)end
 if not phone and sc.approvedSceneSettings and (tab=="ARRANGE"or tab=="PERFORM")then D.sceneSettingsDialog(sc,false)end
 if not phone and sc.approvedClipLauncher then D.clipLauncherDialog(sc,false)end
 if not phone and sc.approvedTimingTools and tab=="ARRANGE"then D.timingToolsDialog(sc,false)end
 if not phone and sc.approvedModulation and tab=="FX"then D.modulationDialog(sc,false)end
 if not phone and sc.approvedMusicalTools and tab=="MELODY"then D.musicalToolsDialog(sc,false)end
 if not phone and sc.approvedLoopLibrary then D.loopLibrary(sc,false)end
 if not phone and sc.approvedSynthPatchLibrary and tab=="SYNTH"then D.synthPatchLibrary(sc,false)end
 if not phone and sc.approvedSynthDesign and tab=="SYNTH"then D.synthDesignDialog(sc,false)end
 if not phone and sc.stepDetail and tab=="BEAT" then hits={};D.gridStepDialog(sc)end
 if not phone and sc.approvedMixerEffect and tab=="MIXER"then hits={};D.mixerDialog(sc)end
 if not phone and sc.approvedMixerRoute and tab=="MIXER"then hits={};D.mixerRouteDialog(sc,false)end
 if not phone and sc.approvedRecordSetup then hits={};D.recordSetupDialog(sc,false)end
 if not phone and sc.approvedAddTrack then hits={};D.addTrackDialog(sc,false)end
 if not phone and sc.approvedWorkspaceMenu then hits={};D.workspaceMenu(sc)end
 if not phone and sc.approvedWorkspaceTools then G.setColor(0,0,0,.50);G.rectangle("fill",D.px(0),D.py(66),D.scale(1200),D.scale(609));hits={};D.workspaceToolsDialog(sc,false,false)end
 if not phone and sc.exportModal then hits={};D.exportDialog(sc)end
 if not phone and sc.approvedExportDetails then hits={};D.exportReceiptDialog(sc,false)end
 if not phone and sc.projectImportModal then hits={};D.projectImportDialog(sc,false)end
 if not phone and sc.keyboard then hits={};D.keyboardDialog(sc)end
 if not phone and sc.exitConfirm then hits={};D.exitDialog(sc)end
 if not phone and sc.projectSwitchConfirm then hits={};D.exitDialog(sc)end
 if not phone then
  D.busyProgress(sc,false)
  if not(sc.exportModal and sc.exportModal.job)then D.studioChrome(sc,false)end
  if sc.publishJob or sc.lightshowJob or sc.masterJob or sc.freezeJob or sc.preflightJob then hits={}end
 end
 if not phone and sc.status and sc.status~="" and sc.status~="PROJECT CREATED" and sc.status~="SAVED" then
  -- No free-standing text below the last workspace panel. Keep feedback in
  -- a bounded, noninteractive second line of the workstation header.
  -- PASS1055: feedback has its own bounded third line INSIDE the 65px header.
  -- It must never paint over the persistent source breadcrumb at y=39.
  if U.desktopEditView(sc) then D.text(sc.status,873,6,9,"muted",82)
  elseif U.fullHeightArrange(sc) then D.text(sc.status,778,42,9,"muted",175)
  elseif sc.status~="READY" then D.text(sc.status,734,sc.approvedTab=="HOME" and 45 or 36,11,"muted",215) end
 end
end
function U.draw(sc,viewport)
 local v=sc and sc.lightSourcePreview596
 if v and not v:current(sc)then sc.lightSourcePreview596=nil end
 local pick=sc and sc.fxPointSelect593
 if pick then
  local _,target,_,param=fxTarget886(sc)
  if sc.approvedTab~='FX' or sc.project~=pick.project or sc.fxRouting482 or target~=pick.target or param~=pick.param then sc.fxPointSelect593=nil end
 end
 G=love and love.graphics
 if not(G and G.push and G.pop and G.origin and G.newFont and G.rectangle and G.print) then return false end
 local w=tonumber(viewport and(viewport.width or viewport.windowW));local h=tonumber(viewport and(viewport.height or viewport.windowH))
 -- Some hosts report the 160x144 game canvas in viewport.width/height even
 -- while render.hud targets the physical display. Prefer the actual active
 -- graphics target, just as WorldTourHUD.dims does, or the square bug returns.
 local function isDisplay(ww,hh)
  return ww and hh and ((ww>=640 and hh>=480) or (ww>=300 and hh>=580 and hh/ww>=1.35) or landscapeViewport(ww,hh))
 end
 if G.getDimensions then local ok,dw,dh=pcall(G.getDimensions)
  dw,dh=tonumber(dw),tonumber(dh)
  -- A graphics target can itself be the GB canvas; do not replace a valid
  -- physical viewport with 160x144 in that situation.
  if ok and isDisplay(dw,dh) then w,h=dw,dh end
 end
 if not isDisplay(w,h) then return false end
 local landscape=landscapeViewport(w,h)
 local portrait=(not landscape) and h/w>=1.35 and w<850
 local phone=portrait or landscape
 if not U.isSupported(sc) then return false end
 if not G.circle then return false end
 if landscape then W,H=LANDSCAPE_W,LANDSCAPE_H elseif portrait then W,H=MOBILE_W,MOBILE_H elseif U.desktop43Viewport(w,h) then W,H=1200,U.DESKTOP43_H else W,H=1200,675 end
 s=math.min(w/W,h/H);ox=(w-W*s)/2;oy=(h-H*s)/2;hits={};U.buttonLabelAudit=(U.debugButtonLabels or sc._debugApprovedButtonLabels)and{}or nil;U._auditText=(U.debugTextLayouts or sc._debugApprovedText)and{}or nil
 G.push("all")
 U.kNav=nil;U.kButtonPet=nil
 U.partnerData=sc.game and sc.game.data or (V and V.mod and V.mod.game and V.mod.game.data)
 local ok,err=pcall(approvedDrawFrame,sc,phone,landscape,w,h)
 U.partnerData=nil
 if ok and sc._rackFocus and not U.hasBlockingInput(sc)then
  local rack=sc.approvedTab=='FX'and sc.fxRackPage1173
  local finder=sc.approvedTab=='LIGHTSHOW'and sc.lightStudioMode=='PROGRAM'and sc.programPage482==5
  if not rack and not finder and not sc.concert1175 then sc._rackFocus=nil end
  for _,hit in ipairs(hits)do
   if (sc.concert1175 and hit.id:match('^rehearse:') or rack and hit.id:match('^fxrack:')and hit.id~='fxrack:toggle' or finder and hit.id:match('^lightprogram:find'))and
     (sc._rackFocus==true or hit.id==sc._rackFocus) then
    sc._rackFocus=hit.id
    color('yellow')
    if G.setLineWidth then G.setLineWidth(math.max(2,2*s))end
    G.rectangle('line',px(hit.x+1),py(hit.y+1),scale(hit.w-2),scale(hit.h-2),scale(4),scale(4))
    break
   end
  end
 end
 G.pop()
 if not ok then sc._approvedOverlay=nil;U.lastError=tostring(err);return false end
 sc._approvedOverlay={w=w,h=h,scale=s,ox=ox,oy=oy,hits=hits,tab=sc.approvedTab,phone=phone,portrait=portrait,landscape=landscape,virtualW=W,virtualH=H,modalSignature=U.modalSignature(sc),inputOwner=liveInputOwner(sc),buttonLabelAudit=U.buttonLabelAudit,textAudit=U._auditText}
 if sc.approvedTab=='LIGHTSHOW' and sc.project then
  sc._approvedOverlay.lightRevision589=tonumber(sc.project._changeSerial) or 0
 end
 return true
end
-- The whole visible face owns the initial hit. Only touch can claim a small,
-- nearest-neighbour extension into EMPTY gutter; never expand one button over
-- another button face or allow a modal to fall through to the game canvas.
-- A modal opened by one press must invalidate the preceding frame's target
-- table immediately, even if a second finger or queued mouse event arrives
-- before the next draw. The next actual frame refreshes the target table.
function U.modalSignature(sc)
 if not sc then return "" end
 local keys={"wizard","stepDetail","exportModal","approvedExportDetails","projectImportModal","keyboard", "projectSwitchConfirm", "exitConfirm", "approvedWorkspaceMenu", "approvedWorkspaceTools", "approvedAddTrack", "approvedLoopLibrary", "approvedSynthPatchLibrary", "approvedSynthDesign", "approvedSmartCreate", "approvedIdeas", "approvedBrowserFilters", "approvedMultisampler", "approvedAudioIntel", "approvedPadTools", "approvedPianoTools", "approvedPatternTools", "approvedMixSnapshots", "approvedAudioClipTools", "approvedTakeManager", "approvedFxMacros", "approvedMixerEffect", "approvedMixerRoute", "approvedRecordSetup", "approvedGenerator", "approvedStepLocks", "approvedSceneSettings", "approvedClipLauncher", "approvedTimingTools", "approvedModulation", "approvedMusicalTools", "publishJob", "lightshowJob", "masterJob", "freezeJob", "preflightJob"}
 -- Capture the *live* routing state, not just the most recently DRAWN tab.
 -- A second queued touch can arrive between the first button changing page/
 -- filter/bank and the next frame. Reject every hit from that obsolete frame.
 -- Modal identity alone misses these changes because most are not modals.
 local layoutKeys={"fxRouting482","tab","project","trackId","patternId","sampleList","approvedAIActive","approvedAITab","approvedMobileMode",
  "approvedWorkspacePage","approvedWorkspaceToolsPage","approvedWorkspaceToolsGroup","approvedWorkspaceSearch","approvedWorkspaceScope","approvedWorkspaceKeyboardSelection","approvedWorkspaceCategoryChooser","arrangeFocusPanels","proArrangePanel","proArrangeFocus","arrangeAudioInspectorPage","arrangeClipDeleteConfirm","proPianoFocus","proDrumFocus","proMixFocus","mixerChannelDetailEpoch","proSynthFocus","proMasterFocus","approvedAdvancedFirst","approvedBeatsPage","beatsFilter",
  "approvedSampleFirst","sampleQuery","sampleIndex","sampleCategoryIndex","approvedMultisamplerZoneIndex","approvedMultisamplerZoneFirst","approvedMultisamplerFieldFirst","sampleKind","sampleSubcategory","sampleBpmMode","sampleKeyMode","sampleTag","sampleSort","sampleView","sampleSimilarTo","approvedLoopManage","approvedLoopPage","approvedLoopIndex",
  "approvedLoopDeleteConfirm","approvedSmartCreateIndex","approvedSessionStarterStyle","approvedIdeaIndex","approvedSongBuilderStyle","approvedChordPadIndex","approvedSynthPatchPage","approvedSynthPatchIndex","approvedSynthDesignPage","approvedSettingsTab",
  "approvedMixerFirst","mixerTrack","_proContextId1030","lightRigPage","lightRigIndex","lightStudioMode","approvedMixerPhoneDetail","approvedRecordTrackIndex","approvedMobileGridDensity","approvedMobileStepPage","approvedMobileLaneFirst","desktopGridColumns","desktopGridPage",
  "melodyTrackId","melodyPatternId","approvedGridStepCount","approvedDrummerStyle","approvedDrummerComplexity","approvedDrummerIntensity","approvedDrummerFills","padBank","approvedPadToolPage","approvedPadToolFieldPage","approvedKitPage","approvedKitIndex","approvedKitDeleteConfirm","approvedPianoToolPage","pianoNoteSubPage","piano948ExprSide","piano948DeleteConfirm","piano948DuplicateBeats","pianoTimingGrid","pianoTimingStrength","pianoTimingSwing","pianoTimingScope","pianoTimingMode","pianoFeelTimeMs","pianoFeelVelocityPct","pianoFeelSeed","approvedHarmonyIndex","approvedHarmonyPage","harmonyMood","approvedPatternToolPage","approvedGrooveIndex","approvedGrooveFirst","approvedGrooveDeleteConfirm","approvedMixSnapshotIndex","approvedMixDeleteConfirm","approvedTakeKind","approvedTakeIndex","approvedTakeDeleteConfirm","approvedCompFrom","approvedCompTo","launcherSceneIndex","launcherTrackIndex","launcherPatternIndex","approvedAudioClipToolPage","approvedAudioWarpIndex","approvedAudioClipIndex","approvedAudioClipDeleteConfirm","audioClipBatchDeleteConfirm","audioClipReplaceTarget","arrangeSelectionSerial","audioClipSelectionSerial","arrangeSelectionAnchorId","audioClipSelectionAnchorId","arrangeMultiSelectMode","audioClipMultiSelectMode",
  "arrangeDockNoteId","arrangeDockNoteField","lightCurveKeyIndex","lightCurveRender","lightMotionKeyIndex","lightMotionAxis","lightMotionRender","lightStudioMode","lightCameraView","lightCameraPage","_raveFullCanvas995","_raveFocusPair995","_raveCompareView975","_raveCompareFixture990","_raveWipeSplit1002","_raveLiveCamera970","_raveTimelineFirstBar1020","_raveTimelineZoom1020","_raveTimelineFixtureOnly1022","_raveDeskPane1021","arrangeDockLightCueId","arrangeDockLightProject","arrangeDockLightRender","arrangeDockLightView","arrangeDockLightKeyIndex","arrangeDockLightSavedSplit","arrangeDockMode","arrangeDockMixPage","arrangeDockMixerFirst","arrangeDockMixerCols","arrangeDockLinkSelectionSerial","arrangeDockSnapIndex","arrangeDockSnapConfirm","arrangeViewBars","arrangeViewStart","arrTrackFirst","arrangePaneWidthDelta","arrangeDockHeightStep","arrangeMarkerIndex","_proLayerKey","_proLayerGroupKey","_proLayerCursor","arrangeRegionClipboard","arrangeRegionSelectionSerial","fxChainFirst","fxTargetType","fxTrackIndex","fxBusIndex","fxEffectIndex","fxEqView431","lightCanvasPage","lightScroll","performTrackFirst","performSceneFirst","arrangeRightPanel","arrangePhonePanel","arrangeToolPage","arrangeBatchDeleteConfirm","arrangeEditPage","arrangeStudioDock","arrangeIndex","arrangePartIndex","arrangeStudioSceneIndex","arrangeStudioTrackIndex","arrangeEditConfirm","arrangeVariationStrength","approvedFxMacroIndex","approvedFxMacroTemplateIndex","approvedFxMacroMapIndex","approvedFxMacroDeleteConfirm","approvedGeneratorHits","approvedGeneratorRotation","approvedGeneratorDensity","approvedStepLockParam","approvedSceneSettingsIndex","approvedModParam","approvedModShape","approvedModRate","approvedModDepth","approvedModIndex","approvedMusicalToolIndex"}
 local bits={tostring(sc.approvedTab or ""),tostring(sc.kantoTracks1173)}
 if sc.approvedTab=='FX' then
  bits[#bits+1]=tostring(sc.fxRackPage1173)
  bits[#bits+1]=tostring(sc.fxRouting482)
  if sc.fxRackPage1173 then bits[#bits+1]=tostring(sc.project and sc.project._changeSerial) end
 end
 if sc.approvedTab=='LIGHTSHOW' then
  bits[#bits+1]=sc.concert1175 and 'concert'..sc.concert1175.serial or '-'
  -- The same physical button may now edit another cue, another page, or
  -- a different index after an insert, sort or undo. Wait for a fresh draw.
  bits[#bits+1]=table.concat({'LIGHT',tostring(sc.lightCueIndex),tostring(sc.lightEditPage),
   tostring(sc.lightSpan),tostring(sc.programPage482),tostring(sc.lightSourcePreview596)},'/')
 end
 local wb=sc._workbench1073
 bits[#bits+1]="WB_LAYOUT:"..tostring(wb and wb.layoutEpoch or 0)
 -- Pass925: an export job can begin without replacing the modal table.
 -- A queued tap from the prior configuration sheet must not survive this
 -- state transition.  Do not include the changing percentage: Cancel needs
 -- a stable target while work progresses.
 if sc.exportModal then
  bits[#bits+1]="EXPORT:"..tostring(sc.exportModal.format or "")..":"..(sc.exportModal.job and "RUNNING" or "SETUP")
 else bits[#bits+1]="EXPORT:NONE" end
 if sc.approvedPianoTools and sc.approvedPianoToolPage=='NOTES' then
  local ids={};for id,yes in pairs(sc.melodySelected or{})do if yes then ids[#ids+1]=tostring(id) end end;table.sort(ids)
  bits[#bits+1]='PIANO_NOTE_IDS:'..table.concat(ids,'|')..':SERIAL:'..tostring(sc.project and sc.project._changeSerial or 0)
 end
 for i=1,#keys do local v=sc[keys[i]];bits[#bits+1]=v and tostring(v) or "-" end
 for i=1,#layoutKeys do
  local v=sc[layoutKeys[i]]
  -- Distinguish false from nil, and zero from absent, without tying input
  -- to rapidly changing transport/status fields.
  bits[#bits+1]=v==nil and "nil" or tostring(v)
 end
 return table.concat(bits,"|")
end
function U.inputOwner(sc)return liveInputOwner(sc)end
function U.hasBlockingInput(sc)return blockingInputOwner(sc)~=nil end

function U.pointer(sc,x,y,w,h,touch)
 local state=sc and sc._approvedOverlay
 if not state then return false end
 -- Reject any pointer from a frame whose top input layer is no longer live.
 -- This catches close/open transitions even when the physical coordinates are
 -- reused by a different button behind the old sheet.
 if state.inputOwner~=nil and state.inputOwner~=liveInputOwner(sc) then return true end
 if state.modalSignature~=U.modalSignature(sc)then return true end
 -- Check revisions on a new hit only. A continuous drag advances its own
 -- revision and owns its release through the Studio gesture controller.
 if state.lightRevision589 and (not sc.project or state.lightRevision589~=(tonumber(sc.project._changeSerial) or 0)) then return true end
 if x>=0 and x<=1 and y>=0 and y<=1 and state.w>2 then x,y=x*state.w,y*state.h end
 -- The actual button fill starts at a pixel-snapped HUD coordinate. Test
 -- against that SAME painted face, not the unsnapped logical rectangle: at
 -- fractional scale the first/last visible pixel was previously unclickable.
 -- Preserve logical coordinates separately for fader values and touch slop.
 local screenX,screenY=x,y
 x=(x-state.ox)/state.scale;y=(y-state.oy)/state.scale
 local function paintedFaceContains(a)
  local left=math.floor(state.ox+a.x*state.scale+.5)
  local top=math.floor(state.oy+a.y*state.scale+.5)
  return screenX>=left and screenX<left+a.w*state.scale
   and screenY>=top and screenY<top+a.h*state.scale
 end
 local function result(a)
  if a.clipType=='region' and not U.Workbench1073.paintedRegion(sc,a.id,a) then return true end
  if a.kind=="fader"then
   return a.id..":"..string.format("%.4f",1.5*math.max(0,math.min(1,(a.y+a.h-y)/a.h)))
  end
  if a.kind=="mixer-slider"then
   return a.id..":"..string.format("%.5f",math.max(0,math.min(1,(x-a.sliderX)/a.sliderW)))
  end
  if a.kind=='fx-param-slider' then
   return a.id..':'..string.format('%.5f',math.max(0,math.min(1,(x-a.sliderX)/a.sliderW)))
  end
  if a.kind=='light-source596' then
   return string.format('lightpreview596:%.8f',math.max(0,math.min(1,(x-a.x)/a.w)))
  end
  if a.kind=='fx-graph' then
   return string.format('fxgraph:%.5f:%.5f',math.max(0,math.min(1,(x-a.x)/a.w)),math.max(0,math.min(1,1-(y-a.y)/a.h)))
  end
  if a.kind=='piano-velocity' then
   return string.format('pianovel:%.5f:%.5f',math.max(0,math.min(1,(x-a.x)/a.w)),math.max(0,math.min(1,1-(y-a.y)/a.h)))
  end
  if a.kind=='sampler-trim' then
   return string.format('samplerwave:%.5f',math.max(0,math.min(1,(x-a.x)/a.w)))
  end
  if a.kind=='wipe-track' then
   return string.format('lightwipesplit1002:%.5f',
    math.max(.08,math.min(.92,(x-a.x)/a.w)))
  end
  if a.kind=='song-track' then
   return string.format('lightsongseek1004:%.5f',
    math.max(0,math.min(1,(x-a.x)/a.w)))
  end
  return a.id
 end
 for i=#state.hits,1,-1 do local a=state.hits[i]
  if paintedFaceContains(a)
   and (a.kind~="knob" or ((x-a.cx)^2+(y-a.cy)^2)<=a.r*a.r) then
   if a.cueIndex and sc.approvedTab=='LIGHTSHOW' then
    -- Start at the topmost hit unless the current selection is already in
    -- this stack. Then advance in paint order, wrapping at the bottom.
    local selected=sc.lightCueIndex
    local found=false
    for j=i,1,-1 do
     local q=state.hits[j]
     if q.cueIndex and paintedFaceContains(q) then
      if found then return result(q),q end
      found=q.cueIndex==selected
     end
    end
   end
   return result(a),a -- preserve source-ID metadata for the shared inspector
  end
 end
 if touch then
  -- Touch slop uses 6 physical pixels at most, scales back to workstation
  -- coordinates, and is forbidden across the viewport letterbox.
  local margin=math.min(6/math.max(.001,state.scale),7)
  local vw,vh=state.virtualW or(state.phone and 360 or 1200),state.virtualH or(state.phone and 740 or 675)
  if x>=0 and x<vw and y>=0 and y<vh then
   local best,distance=nil,math.huge
   for i=#state.hits,1,-1 do local a=state.hits[i]
    if a.kind~="knob" and a.kind~="fader" then
     local allowed=(not a.strictTouch) and margin or 0
     if tonumber(a.touchPadPx) and tonumber(a.touchPadPx)>0 then
      allowed=math.max(allowed,math.min(tonumber(a.touchPadPx)/math.max(.001,state.scale),7))
     end
     if allowed>0 then
      local dx=math.max(a.x-x,0,x-(a.x+a.w))
      local dy=math.max(a.y-y,0,y-(a.y+a.h))
      local d=dx*dx+dy*dy
      if d<=allowed*allowed and d<distance then best=a;distance=d end
     end
    end
   end
   if best then return result(best),best end
  end
 end
 return true -- consume blank workstation clicks, never trigger 160x144 UI
end
function U.layout(w,h)
 local landscape=landscapeViewport(w,h)
 local portrait=w and h and not landscape and w>=300 and h>=580 and h/w>=1.35
 local phone=portrait or landscape
 if not(w and h and ((w>=640 and h>=480) or phone))then return nil end
 local dw,dh;if landscape then dw,dh=LANDSCAPE_W,LANDSCAPE_H elseif portrait then dw,dh=MOBILE_W,MOBILE_H elseif U.desktop43Viewport(w,h) then dw,dh=1200,U.DESKTOP43_H else dw,dh=1200,675 end
 local k=math.min(w/dw,h/dh);return {scale=k,x=(w-dw*k)/2,y=(h-dh*k)/2,phone=phone,portrait=portrait,landscape=landscape,virtualW=dw,virtualH=dh}
end
return U
