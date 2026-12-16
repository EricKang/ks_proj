-- Run inside the game Lua state after reaching MainScene. No server mutations.
local A=require("Utils.AsyncUI")
local N=LuaFramework.AddressableResources
local R=require("Utils.AddressableResManager")
local address="UI/Upgrade/UpgradeHeroItem"
UI_CORE_RESULTS={}
UI_CORE_STATUS="running"
local function check(ok,text)
 table.insert(UI_CORE_RESULTS,(ok and "PASS " or "FAIL ")..text)
 if not ok then UI_CORE_STATUS="failed";error(text) end
end
local function frames(n)
 for i=1,n do A.await(function(done) N.NextFrame(done) end) end
end
local C={};C.__index=C
function C:New(parent,onloadcomplete)
 local view=setmetatable({},C);view._uiClass=C
 return A.begin(view,"tests.UI",A.pack(parent),onloadcomplete)
end
function C:preload(done) A.preload(self,{address},done) end
function C:afterpreload(parent)
 self.gameObject=GameObject.New("AsyncUIRegression")
 self.gameObject.transform:SetParent(parent.transform)
 self.prefab=self.resources:getPrefab(address)
 self.value=1
 self.late=A.action(function() self.lateCalls=(self.lateCalls or 0)+1 end,true,false)
end
function C:SetValue(value) self.value=value end
function C:release() GameObject.Destroy(self.gameObject) end
function C:Schedule()
 self.timer=coroutine.start(A.action(function()
  if not A.step(10) then return end
  self.timerFired=true
 end,true,false))
 return self.timer
end
A.install(C,"tests.UI",2,true)
local B={};B.__index=B
function B:New(parent,onloadcomplete)
 local view=setmetatable({},B);view._uiClass=B
 return A.begin(view,"tests.BorrowingUI",A.pack(parent),onloadcomplete)
end
function B:preload(done) A.preload(self,{},done) end
function B:afterpreload(parent)
 self.gameObject=GameObject.New("AsyncUIRegressionBorrower")
 self.gameObject.transform:SetParent(parent.transform)
 A.loadRes("Upgrade","UpgradeHeroItem",function(prefab)self.prefab=prefab end)
end
A.install(B,"tests.BorrowingUI",2,true)
local P={};P.__index=P
function P:New(parent,onloadcomplete)
 local view=setmetatable({},P);view._uiClass=P
 return A.begin(view,"tests.ParentUI",A.pack(parent),onloadcomplete)
end
function P:preload(done) A.preload(self,{address},done) end
function P:afterpreload(parent)
 self.gameObject=GameObject.New("AsyncUIRegressionParent")
 self.gameObject.transform:SetParent(parent.transform)
 self.child=A.new(C,self.gameObject)
 self.childReadyInside=self.child._uiState=="ready"
 self.borrower=A.new(B,self.gameObject)
end
A.install(P,"tests.ParentUI",2,true)
local D={};D.__index=D
function D:New(parent,onloadcomplete)
 local view=setmetatable({},D);view._uiClass=D
 return A.begin(view,"tests.DeferredUI",A.pack(parent),onloadcomplete)
end
function D:preload(done) A.preload(self,{address},done) end
function D:SetValue(value) self.queuedValue=value end
function D:afterpreload(parent)
 N.NextFrame(function() self:SetValue(77) end)
 N.NextFrame(A.action(function()
  self.gameObject=GameObject.New("AsyncUIRegressionDeferred")
  self.gameObject.transform:SetParent(parent.transform)
  A.await(function(done)N.NextFrame(done)end)
  self.controlsBound=true
 end,true,false))
