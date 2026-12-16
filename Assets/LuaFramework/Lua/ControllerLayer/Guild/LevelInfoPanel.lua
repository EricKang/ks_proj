local LevelInfoPanel = {}

LevelInfoPanel.__index = LevelInfoPanel

local GuildLevelInfoItem = import(".GuildLevelInfoItem")
local GuildConfig = import("Config.GuildConfig")

function LevelInfoPanel:New(transform) 
    local self = {};    
    setmetatable(self, LevelInfoPanel);

    self.transform = transform
    self.gameObject = transform.gameObject

    local item = self.transform:Find("item").gameObject
    item:SetActive(false)
    self.items = {}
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

    self.ds = {}
    self:setDataSource()
    self:refreshMe()
    return self;
end

function LevelInfoPanel:onRefreshItem(_tr, _id)
    for k, v in pairs(self.items) do
        if v.transform == _tr then
            v:refreshMe(self.ds[_id])
            return
        end
    end

    local item = GuildLevelInfoItem:New(_tr)
    item:refreshMe(self.ds[_id])
    table.insert(self.items, item)
end

function LevelInfoPanel:Show(b)
    self.gameObject:SetActive(b)
    if b then
        DD:AddBackBtn(handler(self, self.onHide))
        self:refreshMe()
    else
        DD:DelOneBackBtn()
    end
end

function LevelInfoPanel:setDataSource( )
    self.ds = CloneTable(GuildConfig.instance().cfgs)
end

function LevelInfoPanel:refreshMe()
    self.scroll:ContinueScroll(#self.ds)
end

function LevelInfoPanel:onHide( )
    self:Show(false)
end

return LevelInfoPanel