local M=dofile("source/Bitsbb01RemoteTerminalCheck/Scripts/bbpv_remote_check.lua")
local function obj(o)o.IsValid=function()return true end;return o end
local pawn=obj({})
local pc=obj({HasAuthority=function()return true end,IsLocalController=function()return true end,K2_GetPawn=function()return pawn end,GetNetMode=function()return 0 end})
local row={bIsInstallOnlyHubAround=false,bIsInstallOnlyOnBase=false}
local function tbl(name,r,id)return obj{GetFullName=function()return "DataTable /Game/Test."..name end,GetAddress=function()return id end,FindRow=function(_,q)assert(q=="BaseCampWorkerExtraStation");return r end}end
local t=tbl("DT_BuildObjectDataTable_Common",row,101)
local A={valid=function(o)return o and o:IsValid()end,call=function(o,k,...)if o and o[k]then return o[k](o,...)end end,get=function(o,k)return o and o[k]end,find=function()return nil end,tables=function()return {t,t}end}
local r=M.check(A,pc);assert(r.hub==false and r.base==false and r.state:match("verified OFF"))
row.bIsInstallOnlyOnBase=true;r=M.check(A,pc);assert(r.state:match("remains ON"))
A.tables=function()return {t,tbl("DT_BuildObjectDataTable",row,102)}end;assert(M.check(A,pc).state:match("ambiguous"))
A.tables=function()return {tbl("DT_Unrelated",row,103)}end;assert(M.check(A,pc).state:match("unavailable"))
pc.GetNetMode=function()return 3 end;assert(not M.check(A,pc).context)
assert(row.bIsInstallOnlyOnBase==true)
print("PASS buildable control-device flags, exact row scope, duplicate/ambiguous tables, standalone guard; read-only")
