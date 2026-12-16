local PackageShopItem = {}

PackageShopItem.__index = PackageShopItem

local ItemDic = require "Config.ItemDic"
local SimpleItem = import("..Bag.SimpleItem")
local PurchaseConfig = import("Config.PurchaseConfig")
local ShopConfig = import("Config.ShopConfig")
local StageConfig = import("Config.StageConfig")

function PackageShopItem:Init()
    if self.isInited then
        return
    end

    self.isInited = true

    self.Item = Util.FindChild(self.transform, "SmallItem")
    self.icon = self.transform:Find("SmallItem/img"):GetComponent("Image")
    self.num = self.transform:Find("SmallItem/num"):GetComponent("Text")
    self.name = self.transform:Find("SmallItem/name"):GetComponent("Text")

    self.Chance = Util.FindChild(self.transform, "times"):GetComponent("Text")

    self.OldPrice = Util.FindChild(self.transform, "oldPrice"):GetComponent("Text")
    self.Price = Util.FindChild(self.transform, "price"):GetComponent("Text")
    self.Priceicon = Util.FindChild(self.transform, "priceicon"):GetComponent("Image")


    self.bg2 = self.transform:Find("bg2").gameObject
    self.bg3 = self.transform:Find("bg3").gameObject

    self.new = self.transform:Find("new").gameObject
    self.off = self.transform:Find("off").gameObject
    self.offNum = self.transform:Find("off/t"):GetComponent("Text")
    self.clear = self.transform:Find("clear").gameObject
    self.clear2 = self.transform:Find("clear2").gameObject
    self.lock = self.transform:Find("lock").gameObject
    self.lockTxt = self.transform:Find("lock/txt"):GetComponent("Text")

    self.noTimeLimitGo = self.transform:Find("null2").gameObject
    self.timeLimitGo = self.transform:Find("xiangou").gameObject
    self.timeLimitTxt = self.transform:Find("xiangou/time"):GetComponent("Text")

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
        function()

            if self.onClick ~= nil then
                if self:checkCanBuy() then
                    self.onClick(self)
                else
                    print("You can't buy it" .. self.ItemId)
                end
            end

        end
    )

    self.gameObject:SetActive(true)
    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
end

function PackageShopItem:New(tr, onclick)
    local self = {}
    setmetatable(self, PackageShopItem)
    self.transform = tr
    self.gameObject = tr.gameObject
    self:setClickEvent(onclick)

    self:Init()

    return self
end

function PackageShopItem:CheckDisCount(data)
    --打折
    self.OldPrice.gameObject:SetActive(false);
    self.off.gameObject:SetActive(false);
    if data.discount >0 then
        --向下取整


        --打折时间
        local cfg = PurchaseConfig.instance():getItemCfgWithId(data.stock_id)
        local starTime=cfg.discount_start;
        local endTime=cfg.discount_end;
        local serverTime=GBIns:GetServerTime();
        if starTime==nil or endTime==nil or starTime=="" or endTime=="" or  (serverTime>=starTime and serverTime<=endTime) then
            self.OldPrice.gameObject:SetActive(true);
            self.off.gameObject:SetActive(true);

            local dis=data.discount/10;
            self.offNum.text= (dis*10).."%".."\n".."OFF"

            --没有道具购买项
           -- if cfg.cost_pay == nil then
             --   cfg.cost_pay =0;
            --end

            if cfg.cost_pay ~= nil then

                self.OldPrice.text= cfg.cost_pay;
                self.Price.text = math.floor(cfg.cost_pay *data.discount/100);
                
            else
                local costItem = cfg.Costs[1]
                if costItem == nil then
                    self.Priceicon.gameObject:SetActive(false)
                    cfg.cost_pay =0;
                    self.Price.text = CASHTAG .. cfg.cost_pay
            
                    if cfg.cost_pay==0 then
                        self.Price.text =GetUITransTex(10137);
                        self.bg2:SetActive(false);
                        self.bg3:SetActive(true);
                    end
                else
                    local IJO = ItemDic.instance():getItemCfgWithId(costItem.id)
                    if IJO then
                        self.Priceicon.sprite = DD.SkillAtlas[IJO.icon]
                    end
                    self.Price.text = math.floor(costItem.count *data.discount/100);
                    self.OldPrice.text= costItem.count;
                end
            end

        end
    end

    self.discount=data.discount;
