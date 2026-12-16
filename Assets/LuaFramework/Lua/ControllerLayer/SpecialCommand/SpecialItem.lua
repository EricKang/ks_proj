local SpecialItem = {
}

SpecialItem.__index = SpecialItem;

local ItemDic = require "Config.ItemDic"
local EventDispatcher = require("Common.EventDispatcher")
local ActiveConfig = import("Config.ActiveConfig")
function SpecialItem:New(transform,isUp,onClick)
    local self = {}; 
    setmetatable(self, SpecialItem);

    self.isUp=isUp;
    self.transform = transform
    self.gameObject = transform.gameObject
    self.onClick = onClick;

    self.num=self.transform:Find("num"):GetComponent("Text");
    self.img=self.transform:Find("img"):GetComponent("Image");
    self.go_get=self.transform:Find("get").gameObject
    self.go_notget=self.transform:Find("notget").gameObject
    self.go_canget=self.transform:Find("canget").gameObject

    self.go_get:SetActive(false);
    self.go_notget:SetActive(false);
    self.go_canget:SetActive(false);

    self.state=0;--当前状态

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:OnItemClick()
        end
    )

    return self
end


function SpecialItem:OnItemClick()
    --可领取
    if self.state==1 then
        local pay_itemid=ActiveConfig.specialCommander.pay_itemid;
        local num=GBIns:getItemCountById(pay_itemid);

        if self.isUp then
            self.onClick();
        else
            if num>0 then
                self.onClick();
            else
                --显示道具详情
                InfoBox:ShowContentBig(self.ItemId);
            end
        end

        
    end
    --不可领取
    if self.state==0 then
        local pay_itemid=ActiveConfig.specialCommander.pay_itemid;
        local num=GBIns:getItemCountById(pay_itemid);

        --显示道具详情
        InfoBox:ShowContentBig(self.ItemId);
    end
    --已领取
    if self.state==2 then
        --显示道具详情
        InfoBox:ShowContentBig(self.ItemId);
    end
end

function SpecialItem:RefeshItem(id,num)
    self.num.text="x"..num;
    self.ItemId=id
    local itJo=ItemDic.instance():getItemCfgWithId(id);
    self.img.sprite=DD.SkillAtlas[itJo.icon];
end

function SpecialItem:RefeshState(state)
    self.go_get:SetActive(false);
    self.go_notget:SetActive(false);
    self.go_canget:SetActive(false);
    self.state=state
    --可领取
    if self.state==1 then
        self.go_canget:SetActive(true);
    end
    --不可领取
    if self.state==0 then
        --显示道具详情
        self.go_notget:SetActive(true);
    end
    --已领取
    if self.state==2 then
        self.go_get:SetActive(true);
    end
end

return SpecialItem