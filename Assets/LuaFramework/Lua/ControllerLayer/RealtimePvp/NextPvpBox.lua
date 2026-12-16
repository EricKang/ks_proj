local AsyncUI = require("Utils.AsyncUI")
local NextPvpBox = {}
NextPvpBox.__index = NextPvpBox

local LuaResManager = require("Utils.LuaResManager")

function NextPvpBox:New(onloadcomplete)
    local self = {}
    setmetatable(self, NextPvpBox)

    self._uiClass = NextPvpBox
    return AsyncUI.begin(self, "ControllerLayer.RealtimePvp.NextPvpBox", AsyncUI.pack(), onloadcomplete)
end

function NextPvpBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/TwoStage/IsNextPvpBox"
    }, oncomplete)
end

function NextPvpBox:afterpreload()


    LuaResManager:loadRes(
        "TwoStage",
        "IsNextPvpBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform);
            _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one

        end, true, false)
    )

    self.cover = self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onDestroy()
        end, true, false)
      )

   
    self.tr_content = self.transform:Find("content")
    self.confirmBtn = self.tr_content:Find("GetBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onConfirmClick()
        end, true, false)
      )
    self.cancelBtn = self.tr_content:Find("cancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onDestroy()
        end, true, false)
      )

    return self

end



function NextPvpBox:onConfirmClick()
    RealPvpBox:Show(true,1,nil,GBIns.inviteCode,nil)
    self:onDestroy()
end

function NextPvpBox:onDestroy()
    destroy(self.gameObject)
end



AsyncUI.install(NextPvpBox, "ControllerLayer.RealtimePvp.NextPvpBox", 1, true)
return NextPvpBox