local AsyncUI = require("Utils.AsyncUI")
local StoryScene = {}

StoryScene.__index = StoryScene
local LuaResManager = require("Utils.LuaResManager");
local BgManager =import (".Manager.BgManager");
local FgManager =import(".Manager.FgManager");
local LayManager =import(".Manager.LayManager");
local VoiceManager=import(".Manager.VoiceManager");
local BgmManager=import(".Manager.BgmManager");
local CutInManager=import(".Manager.CutInManager");
local StoryManager=import(".Manager.StoryManager");
local MovieManager=import(".Manager.MovieManager");

local TalkManager=import (".UI.sTalkManager");
local BacklogManager=import (".UI.sBacklogManager");
local SelectManager=import (".UI.sSelectManager");
local SoundUtil = import("Utils.SoundUtil")
local NicknameBox  = import("ControllerLayer.TwoStageBox.NicknameBox")
function StoryScene:New(tr, script_name, onFinish, onloadcomplete)
    local self = {}
    setmetatable(self, StoryScene)
    self.tr = tr
    self.script_name = script_name
    self.onFinish = onFinish
    self._uiClass = StoryScene
    return AsyncUI.begin(self, "RetimeEngine.StoryScene", AsyncUI.pack(tr, script_name, onFinish), onloadcomplete)
end

function StoryScene:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/RetimeEngine/StoryScene"
    }, oncomplete)
end

function StoryScene:afterpreload(tr, script_name, onFinish)




    self.lastBGM = SoundUtil.instance().curMusicName
    SoundUtil.instance().curMusicName=nil;
    self.oldSeVol=CSGameConfig.SE_vol;
    self.oldBgmVol=CSGameConfig.BGM_vol;
    self.oldVoiceVol=CSGameConfig.VOICE_vol;

    self.reg_funcs = {} --注册事件


    Language="zh"
    LuaResManager:loadRes("RetimeEngine","StoryScene"  ,AsyncUI.action(function ( _prefab )
        local _go = newObject(_prefab);
        _go.transform:SetParent(tr);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one
        _go.transform.localPosition = Vector3(0,0,0)
        self.gameObject=_go;
        self.transform=_go.transform;
    end, true, false));

    self.NextBtn=self.transform:Find("click"):GetComponent("JButton");
    self.NextBtn:SetOnClickLuaCallback(AsyncUI.action(function ( )
        -- body
        self:OnScreenClick();
    end, true, false))


    self.onFinish=onFinish

    --背景层
    self.BgMgr=BgManager:New(self.transform:Find("ShakeRoot/Bg"));
    --CutIn层
    self.CutInMgr=CutInManager:New(self.transform:Find("ShakeRoot/Cutin"));
    --立绘层
    self.FgMgr=FgManager:New(self.transform:Find("ShakeRoot/Fg"));
    --lay层
    self.LayMgr=LayManager:New(self.transform:Find("ShakeRoot/Lay"));
    --对话框
    self.TalkMgr=TalkManager:New(self.transform:Find("TalkBox"),AsyncUI.action(function ()
        --鼠标右键隐藏
    end, true, false),AsyncUI.action(function ()
        --播放完文字回掉
        if self.co_auto~= nil then
            coroutine.resume(self.co_auto);
        end
    end, true, false),AsyncUI.action(function (str)
        --播放完语音回掉
        self.VoiceMgr:PlayVoice(str);
    end, true, false),AsyncUI.action(function (  )
        --点击历史记录UI回掉
        self.BacklogMgr:RefeshItems(self.BacklogList);
    end, true, false),AsyncUI.action(function (  )
        --点击设置
    end, true, false));
    --语音管理
    self.VoiceMgr=VoiceManager:New(AsyncUI.action(function ()
        if self.co_auto~= nil then
            coroutine.resume(self.co_auto);
        end
    end, true, false));
    --背景音乐管理
    self.BgmMgr=BgmManager:New();
    --回想日志
    self.BacklogMgr=BacklogManager:New(self.transform:Find("Log"));
    --选支
    self.SelectMgr=SelectManager:New(self.transform:Find("Select"));
    
    --故事
    self.StoryMgr=StoryManager:New(self.transform:Find("ShakeRoot/Story"));





    --晃动
    self.shakeRoot=GameObject.Find("ShakeRoot");

    self:ResetState();

    --加入循环
    local _ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    _ld:SetOnUpdateDelegate(AsyncUI.action(function ()
        self:onUpdate()
    end, true, false));




    --停止快进和自动播放
    self.StopAutoAndSkipDespatcher=G_EventDispatcher:addEvent("StopAutoAndSkip", handler(self, self.onStopAutoAndSkip));
    --控制自动
    self.AutoControlDespatcher=G_EventDispatcher:addEvent("AutoControl", handler(self, self.onAutoControl));
    --控制快进
    self.SkipControlDespatcher=G_EventDispatcher:addEvent("SkipControl", handler(self, self.onSkipControl));

    --回想日志列表
    self.AddBacklogListDespatcher=G_EventDispatcher:addEvent("AddBacklogList", handler(self, self.onAddBacklogList));
    self.BacklogList={};

    --屏幕效果
    --local go_cam=find("StoryCam");
    --self.blur=go_cam:GetComponent("CameraFilterPack_Blur_Blurry");--模糊
    --self.grey=go_cam:GetComponent("CameraFilterPack_Color_GrayScale");--灰色

    self:LoadScript("fg_config")

    self:LoadStory(script_name);


    return self

