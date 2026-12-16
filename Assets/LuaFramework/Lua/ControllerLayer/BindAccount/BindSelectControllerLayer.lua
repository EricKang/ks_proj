local BindSelectControllerLayer = {
}

BindSelectControllerLayer.__index = BindSelectControllerLayer;

local LuaResManager = require("Utils.LuaResManager");
local SDKManager = require("Utils.SDKManager")
local BindActionControllerLayer = import ".BindActionControllerLayer"
local JPAccountControllerLayer = import("ControllerLayer.TwoStageBox.JPAccountControllerLayer")


function BindSelectControllerLayer:New(parentTransform  ,onfinished ) 


    local self = {}; 
    setmetatable(self, BindSelectControllerLayer); 
    self.onfinished = onfinished;
    self.parentTransform = parentTransform
    LuaResManager:loadRes("BindSelectAccount",'BindSelectControllerLayer'  ,function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform
        
        _go.transform:SetParent(parentTransform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one

    end);

    local btn_bind = self.transform:Find("btn_bind"):GetComponent("JButton")

    btn_bind:SetOnClickLuaCallback(function ( )
        local _bindplatform = SDKManager.instance():GetDefaultJPSDKPlatForm()
        self:onBindClick(_bindplatform)
    end)

    --JP_ACCOUNTSYSTEM == "GooglePlay"
    local _platform = Util.GetRunningPlatform()

    local icon_gg = self.transform:Find("btn_bind/icon_gg")
    local icon_gc = self.transform:Find("btn_bind/icon_gc")

    icon_gg.gameObject:SetActive(_platform == "Android")
    icon_gc.gameObject:SetActive(_platform ~= "Android")

    

    local btn_yj = self.transform:Find("btn_yj"):GetComponent("JButton")
    btn_yj:SetOnClickLuaCallback(handler(self,self.onYJClick))

    local btn_sub = self.transform:Find("btn_bind_subchannel"):GetComponent("JButton")
    btn_sub:SetOnClickLuaCallback(function ()
        local _bindplatform = SDKManager.instance():GetModuleName()
        self:onBindClick(_bindplatform)
    end)

    if SDKManager.instance():isSubMarketEnable() then
        local _bindplatform = SDKManager.instance():GetModuleName()
        local sub_go = btn_sub.transform:Find(_bindplatform)
        sub_go.gameObject:SetActive(true)


        btn_sub.gameObject.transform.localPosition = Vector3(400,-6,0)
        btn_yj.gameObject.transform.localPosition = Vector3(-400,-6,0)
        btn_bind.gameObject.transform.localPosition = Vector3(0,-6,0)

    else
        btn_sub.gameObject:SetActive(false)
    end

    local btn_cancel = self.transform:Find("btn_cancel"):GetComponent("JButton")
    
    btn_cancel:SetOnClickLuaCallback(handler(self,self.onCancelClick))


    


    return self;  
end



function BindSelectControllerLayer:onYJClick()

    JPAccountControllerLayer:New(getRootPos(), function()
        SwitchToScene("LoginScene")
    end, function()
        --self.pwd_input.text = UnityEngine.PlayerPrefs.GetString("password", "");
        EventDispatcher.instance():dispatchEvent("ResetPassword") --修改密码
    end)


end


function BindSelectControllerLayer:onBindClick(_bindplatform)


    

    SDKManager.instance():LoginToPlatform(_bindplatform, function (code,rs)
        if code == 0 then
            local json_rs = json.decode(rs)
            print('rs:'..rs)
            --SDKManager.instance:getAccountBindState()
            --{"accessToken":"8174e5e3-860c-4c0a-b520-1cb3a8ff4f20","picture":"https://lh5.googleusercontent.com/-jBfCTg6Rssk/AAAAAAAAAAI/AAAAAAAAAAA/AMZuuckPCscoGacgFr7QTt6GceseFJXGgQ/s96-c/photo.jpg","create_time":1605779437,"login_id":"113685120269415857655","login_type":"google","nick_name":"Eric Kang","unid":"DGEFGUNB6ALYXB394LQCHQ638V"}
            local account = _bindplatform.."_"..json_rs.unid;

            local _account = UnityEngine.PlayerPrefs.GetString("account")

            if account == _account then
                PopBox:ShowPopID("20235")
                return;
            end

            SDKManager.instance():getAccountBindState(account,function (info)
                
                --[[


                ]]
                local userId = UnityEngine.PlayerPrefs.GetString("UserId", "")
                --本地无账号，又没有绑定
                if userId == "" and info.obj.bind == 0 then
                    
                    UnityEngine.PlayerPrefs.SetString("account",account)
                    UnityEngine.PlayerPrefs.SetString("password",account) 
                    destroy(self.gameObject);
                    self.onfinished(2)



                else
                        

                    self:Show(false)
                    BindActionControllerLayer:New({rs = json_rs ,bind = info.obj.bind , account = account } , self.parentTransform , function (rs)
                        if rs == 1 then
                            
                            destroy(self.gameObject);
                            self.onfinished(1)
                        else
                            self:Show(true)
                        end
                        
                    end)
                end
                print ('info obj bind:'..info.obj.bind)
                --[[if info.obj.bind == 0 then

                else
                    
                end]]
            end)
        
        else
            print('sdk login code:'..code)
            print('sdk login msg:'..rs)
        end
    end)


end

function BindSelectControllerLayer:Show(_bool)
    self.gameObject:SetActive(_bool)
end

function BindSelectControllerLayer:onCancelClick( )
    
    destroy(self.gameObject);
    self.onfinished()
end


return BindSelectControllerLayer