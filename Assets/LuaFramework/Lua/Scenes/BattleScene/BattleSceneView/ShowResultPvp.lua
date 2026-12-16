local ShowResultPvp = {
}
ShowResultPvp.__index = ShowResultPvp;
local StageConfig = require "Config.StageConfig"
local PVPRankConfig= import("Config.data.PVPRank")
local LuaResManager = require("Utils.LuaResManager");
local UnitConfig = import("Config.UnitConfig");
local SoundUtil = import("Utils.SoundUtil")

function ShowResultPvp:New(bs,go,onend)
	-- body
	local self = {}; 
    setmetatable(self, ShowResultPvp); 
    self.onend = onend;
    self.gameObject=go;
    self.transform=go.transform;

    self.battleScene=bs;


    copyBlackBorder(self.transform:Find("SuccessNew"));
    copyBlackBorder(self.transform:Find("Fail"));
    copyBlackBorder(self.transform:Find("draw"));

    self.an_success = self.transform:Find("SuccessNew"):GetComponent("Animation");
    self.an_fail = self.transform:Find("Fail"):GetComponent("Animation");
    self.an_draw = self.transform:Find("draw"):GetComponent("Animation");

    local ld_fail = self.transform:Find("Fail"):GetComponent("LuaDelegateBehavior");
    ld_fail:AddFrameEvent("AnimEnd", NOP)
	ld_fail:AddFrameEvent("ShowBtn", NOP)
    self.tex_next = self.an_fail.transform:Find("Next/n"):GetComponent("Text");
    self.tex_next2 = self.an_success.transform:Find("Next/n"):GetComponent("Text");

    self.btn_success = self.an_success.transform:Find("bg"):GetComponent("JButton");
    self.btn_success:SetOnClickLuaCallback(handler(self, self.ClickToMain));

    self.btn_fail = self.an_fail.transform:Find("bg"):GetComponent("JButton");
    self.btn_fail:SetOnClickLuaCallback(handler(self, self.ClickToMain));

    self.btn_draw = self.an_draw.transform:Find("bg"):GetComponent("JButton");
    self.btn_draw:SetOnClickLuaCallback(handler(self, self.ClickToMain));
    self.go_cheng = self.an_success.transform:Find("cheng").gameObject
    self.go_gong = self.an_success.transform:Find("gong").gameObject
    self.go_en_chenggong =self.an_success.transform:Find("en_chenggong").gameObject
    self.go_fail_cheng = self.an_fail.transform:Find("cheng").gameObject
    self.go_fail_gong = self.an_fail.transform:Find("gong").gameObject
    self.go_fail_en_cheng = self.an_fail.transform:Find("en_chenggong").gameObject

    self.an_fail.clip.legacy = true;
    self.an_success.clip.legacy = true;
    self.an_draw.clip.legacy = true;

    self.an_success.gameObject:SetActive(false);
    self.an_fail.gameObject:SetActive(false);
    self.an_draw.gameObject:SetActive(false);


    self.gameObject:SetActive(false);


    self.tw_next2=nil;
    self.tw_next=nil;

    return self;
end

--加载角色立绘
function ShowResultPvp:LoadHeroFg(HInfo)


    --切换立绘
    local tr_parent=self.transform:Find("SuccessNew/charPos");
    local hego=tr_parent:Find("heroSp");
    if hego~= nil then
        destroy(hego.gameObject);
    end

    local skin = "";
    if HInfo.skinid > 0 then
    
        skin = "_" .. HInfo.skinid;
    end
    local spID = HInfo.id.. skin;


    resMgr:LoadFgHeroSelectAysn(
        spID,
        function(go)
            -- body
            local Spine = go;
            Spine.name="heroSp";
            Spine.transform:SetParent(tr_parent)
            Spine.transform.localPosition = Vector3.zero
            Spine.transform.localScale = Vector3(1, 1, 1)
            Spine:GetComponent("Image").raycastTarget = false
            go:SetActive(true);
        end
    )
end

--加载平局角色立绘
function ShowResultPvp:LoadHeroDrawFg(HInfo,isLeft)


    local path="draw/charPos1";

    if not isLeft then
        path="draw/charPos2";
    end

    --切换立绘
    local tr_parent=self.transform:Find(path);
    local hego=tr_parent:Find("heroSp");
    if hego~= nil then
        destroy(hego.gameObject);
    end

    local skin = "";
    if HInfo.skinid > 0 then
    
        skin = "_" .. HInfo.skinid;
    end
    local spID = HInfo.id.. skin;


    resMgr:LoadFgHeroSelectAysn(
        spID,
        function(go)
            -- body
            local Spine = go;
            Spine.name="heroSp";
            Spine.transform:SetParent(tr_parent)
            Spine.transform.localPosition = Vector3.zero
            Spine.transform.localScale = Vector3(1, 1, 1)
            Spine:GetComponent("Image").raycastTarget = false
            go:SetActive(true);
        end
    )
