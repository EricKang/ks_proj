local AsyncUI = require("Utils.AsyncUI")
local ItemGetBoxLayer = {}

ItemGetBoxLayer.__index = ItemGetBoxLayer

local LuaResManager = require("Utils.LuaResManager")

local ItemSourceConfig = require "Config.ItemSourceConfig"
local ParameterDic = require "Config.Parameter"
local ItemDic = require "Config.ItemDic"

local ItemGet = import(".ItemGet.ItemGet")

function ItemGetBoxLayer:New(parentTransform, onloadcomplete)
    local self = {}
    setmetatable(self, ItemGetBoxLayer)
    self.parentTransform = parentTransform
    self._uiClass = ItemGetBoxLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.ItemGetBoxLayer", AsyncUI.pack(parentTransform), onloadcomplete)
end

function ItemGetBoxLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/ItemGetBox"
    }, oncomplete)
end

function ItemGetBoxLayer:afterpreload(parentTransform)



    LuaResManager:loadRes(
        "TwoStage",
        "ItemGetBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parentTransform)
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
    )

    self.title = Util.FindChild(self.transform, "name"):GetComponent("Text")

    self.info = Util.FindChild(self.transform, "info"):GetComponent("Text")
    self.num = Util.FindChild(self.transform, "num"):GetComponent("Text")
    self.img = Util.FindChild(self.transform, "Icon"):GetComponent("Image")
    if self.transform:Find("content/expireTime") then
        self.expireTime = self.transform:Find("content/expireTime"):GetComponent("Text")
    end
    

    self.back = Util.FindChild(self.transform, "cancelBtn"):GetComponent("JButton")
    self.back:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnClickHideInfo()
        end, true, false)
    )
    local white =
        Util.FindChild(self.transform, "white"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnClickHideInfo()
        end, true, false)
    )

    self.scroll = Util.FindChild(self.transform, "List"):GetComponent("ScrollRect")

    self.go_tr = Util.FindChild(self.transform, "GetList")
    self.go_item = Util.FindChild(self.transform, "ItemGet").gameObject
    self.go_item:SetActive(false)
    self.gitems = {}
    for i = 1, 5 do
        self:newItemGet()
    end

    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:OnClickHideInfo()
        end, true, false)
    )

    -- self:Show(false)

    return self

end

function ItemGetBoxLayer:newItemGet()
    local _go = newObject(self.go_item)
    _go.transform:SetParent(self.go_tr)
    _go.transform.localScale = Vector3(1, 1, 1)
    _go.transform.localPosition = Vector3(0, 0, 0)
    table.insert(self.gitems, _go)
end

--显示弹出字体
--onjump: 传入bool值, 控制controllerLayer and itemgetBox 的显示
--hideJumpPms: 需要隐藏跳转按钮的位置数组, 解析规则与itemSource表相同
function ItemGetBoxLayer:RefeshInfo(_ItemId, havenum, onfinished, onAllfinished, onjump, hideJumpPms)
    return AsyncUI.run(function()
    if _ItemId == 0 then
        return
    end
    self = AsyncUI.new(ItemGetBoxLayer, GameObject.Find("GB/GBCVS").transform)

    self.onjump = onjump
    self.onfinished = onfinished
    self.onAllfinished = onAllfinished

    self.ItemId = _ItemId
    if _ItemId == 16 then
        self.num.gameObject:SetActive(false)
    else
        self.num.gameObject:SetActive(true)
        local itemCount = GBIns:getItemCountById(self.ItemId)
        if itemCount == nil then
            self.num.text = GetUITransTex(10024) .. " 0"
        else
            self.num.text = GetUITransTex(10024) .. " " .. itemCount
        end
    end

    local itemJo = ItemDic.instance():getItemCfgWithId(_ItemId)
    self.title.text = itemJo.name
    if isENChannel() then
        if getCurrentLan() == "Thai" then
            no_breaking_space=""
            itemJo.desc =string.gsub( itemJo.desc,"%s", no_breaking_space,10)
        end
    end
    self.info.text = itemJo.desc

    self.img.sprite = DD.SkillAtlas[itemJo.icon]

    for i, v in ipairs(self.gitems) do
        v.gameObject:SetActive(false)
    end

    local index = 1

    local ItemSourceDic = ItemSourceConfig.instance()

    local sourceCfgs = {}
    for k, v in pairs(ItemSourceDic.cfgs) do
        if v.itemid == tonumber(_ItemId) then
            table.insert(sourceCfgs, v)
        end
    end

    table.sort(
        sourceCfgs,
        AsyncUI.action(function(a, b)
            local aWeight = a.id
            local bWeight = b.id
            if ItemGet.checkCanJump(a) == true then
                aWeight = aWeight - 10000
            end

            if ItemGet.checkCanJump(b) == true then
                bWeight = bWeight - 10000
            end

            return aWeight < bWeight
        end, true, false)
    )

    for i = #self.gitems + 1, #sourceCfgs do
        self:newItemGet()
    end

    for k, v in pairs(sourceCfgs) do
        local item =
            ItemGet:SetItem(
            self.gitems[index].transform,
            v,
            AsyncUI.action(function(_bool)
                -- self.onfinished()
                -- if _bool == true then
                self.onjump(_bool)
                -- end
                self:Show(_bool)
                if _bool then
                    local itemCount = GBIns:getItemCountById(self.ItemId)
                    if itemCount == nil then
                        self.num.text = GetUITransTex(10024) .. " 0"
                    else
                        self.num.text = GetUITransTex(10024) .. " " .. itemCount
                    end
                end
            end, true, false),
            AsyncUI.action(function()
                self.onAllfinished()
                destroy(self.gameObject)
            end, true, false),
            AsyncUI.action(function()
                -- self.onjump(false)
            end, true, false),
            hideJumpPms
        )
        self.gitems[index]:SetActive(true)
        index = index + 1
    end

    if self.expireTime then
        local time = GBIns:GetItemExpireDate(_ItemId)
        if time ~= nil then
            self.expireTime.gameObject:SetActive(true)
            self.expireTime.text = string.format(GetUITransTex(10669), timeStampToHourMin(time))
        else
            self.expireTime.gameObject:SetActive(false)
            self.expireTime.text = ""
        end
    end

    self:Show(true)

    self.scroll.verticalScrollbar.value = 1


    end)
