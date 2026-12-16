local SmallItem = {}

SmallItem.__index = SmallItem

local ItemDic = import("Config.ItemDic")

function SmallItem:New(tr)
    local self = {}
    setmetatable(self, SmallItem)

    self.transform = tr;
    self.gameObject = tr.gameObject

    self.icon = tr:Find("icon"):GetComponent("Image")
    self.num = tr:Find("num"):GetComponent("Text")
    self.title = tr:Find("t"):GetComponent("Text")

    if tr:Find("id") then
        self.idTxt = tr:Find("id"):GetComponent("Text")
        self.idTxt.text = ""
    end

    return self
end

function SmallItem:refreshMe(itemId, count, title, idx)
    self:setItem(itemId, count)

    if title then
        self.title.text = title
    else
        self.title.text = ""
    end

    -- if self.idTxt and idx then 
    --     self.idTxt.text = idx
    -- end
end

function SmallItem:setItem(itemId, count)
    local cfg = ItemDic.instance():getItemCfgWithId(itemId)
    if cfg then
        self.icon.sprite = DD.SkillAtlas[cfg.icon]
    end
    self.num.text = count
end

return SmallItem
