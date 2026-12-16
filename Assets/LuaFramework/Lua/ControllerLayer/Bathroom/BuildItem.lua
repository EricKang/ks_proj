local BuildItem = {}

BuildItem.__index = BuildItem
local BaseBuildingDic = require "Config.BaseBuildingConfig"
local ItemDic = require "Config.ItemDic"
local BaseBuildingConfig = require("Config.BaseBuildingConfig")
function BuildItem:New(go, btc)
    local self = {}
    setmetatable(self, BuildItem)

    self.bathroom = btc

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform

    self.go_normal = tr:Find("normal").gameObject
    self.go_working = tr:Find("working").gameObject
    self.go_null = tr:Find("null").gameObject

    self.go_select = tr:Find("select").gameObject
    self.nullSelect = tr:Find("nullSelect").gameObject
    self.go_select:SetActive(false)
    self.nullSelect:SetActive(false)

    self.typeNow = 0
    self.itemIndex = 0

    --普通状态
    local tr_normal = self.go_normal.transform
    self.img1 = tr_normal:Find("img"):GetComponent("Image")
    self.title1 = tr_normal:Find("title"):GetComponent("Text")
    self.titleE1 = tr_normal:Find("tt"):GetComponent("Text")
    self.lv1 = tr_normal:Find("lv"):GetComponent("Text")
    self.redPoint = tr_normal:Find("redpoint").gameObject
    self:showRedPoint(false)
    
    --工作状态
    local tr_working = self.go_working.transform
    self.img2 = tr_working:Find("img"):GetComponent("Image")
    self.title2 = tr_working:Find("title"):GetComponent("Text")
    self.titleE2 = tr_working:Find("tt"):GetComponent("Text")
    self.no = tr_working:Find("no"):GetComponent("Text")
    self.time = tr_working:Find("time"):GetComponent("Text")
    self.finishBtn =
        tr_working:Find("btnfinish"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onFinishBtnClick()
        end
    )
    self.icon = tr_working:Find("btnfinish/icon"):GetComponent("Image")
    self.num = tr_working:Find("btnfinish/num"):GetComponent("Text")
    --空状态
    local tr_null = self.go_null.transform

    self:MakeSelect(false)
    self.id = 0

    self.selfBtn =
        tr:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onSelectBtnClick()
        end
    )

    self.Room = nil
    self.startTimeTs = 0
    self.cfg = nil

    self.leftBuildTime = 0
    self.leftBuildTimeMax = 0
    --local ld = self.root:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    --ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
    --ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    self.buildPriceItem = 0 --升级需要的物品
    self.buildPriceNum = 0 --升级需要的价格

    self.finishPriceItem = 0 --一键完成需要的价格
    self.finishPriceNum = 0 --一键完成需要的价格
    self.finishPriceNumNow = 0 --一键完成需要的当前价格

    self.isHaveGirl = false --是否已经有人
    self.isMaxLv = false --是否是最大等级

    self.IsSendQuest=false;

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    return self
end

--点击完成
function BuildItem:onSelectBtnClick()
    self.bathroom:SelectBuild(self)
    self:MakeSelect(true)
end

--点击完成
function BuildItem:onFinishBtnClick()
    local slot = {}
    local target = {}

    --快速升级
    local code = 8
    local tex = GetUITransTex(10039)
    --快速扩建
    if self.Room:getRoomLv() == 0 then
        code = 6
        tex = GetUITransTex(10336)
    end

    local num = self.finishPriceNumNow
    local name = ItemDic.instance():getItemCfgWithId(self.finishPriceItem).name

    local num2 = 0
    local it = GBIns.items[tostring(self.finishPriceItem)]
    if it ~= nil then
        num2 = it
    end

    if num > num2 then
        PopBox:ShowPopIDAddTex(20075, name)
        do
            return
        end
    end

    PopTalkBox:ShowContentWithIdAndItemifno4(
        10033,
        num,
        name,
        tex,
        "",
        function()
            self.Room:speedUp(
                function()
                    self.bathroom:RefeshBuild()
                    self.bathroom:SelectBuild(self)
                    self:MakeSelect(true)
                    -- print("一键完成成功")
                end,
                function()
                    -- print("一键完成失败")
                end
            )
        end
    )
end

function BuildItem:SetItemNo(no)
    self.no.text = "0" .. no
    self.itemIndex = no
end