end

function PackageShopItem:refreshMe(data)
    self:toInitState()

    self.data = data
    self.ItemId = data.stock_id
    self.itype = 0
    self.unlockCond = 0

    local cfg = PurchaseConfig.instance():getItemCfgWithId(data.stock_id)
    self.PJO = cfg

    if cfg.pack ~= 1 then
        local item = cfg.Items[1]
        local itemid = item.id
        --logError(itemid);
        local count = item.count
        self.num.gameObject:SetActive(true)
        local bi = SimpleItem:SetItem(self.Item, count, itemid)
    else
        self.icon.sprite = DD.SkillAtlas[cfg.icon]
        self.num.gameObject:SetActive(false)
        self.name.text = cfg.name
    end

    --没有道具购买项
    --if cfg.cost_pay == nil then
    --    cfg.cost_pay =0;
    --end

    
    self.bg2:SetActive(true);
    self.bg3:SetActive(false);

    if cfg.cost_pay ~= nil then
        self.Priceicon.gameObject:SetActive(false)
        self.Price.text = CASHTAG .. cfg.cost_pay

        if cfg.cost_pay==0 then
            self.Price.text =GetUITransTex(10137);
            self.bg2:SetActive(false);
            self.bg3:SetActive(true);
        end
    else
        local costItem = cfg.Costs[1]
        if costItem == nil then
            self.Priceicon.gameObject:SetActive(false)
            cfg.cost_pay =0;
            self.Price.text = CASHTAG .. cfg.cost_pay
    
            if cfg.cost_pay==0 then
                self.Price.text =GetUITransTex(10137);
                self.bg2:SetActive(false);
                self.bg3:SetActive(true);
            end
        else
            local IJO = ItemDic.instance():getItemCfgWithId(costItem.id)
            if IJO then
                self.Priceicon.sprite = DD.SkillAtlas[IJO.icon]
            end
            self.Price.text = costItem.count
        end
    end

    self.lock:SetActive(false)
    self.clear:SetActive(false)
    self.clear2:SetActive(false)
    self.off:SetActive(false)
    self.OldPrice.gameObject:SetActive(false)
    self.new:SetActive(false)

    --随关卡解锁
    if cfg.par~= nil and cfg.par~= "" then
        self.unlockCond=cfg.par
        --解锁礼包
        if GBIns:IsStageDone(cfg.par) then
            isUnlock = false
            self.lock:SetActive(true)
            local stageCfg = StageConfig.instance():getCfgWithId(self.unlockCond)
            local ch = math.floor(tonumber(self.unlockCond) / 100)
            local st = tonumber(self.unlockCond) % 100
            self.lockTxt.text = string.format(GetUITransTex(10744), ch .. "-" .. st)
        else
            isUnlock = true
            self.lock:SetActive(false)
        end
    else
        --免费礼包
        isUnlock = true
        self.lock:SetActive(false)
    end




    local leftTime = 0
    -- local shopStock = GBIns:getShop
    if cfg.times == nil or cfg.times == 0 then
        --无购买次数限制
    else
        leftTime = cfg.times - self.data.buy_cnt
        if isUnlock then
            if leftTime <= 0 then
                if cfg.cost_pay==0 then
                    self.clear2:SetActive(true)
                else
                    self.clear:SetActive(true)
                end
            else
                self.clear:SetActive(false)
                self.clear2:SetActive(false)
            end
        end
    end

    --logError(cfg.name.."_"..self.data.buy_cnt.."/"..cfg.times);

    if leftTime < 0 then
        leftTime = 0
    end

    local colorStr = "<color=#00ff00>"
    if leftTime == 0 then
        colorStr = "<color=#ff0000>"
    end

    if cfg.stock == 0 or cfg.stock == nil then
        -- self.tbg:SetActive(false)
        self.Chance.text = ""
    elseif cfg.stock == 1 then
        local tt = colorStr .. leftTime .. "</color>/" .. cfg.times
        self.Chance.text = string.format(GetUITransTex(10145), tt)
    elseif cfg.stock == 2 then
        local tt = colorStr .. leftTime .. "</color>/" .. cfg.times
        self.Chance.text = string.format(GetUITransTex(10146), tt)
    elseif cfg.stock == 3 then
        local tt = colorStr .. leftTime .. "</color>/" .. cfg.times
        self.Chance.text = string.format(GetUITransTex(10147), tt)
    elseif cfg.stock == 4 then
        local tt = colorStr .. leftTime .. "</color>/" .. cfg.times
        self.Chance.text = string.format(GetUITransTex(10148), tt)
    elseif cfg.stock == 5 then
        self.Chance.text = GetUITransTex(10191) .. ":" .. colorStr .. leftTime .. "</color>/" .. cfg.times
    end

    --打折信息
    self:CheckDisCount(data);
