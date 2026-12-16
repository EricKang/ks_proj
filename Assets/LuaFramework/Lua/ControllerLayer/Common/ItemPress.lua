local ComponentBase = import("Others.ComponentBase")

local ItemPress = {}

local ItemDic = import("Config.ItemDic")

ItemPress.__index = ItemPress

function ItemPress:New(tr)
    local self = ComponentBase:New(tr, "ItemPress")
    local super_mt = getmetatable(self)
    -- 当方法在子类中查询不到时，再去父类中去查找。
    setmetatable(ItemPress, super_mt)
    -- 这样设置后，可以通过self.super.method(self, ...) 调用父类的已被覆盖的方法。
    self.super = setmetatable({}, super_mt)

    setmetatable(self, ItemPress)

    --local btn = tr:GetComponent("JButton")
    -- local btn = tr:AddComponent(typeof("JButton"))
    --btn:SetOnClickLuaCallback(handler(self, self.ShowDesc))
    --btn:SetOnLongPressDownLuaCallback(handler(self, self.ShowGiftBox))

    return self
end

function ItemPress:SetShowInfo(_ItemID, _ShowType, _IsShowGet)
    self.ItemID = _ItemID
    self.ShowType = _ShowType
    self.IsShowGet = _IsShowGet
end

function ItemPress:ShowDesc(go)
    if self.ItemID == 0 then
        return
    end

    local itemJo = ItemDic.instance():getItemCfgWithId(self.ItemID)
    local txt = "<color=#ff0>" .. itemJo.name .. ":</color>" .. itemJo.desc

    if UnityEngine.Input.mousePosition.y > UnityEngine.Screen.height / 2 then
        if self.ShowType == 0 then
            InfoBox:ShowContent(txt, go.transform.position - Vector3(0, 1, 0))
        elseif self.ShowType == 1 then
            InfoBox:ShowContentBig(self.ItemID)
        end
    else
        if self.ShowType == 0 then
            InfoBox:ShowContent(txt, go.transform.position + Vector3(0, 1, 0))
        elseif self.ShowType == 1 then
            InfoBox:ShowContentBig(self.ItemID)
        end
    end
end

function ItemPress:ShowGiftBox()
    if PopTalkBox.gameObject.activeSelf == false then
        local item = ItemDic.instance():getItemCfgWithId(self.ItemID)
        if item.type == ItemType.BaoXiang then
            self:HideDesc(nil)
            PopTalkBox:ShowGiftBox(5, self.ItemID)
        end
    end
end

function ItemPress:HideDesc(go)
    InfoBox:Hide()
end

return ItemPress
