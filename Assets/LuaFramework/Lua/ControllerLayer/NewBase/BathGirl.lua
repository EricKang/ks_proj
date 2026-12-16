local BathGirl = {}

BathGirl.__index = BathGirl

local ItemDic = import("Config.ItemDic")

function BathGirl:New(go, onClick)
    local self = {}
    setmetatable(self, BathGirl)

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform

    self.onClick = onClick

    self.selfBtn =
        tr:Find("Click"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            -- self:onSelectBtnClick()
            if self.onClick ~= nil then
                self.onClick(self)
            end
        end
    )

    self.img = tr:Find("img"):GetComponent("Image")
    self.img.gameObject:SetActive(false)

    self.go_emoj = tr:Find("emoj").gameObject
    self.go_emoj:SetActive(false)
    self.emoj = tr:Find("emoj/eicon"):GetComponent("Image")

    self.item = tr:Find("item").gameObject
    self.itemIcon = self.item.transform:Find("img"):GetComponent("Image")
    self.itemNum = self.item.transform:Find("add"):GetComponent("Text")
    self.item:SetActive(false)

    self.visitItem = tr:Find("visit").gameObject
    self.visitIcon = self.visitItem.transform:Find("img"):GetComponent("Image")
    self.visitItem:SetActive(false)
    self.visitItem:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            if self.onClick ~= nil then
                self.onClick(self)
            end
        end
    )

    self.arrow = tr:Find("arrow").gameObject
    self.arrow:SetActive(false)

    self.hid = 0
    self.Index = 0

    self.itemId = 0
    self.Count = nil

    self.continue = nil
    self.continue2 = nil

    self.anim = self.img:GetComponent("Animator")

    self.flipY = 0

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

    return self
end

function BathGirl:setVisitItem(show, item)
    self.visitItem:SetActive(show)
    if show then
        local itemCfg = ItemDic.instance():getItemCfgWithId(item.id)
        self.visitIcon.sprite = DD.SkillAtlas[itemCfg.icon]
    end
end
--设置
function BathGirl:SetItem(hid, idx)
    self.hid = hid
    self.Index = idx
    self.img.gameObject:SetActive(false)
    self.arrow:SetActive(false)
    self.item:SetActive(false)
    if hid > 0 then
        -- if self.hid ~= hid then
        local spID = "ys_" .. tostring(hid)
        if DD.SkillAtlas:ContainsKey(spID) then
            self.img.sprite = DD.SkillAtlas:get_Item(spID)
        else
            self.img.sprite = nil
        end
        -- end
        self.img.gameObject:SetActive(true)
    else
    end
    self.hid = hid
end

function BathGirl:refreshCount(itemId, count, isMax)
    if itemId ~= self.itemId or self.Count ~= count then
        self.itemId = itemId
        self.Count = count
        if count == nil or count <= 0 then
            self.item:SetActive(false)
        else
            self.item:SetActive(true)
            local itemCfg = ItemDic.instance():getItemCfgWithId(itemId)
            self.itemIcon.sprite = DD.SkillAtlas[itemCfg.icon]
            self.itemNum.text = count
            if isMax then
                self.itemNum.text = "MAX"
            end
        end
    end
end

--打开入浴提示（蓝色箭头）
function BathGirl:SetArrow()
    -- self.arrow:SetActive(true)
end

--选中
function BathGirl:showEmoj()
    if not self.go_emoj.activeSelf then
        self.flipY = (self.flipY + 180) % 360
        self.img.transform.localEulerAngles = Vector3(0,  self.flipY, 0)
        self:StopAnim()
        self.go_emoj:SetActive(true)
        math.randomseed(os.time())
        local eid = math.random(8)
        self.emoj.sprite = DD.SkillAtlas:get_Item("emoji_0" .. eid)

        self.anim:SetInteger("state", 1)
        if self.coroutine ~= nil then
            coroutine.stop(self.coroutine)
            self.coroutine = nil
        end
        self.continue =
            coroutine.start(
            function()
                coroutine.wait(0.3)
                self.anim:SetInteger("state", 0)
            end,
            self.transform
        )
        --一段时间后关闭
        if self.co2 ~= nil then
            coroutine.stop(self.co2)
            self.co2 = nil
        end
        self.cor2 =
            coroutine.start(
            function()
                coroutine.wait(2)
                if self.go_emoj then
                    self.go_emoj:SetActive(false)
                end
            end,
            self.transform
        )
    end
end

function BathGirl:StopAnim()
    if self.continue ~= nil then
        coroutine.stop(self.continue)
        self.continue = nil
    end

    if self.cor2 ~= nil then
        coroutine.stop(self.cor2)
        self.co2 = nil
    end
end

function BathGirl:onDestroy()
    if self.continue ~= nil then
        coroutine.stop(self.continue)
        self.continue = nil
    end

    if self.cor2 ~= nil then
        coroutine.stop(self.cor2)
        self.co2 = nil
    end
end

return BathGirl