end

--初始化状态
function StoryScene:ResetState()
    --当前指令的Index
    self.RetimeItemI=0;
    --是否可以点击下一个
    self.CanNext=true;

    self.CanTouch=true;
    
    --是否是自动
    self.IsAuto=false;
    --是否是快进
    self.IsSkip=false;

    --等待按键
    self.ClickKg=0;

    self.IsFinishSkipRead=true
    self.IsFinishAutoRead=true
end


--新游戏
function StoryScene:LoadStory(name)
    --临时
    self:LoadScript(name)
    --当前指令的Index
    self.RetimeItemI=0;
    self:RunRetimeItem();
end


--清除一切
function StoryScene:Allclear()
    --Debug.Log ("Allclear:");
	
    self.BgmMgr:StopMusic(0);

    self.BgMgr:HideBg ();
    self.FgMgr:HideAllFgNow();
    self.LayMgr:HideAllLayNow();
    self.CutInMgr:Hide();
    self.VoiceMgr:Stop();
    self.TalkMgr:StopTalk ();
    self.TalkMgr:HideTalkBox ();
    self.BgMgr:ColorBg();


    --暂停语音
    self.VoiceMgr:Stop();


    --暂停循环音效
    SeMgr:StopAllLoopSe();


    --关闭效果
    --self.grey.enabled=false;
    --self.blur.enabled=false;

    --关闭选支
    self.SelectMgr:Show(false);

    --调用GC
    --Resources.UnloadUnusedAssets();
    --System.GC.Collect();
end



