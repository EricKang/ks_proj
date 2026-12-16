local AsyncUI = require("Utils.AsyncUI")
local PopBoxLayer = {
    isInited = false
}

PopBoxLayer.__index = PopBoxLayer

local LuaResManager = require("Utils.LuaResManager")
local MsgboxDic = require("Config.MsgboxDic")
local ServerErrorConfig = import("Config.ServerErrorConfig")

PopBox = nil

function PopBoxLayer.instance()
    if PopBoxLayer.__instance == nil then
        PopBoxLayer.__instance = PopBoxLayer:New(GameObject.Find("GB/GBCVS").transform, nil)
        PopBox = PopBoxLayer.__instance
    end

    return PopBoxLayer.__instance
end

function PopBoxLayer:New(parentTransform, onfinished, onloadcomplete)
    local self = {}
    setmetatable(self, PopBoxLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self._uiClass = PopBoxLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.PopBoxLayer", AsyncUI.pack(parentTransform, onfinished), onloadcomplete)
end

function PopBoxLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/PopBox"
    }, oncomplete)
end

function PopBoxLayer:afterpreload(parentTransform, onfinished)
    if self.isInited then
        return
    end
    self.isInited = true



    self.onfinished = onfinished

    LuaResManager:loadRes(
        "TwoStage",
        "PopBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
    )

    self.anim = self.transform:GetComponent("Animation")
    self.anim.clip.legacy = true

    self.tex_t = Util.FindChild(self.transform, "t"):GetComponent("Text")
    self.gameObject:SetActive(false)

    self.co = nil

    return self

end

--显示弹出字体
function PopBoxLayer:ShowPopIDAddTex(msgId, _str)
    local msg = MsgboxDic.instance():getItemCfgWithId(msgId)
    local str = string.gsub(msg.text, "{0}", _str)
    self:ShowPopTex(str)
end

function PopBoxLayer:ShowPopBathIDAddTex(msgId, _str,_str1)
    local msg = MsgboxDic.instance():getItemCfgWithId(msgId)
    local str = string.gsub(msg.text, "{0}", _str)
    local str1 = string.gsub(str,"{1}",_str1)
    self:ShowPopTex(str1)
end

function PopBoxLayer:ShowPopID(msgId)
    local msg = MsgboxDic.instance():getItemCfgWithId(msgId)
    if msg == nil then
        return
    end
    self:ShowPopTex(msg.text)
end

function PopBoxLayer:ShowPopServerErrorId(_id)
    local error = ServerErrorConfig.instance():getCfgById(_id)
    if error and not string.IsNullOrEmpty(error.desc) then
        self:ShowPopTex(error.desc)
    else
        local str = "".._id
        self:ShowPopTex(str)
    end
end

function PopBoxLayer:ShowPopTex(_str)
    self.gameObject:SetActive(true)
    self.tex_t.text = _str
    self.anim:Play()

    if self.co ~= nil then
        coroutine.stop(self.co)
        self.co = nil
    end
    --延时2秒执行
    self.co =coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.wait(1) then return end
            self.gameObject:SetActive(false)
            self.co = nil
        end, true, false), self.transform
    )
end


AsyncUI.install(PopBoxLayer, "ControllerLayer.TwoStageBox.PopBoxLayer", 3, true)
return PopBoxLayer
