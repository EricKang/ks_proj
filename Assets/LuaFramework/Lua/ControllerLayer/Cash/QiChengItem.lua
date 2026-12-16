local QiChengItem = {
}

QiChengItem.__index = QiChengItem;

local User = require "Entity.User"
local ItemDic = require "Config.ItemDic"
local SimpleItem = import ("..Bag.SimpleItem");

function QiChengItem:Init()
    if self.inited == true then
        return
    end

    self.LockText = Util.FindChild(self.transform ,"lockText"):GetComponent("Text")
    self.LockGo = Util.FindChild(self.transform ,"lockbg").gameObject
    self.OutTime = Util.FindChild(self.transform ,"OutTime").gameObject

    self.Title = Util.FindChild(self.transform ,"title"):GetComponent("Text")
    self.Icon = Util.FindChild(self.transform ,"icon"):GetComponent("Image")

    self.IsOpen=true;
    
    self.select = Util.FindChild(self.transform ,"selected").gameObject
    self.select:SetActive(false)

    self.BuyCover = Util.FindChild(self.transform ,"BuyCover").gameObject
    self.BuyCover:SetActive(false)

	self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self.onClick(self)
    end);

    self.inited = true
end

function QiChengItem:SetItem(Transform, _QiCheng, onClick)
    local self = {}; 
    setmetatable(self, QiChengItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.ItemId = _QiCheng.id;
    self.QiCheng = _QiCheng;

    self:Init();

    self.IsOpen=0;
    --开服
    if _QiCheng.par == "server" then
        --self.LockText.text=string.format( GetUITransTex(10657),tostring(_QiCheng.day) );
        self.LockText.text=_QiCheng.desc
        self.IsOpen = GBIns.server_days - _QiCheng.day
    end
    --注册
    if _QiCheng.par == "reg" then
        --self.LockText.text=string.format( GetUITransTex(10658),tostring(_QiCheng.day) );
        self.LockText.text=_QiCheng.desc
        self.IsOpen = GBIns.reg_days - _QiCheng.day
    end

    self.BuyCover:SetActive(false);
    self.LockGo:SetActive(false);
    self.OutTime:SetActive(false);
    if self.IsOpen > 0 then
        self.OutTime:SetActive(true);
    elseif self.IsOpen < 0 then
        self.LockGo:SetActive(true);
    elseif self.IsOpen == 0 then
        if GBIns:hadBought(self.ItemId) then
            self.BuyCover:SetActive(true);
        end  
    end

    self.Title.text = _QiCheng.title
    self.Icon.sprite = DD.SkillAtlas:get_Item(_QiCheng.icon);
    self.Icon:SetNativeSize() 

    return self; 
end

function QiChengItem:MakeSelect(_bool)
    self.select.gameObject:SetActive(_bool)
end

return QiChengItem