--添加历史记录
function StoryScene:onAddBacklogList(pms)
    
    if pms.type==1 then
        --新的
        local item={};
        item.txt=pms.txt;
        item.name=pms.name;
        item.voice=pms.voice;
        table.insert( self.BacklogList,item );
    elseif type==2 then
        --add的
        self.BacklogList[#self.BacklogList].txt=self.BacklogList[#self.BacklogList].txt..pms.txt;
    end
    
end

function StoryScene:onAutoControl(b)
    if not b then
        self:onStopAutoAndSkip();
    end
    self.IsAuto=b;
end

function StoryScene:onSkipControl(b)
    --[[
    if not b then
        self:onStopAutoAndSkip();
    end
    self.IsSkip=b;
    ]]
    --RetimeItems
    self:EndStory();
end

function StoryScene:onStopAutoAndSkip()
    if self.IsAuto then
        self:StopAuto();
        return
    end

    if self.IsSkip then
        self:StopSkip();
        return
    end
end


function StoryScene:OnScreenClick()

    self:OnNextClick()
    
end

function StoryScene:OnNextClick()

    if self.ClickKg==1 then
        self.ClickKg=0;
        self.CanNext=true;
        return
    end

    if self.IsAuto then
        self.TalkMgr:StopAutoAndSkip();
        self:StopAuto();
        return
    end

    if self.IsSkip then
        self.TalkMgr:StopAutoAndSkip();
        self:StopSkip();
        return
    end

    if self.CanNext and self.RetimeItemNow~=nil then
        local ri=self.RetimeItems[self.RetimeItemI];
        if self:IsTalking() then
            if self.TalkMgr.IsFinish then
                self:RunRetimeItem();
            else
                self.TalkMgr:FullTalkText();
            end
        end
    end
end

function StoryScene:IsTalking()
    local ri=self.RetimeItems[self.RetimeItemI];
    return (ri.Type==RetimeItemType.Say_Self or ri.Type==RetimeItemType.Say_Other or ri.Type==RetimeItemType.Say_Voice or ri.Type==RetimeItemType.Add_Say or ri.Type==RetimeItemType.Add_Say_Voice)
end

function StoryScene:onUpdate()


    if self.CanNext and self.RetimeItemNow~=nil then
        local ri=self.RetimeItems[self.RetimeItemI];
        if not(self:IsTalking()) then
            self:RunRetimeItem();
        else
            --自动对话
            if self.IsAuto and self.IsFinishAutoRead then 
                self.IsFinishAutoRead=false;
                self:ReadAuto();
            --快进对话
            elseif self.IsSkip and self.IsFinishSkipRead then

                self.IsFinishSkipRead=false;
                self:ReadSkip();

            end
        end

    end

end



function StoryScene:ReadSkip()
    if self.co_skip~=nil then
        coroutine.stop(self.co_skip)
        self.co_skip=nil;
    end
    self.co_skip=coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.wait(0.03) then return end;
            if self.IsSkip then
                self:RunRetimeItem();
                self.IsFinishSkipRead = true;
            end        
        end, true, false)
    );
end


function StoryScene:StopSkip()
    if self.co_skip~=nil then
        coroutine.stop(self.co_skip)
        self.co_skip=nil;
    end
    self.IsSkip = false;
    self.IsFinishSkipRead=true;
end


function StoryScene:ReadAuto()
    if self.co_auto~=nil then
        coroutine.stop(self.co_auto)
        self.co_auto=nil;
    end
    self.co_auto=coroutine.start(
        AsyncUI.action(function()
            while not(self.TalkMgr.IsFinish) or self.VoiceMgr:IsPlayingVoice() do
                coroutine.yield();
            end
            if not AsyncUI.wait(0.5) then return end;
            if self.IsAuto then
                self:RunRetimeItem();
                self.IsFinishAutoRead = true;
            end        
        end, true, false)
    );
end

function StoryScene:StopAuto()
    if self.co_auto~=nil then
        coroutine.stop(self.co_auto)
        self.co_auto=nil;
    end
    --GamePanel.Instance.ChangeBtnAutoLight(false);
    self.IsAuto = false;
    self.IsFinishAutoRead=true;
end


function StoryScene:LoadScript(script)
    RetimeLogic.changeScript(script,false)
    self.RetimeItems=RetimeLogic.RetimeItems;
end

