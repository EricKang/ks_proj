local TeamDressItem = {
}

TeamDressItem.__index = TeamDressItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local DressJoConfig = require "Config.DressConfig"
local ActiveConfig = import("Config.ActiveConfig")
function TeamDressItem:Init() 
    self.tr_content = Util.FindChild(self.transform,"content")

    if Util.FindChild(self.tr_content,"Get") ~= nil then
        self.go_get = Util.FindChild(self.tr_content,"Get").gameObject
        self.go_get_ps = Util.FindChild(self.tr_content,"qiandao_eff").gameObject
        self.go_get_ps:SetActive(false);
    end
    if Util.FindChild(self.tr_content,"event") ~= nil then
        self.go_event = Util.FindChild(self.tr_content,"event").gameObject
        self.go_event:SetActive(false);
    end
    if Util.FindChild(self.tr_content,"makeSelset") ~= nil then
        self.go_select = Util.FindChild(self.tr_content,"makeSelset").gameObject
    end

    if Util.FindChild(self.tr_content,"self") ~= nil then
        self.go_self = Util.FindChild(self.tr_content,"self"):GetComponent("Text")
    end

    self.go_isSureTo = Util.FindChild(self.transform,"sure").gameObject
    self.go_isDress = Util.FindChild(self.transform,"team").gameObject
    self.tex_sureTo = Util.FindChild(self.go_isSureTo.transform,"t"):GetComponent("Text")
    self.go_isSureTo:SetActive(false);
    self.go_isDress:SetActive(false);

    self.img_icon = Util.FindChild(self.transform ,"hero"):GetComponent("Image")

    self.tex_name = Util.FindChild(self.transform ,"name"):GetComponent("Text")

    self.tex_lv = Util.FindChild(self.transform ,"lv"):GetComponent("Text")


    self.img_rarity = Util.FindChild(self.tr_content ,"rarity"):GetComponent("Image")

    self.rect_exp =  Util.FindChild(self.tr_content ,"cover"):GetComponent("RectTransform")
    self.exp_maxW = self.rect_exp.sizeDelta.x;


    self.img_stars = {};
    for i=1,6 do
        local star = Util.FindChild(self.tr_content ,"star_".. i):GetComponent("Image")    
        table.insert(self.img_stars, star);
    end

    --锁定栏
    
    if Util.FindChild(self.tr_content ,"lock") ~= nil then
        self.lockimg = Util.FindChild(self.tr_content ,"lock").gameObject
        self.lockimg:SetActive(false);
        self.unlockimg = Util.FindChild(self.tr_content ,"unlock").gameObject
        self.unlockimg:SetActive(false);
    end
            
    if self.gameObject:GetComponent("JButton") ~= nil then
        self.ShowBtn = self.gameObject:GetComponent("JButton");
        self.ShowBtn:SetOnClickLuaCallback(function (_jb)
            self:OnTeamDressItemClick()
        end);
        self.ShowBtn:SetOnLongPressDownLuaCallback(function (_jb)
            self:OnTeamDressItemLongPress()
        end);
    end

    self.DressJoDic = DressJoConfig.instance()

end

function TeamDressItem:SetItem(Transform, _Dress, _type,onClick, OnLongPress)
    local self = {}; 
    setmetatable(self, TeamDressItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.OnLongPress = onClick;
    self.DressID = _Dress.did;
    self.EqType = _type
    self.ID = _Dress.id;

    self:Init();

    self.isUsed = true;
    self.Dress = _Dress;
    
    self.DJO = self.DressJoDic:getDressById(self.DressID)
    self.CName = self.DJO.name;
    self.Rarity = self.DJO.rarity;
    self.tex_name.text = self.DJO.name;
    
    if self.Dress.isLock == 0 then
        self.lockimg:SetActive(false);
        self.unlockimg:SetActive(true);
    else
        self.lockimg:SetActive(true);
        self.unlockimg:SetActive(false);
    end
    local spID = self.DressID .. "_min"
    self.img_icon.sprite = DD.HeroAtlas[spID];


    self.tex_lv.text= "LV-" .. self.Dress.lv;
    
    for i=1,6 do
        self.img_stars[i].sprite = DD.Atlas["star1"];
    end

    for i=1,self.Dress.star do
        self.img_stars[i].sprite = DD.Atlas["star2"];   
    end

    if self.DJO.rarity == 3 then
        self.img_rarity.sprite = DD.Atlas["rrare1"];
    elseif self.DJO.rarity == 4 then
        self.img_rarity.sprite = DD.Atlas["rrare2"];
    elseif self.DJO.rarity == 5 then
        self.img_rarity.sprite = DD.Atlas["rrare3"];
    elseif self.DJO.rarity == 6 then
        self.img_rarity.sprite = DD.Atlas["rrare4"];
    end

    --角色专属
    local SureUnitId = 0;
    if self.DJO.p1_type == 2 then
        SureUnitId = self.DJO.p1_cons;
        if self.lockimg ~= nil then
            self.lockimg:SetActive(true);
            self.unlockimg:SetActive(false);
        end
    elseif self.DJO.p2_type == 2 then
        SureUnitId = self.DJO.p2_cons;
        if self.lockimg ~= nil then
            self.lockimg:SetActive(true);
            self.unlockimg:SetActive(false);
        end
    end

    self:SetInTeam()
    self:MakeLineSelect(false)
    self:SetSure(false)
    if self.go_event~= nil then
        self.go_event:SetActive(ActiveConfig:isEventDress(self.DressID)~=nil);
    end
    return self; 
end

function TeamDressItem:SetInTeam()
    if self.EqType == 10 then
        self.go_isDress:SetActive(self.Dress.towerHeroId ~= nil)
    elseif self.EqType == nil then
        local isEquiped = false
        if self.Dress.towerHeroId ~= nil then
            isEquiped = true
        else
            for i = 1, 5 do
                if self.Dress["heroid" .. i] ~= nil then
                    isEquiped = true
                    break
                end
            end
        end
        self.go_isDress:SetActive(isEquiped)
    else
        self.go_isDress:SetActive(self.Dress["heroid" .. self.EqType] ~= nil)
    end
end

function TeamDressItem:SetSure(_bool)
    self.go_isSureTo:SetActive(_bool);
end

function TeamDressItem:MakeLineSelect(_bool)
    if self.go_select ~= nil then
        self.go_select:SetActive(_bool);
    end
end


function TeamDressItem:OnTeamDressItemClick()
    self.onClick(self);
    -- logError("OnClick   " .. self.DressID);
end

function TeamDressItem:OnTeamDressItemLongPress()
    self.OnLongPress(self);
    -- logError("OnLongPress   " .. self.DressID);
end

return TeamDressItem