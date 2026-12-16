local AsyncUI = require("Utils.AsyncUI")
local BossBuyBox = {
}

BossBuyBox.__index = BossBuyBox;

local ItemDic = require "Config.ItemDic"
local LuaResManager = require("Utils.LuaResManager")

function BossBuyBox:New(parentTransform, onconfirmClick, onloadcomplete)
    local self = {}
    setmetatable(self, BossBuyBox)
    self.parentTransform = parentTransform
    self.onconfirmClick = onconfirmClick
    self._uiClass = BossBuyBox
    return AsyncUI.begin(self, "ControllerLayer.BossBattle.BossBuyBox", AsyncUI.pack(parentTransform, onconfirmClick), onloadcomplete)
end

function BossBuyBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/BossBattle/BossBuyBox"
    }, oncomplete)
end

function BossBuyBox:afterpreload(parentTransform, onconfirmClick)



    LuaResManager:loadRes(
        "BossBattle",
        "BossBuyBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
        end, true, false)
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
        AsyncUI.action(function()
            self:OnAddBtnClick()
        end, true, false)
    )

    local btMax=self.transform:Find("sell/maxBtn"):GetComponent("JButton")
    btMax:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnMaxBtnClick()
        end, true, false)
    )

    local btnDel=self.transform:Find("sell/del"):GetComponent("JButton")
    btnDel:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnDelBtnClick()
        end, true, false)
    )


    local backBtn = self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:Show(false)
    end, true, false));

    
    self.back = self.transform:Find("bot/cancelBtn"):GetComponent("JButton")
    self.back:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:Show(false);
        end, true, false)
    )

    self.confirm = self.transform:Find("bot/confirmBtn"):GetComponent("JButton")
    self.confirm:SetOnClickLuaCallback(
        AsyncUI.action(function()
            if self.price*self.buyNum>self.haveNum then
                PopBox:ShowPopID(20218);
            else
                self:Show(false);
                onconfirmClick(self.buyNum);
            end

        end, true, false)
    )

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    self.gameObject:SetActive(false);

    return self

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
        DD:AddBackBtn(AsyncUI.action(function (  )
            self:Show(false)
        end, true, false));
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end

end




AsyncUI.install(BossBuyBox, "ControllerLayer.BossBattle.BossBuyBox", 3, true)
return BossBuyBox