local UImenuBtn = {
}

UImenuBtn.__index = UImenuBtn;



function UImenuBtn:New(go,onclickItem)
    local self = {}; 
    setmetatable(self, UImenuBtn); 
    self.transform =  go.transform;
    self.gameObject = go;

    self.title = self.transform:Find("notselect/t"):GetComponent("Text");
	self.title2 = self.transform:Find("select/t"):GetComponent("Text");

    self.notselected = self.transform:Find("notselect").gameObject;
    self.select = self.transform:Find("select").gameObject;
    self.select:SetActive(false);

    self.goNew = self.transform:Find("new").gameObject
    self.goNew:SetActive(false)

    self.btn = self.transform:GetComponent("JButton");
    self.btn:SetOnClickLuaCallback(function ()
        onclickItem(self)
    end);
    self.anim = self.transform:GetComponent("Animator");

    return self; 
end


function UImenuBtn:Init(t,index)

    self.title.text = t;
    self.title2.text = t;
    self.Index = index;

end

function UImenuBtn:SetItem(b)
    if b then
    
        self.anim:SetInteger("state", 1);
        self.notselected:SetActive(false);
        self.select:SetActive(true);
    
    else 
        self.notselected:SetActive(true);
        self.select:SetActive(false);
    end
end


return UImenuBtn