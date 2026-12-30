local I=dofile("source/Bitsbb01PalVariants/Scripts/bbpv_builder_input.lua")
assert(loadfile("source/Bitsbb01PalVariants/Scripts/bbpv_builder_menu.lua"))
local A={valid=function(o)return o~=nil and o.alive==true end,get=function(o,k)return o and o[k]end}
function A.invoke(o,k,...)if not A.valid(o)or type(o[k])~="function"then return false,"unavailable"end;return pcall(o[k],o,...)end
function A.call(o,k,...)local ok,v=A.invoke(o,k,...);if ok then return v end end
local function ctx()
 local c={pc={alive=true,bShowMouseCursor=false,locks={}},gi={alive=true},lib={alive=true,mode="game"},ui={alive=true,locks={foreign=true}},focus={alive=true},key="Bitsbb01WorkshopBuilderModal"}
 function c.pc:SetDisableInputFlag(name,on)self.locks[name]=on end
 function c.ui:SetEnableCommonUIInput(gi,name,on)assert(gi==c.gi);self.locks[name]=not on end
 function c.ui:IsEnableCommonUIInput(gi)for _,v in pairs(self.locks)do if v then return false end end;return true end
 function c.lib:SetInputMode_UIOnlyEx(pc,f,mode,flush)assert(pc==c.pc and f==c.focus and mode==0);self.mode="ui"end
 function c.lib:SetInputMode_GameOnly(pc,flush)assert(pc==c.pc);self.mode="game"end
 return c
end
local c=ctx();local lease=assert(I.acquire(A,c));assert(c.pc.locks[c.key]and c.ui.locks[c.key]and c.lib.mode=="ui"and c.pc.bShowMouseCursor)
assert(I.healthy(A,lease));assert(I.release(A,lease));assert(c.pc.locks[c.key]==false and c.ui.locks[c.key]==false and c.ui.locks.foreign and c.lib.mode=="game"and not c.pc.bShowMouseCursor)
-- No game-and-UI fallback or partially acquired locks if UI-only fails.
c=ctx();c.lib.SetInputMode_UIOnlyEx=function()error("not available")end
local l,msg,p=I.acquire(A,c);assert(not l and msg:match("UI%-only")and I.release(A,p))
assert(c.pc.locks[c.key]==false and c.ui.locks[c.key]==false and c.lib.mode=="game")
c=ctx();c.pc.bShowMouseCursor=true;assert(not I.acquire(A,c));assert(c.pc.locks[c.key]==nil)
c=ctx();c.ui.SetEnableCommonUIInput=function(self,gi,key,on)if not on then error("unsupported")end;self.locks[key]=false end
l,msg,p=I.acquire(A,c);assert(not l and msg:match("shortcut")and I.release(A,p));assert(c.pc.locks[c.key]==false and c.ui.locks[c.key]==false)
c=ctx();c.ui.IsEnableCommonUIInput=function()return true end;assert(not I.acquire(A,c));assert(not c.pc.locks[c.key])
-- Release retries a temporarily rejected native mode change.
c=ctx();lease=assert(I.acquire(A,c));local original=c.lib.SetInputMode_GameOnly;c.lib.SetInputMode_GameOnly=function()error("temporarily unavailable")end
assert(not I.release(A,lease));c.lib.SetInputMode_GameOnly=original;assert(I.release(A,lease))
-- Releasing one modal never changes other owners' named locks.
c=ctx();c.pc.locks.other=true;lease=assert(I.acquire(A,c));assert(I.release(A,lease)and c.pc.locks.other==true and c.ui.locks.foreign)
-- Viewport DPI and exact button bounds; no accidental overlap.
local zones={{x=-475,y=260,w=160,h=42,key="prev"},{x=315,y=260,w=160,h=42,key="next"},{x=-475,y=-35,w=289,h=36,key="choose:1"}}
assert(I.hit(zones,600+350,475+280,1200,950,1)=="next")
assert(I.hit(zones,600-400,475+280,2400,1900,2)=="prev")
assert(I.hit(zones,600-400,475-20,1200,950,1)=="choose:1")
assert(not I.hit(zones,600,475+280,1200,950,1));assert(not I.hit(zones,600,475,0,950,1))
zones[3].key=nil;assert(not I.hit(zones,600-400,475-20,1200,950,1))
print("PASS: modal UI-only acquisition, named locks, partial failure cleanup, restore retry, cursor guard and DPI-aware isolated click targets")
