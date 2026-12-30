-- Workshop title art: one selection per launch/mode; never adds a UI overlay.
-- The title class was observed in the supplied UE4SS log. The actual UImage
-- slot is not confirmed; require an unambiguous native widescreen brush.
local M={}
local modes={"Random","Original","Elemental","Mixed"}
local scenes={"Glacier","Emerald","Storm","Ruins"}
local titleClass="/Game/Pal/Blueprint/UI/Title/WBP_TItle.WBP_TItle_C"
local function try(f,...) if type(f)~="function" then return nil end;local ok,v=pcall(f,...);if ok then return v end end
local function field(o,k)return try(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return o~=nil and call(o,"IsValid")==true and call(o,"HasAnyInternalFlags",1<<29)~=true end
local function addr(o)return valid(o) and call(o,"GetAddress") or nil end
local function name(o)return call(call(o,"GetFName"),"ToString") or "" end
local function full(o)return call(o,"GetFullName") or "" end
local function read(p)local f=io.open(p,"rb");if not f then return nil end;local s=f:read(40);f:close();return s end
local function save(p,s)local f=io.open(p,"wb");if not f then return false end;local a=f:write(s);local b=f:close();return a and b and read(p)==s end
local function exists(p)local f=io.open(p,"rb");if not f then return false end;f:close();return true end
local function brush(w)return field(w,"Brush") or call(w,"GetBrush")end
local function resource(w)return field(brush(w),"ResourceObject") or call(brush(w),"GetResourceObject")end
local function dims(w,t)
 local x,y=call(t,"Blueprint_GetSizeX") or call(t,"GetSizeX"),call(t,"Blueprint_GetSizeY") or call(t,"GetSizeY")
 if type(x)~="number" or type(y)~="number" then local size=field(brush(w),"ImageSize");x,y=field(size,"X"),field(size,"Y")end
 return x,y
end
local function visible(w)return valid(w) and (call(w,"IsInViewport")==true or call(w,"IsVisible")==true)end
local function isA(o,c)return valid(o) and valid(c) and call(o,"IsA",c)==true end
local exact={background=true,imagebackground=true,backgroundimage=true,imgbackground=true,imgbg=true,imagebg=true,bgimage=true,titlebackground=true,imagetitlebackground=true,titlebackgroundimage=true,titlebg=true,imagebgtitle=true,brushtitlebackground=true}
local function normalized(s)return s:lower():gsub("[^%w]",""):gsub("%d+$","")end
function M.new(folder,log,random)
 local path=folder.."bbpv-title-background.txt"
 local choice=1;for i,v in ipairs(modes)do if read(path)==v then choice=i end end
 local self={};local selected,lease;local rejected,reported={},{};local cachedTexture
 random=random or math.random
 local function selectOnce()
  if selected then return selected end
  local mode=modes[choice]
  if mode=="Original" or (mode=="Random" and random(5)==1) then selected="Original"
  else
   local kind=mode=="Random" and (random(2)==1 and "Elemental" or "Mixed") or mode
   selected=kind.."_"..scenes[random(#scenes)]
  end
  log("TITLE BG selected "..selected.." (mode "..mode..")")
  return selected
 end
 local function restore()
  local l=lease;if not l then return true end
  if valid(l.image) and addr(resource(l.image))==addr(l.texture) then
   if not valid(l.original) then log("TITLE BG original brush invalid; left visual untouched");return false end
   call(l.image,"SetBrushFromTexture",l.original,false)
   if addr(resource(l.image))~=addr(l.original) then log("TITLE BG original brush restoration could not be verified");return false end
   log("TITLE BG original brush restored")
  end
  lease=nil;cachedTexture=nil;return true
 end
 function self.status()return modes[choice] end
 function self.next()
  if not restore() then return false,"Could not restore title image; restart to recover" end
  local n=choice%#modes+1
  if not save(path,modes[n]) then return false,"Could not save title background mode" end
  choice=n;selected=nil;rejected={};reported={};cachedTexture=nil
  return true,"Title backgrounds: "..modes[choice].." (next title screen)"
 end
 local function scan(t)
  local imgClass=try(StaticFindObject,"/Script/UMG.Image")
  local texClass=try(StaticFindObject,"/Script/Engine.Texture2D")
  if not valid(imgClass) or not valid(texClass) then return nil end
  local q={};local tree=field(t,"WidgetTree");local root=field(tree,"RootWidget")
  if valid(root) then q[#q+1]=root end
  -- Direct title properties can be absent in a WidgetTree traversal during construction.
  for _,k in ipairs({"Image_Background","Image_BG","BackgroundImage","Background","IMG_BG","Image_TitleBackground","TitleBackground","Title_BG","Image_BG_Title"})do local w=field(t,k);if valid(w) then q[#q+1]=w end end
  local seen,found={},{}
  for i=1,384 do
   local w=q[i];if not w then break end
   local id=addr(w)
   if id and not seen[id] then
    seen[id]=true
    if isA(w,imgClass) then
     local r=resource(w)
     if isA(r,texClass) then
      local x,y=dims(w,r);local n=name(w);local f=full(r);local lower=f:lower()
      local native=lower:find("/game/pal/",1,true)~=nil
      local label=normalized(n)
      local avoid=label:find("logo",1,true) or label:find("button",1,true) or label:find("icon",1,true) or lower:find("logo",1,true) or lower:find("button",1,true) or lower:find("icon",1,true)
      local aspect=type(x)=="number" and type(y)=="number" and y>0 and x>=800 and x/y>=1.5 and x/y<=2.5
      local titleTexture=lower:find("title",1,true) and (lower:find("background",1,true) or lower:find("_bg",1,true) or lower:find("bg_",1,true))
      if not reported[f..n] then reported[f..n]=true;log("TITLE BG image candidate "..n.." | "..f.." | "..tostring(x).."x"..tostring(y)) end
      if native and aspect and not avoid and (exact[label] or titleTexture) and visible(w) then found[#found+1]={image=w,original=r} end
     end
    end
    local count=call(w,"GetChildrenCount")
    if type(count)=="number" then for j=0,math.min(count,64)-1 do local c=call(w,"GetChildAt",j);if valid(c) then q[#q+1]=c end end end
    local sub=field(field(w,"WidgetTree"),"RootWidget");if valid(sub) then q[#q+1]=sub end
   end
  end
  if #found==1 then return found[1] end
  return nil,#found
 end
 local function inspect(t)
  if not visible(t) or selectOnce()=="Original" then return end
  local k=addr(t);if not k or rejected[k] then return end
  if lease then
   if addr(lease.title)==k and valid(lease.image) then
    if addr(resource(lease.image))~=addr(lease.texture) then
     log("TITLE BG brush changed externally; yielding to native UI");lease=nil;cachedTexture=nil;rejected[k]=true
    end
    return
   end
   if not restore() then return end
  end
  local found,count=scan(t)
  if not found then
   if not reported["missing:"..tostring(k)] then reported["missing:"..tostring(k)]=true;log("TITLE BG no unique native widescreen image ("..tostring(count).."); retaining original. Send this log if persistent.") end
   return
  end
  local p=folder.."../Textures/TitleBackgrounds/"..selected..".png"
  local render=try(StaticFindObject,"/Script/Engine.Default__KismetRenderingLibrary")
  local texClass=try(StaticFindObject,"/Script/Engine.Texture2D")
  if not exists(p) or not valid(render) then rejected[k]=true;log("TITLE BG missing asset/API; retaining original");return end
  local tex=call(render,"ImportFileAsTexture2D",t,p)
  if not isA(tex,texClass) then rejected[k]=true;log("TITLE BG PNG import failed; retaining original");return end
  -- Only replace resource; maintain existing brush size, layout, material-independent settings.
  lease={image=found.image,title=t,original=found.original,texture=tex}
  cachedTexture=tex
  call(found.image,"SetBrushFromTexture",tex,false)
  if addr(resource(found.image))~=addr(tex) then
   restore();rejected[k]=true;log("TITLE BG brush readback failed; retaining native background");return
  end
  log("TITLE BG applied "..selected.." | "..name(found.image))
 end
 local function safe(t)local ok,e=pcall(inspect,t);if not ok then log("TITLE BG inspection error: "..tostring(e)) end end
 function self.poll()
  local list=try(FindAllOf,"WBP_TItle_C")
  if lease and (not visible(lease.title) or not valid(lease.image)) then restore() end
  local active={}
  for _,t in ipairs(type(list)=="table" and list or {})do if visible(t) then active[#active+1]=t end end
  if #active==1 then safe(active[1]) end
 end
 function self.install()
  local ok=type(NotifyOnNewObject)=="function" and pcall(NotifyOnNewObject,titleClass,function(t)
   if type(ExecuteInGameThreadWithDelay)=="function" then for _,d in ipairs({300,1200,3000})do pcall(ExecuteInGameThreadWithDelay,d,function()safe(t)end) end end
  end)
  log("TITLE BG "..modes[choice].." ready; exact title hook "..(ok and "registered" or "unavailable (polling)"))
  return ok
 end
 return self
end
return M
