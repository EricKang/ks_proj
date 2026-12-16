local GuildRewardItem = {}

GuildRewardItem.__index = GuildRewardItem

local ItemDic = import("Config.ItemDic")

function GuildRewardItem:New(transform)
    local self = {}
    setmetatable(self, GuildRewardItem)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.img = self.transform:Find("img"):GetComponent("Image")
    self.num = self.transform:Find("num"):GetComponent("Text")

    self.got = self.transform:Find("get").gameObject

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function()
        local itemJo = ItemDic.instance():getItemCfgWithId(self.itemId)
        local txt = "<color=#ff0>" .. itemJo.name .. ":</color>" .. itemJo.desc;
        InfoBox:ShowContent(txt, self.transform.position);
    end)

    return self
end

function GuildRewardItem:refreshMe(item, got)
    self.itemId = item.id
    self.got:SetActive(got)

    local itemJo = ItemDic.instance():getItemCfgWithId(item.id)
    if itemJo then
        self.img.gameObject:SetActive(true)
        self.img.sprite = DD.SkillAtlas[itemJo.icon]
    else
        self.img.gameObject:SetActive(false)
    end

    self.num.text = item.count
end

return GuildRewardItem
