local A=require("Utils.AsyncUI")
local N=LuaFramework.AddressableResources
UI_SHOP_RESULTS={}
UI_SHOP_STATUS="running"
local function frames(n)for i=1,n do A.await(function(done)N.NextFrame(done)end)end end
local function record(text)table.insert(UI_SHOP_RESULTS,text)end
A.run(function()
 local root=GameObject.Find("ShopController(Clone)")
 assert(root,"Open Shop before running")
 local bigRoot=root.transform:Find("ShopTags")
 local buttons=bigRoot:GetComponentsInChildren(typeof(LG.JButton))
 for i=0,buttons.Length-1 do
  local button=buttons[i]
  if button.gameObject.activeInHierarchy then
   button:InvokeOnclick()
   frames(12)
   record("PASS shop category "..i)
   local subRoot=root.transform:Find("SubTags")
   local subButtons=subRoot:GetComponentsInChildren(typeof(LG.JButton))
   for j=0,subButtons.Length-1 do
    if subButtons[j].gameObject.activeInHierarchy then
     subButtons[j]:InvokeOnclick()
     frames(12)
     record("PASS shop category "..i.." subcategory "..j)
    end
   end
  end
 end
 frames(12)
 assert(A.loadingCount()==0,"Shop loading locks not balanced")
 record("PASS shop loading balanced")
 DD:InvokBackBtn()
 frames(12)
 assert(GameObject.Find("HomeController(Clone)"),"Home not restored after Shop")
 UI_SHOP_STATUS="passed"
end)