end

function PackageShopItem:setClickEvent(func)
    self.onClick = func
end

function PackageShopItem:checkCanBuy()

    local cfg = PurchaseConfig.instance():getItemCfgWithId(self.data.stock_id)
    if cfg then
        if self.unlockCond ~= 0 then
            if GBIns:IsStageDone(self.unlockCond) then
                return false
            end
        end

        if cfg.times == nil or cfg.times == 0 then
            return true
        else
            local leftTime = cfg.times - self.data.buy_cnt
            if leftTime <= 0 then
                return false
            else
                return true
            end
        end
    else
        return false
    end
end



function PackageShopItem:toInitState()
    self.Priceicon.gameObject:SetActive(true)
    self.Price.gameObject:SetActive(true)

    self.icon.sprite = nil
    self.Chance.text = ""

    self.leftDay = 0
    self.lastCheck = 0

    self.lock:SetActive(false)
    self.clear:SetActive(false)
    self.clear2:SetActive(false)
    self.off:SetActive(false)
    self.OldPrice.gameObject:SetActive(false)
    self.new:SetActive(false)

    self.noTimeLimitGo:SetActive(true)
    self.timeLimitGo:SetActive(false)
end

function PackageShopItem:onUpdate()
    if not self.gameObject.activeSelf then
        return
    end

    local now = GBIns:GetServerTime()
    if self.lastCheck == now then
        return
    end
    self.lastCheck = now
    if self.itype == 1 then
        if self.data.expireTime ~= nil then
            self.timeLimitGo:SetActive(true)
            self.noTimeLimitGo:SetActive(false)
            local left = self.data.expireTime - now

            if left <= 0 then
                self.gameObject:SetActive(false)
            end

            local rs = timestamp2Common(left)
            local str = ""
            if rs.day == self.leftDay and rs.day > 0 then
                return
            end

            self.leftDay = rs.day
            if rs.day < 1 then
                str = formatNum(rs.hour) .. ":" .. formatNum(rs.minute) .. ":" .. formatNum(rs.second)
            else
                str = string.format(GetUITransTex(10655), rs.day)
            end
            if str ~= self.timeLimitTxt.text then
                self.timeLimitTxt.text = str
            end
        else
            self.timeLimitGo:SetActive(false)
            self.noTimeLimitGo:SetActive(true)
        end
    else
        self.noTimeLimitGo:SetActive(true)
        self.timeLimitGo:SetActive(false)
    end
end

return PackageShopItem
