local AsyncUI = require("Utils.AsyncUI")
local MultShopBoxLayer = {
    isInited = false
}
MultShopBoxLayer.__index = MultShopBoxLayer;

local LuaResManager = require("Utils.LuaResManager");

local ItemDic = require "Config.ItemDic"


function MultShopBoxLayer:New(onloadcomplete)
    local self = {}
    setmetatable(self, MultShopBoxLayer)

    self._uiClass = MultShopBoxLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.MultShopBoxLayer", AsyncUI.pack(), onloadcomplete)
end

function MultShopBoxLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/MultShopBox"
    }, oncomplete)
end

function MultShopBoxLayer:afterpreload()
    



    LuaResManager:loadRes("TwoStage",'MultShopBox'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform;
        _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform);
        _go.transform.localScale = Vector3.one
        _go.transform.localPosition = Vector3(0,0,0)
    end, true, false));

    self.name = self.transform:Find("name"):GetComponent("Text")
    self.info = self.transform:Find("desc"):GetComponent("Text")
    self.icon = self.transform:Find("img"):GetComponent("Image")--购买的icon
    self.num = self.transform:Find("num"):GetComponent("Text")--购买的数量

    self.Cost = self.transform:Find("confirmBtn/Cost"):GetComponent("Text")--花费的数量
    self.CostIcon = self.transform:Find("confirmBtn/CostIcon"):GetComponent("Image")--花费的icon

    self.btnStart=self.transform:Find("confirmBtn"):GetComponent("JButton");
    self.transform:Find("confirmBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onConfirmClick()
    end, true, false));
    self.transform:Find("cancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onCancelClick()
    end, true, false));

    self.ownNum = self.transform:Find( "ownNum"):GetComponent("Text")--持有的数量


    --进度条
    self.go_slider=self.transform:Find("slider").gameObject;
    local slider = self.transform:Find("slider")
    slider:Find("add"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onChangeClick(1)
        end, true, false)
    )
    slider:Find("del"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onChangeClick(-1)
        end, true, false)
    )
    self.txtCount = slider:Find("count"):GetComponent("Text")--进度条的数字
    self.slider = slider:Find("Slider"):GetComponent("Slider")
    registerSliderChangeFunc(self.slider, handler(self, self.onSliderChange))
    self.exchangeCount=1;


    self:Show(false)
    
    return self

end

function MultShopBoxLayer:onChangeClick(num)
    if (self.exchangeCount + num) > 0 and (self.exchangeCount + num) <= self.max then
        self.exchangeCount = self.exchangeCount + num
        self.slider.value = self.exchangeCount
        if self.exchangeCount > 0 then
            self.btnStart.enabled = true
        else
            self.btnStart.enabled = false
        end
        self:updateExchangeCount();
    end
end

function MultShopBoxLayer:updateExchangeCount()
    if self.haveNum ~= nil then
        self.Cost.text = self.exchangeCount * self.cost
        self.txtCount.text = self.exchangeCount
    end
end

function MultShopBoxLayer:onSliderChange(v)
    local count = v
    self.exchangeCount = count
    self:updateExchangeCount();
end

function MultShopBoxLayer:Show(b)
    self.gameObject:SetActive(b);
    enableUICameraBlur(b)
end

function MultShopBoxLayer:ShowContent(Jo,_ItemLeft, onfinished,discount)

    self.onfinished = onfinished;

    self.num.text = ""
    self.ownNum.text = ""

    --调查任务商品
    self.PJO = Jo;

    local rewardId = self.PJO.reward.id

    self.IJo = ItemDic.instance():getItemCfgWithId(rewardId)
    self.info.text = self.IJo.desc
    local nameStr = self.IJo.name
    self.name.text = self:ignoreRichText(nameStr);
    self.icon.sprite = DD.SkillAtlas[self.IJo.icon]
    self.icon:SetNativeSize() 
    self.num.text = "x " .. self.PJO.reward.count

    self.IsRmb = false;
    self.CostIcon.gameObject:SetActive(true);
    local cost = self.PJO.cost
    local Item = ItemDic.instance():getItemCfgWithId(cost.id)

    self.cost =cost.count
    self.CostIcon.sprite = DD.SkillAtlas[Item.icon] --价格图标
    self.Cost.text = cost.count --价格数量


   
    local ownNum=GBIns:getItemCountById(rewardId);
    self.ownNum.text = GetUITransTex(10024) .. " ".. ownNum
    

    self.haveNum=GBIns:getItemCountById(cost.id); --拥有的数量
    if self.cost~=0 then
        self.max = math.floor(self.haveNum / self.cost)--最大购买个数
    else
        self.max =1;
    end
    if self.max<1 then
        self.max=1;
    end
    --限购
    if _ItemLeft>0 then
        if self.max>_ItemLeft then
            self.max=_ItemLeft;
        end
    end
    --每次最多99个
    if self.max>999 then
        self.max=999;
    end



    self.exchangeCount = 1
    self.txtCount.text = self.exchangeCount

    
    self.slider.maxValue = self.max
    if self.max <= 1 then
        self.go_slider:SetActive(false)
        self.slider.minValue = 0
    else
        self.go_slider:SetActive(true)
        self.slider.minValue = 1
    end
    self.slider.value = 1

    self:updateExchangeCount();--更细交换信息


    if self.PJO.buy_type == 3 then
        self.CostIcon.gameObject:SetActive(false);
        self.Cost.text = GetUITransTex(10137)
    end

    --返回键注册
    DD:AddBackBtn(AsyncUI.action(function (  )
        self:onCancelClick()
    end, true, false));

    self:Show(true)
end

function MultShopBoxLayer:ignoreRichText(str)
    if string.find(str, "[><]") then
        str = string.match(str, ">.*<" )
        str = string.gsub(str, "[><]", "")
    end
    return str
end

function MultShopBoxLayer:onConfirmClick()
    --删除一个返回键
    DD:DelOneBackBtn()

    self.onfinished(self.exchangeCount);
    self:Show(false)
    destroy(self.gameObject)
end


function MultShopBoxLayer:onCancelClick()
    --删除一个返回键
    DD:DelOneBackBtn()

    self:Show(false)
    destroy(self.gameObject)
end



AsyncUI.install(MultShopBoxLayer, "ControllerLayer.TwoStageBox.MultShopBoxLayer", 1, true)
return MultShopBoxLayer