local AsyncUI = require("Utils.AsyncUI")
local LanSelectControllerLayer = {}

LanSelectControllerLayer.__index = LanSelectControllerLayer

local LuaResManager = require("Utils.LuaResManager")

function LanSelectControllerLayer:New(parentTransform, onfinished, onloadcomplete)
    local self = {}
    setmetatable(self, LanSelectControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self._uiClass = LanSelectControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.LanSelectControllerLayer", AsyncUI.pack(parentTransform, onfinished), onloadcomplete)
end

function LanSelectControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/LanSelectControllerLayer/LanSelectControllerLayer"
    }, oncomplete)
end

function LanSelectControllerLayer:afterpreload(parentTransform, onfinished)



    self.onfinished = onfinished
    LuaResManager:loadRes(
        "LanSelectControllerLayer",
        "LanSelectControllerLayer",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)

        self.gameObject = _go
        self.transform = _go.transform
        self.transform:SetParent(parentTransform);

        self.transform.localPosition = Vector3.zero
        self.transform.localScale = Vector3.one

        self.btn_cover = self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function ()
                self:onCloseClick()
            end, true, false)
        )
     

        local jbcn = self.transform:Find("btn_cn").gameObject:GetComponent("JButton")
        jbcn:SetOnClickLuaCallback(handler(self,self.onCnClick))

        local jben = self.transform:Find("btn_en").gameObject:GetComponent("JButton")
        jben:SetOnClickLuaCallback(handler(self,self.onEnClick))

        local jbth = self.transform:Find("btn_th").gameObject:GetComponent("JButton")
        jbth:SetOnClickLuaCallback(handler(self,self.onThClick))
             

        end, true, false))

    return self

end

function LanSelectControllerLayer:onCnClick()
    PopTalkBox:ShowContentWithName(
        10071,
        "中文",
        AsyncUI.action(function (  )
            self:switchLan("Chinese")
        end, true, false)
    )
end
function LanSelectControllerLayer:onEnClick()
    PopTalkBox:ShowContentWithName(
        10071,
        "English",
        AsyncUI.action(function (  )
            self:switchLan("English")
        end, true, false)
    )
    --self:switchLan("English")
end
function LanSelectControllerLayer:onThClick()
    PopTalkBox:ShowContentWithName(
        10071,
        "ภาษาไทย",
        AsyncUI.action(function (  )
            self:switchLan("Thai")
        end, true, false)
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



AsyncUI.install(LanSelectControllerLayer, "ControllerLayer.LanSelectControllerLayer", 3, true)
return LanSelectControllerLayer