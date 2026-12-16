local PveResultTeamHeroItem = {
}
PveResultTeamHeroItem.__index = PveResultTeamHeroItem;

local GBLua = import("Entity.GBLua");
local UnitConfig = import("Config.UnitConfig");
-- local RoleExpConfig = import("Config.RoleExpConfig")
local RoleExpDic = import("Config.data.RoleExp");
local StarUpConfig = import("Config.StarUpConfig")

function PveResultTeamHeroItem:New(go)
	-- body
	local self = {}; 
    setmetatable(self, PveResultTeamHeroItem); 

    self.gameObject=go;
    self.transform=go.transform;

    local tr_content=self.transform:Find("content");

    self.img_hero = tr_content:Find("hero"):GetComponent("Image");
    self.hraritybg=self.transform:Find("content/raritybg"):GetComponent("Image") ;

    self.img_rarity = self.transform:Find("content/rarity"):GetComponent("Image");


    self.go_lvUp = self.transform:Find("lvUpBg").gameObject;
    self.go_lvUp:SetActive(false);
    

    self.img_stars = {};
    self.oldStar = tr_content:Find("rate").gameObject
    for i = 1, 6 do
        local star = tr_content:Find("rate/star_" ..i):GetComponent("Image");
        table.insert(  self.img_stars,star)
    end

    self.newStar = tr_content:Find("newStar").gameObject
    self.starItems = {}
    for i = 1, 4 do
        table.insert(self.starItems, self.newStar.transform:Find("starItem" .. i).gameObject)
    end

    self.name = tr_content:Find("name"):GetComponent("Text");
    self.lv = tr_content:Find("nameBg/lv"):GetComponent("Text");

    self.rect_exp = tr_content:Find("expBg/cover"):GetComponent("RectTransform");
    self.exp_maxW = self.rect_exp.sizeDelta.x;

    self.img_job = tr_content:Find("job"):GetComponent("Image");
    self.img_element = tr_content:Find("element"):GetComponent("Image");
    return self;
end

function PveResultTeamHeroItem:ShowCardSuccess(hdiff,delay)
    -- print(hdiff.ID)
    local HInfo = nil
    if hdiff.isFakeData then
        HInfo = hdiff
    else
        HInfo= GBLua.Instance():getHeroWithId(hdiff.id);
    end
    
    local heroJo = UnitConfig.instance():getCfgWithId(HInfo.hid);
    self.name.text = heroJo.name;

    local skin = "";
    if HInfo.skin > 0 then
        skin = "_" .. HInfo.skin;
    end
    local spID = "s_"..heroJo.sid..skin;
    if DD.HeroAtlas:ContainsKey(spID) then 
        self.img_hero.sprite = DD.HeroAtlas:get_Item(spID);
    else
        self.img_hero.sprite = nil;
    end


    
    self.hraritybg.sprite=DD.SkillAtlas["crare"..heroJo.rarity]



    self.newStar:SetActive(false)
    self.oldStar:SetActive(true)

    for i = 1, HInfo.star2 do
        self.img_stars[i].sprite = DD.Atlas["star2"]
    end
    for i = HInfo.star2+ 1, 6 do
        self.img_stars[i].sprite = DD.Atlas["star1"]
    end



    self.img_job.sprite = DD.Atlas:get_Item("b" ..heroJo.job);

    self.img_element.sprite = DD.SkillAtlas["attr_" .. heroJo.element]

    if heroJo.rarity == 3 then
        self.img_rarity.sprite = DD.Atlas:get_Item("rrare1");
    elseif heroJo.rarity == 4 then
        self.img_rarity.sprite = DD.Atlas:get_Item("rrare2");
    elseif heroJo.rarity == 5 then
        self.img_rarity.sprite = DD.Atlas:get_Item("rrare3");
    elseif heroJo.rarity == 6 then
        self.img_rarity.sprite = DD.Atlas:get_Item("rrare4");
    end



    --战队等级

    local LvNow = hdiff.oldLv;
    self.lv.text = "LV-" .. LvNow;

    --老的经验
    local e_now = hdiff.oldExp;
    local e_max = RoleExpDic[hdiff.oldLv].exp;
    if e_now > e_max then
        e_now = e_max
    end
    local ww = self.exp_maxW * (e_now / e_max);

    local e_now2 = hdiff.newExp;
    local e_max2 = RoleExpDic[hdiff.newLv].exp;
    if e_now2 > e_max2 then
        e_now2 = e_max2
    end
    local ww2 = self.exp_maxW * (e_now2 / e_max2);


    local hh = self.rect_exp.sizeDelta.y;
    self.rect_exp.sizeDelta =Vector2(ww, hh);
    --新的经验
    self.go_lvUp:SetActive(false);
    local perTime = 0.7;

    local AddLv = hdiff.newLv - hdiff.oldLv;

    if  AddLv <= 0 then
    
        self.rect_exp:DOSizeDelta(Vector2(ww2, hh), perTime):SetDelay(delay);
    
    else

        for ii = 1,AddLv do
        
            self.rect_exp:DOSizeDelta(Vector2(self.exp_maxW, hh), perTime):SetDelay(delay):OnComplete(
                funcToTweenAction(
                    function (  )
                        self.rect_exp.sizeDelta =Vector2(0, hh);
                        LvNow=LvNow+1;
                        self.lv.text = "LV-" .. LvNow;
                    end
                )    
            );
            delay = delay+perTime;
        end

        self.rect_exp:DOSizeDelta(Vector2(ww2, hh), perTime):SetDelay(delay);
    end

end

return PveResultTeamHeroItem;

