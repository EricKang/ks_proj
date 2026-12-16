local RoomItem = {}

RoomItem.__index = RoomItem

local NewBaseBuildConfig = import("Config.NewBaseBuildConfig")
local BaseDecorate = import("Config.data.BaseDecorate")
local ItemDic = import("Config.ItemDic")

function RoomItem:New(tr, id, building, onClick)
    local self = {}
    setmetatable(self, RoomItem)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.rid = id
    self.building = building

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            if onClick ~= nil then
                onClick(self)
            end
        end
    )

    self.lockGo = self.transform:Find("lock").gameObject
    self.unlockGo = self.transform:Find("unlock").gameObject

    self.effectGo = self.transform:Find("effect").gameObject
    self.extraIcon = self.effectGo.transform:Find("icon"):GetComponent("Image")
    self.extraNum = self.effectGo.transform:Find("t"):GetComponent("Text")
    -- self.cfg = NewBaseBuildConfig.instance():
    self:refreshMe()

    return self
end

function RoomItem:refreshMe()
    self.room = self.building:getRoomByRid(self.rid)
    self.cfg = NewBaseBuildConfig.instance():getBathRoomCfg(self.rid, self.building.lv)
    local islock = self.room == nil
    self.lockGo:SetActive(islock)
    self.unlockGo:SetActive(not islock)

    local outputCount = 0
    local outputId = 0
    local lvFuncCfg = NewBaseBuildConfig.instance():getFuncByLv(104, self.building.lv)
    local index = self.rid % 10
    local outPutItem = nil
    if index == 4 then
    else
        local outPuts = JS2Items(lvFuncCfg.output)
        outPutItem = outPuts[index]
    end
    if outPutItem ~= nil then
        outputId = outPutItem.id
        outputCount = outPutItem.count
    end
    if self.room ~= nil then
        for i = 1, 3 do
            local usingDecorate = self.room:getUsingDecorate(i)
            if usingDecorate ~= nil then
                for k, cfg in pairs(BaseDecorate) do
                    if cfg.id == usingDecorate.id then
                        if not string.IsNullOrEmpty(cfg.output) then
                            local output = JSToItem(cfg.output)
                            outputId = output.id
                            outputCount = outputCount + output.count
                        end
                    end
                end
            end
        end
    end

    self.effectGo:SetActive(outputCount > 0)
    if outputCount > 0 then
        local itemCfg = ItemDic.instance():getItemCfgWithId(outputId)
        self.extraIcon.sprite = DD.SkillAtlas[itemCfg.icon]

        self.extraNum.text ="x"..outputCount .. "/6" .. GetUITransTex(10735)
    end
end

return RoomItem
