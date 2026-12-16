local BaseLvInfoItem = {}

local NewBaseBuildConfig = import("Config.NewBaseBuildConfig")

BaseLvInfoItem.__index = BaseLvInfoItem

function BaseLvInfoItem:New(tr) 
    local self = {};    
    setmetatable(self, BaseLvInfoItem);

    self.transform = tr
    self.gameObject = tr.gameObject
    self.lvTxt = tr:Find("lvbg/num"):GetComponent("Text")
    self.contentItem = tr:Find("content")
    self.infoTxt = self.contentItem:Find("t"):GetComponent("Text")
    -- self.cellItem = self.contentItem:Find("cellItem").gameObject
    -- self.cellItem:SetActive(false)

    -- self.cellItems = {self.cellItem}
    -- self.nowCellIndex = 1
    return self;
end

function BaseLvInfoItem:refreshMe(bid, lv)
    self.bid = bid
    self.lv = lv

    -- for k, v in pairs(self.cellItems) do
    --     v:SetActive(false)
    -- end

    self.lvTxt.text = lv
    local funcCfg = NewBaseBuildConfig.instance():getFuncByLv(bid, lv)
    self.infoTxt.text = funcCfg.level_desc
end

function BaseLvInfoItem:getNewCellItem()
    
end

return BaseLvInfoItem