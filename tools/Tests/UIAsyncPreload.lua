local A=require("Utils.AsyncUI")
local N=LuaFramework.AddressableResources
local modules=require("cjson").decode(UI_TEST_MODULES_JSON)
UI_PRELOAD_RESULTS={}
UI_PRELOAD_STATUS="running"
A.run(function()
 local owner=GameObject.New("UIAsyncPreloadValidation")
 for _,module in ipairs(modules) do
  local ok,class=pcall(require,module)
  if ok and type(class)~="table" then
   for i=1,32 do
    local name,value=debug.getupvalue(A.install,i)
    if not name then break end
    if name=="registry" then
     for candidate,meta in pairs(value) do if meta.module==module then class=candidate;break end end
     break
    end
   end
  end
  if ok and type(class)=="table" then
   local view=setmetatable({_uiModule=module,_uiOwner=owner,_uiScopes={},_uiState="loading"},class)
   local completed=false
   local success,message=A.await(function(done)
    local watch
    watch=function()
     if completed then return end
     if view._uiError then completed=true;done(false,view._uiError);return end
     N.NextFrame(watch)
    end
    view:preload(function() if not completed then completed=true;done(true) end end)
    if not completed then N.NextFrame(watch) end
   end)
   table.insert(UI_PRELOAD_RESULTS,(success and "PASS " or "FAIL ")..module..(message and " "..message or ""))
   A.cancel(view)
  else table.insert(UI_PRELOAD_RESULTS,"FAIL "..module.." "..tostring(class)) end
  A.await(function(done)N.NextFrame(done)end)
  A.await(function(done)N.NextFrame(done)end)
 end
 GameObject.Destroy(owner)
 UI_PRELOAD_STATUS="passed"
 for _,result in ipairs(UI_PRELOAD_RESULTS)do if string.sub(result,1,4)=="FAIL"then UI_PRELOAD_STATUS="failed"end end
end)
