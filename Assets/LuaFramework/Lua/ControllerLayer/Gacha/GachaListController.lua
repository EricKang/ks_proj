local AsyncUI = require("Utils.AsyncUI")
local GachaListController = {
}

GachaListController.__index = GachaListController; 
local CurControllerLayer = require "ControllerLayer.CurControllerLayer"

local UnitJoConfig = require "Config.UnitConfig"
local DressJoConfig = require "Config.DressConfig"
local ItemDic = require "Config.ItemDic"
local LuaResManager = require("Utils.LuaResManager")
local GachaCardItem = import ".GachaCardItem"
local SimpleItem = import("..Bag.SimpleItem")
local EventDispatcher = require("Common.EventDispatcher")
local ShareBoxLayer= import("..TwoStageBox.ShareBoxLayer")

function GachaListController:New(cfg, gachaType, gachaResult, exRewards, parentTransform, onfinished, onretry, oldNum, newNum, onloadcomplete)
    local self = {}
    setmetatable(self, GachaListController)
    self.cfg = cfg
    self.gachaType = gachaType
    self.gachaResult = gachaResult
    self.exRewards = exRewards
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onretry = onretry
    self.oldNum = oldNum
    self.newNum = newNum
    self._uiClass = GachaListController
    return AsyncUI.begin(self, "ControllerLayer.Gacha.GachaListController", AsyncUI.pack(cfg, gachaType, gachaResult, exRewards, parentTransform, onfinished, onretry, oldNum, newNum), onloadcomplete)
end

function GachaListController:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/GachaCardList/GachaCardList"
    }, oncomplete)
end

