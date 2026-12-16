local ComponentBase = import("Others.ComponentBase");

local QuestConfig = import("Config.QuestConfig")
local ItemDic = import("Config.ItemDic")
local TeamHeroItem = import("ControllerLayer.Team.TeamHeroItem")
local DressItem = import("ControllerLayer.DressSelect.DressItem")
local EventSignItem = import ("..Sign.EventSignItem");
local ActiveConfig = import("Config.ActiveConfig")

local EventSignItemPanel = {}

EventSignItemPanel.__index = EventSignItemPanel

--七日签到
function EventSignItemPanel:New(tr) 
    local self = ComponentBase:New(tr, "EventSignItemPanel");
    local super_mt = getmetatable(self);
    -- 当方法在子类中查询不到时，再去父类中去查找。
    setmetatable(EventSignItemPanel, super_mt);
    -- 这样设置后，可以通过self.super.method(self, ...) 调用父类的已被覆盖的方法。
    self.super = setmetatable({}, super_mt);
    
    setmetatable(self, EventSignItemPanel);

    

    self.items2 = {}
    self.go_item2 = self.transform:Find("items/BagItem").gameObject
    self.go_item2:SetActive(false)
    self.go_hero = self.transform:Find("items/TeamHeroItemPop").gameObject
    self.go_hero:SetActive(false)
    self.go_dress = self.transform:Find("items/DressItemPop").gameObject
    self.go_dress:SetActive(false)

    self.go_bg1=self.transform:Find("bg4").gameObject;
    self.go_bg2=self.transform:Find("bg4_2").gameObject;

    return self
end

function EventSignItemPanel:RefeshSignItem(act_cfg,even_signdays)


    for i, v in ipairs(self.items2) do
        destroy(v.gameObject)
    end
    table.Clear(self.items2)

    local index = even_signdays+1
    local eventSign = act_cfg;
    local its = eventSign.rewards

    if #eventSign.rewards>7 then
        self.root=self.transform:Find("items_2");
        self.go_bg1:SetActive(false)
        self.go_bg2:SetActive(true)
    else
        self.root=self.transform:Find("items");
        self.go_bg1:SetActive(true)
        self.go_bg2:SetActive(false)
    end


    for i, v in ipairs(its) do
        local itemJo = ItemDic.instance():getItemCfgWithId(v.id)

        if itemJo.type == ItemType.ItemHero then
            local go = newObject(self.go_hero)
            go.transform:SetParent(self.root)
            go.transform.localScale = Vector3(0.92, 0.92, 1)
            go:SetActive(true)
            local psi = TeamHeroItem:New(go.transform)
            psi:ShowGet(i < index)
            psi:SetGetHero(v.count)
            table.insert(self.items2, psi)
        elseif itemJo.type == ItemType.ItemDress then
            local go = newObject(self.go_dress)
            go.transform:SetParent(self.root)
            go.transform.localScale = Vector3(0.92, 0.92, 1)
            go:SetActive(true)
            local psi = DressItem:New(go, nil)
            psi:Init(0)
            psi:ShowGet(i < index)
            psi:SetGetDress(v.count)
            table.insert(self.items2, psi)
        else
            local go = newObject(self.go_item2)
            go.transform:SetParent(self.root)
            go.transform.localScale = Vector3.one
            go:SetActive(true)
            local psi = EventSignItem:SetItem(go.transform.gameObject,i,v);
            psi:SetGet(i < index)

            table.insert(self.items2, psi)
        end
    end

end

return EventSignItemPanel