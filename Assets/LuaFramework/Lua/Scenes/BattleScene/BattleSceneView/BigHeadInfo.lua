local BigHeadInfo = {
}
BigHeadInfo.__index = BigHeadInfo;


local BuffIcon = import ".BuffIcon";
local UnitConfig = import "....Config.UnitConfig"
local EventDispatcher = import("Common.EventDispatcher")

function BigHeadInfo:New(bs,_go,isLeft)
	-- body
	local self = {}; 
    setmetatable(self, BigHeadInfo); 


    self.gameObject=_go;
    self.transform=_go.transform;
    local tr=_go.transform;
    self.an_front=tr:Find("front"):GetComponent("Animation");
    self.an_front.clip.legacy = true;

    self.btn_clickHead = tr:GetComponent("JButton");
    self.btn_clickHead:SetOnClickLuaCallback(handler(self, self.OnBtnClick));

    self.IsLeft = isLeft;

    self.battleScene=bs;

    self.buffIcons={};
    for i = 1,7 do
        local g=tr:Find("front/buffs/BuffIcon"..i).gameObject;
        local bi=BuffIcon:New(bs,g);
        g:SetActive(false);
        table.insert(self.buffIcons,bi)
    end

    self.tex_name = tr:Find("front/Name"):GetComponent("Text");

    self.img_attr = tr:Find("front/Attr"):GetComponent("Image");
    self.img_element = tr:Find("front/element"):GetComponent("Image");

    self.img_head = tr:Find("front/Head/img"):GetComponent("Image");
    self.tex_hp_1 = tr:Find("front/Hpt1"):GetComponent("Text");
    self.tex_hp_2 = tr:Find("front/Hpt2"):GetComponent("Text");
    self.tex_en_1 = tr:Find("front/Spt1"):GetComponent("Text");
    self.tex_en_2 = tr:Find("front/Spt2"):GetComponent("Text");

    self.img_slider = tr:Find("front/HpSlider/cover"):GetComponent("Image");
    self.img_slider2 = tr:Find("front/EnSlider/cover"):GetComponent("Image");

    self.tex_lv = tr:Find("front/lv"):GetComponent("Text");

    
    self.BigHeadInfoX = self.transform.localPosition.x;

    self.U=nil;
    self.SpineID=0;
    self.SkinId=0;

    self.hp=0;
    self.hpmax=0;

    self.en = 0;
    self.enmax = 0;

    self.listener = {}
    table.insert(self.listener, EventDispatcher.instance():addEvent("onHeroHpReduce", handler(self, self.refresh)))
    table.insert(self.listener, EventDispatcher.instance():addEvent("onHeroHpAdd", handler(self, self.refresh)))
    table.insert(self.listener, EventDispatcher.instance():addEvent("onManaChange", handler(self, self.refresh)))

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

    self:InScreen(false);

    return self;
end

function BigHeadInfo:InScreen(b)

    --[[
        if TutoMgr.CurrentStep ~= nil then
            if self.IsLeft then 
                self.transform.localPosition =Vector3(self.BigHeadInfoX, 40, 0);
            end
        end
    ]]

    if b then
        if self.IsLeft then
            self.transform:DOLocalMoveX(self.BigHeadInfoX, 0.4);
        else
            self.transform:DOLocalMoveX(self.BigHeadInfoX, 0.4);
        end
    else
        if self.IsLeft then
            self.transform:DOLocalMoveX(self.BigHeadInfoX- 1000, 0.4);
        else
            self.transform:DOLocalMoveX(self.BigHeadInfoX+ 1000, 0.4);
        end
    end

end


function BigHeadInfo:Hide()
    self:InScreen(false);
    self.an_front.gameObject:SetActive(false);
end

function BigHeadInfo:Show()
    self.an_front.gameObject:SetActive(true);
end

function BigHeadInfo:RefeshBuffInfo(u)
    
    for i=1,#self.buffIcons do
        self.buffIcons[i].gameObject:SetActive(false);
    end

    local buffi=1;

    local buffs=u.buffs;
    for k, buff in pairs(buffs) do
        local isshow = buff.cfg.is_show;
        if isshow == 1 and buff.cfg.buff_show_type ~= "immediately" then 
            if buffi<=#self.buffIcons then
                self.buffIcons[buffi].gameObject:SetActive(true);
                local count = buff.count;
                self.buffIcons[buffi]:SetBuff(buff.cfg,count,buff.overlay);
                buffi=buffi+1;
            end
        end
    end

