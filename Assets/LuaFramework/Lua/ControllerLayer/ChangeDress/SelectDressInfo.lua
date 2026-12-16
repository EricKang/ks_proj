local SelectDressInfo = {
}

SelectDressInfo.__index = SelectDressInfo;

local User = require "Entity.User"
local ItemDic = require "Config.ItemDic"
local AttrItem = import ("..Char.AttrItemSimple");

local DressJoConfig = require "Config.DressConfig"
local SkillJoConfig = require "Config.SkillConfig"

function SelectDressInfo:Init() 
    self.go_info = Util.FindChild(self.transform,"info").gameObject
    self.go_null = Util.FindChild(self.transform,"empty").gameObject

    self.go_selected = Util.FindChild(self.transform,"bg2").gameObject
    self.go_selected:SetActive(false);

    self.img_pic = self.transform:Find("info/dress/mask/img"):GetComponent("Image")
    self.tex_name = Util.FindChild(self.gameObject.transform,"name"):GetComponent("Text");
    self.tex_lv = Util.FindChild(self.gameObject.transform,"lv"):GetComponent("Text");

    self.attrs = {};
    for i=1,4 do
        local ai = AttrItem:New(Util.FindChild(self.transform,"attr"..i).gameObject)
        table.insert(self.attrs, ai);
    end

    self.DressJoDic = DressJoConfig.instance()
    self.SkillJoDic = SkillJoConfig.instance()

    self.tex_buffs = Util.FindChild(self.transform ,"buff"):GetComponent("Text");
end

function SelectDressInfo:SetItem(Transform)
    local self = {}; 
    setmetatable(self, SelectDressInfo); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;

    self:Init();
    return self; 
end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              

function SelectDressInfo:RefeshDress()
    self:SetDress(self.Dress)
end

function SelectDressInfo:SetDress(_Dress)
    self.Dress = _Dress;
    if self.Dress == nil then
        self.ID = 0
        self.DressID = 0
        self.go_selected:SetActive(false);

        self.go_info:SetActive(false);
        self.go_null:SetActive(true);
    else
        self.ID = self.Dress.id
        self.DressID = self.Dress.did
        self.go_info:SetActive(true);
        self.go_null:SetActive(false);

        self.DJO = self.DressJoDic:getDressById(self.Dress.did)

        self.tex_name.text = self.DJO.name;

        local skin = "";
        local spID = self.Dress.did .. "_min"
        self.img_pic.sprite= DD.HeroAtlas[spID];
        self.tex_lv.text ="LV-" .. self.Dress.lv;

        if self.DJO.p1 > 0 then
            local SJO = self.SkillJoDic:getConfigWithId(self.DJO.p1);
            self.tex_buffs.text = "<color=#ff0>" .. SJO.name .. "</color>:" .. SJO.desc;
        elseif self.DJO.p2 > 0 then
            local SJO = self.SkillJoDic:getConfigWithId(self.DJO.p2);
            self.tex_buffs.text = "\n<color=#ff0>" .. SJO.name .. "</color>:" .. SJO.desc;
        end

        --词缀
        if self.Dress.affix > 0 then
            local aff = self.DressJoDic:getAffixById(self.Dress.affix);
            if aff.skill > 0 then
                local skillJo = self.SkillJoDic:getConfigWithId(aff.skill);
                if skillJo then
                    if self.Dress.star >= DressCZUnlock then
                        self.tex_buffs.text = self.tex_buffs.text .. "\n<color=#ff0>" .. skillJo.name .. "</color>:" .. skillJo.desc;
                    else
                        self.tex_buffs.text = self.tex_buffs.text .. "\n<color=#AEAEAE>" .. skillJo.name .. ":" .. skillJo.desc .. "</color>";
                    end
                end
            end
        end

        self.attrs[1]:SetAttr("atk", self.Dress:GetProp("atk"));
        self.attrs[2]:SetAttr("def1", self.Dress:GetProp("def1"));
        self.attrs[3]:SetAttr("def2", self.Dress:GetProp("def2"));
        self.attrs[4]:SetAttr("hp", self.Dress:GetProp("hp"));
    end
end

function SelectDressInfo:CheckUp(_sli)
    if self.Dress == nil then
        for i,v in ipairs(self.attrs) do
            _sli.attrs[i]:SetUp(_sli.attrs[i].Num);
        end
        return;
    end
    
    for i,v in ipairs(self.attrs) do
        _sli.attrs[i]:SetUp(self.attrs[i].Num);
    end
end

function SelectDressInfo:MakeSelect(bool)
    self.go_selected:SetActive(bool);
end

return SelectDressInfo