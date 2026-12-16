local AsyncUI = require("Utils.AsyncUI")
local BindControllerLayer = {
}

BindControllerLayer.__index = BindControllerLayer;

local LuaResManager = require("Utils.LuaResManager");
local BindSelectControllerLayer = import(".BindSelectControllerLayer")

function BindControllerLayer:New(parentTransform, onfinished, onloadcomplete)
    local self = {}
    setmetatable(self, BindControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self._uiClass = BindControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.BindAccount.BindControllerLayer", AsyncUI.pack(parentTransform, onfinished), onloadcomplete)
end

function BindControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/BindAccount/BindControllerLayer"
    }, oncomplete)
end

function BindControllerLayer:afterpreload(parentTransform, onfinished)




    self.onfinished = onfinished;
    self.parentTransform = parentTransform
    LuaResManager:loadRes("BindAccount",'BindControllerLayer'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform
        
        _go.transform:SetParent(parentTransform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one

    end, true, false));

    local btn_bind = self.transform:Find("btn_bind"):GetComponent("JButton")

    btn_bind:SetOnClickLuaCallback(handler(self,self.onBindClick))
    --[[
    local btn_bind = self.transform:Find("btn_bind"):GetComponent("JButton")

    btn_bind:SetOnClickLuaCallback(handler(self,self.onBindClick))
    ]]

    local btn_cancel = self.transform:Find("btn_cancel"):GetComponent("JButton")
    
    btn_cancel:SetOnClickLuaCallback(handler(self,self.onCancelClick))


    return self

end

function BindControllerLayer:onBindClick( )
    return AsyncUI.run(function()


    local _account = UnityEngine.PlayerPrefs.GetString("account")


    

    AsyncUI.new(BindSelectControllerLayer, self.parentTransform, AsyncUI.action(function (rs)


    	self.gameObject:SetActive(true)
    	
        if rs == 1 or rs == 2 then
            
            destroy(self.gameObject);
            self.onfinished(rs)
        end
    end, true, false))
    self.gameObject:SetActive(false)

    end)
end

function BindControllerLayer:onCancelClick( )
    
    destroy(self.gameObject);
    self.onfinished()
end



AsyncUI.install(BindControllerLayer, "ControllerLayer.BindAccount.BindControllerLayer", 3, true)
return BindControllerLayer