--读取指令
function StoryScene:RunRetimeItem()
    self.RetimeItemI=self.RetimeItemI+1;

    if self.RetimeItems[self.RetimeItemI]==nil then
        self.RetimeItemNow=nil;
        do return end
    end

    self.CanNext=true;
    self.RetimeItemNow=self.RetimeItems[self.RetimeItemI].Data;
    local ri=self.RetimeItems[self.RetimeItemI];

    if ri.Type==RetimeItemType.Bg then--
        self:Bg();
    end
    if ri.Type==RetimeItemType.Hide_Bg then--
        self:Hide_Bg();
    end
    if ri.Type==RetimeItemType.Move_Bg then--
        self:Move_Bg();
    end
    if ri.Type==RetimeItemType.Fg then--
        self:Fg();
    end
    if ri.Type==RetimeItemType.Hide_Fg then--
        self:Hide_Fg();
    end
    if ri.Type==RetimeItemType.Shake_Fg then--
        self:Shake_Fg();
    end
    if ri.Type==RetimeItemType.Move_Fg then--
        self:Move_Fg();
    end
    if ri.Type==RetimeItemType.Lay then--
        self:Lay();
    end
    if ri.Type==RetimeItemType.Move_Lay then--
        self:Move_Lay();
    end
    if ri.Type==RetimeItemType.Roate_Lay then--
        self:Roate_Lay();
    end
    if ri.Type==RetimeItemType.Hide_Lay then--
        self:Hide_Lay();
    end
    if ri.Type==RetimeItemType.CutIn then --
        self:CutIn();
    end
    if ri.Type==RetimeItemType.CutOut then --
        self:CutOut();
    end
    if ri.Type==RetimeItemType.CutMov then --
        self:CutMov();
    end
    if ri.Type==RetimeItemType.Show_Ui then--
        self:Show_Ui();
    end
    if ri.Type==RetimeItemType.Hide_Ui then--
        self:Hide_Ui();
    end
    if ri.Type==RetimeItemType.ClearTalk then--
        self:ClearTalk();
    end
    if ri.Type==RetimeItemType.Say_Self then--
        self:Say_Self();
    end
    if ri.Type==RetimeItemType.Say_Other then--
        self:Say_Other();
    end
    if ri.Type==RetimeItemType.Say_Voice then--
        self:Say_Voice();
    end
    if ri.Type==RetimeItemType.Add_Say then--
        self:Add_Say();
    end
    if ri.Type==RetimeItemType.Add_Say_Voice then--
        self:Add_Say_Voice();
    end
    if ri.Type==RetimeItemType.Bgm then--
        self:Bgm();
    end
    if ri.Type==RetimeItemType.Bgm_Duration then--
        self:Bgm_Duration();
    end
    if ri.Type==RetimeItemType.Bgm_Duration_Wait then--
        self:Bgm_Duration_Wait();
    end
    if ri.Type==RetimeItemType.Stop_Bgm then--
        self:Stop_Bgm();
    end
    if ri.Type==RetimeItemType.Stop_Bgm_Now then--
        self:Stop_Bgm_Now();
    end
    if ri.Type==RetimeItemType.Stop_Bgm_Wait then--
        self:Stop_Bgm_Wait();
    end
    if ri.Type==RetimeItemType.Se then--
        self:Se();
    end
    if ri.Type==RetimeItemType.Play_Se_Loop then--
        self:Play_Se_Loop();
    end
    if ri.Type==RetimeItemType.Stop_Se_Loop then--
        self:Stop_Se_Loop();
    end
    if ri.Type==RetimeItemType.Set_Volume_Sfx then--
        self:Set_Volume_Sfx();
    end
    if ri.Type==RetimeItemType.Set_Volume_Bgm then--
        self:Set_Volume_Bgm();
    end
    if ri.Type==RetimeItemType.Wait then--
        self:Wait();
    end
    if ri.Type==RetimeItemType.Shake_Camera then
        self:Shake_Camera();
    end
    if ri.Type==RetimeItemType.Allclear then--
        self:Allclear();
    end
    if ri.Type==RetimeItemType.Story then--
        self:Story();
    end
    if ri.Type==RetimeItemType.Blur then
        self:Blur();
    end
    if ri.Type==RetimeItemType.Grey then
        self:Grey();
    end
    if ri.Type==RetimeItemType.Jump then--
        self:Jump();
    end
    if ri.Type==RetimeItemType.Click then--
        self:Click();
    end
    if ri.Type==RetimeItemType.OpenParticle then
        self:OpenParticle();
    end
    if ri.Type==RetimeItemType.CloseParticle then
        self:CloseParticle();
    end
    if ri.Type==RetimeItemType.Choice then--
        self:Choice();
    end
    if ri.Type==RetimeItemType.Env then--
        self:Env();
    end
    if ri.Type==RetimeItemType.Play_Movie then--
        self:Play_Movie();
    end
    if ri.Type==RetimeItemType.Nickname then--
        self:Nickname();
    end
    if ri.Type==RetimeItemType.Force_Light_Fg then
        self:Force_Light_Fg();
    end
    if ri.Type==RetimeItemType.ChoiceEvent then
        self:ChoiceEvent();
    end
    if ri.Type==RetimeItemType.SetSkip then
        self:SetSkip();
    end
end

function StoryScene:SetSkip()
    local ri=self.RetimeItemNow;
    local kg = ri.kg;

    self.TalkMgr:ShowSkip(kg);

end

