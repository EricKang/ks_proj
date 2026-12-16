local DressInfoBox = {
}

DressInfoBox.__index = DressInfoBox;
local GBLua = require("Entity.GBLua")
local DressItem = import("ControllerLayer.Upgrade.UpDressItem")
local DressJoConfig = require "Config.DressConfig"
local SkillJoConfig = require "Config.SkillConfig"
local NewBaseBuildConfig = import("Config.NewBaseBuildConfig")
function DressInfoBox:New(Transform,onClose,onConfirm,onUpgrade) 

    local self = {}; 
    setmetatable(self, DressInfoBox); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;

    self.tex_buffs = self.transform:Find("big/info"):GetComponent("Text")
    self.unlockTex = self.transform:Find("big/unlockTex"):GetComponent("Text")

    self.goTex = self.transform:Find("big/confirmBtn/title"):GetComponent("Text")

    self.go_lock = self.transform:Find("big/lock").gameObject;

    self.DressJoDic = DressJoConfig.instance()
    self.SkillJoDic = SkillJoConfig.instance()

    self.dress_tr=self.transform:Find("big/UpgradeDressItem");

    self.transform:Find("big/white"):GetComponent("JButton"):SetOnClickLuaCallback(function (_jb)
        --关闭
        self.gameObject:SetActive(false);
        onClose();
    end);
    self.confirmBtn=self.transform:Find("big/confirmBtn"):GetComponent("JButton")
    self.transform:Find("big/confirmBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function (_jb)
        --跳转到解锁
        if GBIns:getBuildingByBid(103)~=nil then
            onConfirm(self.hid)
        else
           local buildgo=NewBaseBuildConfig.instance():getCfgWithId(103);
           local tips = buildgo.name .." ".. GetUITransTex(10028)
           PopBox:ShowPopTex(tips)
        end
    end);
   
    self.transform:Find("big/starupBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function (_jb)
        --跳转到解锁
        onConfirm(self.hid)
    end);
    self.transform:Find("big/upgradeBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function (_jb)
        --跳转到解锁
        onUpgrade(self.dress)
    end);

    self.go_confirm=self.transform:Find("big/confirmBtn").gameObject;
    self.go_starUp=self.transform:Find("big/starupBtn").gameObject;
    self.go_upgrade=self.transform:Find("big/upgradeBtn").gameObject;
    

    self.gameObject:SetActive(false);

    return self; 
end


function DressInfoBox:RefeshDress()
    self:SetDress(self.did,self.name,self.hid)
end

function DressInfoBox:SetDress(did,name,hid)

    self.did=did;
    self.name=name;
    self.hid=hid;


    self.gameObject:SetActive(true);

    local my_dress=GBIns:getDressByDId(did);

    self.dress=my_dress;

    self.go_confirm:SetActive(false);
    self.go_starUp:SetActive(false);
    self.go_upgrade:SetActive(false);

    self.go_lock:SetActive(my_dress==nil);
    if my_dress==nil then
        my_dress={};
        my_dress.did=did;
        my_dress.isLock=1;
        my_dress.lv=1;
        my_dress.star=1;

        self.go_confirm:SetActive(true);

        self.unlockTex.text= string.format(GetUITransTex(11069),name,6);
    else
        self.go_starUp:SetActive(true);
        self.go_upgrade:SetActive(true);

        self.unlockTex.text="";
    end

    local hi = DressItem:SetItem(self.dress_tr, my_dress ,function (_hi)
        
    end);


    local DJO = self.DressJoDic:getDressById(did);

    self.tex_buffs.text="";

    if DJO.p1 > 0 then
        local SJO = self.SkillJoDic:getConfigWithId(DJO.p1);
        self.tex_buffs.text =self.tex_buffs.text ..  "<color=#ff0>" .. SJO.name .. "</color>:" .. SJO.desc;
    elseif self.DJO.p2 > 0 then
        local SJO = self.SkillJoDic:getConfigWithId(DJO.p2);
        self.tex_buffs.text =self.tex_buffs.text ..  "\n<color=#ff0>" .. SJO.name .. "</color>:" .. SJO.desc;
    end

    --词缀
    if my_dress.affix~=nil and my_dress.affix > 0 then
        local aff = self.DressJoDic:getAffixById(my_dress.affix);
        if aff.skill > 0 then
            local skillJo = self.SkillJoDic:getConfigWithId(aff.skill);
            self.tex_buffs.text = self.tex_buffs.text .. "\n<color=#ff0>" .. skillJo.name .. "</color>:" .. skillJo.desc;
        end
    end
 
end




return DressInfoBox