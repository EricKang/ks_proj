local BossBuyBox = {
}

BossBuyBox.__index = BossBuyBox;

local ItemDic = require "Config.ItemDic"
local LuaResManager = require("Utils.LuaResManager")

function BossBuyBox:New(parentTransform,onconfirmClick)
    local self = {}; 
    setmetatable(self, BossBuyBox); 

    LuaResManager:loadRes(
        "BossBattle",
        "BossBuyBox",
        function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
        end
    )


    local tr=self.transform;

    self.icon1=self.transform:Find("content/item1/icon"):GetComponent("Image");
    self.icon2=self.transform:Find("content/item2/icon"):GetComponent("Image");
    self.tex_icon1=self.transform:Find("content/item1/num"):GetComponent("Text");
    self.tex_icon2=self.transform:Find("content/item2/num"):GetComponent("Text");

    self.numMin=self.transform:Find("sell/min"):GetComponent("Text");
    self.numMax=self.transform:Find("sell/max"):GetComponent("Text");

    self.slider = self.transform:Find("sell/Slider"):GetComponent("Slider")


    local btnAdd=self.transform:Find("sell/add"):GetComponent("JButton")
    btnAdd:SetOnClickLuaCallback(
        function()
            self:OnAddBtnClick()
        end
    )

    local btMax=self.transform:Find("sell/maxBtn"):GetComponent("JButton")
    btMax:SetOnClickLuaCallback(
        function()
            self:OnMaxBtnClick()
        end
    )

    local btnDel=self.transform:Find("sell/del"):GetComponent("JButton")
    btnDel:SetOnClickLuaCallback(
        function()
            self:OnDelBtnClick()
        end
    )


    local backBtn = self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:Show(false)
    end);

    
    self.back = self.transform:Find("bot/cancelBtn"):GetComponent("JButton")
    self.back:SetOnClickLuaCallback(
        function()
            self:Show(false);
        end
    )

    self.confirm = self.transform:Find("bot/confirmBtn"):GetComponent("JButton")
    self.confirm:SetOnClickLuaCallback(
        function()
            if self.price*self.buyNum>self.haveNum then
                PopBox:ShowPopID(20218);
            else
                self:Show(false);
                onconfirmClick(self.buyNum);
            end

        end
    )

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    self.gameObject:SetActive(false);

    return self;
end


function BossBuyBox:OnMaxBtnClick()
    self.buyNum=self.maxBuyNum
    self.slider.value=self.buyNum
end


function BossBuyBox:OnAddBtnClick()
    if self.buyNum<self.maxBuyNum then
        self.buyNum=self.buyNum+1
        self.slider.value=self.buyNum
    end
end

function BossBuyBox:OnDelBtnClick()
    if self.buyNum>1 then
        self.buyNum=self.buyNum-1
        self.slider.value=self.buyNum
    end
end

function BossBuyBox:onUpdate()
    self.buyNum=self.slider.value;
    self:UpdateItemNum()
end

function BossBuyBox:UpdateItemNum()
    if self.price*self.buyNum>self.haveNum then
        self.tex_icon2.text="<color=#ff0000>"..self.price*self.buyNum.."</color>/"..self.haveNum;
    else
        self.tex_icon2.text="<color=#00ff00>"..self.price*self.buyNum.."</color>/"..self.haveNum;
    end
end

--设置
function BossBuyBox:Show(b,pms)
    self.gameObject:SetActive(b);

    if b then

        self.price=pms.price;--单价

        self.maxBuyNum=pms.maxBuyNum;
        self.buyNum=1--选择的数量
        self.slider.maxValue = self.maxBuyNum
        self.slider.minValue = 1
        self.slider.value = self.buyNum

        self.haveNum =GBIns:getItemCountById(2);--当前已有的钻石数量

        self.icon1.sprite=DD.SkillAtlas:get_Item("zuanshi")
        self.icon2.sprite=DD.SkillAtlas:get_Item("zuanshi")
        self.tex_icon1.text=self.price;
        self.tex_icon2.text=self.price*self.buyNum.."/"..self.haveNum;
    

        self.numMin.text = 1
        self.numMax.text = self.maxBuyNum


        --返回键注册
        DD:AddBackBtn(function (  )
            self:Show(false)
        end);
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end

end



return BossBuyBox