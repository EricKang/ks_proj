local ShareBoxLayer = {
}

ShareBoxLayer.__index = ShareBoxLayer;

local LuaResManager = require("Utils.LuaResManager");
local SystemNoteConfig = import("Config.SystemNoteConfig")

function ShareBoxLayer:New(parentTransform) 
    local self = {}; 
    setmetatable(self, ShareBoxLayer); 

    LuaResManager:loadRes("TwoStage",'ShareBox'  ,function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform;
        _go.transform:SetParent(parentTransform);
        _go.transform.localScale = Vector3.one
        _go.transform.localPosition = Vector3(0,0,0)
    end);
    

    self.transform:Find("FacebookBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:OnClickHideInfo();
        local ShareURl="https://play.google.com/store/apps/details?id=com.biligamekr.kingsensegp";
        NativeCenter.Instance:ShareScreenshoot("Facebook",GetUITransTex(10846),GetUITransTex(10847),ShareURl);
    end);
    self.transform:Find("TwitterBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:OnClickHideInfo()
        local ShareURl="https://play.google.com/store/apps/details?id=com.biligamekr.kingsensegp";
        NativeCenter.Instance:ShareScreenshoot("Twitter",GetUITransTex(10846),GetUITransTex(10847),ShareURl);
    end);

    self.transform:Find("CancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:OnClickHideInfo()
    end);
    

    --返回键注册
    DD:AddBackBtn(function (  )
        self:OnClickHideInfo()
    end);

    return self;  
end



function ShareBoxLayer:OnClickHideInfo()
    --删除一个返回键
    DD:DelOneBackBtn()
    destroy( self.gameObject)
end



return ShareBoxLayer