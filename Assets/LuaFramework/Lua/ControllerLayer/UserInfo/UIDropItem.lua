local UIDropItem = {}

UIDropItem.__index = UIDropItem

function UIDropItem:Init(_go, _t, onclick)
    local self = {}
    setmetatable(self, UIDropItem)
    self.onclick = onclick

    self.gameObject = _go
    self.transform = _go.transform

    self.title = self.transform:Find("select/title"):GetComponent("Text")
    self.title2 = self.transform:Find("bg/title"):GetComponent("Text")
    self.press = Util.FindChild(self.transform, "press"):GetComponent("Image")
    self.select = Util.FindChild(self.transform, "select").gameObject
    self.select:SetActive(false)
    self.bg = Util.FindChild(self.transform, "bg").gameObject

    self.title.text = _t
    self.title2.text = _t

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
    function()
        self.onclick()
    end)

    return self
end

function UIDropItem:makeSelect(_bool)
    self.bg:SetActive(not _bool)
    self.select:SetActive(_bool)
end

function UIDropItem:check(_bool)
    if _bool then
        self.title.color = Color32(255, 255, 255, 255)
        self.press.color = Color32(255, 255, 255, 255)
    else
        self.title.color = Color32(255, 255, 255, 255)
        self.press.color = Color32(255, 255, 255, 0)
    end
end

return UIDropItem
