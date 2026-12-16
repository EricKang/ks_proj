local ComponentBase = import("Others.ComponentBase")
local ItemDic = import("Config.ItemDic")
local TowerItem = {}

TowerItem.__index = TowerItem

function TowerItem:New(tr, towerController,ismid)
    local self = ComponentBase:New(tr, "TowerItem")
    local super_mt = getmetatable(self)
    -- 当方法在子类中查询不到时，再去父类中去查找。
    setmetatable(TowerItem, super_mt)
    -- 这样设置后，可以通过self.super.method(self, ...) 调用父类的已被覆盖的方法。
    self.super = setmetatable({}, super_mt)

    setmetatable(self, TowerItem)

    self.towerController = towerController

    self.img = self.transform:Find("content/b2"):GetComponent("Image")
    self.go_its = {}
    self.go_effs = {}
    self.t_floor = {}
    for i = 1, 3 do
        local go = self.transform:Find("TbInfo"..i).gameObject;
        table.insert(self.go_its, go)

        if self.transform:Find("eff_mid"..i) ~= nil then
            local go2 = self.transform:Find("eff_mid"..i).gameObject;
            table.insert(self.go_effs, go2)
        end

        go.transform:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onItemClick));

        local tt = self.transform:Find(string.format("TbInfo%d/title", i)):GetComponent("Text");
        table.insert(self.t_floor, tt);
    end

    if self.transform:Find("TbInfo1/left") ~= nil then
        self.leftTimes = self.transform:Find("TbInfo1/left"):GetComponent("Text");
    end

    if self.transform:Find("TbInfo3/ic") ~= nil then
        
    end
    self.icon = self.transform:Find("TbInfo3/icon/ic"):GetComponent("Image");
    self.num = self.transform:Find("TbInfo3/icon/num"):GetComponent("Text");

    self.IsMid=ismid;

    return self
end

function TowerItem:InitTower(stage)
    self.stageJo = stage;
    self.Type = stage.type;
    self.StageId = stage.stageid
    --print("towerMid"..self.Type)
    if self.IsMid then
        self.img.sprite = DD.Atlas["towerMid"..self.Type];
    end

    for i, v in ipairs(self.t_floor) do
        
        v.text =""..stage.id.. GetUITransTex(10510);

        self.go_its[i]:SetActive(false);
    end

    for i, v in ipairs(self.go_effs) do
        v:SetActive(false)
    end


    if self.Type == 1 then
        if #self.go_effs > 0 then
            self.go_effs[1]:SetActive(true);
        end
    elseif self.Type == 2 then
        if #self.go_effs > 0 then
            self.go_effs[2]:SetActive(true);
        end

    elseif self.Type == 3 then
        if #self.go_effs > 0 then
            self.go_effs[3]:SetActive(true);
        end
    end


end

function TowerItem:onItemClick()
    if self.Type == 1 then

        local stages=string.split(self.StageId,"|");
        local stageid=tonumber(stages[GBIns.tower.attribute]);

        self.towerController.EDPanel:SetStageInfo(stageid)
                    --返回键注册
                    DD:AddBackBtn(function (  )
                        self.towerController.EDPanel:OnHideInfoClick()
                    end);
        self.towerController.EDPanel:ShowInfo(true)
    elseif self.Type == 2 then
        PopTalkBox:ShowBuff(self.stageJo.buff, handler(self, self.AfterChooseBuff))
    elseif self.Type == 3 then
        local onloading = function()
        end

        if not self.canGet then
            PopBox:ShowPopID(20084);
            do return end
        end


        local onsuccess = function(data)
            local rewardstr = self.stageJo.rewards
            local arr = JSToItemArr(rewardstr)
            local rewards = {}
            for i, v in ipairs(arr) do
                rewards[""..v.itemId] = v.count
            end
            
            PopRewardBox:ShowPopItems({rewards = rewards})
            self.towerController.EDPanel:RefeshTowers()
        end

        local onfaild = function()
        end

        GBIns:getTowerReward(onloading, onsuccess, onfaild)
        -- onsuccess()
    end
end

function TowerItem:AfterChooseBuff( )
    if PopTalkBox.ChooseBuffIndex > 0 then
        local onloading = function()
        end

        local onsuccess = function()
            self.towerController.EDPanel:RefeshTowers()
        end

        local onfaild = function()
        end
        GBIns:chooseTowerBuff(onloading, onsuccess, onfaild, PopTalkBox.ChooseBuffIndex)
        -- onsuccess()
    end
end

function TowerItem:Hide( )
    for i, v in ipairs(self.go_its) do
        v:SetActive(false)
    end

    for i, v in ipairs(self.go_effs) do
        v:SetActive(false)
    end
end

function TowerItem:SetTower( )
    self.canGet=false;
    if self.stageJo.id == GBIns:getTowerLevel() + 1 then
        if self.Type == 1 then
            if self.leftTimes ~= nil then
                local canFail = GBIns:getTowerCanFail()
                if canFail < 10 then
                    canFail = "0"..canFail;
                end
                self.leftTimes.text = GetUITransTex(10405).."x<color=#00FF00FF>"..canFail.."</color>"
                self.leftTimes.text=""--去掉剩余失败次数
            end
           

            if #self.go_effs > 0 then
                self.go_effs[1]:SetActive(true);
            end

            self.go_its[1]:SetActive(true);
        elseif self.Type == 2 then
            if #self.go_effs > 0 then
                self.go_effs[2]:SetActive(true);
            end

            self.go_its[2]:SetActive(true);
        elseif self.Type == 3 then
            if #self.go_effs > 0 then
                self.go_effs[3]:SetActive(true);
            end

            local reward=self.stageJo.rewards;

            local str = string.gsub(reward, "{", "")
            str = string.gsub(str, "}", "")
            local src_arr = string.split(str, "|")

            local itemJo=ItemDic.instance():getItemCfgWithId(src_arr[1]);
            self.icon.sprite = DD.SkillAtlas[itemJo.icon]
            self.num.text=src_arr[2];


            self.go_its[3]:SetActive(true);
            self.canGet=true;
        end
    elseif self.stageJo.id >GBIns:getTowerMaxLevel( ) then
        
        for i, v in ipairs(self.go_effs) do
            v:SetActive(false)
        end
        
        if self.Type == 3 then

            if #self.go_effs > 0 then
                --self.go_effs[3]:SetActive(true);
            end

            local reward=self.stageJo.rewards;

            local str = string.gsub(reward, "{", "")
            str = string.gsub(str, "}", "")
            local src_arr = string.split(str, "|")

            local itemJo=ItemDic.instance():getItemCfgWithId(src_arr[1]);
            self.icon.sprite = DD.SkillAtlas[itemJo.icon]
            self.num.text=src_arr[2];


            self.go_its[3]:SetActive(true);
        end
    else
        self:Hide( )
    end
end

return TowerItem
