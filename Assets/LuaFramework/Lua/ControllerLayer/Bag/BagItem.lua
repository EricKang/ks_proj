local AsyncUI = require("Utils.AsyncUI")
local BagItem = {}

BagItem.__index = BagItem

local User = require "Entity.User"
local ItemDic = require "Config.ItemDic"
local UnitJoConfig = require "Config.UnitConfig"
local EventDispatcher = require("Common.EventDispatcher")
local ItemPress = import("ControllerLayer.Common.ItemPress")
local MultipleChoiceBox = import("ControllerLayer/TwoStageBox/MultipleChoiceBox")

function BagItem:New(transform, onClick)
    local self = {}
    setmetatable(self, BagItem)

    self.transform = transform
    self.gameObject = transform.gameObject
    self.onClick = onClick

    self:Init()

    return self
end

function BagItem:Init()
    self.Rarity = Util.FindChild(self.transform, "rarity"):GetComponent("Image")

    if self.transform:Find("content/Get") ~= nil then
        self.go_get = self.transform:Find("content/Get").gameObject
    -- self.go_get_ps = self.transform:Find("content/Get/qiandao_eff").gameObject
    -- self.go_get_ps:SetActive(false)
    end

    if Util.FindChild(self.transform, "btnHecheng") ~= nil then
        self.UseBtn = Util.FindChild(self.transform, "btnHecheng").gameObject
        self.UseBtn:GetComponent("JButton"):SetOnClickLuaCallback(
            function(_jb)
                self:OnUseBtnClick()
            end
        )
        self.tex_useBtn = Util.FindChild(self.UseBtn.transform, "t"):GetComponent("Text")
        self.UseBtn:SetActive(false);
    end

    self.InfoBtn = self.transform:GetComponent("JButton")
    self.InfoBtn:SetOnClickLuaCallback(
        function(_jb)
            self:OnInfoBtnClick()
        end
    )

    self.Icon = self.transform:Find("content/img"):GetComponent("Image")
    self.Rarity = self.transform:Find("content/rarity"):GetComponent("Image")
    self.Name = self.transform:Find("content/name"):GetComponent("Text")
    self.Count = self.transform:Find("content/num"):GetComponent("Text")

    if self.transform:Find("content/limit") ~= nil then
        self.TimeLimit = self.transform:Find("content/limit").gameObject
    end

    self.ShowGet = true
end

