local LawKrBox = {}

LawKrBox.__index = LawKrBox

local LuaResManager = require("Utils.LuaResManager")
local SDKManager = require("Utils.SDKManager")

function LawKrBox:New(tr)
    local self = {}
    setmetatable(self, LawKrBox)

    self.transform=tr;
    self.gameObject=tr.gameObject;

    

    --self.tex_info = self.transform:Find(""):GetComponent("Text")

    local btnClose=self.transform:Find("btnClose"):GetComponent("JButton");
    btnClose:SetOnClickLuaCallback(
        function()
            self:OnClickHideInfo()
        end
    )

    self.confirmCover=self.transform:Find("confirm/lock").gameObject;
    self.confirmCover:SetActive(true);
    self.btnConfirm=self.transform:Find("confirm"):GetComponent("JButton");
    self.btnConfirm.enabled=false;
    self.btnConfirm:SetOnClickLuaCallback(
        function()
            self:CheckCanFinish()
        end
    )

    local btnInfo1=self.transform:Find("btnInfo1"):GetComponent("JButton");
    btnInfo1:SetOnClickLuaCallback(
        function()
            SDKManager:openUrlWebview("https://game.biligame.kr/sdk/terms/")
        end
    )

    local btnInfo2=self.transform:Find("btnInfo2"):GetComponent("JButton");
    btnInfo2:SetOnClickLuaCallback(
        function()
            SDKManager:openUrlWebview("https://game.biligame.kr/sdk/privacypolicy/")
        end
    )

    local btnInfo3=self.transform:Find("btnInfo3"):GetComponent("JButton");
    btnInfo3:SetOnClickLuaCallback(
        function()
            SDKManager:openUrlWebview("https://game.biligame.kr/sdk/privacypolicy2/")
        end
    )

    local btnSelect1=self.transform:Find("Toggle1"):GetComponent("JButton");
    btnSelect1:SetOnClickLuaCallback(
        function()
            self.isSelect1=not self.isSelect1;
            self.go_select1:SetActive(self.isSelect1);
            self:CheckCanClickConfirm();
        end
    )


    self.isSelect1=false;
    self.go_select1=self.transform:Find("Toggle1/Background/Checkmark").gameObject;
    self.go_select1:SetActive(false);
    local btnSelect1=self.transform:Find("Toggle1"):GetComponent("JButton");
    btnSelect1:SetOnClickLuaCallback(
        function()
            self.isSelect1=not self.isSelect1;
            self.go_select1:SetActive(self.isSelect1);
            self:CheckCanClickConfirm();
        end
    )

    
    self.isSelect2=false;
    self.go_select2=self.transform:Find("Toggle2/Background/Checkmark").gameObject;
    self.go_select2:SetActive(false);
    local btnSelect2=self.transform:Find("Toggle2"):GetComponent("JButton");
    btnSelect2:SetOnClickLuaCallback(
        function()
            self.isSelect2=not self.isSelect2;
            self.go_select2:SetActive(self.isSelect2);
            self:CheckCanClickConfirm();
        end
    )

    self.tw_tishi=nil;
    self.tw_tishi2=nil;
    self.cgTishi=self.transform:Find("tishi"):GetComponent("Image");
    self.popTxt=self.transform:Find("tishi/tex"):GetComponent("Text");
    self.cgTishi.color=Color(1,1,1,0);
    self.popTxt.color=Color(1,1,1,0);
    self.isSelect3=false;
    self.go_select3=self.transform:Find("Toggle3/Background/Checkmark").gameObject;
    self.go_select3:SetActive(false);
    local btnSelect3=self.transform:Find("Toggle3"):GetComponent("JButton");
    btnSelect3:SetOnClickLuaCallback(
        function()
            self.isSelect3=not self.isSelect3;
            self.go_select3:SetActive(self.isSelect3);

            if self.isSelect3 then
                --一个动效
                self:PopTime();
                SDKManager:setNightLocalNotificationEnable(1) --设置夜间本地推送是否可用
            else
                if self.tw_tishi~= nil then
                    self.tw_tishi:Kill();
                end
                if self.tw_tishi2~= nil then
                    self.tw_tishi2:Kill();
                end
                if self.tw_tishi3~= nil then
                    self.tw_tishi3:Kill();
                end
                if self.tw_tishi4~= nil then
                    self.tw_tishi4:Kill();
                end
                self.cgTishi.color=Color(1,1,1,0);
                self.popTxt.color=Color(1,1,1,0);
                SDKManager:setNightLocalNotificationEnable(0) --设置夜间本地推送是否可用
            end
        end
    )

    self.isSelect4=false;
    self.go_select4=self.transform:Find("Toggle4/Background/Checkmark").gameObject;
    self.go_select4:SetActive(false);
    local btnSelect4=self.transform:Find("Toggle4"):GetComponent("JButton");
    btnSelect4:SetOnClickLuaCallback(
        function()
            self.isSelect4=not self.isSelect4;
            self.go_select4:SetActive(self.isSelect4);
            self:CheckCanClickConfirm();
        end
    )

    
    local btnConfirmAll=self.transform:Find("confirmAll"):GetComponent("JButton");
    btnConfirmAll:SetOnClickLuaCallback(
        function()
            btnInfo1.enabled=false;
            btnInfo2.enabled=false;
            btnInfo3.enabled=false;
            btnSelect1.enabled=false;
            btnSelect2.enabled=false;
            btnSelect3.enabled=false;
            btnSelect4.enabled=false;
            self.btnConfirm.enabled=false;
            btnConfirmAll.enabled=false;
            btnClose.enabled=false;

            self:PopTime();
            self.isSelect1=true;
            self.go_select1:SetActive(true);
            self.isSelect2=true;
            self.go_select2:SetActive(true);
            self.isSelect3=true;
            self.go_select3:SetActive(true);
            self.isSelect4=true;
            self.go_select4:SetActive(true);
            self:CheckCanClickConfirm();

            self.transform:DOScaleZ(1, 0):SetDelay(2):OnComplete(
                funcToTweenAction(
                    function()
                        self:Show(false);
                        self.onfinish();
                    end
                ))
            
        end
    )

    self.gameObject:SetActive(false)

    return self
