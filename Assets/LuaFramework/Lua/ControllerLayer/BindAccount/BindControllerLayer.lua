local BindControllerLayer = {
}

BindControllerLayer.__index = BindControllerLayer;

local LuaResManager = require("Utils.LuaResManager");
local BindSelectControllerLayer = import(".BindSelectControllerLayer")

function BindControllerLayer:New(parentTransform  ,onfinished ) 


    local self = {}; 
    setmetatable(self, BindControllerLayer); 
    self.onfinished = onfinished;
    self.parentTransform = parentTransform
    LuaResManager:loadRes("BindAccount",'BindControllerLayer'  ,function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform
        
        _go.transform:SetParent(parentTransform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one

    end);

    local btn_bind = self.transform:Find("btn_bind"):GetComponent("JButton")

    btn_bind:SetOnClickLuaCallback(handler(self,self.onBindClick))
    --[[
    local btn_bind = self.transform:Find("btn_bind"):GetComponent("JButton")

    btn_bind:SetOnClickLuaCallback(handler(self,self.onBindClick))
    ]]

    local btn_cancel = self.transform:Find("btn_cancel"):GetComponent("JButton")
    
    btn_cancel:SetOnClickLuaCallback(handler(self,self.onCancelClick))


    return self;  
end

function BindControllerLayer:onBindClick( )


    local _account = UnityEngine.PlayerPrefs.GetString("account")

    self.gameObject:SetActive(false)
    

    BindSelectControllerLayer:New(self.parentTransform,function (rs)


    	self.gameObject:SetActive(true)
    	
        if rs == 1 or rs == 2 then
            
            destroy(self.gameObject);
            self.onfinished(rs)
        end
    end)
end

function BindControllerLayer:onCancelClick( )
    
    destroy(self.gameObject);
    self.onfinished()
end


return BindControllerLayer