local PraDailyBox = {}


PraDailyBox.__index = PraDailyBox

function PraDailyBox:New(transform, afterGet) 
    local self = {};    
    setmetatable(self, PraDailyBox);

    self.transform = transform;
    self.gameObject = transform.gameObject
    self.afterGet = afterGet

    local btn = transform:GetComponent("JButton")
    btn:SetOnClickLuaCallback(handler(self, self.onClick))

    self.texNum = transform:Find("num"):GetComponent("Text")
    self.img = transform:Find("reimg"):GetComponent("Image")
    self.spriteClose = self.img.sprite
    self.spriteOpen = transform:Find("img_open"):GetComponent("Image").sprite
    self.redPoint = transform:Find("redPoint").gameObject
    self.redPoint:SetActive(false)
    return self;
end

function PraDailyBox:setItem(cfg)
    self.cfg = cfg;
    self.id = cfg.id;
    self.cond = cfg.cond
    self.texNum.text = cfg.cond;
    self:refreshState()
end

function PraDailyBox:refreshState( )
    local dailyPt = GBIns.dailyPt;
    if dailyPt < self.cond then
        self.img.sprite = self.spriteClose
        self.redPoint:SetActive(false)
    elseif GBIns:canDailyBoxGet(self.id - 1) then
        self.img.sprite = self.spriteClose
        self.redPoint:SetActive(true)
    else
        self.img.sprite = self.spriteOpen
        self.redPoint:SetActive(false)
    end
    
end

function PraDailyBox:onClick()
    -- 0:未达成 1：已达成，未领取，2：已领取
    local dailyPt = GBIns.dailyPt;
    if dailyPt < self.cond then
        print("can't get it")
        PopBox:ShowPopID(20084)
    elseif GBIns:canDailyBoxGet(self.id - 1) then
        GBIns:getAsynWinPtReward(self.id - 1, function(data)
            if self.afterGet then
                self.afterGet()
            end
            self.img.sprite = self.spriteOpen
            self.redPoint:SetActive(false)
            PopRewardBox:ShowPopItems(data)
           
        end)
    else
        PopBox:ShowPopID(20083)
    end
end

return PraDailyBox