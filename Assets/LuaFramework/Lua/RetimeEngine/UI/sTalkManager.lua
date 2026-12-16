local sTalkManager = {}

sTalkManager.__index = sTalkManager
local LuaResManager = require("Utils.LuaResManager");
function sTalkManager:New(tr,onHideClick,onFinishText,onPlayVoice,onShowBacklog,onSetting) 
    local self = {};    
    setmetatable(self, sTalkManager); 


    self.gameObject=tr.gameObject;
    self.transform=tr;


    self.go_name=self.transform:Find("pos/namebg").gameObject;
    self.m_name=self.transform:Find("pos/namebg/name"):GetComponent("Text");
    self.m_talk=self.transform:Find("pos/content"):GetComponent("Text");

    self.moveTr=self.transform:Find("pos");

    self.tempTxt="";

    self.isShow=false;
    self.Voice="";
    self.go_voice=self.transform:Find("pos/btn_repeat").gameObject;

    self.tw_text=nil;

    self.IsFinish=true;--是否播完了文字

    self.onFinishText=onFinishText;--播完文字的回调
    self.onPlayVoice=onPlayVoice;--播完语音的回调

    self.oldPos=nil;

    local hideBtn=self.transform:Find("pos/btn_close"):GetComponent("JButton");
    hideBtn:SetOnClickLuaCallback(function ( )
        -- body
        onHideClick();
    end)

    local repeatBtn=self.transform:Find("pos/btn_repeat"):GetComponent("JButton");
    repeatBtn:SetOnClickLuaCallback(function ( )
        -- body
        self:PlayVoice();
    end)

   


    --自动播放
    self.isAuto=false;
    self.isSkip=false;
    self.go_auto=self.transform:Find("Auto").gameObject;
    self.go_skip=self.transform:Find("Skip").gameObject;
    self.go_auto:SetActive(false);
    self.go_skip:SetActive(false);

    local autoBtn=self.transform:Find("Btn_Auto"):GetComponent("JButton");
    autoBtn:SetOnClickLuaCallback(function ( )
        if self.isAuto then
            self.isAuto=false;
        else
            self.isAuto=true;
        end
        self:SetAuto(self.isAuto);
        --控制自动
        G_EventDispatcher:dispatchEvent("AutoControl",self.isAuto)
    end)

    local skipBtn=self.transform:Find("Btn_Skip"):GetComponent("JButton");
    skipBtn:SetOnClickLuaCallback(function ( )
        --[[
        if self.isSkip then
            self.isSkip=false;
        else
            self.isSkip=true;
        end
        self:SetSkip(self.isSkip);
        --控制自动
        G_EventDispatcher:dispatchEvent("SkipControl",self.isSkip)
        ]]
        --控制自动
        G_EventDispatcher:dispatchEvent("SkipControl",self.isSkip)
    end)

    self.go_skipBtn=skipBtn.gameObject;

    local backlogBtn=self.transform:Find("Btn_Backlog"):GetComponent("JButton");
    backlogBtn:SetOnClickLuaCallback(function ( )
        onShowBacklog();
    end)


    --设置按钮 
    --local settingBtn=self.transform:Find("Btn_Setting"):GetComponent("JButton");
    --settingBtn:SetOnClickLuaCallback(function ( )
    --    onSetting();
    --end)

    self.moveTr.localPosition=Vector3(0, -300, 0);

    self:HideTalkBox();


    return self;    --返回自身
end


function sTalkManager:SetAuto(b)

    self.go_auto:SetActive(b);
    self.go_skip:SetActive(false);
    self.isAuto=b;
end

function sTalkManager:ShowSkip(b)
    self.go_skipBtn:SetActive(b);
end

function sTalkManager:SetSkip(b)
    self.go_skip:SetActive(b);
    self.go_auto:SetActive(false);
    self.isSkip=b;
end

function sTalkManager:StopAutoAndSkip()


    --停止快进和自动播放
    G_EventDispatcher:dispatchEvent("StopAutoAndSkip")
    self.go_auto:SetActive(false);
    self.go_skip:SetActive(false);
    self.isAuto=false;
    self.isSkip=false;
end



function sTalkManager:ShowContent(b)
    self.isShow = b;
    self.moveTr.gameObject:SetActive(b);
end

function sTalkManager:IsShow()

    
    return self.isShow;
end


function sTalkManager:MoveToHideNow()

    
    self.isShow = false;
    self.moveTr.localPosition=Vector3(0, -300, 0);

end

function sTalkManager:MoveToHideNow2()

    self.isShow = false;
    self.oldPos = self.moveTr.localPosition;
    self.moveTr.localPosition=Vector3(0, -300, 0);

end

