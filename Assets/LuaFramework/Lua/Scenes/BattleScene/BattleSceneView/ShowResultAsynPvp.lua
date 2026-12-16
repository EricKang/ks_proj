local ShowResultAsynPvp = {
}
ShowResultAsynPvp.__index = ShowResultAsynPvp;
local UnitConfig = import("Config.UnitConfig");
local LuaResManager = require("Utils.LuaResManager");
local SoundUtil = import("Utils.SoundUtil")

function ShowResultAsynPvp:New(bs,go,onend)
	-- body
	local self = {}; 
    setmetatable(self, ShowResultAsynPvp); 
    self.onend = onend;
    self.gameObject=go;
    self.transform=go.transform;


    self.battleScene=bs;
    


    self.tex_daibi = self.transform:Find("SuccessNew/Daibi/Add"):GetComponent("Text");

    copyBlackBorder(self.transform:Find("draw"));
    copyBlackBorder(self.transform:Find("Fail"));
    copyBlackBorder(self.transform:Find("SuccessNew"));

    self.an_success = self.transform:Find("SuccessNew"):GetComponent("Animation");
    self.an_fail = self.transform:Find("Fail"):GetComponent("Animation");

    local ld_success = self.transform:Find("SuccessNew"):GetComponent("LuaDelegateBehavior")
    local ld_fail = self.transform:Find("Fail"):GetComponent("LuaDelegateBehavior")

    ld_success:AddFrameEvent("AnimEnd", NOP)
    ld_fail:AddFrameEvent("AnimEnd", NOP)
    ld_success:AddFrameEvent("ShowBtn", NOP)
    ld_fail:AddFrameEvent("ShowBtn", NOP)
    
    copyBlackBorder(self.transform:Find("Fail"));

    self.an_draw = self.transform:Find("draw"):GetComponent("Animation");

    self.tex_next = self.an_fail.transform:Find("Next/n"):GetComponent("Text");
    self.tex_next2 = self.an_success.transform:Find("Next/n"):GetComponent("Text");
    
    self.btn_success = self.an_success.transform:Find("bg"):GetComponent("JButton");
    self.btn_success:SetOnClickLuaCallback(handler(self, self.ClickToMain));

    self.btn_fail = self.an_fail.transform:Find("bg"):GetComponent("JButton");
    self.btn_fail:SetOnClickLuaCallback(handler(self, self.ClickToMain));

    self.btn_draw = self.an_draw.transform:Find("bg"):GetComponent("JButton");
    self.btn_draw:SetOnClickLuaCallback(handler(self, self.ClickToMain));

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

function ShowResultAsynPvp:destruct()
    self.battleScene = nil
end

--加载角色立绘
function ShowResultAsynPvp:LoadHeroFg(HInfo)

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

function ShowResultAsynPvp:Show(isWin,isDraw,data)

    --local stage=data.stage;
    --local star=data.star;

    --[[
    EasyTouch.SetEnabled(false);
    BattleController.HideAllUnitsBorder();
    ]]

    if self.gameObject.activeSelf then
        do return; end
    end

    if isDraw then
        self.go_JiFen = self.transform:Find("draw/JiFen").gameObject;
        self.go_tex =self.transform:Find("draw/JiFen/t").gameObject;
        self.tex_JiFen = self.transform:Find("draw/JiFen/Score"):GetComponent("Text");
        self.tex_JiFen_add = self.transform:Find("draw/JiFen/Add"):GetComponent("Text");
        self.go_JiFen_double = self.transform:Find("draw/JiFen/double").gameObject;
    else
        local ggc = import("Config/data/GameConfig")
        if not isWin then
            SoundUtil.instance():playBGM(ggc.lose_bgm)
            self.go_JiFen = self.transform:Find("Fail/JiFen").gameObject;
            self.go_tex =self.transform:Find("Fail/JiFen/t").gameObject;
            self.tex_JiFen = self.transform:Find("Fail/JiFen/Score"):GetComponent("Text");
            self.tex_JiFen_add = self.transform:Find("Fail/JiFen/Add"):GetComponent("Text");
            self.go_JiFen_double = self.transform:Find("Fail/JiFen/double").gameObject;
        else
            SoundUtil.instance():playBGM(ggc.win_bgm)
            self.go_JiFen = self.transform:Find("SuccessNew/JiFen").gameObject;
            self.go_tex =self.transform:Find("SuccessNew/JiFen/t").gameObject;
            self.tex_JiFen = self.transform:Find("SuccessNew/JiFen/Score"):GetComponent("Text");
            self.tex_JiFen_add = self.transform:Find("SuccessNew/JiFen/Add"):GetComponent("Text");
            self.go_JiFen_double = self.transform:Find("SuccessNew/JiFen/double").gameObject;
            self.go_Daibi = self.transform:Find("SuccessNew/Daibi").gameObject
        end
    end

    self.go_JiFen_double:SetActive(false);
    self.go_JiFen:SetActive(false);
    if self.go_Daibi then
        self.go_Daibi:SetActive(false)
    end
    if data~=nil then
        if self.go_Daibi then
            self.go_Daibi:SetActive(true)
        end
        local gameData=data;
        self.go_JiFen:SetActive(true);
        local score=gameData.asyn_data.score-gameData.asyn_data.org_score;
        self.tex_JiFen.text=gameData.asyn_data.org_score;
        if score>=0 then
            self.tex_JiFen_add.color=Color(241/255,1,82/255);
            self.tex_JiFen_add.text="+"..score;

            --自动双倍
            
            local isAuto=self.battleScene.battleLogic.isMyTeamAI;
            if isAuto then
                self.go_JiFen_double:SetActive(true);
            end

            if gameData.items ~= nil and gameData.items["211"] ~= nil then
                self.tex_daibi.text="+"..gameData.items["211"]; 
            else
                self.tex_daibi.text = ""
            end

        else
            self.tex_JiFen_add.color=Color(1,100/255,92/255);
            self.tex_JiFen_add.text=score;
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
            table.insert( voice, teamH.cfg_id )
            table.insert( Heros, teamH)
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



function ShowResultAsynPvp:ClickToMain()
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

function ShowResultAsynPvp:AfterClickToMain()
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

function ShowResultAsynPvp:Hide()
    --EasyTouch.SetEnabled(true);
    self.gameObject:SetActive(false);
end


return ShowResultAsynPvp;