function GachaListController:afterpreload(cfg, gachaType, gachaResult, exRewards, parentTransform, onfinished, onretry, oldNum, newNum)



    self.onfinished = onfinished;
    self.onretry = onretry;
    self.cfg = cfg
    self.gachaType = gachaType
    self.gachaResult = gachaResult
    self.exRewards = exRewards


    
    LuaResManager:loadRes("GachaCardList",'GachaCardList'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform;
        
        -- copyBlackBorder(self.transform);
        _go.transform:SetParent(parentTransform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one
        _go.transform.localPosition = Vector3(0,0,7000)

        
        local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
        ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
        --ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    end, true, false));
    self.destroy_self = EventDispatcher.instance():addEvent("DestroyGachaList",handler(self, self.DestroyGachaList))
    
    local tokens = cfg.Tokens
    if self.gachaType == 1 then
        tokens = cfg.Tokens1
    elseif self.gachaType == 10 then
        tokens = cfg.Tokens10
    end

    local Items = tokens --{4, 1, 2}
    self.Cur =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform ,
        AsyncUI.action(function()
            --self.Cur:RefeshTitle()
            --self.gameObject:SetActive(true)
        end, true, false),
        AsyncUI.action(function()
            --self:onBackHomeBtnClick()
        end, true, false),
        Items,
        5,
        AsyncUI.action(function()
            --self.gameObject:SetActive(false)
        end, true, false)
    )

    self.Cur:ShowAddBtn(false)
    
    --self.tr_effect = Util.FindChild(self.transform,"chouka_bg")
    
    --self:ShowAnim()

    --self.tr_grids = Util.FindChild(self.transform, "Grid")

    --self.go_gachaCardList = Util.FindChild(self.transform, "GachaCardList").gameObject
    --self.go_gachaCardList:SetActive(false)
    self.exRewardsGo = self.transform:Find("exReward").gameObject
    self.exRewardsNum = self.exRewardsGo.transform:Find("num"):GetComponent("Text")


    self.AgainCost = Util.FindChild(self.transform, "againCost")
    --:GetComponent("Animator")

    self.tr_grids = Util.FindChild(self.transform, "Grid")

    self.anim_list = self.transform:GetComponent("Animator")

    local again_gachaBtn = Util.FindChild(self.transform,"again_gachaBtn")

    local backBtn3 = Util.FindChild(self.transform,"backBtn3")
    self.backBtn3 = backBtn3
    --单抽
    if self.gachaType == 1 then
        self.tr_grids.localPosition = Vector3(523, 260, 0)
        if #cfg.Cost1 > 0 then
            
            local useItem = false
            if #cfg.SaleCost1 ~= 0 then
                for k, v in pairs(cfg.SaleCost1) do
                    local ucount = GBIns:getItemCountById(v.id)
                    local id = v.id
                    local count = v.count
                    if count <= ucount then
                        useItem = true
                        self.IsSale = true
                        local bi = SimpleItem:SetItem(self.AgainCost, count, v.id, nil, nil)
                        bi:refreshCount(count .. "/" .. ucount)
                        break
                    end
                end
            end 
            if not useItem then
                SimpleItem:SetItem(self.AgainCost, cfg.Cost1[1].count, cfg.Cost1[1].id, nil, nil)
            end
        else
            again_gachaBtn.gameObject:SetActive(false)
            self.backBtn3.localPosition = Vector3(0, self.backBtn3.localPosition.y, self.backBtn3.localPosition.z) ;
        end
    --10连
    elseif self.gachaType == 10 then
        self.tr_grids.localPosition = Vector3(35, 258, 0)
        if #cfg.Cost10 > 0 then

            local useItem = false
            if #cfg.SaleCost10 ~= 0 then
                if #cfg.SaleCost10 ~= 0 then
                    for k, v in pairs(cfg.SaleCost10) do
                        local ucount = GBIns:getItemCountById(v.id)
                        local id = v.id
                        local count = v.count
                        if count <= ucount then
                            useItem = true
                            self.IsSale = true
                            local bi = SimpleItem:SetItem(self.AgainCost, count, v.id, nil, nil)
                            bi:refreshCount(count .. "/" .. ucount)
                            break
                        end
                    end
                end
            end

            if not useItem then
                SimpleItem:SetItem(self.AgainCost, cfg.Cost10[1].count, cfg.Cost10[1].id, nil, nil)
            end
        else
            again_gachaBtn.gameObject:SetActive(false)
            self.backBtn3.localPosition = Vector3(0, self.backBtn3.localPosition.y, self.backBtn3.localPosition.z) ;
        end

    end

    --SimpleItem
    self.gcItems = {}
    for i = 0, 9 do
        local gci = GachaCardItem:SetItem(Util.FindChild(self.tr_grids:GetChild(i), "GachaCardItem"), 0, nil)
        table.insert(self.gcItems, gci)
    end


    for k, v in pairs(self.gcItems) do
        v.gameObject:SetActive(false)
    end

    for i = 1, self.gachaType do
        local Gr = self.gachaResult[i]
        self.gcItems[i]:SetItem(
            self.gcItems[i].transform,
            Gr,
            AsyncUI.action(function(_gci)
                --logError("显示详情")
                --self:ShowHeroOrDressInfo(_gci)
            end, true, false)
        )
    end


    self.anim_list:SetInteger("state", 1)
    self.anim_list.enabled = false
    self.anim_list:Update(0)
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            AsyncUI.action(function()
                self.anim_list.enabled = true
                --OnShowGachaList
                EventDispatcher.instance():dispatchEvent("OnShowGachaList")
            end, true, false)
        )
    ):Play()


    if self.exRewards ~= nil and self.exRewards.itemId ~= nil then
        local curItem = self.Cur:getCurItemByItemid(self.exRewards.itemId)
        if curItem then
            self.exRewardsGo:SetActive(true)
            self.exRewardsGo.transform:SetParent(curItem.transform)
            self.exRewardsGo.transform.localPosition = Vector3(0, -46, 0)
            self.exRewardsGo.transform.localScale = Vector3(1, 1, 1)
            self.exRewardsNum.text = ""..self.exRewards.count
        else
            self.exRewardsGo:SetActive(false)
        end
        self.exRewards = nil
    else
        self.exRewardsGo:SetActive(false)
    end
    self.Cur:ShowAddBtn(false)

    --动态扭蛋概率
    self.go_rate=self.transform:Find("Rate").gameObject;
    self.tex_rate=self.transform:Find("Rate/num"):GetComponent("Text");

    self.go_rate:SetActive(false);

    if oldNum ==nil then
        oldNum=0;
    end
    if newNum ~=nil then
        self.go_rate:SetActive(true);
     --[[   if isENChannel() then
            if isWHChannel() then
                self.go_rate:SetActive(false)
            end
        end
        --]]

        if self.cfg.id ==1  then
            self.go_rate:SetActive(false);
        else
            self.go_rate:SetActive(true);
        end
        --数值变化
        self.tex_rate.text=calculateGachaRate(newNum).."%"
        --[[
        self.tex_rate.text=oldRate.."%"
        self.transform.localPosition=Vector3(self.transform.localPosition.x,self.transform.localPosition.y,oldRate);
        self.tw = self.transform:DOLocalMoveZ(newRate, 2):OnUpdate(
            funcToTweenAction(
                function()
                    local z= self.transform.localPosition.z;
                    self.tex_rate.text=math.floor(z).."%"
                end
            )
        ):SetDelay(1);
        ]]

    end




    --MR角色数量评论
    DD:CheckComment();


    backBtn3:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnBackClick()
        end, true, false)
    )

    local again_gachaBtn = Util.FindChild(self.transform,"again_gachaBtn")

    again_gachaBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnRetryClick()
        end, true, false)
    )


    
    local shareBtn = Util.FindChild(self.transform,"shareBtn")
    shareBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            AsyncUI.new(ShareBoxLayer, getRootPos());
        end, true, false)
    )
    shareBtn.gameObject:SetActive(isBiliBiliChannel())
    shareBtn.gameObject:SetActive(false)
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" then
        --shareBtn.gameObject:SetActive(true)
    end

    --返回键注册
    DD:AddBackBtn(AsyncUI.action(function (  )
        self:OnBackClick()
    end, true, false));


    return self


end

function GachaListController:OnBackClick( )
    --print 'OnBackClick'
                    --删除一个返回键
                    DD:DelOneBackBtn()
    destroy(self.transform.gameObject)
    self.onfinished()

    --B站评论
    DD:ReadyToComment()

end

function GachaListController:OnRetryClick( )
    --print 'OnBackClick'
                    --删除一个返回键
                    DD:DelOneBackBtn()
    destroy(self.transform.gameObject)
    self.onretry()

end

function GachaListController:DestroyGachaList( )
                    --删除一个返回键
                    DD:DelOneBackBtn()
    destroy(self.transform.gameObject)
end

function GachaListController:onDestroy()
    EventDispatcher.instance():removeEvent("DestroyGachaList", self.destroy_self )
end


AsyncUI.install(GachaListController, "ControllerLayer.Gacha.GachaListController", 10, true)
return GachaListController