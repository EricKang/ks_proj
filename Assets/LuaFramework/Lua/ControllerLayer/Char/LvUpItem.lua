local LvUpItem = {
    maxStep = 3,
    step = 1,
    incCnt = 0,
    incThreshold = 5
}

LvUpItem.__index = LvUpItem

local EventDispatcher = require("Common.EventDispatcher")

function LvUpItem:New(go, onAddPress, onDelPress, onDelAllClick, charInfo)
    local self = {}
    setmetatable(self, LvUpItem)

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform

    local tr_co = self.transform:Find("content")

    self.OnAddPress = onAddPress
    self.OnDelPress = onDelPress
    self.OnDelAllClick = onDelAllClick

    self.CharInfo = charInfo

    self.go_content = tr_co.gameObject

    self.go_null = self.transform:Find("null").gameObject

    self.go_ps1 = self.transform:Find("content/lv_up_q/quan_1").gameObject
    self.go_ps2 = self.transform:Find("content/lv_up_q/quan_2").gameObject
    self.go_ps3 = self.transform:Find("content/lv_up_q/quan_3").gameObject

    self.go_ps1:SetActive(false)
    self.go_ps2:SetActive(false)
    self.go_ps3:SetActive(false)

    self.img_icon = self.transform:Find("content/img"):GetComponent("Image")

    self.tx_useNum = tr_co:Find("nums/UseNum"):GetComponent("Text")
    self.tx_maxNum = tr_co:Find("nums/num"):GetComponent("Text")

    self.tx_name = tr_co:Find("name"):GetComponent("Text")

    self.kuang = self.transform:Find("content/bb2"):GetComponent("Image")
    self.point = self.transform:Find("content/b2/point"):GetComponent("Image")
    self.cover = self.transform:Find("content/bghuan/cover"):GetComponent("Image")

    self.btn_del = tr_co:Find("del"):GetComponent("JButton")
    self.btn_del:SetOnPressDownLuaCallback(
        function()
            self:OnDelClick()
        end
    )
    self.btn_del:SeOnTouchUpActionLuaCallback(
        function()
            self.incCnt = 0
            self.step = 1
        end
    )

    self.pressBtn = self.transform:GetComponent("JButton")
    self.pressBtn:SetOnPressDownLuaCallback(
        function()
            self:OnAddClick()
        end
    )

    self.pressBtn:SeOnTouchUpActionLuaCallback(
        function()
            --self:OnAddClick()
            self.CharInfo.DragEnable = true
            self.incCnt = 0
            self.step = 1
            EventDispatcher.instance():dispatchEvent("OnLvupTouchUp")
            --SeManager.Instance:StopLoopSe("herolvup_bg");
        end
    )

    self.pressBtn:SetOnTouchDownActionLuaCallback(
        function()
            self.CharInfo.DragEnable = false
            --SeManager.Instance:PlayLoopSe("herolvup_bg");
        end
    )

    self.go_content:SetActive(false)
    self.go_null:SetActive(false)

    self.useNum = 0
    self.maxNum = 0

    self.addExp = 0
    self.addExpALL = 0
    self.ItJo = nil
    self.It = nil

    return self
end

function LvUpItem:SetItem(itJo)
    self.ItJo = itJo
    self.It = nil

    self.go_content:SetActive(true)

    self.useNum = 0

    self.tx_useNum.text = "0"
    self.tx_maxNum.text = "/" .. 0
    self.maxNum = 0

    self.tx_name.text = itJo.name

    self.addExp = itJo.value
    self.addExpALL = 0

    self.btn_del.gameObject:SetActive(false)
    self.cover.gameObject:SetActive(false)

    self.img_icon.sprite = DD.SkillAtlas[itJo.icon]

    self.go_ps1:SetActive(false)
    self.go_ps2:SetActive(false)
    self.go_ps3:SetActive(false)
    if self.img_icon.sprite.name == "jingyanyaoshui1" then
        self.go_ps1:SetActive(true)
        self.kuang.color = Color(36 / 255, 255 / 255, 216 / 255, 75 / 255)
        self.point.color = Color(36 / 255, 255 / 255, 216 / 255, 200 / 255)
        self.cover.sprite = DD.Atlas["lvit1"]
        self.cover:SetNativeSize()
    end
    if self.img_icon.sprite.name == "jingyanyaoshui2" then
        self.go_ps3:SetActive(true)
        self.kuang.color = Color(39 / 255, 186 / 255, 216 / 255, 75 / 255)
        self.point.color = Color(39 / 255, 186 / 255, 216 / 255, 200 / 255)
        self.cover.sprite = DD.Atlas["lvit2"]
        self.cover:SetNativeSize()
    end
    if self.img_icon.sprite.name == "jingyanyaoshui3" then
        self.go_ps2:SetActive(true)
        self.kuang.color = Color(223 / 255, 36 / 255, 216 / 255, 75 / 255)
        self.point.color = Color(223 / 255, 36 / 255, 216 / 255, 200 / 255)
        self.cover.sprite = DD.Atlas["lvit3"]
        self.cover:SetNativeSize()
    end
end

function LvUpItem:SetItemNum(it)
    self.It = it
    --if  it ~= 0 then

    self.go_content:SetActive(true)
    self.go_null:SetActive(false)

    self.useNum = 0

    self.tx_useNum.text = "0"
    self.tx_maxNum.text = "/" .. it
    self.maxNum = it

    self.addExpALL = 0
    self.btn_del.gameObject:SetActive(false)
    self.cover.gameObject:SetActive(false)

    --else

    --    self.go_content:SetActive(false);
    --    self.go_null:SetActive(true);
    --end
end

function LvUpItem:refreshMaxNum(num)
    self.It = num
    self.maxNum = num
    self.tx_maxNum.text = "/" .. num
