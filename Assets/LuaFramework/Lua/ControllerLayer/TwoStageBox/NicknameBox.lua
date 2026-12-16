local AsyncUI = require("Utils.AsyncUI")
local NicknameBox = {
    
}

NicknameBox.__index = NicknameBox

local LuaResManager = require("Utils.LuaResManager")
local NicknameConfig= require("Config.NicknameConfig")
local SDKManager = require("Utils.SDKManager")

function NicknameBox:New(parentTransform, onfinished, type, TeamIndex, onloadcomplete)
    local self = {}
    setmetatable(self, NicknameBox)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.type = type
    self.TeamIndex = TeamIndex
    self._uiClass = NicknameBox
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.NicknameBox", AsyncUI.pack(parentTransform, onfinished, type, TeamIndex), onloadcomplete)
end

function NicknameBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/NicknameBox"
    }, oncomplete)
end

function NicknameBox:afterpreload(parentTransform, onfinished, type, TeamIndex)



     
    DD.CanClickBackBtn=false;
    LuaResManager:loadRes(
        "TwoStage",
        "NicknameBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
    )
    self.type=type;
    self.inputName= self.transform:Find("id"):GetComponent("InputField")
    self.rect_t= self.transform:Find("id/Text"):GetComponent("RectTransform")
    -- self.inputName.text=NicknameConfig.instance():getRandomNickName();

    self.inputNull= self.transform:Find("id/Placeholder"):GetComponent("Text")

    self.TeamIndex=TeamIndex;

    --点击随机
    self.rndNameBtn = self.transform:Find("random"):GetComponent("JButton");
    self.rndNameBtn:SetOnClickLuaCallback(AsyncUI.action(function ()
        self.inputName.text=NicknameConfig.instance():getRandomNickName();
    end, true, false));

    self.onfinished=onfinished;

    --点击确认
    self.confirmbtn = self.transform:Find("ConfirmBtn"):GetComponent("JButton");
    self.confirmbtn:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnClickNickName();
        
    end, true, false));

    self.closebtn = self.transform:Find("click"):GetComponent("JButton");
    self.closebtn:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:Finish("")
    end, true, false));
    self.closebtn.gameObject:SetActive(false); 

    --不需要随即名
    if  self.type==2 then
        self.inputNull.text=GetUITransTex(11072)
        self.inputName.characterLimit=6
        self.inputName.text=""
        self.rndNameBtn.gameObject:SetActive(false);
        self.closebtn.gameObject:SetActive(true);
    else
        self.inputNull.text=GetUITransTex(10114)
        self.inputName.characterLimit=8
    end

    --日服不需要随机起名
    if isJPChannel() then
        self.rndNameBtn.gameObject:SetActive(false);
        self.inputName.text = ""
    end

    if isENChannel() then
        if getCurrentLan() == "Thai" then
            self.rect_t.sizeDelta = Vector2(self.rect_t.sizeDelta.x,40)
        end
    end


    return self

end

function NicknameBox:OnClickNickName()
    local txt = string.trim(self.inputName.text)
    if string.IsNullOrEmpty(txt) then
        PopBox:ShowPopID(20014);
        return
    end

    --玩家名
    if self.type==1 then
        GBIns:resetNickName(txt,AsyncUI.action(function ( )
            --CHECK POINT 73
            SDKManager.instance():TrackEvent({event = "gameevent_73"})
            self:Finish(txt);
            
        end, true, false),AsyncUI.action(function (msg)
            --[[if msg == nil then
                msg = "Nictname Error"
            end
            PopBox:ShowPopTex(msg);]]

            --临时方案
            -- if msg== 20027 then
            --     self:Finish(txt);
            --     GBIns.nickname=txt;
            -- else
            --     --CHECK POINT 74
            -- end
            SDKManager.instance():TrackEvent({event = "gameevent_74"})
        end, true, false))
    elseif self.type==2 then
    --队伍名
        GBIns:saveTeamName(txt,self.TeamIndex,AsyncUI.action(function ( )
            --CHECK POINT 73
            self:Finish(txt);
            
        end, true, false),AsyncUI.action(function (msg)

        end, true, false))

    end
end



function NicknameBox:Finish(txt)
    DD.CanClickBackBtn=true;
    self.onfinished(txt);
    destroy( self.gameObject)
end


AsyncUI.install(NicknameBox, "ControllerLayer.TwoStageBox.NicknameBox", 5, true)
return NicknameBox
