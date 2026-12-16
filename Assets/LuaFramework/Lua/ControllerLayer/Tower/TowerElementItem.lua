local TowerElementItem = {}

TowerElementItem.__index = TowerElementItem

function TowerElementItem:New(transform,idx,onclick)
    local self = {}
    setmetatable(self, TowerElementItem)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.selectGo=self.transform:Find("select").gameObject;
    self.selectGo:SetActive(false);

    transform:GetComponent("JButton"):SetOnClickLuaCallback(function (  )
        onclick(idx);
    end)

    return self
end

function TowerElementItem:MakeSelected(b)
    self.selectGo:SetActive(b);
end

return TowerElementItem
