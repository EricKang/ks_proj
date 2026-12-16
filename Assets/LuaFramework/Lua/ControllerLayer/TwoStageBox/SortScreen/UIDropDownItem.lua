local UIDropDownItem = {}

UIDropDownItem.__index = UIDropDownItem

function UIDropDownItem:Init(_prefab, parentTransform, _t, _Index, onAdd)
    local self = {}
    setmetatable(self, UIDropDownItem)
    self.onAdd = onAdd

    self.Index = _Index

    if parentTransform ~= nil then
        local _go = newObject(_prefab)
        self.gameObject = _go
        self.transform = self.gameObject.transform
        _go.transform:SetParent(parentTransform)
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one
        _go.transform.localPosition = Vector3(0, 0, 0)
    else
        self.transform = _prefab
        self.gameObject = _prefab.gameObject
    end

    self.title = Util.FindChild(self.transform, "title"):GetComponent("Text")
    self.press = Util.FindChild(self.transform, "press"):GetComponent("Image")
    self.select = Util.FindChild(self.transform, "select").gameObject
    self.select:SetActive(false)
    self.bg = Util.FindChild(self.transform, "bg").gameObject

    self.title.text = _t

    if self.transform:GetComponent("JButton") ~= nil then
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
            function()
                self.onAdd(self.Index)
            end
        )
    end

    self.gameObject:SetActive(true)
    if _t == "null" then
        self.gameObject:SetActive(false)
    end
    return self
end

function UIDropDownItem:New2(transform, onAdd, colorChoose, colorNull)
    local self = {}
    setmetatable(self, UIDropDownItem)
    self.onAdd = onAdd

    self.colorChoose = colorChoose
    self.colorNull = colorNull

    self.transform = transform
    self.gameObject = transform.gameObject

    self.title = Util.FindChild(self.transform, "title"):GetComponent("Text")
    self.press = Util.FindChild(self.transform, "press"):GetComponent("Image")
    self.select = Util.FindChild(self.transform, "select").gameObject
    self.select:SetActive(false)
    self.bg = Util.FindChild(self.transform, "bg").gameObject

    if self.transform:GetComponent("JButton") ~= nil then
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
            function()
                self.onAdd(self.Index)
            end
        )
    end

    self.gameObject:SetActive(true)

    return self
end

function UIDropDownItem:refreshMe(_t, index)
    self.title.text = _t
    self.Index = index
    self:check2(false)
end

function UIDropDownItem:SetItem(_bool)
    self.bg:SetActive(not _bool)
    self.select:SetActive(_bool)
end

function UIDropDownItem:check(_bool)
    if _bool then
        self.title.color = Color32(255, 255, 255, 255)
        self.press.color = Color32(255, 255, 255, 255)
    else
        self.title.color = Color32(255, 255, 255, 255)
        self.press.color = Color32(255, 255, 255, 0)
    end
end

function UIDropDownItem:check2(b)
    self.select:SetActive(b)
    if b then
        self.title.color = self.colorChoose or Color32(255, 255, 255, 255)
    else
        self.title.color = self.colorNull or Color32(0, 0, 0, 255)
    end
end

return UIDropDownItem
