-- Only dismiss exact known native mod disclaimers, never unknown crash dialogs.
local M={}
local function read(p)local f=io.open(p,"rb");if not f then return nil end;local b=f:read(64) or "";f:close();return b end
local function call(o,k,...)local a=table.pack(...);local ok,v=pcall(function()return o[k](o,table.unpack(a,1,a.n))end);if ok then return v,true end;return nil,false end
local function valid(o)return o~=nil and call(o,"IsValid")==true and call(o,"HasAnyInternalFlags",1<<29)==false end
local function name(o)return call(call(o,"GetFName"),"ToString")end
local function known(n)
 return type(n)=="string" and (n=="WBP_ModDisclaimerDialog" or n=="WBP_ModDisclaimerDialog_C" or n:match("^WBP_ModDisclaimerDialog_C_%d+$")~=nil or n=="WBP_ModCautionDialog" or n=="WBP_ModCautionDialog_C" or n:match("^WBP_ModCautionDialog_C_%d+$")~=nil or n=="WBP_ModCaution" or n=="WBP_ModCaution_C" or n:match("^WBP_ModCaution_C_%d+$")~=nil)
end
-- Exact English previous-session notice; do not close generic crash/error widgets.
local function field(o,k)local ok,v=pcall(function()return o[k]end);if ok then return v end end
local function previousSession(o)
 local q={o};local seen={};local first,second=false,false
 for i=1,math.min(256,256) do
  local w=q[i];if not w then break end
  if valid(w) then
   local id=call(w,"GetAddress")
   if id and not seen[id] then
    seen[id]=true
    local t=call(w,"GetText")
    local str=type(t)=="string" and t or call(t,"ToString")
    if type(str)=="string" then
     str=str:lower()
     first=first or str:find("an unexpected error occurred during your previous session",1,true)~=nil
     second=second or str:find("installed mods may have caused the issue",1,true)~=nil
    end
    if first and second then return true end
    local root=field(field(w,"WidgetTree"),"RootWidget");if valid(root) then q[#q+1]=root end
    local n=call(w,"GetChildrenCount");if type(n)=="number" then
     for j=0,math.min(n,64)-1 do local ch=call(w,"GetChildAt",j);if valid(ch) then q[#q+1]=ch end end
    end
   end
  end
 end
 return false
end
function M.new(root,folder,log)
 local path=folder.."bbpv-skip-caution.txt"
 local saved=read(path)
 local selected=saved==nil or saved=="on"
 local self={}
 local seen,diagnosed={},{};local overlayCount=0
 local function blocked()return read(root.."AutomaticallySkipModCaution/Scripts/main.lua")~=nil end
 function self.status() return {selected=blocked() and "Remove old provider" or (selected and "ON" or "OFF"),available=not blocked()} end
 function self.toggle()
  if blocked() then return false,"Disable and remove original caution mod first" end
  local next=not selected
  local f=io.open(path,"wb");if not f then return false,"Cannot save setting" end
  local v=next and "on" or "off";local ok=f:write(v);local closed=f:close()
  if not ok or not closed or read(path)~=v then return false,"Preference save failed" end
  selected=next;seen={};return true,next and "Mod disclaimer skip enabled" or "Mod disclaimer restored"
 end
 local function inspect(o,fromPoll)
  if not valid(o) then return end
  local n=name(o)
  if type(n)~="string" then return end
  local a=call(o,"GetAddress")
  if not known(n) then
   -- Only consider a currently displayed overlay and the two exact notice phrases.
   local shown=call(o,"IsVisible")==true or call(o,"IsInViewport")==true
   local l=n:lower()
   local suspect=l:find("mod",1,true) or l:find("crash",1,true) or l:find("error",1,true) or l:find("dialog",1,true) or l:find("notice",1,true)
   if not shown or not suspect or not previousSession(o) then
    if suspect and not diagnosed[n] then diagnosed[n]=true;log("Unrecognized warning/overlay (left visible): "..n) end
    return
   end
   if not diagnosed[n..":session"] then diagnosed[n..":session"]=true;log("Previous-session mod error notice detected; investigate crash log if repeated: "..n) end
  end
  if not selected or blocked() then return end
  local visible=call(o,"IsVisible")
  local inViewport=call(o,"IsInViewport")
  -- Do not consume a newly constructed but not displayed widget.
  -- Notification retries and polling handle the later actual display.
  if visible~=true and inViewport~=true then
   if a then seen[a]=nil end
   if fromPoll or visible~=nil or inViewport~=nil then return end
  end
  local record=a and seen[a]
  if record and record.count>=5 then return end
  local _,ok=call(o,"Close")
  if not ok and valid(o) then
   _,ok=call(o,"BndEvt__WBP_ModDisclaimerDialog_WBP_CommonButton_K2Node_ComponentBoundEvent_1_OnClicked__DelegateSignature")
  end
  local stillVisible=valid(o) and (call(o,"IsVisible")==true or call(o,"IsInViewport")==true)
  if a then seen[a]={count=(record and record.count or 0)+1} end
  if not stillVisible and ok then
   log("Mod caution close requested; no longer visible: "..n)
  elseif not record or record.count==4 then
   log((ok and "Mod caution still visible; retrying: " or "Mod caution close unavailable: ")..n)
  end
 end
 function self.poll()
  if type(FindAllOf)~="function" then return end
  local active={}
  for _,class in ipairs({"WBP_ModDisclaimerDialog_C","WBP_ModCaution_C","WBP_ModCautionDialog_C","PalUserWidgetOverlayUI"}) do
   local ok,objects=pcall(FindAllOf,class)
   if ok and type(objects)=="table" then
    for _,o in ipairs(objects) do
     if valid(o) then local a=call(o,"GetAddress");if a then active[a]=true end;inspect(o,true) end
    end
   end
  end
  for a in pairs(seen) do if not active[a] then seen[a]=nil end end
 end
 function self.install()
  if type(NotifyOnNewObject)~="function" or type(ExecuteInGameThreadWithDelay)~="function" then log("Mod caution notify unavailable; polling fallback");return false end
  local ok,err=pcall(NotifyOnNewObject,"/Script/Pal.PalUserWidgetOverlayUI",function(o)
   if not valid(o) then return end
   local n=name(o)
   if not known(n) then
    if type(n)~="string" or not n:lower():match("mod") and not n:lower():match("crash") and not n:lower():match("error") and not n:lower():match("dialog") and not n:lower():match("notice") then return end
    if overlayCount<40 then overlayCount=overlayCount+1;log("Startup overlay candidate: "..n) end
   end
   -- Title/load widgets may only become visible several frames after creation.
   for _,delay in ipairs({120,400,900,1800,3000}) do
    pcall(ExecuteInGameThreadWithDelay,delay,function()inspect(o,false)end)
   end
  end)
  log(ok and ("Mod caution hook + title polling registered; selected="..(selected and "ON" or "OFF")) or ("Mod caution hook failed: "..tostring(err)))
  return ok
 end
 return self
end
return M
