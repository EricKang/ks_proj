local AsyncUI = require("Utils.AsyncUI")
local TutoInfoBoxLayer = {}

TutoInfoBoxLayer.__index = TutoInfoBoxLayer

local LuaResManager = require("Utils.LuaResManager")
local PageIndicator = import("ControllerLayer.Common.PageIndicator")
local PageView = import("ControllerLayer.Common.PageView")

TutoInfoBox = nil

function TutoInfoBoxLayer:instance()
    if TutoInfoBoxLayer._Intance == nil then
        TutoInfoBoxLayer._Intance = TutoInfoBoxLayer:New(GameObject.Find("GB/GBCVS").transform)
        TutoInfoBox = TutoInfoBoxLayer._Intance
    end

    return TutoInfoBoxLayer._Intance
end

function TutoInfoBoxLayer:New(root, onloadcomplete)
    local self = {}
    setmetatable(self, TutoInfoBoxLayer)
    self.root = root
    self._uiClass = TutoInfoBoxLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.TutoInfoBoxLayer", AsyncUI.pack(root), onloadcomplete)
end

function TutoInfoBoxLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/TutoInfoBox"
    }, oncomplete)
end

function TutoInfoBoxLayer:afterpreload(root)



    LuaResManager:loadRes(
        "TwoStage",
        "TutoInfoBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(root)
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
    )

    self.btnClose = self.transform:Find("cover"):GetComponent("JButton")
    self.btnClose:SetOnClickLuaCallback(handler(self, self.onCloseClick))
    self.lBtn = self.transform:Find("lBtn"):GetComponent("JButton")
    self.lBtn:SetOnClickLuaCallback(handler(self, self.turnLeft))
    self.rBtn = self.transform:Find("rBtn"):GetComponent("JButton")
    self.rBtn:SetOnClickLuaCallback(handler(self, self.turnRight))
    self.sprites = {}
    local content = self.transform:Find("content")
    self.img = self.transform:Find("content/img"):GetComponent("Image")
    self.totalNum = content:Find("total"):GetComponent("Text")
    self.curNum = content:Find("cur"):GetComponent("Text")

    self.indicator = PageIndicator:New(content:Find("indicator"), handler(self, self.toPage))

    self.pageView = PageView:New(content:Find("scroll"), handler(self, self.onPageChange), false, false, nil)

    self:supportMultipleScreen()

    local pageItem = content:Find("page")
    self.pageItem = pageItem.gameObject
    pageItem.gameObject:SetActive(false)

    self:Show(false)

    return self

end

function TutoInfoBoxLayer:supportMultipleScreen()
    local screenwidth = UnityEngine.Screen.width
    local screenheight = UnityEngine.Screen.height

    local pct = screenwidth / screenheight
    local org_pct = pct

    if (pct > (16.0 / 9)) then
        local width = pct * 720;
        local tmp = (width - 1280)/2.0;
        self.pageView.scrollRect.transform:GetComponent("RectTransform").sizeDelta = Vector2(width, 590)
        self.pageView:setAdpat(Vector2(135 + tmp, 570))
    end
end

function TutoInfoBoxLayer:Show(b)
    self.gameObject:SetActive(b)
    enableUICameraBlur(b)
end

function TutoInfoBoxLayer:onCloseClick()
    -- if self.curIndex >= #self.sprites then
    --删除一个返回键
    DD:DelOneBackBtn()

    self:Show(false)
    self.isMulti = false
    table.Clear(self.sprites)
    self.curIndex = 1
    if self.onend then
        self.onend()
        self.onend = nil
    end
    -- else
    --     self:turnRight()
    -- end

    self.pageView:clearAll()
end

function TutoInfoBoxLayer:ShowTutoImg(id, isauto)
    if isauto == nil then
        isauto = false
    end

    if isauto then
        local show = UnityEngine.PlayerPrefs.GetInt("TutoImg" .. id)
        if show > 0 then
            return
        end
    end

    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:onCloseClick()
        end, true, false)
    )

    self.lBtn.gameObject:SetActive(false)
    self.rBtn.gameObject:SetActive(false)

    UnityEngine.PlayerPrefs.SetInt("TutoImg" .. id, 1)
    loadSprite(self.img, "common_tutoimg_img" .. id, "img" .. id, "Common/TutoImg")
    self:Show(true)
end