function StoryScene:Nickname()
    return AsyncUI.run(function()
    self.CanNext=false;
    local uname=GBIns:getUserName()
    if uname == "" then
        AsyncUI.new(NicknameBox, self.transform, AsyncUI.action(function (name)
            self.CanNext=true;
        end, true, false), 1)
    else
        self.CanNext=true;
    end

    end)
end

function StoryScene:registerFuncWithName( name , func )

    self.reg_funcs[name] = func
end

function StoryScene:ChoiceEvent()
    
    
    self.CanNext=false;
    local ri=self.RetimeItemNow;

    local choiceId = ri.id;

    local choiceT={};
    choiceT[1] = ri.str1;
    choiceT[2] = ri.str2;
    choiceT[3] = ri.str3;
    choiceT[4] = ri.str4;

    local choiceS={};
    choiceS[1] = ri.script1;
    choiceS[2] = ri.script2;
    choiceS[3] = ri.script3;
    choiceS[4] = ri.script4;

    local oncmdend = AsyncUI.action(function()
        self.CanNext=true;
        self:RunRetimeItem();
    end, true, false)
    self.SelectMgr:Init(choiceId,choiceT,choiceS,AsyncUI.action(function(id,selected,scri)
        
        --[[self.CanNext=true;

        self:RunRetimeItem();]]


        if scri=="Cancel" then

            PopTalkBox:ShowContent(10058,
            AsyncUI.action(function()
                if self.reg_funcs[scri] ~= nil then
                    local func = self.reg_funcs[scri]
                    func(oncmdend)
                end
                self.SelectMgr:Close();
            end, true, false))

        else

            if self.reg_funcs[scri] ~= nil then
                local func = self.reg_funcs[scri]
                func(oncmdend)
            end
            self.SelectMgr:Close();
        end

    end, true, false))

    if self.IsAuto then
        self:StopAuto();
    end

    if self.IsSkip then
        self:StopSkip();
    end

    
end


function StoryScene:Choice()
    
    
    self.CanNext=false;
    local ri=self.RetimeItemNow;

    local choiceId = ri.id;

    local choiceT={};
    choiceT[1] = ri.str1;
    choiceT[2] = ri.str2;
    choiceT[3] = ri.str3;
    choiceT[4] = ri.str4;

    local choiceS={};
    choiceS[1] = ri.script1;
    choiceS[2] = ri.script2;
    choiceS[3] = ri.script3;
    choiceS[4] = ri.script4;

    self.SelectMgr:Init(choiceId,choiceT,choiceS,AsyncUI.action(function(id,selected,scri)
        
        self:LoadScript(scri)
        self.CanNext=true;
        --当前指令的Index
        self.RetimeItemI=0;
        self:RunRetimeItem();
        self.SelectMgr:Close();
    end, true, false))

    if self.IsAuto then
        self:StopAuto();
    end

    if self.IsSkip then
        self:StopSkip();
    end

    
end


function StoryScene:OpenParticle()

end

function StoryScene:CloseParticle()

end


function StoryScene:Click()
    if ( self.IsAuto or self.IsSkip) then
        do return end
    end

    self.CanNext=false;
    self.ClickKg = 1;
end



function StoryScene:Shake_Camera()
    local ri=self.RetimeItemNow;
    ShakeObj( self.shakeRoot,ri.time/ 1000.0, ri.dir)
    
end

function StoryScene:Story()
    self.CanNext=false;
    local ri=self.RetimeItemNow;
    self.StoryMgr:ChangeStory(ri.str,AsyncUI.action(function (  )
        self.CanNext=true;
    end, true, false));
end

function StoryScene:ClearTalk()
    self.TalkMgr:ClearTalk();
end

function StoryScene:Show_Ui()
    self.TalkMgr:ShowTalkBox();
end

function StoryScene:Hide_Ui()
    self.TalkMgr:HideTalkBox()
end

function StoryScene:Say_Self()
    

    local ri=self.RetimeItemNow;
    self.FgMgr:DarkFg(ri.fg_idx);
    self.VoiceMgr:Stop();
    self.TalkMgr:ChangeTalk (ri.txt);
end

function StoryScene:Force_Light_Fg()
    
    local ri=self.RetimeItemNow;
    self.FgMgr:ForceLightFg(ri.fg_idx);
end


