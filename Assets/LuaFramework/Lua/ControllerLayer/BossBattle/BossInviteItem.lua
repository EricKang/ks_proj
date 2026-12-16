local BossInviteItem = {
}

BossInviteItem.__index = BossInviteItem;
local PortraitConfig = require "Config.PortraitConfig"

function BossInviteItem:New(go,onInvite)
    local self = {}; 
    setmetatable(self, BossInviteItem); 


    self.gameObject = go;
    self.transform = self.gameObject.transform;


    self.onInvite=onInvite;

    local tr=self.transform;


    self.Name= self.transform:Find("Name"):GetComponent("Text")

    self.Lv= self.transform:Find("Lv"):GetComponent("Text")

    self.HandblankIcon = self.transform:Find("Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")


    self.isSelect=false;--是否是可选列表

    self.go_select=self.transform:Find("bg2").gameObject;
    self.go_select:SetActive(false);

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:OnSelectClick();
    end);




    return self;
end

function BossInviteItem:OnSelectClick()
    self.isSelect=not self.isSelect;

    self:SetSelect(self.isSelect);

end


function BossInviteItem:SetSelect(b)
    self.isSelect=b;
    self.go_select:SetActive(b);
    self.onInvite(self.info.uid,b);
end



function BossInviteItem:SetItem(info)
    self.info=info;

    self.Name.text=info.nickname;
    self.Lv.text=info.lv;

    --获取当前头像框
    self.HandBlankID = info.fhead
    if self.HandBlankID == nil then
        self.HandBlankID = 22001
    end
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
    self.HandblankIcon:SetNativeSize()
    --获取当前头像
    self.HandID = info.head
    if self.HandID == nil then
        self.HandID = 10001
    end
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
    self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]

    self:SetSelect(false);
end

return BossInviteItem