end

function LvUpItem:setUseNum(useNum)
    self.useNum = useNum
    self.tx_useNum.text = useNum

    self.btn_del.gameObject:SetActive(useNum > 0)
    self.cover.gameObject:SetActive(useNum > 0)
    self.addExpALL = self.addExp * self.useNum
end

function LvUpItem:OnDelClick()
    --CharController.Instance.CantMoveLoop(gameObject);
    self.incCnt = self.incCnt + 1
    if self.incCnt > self.incThreshold then
        self.incCnt = 0
        self.step = self.step + 1
        if self.step > self.maxStep then
            self.step = self.maxStep
        end
    end
    self.useNum = self.useNum - self.step
    local onceNum = self.step
    if self.useNum < 0 then
        onceNum = self.step + self.useNum
        self.useNum = 0
        self.btn_del.gameObject:SetActive(false)
        self.btn_del.Pressing = false
        self.cover.gameObject:SetActive(false)

        self.tx_useNum.text = "0"
    else
        onceNum = self.step
        self.tx_useNum.text = self.useNum

        if self.useNum == 0 then
            self.btn_del.gameObject:SetActive(false)
            self.btn_del.Pressing = false
            self.cover.gameObject:SetActive(false)

            self.tx_useNum.text = "0"
        end
    end

    self.addExpALL = self.addExp * self.useNum
    if self.addExpALL < 0 then
        self.addExpALL = 0
    end
    self.OnDelPress(self.addExp * onceNum)
end

function LvUpItem:OnAddClick()
    --CharController.Instance.CantMoveLoop(gameObject);
    if self.It == nil or self.It == 0 then
        if self.isShowItemGet == nil then
            self.isShowItemGet = true
            local count = GBIns:getItemCountById(self.ItJo.id)
            ItemGetBoxD:RefeshInfo(
                self.ItJo.id,
                count,
                function()
                    self.isShowItemGet = nil

                    if isUseNewCharSystem() then
                        self.CharInfo.gameObject:SetActive(true)
                        self.CharInfo.CharLvUp:refreshLvUpItemMax()
                    else
                        self.CharInfo.charController.gameObject:SetActive(true)
                        self.CharInfo:refreshLvUpItemMax()
                    end
                end,
                function()
                    self.isShowItemGet = nil

                    if isUseNewCharSystem() then
                        self.CharInfo:onBackHomeBtnClick()
                    else
                        self.CharInfo.charController:onBackHomeBtnClick()
                    end
                end,
                function(b)
                    self.isShowItemGet = nil

                    if isUseNewCharSystem() then
                        self.CharInfo.gameObject:SetActive(b)
                    else
                        self.CharInfo.charController.gameObject:SetActive(b)
                    end
                end
            )
        end

        return
    end

    if self.CharInfo.HInfo.lv >= GBIns:getRoleMaxLv(self.CharInfo.HInfo.hid) then
        PopBox:ShowPopID(20064)
        return
    end

    if isUseNewCharSystem() then
        if not self.CharInfo.CharLvUp.CanAddExpPosionStar then
            PopBox:ShowPopID(20064)
            return
        end

        if not self.CharInfo.CharLvUp.CanAddExpPosion then
            PopBox:ShowPopID(20064)
            return
        end
    else
        if not self.CharInfo.CanAddExpPosionStar then
            PopBox:ShowPopID(20064)
            return
        end

        if not self.CharInfo.CanAddExpPosion then
            PopBox:ShowPopID(20065)
            return
        end
    end

    self.incCnt = self.incCnt + 1
    if self.incCnt > self.incThreshold then
        self.incCnt = 0
        self.step = self.step + 1
        if self.step > self.maxStep then
            self.step = self.maxStep
        end
    end

    local onceNum = self.step
    local tempNum = self.useNum + self.step
    if tempNum > self.maxNum then
        onceNum = self.step - (tempNum - self.maxNum)
    end

    if self.useNum < self.maxNum then
        local realUseNum = self.OnAddPress(onceNum, self.addExp)
        self.useNum = self.useNum + realUseNum

        self.btn_del.gameObject:SetActive(true)
        self.cover.gameObject:SetActive(true)

        self.tx_useNum.text = self.useNum
        self.addExpALL = self.addExp * self.useNum
    end

    if self.isShowItemGet == nil and self.maxNum == 0 then
        self.isShowItemGet = true
        local count = GBIns:getItemCountById(self.ItJo.id)
        ItemGetBoxD:RefeshInfo(
            self.ItJo.id,
            count,
            function()
                self.isShowItemGet = nil
                --self:onBack()

                if isUseNewCharSystem() then
                    self.CharInfo.gameObject:SetActive(true)
                    self.CharInfo.CharLvUp:RefeshLvUpItems()
                else
                    self.CharInfo.charController.gameObject:SetActive(true)
                    self.CharInfo:RefeshLvUpItems()
                end
            end,
            function()
                self.isShowItemGet = nil
                --self.onBackHome()
                if isUseNewCharSystem() then
                    self.CharInfo:onBackHomeBtnClick()
                else
                    self.CharInfo.charController:onBackHomeBtnClick()
                end
            end,
            function(b)
                self.isShowItemGet = nil
                --self:ExJump()
                if isUseNewCharSystem() then
                    self.CharInfo.gameObject:SetActive(b)
                else
                    self.CharInfo.charController.gameObject:SetActive(b)
                end
            end
        )
    end
end

function LvUpItem:DelClickAll()
    self.useNum = 0

    self.OnDelAllClick(self.addExpALL)

    self.btn_del.gameObject:SetActive(false)
    self.btn_del.Pressing = false
    self.cover.gameObject:SetActive(false)

    self.tx_useNum.text = "0"
    self.addExpALL = 0
end

return LvUpItem
