local FetterLvupItem = {}

FetterLvupItem.__index = FetterLvupItem

local ItemDic = import("Config.ItemDic");

function FetterLvupItem:New(go, fi)
    local self = {}
    setmetatable(self, FetterLvupItem)

    self.gameObject = go
    self.transform = self.gameObject.transform
    self.fetterItem = fi

    local tr = self.transform

    local tr_co = tr:Find("content")
    self.btn_del = tr_co:Find("del"):GetComponent("JButton")
    self.btn_del:SetOnPressDownLuaCallback(
        function()
            self:OnPressDel()
        end
    )
    tr:GetComponent("JButton"):SetOnPressDownLuaCallback(
        function()
            self:OnPressAdd()
        end
    )

    self.img_icon = tr:Find("content/img"):GetComponent("Image")
    self.tx_useNum = tr:Find("content/nums/UseNum"):GetComponent("Text")
    self.tx_maxNum = tr:Find("content/nums/num"):GetComponent("Text")
    self.tx_name = tr:Find("content/name"):GetComponent("Text")
    self.cover = tr:Find("content/bghuan/cover"):GetComponent("Image")

    self.useNum = 0
    self.maxNum = 0

    self.addExp = 0
    self.addExpALL = 0

    self.It = nil
    self.ItJo = nil

    return self
end

function FetterLvupItem:OnPressDel()
    if self.fetterItem:CanDelExp() == false then
        --报错
        do
            return
        end
    end

    self.useNum = self.useNum - 1
    if self.useNum < 0 then
        self.useNum = 0

        self.btn_del.gameObject:SetActive(false)
        self.btn_del.Pressing = false
        self.cover.gameObject:SetActive(false)

        self.tx_useNum.text = "0"
    else
        self.addExpALL = self.addExpALL - self.addExp

        --CharController.Instance.CharInfo.CanAddExpPosion = true;
        --CharController.Instance.CharInfo.CanAddExpPosionStar = true;
        --CharController.Instance.CharInfo.Addexp(-addExp);

        self.fetterItem:AddExp(-self.addExp)
        self.tx_useNum.text = tostring(self.useNum)

        if self.useNum == 0 then
            self.btn_del.gameObject:SetActive(false)
            self.btn_del.Pressing = false
            self.cover.gameObject:SetActive(false)

            self.tx_useNum.text = "0"
        end
    end
end

function FetterLvupItem:OnPressAdd()
    if self.fetterItem:CanAddExp() == false then
        --报错
        do
            
            return
        end
    end

    if self.useNum < self.maxNum then
        self.useNum = self.useNum + 1

        self.btn_del.gameObject:SetActive(true)
        self.cover.gameObject:SetActive(true)

        self.tx_useNum.text = tostring(self.useNum)
        self.addExpALL = self.addExpALL + self.addExp

        self.fetterItem:AddExp(self.addExp)
    else
        PopBox:ShowPopID(20211);
    end
end

function FetterLvupItem:SetItem(_ItemID)
    local itJo = ItemDic.instance():getItemCfgWithId(_ItemID)

    self.ItJo = itJo

    self.useNum = 0
    self.maxNum = 0
    self.addExp = itJo.value
    self.addExpALL = 0

    self.tx_useNum.text = "0"
    self.tx_maxNum.text = "/0"

    self.tx_name.text = itJo.name

    self.btn_del.gameObject:SetActive(false)
    self.cover.gameObject:SetActive(false)

    if DD.SkillAtlas:ContainsKey(itJo.icon) then
        self.img_icon.sprite = DD.SkillAtlas:get_Item(itJo.icon)
        self.img_icon:SetNativeSize()
    end
end

function FetterLvupItem:SetItemNum(_ItemID)
    local itemCount = GBIns:getItemCountById(_ItemID);
    if itemCount > 0 then

        self.useNum = 0
        self.maxNum = itemCount
        self.addExpALL = 0

        self.tx_useNum.text = "0"
        self.tx_maxNum.text = "/" .. tostring(itemCount)

        self.btn_del.gameObject:SetActive(false)
        self.cover.gameObject:SetActive(false)
    else
        self.useNum = 0
        self.maxNum = 0
        self.addExpALL = 0

        self.tx_useNum.text = "0"
        self.tx_maxNum.text = "/0"

        self.btn_del.gameObject:SetActive(false)
        self.cover.gameObject:SetActive(false)
    end
end

return FetterLvupItem
