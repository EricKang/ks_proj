local AppointmentBox = {
    
}

AppointmentBox.__index = AppointmentBox

local LuaResManager = require("Utils.LuaResManager")

function AppointmentBox:New(parentTransform, onfinished)

    local self = {}
    setmetatable(self, AppointmentBox)
     
    DD.CanClickBackBtn=false;
    LuaResManager:loadRes(
        "TwoStage",
        "AppointmentBox",
        function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end
    )

    --加载角色
    local heroTr=self.transform:Find("heroPos");
    resMgr:LoadFgHeroSelectAysn(
        "10032",
        function(go)
            -- body
            self.go_fg = go
            self.go_fg:SetActive(true)
            self.go_fg.transform:SetParent(heroTr)
            self.go_fg.transform.localScale = Vector3(1, 1, 1)
            self.go_fg.transform.localPosition = Vector3(-334, -120, 0)
        end
    )

    --点击确认
    self.confirmbtn = self.transform:Find("GetBtn"):GetComponent("JButton");
    self.confirmbtn:SetOnClickLuaCallback(function ()
        DD.CanClickBackBtn=true;
        onfinished();
        destroy( self.gameObject)
    end); 


    return self
end



return AppointmentBox
