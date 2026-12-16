local ChengzhangItem = {
}

ChengzhangItem.__index = ChengzhangItem;

local User = require "Entity.User"
local ItemDic = require "Config.ItemDic"
function ChengzhangItem:Init()
    if self.isInited then
        return
    end

    self.isInited = true
    self.Cost = Util.FindChild(self.transform ,"price"):GetComponent("Text")
    self.Name = Util.FindChild(self.transform ,"name"):GetComponent("Text")
    self.limit = Util.FindChild(self.transform ,"times"):GetComponent("Text")
    self.Icon = Util.FindChild(self.transform ,"img"):GetComponent("Image")

    self.select = Util.FindChild(self.transform ,"select").gameObject
    self.select:SetActive(false)

    self.BuyCover = Util.FindChild(self.transform ,"clear").gameObject
    self.BuyCover:SetActive(false)

    self.LockCover = Util.FindChild(self.transform ,"lock").gameObject
    self.LockCover:SetActive(false)

    self.lock_tex=self.LockCover.transform:Find("title"):GetComponent("Text")
    self.cover_tex=self.BuyCover.transform:Find("title"):GetComponent("Text")

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self.onClick(self)
    end);
end

function ChengzhangItem:SetItem(Transform, cfg, onClick)
    local self = {}; 
    setmetatable(self, ChengzhangItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.ItemId = cfg.id;
    self.Cfg = cfg;

    self:Init();

    if cfg.stock == 4 then
        self.limit.text =string.format( GetUITransTex(10148),tostring(cfg.times) );
    end
    if cfg.stock == 3 then
        self.limit.text =string.format( GetUITransTex(10147),tostring(cfg.times) );
    end
    if cfg.stock == 2 then
        self.limit.text =string.format( GetUITransTex(10146),tostring(cfg.times) );
    end
    if cfg.stock == 1 then
        self.limit.text =string.format( GetUITransTex(10145),tostring(cfg.times) );
    end

    --self.Cost.text = GetUITransTex(10136).. " " .. CASHTAG .. cfg.cost_pay;
    self.Cost.text ="" .. CASHTAG .. cfg.cost_pay;
    self.Name.text = cfg.name
    self.Icon.sprite = DD.SkillAtlas:get_Item(cfg.icon);
    self.Icon:SetNativeSize() 


    self.BuyLv=tonumber(cfg.par);


    self:CheckIsGet();
    return self; 
end



function ChengzhangItem:CheckState()

    if GBIns.lv >= self.BuyLv then
        if GBIns:GetPayCount(self.Cfg.stock,self.ItemId)<self.Cfg.times then
            --还没有买
            return 1;
        else
            --已售罄
            return 2;
        end
    else
        --等级未达到
        return 3;
    end
end


function ChengzhangItem:CheckIsGet()
    if GBIns.lv >= self.BuyLv then
        if GBIns:GetPayCount(self.Cfg.stock,self.ItemId)<self.Cfg.times then
            --还没有买
            self.BuyCover:SetActive(false)
            self.LockCover:SetActive(false)
        else
            --已售罄
            self.LockCover:SetActive(false)
            self.BuyCover:SetActive(true)
            self.cover_tex.text=GetUITransTex(10192);
        end
    else
        --等级未达到
        self.BuyCover:SetActive(false)
        self.LockCover:SetActive(true);
        self.lock_tex.text=string.format(GetUITransTex(10551), tostring(self.BuyLv));
    end
end


function ChengzhangItem:MakeSelect(_bool)
    self.select.gameObject:SetActive(_bool)
end

return ChengzhangItem