local ActiveCodeBox = {}

ActiveCodeBox.__index = ActiveCodeBox

local LuaResManager = require("Utils.LuaResManager")

function ActiveCodeBox:New(onend)
    local self = {}
    setmetatable(self, ActiveCodeBox)

    self.onend = onend
    LuaResManager:loadRes(
        "TwoStage",
        "ActiveCodeBox",
        function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end
    )

    self.input = self.transform:Find("input"):GetComponent("InputField")
    self.confirmBtn = self.transform:Find("ConfirmBtn"):GetComponent("JButton")
    self.confirmBtn:SetOnClickLuaCallback(handler(self, self.onConfirm))
    self.go_ready = self.transform:Find("ready").gameObject
    self.go_ready:SetActive(false)
    self.playBtn = self.transform:Find("ready/playBtn"):GetComponent("JButton")
    self.playBtn:SetOnClickLuaCallback(handler(self, self.onPlay))
    self.backBtn = self.transform:Find("ready/backBtn"):GetComponent("JButton")
    self.backBtn:SetOnClickLuaCallback(handler(self, self.onBack))
    self.go_fail = self.transform:Find("fail").gameObject
    self.go_fail:SetActive(false)
    self.fail_backBtn = self.transform:Find("fail/backBtn"):GetComponent("JButton")
    self.fail_backBtn:SetOnClickLuaCallback(handler(self, self.onFailBack))
    self.fail_t1 = self.transform:Find("fail/t1"):GetComponent("Text")
    self.tr_tex =self.transform:Find("t")
    

    -- self.input =
    return self
end

function ActiveCodeBox:onConfirm()
    if string.trim(self.input.text) == "" then
        return
    end

    GBIns:verifyActiveCode(string.trim(self.input.text), function()
        self.go_ready:SetActive(true)
        self.go_fail:SetActive(false)
        self.tr_tex.gameObject:SetActive(false)
    end,function()
        self.go_fail:SetActive(true)
        self.go_ready:SetActive(false)
        self.tr_tex.gameObject:SetActive(false)
        local failMsg = GBIns:GetFailMsg()
        self.fail_t1.text = failMsg
        
    end)
    --NOP
end
function ActiveCodeBox:onPlay()
    if self.onend ~= nil then
        self.onend()
    end
    destroy(self.gameObject)
end
function ActiveCodeBox:onBack()
    --self.go_ready:SetActive(false)
    destroy(self.gameObject)
end
function ActiveCodeBox:onFailBack()
    self.tr_tex.gameObject:SetActive(true)
    self.go_fail:SetActive(false)
end
return ActiveCodeBox
