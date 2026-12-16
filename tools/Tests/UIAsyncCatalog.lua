local A=require("Utils.AsyncUI")
local R=require("Utils.AddressableResManager")
local N=LuaFramework.AddressableResources
local catalog=require("cjson").decode(UI_TEST_CATALOG_JSON)
UI_CATALOG_RESULTS={}
UI_CATALOG_STATUS="running"
A.run(function()
 local owner=GameObject.New("UIAddressablesCatalogValidation")
 for _,entry in ipairs(catalog.aliases) do
  local resources=R:New()
  local success,message=A.await(function(done) resources:preload(owner,{entry.address},done) end)
  if success then
   local prefab=resources:getPrefab(entry.address)
   table.insert(UI_CATALOG_RESULTS,(prefab and "PASS " or "FAIL ")..entry.address)
  else table.insert(UI_CATALOG_RESULTS,"FAIL "..entry.address.." "..tostring(message)) end
  resources:release()
  A.await(function(done) N.NextFrame(done) end)
  A.await(function(done) N.NextFrame(done) end)
 end
 GameObject.Destroy(owner)
 UI_CATALOG_STATUS="passed"
 for _,result in ipairs(UI_CATALOG_RESULTS) do
  if string.sub(result,1,4)=="FAIL" then UI_CATALOG_STATUS="failed" end
 end
end)
