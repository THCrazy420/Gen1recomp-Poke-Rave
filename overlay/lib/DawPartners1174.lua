-- Pass1174. Private Poké DAW artwork only. Read the player's installed front
-- picture through the host. Never write assets, change a host image or swap
-- the palette shader. The custom miniatures are usable without a host too.
local V=...
local P={}
local species={'CHARMANDER','PIKACHU','BULBASAUR','SQUIRTLE','GENGAR','DRATINI','JIGGLYPUFF'}
local function rgb(hex)
 return {tonumber(hex:sub(1,2),16)/255,tonumber(hex:sub(3,4),16)/255,tonumber(hex:sub(5,6),16)/255}
end
local function ramp(str)
 local out={}
 for hex in str:gmatch('%x%x%x%x%x%x') do out[#out+1]=rgb(hex) end
 return out
end
-- Indexed colours for UI portraits. The source, including the face and
-- silhouette, stays entirely in the player's active cartridge cache.
local palettes={
 ramp('291932 bd452d ff8c42 ffe3a5'),
 ramp('322234 965229 ef9d23 ffdf39'),
 ramp('102b3c 167c77 5bd6b5 d1fff1'),
 ramp('132640 346ca4 66d8f7 e4faff'),
 ramp('402d83 7150ad aa8cf3 fffbf3'),
 ramp('172045 4358a9 7eacff effcff'),
 ramp('3b244c ca6098 f69abe ffc4da')}
local ink=rgb('191731')
local rim=rgb('fff4ce')
local cream=rgb('fff6e6')
local cherry=rgb('f64640')
local fire=rgb('fff26b')
local rose=rgb('fa768a')
local iris=rgb('28bcd2')
local red=rgb('ed4556')
local plum=rgb('804997')
local indigo=rgb('342369')
local violet=rgb('53429f')
local scarlet=rgb('ff6365')
local leaf=ramp('134943 4aa049 96dc52 ecff97')
local shell=ramp('392239 9b512d e98c47 ffe79a')
local gold=ramp('543039 c48955 f9cc70 ffe7a0')
local blue=ramp('1d2049 1163a4 42bfe9 ffffff')
local fin=ramp('282d63 649ddb b8dcfe ffffff')
-- These accent zones apply only to the known Yellow poses. Other pictures
-- retain the host's own ramp, and true-colour skins pass through untouched.
local black={152,154,237,186,1168,142,167}
local clear={668,614,802,796,1571,781,774}
local function accent(i,x,y,v,edge)
 if i==1 then
  if x>=30 and y<20 then return v==2 and cherry or fire end
  if x>=6 and x<=12 and y>=11 and y<=15 and v==3 then return rose end
  if y<=7 and x>=12 and x<=16 and v==4 or y>=35 and v==4 then return cream end
 elseif i==2 then
  if y>=16 and y<=19 and v==2 and ((x>=6 and x<=9)or(x>=24 and x<=27))then return cherry end
  if y==13 and (x==10 or x==22) and v==4 then return cream end
  if v==2 and (y<6 or y>=11 and y<=20)then return ink end
 elseif i==3 then
  if y<=13 or y==14 and x>=22 and x<=27 then return leaf[v] end
  if y>=18 and y<=22 and ((x>=8 and x<=11) or (x>=21 and x<=24)) and v==2 then return red end
  if y>=25 and y<=27 and x>=10 and x<=21 and v==2 then return plum end
  if y>=35 and v==4 then return cream end
 elseif i==4 then
  if y>=14 and y<=29 and x>=24 and x<31 then return shell[v] end
  if y>=20 and y<=33 and x>=7 and x<=19 and (y<30 or x>11)then return gold[v] end
  if y>=9 and y<=14 and x<=18 and v==2 then return shell[2] end
 elseif i==5 then
  if v==1 and edge then return ink end
  if y>=22 and y<=28 and x>=14 and x<=31 then
   if v==3 then return scarlet end
   if v==1 then return ink end
  end
  if y>=29 and y<=36 and x>=13 and x<=34 then
   if v>=3 then return cream end
   if v==2 then return indigo end
  end
  if v==1 and y>=36 then return indigo end
  if v==1 and y<20 then return violet end
 elseif i==6 then
  if x<=15 and y>=15 and y<=20 or x<=9 and y<14 or x>=19 and x<=23 and y<=23 or y>=22 and x<=y-6 then return fin[v] end
 elseif i==7 then
  if y>=16 and y<=23 and (x>=9 and x<=15 or x>=22 and x<=30)then return blue[v] end
  if y>=23 and y<=26 and x>=16 and x<=19 and v==3 then return red end
 end
 return palettes[i][v]
end
local function load(name)
 local ok,m=pcall(require,name)
 if ok and type(m)=='table' then return m end
end
local host,faces,badges=nil,{},{}
local context
local function invalidate()faces={};badges={};context=nil end
local function release()
 for _,list in ipairs({faces,badges})do
  for _,f in pairs(list)do
   if f.kind~='skin' and f.image and f.image.release then pcall(f.image.release,f.image)end
  end
 end
 invalidate()
end
local function bind()
 local a=load('src.render.Assets')
 local sprites=load('src.pokemon.Sprites')
 if not a or not sprites then host=false;return end
 host={a=a,resolve=sprites.path,palette=load('src.render.PaletteFX'),version=load('src.core.GameVersion')}
 -- Drop only our derived pictures when the engine flushes its cache.
 if a.register then a.register({invalidate=invalidate,release=release})end
end
local function uploaded(G,buf)
 local t=G.newImage(buf)
 if t.setFilter then t:setFilter('nearest','nearest')end
 return t
end
local function fallbackRamp(data,key,second)
 if second then
  local p=load('src.world.gen2.Palettes')
  if p and p.monColors and data.gen2Palettes then return p.monColors(data.gen2Palettes,key)end
 elseif host.palette then
  local p=host.palette
  return p.effectiveColors(p.monPal(data,key))
 end
end
local function portrait(G,data,i,path,full,second)
 if full then
  local img=host.a.image(path)
  return {image=img,w=img:getWidth(),h=img:getHeight(),flip=not second,kind='skin'}
 end
 local buf=host.a.imageData(path)
 local w,h=buf:getDimensions()
 if w>96 or h>96 then return {image=host.a.image(path),w=w,h=h,flip=not second,kind="skin"} end
 local dark,trans,x0,x1,y0,y1=0,0,w,-1,h,-1
 local tone={}
 for y=0,h-1 do
  for x=0,w-1 do
   local r,g,b,a=buf:getPixel(x,y)
   if a>.45 then
    if math.abs(r-g)>.02 or math.abs(g-b)>.02 then
     return {image=host.a.image(path),w=w,h=h,flip=not second,kind='skin'}
    end
    local v=math.floor(r*3+.5)+1
    tone[y*w+x]=v
    if v==1 then dark=dark+1 end
    x0=math.min(x0,x);x1=math.max(x1,x);y0=math.min(y0,y);y1=math.max(y1,y)
   else trans=trans+1 end
  end
 end
 if x1<x0 then return end
 local yellow=not second and host.version and host.version.isYellow() and data.pokemon[species[i]].spriteFront==path
   and dark==black[i] and trans==clear[i] and w==h and w==(i==5 and 56 or 40)
 local colors=not yellow and fallbackRamp(data,species[i],second)
 local im=love.image.newImageData(x1-x0+3,y1-y0+3)
 local function sample(x,y)
  if x>=0 and x<w and y>=0 and y<h then return tone[y*w+x] end
 end
 for y=y0-1,y1+1 do
  for x=x0-1,x1+1 do
   local v=sample(x,y)
   local l,r,u,d=sample(x-1,y),sample(x+1,y),sample(x,y-1),sample(x,y+1)
   local ix,iy=x-x0+1,y-y0+1
   if v then
    local c=colors and colors[5-v]
    if c then im:setPixel(ix,iy,c[1]/255,c[2]/255,c[3]/255,1)
    else
     c=yellow and accent(i,x,y,v,not(l and r and u and d)) or palettes[i][v]
     im:setPixel(ix,iy,c[1],c[2],c[3],1)
    end
   elseif l or r or u or d then im:setPixel(ix,iy,rim[1],rim[2],rim[3],.88) end
  end
 end
 return {image=uploaded(G,im),w=im:getWidth(),h=im:getHeight(),flip=not second,kind=yellow and 'yellow' or 'indexed'}
end
local dex={kind='dex'}
local function front(G,data,i)
 if not data or not data.pokemon or not data.pokemon[species[i]]then return end
 if host==nil then bind()end
 if not host then return end
 if context~=data then faces={};context=data end
 local f=faces[i]
 if f then return f.image and f end
 -- A faulty or unavailable asset should incur at most one failed load
 -- per cache lifetime, even if several channels share the same partner.
 faces[i]={}
 local path,full=host.resolve(data,species[i],'front',dex)
 if not path then return end
 local second=(V and V.mod and V.mod.generation==2)or data.gen2Palettes~=nil
 f=portrait(G,data,i,path,full,second)
 faces[i]=f or {}
 return f
end
-- Small mixer and track slots need authored face glyphs. Each row is
-- a run of individual screen pixels. The same art works at double scale.
local micro={
 { '..####..','.#++==#.', '.#==#=#.', '.#==#==#', 'r#-===##', 'y#-=##..', '#-==c#..', '.####...' },
 { '#......#','##....##', '.=####=.', '.+====-.', '==#==#==', 'rr====rr', '.--##--.', '..####..' },
 { '...gGg..','..Ggggd.', '.#ddd##.', '.=+dd==.', '==d=====', 'rw====wr', '-==##==-', '.------.' },
 { '..####..', '.#+++==.', '.+=====.', '==#==#==', '==t==t==', '.-====-.', '..----..', '..wccw..' },
 { '#......#', '=#.#.#==', '.=#+#==.', '=r====r=', '=-r==r-=', '-w----w-', '.-wwww-.', '..----..' },
 { '.w....w.', '.w####w.', 'ww=+w=ww', '.w#==#w.', '..====..', '..wwww..', '..-cc...', '.-c.....' },
 { '==....==', '=d=++=d=', '.=+=#==.', '=##==##=', '=wb==wb=', '===rr===', '.-====-.', '..----..' }}
local tiny={
{ -- Charmander
'....####....',
'...#++++#...',
'..#+=====#..',
'..#===##=#..',
'..#===#w==#.',
'..#===#b===#',
'r.#-=======#',
'ryr#-=#####.',
'ryr#--==cc#.',
'.r#-===cc#..',
'.#=-==cc#...',
'..######....'},
{ -- Pikachu
'##........##',
'###......###',
'.#=#....#=#.',
'.#+######=#.',
'..#++++++#..',
'.#+======-#.',
'.#==#==#==#.',
'.#r=#==#=r#.',
'.#rr=##=rr#.',
'..#======#..',
'...#----#...',
'....####....'},
{ -- Bulbasaur
'.....##g#...',
'...##gGgg#..',
'..#gGggggd#.',
'.##ddddd###.',
'.#=#####==#.',
'.#+==d====#.',
'#==d==dd===#',
'#=#r====r#=#',
'#=wr====rw=#',
'.#-==##==-#.',
'..#------#..',
'...######...'},
{ -- Squirtle
'....####....',
'..##++++##..',
'.#++======#.',
'.#+=======#.',
'.#=##===###.',
'.#=w#===w##.',
'#==t#===t#=#',
'#-=========#',
'.#-=####=-#.',
'..#------#..',
'...#wccw#...',
'....####....'},
{ -- Gengar
'#..........#',
'##...#.#..##',
'#=####=###=#',
'.#++=====##.',
'.#=======-#.',
'#=#======#-#',
'#=rr#==#rr-#',
'#--rr##rr--#',
'.#w------w#.',
'.#-ww#www-#.',
'..#------#..',
'...######...'},
{ -- Dratini
'..#......#..',
'.#w######w#.',
'.#w#++++#w#.',
'#ww==w===ww#',
'.#w=##=##w#.',
'..#=w#=w##..',
'..#=##=###..',
'...#wwwww#..',
'...#wcwcc#..',
'..#=##ww#...',
'..#-=cc#....',
'...####.....'},
{ -- Jigglypuff
'.##......##.',
'.#=######=#.',
'.#d=++++=d#.',
'.#==+=#===#.',
'#===##====-#',
'#=###==###=#',
'#=#wb==wb#=#',
'#=#bB==bB#=#',
'.#===rr==-#.',
'.#-======-#.',
'..##----##..',
'....####....'}}
local normal={
{ -- Charmander, profile and tail flame
'......#####.....',
'.....#+++++#....',
'....#++=====#...',
'....#+===##=#...',
'....#===#w#==#..',
'....#===#b#===#.',
'..r.#===#b#====#',
'.rr.#=====-====#',
'ryyr#--==######.',
'ryyr.#-==#rww#..',
'.rr...#--=###...',
'.#-#.#-==cc#....',
'.#-=##==#ccc#...',
'..#--#=-#ccc#...',
'...###--#cc#....',
'......#####.....'},
{ -- Pikachu, black ear tips and red cheeks
'##............##',
'###..........###',
'.###........###.',
'.#+=#......#=+#.',
'..#==######==#..',
'..#=++++++++=#..',
'..#+========-#..',
'.#+=##====##=-#.',
'.#==w#====w#==#.',
'.#rr===##===rr#.',
'.#rrr======rrr#.',
'.#-r==#==#==r-#.',
'..#-===##===-#..',
'...#-======-#...',
'....##----##....',
'......####......'},
{ -- Bulbasaur
'.......##..#....',
'.....##Gg##g#...',
'....#GggggGgd#..',
'...#Gggdgggdd#..',
'..##ggdgddddd##.',
'..#=########==#.',
'..#++==dd===+=#.',
'.#+==dd===d===#.',
'.#=##====dd=##=#',
'#==wr#=====#rw=#',
'#==wrr=====rrw=#',
'#-==##=====##=-#',
'.#-==w####w==-#.',
'..#-========-#..',
'...##------##...',
'.....######.....'},
{ -- Squirtle
'......####......',
'....##++++##....',
'...#+++=====#...',
'..#++========#..',
'..#+=========#..',
'.#+=##=====##=#.',
'.#=#w#====#w#=#.',
'.#=#t#====#t#=#.',
'#==###====###==#',
'#==============#',
'.#-=##====##=-#.',
'..#-==####==-#..',
'...##------##...',
'..#tw######wt#..',
'..#t#ccctcc#t#..',
'...##########...'},
{ -- Gengar, angled eyes and a curved grin
'.#............#.',
'.##....#..#..##.',
'.#+##.#=##=##=#.',
'.#==##++=====##.',
'..#++========#..',
'.#+==========-#.',
'.#=#========#-#.',
'#==rr#====#rr=-#',
'#=-r#rr##rr#r--#',
'#=--rr====rr---#',
'.#w----------w#.',
'.#-ww#wwww#ww-#.',
'..#-ww#ww#ww-#..',
'..#--######--#..',
'...##------##...',
'.....######.....'},
{ -- Dratini
'...#........#...',
'..#w#......#w#..',
'..#ww######ww#..',
'.#ww#++++++#ww#.',
'.#cw=+==w===wc#.',
'#ww#===www==#ww#',
'.#ww=##===##ww#.',
'..#w=w#===w#w#..',
'...#=##===###...',
'...#-=wwwww=#...',
'....#wwwwwww#...',
'....#wwcwwcw#...',
'...#==#cccc#....',
'..#-=wc####.....',
'..#--wc#........',
'...####.........'},
{ -- Jigglypuff
'.##..........##.',
'.#=##..####.#+#.',
'.#+d###++++#=d#.',
'.#=dd#=+++++#d#.',
'..#=#==+=#===#..',
'.#++=####===+-#.',
'.#+###====###=#.',
'#=#wwb#==#wwb#=#',
'#=#wbb#==#wbb#=#',
'#=#bBb#==#bBb#=#',
'#==###====###=-#',
'.#=====rr====-#.',
'.#-==========-#.',
'..#-========-#..',
'...##------##...',
'.....######.....'}}
local glyphs={
 ramp('ff9346 ffc574 d84b27 fff0b5'),ramp('ffdc38 fff785 e99b12 ffef95'),
 ramp('58d9b8 9affd8 259186 b4f592'),ramp('65d5f7 b0fbff 3476b9 ffe494'),
 ramp('8761de c5a3ff 52379d d99bfe'),ramp('81a8ff c2deff 5669c0 c6dcff'),
 ramp('ffaed1 ffdaec d65d99 ffdeeb'),ramp('ff424d ff8b7d c82f49 a7b9dc')}
-- Four concentric pixel radii keep the centre button round at every size.
local function ball(img,n)
 local a=glyphs[8]
 local r=n*.5-.1
 for y=0,n-1 do for x=0,n-1 do
  local u,v=x+.5-n/2,y+.5-n/2
  local d=math.sqrt(u*u+v*v)
  if d<=r then
   local c
   if d>=r-math.max(.85,n*.0625) then c=ink
   elseif d<r*.21 then c=v<.7 and cream or a[4]
   elseif d<r*.325 or math.abs(v)<r*.17 then c=ink
   elseif v<0 then
    local shine=(u+r*.40)^2+(v+r*.45)^2
    c=shine<r*r*.021 and cream or shine<r*r*.059 and a[2]
     or (u>0 and d>r*.65) and a[3] or a[1]
   else c=d>r*.66 and a[4] or cream end
   img:setPixel(x,y,c[1],c[2],c[3],1)
  end
 end end
end
local function badge(G,i,box)
 local n=(box>=16 and box<24 or box>=32) and 16 or 12
 if box<12 then n=8 elseif i==8 and box>=24 then n=24 end
 local ix=n*10+i
 if badges[ix]~=nil then return badges[ix]end
 local img=love.image.newImageData(n,n)
 if i==8 then ball(img,n)else
  local a=glyphs[i]
  local colors={['#']=ink,['=']=a[1],['+']=a[2],['-']=a[3],c=a[4],
   w=cream,r=cherry,b=iris,B=blue[2],t=shell[2],y=fire,G=leaf[3],g=leaf[2],d=i==7 and plum or leaf[1]}
  local rows=(n==8 and micro or n==12 and tiny or normal)[i]
  for y,row in ipairs(rows)do
   for x=1,n do
    local c=colors[row:sub(x,x)]
    if c then img:setPixel(x-1,y-1,c[1],c[2],c[3],1)end
   end
  end
 end
 local f={image=uploaded(G,img),w=n,h=n,kind='badge'..n}
 badges[ix]=f
 return f
end
function P.draw(G,data,i,x,y,w,h,ground)
 if not (species[i]or i==8) or w<1 or h<1 then return false end
 local box=math.min(w,h)
 local f
 if i<8 and box>=33 then
  local ok,pic=pcall(front,G,data,i)
  if ok then f=pic end
 end
 if not f then f=badge(G,i,box)end
 if not f then return false end
 local zoom=math.min(w/f.w,h/f.h)
 if zoom>=1 then zoom=math.floor(zoom) end
 local dx=x+math.floor((w-f.w*zoom)/2+.5)
 local dy=y+math.floor((h-f.h*zoom)*(ground and .89 or .5)+.5)
 G.setColor(1,1,1,1)
 G.draw(f.image,dx+(f.flip and f.w*zoom or 0),dy,0,f.flip and -zoom or zoom,zoom)
 return true,f.kind
end
return P
