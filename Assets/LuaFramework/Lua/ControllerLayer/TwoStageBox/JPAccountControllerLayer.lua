local JPAccountControllerLayer = {}

JPAccountControllerLayer.__index = JPAccountControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local GBLua = import("Entity.GBLua")
local SDKManager = require("Utils.SDKManager")

function JPAccountControllerLayer:New(parent, onInheritEnd, onResetEnd)
    local self = {}
    setmetatable(self, JPAccountControllerLayer)

    LuaResManager:loadRes(
        "TwoStage",
        "JPAccountController",
        function(prefab)
            local go = newObject(prefab)
            self.gameObject = go
            self.transform = go.transform
            go.transform:SetParent(parent)
            go.transform.localScale = Vector3.one
            go.transform.localPosition = Vector3(0, 0, 0)
        end
    )

    self.onInheritEnd = onInheritEnd
    self.onResetEnd = onResetEnd

    local tr = self.transform

    local trHome = tr:Find("Home")
    self.goHome = trHome.gameObject
    self.goHome:SetActive(true)
    local btnBack = trHome:Find("backBtn"):GetComponent("JButton")
    btnBack:SetOnClickLuaCallback(handler(self, self.closeMe))
    local btnDevice = trHome:Find("SwitchDeviceBtn"):GetComponent("JButton")
    btnDevice:SetOnClickLuaCallback(handler(self, self.openDevicePage))
    local btnInherit = trHome:Find("InheritBtn"):GetComponent("JButton")
    btnInherit:SetOnClickLuaCallback(handler(self, self.openInheritPage))

    --更换设备
    local trDevice = tr:Find("Device")
    self.goDevice = trDevice.gameObject
    self.goDevice:SetActive(false)
    local btnDeviceBack = trDevice:Find("backBtn"):GetComponent("JButton")
    btnDeviceBack:SetOnClickLuaCallback(handler(self, self.closeSubpage))
    self.pwdInput = trDevice:Find("pwdInput"):GetComponent("InputField")
    self.pwdConfirmInput = trDevice:Find("pwdConfirmInput"):GetComponent("InputField")
    AddInputFieldEndEditHandler(self.pwdConfirmInput.gameObject, handler(self, self.verifyPassward))
    local btnDeviceConfirm = trDevice:Find("confirmBtn"):GetComponent("JButton")
    btnDeviceConfirm:SetOnClickLuaCallback(handler(self, self.onDeviceConfirm))
    self.btnDeviceConfirm = btnDeviceConfirm
    local trDeviceSuc = tr:Find("DeviceSuccess")
    self.goDeviceSuc = trDeviceSuc.gameObject
    self.goDeviceSuc:SetActive(false)
    local btnDeviceSucBack = trDeviceSuc:Find("backBtn"):GetComponent("JButton")
    btnDeviceSucBack:SetOnClickLuaCallback(handler(self, self.closeDeviceSuc))

    --继承数据
    local trInherit = tr:Find("Inherit")
    self.goInherit = trInherit.gameObject
    self.goInherit:SetActive(false)
    local btnInheritBack = trInherit:Find("backBtn"):GetComponent("JButton")
    btnInheritBack:SetOnClickLuaCallback(handler(self, self.closeSubpage))
    self.accountInput = trInherit:Find("accountInput"):GetComponent("InputField")
    self.pwdInput2 = trInherit:Find("pwdInput"):GetComponent("InputField")
    local btnInheritCon = trInherit:Find("confirmBtn"):GetComponent("JButton")
    btnInheritCon:SetOnClickLuaCallback(function(  )
        self:ShowInherCon(true)
    end)
    local trInherCon = tr:Find("InheritConfirm")
    self.goInherCon = trInherCon.gameObject
    local btnInherConBack = trInherCon:Find("backBtn"):GetComponent("JButton")
    btnInherConBack:SetOnClickLuaCallback(function(  )
        self:ShowInherCon(false)
    end)
    local btnInherConBack2 = trInherCon:Find("cancelBtn"):GetComponent("JButton")
    btnInherConBack2:SetOnClickLuaCallback(function(  )
        self:ShowInherCon(false)
    end)
    local btnInheritConfirm = trInherCon:Find("confirmBtn"):GetComponent("JButton")
    btnInheritConfirm:SetOnClickLuaCallback(handler(self,self.onInheritConfirm))

    --self.gameObject:SetActive(false)

    --返回键注册
    DD:AddBackBtn(function (  )
        self:closeMe();
    end);

    return self
end

function JPAccountControllerLayer:Show(b)
    self.gameObject:SetActive(b)
end