end

--铭文显示弹出字体
function ItemGetBoxLayer:RefeshStoneInfo(_ItemId, _Lv, _Add, havenum, jumpFunc, onfinished, onAllfinished)
    return AsyncUI.run(function()
    if _ItemId == 0 then
        return
    end
    local self = AsyncUI.new(ItemGetBoxLayer, GameObject.Find("GB/GBCVS").transform)

    self.onjump = jumpFunc
    self.onfinished = onfinished
    self.onAllfinished = onAllfinished
    self.ItemId = _ItemId
    self.Lv = _Lv
    self.Add = _Add

    local Parameter = ParameterDic.instance()
    local ItemDic = ItemDic.instance()

    self.IJO = ItemDic:getItemCfgWithId(self.ItemId)
    self.PJO = Parameter:getItemCfgWithId(self.ItemId)
    self.PJOJ = self.PJO.ParameterAttr[self.Lv]

    self.num.text = GetUITransTex(10024) .. " " .. havenum

    if self.Add == 0 then
        self.title.text = self.PJO.name
    elseif self.Add == 1 then
        self.title.text = self.PJO.name .. " +1"
    elseif self.Add == 2 then
        self.title.text = self.PJO.name .. " +2"
    end
    self.info.text = self.IJO.desc

    self.img.sprite = DD.SkillAtlas[self.PJOJ.icon]

    for i, v in ipairs(self.gitems) do
        v.gameObject:SetActive(false)
    end

    local index = 1

    local ItemSourceDic = ItemSourceConfig.instance()

    for k, v in pairs(ItemSourceDic.cfgs) do
        if v.itemid == _ItemId then
            local item =
                ItemGet:SetItem(
                self.gitems[index].transform,
                v,
                AsyncUI.action(function()
                    self.onfinished()
                end, true, false),
                AsyncUI.action(function()
                    self.onAllfinished()
                end, true, false),
                AsyncUI.action(function()
                    if self.onjump then
                        self.onjump()
                    end
                end, true, false)
            )
            self.gitems[index]:SetActive(true)
            index = index + 1
        end
    end

    self:Show(true)

    end)
end

function ItemGetBoxLayer:OnClickHideInfo()
    --删除一个返回键
    if DD ~= nil then
        DD:DelOneBackBtn()
    end
    self:Show(false)
    self.onfinished(self)
    destroy(self.gameObject)
end

function ItemGetBoxLayer:Show(b)
    self.gameObject:SetActive(b)
end


AsyncUI.install(ItemGetBoxLayer, "ControllerLayer.TwoStageBox.ItemGetBoxLayer", 2, true)
return ItemGetBoxLayer
