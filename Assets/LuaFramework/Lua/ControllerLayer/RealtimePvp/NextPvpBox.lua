local NextPvpBox = {}
NextPvpBox.__index = NextPvpBox

local LuaResManager = require("Utils.LuaResManager")

function NextPvpBox:New()
    local self = {}
    setmetatable(self,NextPvpBox)
    LuaResManager:loadRes(
        "TwoStage",
        "IsNextPvpBox",
        function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform);
            _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one

        end
    )

    self.cover = self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onDestroy()
        end
      )

   
    self.tr_content = self.transform:Find("content")
    self.confirmBtn = self.tr_content:Find("GetBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onConfirmClick()
        end
      )
    self.cancelBtn = self.tr_content:Find("cancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onDestroy()
        end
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


return PvpCreateRoomBox