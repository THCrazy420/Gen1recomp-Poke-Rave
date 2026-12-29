local U=dofile(arg[1]..'/lib/BeatMakerApprovedUI.lua')
local span=U.previewSpan1173
assert(span({steps=32})==8 and span({steps=16})==4)
local notes={}
for i=0,15 do notes[#notes+1]={start=i*2,length=.45,pitch=60+i%4} end
assert(span({steps=32,notes=notes})==30.5)
assert(span({steps=32,notes=notes,lengthBeats=32})==32)
assert(span({steps=64,notes={{start=3,length=1}}})==16)
local t={steps=32,notes={{start=10,length=12}}}
assert(span(t)==22 and t.steps==32 and #t.notes==1 and t.notes[1].length==12)
print('PASS Kanto thumbnail horizon and source preservation')
