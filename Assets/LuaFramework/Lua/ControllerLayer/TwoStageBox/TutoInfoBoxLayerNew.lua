local AsyncUI = require("Utils.AsyncUI")

local TutoInfoBoxLayerNew = {}

TutoInfoBoxLayerNew.__index = TutoInfoBoxLayerNew

local LuaResManager = require("Utils.LuaResManager")
local PageIndicator = import("ControllerLayer.Common.PageIndicator")
local TutoGuideConfig = import("Config.TutoGuideConfig")

TutoInfoBoxNew = nil

function TutoInfoBoxLayerNew:instance()
    if TutoInfoBoxLayerNew._Intance == nil then
        TutoInfoBoxLayerNew._Intance = TutoInfoBoxLayerNew:New(GameObject.Find("GB/GBCVS").transform)
        TutoInfoBoxNew = TutoInfoBoxLayerNew._Intance
    end

    return TutoInfoBoxLayerNew._Intance
end

function TutoInfoBoxLayerNew:LoadMovieTuto(name)
    return AsyncUI.run(function()

    if self.go_movie~= nil then
        destroy(self.go_movie);
        self.go_movie = nil
    end

    --Luaframework/ab_datas/prefabs 下
    local _go = GameObject.Instantiate(AsyncUI.change("TutoMov_"..name));
    _go.transform:SetParent(self.content);
    _go.transform.localPosition = Vector3.zero
    _go.transform.localScale = Vector3.one
    _go.transform.localPosition = Vector3(0,6.5,0)
    self.go_movie=_go;
    

    end)
end

function TutoInfoBoxLayerNew:New(root, onloadcomplete)
    local self = {}
    setmetatable(self, TutoInfoBoxLayerNew)
    self.root = root
    self._uiClass = TutoInfoBoxLayerNew
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.TutoInfoBoxLayerNew", AsyncUI.pack(root), onloadcomplete)
end

function TutoInfoBoxLayerNew:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/TutoInfoBoxNew"
    }, oncomplete)
end

function TutoInfoBoxLayerNew:afterpreload(root)



    LuaResManager:loadRes(
        "TwoStage",
        "TutoInfoBoxNew",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(root)
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
    )

    self.btnCover = self.transform:Find("white"):GetComponent("JButton")
    self.btnCover:SetOnClickLuaCallback(handler(self, self.turnRight))

    self.btnClose = self.transform:Find("content/btnClose"):GetComponent("JButton")
    self.btnClose:SetOnClickLuaCallback(handler(self, self.onCloseClick))

    self.lBtn = self.transform:Find("lBtn"):GetComponent("JButton")
    self.lBtn:SetOnClickLuaCallback(handler(self, self.turnLeft))
    self.rBtn = self.transform:Find("rBtn"):GetComponent("JButton")
    self.rBtn:SetOnClickLuaCallback(handler(self, self.turnRight))
    self.sprites = {}
    self.img = self.transform:Find("content/img"):GetComponent("Image")

    local content = self.transform:Find("content")
    self.content = content
    self.indicator = PageIndicator:New(content:Find("indicator"), handler(self, self.toPage))
    self.totalNum = content:Find("total"):GetComponent("Text")
    self.curNum = content:Find("cur"):GetComponent("Text")
    self.title = content:Find("title"):GetComponent("Text")

    self.contentLabel = {}
    for i = 1, 3 do
        table.insert(self.contentLabel, content:Find("descBg/item" .. i).gameObject)
    end

    self.canClose = false
    self.contents = {}
    self.picIds = {}
    self.max = 0
    self.curIndex = 0

    self:Show(false)

    return self

end

function TutoInfoBoxLayerNew:toPage(index)
    self.curIndex = index
    self.curNum.text = formatNum(index)
    self.indicator:changeIndicator(index)

    if self.curIndex >= self.max then
        self.canClose = true
        self.btnClose.enabled = true
    end

    self:setLRBtn()
    local id = self.picIds[self.curIndex]
    if tonumber(id) == nil then
        self.img.gameObject:SetActive(false)
        self:LoadMovieTuto(id)
    else
        if self.go_movie~= nil then
            destroy(self.go_movie);
            self.go_movie = nil
        end
        self.img.gameObject:SetActive(true)
        loadSprite(self.img, "common_tutoimg_" .. id, "" .. id, "Common/TutoImg")
    end

    for k, v in pairs(self.contentLabel) do
        v.gameObject:SetActive(false)
    end

    local arr = self.contents[self.curIndex] or {}
    for k, v in pairs(arr) do
        self.contentLabel[k].gameObject:SetActive(true)
        self.contentLabel[k].transform:Find("t"):GetComponent("Text").text = v
    end
