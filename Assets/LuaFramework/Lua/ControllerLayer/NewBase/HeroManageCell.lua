local HeroManageCell = {}
--人物管理界面1item， 用于显示当前房间栏位状态，包括在位的，空的，以及未解锁的

HeroManageCell.__index = HeroManageCell

function HeroManageCell:New(tr, onClick)
    local self = {}
    setmetatable(self, HeroManageCell)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.inDutyGo = self.transform:Find("inDuty").gameObject
    self.emptyGo = self.transform:Find("empty").gameObject
    self.lockGo = self.transform:Find("lock").gameObject

    self.gos = {self.inDutyGo, self.emptyGo, self.lockGo}

    self.heroImg = self.inDutyGo.transform:Find("hero"):GetComponent("Image")

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function()
        if onClick ~= nil then
            onClick(self)
        end
    end)
    return self
end

--state:1  有占位， 2： 空位， 3：未解锁
function HeroManageCell:refreshMe(state, hid)
    self.state = state
    self.hid = hid

    for k, v in pairs(self.gos) do
        v:SetActive(k == self.state)
    end

    if state == 1 then
        local skin = ""
        local hero = GBIns:getHeroWithHeroId(hid)
        if hero then
            if hero.skin > 0 then
                skin = "_" .. hero.skin
            end
            local spID = "s_" .. self.hid .. skin
            self.heroImg.sprite = DD.HeroAtlas[spID]
        else
            -- print("hero is " .. tostring(hid))
        end
    end
end

return HeroManageCell
