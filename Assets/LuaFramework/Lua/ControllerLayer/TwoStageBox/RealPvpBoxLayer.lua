local AsyncUI = require("Utils.AsyncUI")
local RealPvpBoxLayer = {
    isInited = false
}

RealPvpBoxLayer.__index = RealPvpBoxLayer;

local LuaResManager = require("Utils.LuaResManager");
local EventDispatcher = require("Common.EventDispatcher")
RealPvpBox = nil;

function RealPvpBoxLayer.instance()
    if RealPvpBoxLayer.__instance == nil then
        RealPvpBoxLayer.__instance = RealPvpBoxLayer:New(GameObject.Find("GB/GBCVS").transform,nil)
        RealPvpBox = RealPvpBoxLayer.__instance;
    end

    return RealPvpBoxLayer.__instance
end


function RealPvpBoxLayer:New(parentTransform, onfinished, onloadcomplete)
    local self = {}
    setmetatable(self, RealPvpBoxLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self._uiClass = RealPvpBoxLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.RealPvpBoxLayer", AsyncUI.pack(parentTransform, onfinished), onloadcomplete)
end

function RealPvpBoxLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/RealPvpBox"
    }, oncomplete)
end

function RealPvpBoxLayer:afterpreload(parentTransform, onfinished)
    if self.isInited then
        return
    end
    self.isInited = true



    self.onfinished = onfinished;

    LuaResManager:loadRes("TwoStage",'RealPvpBox'  ,AsyncUI.action(function ( _prefab )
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
    self.title1 = self.transform:Find("t1"):GetComponent("Text");
    self.title2 = self.transform:Find("t2"):GetComponent("Text");
    self.go_title = self.transform:Find("t").gameObject
    self.go_title1 = self.transform:Find("t1").gameObject
    self.go_title2 = self.transform:Find("t2").gameObject
    self.go_title:SetActive(false)
    self.go_title1:SetActive(false)
    self.go_title2:SetActive(false)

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
    self.go_p1_cancel=self.transform:Find("p1_cancelBtn").gameObject;
    self.go_p1_cancel:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnOneTypeCancelClick()
    end, true, false));

    self.go_line=self.transform:Find("lien").gameObject;
    self.go_line1=self.transform:Find("lien2").gameObject
    
    self.go_point1 = self.transform:Find("point1").gameObject
    self.go_point2 = self.transform:Find("point2").gameObject
    self.go_point3 = self.transform:Find("point3").gameObject
 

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

function RealPvpBoxLayer:OnConfirmClick()
    if self.ispve~=nil then
        GBIns:setInvitePvp(self.pvpid,1,
        AsyncUI.action(function(data)
            self:Show(false);
            WaitRoom:Show(false)
            GBIns.myroomid=nil
        end, true, false),
        AsyncUI.action(function()
            logError("同意pvp失败")
            self:Show(false);
        end, true, false),1
        )
    else
        GBIns:setInvitePvp(self.pvpid,1,
        AsyncUI.action(function(data)
            self:Show(false);
            WaitRoom:Show(false)
            GBIns.myroomid=nil
        end, true, false),
        AsyncUI.action(function()
            logError("同意pvp失败")
            self:Show(false);
        end, true, false),0
        )
    end

 

    
end

function RealPvpBoxLayer:OnRejectClick(  )
    GBIns:setInvitePvp(self.pvpid,2,
    AsyncUI.action(function(data)
        self:Show(false);
        WaitRoom:Show(true)
        GBIns.inviteCode=nil
    end, true, false),
    AsyncUI.action(function()
        logError("拒绝pvp失败")
        self:Show(false);
    end, true, false)
    )
end

function RealPvpBoxLayer:OnCancelClick()
   
        GBIns:closeRoom(
            self.pvpid,
            AsyncUI.action(function ()
                self:Show(false);
                WaitRoom:Show(false)
                GBIns.inviteCode=nil
            end, true, false),
            AsyncUI.action(function ()
                print("关闭失败")
            end, true, false)
        )