function BuildItem:CheckCanUnlock()
    if #GBIns.room_list == 0 then
        return true
    end

    local maxId = GBIns.room_list[#GBIns.room_list].no
    if self.id - maxId > 1 then
        return false
    end
    return true
end

function BuildItem:SetItemId(id)
    -- print("id" .. id)
    self.id = id

    self.cfg = BaseBuildingDic.instance():getCfgWithId(self.id)
    local costStr = self.cfg["BuildingFun"][1].build_cost1
    local it = ConvertToItem(costStr)
    self.buildPriceItem = it[1] --升级需要的价格
    self.buildPriceNum = it[2] --升级需要的价格

    self.title1.text = self.cfg.name
    self.title2.text = self.cfg.name
end

function BuildItem:GetBathinfo()
    return self.Room.bathinfo
end
function BuildItem:GetMaxBathRoomNum()
    return self.Room:getMaxBathRoomNum()
end

function BuildItem:SetItem(room)
    self.nullSelect:SetActive(false)
    self.IsSendQuest=false;
    self.Room = room
    self.id = room.no

    self.title1.text = self.cfg.name
    self.title2.text = self.cfg.name
    
    self.lv1.text = "Lv" .. room.lv

    self:RefeshSkin();
    GBIns:ClearBathIndex()
    local needShowPoint = GBIns:checkIsHaveBathRedPointIndex() 
    if #needShowPoint~=nil and #needShowPoint~=0 then
        for k,v in pairs(needShowPoint) do
        if self.itemIndex ==v then
            self:showRedPoint(true)
            break
        else
            self:showRedPoint(false) 
        end
        end
    else
        self:showRedPoint(false)
    end  
 
      
 

    local lvNow = self.Room:getRoomLv()
    self.isMaxLv = false
    if lvNow == #self.cfg["BuildingFun"] then
        self.isMaxLv = true
    else
        local costStr = self.cfg["BuildingFun"][lvNow + 1].build_cost1
        local it = ConvertToItem(costStr)
        self.buildPriceItem = it[1] --升级需要的价格
        self.buildPriceNum = it[2] --升级需要的价格

        local costStr2 = self.cfg["BuildingFun"][lvNow + 1].build_cost2
        local it2 = ConvertToItem(costStr2)
        self.finishPriceItem = it2[1] --一键完成需要的价格
        self.finishPriceNum = it2[2] --一键完成需要的价格
        local jo = ItemDic.instance():getItemCfgWithId(self.finishPriceItem)
        self.icon.sprite = DD.SkillAtlas:get_Item(jo.icon)
    end

    --池子

    local pool = self.Room;
    self.isHaveGirl=false;
    if pool.bathinfo and table.length(pool.bathinfo) > 0 then
        self.isHaveGirl= true
    end
    --倒计时
    local ts = self.Room:getBuildLeftTime()
    self.startTimeTs = ts
    if self.startTimeTs ~= 0 then
        self:SetWorking()
    else
        self:SetNormal()
    end
end

--刷新
function BuildItem:RefeshSkin()
    local skinId=2001;
    if self.Room.skin>0 then
        skinId=self.Room.skin;
    end
    local img_name="bathSmall"..skinId;
    local img_name2="bathSmall"..skinId.."_2";
    local sp = LG.AssetMgr.LoadAbSprite("eventbanner_"..img_name, img_name, "EventBanner")
    if sp then
        self.img1.sprite= sp
    end
    local sp2 = LG.AssetMgr.LoadAbSprite("eventbanner_"..img_name2, img_name2, "EventBanner")
    if sp2 then
        self.img2.sprite= sp2
    end
end


--刷新
function BuildItem:onUpdate( )
    self:RefeshLeftTime();
end


function BuildItem:SetLeftTime()
    if self.typeNow == 2 then
        local lv = self.Room:getRoomLv() + 1

        local cfg2 = self.cfg["BuildingFun"][lv]
        local buildTime = cfg2.build_time

        self.leftBuildTimeMax = buildTime;



        local buildCfg = BaseBuildingConfig.instance():getCfgWithId(self.Room.no);
        if self.Room.lv== #buildCfg.BuildingFun then
            self.buildTime=0
        else
            self.buildTime=buildCfg.BuildingFun[self.Room.lv + 1].build_time;
        end
 

    end
end

function BuildItem:RefeshLeftTime()
    if self.typeNow == 2 then


        if not self.IsSendQuest then

            local bt = GBIns:GetServerTime() -  self.Room.buildtime;
            self.leftBuildTime = self.buildTime-bt;

            self.leftBuildTime = self.leftBuildTime - 1
            if self.leftBuildTime <= 0 then
                self.leftBuildTime = 0
                self.IsSendQuest=true;
                self.Room:speedUp(
                function()
                    self.bathroom:RefeshBuild()
                    self.bathroom:SelectBuild(self)
                    self:MakeSelect(true)
                    -- print("一键完成成功")
                end,
                function()
                    -- print("一键完成失败")
                    self.bathroom:RefeshBuild()
                    self.bathroom:SelectBuild(self)
                end
                )
            end

            self.finishPriceNumNow = math.ceil(self.leftBuildTime / self.leftBuildTimeMax * self.finishPriceNum)
            self.num.text = self.finishPriceNumNow

            self.time.text = timestampToDate(self.leftBuildTime)

        end
    end
end

function BuildItem:showRedPoint(b)
    self.redPoint:SetActive(b)
end



function BuildItem:SetNull()
    self.go_normal:SetActive(false)
    self.go_working:SetActive(false)
    self.go_null:SetActive(true)
    self.typeNow = 0
end

function BuildItem:SetNormal()
    self.go_normal:SetActive(true)
    self.go_working:SetActive(false)
    self.go_null:SetActive(false)
    self.typeNow = 1
end

function BuildItem:SetWorking()
    self.go_normal:SetActive(false)
    self.go_working:SetActive(true)
    self.go_null:SetActive(false)
    self.typeNow = 2
end

function BuildItem:MakeSelect(b)
    if self.typeNow == 0 then
        self.nullSelect:SetActive(b)
    else
        self.go_select:SetActive(b)
    end
    -- if b then
    --     self.transform.localScale = Vector3(1, 1, 1)
    -- else
    --     self.transform.localScale = Vector3(1, 1, 1)
    -- end
end

return BuildItem