function sTalkManager:MoveToOldNow()


    if (self.oldPos.y <= -300) then
        self.isShow = false;
    else
        self.isShow = true;
    end
    self.moveTr.localPosition = self.oldPos;

end

function sTalkManager:MoveToOldNow()
 

    if (self.oldPos.y <= -300) then
        self.isShow = false;
    else
        self.isShow = true;
    end
    self.moveTr:DOLocalMove(self.oldPos, 0.2);

end

function sTalkManager:MoveToShow()
 

    self.isShow = true;
    self.moveTr:DOLocalMove(Vector3(0, 0, 0), 0.2);

end

function sTalkManager:MoveToHide()


    self.isShow = false;
    self.oldPos = self.moveTr.localPosition;
    self.moveTr:DOLocalMove(Vector3(0, -300, 0), 0.2);

end

function sTalkManager:FullTalkText()


    if self.tw_text ~= nil then
        self.tw_text:Kill();
    end

    self.m_talk.text = self.tempTxt;
    self.IsFinish = true;
end


function sTalkManager:ClearTalk()


    if self.tw_text ~= nil then
        self.tw_text:Kill();
    end

    self.go_name:SetActive(false);
    self.m_name.text = "";
    self.m_talk.text = "";
    self.go_voice:SetActive(false);
end


function sTalkManager:AddTalk(txt,voice)


    self.IsFinish = false;

    if self.tw_text ~= nil then
        self.tw_text:Kill();
    end

    if voice=="" then
        voice=nil;
    end

    if GBIns:getUserName()~= nil then
        txt=string.gsub(txt, "{player}", GBIns:getUserName())
    end

    if isENChannel() then
        if getCurrentLan() == "Thai" then
            no_breaking_space=""
            txt =string.gsub(txt,"%s", no_breaking_space,10)
        end
    end
    

    if voice~= nil  then
        self.Voice = voice;
        self.onPlayVoice(voice);
        local pms={};
        pms.type=1;
        pms.txt=txt;
        pms.name=nil;
        pms.voice=voice;
        G_EventDispatcher:dispatchEvent("AddBacklogList",pms);
    else
        local pms={};
        pms.type=2;
        pms.txt=txt;
        pms.name=nil;
        pms.voice=nil;
        G_EventDispatcher:dispatchEvent("AddBacklogList",pms);
    end

    self.tempTxt = self.m_talk.text .. txt;
	self.tw_text = self.m_talk:DOText(self.tempTxt, 30):SetSpeedBased(true):SetEase(Ease.Linear):OnComplete(
        funcToTweenAction(
            function(  )
                self.IsFinish = true;
                self.onFinishText();
            end
    ));
end


function sTalkManager:ChangeTalk(txt,name,voice)


    self.IsFinish = false;

    if self.tw_text ~= nil then
        self.tw_text:Kill();
    end

    if GBIns:getUserName()~= nil then
        if name~= nil then
            name=string.gsub(name, "{player}", GBIns:getUserName())
        end
        txt=string.gsub(txt, "{player}", GBIns:getUserName())
    end

    if name~= nil then
        self.go_name:SetActive(true);
        if name~= nil and name~="" then
            name=string.gsub(name,"【","")
            name=string.gsub(name,"】","")
        end
        self.m_name.text = name;
    else
        self.go_name:SetActive(false);
        self.m_name.text="";
    end

    if voice=="" then
        voice=nil;
    end
    
    self.go_voice:SetActive(voice~=nil);

    if voice~= nil then
        self.Voice = voice;
        self.onPlayVoice(voice);
        local pms={};
        pms.type=1;
        pms.txt=txt;
        pms.name=name;
        pms.voice=voice;
        G_EventDispatcher:dispatchEvent("AddBacklogList",pms);
    else
        local pms={};
        pms.type=1;
        pms.txt=txt;
        pms.name=name;
        pms.voice=nil;
        G_EventDispatcher:dispatchEvent("AddBacklogList",pms);
    end
    

    self.m_talk.text = "";
    self.tempTxt = txt;
    self.tw_text = self.m_talk:DOText(self.tempTxt, 30):SetSpeedBased(true):SetEase(Ease.Linear):OnComplete(
        funcToTweenAction(
            function(  )
                self.IsFinish = true;
                self.onFinishText();
            end
    ));
    
end

function sTalkManager:PlayVoice()


    self.onPlayVoice(self.Voice);
end

function sTalkManager:HideTalkBox()

    self:MoveToHide();
end

function sTalkManager:ShowTalkBox()

    self.m_name.text = "";
    self.m_talk.text = "";
    self.go_name:SetActive(false);
    self.go_voice:SetActive(false);

    self:MoveToShow();
end

function sTalkManager:StopTalk()

    if self.tw_text ~= nil then
        self.tw_text:Kill();
    end
end

return sTalkManager;