function StoryScene:Say_Other()


    local ri=self.RetimeItemNow;

    self.FgMgr:DarkFg(ri.fg_idx);
    self.VoiceMgr:Stop();
    self.TalkMgr:ChangeTalk (ri.txt,ri.name);

end

function StoryScene:Say_Voice()
    
    local ri=self.RetimeItemNow;
    self.FgMgr:DarkFg(ri.fg_idx);
    self.VoiceMgr:Stop();
    self.TalkMgr:ChangeTalk (ri.txt,ri.name,ri.voice);
end


function StoryScene:Play_Movie()
    self.CanNext=false;
    local ri=self.RetimeItemNow;

    --Movie
    self.MovieMgr=MovieManager:New(self.transform);

    local SDKManager = require("Utils.SDKManager")

    SDKManager.instance():onCGBegin()

    self.MovieMgr:PlayMovie (ri.name,ri.time,AsyncUI.action(function ( _isSkip)
        self.CanNext=true;
        if _isSkip then
            SDKManager.instance():onCGSkip()
        else
            SDKManager.instance():onCGEnd()
        end
        
    end, true, false));
end


function StoryScene:Add_Say()
    
    local ri=self.RetimeItemNow;

    self.TalkMgr:AddTalk (ri.txt);
end

function StoryScene:Add_Say_Voice()
    

    local ri=self.RetimeItemNow;

    self.TalkMgr:AddTalk (ri.txt,ri.voice);
end

function StoryScene:Bg()
    self.CanNext=false;
    local ri=self.RetimeItemNow;

    self.BgMgr:ChangeBg(ri.str,ri.time,ri.mode,ri.rule,ri.action,ri.zoom,AsyncUI.action(function()
        self.CanNext=true;
    end, true, false))
end

function StoryScene:Hide_Bg()
    self.BgMgr:HideBg();
end


function StoryScene:Move_Bg()
    self.CanNext=false;
    local ri=self.RetimeItemNow;

    self.BgMgr:MoveBg(ri.action, ri.time ,ri.to_size,ri.easing,ri.iswait,AsyncUI.action(function()
        self.CanNext=true;
    end, true, false))
end


function StoryScene:CutIn()
    self.CanNext=false;
    local ri=self.RetimeItemNow;

    self.CutInMgr:CutIn(ri.str, ri.time,ri.mode,AsyncUI.action(function()
        self.CanNext=true;
    end, true, false))
end

function StoryScene:CutOut()
    self.CanNext=false;
    local ri=self.RetimeItemNow;

    self.CutInMgr:CutOut(ri.time,ri.mode,AsyncUI.action(function()
        self.CanNext=true;
    end, true, false))
end

function StoryScene:CutMov()
    self.CanNext=false;
    local ri=self.RetimeItemNow;

    self.CutInMgr:CutMov(ri.time,ri.pos,AsyncUI.action(function()
        self.CanNext=true;
    end, true, false))

    --缺少存档

end


function StoryScene:Fg()
    self.CanNext=false;
    local ri=self.RetimeItemNow;

    local face=ri.face;
    if face=="" or face==nil then
        face="none";
    end

    self.FgMgr:ChangeFg(ri.str, ri.face,ri.time,ri.id,ri.action,ri.size,AsyncUI.action(function()
        self.CanNext=true;
    end, true, false))

end




function StoryScene:Move_Fg()
    self.CanNext=false;
    local ri=self.RetimeItemNow;


    self.FgMgr:MoveFg(ri.id, ri.time,ri.action,ri.to_size,ri.easing,ri.iswait,AsyncUI.action(function()
        self.CanNext=true;
    end, true, false))

end

function StoryScene:Hide_Fg()
    local ri=self.RetimeItemNow;
    self.FgMgr:HideFg(ri.id);

end

function StoryScene:Shake_Fg()
    local ri=self.RetimeItemNow;
    self.FgMgr:ShakeFg(ri.id,ri.time,ri.dir);
end



function StoryScene:Lay()
    self.CanNext=false;
    local ri=self.RetimeItemNow;

    self.LayMgr:ChangeLay(ri.str, ri.time,ri.id,ri.action,ri.size,ri.layer,AsyncUI.action(function()
        self.CanNext=true;
    end, true, false))

end