end

function TutoInfoBoxLayerNew:Show(b)
    self.gameObject:SetActive(b)
    if not b then
        table.Clear(self.picIds)
        table.Clear(self.contents)
        self.curIndex = 0
        self.max = 0
        self.canClose = false
        self.btnClose.enabled = false
    end
    enableUICameraBlur(b)
end

function TutoInfoBoxLayerNew:onCloseClick()
    if self.canClose then
        --删除一个返回键
        if self.go_movie ~= nil then
            destroy(self.go_movie)
            self.go_movie = nil
        end

        DD:DelOneBackBtn()

        self:Show(false)
        self.isMulti = false
        table.Clear(self.sprites)
        self.curIndex = 1
        if self.onend then
            local _onend = self.onend
            self.onend = nil
            _onend()
        end
    -- else
    --     self:turnRight()
    end
end

function TutoInfoBoxLayerNew:ShowMultiTutoImg(idArr, onend)
    table.Clear(self.sprites)
    self.isMulti = true
    self.onend = onend
    self.picIds = idArr
    self.max = #self.picIds

    self.curIndex = 1
    self:toPage(1)

    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:onCloseClick()
        end, true, false)
    )
end

function TutoInfoBoxLayerNew:showByCfgArr(cfg_arr, onend)
    self.cfg_arr = cfg_arr
    --self.on_arr_end = onend

    self.cfg_index = 1

    self:showByCfgArrStep(onend)
end

function TutoInfoBoxLayerNew:showByCfgArrStep(onend)
    local cfgId = self.cfg_arr[self.cfg_index]
    self:showByCfgId(
        cfgId,
        AsyncUI.action(function()
            self.cfg_index = self.cfg_index + 1
            if #self.cfg_arr < self.cfg_index then
                if onend ~= nil then
                    onend()
                end
            else
                self:showByCfgArrStep(onend)
            end
        end, true, false)
    )
end

function TutoInfoBoxLayerNew:showByCfgId(cfgId, onend)
    self:Show(true)
    self.canClose = false--UnityEngine.PlayerPrefs.GetInt("TutoCfg" .. cfgId, 0) > 0
    self.btnClose.enabled = self.canClose
    UnityEngine.PlayerPrefs.SetInt("TutoCfg" .. cfgId, 1)
    local cfg = TutoGuideConfig.instance():getCfgWithId(cfgId)
    if cfg then
        table.Clear(self.picIds)
        self.picIds = string.split(cfg.pic_id, "|")
        self.max = #self.picIds
        self.totalNum.text = "/" .. formatNum(self.max)
        self.indicator:refreshMe(self.max)

        local contentArr1 = string.split(cfg.content, "|")
        self.contents = {}
        for k, v in pairs(contentArr1) do
            local arr = string.split(v, "##")
            table.insert(self.contents, arr)
        end

        self.title.text = cfg.title

        self:ShowMultiTutoImg(self.picIds, onend)
    else
        if onend ~= nil then
            onend()
        end
    end
    -- local cfg = {
    --     id = 1,
    --     title = "测试标题",
    --     pic_id = "1|2|3",
    --     content = "content1_1#content1_2#content1_3|content2_1#content2_2#content2_3|content3_1#content3_2#content3_3"
    -- }
end

function TutoInfoBoxLayerNew:turnLeft()
    if self.curIndex == 1 then
        self.curIndex = self.max
    else
        self.curIndex = self.curIndex - 1
    end

    self:toPage(self.curIndex)
end

function TutoInfoBoxLayerNew:turnRight()
    if self.curIndex == self.max then
        self.curIndex = 1
    else
        self.curIndex = self.curIndex + 1
    end

    self:toPage(self.curIndex)
end

function TutoInfoBoxLayerNew:setLRBtn()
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


AsyncUI.install(TutoInfoBoxLayerNew, "ControllerLayer.TwoStageBox.TutoInfoBoxLayerNew", 2, true)
return TutoInfoBoxLayerNew