end
function RealPvpBoxLayer:OnOneTypeCancelClick()
    GBIns:cancelInvitePvp(self.pvpid,2,
    AsyncUI.action(function(data)
        self:Show(false);
        GBIns.inviteCode=nil
    end, true, false),
    AsyncUI.action(function()
        logError("取消pvp失败")
        self:Show(false);
    end, true, false)
    )
    --WaitRoom:Show(false)

end

function RealPvpBoxLayer:Show(b,type,data,invite_id,room_id,ispve)
    if ((not self.gameObject.activeSelf) and b) or (not b) then
        enableUICameraBlur(b)
    end

    self.ispve = ispve
    self.pveOver = pveover
    self.gameObject:SetActive(b)
    if b then
        --发起请求的人
        if type==1 then
            if data~=nil then
               if data.state==2 then--对方拒绝
                    PopBox:ShowPopID(20193);
                    self:Show(false);
                end
            end
            self.pvpid=invite_id;
            self.go_title:SetActive(true)
            self.go_title1:SetActive(false)
            self.go_title2:SetActive(false)
            self.title.text=GetUITransTex(11277);
            self.go_point1:SetActive(true)
            self.go_point2:SetActive(false)
            self.go_point3:SetActive(false)
            self.go_line:SetActive(false);
            self.go_line1:SetActive(false)
            self.go_p1_cancel:SetActive(true);
            self.go_cancel:SetActive(false)
            self.go_confirm:SetActive(false);
            self.go_reject:SetActive(false);

            
            --倒计时
            self.slider.fillAmount=1;
            self.tw_hand = self.slider:DOFillAmount(0, 15):OnComplete(
                funcToTweenAction(
                    AsyncUI.action(function()
                        self:OnOneTypeCancelClick();
                    end, true, false)
                ));

            
        end
        --接受请求的人
        if type==2 then
            if data.state==2 then--对方拒绝
                PopBox:ShowPopID(20193);
                self:Show(false);
                return
            end
        
            if data.state==0 then--对方等待

                self.pvpid=data.id;
                self.go_title:SetActive(false)
                self.go_title1:SetActive(true)
                self.go_title2:SetActive(false)
                self.title1.text=string.format( GetUITransTex(11276),data.nickname) ;
                self.go_point1:SetActive(false)
                self.go_point2:SetActive(true)
                self.go_point3:SetActive(false)
                

                self.go_line:SetActive(true);
                self.go_line1:SetActive(true)
                self.go_cancel:SetActive(true);
                self.go_confirm:SetActive(true);
                self.go_reject:SetActive(true);
                self.go_p1_cancel:SetActive(false);
    
                --倒计时
                self.slider.fillAmount=1;
                self.tw_hand = self.slider:DOFillAmount(0, 15):OnComplete(
                    funcToTweenAction(
                        AsyncUI.action(function()
                            self:OnCancelClick();
                        end, true, false)
                    ));
            end



        end

            --发起请求的人
            if type==3 then
                if data~=nil then
                   if data.state~=nil then
                        if data.state==2 then--对方拒绝
                            PopBox:ShowPopID(20193);
                            self:Show(false);
                        end
                    end
                end
                      
                self.pvpid=invite_id;
                self.go_title:SetActive(false)
                self.go_title1:SetActive(false)
                self.go_title2:SetActive(true)
                self.title2.text=string.format(GetUITransTex(11278),room_id)
                self.go_point1:SetActive(false)
                self.go_point2:SetActive(false)
                self.go_point3:SetActive(true)
    
                self.go_line:SetActive(false);
                self.go_line1:SetActive(false)
                self.go_p1_cancel:SetActive(true);
                self.go_cancel:SetActive(false)
                self.go_confirm:SetActive(false);
                self.go_reject:SetActive(false);
    
                --倒计时
                self.slider.fillAmount=1;
                self.tw_hand = self.slider:DOFillAmount(0, 15):OnComplete(
                    funcToTweenAction(
                        AsyncUI.action(function()
                            self:OnOneTypeCancelClick();
                        end, true, false)
                    ));
    
                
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



AsyncUI.install(RealPvpBoxLayer, "ControllerLayer.TwoStageBox.RealPvpBoxLayer", 3, true)
return RealPvpBoxLayer