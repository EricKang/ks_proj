local LevelChooseItem = {}

LevelChooseItem.__index = LevelChooseItem

function LevelChooseItem:New(transform, onClick)
    local self = {}
    setmetatable(self, LevelChooseItem)

    self.transform = transform
    self.gameObject = transform.gameObject
    self.onClick = onClick

    self.txt = self.transform:Find("t"):GetComponent("Text")

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            if self.onClick ~= nil then
                self.onClick(self.index)
            end
        end
    )

    return self
end

function LevelChooseItem:New2(transform, onClick)
    local self = {}
    setmetatable(self, LevelChooseItem)

    self.transform = transform
    self.gameObject = transform.gameObject
    self.onClick = onClick

    self.t1 = self.transform:Find("selected/t"):GetComponent("Text")
    self.t2 = self.transform:Find("unselected/t"):GetComponent("Text")

    self.selectedGo = self.transform:Find("selected").gameObject
    self.unselectGo = self.transform:Find("unselected").gameObject

    self.clearGo = self.transform:Find("clearGo").gameObject
    self.unclearGo = self.transform:Find("unClearGo").gameObject

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            if self.onClick ~= nil then
                self.onClick(self.index)
            end
        end
    )

    return self
end

function LevelChooseItem:refreshMe(data, index)
    self.index = index
    self.txt.text = string.format(GetUITransTex(10867), data.id - 20000)
end

function LevelChooseItem:refreshMe2(data, index)
    self.data = data

    self.index = index
    self.t1.text = string.format(GetUITransTex(10867), data.id - 20000)
    self.t2.text = string.format(GetUITransTex(10867), data.id - 20000)

    local st = GBIns:getStageWithSId(data.id)
    if st then
        self.clearGo:SetActive((st.cond2 or 0) > 0)
        self.unclearGo:SetActive((st.cond2 or 0) == 0)
    else
        self.clearGo:SetActive(false)
        self.unclearGo:SetActive(true)
    end
end

function LevelChooseItem:makeSelected(b)
    if self.selectedGo then
        self.selectedGo:SetActive(b)
        self.unselectGo:SetActive(not b)
    end
end

return LevelChooseItem
