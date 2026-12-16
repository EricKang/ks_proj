local AsyncUI = require("Utils.AsyncUI")
local ShareBoxLayer = {
}

ShareBoxLayer.__index = ShareBoxLayer;

local LuaResManager = require("Utils.LuaResManager");
local SystemNoteConfig = import("Config.SystemNoteConfig")

function ShareBoxLayer:New(parentTransform, onloadcomplete)
    local self = {}
    setmetatable(self, ShareBoxLayer)
    self.parentTransform = parentTransform
    self._uiClass = ShareBoxLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.ShareBoxLayer", AsyncUI.pack(parentTransform), onloadcomplete)
end

function ShareBoxLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/ShareBox"
    }, oncomplete)
end

function ShareBoxLayer:afterpreload(parentTransform)



    LuaResManager:loadRes("TwoStage",'ShareBox'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform;
        _go.transform:SetParent(parentTransform);
        _go.transform.localScale = Vector3.one
        _go.transform.localPosition = Vector3(0,0,0)
    end, true, false));
    

    self.transform:Find("FacebookBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnClickHideInfo();
        local ShareURl="https://play.google.com/store/apps/details?id=com.biligamekr.kingsensegp";
        NativeCenter.Instance:ShareScreenshoot("Facebook",GetUITransTex(10846),GetUITransTex(10847),ShareURl);
    end, true, false));
    self.transform:Find("TwitterBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnClickHideInfo()
        local ShareURl="https://play.google.com/store/apps/details?id=com.biligamekr.kingsensegp";
        NativeCenter.Instance:ShareScreenshoot("Twitter",GetUITransTex(10846),GetUITransTex(10847),ShareURl);
    end, true, false));

    self.transform:Find("CancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnClickHideInfo()
    end, true, false));
    

    --返回键注册
    DD:AddBackBtn(AsyncUI.action(function (  )
        self:OnClickHideInfo()
    end, true, false));

    return self

end



function ShareBoxLayer:OnClickHideInfo()
    --删除一个返回键
    DD:DelOneBackBtn()
    destroy( self.gameObject)
end




AsyncUI.install(ShareBoxLayer, "ControllerLayer.TwoStageBox.ShareBoxLayer", 2, true)
return ShareBoxLayer