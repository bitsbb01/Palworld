-- Workshop modal input lease. Native API names are interoperability facts.
-- The named lease belongs exclusively to Workshop; no global unbind/reset.
local M={}
local function attempt(A,o,k,...)
 local ok,res=A.invoke(o,k,...)
 return ok and res~=false
end
function M.release(A,l)
 if not l then return true end
 if not A.valid(l.pc) then l.mode=false;l.controller=false;l.cursor=false end
 if l.mode then
  if attempt(A,l.lib,"SetInputMode_GameOnly",l.pc,true) or attempt(A,l.lib,"SetInputMode_GameOnly",l.pc) then l.mode=false end
 end
 if l.cursor then
  local ok=pcall(function()l.pc.bShowMouseCursor=l.previousCursor end)
  if ok then l.cursor=false end
 end
 -- Release each exact named lock, even when a native acquire partially failed.
 if l.common then
  if not A.valid(l.gi) then l.common=false
  elseif A.valid(l.ui) and attempt(A,l.ui,"SetEnableCommonUIInput",l.gi,l.key,true) then l.common=false end
 end
 if l.controller then
  if attempt(A,l.pc,"SetDisableInputFlag",l.key,false) then l.controller=false end
 end
 return not(l.mode or l.cursor or l.common or l.controller)
end
function M.acquire(A,c)
 for _,o in ipairs({c.pc,c.lib,c.ui,c.gi,c.focus}) do if not A.valid(o) then return nil,"UI input context unavailable" end end
 if not A.valid(c.pc)or not A.valid(c.lib)or not A.valid(c.ui)or not A.valid(c.gi)or not A.valid(c.focus)then return nil,"UI input context unavailable"end
 local prev=A.get(c.pc,"bShowMouseCursor")
 if prev~=false then return nil,"Close other menus first"end
 local l={pc=c.pc,lib=c.lib,ui=c.ui,gi=c.gi,key=c.key,previousCursor=prev}
 local function fail(s)M.release(A,l);return nil,s,l end
 l.controller=true
 if not attempt(A,c.pc,"SetDisableInputFlag",c.key,true)then return fail("Native gameplay input lock rejected")end
 l.common=true
 if not attempt(A,c.ui,"SetEnableCommonUIInput",c.gi,c.key,false)then return fail("Native shortcut lock rejected")end
 local state=A.call(c.ui,"IsEnableCommonUIInput",c.gi)
 if state==true then return fail("Native shortcut lock did not read back")end
 l.mode=true
 -- UE 5.x signatures vary; never fall back to GameAndUI (click-through).
 if not(attempt(A,c.lib,"SetInputMode_UIOnlyEx",c.pc,c.focus,0,true)or attempt(A,c.lib,"SetInputMode_UIOnlyEx",c.pc,c.focus,0))then return fail("UI-only input mode rejected")end
 l.cursor=true
 local ok=pcall(function()c.pc.bShowMouseCursor=true end)
 if not ok or A.get(c.pc,"bShowMouseCursor")~=true then return fail("Mouse cursor unavailable")end
 return l
end
function M.healthy(A,l)
 return l and A.valid(l.pc) and A.valid(l.gi) and A.get(l.pc,"bShowMouseCursor")==true and A.call(l.ui,"IsEnableCommonUIInput",l.gi)~=true
end
function M.hit(zones,x,y,w,h,dpi)
 if type(x)~="number"or type(y)~="number"or type(w)~="number"or type(h)~="number"or type(dpi)~="number"or dpi<=0 or w<=0 or h<=0 then return end
 x=x-w/(2*dpi);y=y-h/(2*dpi)
 for i=#zones,1,-1 do
  local z=zones[i]
  if z.key and x>=z.x and x<z.x+z.w and y>=z.y and y<z.y+z.h then return z.key end
 end
end
return M