end

function LawKrBox:PopTime()
    local timeStr=os.date("%Y-%m-%d",os.time())
    self.popTxt.text="[bilibili] "..timeStr.." 야간 광고성 푸시 수신에 동의하였습니다."
    if self.tw_tishi~= nil then
        self.tw_tishi:Kill();
    end
    if self.tw_tishi2~= nil then
        self.tw_tishi2:Kill();
    end
    if self.tw_tishi3~= nil then
        self.tw_tishi3:Kill();
    end
    if self.tw_tishi4~= nil then
        self.tw_tishi4:Kill();
    end
    self.cgTishi.color=Color(1,1,1,0);
    self.popTxt.color=Color(1,1,1,0);
    self.tw_tishi=self.cgTishi:DOFade(1,0.3);
    self.tw_tishi2=self.cgTishi:DOFade(0,0.3):SetDelay(1.7);
    
    self.tw_tishi3=self.popTxt:DOFade(1,0.3);
    self.tw_tishi4=self.popTxt:DOFade(0,0.3):SetDelay(1.7);
end

function LawKrBox:CheckCanClickConfirm()

    if self.isSelect1 and self.isSelect2  and self.isSelect4 then
        self.confirmCover:SetActive(false);
        self.btnConfirm.enabled=true;
    else
        self.confirmCover:SetActive(true);
        self.btnConfirm.enabled=false;
    end

end

function LawKrBox:CheckCanFinish()


    self:Show(false);
    self.onfinish();

end

function LawKrBox:SetOnFinishClick(onfinished,onClose)
    self.onfinish = onfinished
    self.onClose = onClose
end

function LawKrBox:OnClickHideInfo()
    self:Show(false);
    self.onClose();
end

function LawKrBox:Show(b)
    self.gameObject:SetActive(b)
    if b then
        --返回键注册
        DD:AddBackBtn(function (  )
            self:OnClickHideInfo();
        end);
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end

end

return LawKrBox
