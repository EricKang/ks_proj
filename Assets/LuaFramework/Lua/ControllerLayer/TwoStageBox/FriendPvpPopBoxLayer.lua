local AsyncUI = require("Utils.AsyncUI")
local FriendPvpPopBoxLayer = {
    isInited = false
}

FriendPvpPopBoxLayer.__index = FriendPvpPopBoxLayer;

local LuaResManager = require("Utils.LuaResManager");
local EventDispatcher = require("Common.EventDispatcher")
FriendPvpPopBox = nil;

function FriendPvpPopBoxLayer.instance()
    if FriendPvpPopBoxLayer.__instance == nil then
        FriendPvpPopBoxLayer.__instance = FriendPvpPopBoxLayer:New(GameObject.Find("GB/GBCVS").transform,nil)
        FriendPvpPopBox = FriendPvpPopBoxLayer.__instance;
    end

    return FriendPvpPopBoxLayer.__instance
end


function FriendPvpPopBoxLayer:New(parentTransform, onfinished, onloadcomplete)
    local self = {}
    setmetatable(self, FriendPvpPopBoxLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self._uiClass = FriendPvpPopBoxLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.FriendPvpPopBoxLayer", AsyncUI.pack(parentTransform, onfinished), onloadcomplete)
end

function FriendPvpPopBoxLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/FriendPvpPopBox"
    }, oncomplete)
end

function FriendPvpPopBoxLayer:afterpreload(parentTransform, onfinished)
    if self.isInited then
        return
    end
    self.isInited = true



    self.onfinished = onfinished;

    LuaResManager:loadRes("TwoStage",'FriendPvpPopBox'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform;
        _go.transform:SetParent(parentTransform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one
        _go.transform.localPosition = Vector3(0,0,0)
    end, true, false));

    self.slider=self.transform:Find("Time/cover"):GetComponent("Image");
    self.title=self.transform:Find("t"):GetComponent("Text");

    self.go_confirm=self.transform:Find("confirmBtn").gameObject;
    self.go_confirm:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnConfirmClick()
    end, true, false));


    self.go_reject=self.transform:Find("rejectBtn").gameObject;
    self.go_reject:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnRejectClick()
    end, true, false));


    self.go_cancel=self.transform:Find("cancelBtn").gameObject;
    self.go_cancel:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnCancelClick()
    end, true, false));

    self.go_line=self.transform:Find("lien").gameObject;


    self.pvpid=nil;

    EventDispatcher.instance():addEvent(
        "start_pvp",
        AsyncUI.action(function(msg)
            -- body
            self:Show(false);
        end, true, false)
    );



    self.gameObject:SetActive(false)

    return self

end

function FriendPvpPopBoxLayer:OnConfirmClick(  )

    GBIns:setFriendPvpInvite(self.pvpid,1,
    AsyncUI.action(function(data)
        self:Show(false);
    end, true, false),
    AsyncUI.action(function()
        logError("同意pvp失败")
        self:Show(false);
    end, true, false)
    )

    
end

function FriendPvpPopBoxLayer:OnRejectClick(  )
    GBIns:setFriendPvpInvite(self.pvpid,2,
    AsyncUI.action(function(data)
        self:Show(false);
    end, true, false),
    AsyncUI.action(function()
        logError("拒绝pvp失败")
        self:Show(false);
    end, true, false)
    )
end

function FriendPvpPopBoxLayer:OnCancelClick(  )
    GBIns:cancelInviteFriendPvp(self.pvpid,
    AsyncUI.action(function(data)
        self:Show(false);
    end, true, false),
    AsyncUI.action(function()
        logError("取消pvp失败")
        self:Show(false);
    end, true, false)
    )
end


function FriendPvpPopBoxLayer:Show(b,type,data)
    
    if ((not self.gameObject.activeSelf) and b) or (not b) then
        enableUICameraBlur(b)
    end

    self.gameObject:SetActive(b)
    if b then
        --发起请求的人
        if type==1 then
            if data.state==2 then--对方拒绝
                PopBox:ShowPopID(20193);
                self:Show(false);
            end


            self.pvpid=data.id;
            self.title.text=GetUITransTex(10626);

            self.go_line:SetActive(false);
            self.go_cancel:SetActive(true);
            self.go_confirm:SetActive(false);
            self.go_reject:SetActive(false);

            
            --倒计时
            self.slider.fillAmount=1;
            self.tw_hand = self.slider:DOFillAmount(0, 15):OnComplete(
                funcToTweenAction(
                    AsyncUI.action(function()
                        --self:OnCancelClick(  );
                    end, true, false)
                ));

            
        end
        --接受请求的人
        if type==2 then

            if data.state==2 then--对方拒绝
                PopBox:ShowPopID(20193);
                self:Show(false);
            elseif data.state==0 then--对方等待

                self.pvpid=data.id;
                self.title.text=string.format( GetUITransTex(10627),data.nickname) ;

                self.go_line:SetActive(true);
                self.go_cancel:SetActive(false);
                self.go_confirm:SetActive(true);
                self.go_reject:SetActive(true);
    
                --倒计时
                self.slider.fillAmount=1;
                self.tw_hand = self.slider:DOFillAmount(0, 15):OnComplete(
                    funcToTweenAction(
                        AsyncUI.action(function()
                            self:OnRejectClick(  );
                        end, true, false)
                    ));
            end



        end

        --返回键注册
        DD:AddBackBtn(AsyncUI.action(function (  )
            self:OnCancelClick();
        end, true, false));
        
    else
        if self.tw_hand~=nil then
            self.tw_hand:Kill();
        end
        --删除一个返回键
        DD:DelOneBackBtn()
    end


    
end



AsyncUI.install(FriendPvpPopBoxLayer, "ControllerLayer.TwoStageBox.FriendPvpPopBoxLayer", 3, true)
return FriendPvpPopBoxLayer