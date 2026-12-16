local StarUpItem = {}
local ComponentBase = import("Others.ComponentBase");

StarUpItem.__index = StarUpItem

function StarUpItem:New(tr,dressCtl) 
    local self = ComponentBase:New(tr,"StarUpItem");
    local super_mt = getmetatable(self);
    setmetatable(StarUpItem, super_mt);
    self.super = setmetatable({}, super_mt);   
    setmetatable(self, StarUpItem);

    self.transform = tr;
    self.gameObject = tr.gameObject;

    self.go_null = nil;
    self.go_content = nil;

    self.needNum = 0;
    self.maxNum = 0;

    local tr_co = self.transform:Find("content");

    if self.transform.parent.name == "chargrid" then
        self.go_null = self.transform:Find("nulll").gameObject;
        self.go_null:SetActive(true);
    end

    self.go_content = tr_co.gameObject;

    self.img_icon = self.transform:Find("content/img"):GetComponent("Image");
    self.tx_haveNum = tr_co:Find("nus/UseNum"):GetComponent("Text");
    self.tx_needNum = tr_co:Find("nus/num"):GetComponent("Text");
    self.tx_name = tr_co:Find("namebg/name"):GetComponent("Text");

    self.img_mask = tr_co:Find("NumMask")

    self.go_content:SetActive(false);

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        --InfoBox:ShowContentBig(self.itemId)

        local count = GBIns:getItemCountById(self.itemId)
        ItemGetBoxD:RefeshInfo(
            self.itemId,
            count,
            function()
                --dressCtl:RefeshStarUpItems()
                dressCtl:RefeshCZItems()
            end,
            function()
                dressCtl:onBackHomeBtnClick()
            end,
            function(b)
                dressCtl.gameObject:SetActive(b);
            end
        )
    end);

    return self;
end

function StarUpItem:SetItem(itJo)
    if itJo then
        self.itemId = itJo.id;
        self.gameObject:SetActive(true);
        self.go_content:SetActive(true);
        self.imgmask= self.img_mask.gameObject
        

        if self.transform.parent.name == "chargrid" then
            self.go_null:SetActive(false);
        end
        
        self.tx_name.text = itJo.name;

        if DD.SkillAtlas[itJo.icon] ~= nil then
            self.img_icon.sprite = DD.SkillAtlas[itJo.icon];
        end
    else
        self.go_content:SetActive(false);
        if self.transform.parent.name == "chargrid" then
            self.go_null:SetActive(true);
        end
    end

end

function StarUpItem:SetNum(haveNum, nNum)
    self.needNum = nNum;
    self.maxNum = haveNum;

    self.tx_needNum.text = "/" .. self.needNum;
    if haveNum < nNum then
        self.tx_haveNum.text = string.format( "<color=#f00>%d</color>", self.maxNum);
        self.num = string.format("<color=#f00>%d</color>", self.maxNum) .. "/".. nNum;
        self.imgmask:SetActive(true)
    else
        self.tx_haveNum.text = string.format( "<color=#E6F402FF>%d</color>", self.maxNum);
        self.num = string.format("<color=#E6F402FF>%d</color>", self.maxNum) .. "/".. nNum;
        self.imgmask:SetActive(false)
    end
end

function StarUpItem:IsHaveEnoughItem()
    return self.maxNum >= self.needNum
end

return StarUpItem