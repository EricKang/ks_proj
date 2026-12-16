local ParlorGiftInfoItem = {
}

ParlorGiftInfoItem.__index = ParlorGiftInfoItem;
local PortraitConfig = require "Config.PortraitConfig"
local UnitJoConfig = require "Config.UnitConfig"
function ParlorGiftInfoItem:New(Transform)
    local self = {}; 
    setmetatable(self, ParlorGiftInfoItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;

    self.info=self.transform:Find("info"):GetComponent("Text");
    self.HandblankIcon = self.transform:Find("Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")
    self.UnitJoDic = UnitJoConfig.instance()
    return self; 
end


function ParlorGiftInfoItem:SetItem(info)
   

    if (info~= nil) then

        local startTime=info.visit_time;
        local serverTime = GBIns:GetServerTime()
        local left =serverTime- startTime 
        local times = getTimeCommonStr3(left)
        
        local name ="<color=#00f>"..self.UnitJoDic:getCfgWithId(info.hid).name.."</color>"
        local nickname= "<color=#00f>"..info.nickname.."</color>"

        local text=string.format( GetUITransTex(10734),times,nickname,name );
        self.info.text=text

        --获取当前头像框
        self.HandBlankID = info.fhead
        local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
        self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
        self.HandblankIcon:SetNativeSize()
        --获取当前头像
        self.HandID = info.head
        local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
        self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]

    end


end


return ParlorGiftInfoItem