function JPAccountControllerLayer:closeMe()
    --删除一个返回键
    DD:DelOneBackBtn()
    destroy(self.gameObject)
end

function JPAccountControllerLayer:refreshDevicePage()
    if GetJPSwitchCodeFlag() == 0 then
        self.btnDeviceConfirm.gameObject:SetActive(true)
        self.pwdInput.text = ""
        self.pwdConfirmInput.text = ""
        self.pwdInput.textComponent.color = Color.black
        self.pwdConfirmInput.textComponent.color = Color.black
    else
        self.btnDeviceConfirm.gameObject:SetActive(false)
        self.pwdInput.text = UnityEngine.PlayerPrefs.GetString("password")
        self.pwdConfirmInput.text = UnityEngine.PlayerPrefs.GetString("password")
        self.pwdInput.textComponent.color = Color.black
        self.pwdConfirmInput.textComponent.color = Color.black
        self.pwdInput.interactable = false
        self.pwdConfirmInput.interactable = false
    end
end

function JPAccountControllerLayer:openDevicePage()
    
    --local account = UnityEngine.PlayerPrefs.GetString("password", "");

    --if string.find(account, JP_ACCOUNTSYSTEM) == 1 then
    if SDKManager.instance():isAccountBind() then

        PopBox:ShowPopID("20236")
    else
        
        self.goHome:SetActive(false)
        self.goDevice:SetActive(true)
        self.goInherit:SetActive(false)
        self:refreshDevicePage()
    end
end

function JPAccountControllerLayer:verifyPassward(pwd2)
    local pwd = self.pwdInput.text
    -- local pwd2 = self.pwdConfirmInput.text
    if pwd == pwd2 then
        -- luaIdePrintWarn("set device password success")
        self._pwdConsistency = true
        self.pwdInput.textComponent.color = Color.black
        self.pwdConfirmInput.textComponent.color = Color.black
    else
        -- luaIdePrintWarn("set device password faild:Password inconsistency")
        self._pwdConsistency = false
        self.pwdInput.textComponent.color = Color.red
        self.pwdConfirmInput.textComponent.color = Color.red
    end
end

function JPAccountControllerLayer:onDeviceConfirm()
    if not self._pwdConsistency then
        PopBox:ShowPopID(20176)
        return
    end

    local pwd = self.pwdInput.text
    if string.IsNullOrEmpty(pwd) then
        PopBox:ShowPopID(20178)
        return
    end

    GBLua.Instance():JPResetPassword(
        pwd,
        function()
            -- PopBox:ShowPopTex("引继码设置成功")
            self.goDeviceSuc:SetActive(true)
            self:refreshDevicePage()
            if self.onResetEnd then
                self.onResetEnd()
            end
        end,
        function()
            PopBox:ShowPopID(20179)
        end
    )
end

function JPAccountControllerLayer:openInheritPage()
    self.goHome:SetActive(false)
    self.goDevice:SetActive(false)
    self.goInherit:SetActive(true)
    self:refreshInheritPage()
end

function JPAccountControllerLayer:refreshInheritPage()
    self.accountInput.text = ""
    self.pwdInput2.text = ""
end

function JPAccountControllerLayer:onInheritConfirm()
    local pms = {}
    pms.JpId = self.accountInput.text
    pms.switchCode = self.pwdInput2.text

    if string.IsNullOrEmpty(pms.JpId) then
        PopBox:ShowPopID(20180)
        return
    end

    if string.IsNullOrEmpty(pms.switchCode) then
        PopBox:ShowPopID(20178)
        return
    end

    local onYesClick = function()
        GBLua.Instance():JPGetPasswordAccount(
            pms,
            function()
                DD:HideAllPopBox();
                PopTalkBox:ShowContentNoCancel(
                    20181,
                    function()
                        if self.onInheritEnd then
                            self.onInheritEnd()
                        end
                    end
                )
            end,
            function()
                PopBox:ShowPopID(20182)
            end
        )
    end

    local switchFlag = GetJPSwitchCodeFlag()
    if switchFlag == 0 then
        PopTalkBox:ShowContentNoCancelTex("", GetUITransTex(10481), onYesClick)
    else
        onYesClick()
    end
end

function JPAccountControllerLayer:closeSubpage()
    self.goHome:SetActive(true)
    self.goDevice:SetActive(false)
    self.goInherit:SetActive(false)
end

function JPAccountControllerLayer:closeDeviceSuc()
    self.goDeviceSuc:SetActive(false)
end

function JPAccountControllerLayer:ShowInherCon(_bool)
    self.goInherCon:SetActive(_bool) 
    self.goInherit:SetActive(not _bool)
end

return JPAccountControllerLayer
