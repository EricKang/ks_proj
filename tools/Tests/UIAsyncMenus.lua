local Native=LuaFramework.AddressableResources
local A=require("Utils.AsyncUI")
local cases={
 {"Upgrade","upBtn","UpgradeController",true},
 {"Bag","ItemBtn","BagController",true},
 {"Email","EmailBtn","EmailController",true},
 {"Quest","QuestBtn","QuestController",true},
 {"Shop","ShopBtn","ShopController",true},
 {"Team","TeamBtn","TeamController",true},
 {"Base","DormBtn","BaseController",true},
 {"Sign","SignBtn","NewSignController",false},
 {"Friend","FriendBtn","FriendController",true},
 {"PVE","pveBtn","PveController",true},
}
UI_SMOKE_RESULTS={}
UI_SMOKE_STATUS="running"
local index,pass,phase,deadline,frames=1,1,"start",0,0
local function check(ok,message) if not ok then error(message) end end
local function active(name) return GameObject.Find(name.."(Clone)") end
local function idle() return A.loadingCount()==0 and (LOADING_NUM or 0)==0 end
local tick
local function record(message)
 table.insert(UI_SMOKE_RESULTS,message)
end
local function step()
 local case=cases[index]
 if not case then UI_SMOKE_STATUS="passed";return end
 if phase=="start" then
  check(active("HomeController")~=nil,"Home was not restored before "..case[1])
  local button=GameObject.Find(case[2])
  if not button then record("BLOCKED "..case[1].." entry unavailable");index=index+1;return end
  deadline=UnityEngine.Time.realtimeSinceStartup+25
  frames=0
  button:GetComponent("JButton"):InvokeOnclick()
  if case[4] then check(active("HomeController")~=nil,"Source hidden before loading "..case[1]) end
  phase="opening"
 elseif phase=="opening" then
  frames=frames+1
  if active(case[3]) and idle() and frames>4 then
   if case[4] then check(active("HomeController")==nil,"Source remains visible after "..case[1]) end
   record("PASS "..case[1].." open "..pass)
   DD:InvokBackBtn()
   frames=0;phase="closing"
  elseif UnityEngine.Time.realtimeSinceStartup>deadline then error(case[1].." open timed out") end
 elseif phase=="closing" then
  frames=frames+1
  if active("HomeController") and not active(case[3]) and idle() and frames>6 then
   record("PASS "..case[1].." back "..pass)
   if pass==1 then pass=2 else index=index+1;pass=1 end
   phase="start"
  elseif UnityEngine.Time.realtimeSinceStartup>deadline then error(case[1].." back timed out") end
 end
end
tick=function()
 if UI_SMOKE_STATUS~="running" then return end
 local ok,message=pcall(step)
 if not ok then UI_SMOKE_STATUS="failed";record("FAIL "..tostring(message));UnityEngine.Debug.LogError(message);return end
 if UI_SMOKE_STATUS=="running" then Native.NextFrame(tick) end
end
Native.NextFrame(tick)