function TutoInfoBoxLayer:ShowMultiTutoImg2(idArr, onend)
    table.Clear(self.sprites)
    self.isMulti = true
    self.onend = onend
    self.idArr = {}
    for i, id in pairs(idArr) do
        local spriteName = tostring(id)
        if LuaFramework.AsyncSprite.Exists("common_tutoimg_" .. id, spriteName, "Common/TutoImg") then
            table.insert(self.sprites, spriteName)
            table.insert(self.idArr, id)
        end
    end

    for k, v in pairs(self.sprites) do
        local page = newObject(self.pageItem)
        page:SetActive(true)
        loadSprite(page.transform:Find("img"):GetComponent("Image"), "common_tutoimg_" .. v, v, "Common/TutoImg")
        -- local preBtn = page.transform:Find("pre")
        -- if k == 1 then
        --     preBtn.gameObject:SetActive(false)
        -- end
        -- preBtn:GetComponent("JButton"):SetOnClickLuaCallback(function()
        --     self.pageView:toPrePage()
        -- end)

        local nextBtn = page.transform:Find("next")
        if k == #self.sprites then
            nextBtn.gameObject:SetActive(false)
        end
        -- nextBtn:GetComponent("JButton"):SetOnClickLuaCallback(function()
        --     self.pageView:toNextPage()
        -- end)

        self.pageView:addPage(page)
    end

    self.pageView:init()

    self.max = #self.idArr
    self.indicator:refreshMe(self.max)
    self.totalNum.text = "/" .. formatNum(self.max)

    self.curIndex = 1

    -- self.pageView:toPage(1)

    -- if self.sprites[1] then
    --     self.img.sprite = self.sprites[1]
    -- end

    -- self:setLRBtn()

    self:toPage(self.curIndex)

    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:onCloseClick()
        end, true, false)
    )

    self:Show(true)
end


function TutoInfoBoxLayer:ShowMultiTutoImg(idArr, onend)
    table.Clear(self.sprites)
    self.isMulti = true
    self.onend = onend
    self.idArr = {}
    for i, id in pairs(idArr) do
        local spriteName = "img" .. id
        if LuaFramework.AsyncSprite.Exists("common_tutoimg_img" .. id, spriteName, "Common/TutoImg") then
            table.insert(self.sprites, spriteName)
            table.insert(self.idArr, id)
        end
    end

    for k, v in pairs(self.sprites) do
        local page = newObject(self.pageItem)
        page:SetActive(true)
        loadSprite(page.transform:Find("img"):GetComponent("Image"), "common_tutoimg_" .. v, v, "Common/TutoImg")
        -- local preBtn = page.transform:Find("pre")
        -- if k == 1 then
        --     preBtn.gameObject:SetActive(false)
        -- end
        -- preBtn:GetComponent("JButton"):SetOnClickLuaCallback(function()
        --     self.pageView:toPrePage()
        -- end)

        local nextBtn = page.transform:Find("next")
        if k == #self.sprites then
            nextBtn.gameObject:SetActive(false)
        end
        -- nextBtn:GetComponent("JButton"):SetOnClickLuaCallback(function()
        --     self.pageView:toNextPage()
        -- end)

        self.pageView:addPage(page)
    end

    self.pageView:init()

    self.max = #self.idArr
    self.indicator:refreshMe(self.max)
    self.totalNum.text = "/" .. formatNum(self.max)

    self.curIndex = 1

    -- self.pageView:toPage(1)

    -- if self.sprites[1] then
    --     self.img.sprite = self.sprites[1]
    -- end

    -- self:setLRBtn()

    self:toPage(self.curIndex)

    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:onCloseClick()
        end, true, false)
    )

    self:Show(true)
end

function TutoInfoBoxLayer:turnLeft()
    if self.curIndex == 1 then
        self.curIndex = #self.sprites
    else
        self.curIndex = self.curIndex - 1
    end

    self:toPage(self.curIndex)
end

function TutoInfoBoxLayer:turnRight()
    if self.curIndex == self.max then
        self.curIndex = 1
    else
        self.curIndex = self.curIndex + 1
    end

    self:toPage(self.curIndex)
end

function TutoInfoBoxLayer:setLRBtn()
    local max = self.max

    if max > 1 then
        if self.curIndex == max then
            self.rBtn.gameObject:SetActive(false)
            self.lBtn.gameObject:SetActive(true)
        elseif self.curIndex == 1 then
            self.rBtn.gameObject:SetActive(true)
            self.lBtn.gameObject:SetActive(false)
        else
            self.lBtn.gameObject:SetActive(true)
            self.rBtn.gameObject:SetActive(true)
        end
    else
        self.lBtn.gameObject:SetActive(false)
        self.rBtn.gameObject:SetActive(false)
    end
end

function TutoInfoBoxLayer:toPage(index)
    self.pageView:toPage(index)
    -- self:setLRBtn()
    -- self.img.sprite = self.sprites[self.curIndex]
end

function TutoInfoBoxLayer:onPageChange(index)
    self.curIndex = index
    self.curNum.text = formatNum(index)
    self.indicator:changeIndicator(index)
end


AsyncUI.install(TutoInfoBoxLayer, "ControllerLayer.TwoStageBox.TutoInfoBoxLayer", 2, true)
return TutoInfoBoxLayer
