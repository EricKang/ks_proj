local LanSelectControllerLayer = {}

LanSelectControllerLayer.__index = LanSelectControllerLayer

local LuaResManager = require("Utils.LuaResManager")

function LanSelectControllerLayer:New(parentTransform, onfinished)
    local self = {}
    setmetatable(self, LanSelectControllerLayer)

    self.onfinished = onfinished
    LuaResManager:loadRes(
        "LanSelectControllerLayer",
        "LanSelectControllerLayer",
        function(_prefab)
            local _go = newObject(_prefab)

        self.gameObject = _go
        self.transform = _go.transform
        self.transform:SetParent(parentTransform);

        self.transform.localPosition = Vector3.zero
        self.transform.localScale = Vector3.one

        self.btn_cover = self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
            function ()
                self:onCloseClick()
            end
        )
     

        local jbcn = self.transform:Find("btn_cn").gameObject:GetComponent("JButton")
        jbcn:SetOnClickLuaCallback(handler(self,self.onCnClick))

        local jben = self.transform:Find("btn_en").gameObject:GetComponent("JButton")
        jben:SetOnClickLuaCallback(handler(self,self.onEnClick))

        local jbth = self.transform:Find("btn_th").gameObject:GetComponent("JButton")
        jbth:SetOnClickLuaCallback(handler(self,self.onThClick))
             

        end)

    return self
end

function LanSelectControllerLayer:onCnClick()
    PopTalkBox:ShowContentWithName(
        10071,
        "中文",
        function (  )
            self:switchLan("Chinese")
        end
    )
end
function LanSelectControllerLayer:onEnClick()
    PopTalkBox:ShowContentWithName(
        10071,
        "English",
        function (  )
            self:switchLan("English")
        end
    )
    --self:switchLan("English")
end
function LanSelectControllerLayer:onThClick()
    PopTalkBox:ShowContentWithName(
        10071,
        "ภาษาไทย",
        function (  )
            self:switchLan("Thai")
        end
    )
    --self:switchLan("Thai")
end

function LanSelectControllerLayer:switchLan(_lan)
    print ('SELECT_LAN:'.._lan)
    UnityEngine.PlayerPrefs.SetString("SELECT_LAN",_lan)
    
    print ('SELECT_LAN end:'.._lan)
    local glan = UnityEngine.PlayerPrefs.GetString("SELECT_LAN")
    print ('GLAN:'..glan)

    --设置检测状态
    local cleandata = "CLEAN_DATA_"..UnityEngine.Application.version
    UnityEngine.PlayerPrefs.SetInt(cleandata, 0)

    UnityEngine.PlayerPrefs.GetInt(cleandata, 0)
    
    PopBox:ShowPopID(20247)
end

function LanSelectControllerLayer:onCloseClick()
    destroy(self.gameObject)
    if self.onfinished ~= nil then
        self.onfinished()
    end
end


return LanSelectControllerLayer