function BagItem:SetItem(Transform, _ItemID, refeshed, onAllfinished, onjumped)
    local self = {}
    setmetatable(self, BagItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self.refeshed = refeshed
    self.onjump = onjumped
    self.onAllfinished = onAllfinished
    self:Init()

    self:refreshItem(_ItemID)
    return self
end

function BagItem:refreshItem(_ItemID)
    self.ItemId = _ItemID

    if _ItemID == 0 then
        self.gameObject:SetActive(false)
        return
    end
    local itemCount = GBIns:getItemCountById(_ItemID)

    self.ItemJO = ItemDic.instance():getItemCfgWithId(_ItemID)

    self.Name.text = self.ItemJO.name
    self.Count.text = "X" .. itemCount
    self.ItemCount = itemCount

    self.Icon.sprite = DD.SkillAtlas[self.ItemJO.icon]
    if self.ItemJO.rarity == 0 then
        self.Rarity.gameObject:SetActive(false)
    else
        self.Rarity.gameObject:SetActive(true)
        self.Rarity.sprite = DD.SkillAtlas["Item_rarity" .. self.ItemJO.rarity]
    end

    if self.TimeLimit ~= nil then
        local time = GBIns:GetItemExpireDate(_ItemID)
        self.TimeLimit:SetActive(time ~= nil)
    end

    self:ShowGetButtom()
end

function BagItem:setUpItem(item, _ShowType, _isShowGet)
    self.ShowGet = _isShowGet
    self.ShowType = _ShowType

    self.ItemJO = ItemDic.instance():getItemCfgWithId(item.id)
    self.ItemCount = tonumber(item.count)
    self.Count.text = "x" .. item.count
    if self.Name ~= nil then
        self.Name.text = self.ItemJO.name
    end

    self.Desc = "<color=#ff0>" .. self.ItemJO.name .. ":</color>" .. self.ItemJO.desc
    self.ItemId = item.id

    self.Icon.sprite = DD.SkillAtlas[self.ItemJO.icon]
    if self.ItemJO.rarity == 0 then
        self.Rarity.gameObject:SetActive(false)
    else
        self.Rarity.gameObject:SetActive(true)
        self.Rarity.sprite = DD.SkillAtlas["Item_rarity" .. self.ItemJO.rarity]
    end

    if self.TimeLimit ~= nil then
        local time = GBIns:GetItemExpireDate(item.id)
        self.TimeLimit:SetActive(time ~= nil)
    end
end

function BagItem:ShowGetButtom()
    if self.UseBtn ~= nil then
        local itemJo = ItemDic.instance():getItemCfgWithId(self.ItemId)
        if itemJo.type == 12 then
            self.UseBtn:SetActive(true)

            if isENChannel() then
                --已经包含这个角色
                if self.ItemJO.value ~= nil then
                    if GBIns:getHeroById(self.ItemJO.value) ~= nil then
                        -- self.tex_useBtn.text = GetUITransTex(10037)
                        -- self.UseBtn:GetComponent("JButton"):SetOnClickLuaCallback(
                        --     function(_jb)
                        --         self:OnFenjieClick()
                        --     end
                        -- )
                        self.UseBtn:SetActive(false)
                    else --未包含该角色
                        self.tex_useBtn.text = GetUITransTex(10491)
                        self.UseBtn:GetComponent("JButton"):SetOnClickLuaCallback(
                            function(_jb)
                                self:OnHechengClick()
                            end
                        )
                        --[[if self.ItemCount >= UnitJoConfig.instance():getHeroCfgById(self.ItemJO.value).chips then
                            self.Count.text = "<color=#00A701FF>" .. self.ItemCount .. "</color>/" .. UnitJoConfig.instance():getHeroCfgById(self.ItemJO.value).chips
                        else
                            self.Count.text = "<color=#f00>" .. self.ItemCount .. "</color>/" .. UnitJoConfig.instance():getHeroCfgById(self.ItemJO.value).chips
                        end
                        --]]
                        self.Count.text = "X" .. self.ItemCount
                    end
                else
                    self.UseBtn:SetActive(false)
                    self.Count.text = "X" .. self.ItemCount
                end
            else
                --新版角色系统没有合成
                self.UseBtn:SetActive(false)
                self.Count.text = "X" .. self.ItemCount
            end
        elseif itemJo.type == 5 then
            self.UseBtn:SetActive(true)

            self.tex_useBtn.text = GetUITransTex(10038)
            self.UseBtn:GetComponent("JButton"):SetOnClickLuaCallback(
                function(_jb)
                    self:OnUseBtnClick()
                end
            )
        elseif tonumber(self.ItemId) == 32 then
            self.UseBtn:SetActive(true)
            self.tex_useBtn.text = GetUITransTex(10038)
            self.UseBtn:GetComponent("JButton"):SetOnClickLuaCallback(
                function()
                    CoreExchange:Show(
                        true,
                        32,
                        function()
                            self.refeshed()
                        end
                    )
                end
            )
        elseif itemJo.type == 33 then
            self.UseBtn:SetActive(true)
            self.tex_useBtn.text = GetUITransTex(10038)
            self.UseBtn:GetComponent("JButton"):SetOnClickLuaCallback(
                AsyncUI.action(function()
                    AsyncUI.new(MultipleChoiceBox, self.ItemId, function()
                            self.refeshed()
                        end)
                end, true, false)
            )
        else
            self.UseBtn:SetActive(false)
        end
    end
end

function BagItem:OnInfoBtnClick()
    local count = GBIns:getItemCountById(self.ItemId)
    ItemGetBoxD:RefeshInfo(
        self.ItemId,
        count,
        function()
            self.refeshed()
        end,
        function()
            self.onAllfinished()
        end,
        function(b)
            self.onjump(b)
        end
    )
end

function BagItem:OnUseBtnClick()
    --[[

    PopTalkBox:ShowGiftBox(5, self.ItemId, function ()
        local _items={};
        _items[tostring(self.ItemJO.id)] = {
            count = 1;
        }    
        GBIns:UseTreasureItem(_items,function (  )
            self.refeshed()
        end,function (  )

        end)
    end);
    ]]
    local item1 = ItemDic.instance():getItemCfgWithId(self.ItemJO.id)

    if #item1.Dressin > 0 then
        PopTalkBox:ShowGiftBox(
            5,
            self.ItemId,
            function()
                local _items = {}
                _items[tostring(self.ItemJO.id)] = {
                    count = 1
                }
                GBIns:UseTreasureItem(
                    _items,
                    function()
                        self.refeshed()
                    end,
                    function()
                    end
                )
            end
        )
    else
        if item1.rnd_rewid or item1.dressin ~= "" then
            --随机礼包
            table.insert(item1.Inners, {id = 2, count = 200})
            local item2 = ItemDic.instance():getItemCfgWithId(item1.Inners[1].id)

            --最大开8个
            local maxCount = self.ItemCount
            if maxCount > 10 then
                maxCount = 10
            end

            PopTalkBox:ShowFenjie1(
                GetUITransTex(10143),
                item1,
                item2,
                item1.Inners[1].count,
                maxCount,
                function(_fenjienum)
                    local _items = {}
                    _items[tostring(self.ItemJO.id)] = {
                        count = _fenjienum
                    }
                    GBIns:UseTreasureItem(
                        _items,
                        function()
                            self.refeshed()
                        end,
                        function()
                        end
                    )
                end
            )
        else
            if #item1.Inners > 1 then
                local item2 = ItemDic.instance():getItemCfgWithId(item1.Inners[1].id)
                PopTalkBox:ShowFenjie1(
                    GetUITransTex(10143),
                    item1,
                    item2,
                    item1.Inners[1].count,
                    self.ItemCount,
                    function(_fenjienum)
                        local _items = {}
                        _items[tostring(self.ItemJO.id)] = {
                            count = _fenjienum
                        }
                        GBIns:UseTreasureItem(
                            _items,
                            function()
                                self.refeshed()
                            end,
                            function()
                            end
                        )
                    end
                )
            else
                local item2 = ItemDic.instance():getItemCfgWithId(item1.Inners[1].id)
                PopTalkBox:ShowFenjie2(
                    GetUITransTex(10143),
                    item1,
                    item2,
                    item1.Inners[1].count,
                    self.ItemCount,
                    function(_fenjienum)
                        local _items = {}
                        _items[tostring(self.ItemJO.id)] = {
                            count = _fenjienum
                        }
                        GBIns:UseTreasureItem(
                            _items,
                            function()
                                self.refeshed()
                            end,
                            function()
                            end
                        )
                    end
                )
            end
        end
    end
end

function BagItem:OnFenjieClick()
    local item1 = ItemDic.instance():getItemCfgWithId(self.ItemJO.id)
    local item2 = ItemDic.instance():getItemCfgWithId(item1.Sale[1].id)

    PopTalkBox:ShowFenjie(
        GetUITransTex(10519),
        item1,
        item2,
        item1.Sale[1].count,
        self.ItemCount,
        function(_fenjienum)
            local _items = {}
            _items[tostring(self.ItemJO.id)] = {
                count = _fenjienum
            }
            GBIns:HechengHero(
                _items,
                function(_obj)
                    self.refeshed()
                end,
                function()
                end
            )
        end
    )
end

function BagItem:OnHechengClick()
    local hjo = UnitJoConfig.instance():getHeroCfgById(self.ItemJO.value)
    local needCount = hjo.chips
    if self.ItemCount >= needCount then
        local _items = {}
        _items[tostring(self.ItemJO.id)] = {
            count = needCount,
            var = hjo.id
        }
        GBIns:HechengHero(
            _items,
            function(obj)
                self.refeshed()

                PopRewardBox:ShowPopItems(
                    obj,
                    function()
                        EventDispatcher.instance():dispatchEvent("OnHechengSuccess")
                    end
                )

                --HechengHero
            end,
            function()
                EventDispatcher.instance():dispatchEvent("OnHechengError")
            end
        )
    else
        PopBox:ShowPopID(20252)
    end
end

function BagItem:ShowPs()
    -- return self.go_get_ps
end

function BagItem:ShowGet(b)
    self.go_get:SetActive(b)
    -- self.go_get_ps:SetActive(false)
end

return BagItem
