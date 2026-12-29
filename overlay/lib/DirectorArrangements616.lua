-- World-space stage marks in hundredths of width and height.
-- Lower-case letters reflect an individual mark across the stage.
-- Each trace gives start, control and end for a quadratic curve.
local M={}
local marks={
 A={-79,-34,32},B={-47,-58,36},C={-16,-65,30},D={-85,5,38},
 E={-51,0,32},F={-19,4,33},G={-66,44,36},H={-35,57,37},I={-13,71,31},
 J={-78,-28,59},K={-48,-53,56},L={-17,-63,57},M={-84,4,61},
 N={-58,14,57},O={-23,18,54},P={-63,48,62},Q={-36,62,60},R={-14,74,57},
 S={-67,-41,80},T={-37,-54,88},U={-13,-68,83},V={-79,7,81},
 W={-54,10,94},X={-22,16,84},Y={-58,47,85},Z={-21,68,91}}
local function knots(code)
 local row={}
 for i=1,3 do
  local k=code:sub(i,i);local v=assert(marks[k:upper()])
  row[#row+1]=v[1]*(k:upper()==k and 1 or -1)
  row[#row+1]=v[2];row[#row+1]=v[3]
 end
 return row
end
function M.build(path)
 local all={}
 local function score(d)
  local p={}
  all[d]=p
  return function(name,near,far,right,back)
   p[#p+1]=path(name,knots(near),knots(far),right and knots(right),back and knots(back))
  end
 end
 -- Pairs of alternatives for signature / space / dialogue / reveal / peak.
 local add=score('headliner')
 add('grandstand roll','DPZ','XYM')
 add('sunrise sail','ONS','JKY')
 add('runway split','CBG','RQJ')
 add('upper balcony','MPQ','LWY')
 add('flank relay','DNZ','QGA')
 add('tier exchange','ZPD','AWZ')
 add('marquee lift','FAV','HOZ')
 add('open parasol','XYM','UWJ')
 add('parade cross','GZp','KMA')
 add('triple arch','DWR','BVD')
 add=score('laser_architect')
 add('sliding truss','ANZ','YEB')
 add('bent prism','QYV','BEX')
 add('corner rails','BEH','TNZ')
 add('roof seam','XWZ','NPM')
 add('cubic hinge','AEY','GYS')
 add('double knot','Vlc','Drs')
 add('folding iris','FDM','HNZ')
 add('axial lens','RVS','UMG')
 add('opposed helix','Als','Yrg')
 add('four vanes','MSu','HPM','mgt','kYX')
 add=score('cinematic')
 add('dolly through','ANP','LTZ')
 add('mist horizon','MPR','VYQ')
 add('receding pools','BEI','MPG')
 add('quiet rafters','ZYV','XWR')
 add('passing shadow','GQr','KVM')
 add('twin moons','BVT','ZGP')
 add('amphitheatre','CAD','HYZ')
 add('cloud parting','RWS','KNZ')
 add('horizon rupture','IGA','OZY')
 add('rising nave','AMY','BXZ')
 add=score('bass_destroyer')
 add('low plough','IEA','GBC')
 add('speaker throw','HVM','JLX')
 add('loading bay','DGH','BEG')
 add('hanging rack','NPQ','KJN')
 add('piston throw','YEB','BEY')
 add('kick return','CWD','JHZ')
 add('pressure jaw','IFA','HWV')
 add('spring stack','GBS','FQP')
 add('hammer fall','SEI','TDG')
 add('speaker shear','Dry','Sla')
 add=score('trance_dream')
 add('tidal crescent','CMY','SQH')
 add('long aurora','MYz','KBV')
 add('lagoon','GHR','BNJ')
 add('feather drift','LWN','QZY')
 add('river braid','Aut','Yig')
 add('echo petals','QVT','TMQ')
 add('daybreak','CXY','OGV')
 add('lily unfurl','LWM','RWS')
 add('ocean roll','DUs','QVA')
 add('polar orbit','VZm','AUy')
 add=score('underground')
 add('sidechain rail','DAB','RQN')
 add('service lights','LJN','PHI')
 add('floor slot','CBF','EHI')
 add('vanishing aisle','FQR','NQY')
 add('late cut','DCl','QPG')
 add('quiet exchange','OQP','AJL')
 add('rail switch','CAD','ORP')
 add('stairwell','IHP','KNV')
 add('undercut','MHi','LEA')
 add('cutout wall','CBV','ZNG')
 add=score('chaos')
 add('skew carousel','DKu','ZPG','kmq','gRN')
 add('odd reflection','UMA','GQy','mkt')
 add('one still corner','JJJ','QHI','kMp')
 add('tilted box','JKU','QNG','ksm')
 add('broken compass','DLt','Qrg','mPy')
 add('kaleidoscope','AWZ','HVS','vLb')
 add('shard volley','UAD','Hzy','cMy')
 add('split canopy','CWZ','RVG','twm')
 add('reverse implosion','Auo','YFD','qkS')
 add('fourfold break','OMA','EPr','xjv','lQG')
 return all
end
-- Choose from sustained drive or air. The signature still owns quiet starts
-- and reserves. Do not repeat a movement twice outside a scored recall.
function M.choose(choices,base,p,r,s,last,prior)
 local i
 for j=1,5 do if base[j]==p then i=j;break end end
 if not i or not choices or (s.confidence or 0)<.34 or s.reserveFor or
    s.action=='resolve' or r.finish-r.start<3.5 then return p end
 if s.action=='develop' and r.drive606 and (s.novelty or 0)>.24 and
    r.energy<.68 and (r.reply606 or 0)<0 and i~=5 then i=3 end
 local a,b=choices[2*i-1],choices[2*i]
 if not r.drive606 then
  -- Beds do not take a live stroke. Their already admitted, held
  -- positions can still frame a quieter passage at different depths.
  if i==1 and s.action=='establish' and s.energy>.22 then
   return s.energy>.56 and a or b
  end
  if i==2 and s.energy>.09 and s.action~='reprise' then
   if (s.novelty or 0)>.22 then return a end
   if s.action=='hold' or s.energy>.15 then return b end
  end
  return p
 end
 local drive=r.drive606+.31*(r.press606 or 0)+.08*(s.energy or 0)
 local air=(r.air606 or 0)+.18*(s.novelty or 0)
 local strong,other=a,b
 if air>drive or (r.reply606 or 0)<0 and (air>drive-.13 or i==3 and r.energy<.58) then strong,other=b,a end
 local lastName=last and last.name
 if lastName==strong.name then
  if prior==other.name or math.abs(air-drive)>.4 then return p end
  return other
 end
 if prior==strong.name and lastName~=p.name then return p end
 if lastName~=p.name and math.abs(air-drive)<.075 and (s.novelty or 0)<.12 then return p end
 return strong
end
return M
