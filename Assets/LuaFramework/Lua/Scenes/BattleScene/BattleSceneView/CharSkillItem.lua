local CharSkillItem = {
}
CharSkillItem.__index = CharSkillItem;
local SkillConfig = import "....Config.SkillConfig";
function CharSkillItem:New(bs,_go)
	-- body
	local self = {}; 
    setmetatable(self, CharSkillItem); 


    self.gameObject=_go;
    local tr=_go.transform;
    self.transform=tr;

    self.isFinalSkill=false;
    self.IsInBattle = false;
    
    self.tex_skillName = self.transform:Find("down/name"):GetComponent("Text");
    self.img_head = self.transform:Find("down/head/img"):GetComponent("Image");
    self.tex_cost = self.transform:Find("down/cost/t"):GetComponent("Text");

    self.img_icon = self.transform:Find("down/icon"):GetComponent("Image");

    self.btnPress = self.transform:GetComponent("JButton");
    if self.transform:Find("down/bg")~=nil then
       self.skillBg = self.transform:Find("down/bg"):GetComponent("Image")
    end
    if self.transform:Find("down/mainbg")~=nil then
        self.skillMainBg = self.transform:Find("down/mainbg"):GetComponent("Image")
     end
  
    self.element = self.transform:Find("down/element"):GetComponent("Image");
    if self.btnPress~=nil then
        self.btnPress:SetOnLongPressDownLuaCallback(handler(self, self.onLongPressDown))
        self.btnPress:SetOnLongPressUpCallback(handler(self, self.onLongPressUp))
    end



    self.battleScene=bs;

    return self;
end

function CharSkillItem:RefeshSkill(isfinal,HeroId,Sid,SkinId,skillid)
    -- self.isFinal=isfinal;
    self.HeroId = HeroId
    self.SkinId = SkinId
    self.SkillId = skillid
    self.Sid = Sid
    local skill = SkillConfig.instance():getConfigWithId(skillid);
    if skill == nil then
        self.gameObject:SetActive(false)
        return
    end
    self.isFinal = SkillConfig.instance():isUTSkill(skillid)
    self.tex_skillName.text = skill.name;
    self.tex_cost.text = skill.cost;
    if self.skillBg~=nil then
        self.skillBg.sprite = DD.SkillAtlas["attrBg_"..skill.element]
    end
    if self.skillMainBg~=nil then
       self.skillMainBg.sprite = DD.SkillAtlas["charSkillBg_"..skill.element]
    end
    self.element.sprite = DD.SkillAtlas["attr_"..skill.element];

    local skin="";
    if SkinId>0 then
        skin = "_"..tostring(SkinId);
    end

    if self.isFinal then

        if Sid>0 then
            local headImg = "ss_"..tostring(Sid)..skin;
            if self.battleScene.HeroAtlas and self.battleScene.HeroAtlas:ContainsKey(headImg) then
                self.img_head.sprite=self.battleScene.HeroAtlas:get_Item(headImg); 
            end
            --职业图标
            --self.img_attr.sprite = DD.Atlas:get_Item("b" .. u.Job);
        end

    else

        if Sid>0 then
            local headImg = "ss_"..tostring(Sid)..skin;
            if self.battleScene.HeroAtlas and self.battleScene.HeroAtlas:ContainsKey(headImg) then
                self.img_head.sprite=self.battleScene.HeroAtlas:get_Item(headImg); 
            end
            --职业图标
            --self.img_attr.sprite = DD.Atlas:get_Item("b" .. u.Job);
        end
        if self.battleScene.SkillAtlas and self.battleScene.SkillAtlas:ContainsKey(skill.icon) then
            self.img_icon.sprite = self.battleScene.SkillAtlas:get_Item(skill.icon);
        end

    end
end

function CharSkillItem:onLongPressDown( )
    if self.longPressDownDelegate then
        self.longPressDownDelegate(self.HeroId,self.Sid,self.isFinal,false,self.SkillId, self.SkinId)
    end
end

function CharSkillItem:onLongPressUp( )
    if self.longPressUpDelegate then
        self.longPressUpDelegate()
    end
end




return CharSkillItem;