function StoryScene:Move_Lay()
    self.CanNext=false;
    local ri=self.RetimeItemNow;

    self.LayMgr:MoveLay(ri.id,ri.time,ri.action,ri.to_size,ri.easing,ri.iswait,ri.layer,AsyncUI.action(function()
        self.CanNext=true;
    end, true, false))

end

function StoryScene:Roate_Lay()
    self.CanNext=false;
    local ri=self.RetimeItemNow;

    self.LayMgr:RoateLay(ri.id, ri.time,ri.action,ri.iswait,AsyncUI.action(function()
        self.CanNext=true;
    end, true, false))

end

function StoryScene:Hide_Lay()
    local ri=self.RetimeItemNow;
    self.LayMgr:HideLay(ri.id);

end


function StoryScene:Bgm()
    local ri=self.RetimeItemNow;

    self.BgmMgr:SetCrossDuration(0);

    self.BgmMgr:PlayBgm (ri.str);
    

end

function StoryScene:Bgm_Duration()
    local ri=self.RetimeItemNow;

    self.BgmMgr:SetCrossDuration(ri.duration/1000);
    self.BgmMgr:PlayBgm (ri.str);
    
end

function StoryScene:Bgm_Duration_Wait()
    local ri=self.RetimeItemNow;

    self.BgmMgr:SetCrossDuration(ri.duration/1000);
    self.BgmMgr:PlayBgm (ri.str);

    if ri.is_wait==1 then
        self.CanNext=false;
        self.transform:DOScaleZ(1, 0):SetDelay(ri.duration/1000):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.CanNext=true;
                end, true, false)
            )
        );
        
    end

end

function StoryScene:Stop_Bgm()
    local ri=self.RetimeItemNow;

    self.BgmMgr:StopMusic(ri.duration/1000);

end

function StoryScene:Stop_Bgm_Now()
    local ri=self.RetimeItemNow;

    self.BgmMgr:StopMusic(0);
    

end

function StoryScene:Stop_Bgm_Wait()
    local ri=self.RetimeItemNow;

    self.BgmMgr:StopMusic(ri.duration/1000);

    if ri.is_wait==1 then
        self.CanNext=false;
        self.transform:DOScaleZ(1, 0):SetDelay(ri.duration/1000):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.CanNext=true;
                end, true, false)
            )
        );
        
    end
    

end



function StoryScene:Se()
    local ri=self.RetimeItemNow;

    SeMgr:PlaySe(ri.str);
    local id=ri.id;--几号音效槽
    self.CanNext=false;
    self.transform:DOScaleZ(1, 0):SetDelay(ri.duration/1000):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.CanNext=true;
            end, true, false)
        )
    );

end


function StoryScene:Play_Se_Loop()
    local ri=self.RetimeItemNow;

    local name=ri.str;
    local id=ri.id;--几号音效槽

    SeMgr:PlayStoryLoopSe(ri.str,id,ri.duration/1000);
    self.CanNext=false;
    self.transform:DOScaleZ(1, 0):SetDelay(ri.duration/1000):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.CanNext=true;
            end, true, false)
        )
    );

end

function StoryScene:Stop_Se_Loop()
    local ri=self.RetimeItemNow;


    local id=ri.id;--几号音效槽

    SeMgr:StopStoryLoopSe(id,ri.duration/1000);
    self.CanNext=false;
    self.transform:DOScaleZ(1, 0):SetDelay(ri.duration/1000):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.CanNext=true;
            end, true, false)
        )
    );

end

function StoryScene:Set_Volume_Sfx()
    local ri=self.RetimeItemNow;

    CSGameConfig.SE_vol=ri.volumn/100;
    SeMgr:SetVol();

end

function StoryScene:Set_Volume_Bgm()
    local ri=self.RetimeItemNow;


    CSGameConfig.BGM_vol=ri.volumn/100;
    BgmMgr:SetVol();

end

function StoryScene:Wait()
    local ri=self.RetimeItemNow;


    self.CanNext=false;
    self.transform:DOScaleZ(1, 0):SetDelay(ri.str/1000):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.CanNext=true;
            end, true, false)
        )
    );

end

