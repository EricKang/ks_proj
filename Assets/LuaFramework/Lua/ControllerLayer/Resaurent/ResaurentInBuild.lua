local ResaurentInBuild = {}

ResaurentInBuild.__index = ResaurentInBuild
local BaseBuildingDic = require "Config.BaseBuildingConfig"
local ItemDic = require "Config.ItemDic"
local BaseBuildingConfig = require("Config.BaseBuildingConfig")
function ResaurentInBuild:New(go, rc)
    local self = {}
    setmetatable(self, ResaurentInBuild)

    self.resaurentCtrl=rc;

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform


    --工作状态
    local tr_working = self.transform:Find("working");
    self.time = tr_working:Find("time"):GetComponent("Text")
    self.finishBtn =
        tr_working:Find("btnfinish"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onFinishBtnClick()
        end
    )
    self.icon = tr_working:Find("btnfinish/icon"):GetComponent("Image")
    self.num = tr_working:Find("btnfinish/num"):GetComponent("Text")
    
  




    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    self.gameObject:SetActive(false);

    return self
end


--点击完成
function ResaurentInBuild:onFinishBtnClick()


    --快速升级
    local tex = GetUITransTex(10039)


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
            self:SpeedUpResaurent();
        end
    )
end

function ResaurentInBuild:SpeedUpResaurent()
    GBIns:speedUpResaurent(self.resaurentInfo.rno,
        function()
            self:Show(false);
            self.resaurentCtrl:GetResaurentInfo();
            -- print("一键完成成功")
        end,
        function()
            -- print("一键完成失败")
            self.IsSendQuest=false;
        end
    )
end


function ResaurentInBuild:InitTime()
    self.resaurentInfo=self.resaurentCtrl.resaurentInfo;
    self.cfg = BaseBuildingDic.instance():getCfgWithId(self.resaurentInfo.rno)
    self.lvNow=self.resaurentInfo.lv;
    self.needBuildTime = self.cfg["BuildingFun"][self.lvNow+1].build_time
    self.leftBuildTimeMax = self.needBuildTime;
    self.leftBuildTime = 0
    self.status = self.resaurentInfo.status;
    self.buildtime = self.resaurentInfo.buildtime;
    self.startTimeTs = 0

end

function ResaurentInBuild:IsNeedBuild()
    self.resaurentInfo=self.resaurentCtrl.resaurentInfo;
    self.cfg = BaseBuildingDic.instance():getCfgWithId(self.resaurentInfo.rno)
    if self.resaurentInfo.lv>=#self.cfg["BuildingFun"] then
        return false;
    end

    self:InitTime();
   if self.resaurentInfo.status == 0 then
        --倒计时
        local bt = GBIns:GetServerTime() -  self.buildtime;
        self.leftBuildTime = self.needBuildTime-bt;
        if self.leftBuildTime  ~= 0 then
            self:Show(true)
            return true;
        end
    end

    return false;
end

function ResaurentInBuild:Show(b)
    self.gameObject:SetActive(b);
    if b then

        self:InitTime();

        
        local costStr2 = self.cfg["BuildingFun"][self.lvNow+1].build_cost2
        local it2 = ConvertToItem(costStr2)
        self.finishPriceItem = it2[1] --一键完成需要的价格
        self.finishPriceNum = it2[2] --一键完成需要的价格
        local jo = ItemDic.instance():getItemCfgWithId(self.finishPriceItem)
        self.icon.sprite = DD.SkillAtlas:get_Item(jo.icon)
    

        self.finishPriceNumNow = 0 --一键完成需要的当前价格


        self.IsSendQuest=false;
    end
end




--刷新
function ResaurentInBuild:onUpdate( )
    self:RefeshLeftTime( );
end



function ResaurentInBuild:RefeshLeftTime()

    if not self.IsSendQuest then

        local bt = GBIns:GetServerTime() -  self.buildtime;
        self.leftBuildTime = self.needBuildTime-bt;

        self.leftBuildTime = self.leftBuildTime - 1
        if self.leftBuildTime <= 0 then
            self.leftBuildTime = 0
            self.IsSendQuest=true;
            self:SpeedUpResaurent();
        end

        self.finishPriceNumNow = math.ceil(self.leftBuildTime / self.leftBuildTimeMax * self.finishPriceNum)
        self.num.text = self.finishPriceNumNow

        self.time.text = timestampToDate(self.leftBuildTime)

    end

end



return ResaurentInBuild
