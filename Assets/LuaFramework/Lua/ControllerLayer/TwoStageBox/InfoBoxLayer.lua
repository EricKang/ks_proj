local InfoBoxLayer = {
    isInited = false
}

InfoBoxLayer.__index = InfoBoxLayer

local LuaResManager = require("Utils.LuaResManager")
local ItemDic = require "Config.ItemDic"
local GBLua = require("Entity.GBLua")
InfoBox = nil

function InfoBoxLayer.instance()
    if InfoBoxLayer.__instance == nil then
        InfoBoxLayer.__instance = InfoBoxLayer:New(GameObject.Find("GB/GBCVS").transform)
        InfoBox = InfoBoxLayer.__instance
    end

    return InfoBoxLayer.__instance
end

function InfoBoxLayer:New(parentTransform)
    local self = {}
    setmetatable(self, InfoBoxLayer)

    LuaResManager:loadRes(
        "TwoStage",
        "InfoBox",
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

    local tr = self.transform
    local small = tr:Find("small")
    self.content = Util.FindChild(small, "Text"):GetComponent("Text")
    self.smallImg1 = small:Find("bg"):GetComponent("Image")
    self.smallImg2 = small:Find("bg/bg"):GetComponent("Image")

    self.name = tr:Find("big/content/title"):GetComponent("Text")
    self.info = tr:Find("big/content/info"):GetComponent("Text")
    self.expireTime = tr:Find("big/content/expireTime"):GetComponent("Text")
    self.num = tr:Find("big/content/num"):GetComponent("Text")
    self.icon = tr:Find("big/content/img"):GetComponent("Image")
    self.CloseBtn = tr:Find("big/white"):GetComponent("JButton")
    self.CloseBtn:SetOnClickLuaCallback(
        function()
            self:OnCloseBtnClick()
        end
    )

    self.Small = tr:Find("small").gameObject
    self.Big = tr:Find("big").gameObject

    self:Show(false)

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    return self
end

function InfoBoxLayer:ShowContent(_tex, _pos)
    self:Show(true)
    self.Small:SetActive(true)
    self.Big:SetActive(false)

    self.content.text = _tex
    self.content.color = Color(255, 255, 255, 0)
    self.smallImg1.color = Color(255, 255, 255, 0)
    self.smallImg2.color = Color(255, 255, 255, 0)

    self.Small.transform.position = _pos
    local localPosition = self.Small.transform.localPosition
    local x = localPosition.x
    if x < -440 then
        x = -440
    elseif x > 440 then
        x = 440
    end

    self.Small.transform.localPosition = Vector3(x, localPosition.y, 0)

    coroutine.start(
        function()
            coroutine.step(1)
            self.content.color = Color(255, 255, 255, 255)
            self.smallImg1.color = Color(255, 255, 255, 255)
            self.smallImg2.color = Color(255, 255, 255, 255)
            self.Small:SetActive(false)
            self.Small:SetActive(true)
        end
    )
end

function InfoBoxLayer:ShowContentBig(_ItemID)
    if _ItemID == 0 then
        return
    end

    self.ItemID = _ItemID

    self:Show(true)
    self.Small:SetActive(false)
    self.Big:SetActive(true)
    -- enableUICameraBlur(true)

    local itemJo = ItemDic.instance():getItemCfgWithId(_ItemID)
    self.name.text = itemJo.name
    if isENChannel() then
        if getCurrentLan() == "Thai" then
            no_breaking_space=""
            itemJo.desc =string.gsub(itemJo.desc,"%s", no_breaking_space,10)
        end
    end
    self.info.text = itemJo.desc

    self.icon.sprite = DD.SkillAtlas[itemJo.icon]

    if _ItemID == 16 then
        self.num.gameObject:SetActive(false)
    else
        self.num.gameObject:SetActive(true)
        local itemCount = GBIns:getItemCountById(_ItemID)

        if itemCount == nil then
            self.num.text = GetUITransTex(10024) .. " 0"
        else
            self.num.text = GetUITransTex(10024) .. " " .. itemCount
        end
    end

    local time = GBIns:GetItemExpireDate(_ItemID)
    if time ~= nil then
        self.expireTime.gameObject:SetActive(true)
        self.expireTime.text = string.format(GetUITransTex(10669), timeStampToHourMin(time))
    else
        self.expireTime.text = ""
        self.expireTime.gameObject:SetActive(false)
    end
end

--点击获取
function InfoBoxLayer:OnCloseBtnClick()
    --删除一个返回键
    if DD ~= nil then
        DD:DelOneBackBtn()
    end

    self:Hide()
end

function InfoBoxLayer:Hide()
    self:Show(false)
end

function InfoBoxLayer:Show(b)
    self.gameObject:SetActive(b)
    if b == false then
        -- enableUICameraBlur(false)
    else
        --返回键注册
        DD:AddBackBtn(
            function()
                self:OnCloseBtnClick()
            end
        )
    end
end

function InfoBoxLayer:onUpdate()
    if UnityEngine.Input.GetMouseButtonDown(0) and not self.Big.activeSelf then
        self:OnCloseBtnClick()
        return
    end
end

return InfoBoxLayer