end


function BigHeadInfo:MakeEnter(delay)
    self:InScreen(false);
    --self:InScreen(TutoMgr.CurrentStep != null);

    local isBackShow = self.an_front.gameObject.activeSelf;
    self.an_front.gameObject:SetActive(false);

    self.transform:DOScaleZ(1, 0):SetDelay(delay):OnComplete(
        funcToTweenAction(
            function()
                if  isBackShow then               
                    self.an_front.gameObject:SetActive(true);
                    self.an_front:Play();
                end        
            end
        )
    )

end


function BigHeadInfo:refresh()
    if self.U~=nil then 
        self:ResetHead(self.U);
    end
end

function BigHeadInfo:ResetHead(u)
    self:Show();

    self.U=u;
    self:RefeshBuffInfo(u);
    --self:GetBuffList(u)
    self.SpineID=0;
    self.SkinId=0;
    if u.avatarid~=nil then
        self.SpineID=u.avatarid;
    end
    if  u.skinid~=nil then
        self.SkinId=u.skinid;
    end
    
    if self.SpineID>0 then
        local skin="";
        if self.SkinId>0 then
            skin = "_"..tostring(self.SkinId);
        end
        local headImg = "min_"..tostring(self.SpineID)..skin;
        if self.battleScene.HeroAtlas and self.battleScene.HeroAtlas:ContainsKey(headImg) then
            self.img_head.sprite=self.battleScene.HeroAtlas:get_Item(headImg); 
        end

        local heroJo = UnitConfig.instance():getCfgWithId(u.id)
        --[[if heroJo == nil then
            local NpcConfig = import "....Config.NpcConfig"
            heroJo = NpcConfig.instance():getNpcBaseDataWithId( u.id)
        end]]
        --职业图标

        if DD.Atlas and DD.Atlas:ContainsKey("b"..heroJo.job) then
            self.img_attr.gameObject:SetActive(true)
            self.img_attr.sprite = DD.Atlas:get_Item("b" .. heroJo.job);
        else
            self.img_attr.gameObject:SetActive(false)
        end
        self.img_element.sprite = DD.SkillAtlas:get_Item("attr_" .. u.ele);
    end


    local hp1 = u.hp;
    local hp2 = u.max_hp

    local en1 = u.mana;
    local en2 = u:getMaxUp();


    local lv =50;
    self.tex_lv.text = "LV-" .. tostring(lv);

    local heroJo2= UnitConfig.instance():getCfgWithId(u.id)
    local nameStr = heroJo2.name
    self.tex_name.text = nameStr;
    local strLength = getNewUTFLen(nameStr)
    if strLength > 5 then
        self.tex_name.fontSize = 17
    else
        self.tex_name.fontSize = 25
    end

    if hp1<0 then 
        hp1=0;
    end
    if en1<0 then 
        en1=0;
    end

    self.tex_hp_1.text = hp1;
    self.tex_hp_2.text = hp2;

    self.tex_en_1.text = en1;
    self.tex_en_2.text = en2;

    self.img_slider.fillAmount = hp1 / hp2;
    self.img_slider2.fillAmount = en1 /en2;

    self.hp = hp1;
    self.hpmax = hp2;

    self.en = en1;
    self.enmax = en2;

    if self.hp>0 then 
        self.img_head.color = Color(1, 1, 1);
    else
        self.img_head.color = Color(0.3, 0.3, 0.3);
    end
end


function BigHeadInfo:UpdateHp(hp1,hp2)
    if hp1<0 then 
        hp1=0;
    end

    
    self.hp = hp1;
    self.hpmax = hp2;

    if  self.hp > 0 then  
        self.img_head.color =Color(1, 1, 1);  
    else   
        self.img_head.color =Color(0.3, 0.3, 0.3);
    end

    self.tex_hp_1.text = hp1;
    self.tex_hp_2.text = hp2;

    self.img_slider.fillAmount = hp1 / hp2;
end

function BigHeadInfo:UpdateSp(en1,en2)


    self.en = en1;
    self.enmax = en2;

    self.tex_en_1.text = en1;
    self.tex_en_2.text = en2;

    self.img_slider2.fillAmount = en1 /en2;
end

function BigHeadInfo:OnBtnClick()
    self.battleScene.HInfo:ShowInfo(self.U);
end

function BigHeadInfo:onDestroy()
    for k, v in pairs(self.listener) do
        EventDispatcher.instance():removeEvent(v.ename, v.el)
    end
end

return BigHeadInfo;