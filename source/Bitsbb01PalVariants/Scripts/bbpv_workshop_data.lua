-- Gate for our authored data, no companion file imports. Restart required.
local M={}
local function read(p)
 local f=io.open(p,"rb");if not f then return nil end
 local b=f:read(1048577) or "";f:close();return b
end
local function hash(b)local a,c=1,0;for i=1,#b do a=(a+b:byte(i))%65521;c=(c+a)%65521 end;return c*65536+a end
function M.new(root,entries,log)
 local self={}
 local function check()
  local mode,files=nil,{}
  for _,e in ipairs(entries or {}) do
   local on,off=root..e[1],root..e[2]
   local a,b=read(on),read(off)
   if (a~=nil)==(b~=nil) then return "Missing or conflicting files",false end
   local s=a and "ON" or "OFF";local data=a or b
   if #data~=e[3] or hash(data)~=e[4] then return "Unexpected data version",false end
   if mode and mode~=s then return "Mixed files; repair install",false end
   mode=s;files[#files+1]={a and on or off,a and off or on,data}
  end
  return mode or "Missing",mode~=nil,files
 end
 function self.status()local s,ok=check();return {selected=s,available=ok,mode="Workshop original",canImport=false}end
 function self.set(wanted)
  if wanted~="ON" and wanted~="OFF" then return false,"Invalid mode" end
  local mode,ok,files=check();if not ok then return false,mode end
  if mode==wanted then return true,"Already "..wanted end
  local done={}
  local function rollback()
   local restored=true
   for i=#done,1,-1 do local f=done[i];if read(f[1])~=nil or read(f[2])~=f[3] or not os.rename(f[2],f[1]) then restored=false end end
   return false,restored and "Patch change failed; restored" or "Patch change failed; repair installation"
  end
  for _,f in ipairs(files) do
   if read(f[1])~=f[3] or read(f[2])~=nil or not os.rename(f[1],f[2]) then return rollback() end
   done[#done+1]=f
   if read(f[2])~=f[3] then return rollback() end
  end
  log("WORKSHOP data set "..wanted.." (restart)")
  return true,wanted.."; restart Palworld"
 end
 function self.toggle()local s,ok=check();if not ok then return false,s end;return self.set(s=="ON" and "OFF" or "ON") end
 return self
end
return M