function StoryScene:Jump()
    local ri=self.RetimeItemNow;


    local name=ri.str;

    if name=="end" then
        --返回主页

        self:EndStory()


        return
    end

    local arr = string.split(name,'_')
    if #arr > 1 then
        self.CanNext=false;
        if arr[1] == 'saveTuto' then
            GBIns:saveTuto(arr[2],AsyncUI.action(function ()
                self.CanNext=true;
            end, true, false),AsyncUI.action(function ()

            end, true, false))

        else
            self:LoadScript(name);
            --当前指令的Index
            self.RetimeItemI=0;
            self:RunRetimeItem();
        end
    else
        self:LoadScript(name);
        --当前指令的Index
        self.RetimeItemI=0;
        self:RunRetimeItem();
    end

end


function StoryScene:EndStory()
    --还原音量
    CSGameConfig.SE_vol=self.oldSeVol;
    CSGameConfig.BGM_vol=self.oldBgmVol;
    CSGameConfig.VOICE_vol=self.oldVoiceVol;
    SeMgr:SetVol();
    BgmMgr:SetVol();
    VoiceMgr:SetVol();


    --播放原本的bgm
    SoundUtil.instance():playBGM(self.lastBGM)

    G_EventDispatcher:removeEvent(self.StopAutoAndSkipDespatcher.ename, self.StopAutoAndSkipDespatcher.el)

    G_EventDispatcher:removeEvent(self.AutoControlDespatcher.ename, self.AutoControlDespatcher.el)

    G_EventDispatcher:removeEvent(self.SkipControlDespatcher.ename, self.SkipControlDespatcher.el)

    G_EventDispatcher:removeEvent(self.AddBacklogListDespatcher.ename, self.AddBacklogListDespatcher.el)


    self.onFinish();
    destroy(self.gameObject);
end

function StoryScene:Env()
    local ri=self.RetimeItemNow;

    self.FgMgr:ChangeEnv(ri.str);


end


--灰色
function StoryScene:Grey()
    local ri=self.RetimeItemNow;

    ri.time=ri.time/1000
    self.CanNext=false;
    if ri.kg==1 then
        self.grey.enabled=true;
        self.grey._Fade=0;
        self.transform.localScale=Vector3(1,1,0);
        self.transform:DOScaleZ(1,ri.time):OnUpdate(
            funcToTweenAction(
                AsyncUI.action(function(  )
                    self.grey._Fade=self.transform.localScale.z;
            end, true, false)
        )):OnComplete(funcToTweenAction(AsyncUI.action(function (  )
            self.CanNext=true;
        end, true, false)));
    else
        self.grey.enabled=true;
        self.grey._Fade=1;
        self.transform.localScale=Vector3(1,1,1);
        self.transform:DOScaleZ(0,ri.time):OnUpdate(funcToTweenAction(AsyncUI.action(function(  )
            self.grey._Fade=self.transform.localScale.z;
        end, true, false))):OnComplete(funcToTweenAction(AsyncUI.action(function (  )
            self.grey.enabled=false;
            self.CanNext=true;
        end, true, false)));
    end

end

--模糊
function StoryScene:Blur()
    local ri=self.RetimeItemNow;

    ri.time=ri.time/1000
    self.CanNext=false;
    if ri.kg==1 then
        self.blur.enabled=true;
        self.blur.Amount=0;
        self.transform.localScale=Vector3(1,1,0);
        self.transform:DOScaleZ(1,ri.time):OnUpdate(
            funcToTweenAction(
                AsyncUI.action(function(  )
                    self.blur.Amount=self.transform.localScale.z;
            end, true, false)
        )):OnComplete(funcToTweenAction(AsyncUI.action(function (  )
            self.CanNext=true;
        end, true, false)));
    else
        self.blur.enabled=true;
        self.blur.Amount=1;
        self.transform.localScale=Vector3(1,1,1);
        self.transform:DOScaleZ(0,ri.time):OnUpdate(funcToTweenAction(AsyncUI.action(function(  )
            self.blur.Amount=self.transform.localScale.z;
        end, true, false))):OnComplete(funcToTweenAction(AsyncUI.action(function (  )
            self.blur.enabled=false;
            self.CanNext=true;
        end, true, false)));
    end
end



AsyncUI.install(StoryScene, "RetimeEngine.StoryScene", 4, true)
return StoryScene