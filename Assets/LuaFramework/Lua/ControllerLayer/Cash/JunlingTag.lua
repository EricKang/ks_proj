local JunlingTag = {}


JunlingTag.__index = JunlingTag

function JunlingTag:New(go, data, onclick) 
    local self = {};    
    setmetatable(self, JunlingTag);

    self.transform = go.transform;
    self.gameObject = go

    self.id = data.id
    self.data = data;
    local name = self.transform:Find("t"):GetComponent("Text")
    name.text = data.title

    self.noselect = self.transform:Find("noselect").gameObject
    self.select = self.transform:Find("select").gameObject

    local btn = self.noselect:GetComponent("JButton")
    btn:SetOnClickLuaCallback(function()
        if onclick then
            onclick(self)
        end
    end)

    return self;
end

function JunlingTag:doSelect(b)
    self.noselect:SetActive(not b)
    self.select:SetActive(b)
end

return JunlingTag