end

function ShowResultPvp:Show(isWin,isDraw,data)

    --local stage=data.stage;
    --local star=data.star;

    --[[
    EasyTouch.SetEnabled(false);
    BattleController.HideAllUnitsBorder();
    ]]


    if self.gameObject.activeSelf then

        do return; end
    end

    if isENChannel() then
        if getCurrentLan() == "Thai" or getCurrentLan() == "English" then
            self.go_en_chenggong:SetActive(true)
            self.go_fail_cheng:SetActive(false)
            self.go_fail_gong:SetActive(false)
            self.go_fail_en_cheng:SetActive(true)
            self.go_cheng:SetActive(false)
            self.go_gong:SetActive(false)
        else
            self.go_fail_cheng:SetActive(true)
            self.go_fail_gong:SetActive(true)
            self.go_fail_en_cheng:SetActive(false)
            self.go_en_chenggong:SetActive(false)
            self.go_cheng:SetActive(true)
            self.go_gong:SetActive(true)
        end
    else
        self.go_fail_cheng:SetActive(true)
        self.go_fail_gong:SetActive(true)
        self.go_fail_en_cheng:SetActive(false)
        self.go_en_chenggong:SetActive(false)
        self.go_cheng:SetActive(true)
        self.go_gong:SetActive(true)
    end


    if isDraw then
        self.img_stars = {};
        for i = 1,5 do
            local star = self.transform:Find("draw/Daibi/Start/s" ..i):GetComponent("Image");
            table.insert(  self.img_stars,star)
        end
        self.RankIcon = self.transform:Find("draw/Daibi/Rank"):GetComponent("Image");
        self.RankIcon2 = self.transform:Find("draw/JiFen/Rank"):GetComponent("Image");
        
        self.go_stars = self.transform:Find("draw/Daibi/Start").gameObject;
        self.go_JiFen = self.transform:Find("draw/JiFen").gameObject;

        self.tex_JiFen = self.transform:Find("draw/JiFen/Score"):GetComponent("Text");
        self.tex_JiFen_add = self.transform:Find("draw/JiFen/Add"):GetComponent("Text");
    else
        local ggc = import("Config/data/GameConfig")
        if not isWin then
            SoundUtil.instance():playBGM(ggc.lose_bgm)
            self.img_stars = {};
            for i = 1,5 do
                local star = self.transform:Find("Fail/Daibi/Start/s" ..i):GetComponent("Image");
                table.insert(  self.img_stars,star)
            end
            self.RankIcon = self.transform:Find("Fail/Daibi/Rank"):GetComponent("Image");
            self.RankIcon2 = self.transform:Find("Fail/JiFen/Rank"):GetComponent("Image");
            
            self.go_stars = self.transform:Find("Fail/Daibi/Start").gameObject;
            self.go_JiFen = self.transform:Find("Fail/JiFen").gameObject;

            self.tex_JiFen = self.transform:Find("Fail/JiFen/Score"):GetComponent("Text");
            self.tex_JiFen_add = self.transform:Find("Fail/JiFen/Add"):GetComponent("Text");
        else
            SoundUtil.instance():playBGM(ggc.win_bgm)
            self.img_stars = {};
            for i = 1,5 do
                local star = self.transform:Find("SuccessNew/Daibi/Start/s" ..i):GetComponent("Image");
                table.insert(  self.img_stars,star)
            end
            self.RankIcon = self.transform:Find("SuccessNew/Daibi/Rank"):GetComponent("Image");
            self.RankIcon2 = self.transform:Find("SuccessNew/JiFen/Rank"):GetComponent("Image");
            
            self.go_stars = self.transform:Find("SuccessNew/Daibi/Start").gameObject;
            self.go_JiFen = self.transform:Find("SuccessNew/JiFen").gameObject;

            self.tex_JiFen = self.transform:Find("SuccessNew/JiFen/Score"):GetComponent("Text");
            self.tex_JiFen_add = self.transform:Find("SuccessNew/JiFen/Add"):GetComponent("Text");
        end
    end

    self.go_JiFen:SetActive(false);


    local stageID=data.newRank.stage;
    --休闲,好友
    if stageID == 1 or stageID == 3 then
    

        
        self.go_stars:SetActive(false);
        self.tex_JiFen.gameObject:SetActive(false);
    
    --排位
    else


  
        
        --新的pvp信息
        local pri = data.newRank.pvp;

        --段位
        self.RankIcon.sprite =DD.SkillAtlas["pvprank_0" .. pri.rank];
        self.RankIcon2.sprite = DD.SkillAtlas["pvprank_0" .. pri.rank];
        self.RankIcon:SetNativeSize();
        self.RankIcon2:SetNativeSize();


        --霸主
        if pri.rank == 1 then
        
            self.go_JiFen:SetActive(true);
            self.go_stars:SetActive(false);
            self.tex_JiFen.gameObject:SetActive(true);
           

            local old_score=pri.bef_bscore or 0;
            local score=pri.bscore ;
            
            self.tex_JiFen.text = old_score;

            local addNum= score-old_score;
            if addNum>=0 then
                self.tex_JiFen_add.color=Color(241/255,1,82/255);
                self.tex_JiFen_add.text="+"..addNum;
            else
                self.tex_JiFen_add.color=Color(1,100/255,92/255);
                self.tex_JiFen_add.text=addNum;
            end

        else
        
            self.go_JiFen:SetActive(false);
            self.go_stars:SetActive(true);
            for i=1,#self.img_stars do
                self.img_stars[i].sprite = DD.SkillAtlas["pvpstar1"];
            end
            for i = 1,pri.rstar do
                self.img_stars[i].sprite = DD.SkillAtlas["pvpstar2"];
            end
        end
    end

    self.btn_success.enabled = true;

    self.gameObject:SetActive(true);
    self.an_success.gameObject:SetActive(false);
    self.an_fail.gameObject:SetActive(false);
    self.an_draw.gameObject:SetActive(false);

    --胜利语音
    local voice={};
    local Heros={};
    local my_team=self.battleScene.battleLogic.my_team;
    for i=1,#my_team do
        local teamH=my_team[i];
        if teamH.cfg_id<20000 then
            table.insert( voice, teamH.id )
            table.insert( Heros, teamH )
        end
    end
    math.randomseed(os.time());
    if #voice>0 then
        local index=math.random(#voice);
        if isWin then
            LuaResManager:PlayVoice(voice[index].."_win");
            --加载角色
            self:LoadHeroFg(Heros[index]);
        else
            LuaResManager:PlayVoice(voice[index].."_fail");
            
            --平局
            if isDraw then
                --加载我方角色
                self:LoadHeroDrawFg(Heros[index],true);
                --加载对面角色
                local enemy_team=self.battleScene.battleLogic.enemy_team;
                local Enemys={};
                for i=1,#enemy_team do
                    local teamE=enemy_team[i];
                    if teamE.isStand ~= 1 then
                        table.insert( Enemys, teamE)
                    end
                end
                local index2=math.random(#Enemys);
                self:LoadHeroDrawFg(Enemys[index2],false);
            end
        end
    end




    if isWin then
    
        self.an_success.gameObject:SetActive(true);

        if self.tw_next2 ~= nil then
            self.tw_next2:Kill();
        end
        self.tex_next2.color = Color(1, 1, 1, 1);
        self.tw_next2 = self.tex_next2:DOFade(0, 1):SetLoops(-1, DG.Tweening.LoopType.Yoyo);

        self.an_success:Play();
    
    else


    --平局
    if isDraw then
    
        self.an_draw.gameObject:SetActive(true);

        if self.tw_next ~= nil then
            self.tw_next:Kill();
        end
        self.tex_next.color = Color(1, 1, 1, 1);
        self.tw_next =  self.tex_next:DOFade(0, 1):SetLoops(-1, DG.Tweening.LoopType.Yoyo);

        self.an_draw:Play();
    
    else
    
        self.an_fail.gameObject:SetActive(true);

        if self.tw_next ~= nil then
            self.tw_next:Kill();
        end
        self.tex_next.color = Color(1, 1, 1, 1);
        self.tw_next =  self.tex_next:DOFade(0, 1):SetLoops(-1, DG.Tweening.LoopType.Yoyo);


        self.an_fail:Play();
    end

        

    end

    self.battleScene:DelWeather();

end



function ShowResultPvp:ClickToMain()
    --[[
        var step = TutoMgr.CurrentStep;
        if (step != null)
        {
            //新手引导直接退回主界面
            BattleController.br = null;
            GB.GoToTitle();
            return;
        }
        SwitchScene.Insatnce.MakeSwitch(AfterClickToMain);
    ]]

    self:AfterClickToMain();
end

function ShowResultPvp:AfterClickToMain()
    --[[
        BattleController.ClearAll();

        AudioManager.Instance.PlayBGM("main");
        gameObject.SetActive(false);
        SeManager.Instance.StopLoopSe("run");
        BattleController.GoToMain();

    ]]
    --self:Hide();
    --destroy(self.gameObject);
    self.onend();
    
    --SceneManager.LoadScene("BattleScene");--跳转场景
end

function ShowResultPvp:Hide()
    --EasyTouch.SetEnabled(true);
    self.gameObject:SetActive(false);
end


return ShowResultPvp;