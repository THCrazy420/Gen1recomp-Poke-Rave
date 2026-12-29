-- Pass1034-1035: compact desktop studio, adaptive mixer, empty FX chain,
-- and expanded Light FX inspector; geometry/source tests only, NOT native GPU.
local root=assert(arg[1]);local count=0
local function ck(ok,msg)
 count=count+1;assert(ok,('PASS1034_1035 #%d %s'):format(count,msg))
end
local g={w=1200,h=675,drawn={}}
function g.push()end;function g.pop()end;function g.origin()end
function g.setColor()end;function g.rectangle()end;function g.circle()end
function g.newFont(size)return {getWidth=function(_,t)return #tostring(t)*size*.48 end,getHeight=function()return size end}end
function g.setFont()end;function g.print(v)g.drawn[#g.drawn+1]=tostring(v)end
function g.draw()end;function g.setScissor()end;function g.getScissor()return nil end
function g.getDimensions()return g.w,g.h end
function g.setBlendMode()end;function g.setShader()end;function g.line()end
function g.setLineWidth()end;function g.polygon()end
_G.love={graphics=g}
local V={mod={},require=function()return{}end}
local UI=assert(loadfile(root..'/lib/BeatMakerApprovedUI.lua'))(V)
local function project(n)
 local p={id='dense-test',title='Professional Test',dirty=false,_changeSerial=71,
   bpm=126,meter='4/4',key='C',scale='Natural Minor',mode='advanced',
   tracks={},buses={MASTER={volume=.9,effects={},sends={}},['AUX 1']={volume=.75,effects={}}},
   lightshow={cues={},fixtures={}}}
 for i=1,n do p.tracks[i]={id='TRACK_'..i,name='Track '..i,type='synth',
  volume=.5+i*.01,pan=0,effects={},patterns={{id='PAT_'..i,steps=16,notes={}}}}end
 return p
end
local function run(tab,n,opts)
 opts=opts or{};local p=project(n)
 if opts.fx~=nil and p.tracks[1]then p.tracks[1].effects=opts.fx end
 if opts.cue then p.lightshow.cues={{id='C-1',type='laser',bar=1,amount=1,duration=1}}end
 local sc={project=p,approvedTab=tab,tab=({MIXER=8,FX=9,LIGHTSHOW=11})[tab],
  mixerTrack=opts.selected or 1,fxTrackIndex=1,fxTargetType=opts.bus and'bus'or'track',
  fxBusIndex=opts.bus and 2 or 1,lightStudioMode=opts.camera and'CAMERA'or'TIMELINE',
  lightCameraView='PLAYER',approvedSongDuration=32,lightCueIndex=1,approvedMixerFirst=opts.page or 1,
  _debugApprovedText=true}
 g.drawn={};g.w=opts.w or 1200;g.h=opts.h or 675
 local ok=UI.draw(sc,{width=g.w,height=g.h})
 ck(ok,'render '..tab..'/'..n..'/'..tostring(UI.lastError))
 local h=sc._approvedOverlay and sc._approvedOverlay.hits or{}
 local dict={};for _,hit in ipairs(h)do
  ck(type(hit.id)=='string','hit id string')
  ck(hit.w>0 and hit.h>0,'valid hit dimensions '..hit.id)
  ck(hit.x>=0 and hit.y>=0 and hit.x+hit.w<=sc._approvedOverlay.virtualW+.02 and hit.y+hit.h<=sc._approvedOverlay.virtualH+.02,'hit inside virtual viewport '..hit.id..' '..tostring(hit.x)..','..tostring(hit.y)..' '..tostring(hit.w)..'x'..tostring(hit.h)..' virtual '..tostring(sc._approvedOverlay.virtualW)..'x'..tostring(sc._approvedOverlay.virtualH)..' tab='..tab..' n='..n..' width='..g.w)
  dict[hit.id]=dict[hit.id]or{};dict[hit.id][#dict[hit.id]+1]=hit
 end
 if not opts.w then
  local stop=assert(dict.stop,'missing transport stop')[1]
  ck(stop.x==379 and stop.y==13 and stop.w==38 and stop.h==39 and #dict.stop==1 and stop.y+stop.h<=65,'single Stop in Kanto header')
  local chrome=assert(dict['advnav:9'],'FX navigation missing')[1]
  ck(chrome.y==73 and chrome.h==30,'single compact route row')
  ck(assert(dict['advnav:11'])[1].y==73,'Light FX integrated in dense navigation')
  for _,target in ipairs({'stop','play','record','loop','project_save','advnav:7','advnav:11'})do
    ck(dict[target]~=nil,'preserved routed button '..target)
  end
 end
 for i=1,#g.drawn do
  if g.drawn[i]:find('EDITING / ',1,true)then
   ck(#g.drawn[i]>10,'selected source inspector is not empty')
  end
 end
 ck(p._changeSerial==71 and not p.dirty and #p.tracks==n,'draw does not author or dirty song')
 if tab=='MIXER'and not opts.w then
  ck(dict['mixmasterfx']~=nil,'master FX always accessible')
  ck(dict['mixsnapshots']~=nil,'A/B snapshots still accessible')
  ck(dict['mixerfader:'..(n+1)]~=nil,'master fader follows real source index')
  if n==0 then ck(dict.addtrack~=nil,'empty mixer explicit Add Track action')end
  if n>0 then
   local start=math.min(n,opts.page or 1)
   ck(dict['mixerfader:'..start]~=nil,'real source fader visible')
  end
 elseif tab=='FX'and not opts.w then
  ck(dict['fxquick:eq']~=nil and dict['fxquick:compressor']~=nil,'real insert commands available')
  if dict.fxgraph then ck(dict.fxgraph~=nil,'automation graph preserved for non-EQ or empty FX')
  else
   ck(dict['fxeqmode:toggle431']~=nil and dict['eqnode431:EQ-1:low']~=nil,
      'actual DSP response replaces chart only for existing selected EQ; automation remains accessible')
  end
  if opts.fx and #opts.fx>0 then
   ck(dict['fxselect:1']~=nil,'first existing insert addressable')
  else
   ck(dict['fxselect:1']==nil,'empty chain never invents an insert')
   ck(dict['advaction:29']==nil,'empty insert has no fake BYPASS action')
   ck(dict['fxorder:up']==nil,'empty insert has no fake reordering action')
  end
  if opts.bus then
   local saw=false;for _,line in ipairs(g.drawn)do if line:find('EDITING / BUS / AUX 1',1,true)then saw=true end end
   ck(saw,'exact AUX bus readout, not a guessed master')
  end
 elseif tab=='LIGHTSHOW'and not opts.w then
  ck(dict['lightworktab1015:CAMERA']~=nil,'3D camera mode stays reachable')
  ck(dict['lightworktab1015:MOTION']~=nil,'aim/color mode stays reachable')
  if opts.camera then ck(dict['lightcameraview:FPV']~=nil,'camera preview still supports first-person view') end
  if opts.cue then
   local saw=false;for _,line in ipairs(g.drawn)do if line:find('EDITING / CUE / laser',1,true)then saw=true end end
   ck(saw,'Light FX selected cue shown in common read-only inspector')
  end
 end
 if tab=='LIGHTSHOW' and opts.w==360 then
  -- The old '3D' hit started at x=-28; all four portrait buttons
  -- must be visible and non-overlapping.
  local topRow={'worldrehearse','lightstudiorig','lightstudiomode'}
  if not opts.camera then topRow[#topRow+1]='lightcanvaspage' end
  local lastRight=0
  for _,id in ipairs(topRow)do
   local hit=assert(dict[id],'missing portrait Light FX touch action')[1]
   ck(hit.x>=lastRight,'portrait Light FX action overlaps '..id)
   ck(hit.x+hit.w<=sc._approvedOverlay.virtualW,'portrait Light FX action clipped '..id)
   lastRight=hit.x+hit.w
  end
 end
 return dict,sc
end
for _,n in ipairs({0,1,2,3,4,5,9})do run('MIXER',n)end
run('MIXER',9,{page=3});run('MIXER',9,{selected=10})
run('FX',0);run('FX',1);run('FX',1,{bus=true})
run('FX',2,{fx={{id='EQ-1',type='eq',low=0,mid=1,high=2}}})
run('FX',2,{fx={{id='EQ-1',type='eq',low=0,mid=1,high=2},{id='CMP-2',type='compressor',threshold=-12,ratio=2}}})
run('LIGHTSHOW',2);run('LIGHTSHOW',2,{cue=true});run('LIGHTSHOW',2,{camera=true})
-- The existing phone and landscape workstations are not converted to dense
-- desktop mode or deprived of their 3D/player-camera tools.
run('MIXER',1,{w=360,h=760});run('FX',1,{w=360,h=760});run('LIGHTSHOW',1,{w=360,h=760,camera=true})
run('MIXER',1,{w=832,h=384});run('FX',1,{w=832,h=384});run('LIGHTSHOW',1,{w=832,h=384,camera=true})
print('PASS1034_1035_DENSE_STUDIOS\t'..count..'\tmocked layout/source assertions; NOT original-host QA')
