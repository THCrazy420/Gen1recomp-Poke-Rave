-- Run with LuaJIT and the mod root. No game files are needed.
local root=arg[1]or'.'
local count,uploads,loads,deleted,hook=0,0,0,0
local function check(v,reason) count=count+1;assert(v,reason)end
local function raster(w,h)
 local im={width=w,height=h,pixels={}}
 function im:getWidth()return w end
 function im:getHeight()return h end
 function im:getDimensions()return w,h end
 function im:setPixel(x,y,r,g,b,a)
  check(x>=0 and y>=0 and x<w and y<h,'write outside icon')
  self.pixels[y*w+x]={r,g,b,a}
 end
 function im:getPixel(x,y)return unpack(self.pixels[y*w+x] or {0,0,0,0})end
 function im:setFilter(a,b)check(a=='nearest'and b=='nearest','sampling')end
 function im:release()deleted=deleted+1 end
 return im
end
local draw
local g={setColor=function()end,newImage=function(im)uploads=uploads+1;return im end,
 draw=function(img,x,y,a,dx,dy)draw={img=img,x=x,y=y,dx=dx,dy=dy} end}
love={image={newImageData=raster},graphics=g}
local c=raster(43,29)
local function testImage()
 loads=loads+1
 local im=raster(16,16)
 for y=1,14 do for x=2,13 do local value=(x%4)/3; im:setPixel(x,y,value,value,value,1)end end
 return im
end
package.loaded['src.render.Assets']={imageData=testImage,image=function()return c end,register=function(f)hook=f end}
package.loaded['src.pokemon.Sprites']={path=function(d,id,side,t)
 check(side=='front' and t.kind=='dex','dex contract')
 local f=d.pokemon[id];return f.spriteFront,f.trueColor
end}
package.loaded['src.core.GameVersion']={isYellow=function()return true end}
package.loaded['src.render.PaletteFX']={monPal=function()return {{255,255,255},{160,160,160},{85,85,85},{0,0,0}}end,effectiveColors=function(v)return v end}
package.loaded['src.world.gen2.Palettes']={monColors=function()return {{255,255,255},{30,90,110},{40,20,70},{0,0,0}}end}
local function api(n)return assert(loadfile(root..'/lib/DawPartners1174.lua'))({mod={generation=n}})end
local p=api(1)
for _,size in ipairs({7,8,10,12,13,15,16,18,20,24,28,32,33,44,82,98,125})do
 for i=1,8 do
  local h=math.floor(size*24/26+.5)
  local ok,kind=p.draw(g,nil,i,100,50,size,h)
  check(ok and kind:find('badge'),'embedded glyph fallback')
  check(draw.img and next(draw.img.pixels),'glyph')
  check(draw.x>=100 and draw.x+draw.dx*draw.img.width<=100+size+1e-6 and draw.y>=50 and draw.y+draw.dy*draw.img.height<=50+h+1e-6,'slot')
  check(math.abs(draw.dx)==draw.dy,'aspect ratio')
  check(draw.dx<1 or draw.dx%1==0,'integer zoom')
 end
end
local d={pokemon={PIKACHU={spriteFront='toy'},DRATINI={spriteFront='custom',trueColor=true}}}
local ok,kind=p.draw(g,d,2,0,0,80,60)
check(ok and kind=='indexed' and draw.dx<0 and draw.img.width==14 and draw.img.height==16,'transparent bounds and trim')
local n=uploads
for _=1,1024 do p.draw(g,d,2,0,0,80,60)end
check(n==uploads and loads==1,'no reupload')
ok,kind=p.draw(g,d,6,0,0,80,60)
check(ok and kind=='skin' and draw.img==c,'third-party skin')
hook.release()
check(deleted==n,'must only release owned resources')
check(p.draw(g,d,2,0,0,44,44)and loads==2,'after release')
hook.invalidate()
check(p.draw(g,d,2,0,0,44,44)and loads==3,'after flush')
local p2=api(2);d.gen2Palettes={}
check(p2.draw(g,d,2,0,0,44,44)and draw.dx>0,'Gen 2 facing')
local v=draw.img.pixels[15]
check(v and math.abs(v[1]-30/255)<.00001 and math.abs(v[3]-110/255)<.00001,'Gen 2 palette')
hook.invalidate()
local faults=0
package.loaded['src.render.Assets'].imageData=function()faults=faults+1;error('photo absent')end
for _=1,10 do
 ok,kind=p2.draw(g,d,2,0,0,44,44)
 check(ok and kind=='badge16','unavailable image')
end
check(faults==1,'retry loop')
print('PASS',count,'checks on geometry, glyphs, fallback, generation, caching and ownership')
