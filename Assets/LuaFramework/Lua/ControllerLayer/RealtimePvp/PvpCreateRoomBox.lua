local AsyncUI = require("Utils.AsyncUI")
local PvpCreateRoomBox = {}
PvpCreateRoomBox.__index = PvpCreateRoomBox

local LuaResManager = require("Utils.LuaResManager")

function PvpCreateRoomBox:New(transform, parent, showroom, onloadcomplete)
    local self = {}
    setmetatable(self, PvpCreateRoomBox)
    self.transform = transform
    self.parent = parent
    self.showroom = showroom
    self._uiClass = PvpCreateRoomBox
    return AsyncUI.begin(self, "ControllerLayer.RealtimePvp.PvpCreateRoomBox", AsyncUI.pack(transform, parent, showroom), onloadcomplete)
end

function PvpCreateRoomBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/TwoStage/PvpSetBox"
    }, oncomplete)
end

function PvpCreateRoomBox:afterpreload(transform, parent, showroom)


    self.transform = transform
    self.gameObject = transform.gameObject

    self.showroom =showroom
    LuaResManager:loadRes(
        "TwoStage",
        "PvpSetBox",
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
    self.go_sure_icon = self.tr_content:Find("info/Isid/sure").gameObject
    self.go_no_icon = self.tr_content:Find("info/Isid/no").gameObject
    self.go_no_icon:SetActive(true)
    self.go_sure_icon:SetActive(false)
    self.Isid = self.tr_content:Find("info/Isid"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onIsIDClick()
        end, true, false)
      )

    return self

end

function PvpCreateRoomBox:onIsIDClick()
    if self.go_sure_icon.activeSelf then
        self.go_sure_icon:SetActive(false)
    else
        self.go_sure_icon:SetActive(true)
    end
   
end

function PvpCreateRoomBox:onConfirmClick()
    
    local state = 0
    if self.go_sure_icon.activeSelf then
        state = 1
        self.showroom(state)
    else
        state = 0
        self.showroom(state)
    end
    self:onDestroy()
end

function PvpCreateRoomBox:onDestroy()
    destroy(self.gameObject)
end



AsyncUI.install(PvpCreateRoomBox, "ControllerLayer.RealtimePvp.PvpCreateRoomBox", 4, true)
return PvpCreateRoomBox