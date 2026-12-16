local InBathItem = {}

InBathItem.__index = InBathItem
local BaseBuildingDic = require "Config.BaseBuildingConfig"
local UnitJoConfig = require "Config.UnitConfig"
local ItemDic = require "Config.ItemDic"
function InBathItem:New(go, ibm)
    local self = {}
    setmetatable(self, InBathItem)

    self.inbathMgr = ibm

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform

    self.go_time = tr:Find("lefttime").gameObject
    self.go_btncancel = tr:Find("btncancel").gameObject
    self.cancelBtn =
        self.go_btncancel:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onCancelBtnClick()
        end
    )

    self.go_select = tr:Find("select").gameObject

    self.img = tr:Find("img"):GetComponent("Image")
    --self.job = tr:Find("job"):GetComponent("Image")
    self.lv = tr:Find("lv"):GetComponent("Text")
    self.time = tr:Find("lefttime/time"):GetComponent("Text")
    self.timeBar = tr:Find("slider/img")

    self.img = tr:Find("img"):GetComponent("Image")
    self.element = tr:Find("element"):GetComponent("Image")

    self:MakeSelect(false)
    self.Jid = 0
    self.Index = 0
    self.isSelected = false

    self.selfBtn =
        tr:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onSelectBtnClick()
        end
    )

    self.leftbathTime = 0
    self.leftbathTimeMax = 0


    self.startTimeTs = 0

    self.finishPriceItem = 0 --一键完成需要的价格
    self.finishPriceNum = 0 --一键完成需要的价格
    self.finishPriceNumNow = 0 --一键完成需要的当前价格
    self.UnitJoDic = UnitJoConfig.instance()

    self.IsSendQuest=false;

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    return self
end



--点击取消
function InBathItem:onCancelBtnClick()
    self.inbathMgr.bathroom:MakeGirlCancelBath(self)
end

--切换选中
function InBathItem:onSelectBtnClick()
    local s = not self.isSelected

    if s then
        self.inbathMgr:SelectInbath(self)
        self:MakeSelect(s)
    else
        self.inbathMgr:UnSelectAllInbath()
    end
end


function InBathItem:SetItem(jid, index, t)
    self.isSelected = false
    self.Jid = jid
    self.Index = index

    local hero = GBIns:getHeroWithHeroId(self.Jid)
    -- print(hero.lv)
    self.lv.text = "LV-" .. hero.lv
    local hjo = self.UnitJoDic:getCfgWithId(self.Jid)
    local spID = "s_" .. self.Jid
    self.img.sprite = DD.HeroAtlas:get_Item(spID)
    --self.job.sprite = DD.Atlas:get_Item("b" .. hjo.job)
    self.element.sprite = DD.SkillAtlas["attr_"..hero.Element]

    local ts = tonumber(tostring(t))
    self.startTimeTs = ts

    self.IsSendQuest=false;
end


--刷新
function InBathItem:onUpdate( )
    self:RefeshLeftTime( );
end

--设置剩余时间
function InBathItem:SetLeftTime( )

 


    local lv = self.inbathMgr.bathroom.selectedBuild.Room:getRoomLv()
    local cfg = BaseBuildingDic.instance():getCfgWithId(self.inbathMgr.bathroom.selectedBuild.id)
    local cfg2 = cfg["BuildingFun"][lv]
    local bathtimeTime = cfg2.max_time

    local finishCost = nil

    if type(cfg2.cost) == "string" then
        finishCost = JSToItem(cfg2.cost);
    elseif type(cfg2.cost) == "number" then
        finishCost = {
            id = 2,
            count = cfg2.cost
        }
    end

    self.finishPriceItem = finishCost.id --一键完成需要的价格
    self.finishPriceNum = finishCost.count --一键完成需要的价格

    self.leftbathTimeMax = bathtimeTime
end

--刷新剩余时间
function InBathItem:RefeshLeftTime( )


    if not self.IsSendQuest then

        local serverdt = GBIns:GetServerTime()

        self.leftbathTime = self.leftbathTimeMax - (serverdt - self.startTimeTs)
    
        self.finishPriceNumNow = math.ceil(self.leftbathTime / self.leftbathTimeMax * self.finishPriceNum)
        if self.leftbathTime <= 0 then
            self.Jid = 0
            self.leftbathTime = 0
            --洗澡倒计时到了
            self.finishPriceNumNow = 0
            self.inbathMgr.bathroom:FinishBath(self)
            self.IsSendQuest=true;
        end
    
        if self.isSelected then
            local jo = ItemDic.instance():getItemCfgWithId(tostring(self.finishPriceItem))
            self.inbathMgr.outBtnIcon.sprite = DD.SkillAtlas:get_Item(jo.icon)
            self.inbathMgr.outBtnNum.text = self.finishPriceNumNow
        end
    
        self.time.text = timestampToDate(self.leftbathTime)

    end



end

function InBathItem:MakeSelect(b)
    self.isSelected = b
    self.go_select:SetActive(b)
    self.go_time:SetActive(not b)
    self.go_btncancel:SetActive(b)
    if self.isSelected then
        local jo = ItemDic.instance():getItemCfgWithId(tostring(self.finishPriceItem))
        self.inbathMgr.outBtnIcon.sprite = DD.SkillAtlas:get_Item(jo.icon)
        self.inbathMgr.outBtnNum.text = self.finishPriceNumNow
    end
end

return InBathItem
