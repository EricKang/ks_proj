local PveResultItem = {
}
PveResultItem.__index = PveResultItem;



function PveResultItem:New(go)
	-- body
	local self = {}; 
    setmetatable(self, PveResultItem); 

    self.gameObject=go;
    self.transform=go.transform;

    self.icon = self.transform:Find("img"):GetComponent("Image");
	self.Num = self.transform:Find("num"):GetComponent("Text");
	self.Name = self.transform:Find("t"):GetComponent("Text");
	self.btn = self.transform:GetComponent("JButton");
	self.btn:SetOnTouchDownActionLuaCallback(handler(self, self.ShowDesc));
	self.btn:SeOnTouchUpActionLuaCallback(handler(self, self.HideDesc)); 

    self.txt="";

    return self;
end

function PveResultItem:ShowDesc()
    InfoBox:ShowContent(self.txt, self.transform.position - Vector3(0, -1.3, 0))
end

function PveResultItem:HideDesc()
	-- InfoBox:Hide();
end

function PveResultItem:Refesh(itemJo,num)
    if itemJo == nil then        
        self.icon.gameObject:SetActive(false); 
    else
        self.Num.gameObject:SetActive(num > 0);
        if  num > 0 then
            self.Num.text = "x"..num;
        end
        self.Name.text = itemJo.name;
        self.txt = "<color=#ff0>" .. itemJo.name .. ":</color>" .. itemJo.desc;
        self.icon.gameObject:SetActive(true);
        if DD.SkillAtlas:ContainsKey(itemJo.icon) then
            self.icon.sprite = DD.SkillAtlas:get_Item(itemJo.icon);
        end
    end
end

return PveResultItem;