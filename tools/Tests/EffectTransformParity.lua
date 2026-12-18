local Old=assert(loadstring(ET_BASELINE,"SkillFx-before-async"))()
local New=require("Scenes.BattleScene.BattleSceneView.Skills.SkillFx")
local count=0
local function vectorEqual(a,b)return math.abs(a.x-b.x)+math.abs(a.y-b.y)+math.abs(a.z-b.z)<0.001 end
local function same(a,b,label)
 assert(vectorEqual(a.position,b.position),label.." position "..tostring(a.position).." vs "..tostring(b.position))
 local x,y=a.rotation,b.rotation
 local dot=math.abs(x.x*y.x+x.y*y.y+x.z*y.z+x.w*y.w)
 assert(math.abs(1-dot)<0.0001,label.." rotation")
 assert(vectorEqual(a.lossyScale,b.lossyScale),label.." scale")
 count=count+1
end
local old=Old:New(ET_DIRECT.transform,{})
local new=New:New(ET_PAYLOAD.transform,{})
local ok,message=pcall(function()
 for _,turn in ipairs({0,180}) do
  ET_DIRECT.transform.localEulerAngles=Vector3(0,turn,0)
  ET_WRAPPER.transform.localEulerAngles=Vector3(0,turn,0)
  for _,kind in ipairs({"Bust","Bullet"}) do
   local before=kind=="Bust" and old.BustPoolList or old.BulletPoolList
   local after=kind=="Bust" and new.BustPoolList or new.BulletPoolList
   assert(#before==#after,"pool count changed")
   for i=1,#before do
    local a,b=before[i],after[i]
    local function shot(label)
     local x,y=a:Get(),b:Get()
     if kind=="Bust" then
      x.transform:SetParent(ET_TARGET.transform,false);y.transform:SetParent(ET_TARGET.transform,false)
      x.transform.eulerAngles=Vector3.zero;y.transform.eulerAngles=Vector3.zero
     else
      x.transform:SetParent(old.bulletTr);y.transform:SetParent(new.bulletTr)
      x.transform.localPosition=Vector3.zero;y.transform.localPosition=Vector3.zero
      x.transform.localScale=Vector3.one;y.transform.localScale=Vector3.one
     end
     same(x.transform,y.transform,kind.." "..i.." "..turn.." "..label)
     if x.transform.childCount>0 then same(x.transform:GetChild(0),y.transform:GetChild(0),kind.." child "..label)end
     return x,y
    end
    local x,y=shot("first")
    local x2,y2=shot("clone")
    a:Put(x);b:Put(y)
    local x3,y3=shot("reuse")
    a:Put(x2);b:Put(y2);a:Put(x3);b:Put(y3)
   end
  end
 end
end)
old:Destroy();new:Destroy()
if not ok then error(message,0)end
ET_PARITY_CHECKS=count
