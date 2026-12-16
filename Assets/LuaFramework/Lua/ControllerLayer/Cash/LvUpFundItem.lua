local LvUpFundItem = {
}

LvUpFundItem.__index = LvUpFundItem;

local User = require "Entity.User"
local ItemDic = require "Config.ItemDic"
local SimpleItem = import ("..Bag.SimpleItem");

function LvUpFundItem:Init()
    self.Title = Util.FindChild(self.transform ,"title"):GetComponent("Text")

    self.Item = Util.FindChild(self.transform ,"SmallItem")
    
    self.select = Util.FindChild(self.transform ,"selected").gameObject
    self.select:SetActive(false)

    self.BuyCover = Util.FindChild(self.transform ,"BuyCover").gameObject
    self.BuyCover:SetActive(false)

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self.onClick(self)
    end);
end

function LvUpFundItem:SetItem(Transform, _JiJin, onClick)
    local self = {}; 
    setmetatable(self, LvUpFundItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.JiJin = _JiJin;
    self.ItemId = _JiJin.id;

    self:Init();

    self.Title.text = self.JiJin.name;

    local Items = self.JiJin.rewards;
    for k,v in pairs(Items) do
        local bi = SimpleItem:SetItem(self.Item, v, tonumber(k),function (_bi)
            self.onClick(self)
        end,function (_bi)
            local itemJo = ItemDic.instance():getItemCfgWithId(tonumber(k));
            local txt = "<color=#ff0>" .. itemJo.name .. ":</color>" .. itemJo.desc;
            InfoBox:ShowContent(txt, _bi.transform.position)
        end);  
    end

    self:CheckIsGet();

    return self; 
end

function LvUpFundItem:MakeSelect(_bool)
    self.select.gameObject:SetActive(_bool)
end

function LvUpFundItem:CheckIsGet()
    self.CanGet = false;
    
    if GBIns.lv >= self.JiJin.lv then
        if GBIns:IsGetFundLv(self.JiJin.id) then
            self.BuyCover:SetActive(true)
        else
            self.BuyCover:SetActive(false)
            self.CanGet = true;
        end
    else
        self.BuyCover:SetActive(false)
    end
end

return LvUpFundItem