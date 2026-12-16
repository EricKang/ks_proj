local SubStageItem = {
}

SubStageItem.__index = SubStageItem;

local SubStageConfig = require "Config.SubStageConfig"

function SubStageItem:New(Transform,onClick)

    local self = {}; 
    setmetatable(self, SubStageItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;

    self.tex_title = self.transform:Find("title"):GetComponent("Text");
    
    self.icon1 = self.transform:Find("icon1").gameObject;
    self.icon2 = self.transform:Find("icon2").gameObject;

    self.btnClick = self.transform:GetComponent("JButton")
    self.btnClick:SetOnClickLuaCallback(function ()
        self:OnStageClick()
    end);
    self.onClick=onClick
    
    return self; 
end

function SubStageItem:SetItem(cfg,type)
    

    self.Cfg=cfg;
   
    self:SetType(type)

    self.tex_title.text=cfg.name;

end

function SubStageItem:SetType(type)

    self.isOpen=false;
    if type==0 then
        self.icon1:SetActive(true)
        self.icon2:SetActive(false)
    else
        self.isOpen=true;
        self.icon2:SetActive(true)
        self.icon1:SetActive(false)
    end

end

function SubStageItem:OnStageClick()

    self.onClick(self)

end


return SubStageItem