end
A.install(D,"tests.DeferredUI",2,true)
A.run(function()
 local owner=GameObject.New("AsyncUIRegressionOwner")
 local callbackCount=0
 local view
 view=C:New(owner,function(value)
  callbackCount=callbackCount+1
  check(value==view,"returned instance is the completed instance")
  check(value.prefab~=nil and value.gameObject~=nil,"fields initialized before success callback")
  check(value._uiState=="ready","success callback receives a ready UI")
 end)
 check(view._uiState=="loading" and view.gameObject==nil,"New returns before prefab and controls are initialized")
 check(callbackCount==0,"success callback is asynchronous")
 check(A.loadingCount()==1,"loading begins with preload")
 view:SetValue(27)
 frames(8)
 check(callbackCount==1,"success callback executes once")
 check(view.value==27,"method called before readiness waits for initialization")
 check(A.loadingCount()==0,"loading balanced after completion")
 local id=view.resources.id
 check(N.IsAlive(id),"ready UI retains its resource scope")
 view:release()
 frames(5)
 check(not N.IsAlive(id),"destroyed UI releases its resource scope")
 view.late()
 check(view.lateCalls==nil,"late callback ignores a destroyed view")

 local cancelledCallbacks=0
 local cancelled=C:New(owner,function()cancelledCallbacks=cancelledCallbacks+1 end)
 local cancelledId=cancelled.resources.id
 A.cancel(cancelled)
 frames(5)
 check(cancelledCallbacks==0,"cancelled preload does not run success callback")
 check(not N.IsAlive(cancelledId),"cancelled preload releases scope")
 check(cancelled._uiState=="cancelled" and A.loadingCount()==0,"cancel balances loading")

 local closing=C:New(owner)
 closing:release()
 frames(5)
 check(closing._uiState=="cancelled","release before readiness cancels without accessing missing controls")
 check(A.loadingCount()==0,"early release balances loading")

 local lostOwner=GameObject.New("AsyncUIRegressionLostOwner")
 local orphan=C:New(lostOwner)
 local orphanId=orphan.resources.id
 GameObject.Destroy(lostOwner)
 frames(5)
 check(orphan._uiState=="cancelled" and not N.IsAlive(orphanId),"destroyed parent cancels pending initialization")
 check(A.loadingCount()==0,"parent cancellation balances loading")

 local parent=A.new(P,owner)
 check(parent.childReadyInside,"nested controls use resources preloaded by their parent")
 check(parent.child.resources.id~=parent.resources.id,"nested UI acquires its own resource scope")
 local childId=parent.child.resources.id
 local borrowedId=parent.borrower._uiScopes[#parent.borrower._uiScopes]
 check(parent.borrower.prefab~=nil,"undeclared cached resource acquires a lease without synchronous I/O")
 parent.borrower.gameObject.transform:SetParent(owner.transform)
 parent.child.gameObject.transform:SetParent(owner.transform)
 GameObject.Destroy(parent.gameObject)
 frames(5)
 check(N.IsAlive(childId) and parent.child.resources:getPrefab(address)~=nil,"detached child retains its own resource lease")
 check(N.IsAlive(borrowedId) and N.GetPrefab(borrowedId,address)~=nil,"cached borrower retains its asset after the original owner closes")
 GameObject.Destroy(parent.borrower.gameObject)
 parent.child:release()
 frames(5)
 check(not N.IsAlive(borrowedId),"borrowed resource scope releases with its view")
 check(not N.IsAlive(childId),"detached child scope releases on its own destruction")

 local inactive=GameObject.New("AsyncUIRegressionInactive")
 inactive:SetActive(false)
 local hidden=A.new(C,inactive)
 local hiddenId=hidden.resources.id
 check(hidden._uiState=="ready","inactive parent can finish loading")
 GameObject.Destroy(inactive)
 frames(5)
 check(not N.IsAlive(hiddenId),"never-active view releases resources")

 local failureCount,message=0,nil
 local resources=R:New()
 A.await(function(done)
  resources:preload(owner,{""},function(success,errorText)
   failureCount=failureCount+1;message=errorText
   check(not success,"invalid preload fails through its completion callback")
   done()
  end)
 end)
 check(failureCount==1 and message~=nil,"failure callback runs once with a reason")
 check(resources.released,"failed preload releases its scope")

 local timed=A.new(C,owner)
 local timer=timed:Schedule()
 coroutine.stop(timer)
 frames(14)
 check(not timed.timerFired,"coroutine.stop keeps the original coroutine handle")
 timed:Schedule()
 frames(14)
 check(timed.timerFired,"delayed action runs while its UI is alive")
 timed.timerFired=nil
 timed:Schedule()
 timed:release()
 frames(14)
 check(not timed.timerFired,"delayed action stops after its view is destroyed")

 local deferredView=A.new(D,owner)
 check(deferredView.controlsBound,"onloadcomplete waits for deferred controls after the root object exists")
 frames(2)
 check(deferredView.queuedValue==77,"external method queued during initialization does not block readiness")
 GameObject.Destroy(deferredView.gameObject)
 frames(5)

 local hiddenSource=false
 A.deferHide(function()hiddenSource=true end)
 check(not hiddenSource,"conditional source remains visible before a load")
 local complete=A.new(C,owner)
 check(hiddenSource and complete._uiState=="ready","conditional source hides from the completed-load continuation")
 complete:release()
 frames(5)

 local deferredDone=false
 A.await(function(done) N.NextFrame(function()deferredDone=true;done("ok")end) end)
 check(deferredDone,"deferred initialization can be awaited")
 check(A.loadingCount()==0,"all UI loading locks balanced")
 GameObject.Destroy(owner)
 frames(5)
 UI_CORE_STATUS="passed"
end)
