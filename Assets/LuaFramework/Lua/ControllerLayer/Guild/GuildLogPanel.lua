local GuildLogPanel = {}

GuildLogPanel.__index = GuildLogPanel

local GuildLogItem = import(".GuildLogItem")

function GuildLogPanel:New(transform)
    local self = {}
    setmetatable(self, GuildLogPanel)

    self.transform = transform
    self.gameObject = transform.gameObject

    local item = self.transform:Find("item").gameObject
    item:SetActive(false)

    self.items = {}
    self.ds = {}

    self.scroll = self.transform:Find("Scroll"):GetComponent("SuperScrollViewController")
    self.scroll:NewScroll(
        item,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshItem(Tr_item, _ItemId + 1)
        end
    )

    local coverBtn = self.transform:Find("cover"):GetComponent("JButton")
    coverBtn:SetOnClickLuaCallback(handler(self, self.onHide))

    self.transform:Find("confirmBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onHide))

    return self
end

function GuildLogPanel:onRefreshItem(_tr, _id)
    for k, v in pairs(self.items) do
        if v.transform == _tr then
            v:refreshMe(self.ds[_id])
            return
        end
    end

    local item = GuildLogItem:New(_tr)
    item:refreshMe(self.ds[_id])
    table.insert(self.items, item)
end

function GuildLogPanel:Show(b)
    self.gameObject:SetActive(b)
    if b then
        DD:AddBackBtn(handler(self, self.onHide))
    else
        DD:DelOneBackBtn()
    end
end

function GuildLogPanel:onHide()
    self:Show(false)
end

function GuildLogPanel:refreshMe( )
    table.sort(self.ds, function(a, b)
        return a.createtime > b.createtime
    end)
    self.scroll:ContinueScroll(#self.ds)
end

function GuildLogPanel:openMe()
    GBIns:getGuildLog(
        function(obj)
            self:Show(true)
            self.ds = obj
            self:refreshMe()
        end,
        NOP
    )
end

return GuildLogPanel
