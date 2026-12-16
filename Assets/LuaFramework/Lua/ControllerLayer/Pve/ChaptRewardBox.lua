local ChaptRewardBox = {}


ChaptRewardBox.__index = ChaptRewardBox



function ChaptRewardBox:New(transform, afterGet) 
    local self = {};    
    setmetatable(self, ChaptRewardBox);

    self.transform = transform;
    self.gameObject = transform.gameObject
    self.afterGet = afterGet

    local btn = transform:GetComponent("JButton")
    btn:SetOnClickLuaCallback(handler(self, self.onClick))
    btn:SetOnLongPressDownLuaCallback(handler(self, self.onLongPress))

    self.go_light = transform:Find("light").gameObject;
    self.go_light:SetActive(false);

    self.texNum = transform:Find("num"):GetComponent("Text")
    self.img = transform:Find("reimg"):GetComponent("Image")
    self.spriteClose = self.img.sprite
    self.spriteOpen = transform:Find("img_open"):GetComponent("Image").sprite
    return self;
end

function ChaptRewardBox:setItem(cfg,dailyPt,chaptId)
    self.chaptId=chaptId;
    self.cfg = cfg;
    self.cond = cfg.goal_val
    self.texNum.text = cfg.goal_val;
    self.dailyPt=dailyPt;
    self:refreshState()
end

function ChaptRewardBox:refreshState( )



    if self.dailyPt < self.cond then
        self.go_light:SetActive(false);
        self.img.sprite = self.spriteClose
    elseif not GBIns:CheckGetReward(self.chaptId,self.cond) then
        self.go_light:SetActive(true);
        self.img.sprite = self.spriteClose
    else
        self.go_light:SetActive(false);
        self.img.sprite = self.spriteOpen
    end
    
end

function ChaptRewardBox:onClick()
    -- 0:未达成 1：已达成，未领取，2：已领取
    if self.dailyPt < self.cond then
        print("can't get it")
        --PopBox:ShowPopID(20084)
        local items = JS2Items(self.cfg.rewards)
        PopTalkBox:ShowItems(items,0)
    elseif not GBIns:CheckGetReward(self.chaptId,self.cond) then
        local items = JS2Items(self.cfg.rewards)
        PopTalkBox:ShowItems(items,1,function (  )
            GBIns:getChapterStarRewards(self.chaptId,self.cond, function(data)
                if self.afterGet then
                    self.afterGet()
                end
                self.img.sprite = self.spriteOpen
                self.go_light:SetActive(false);
            end,function ( )
                
            end)
        end)


    else
        PopBox:ShowPopID(20083)
    end
end

function ChaptRewardBox:onLongPress( )
    print("on lv up quest box long press")
    local items = JS2Items(self.cfg.rewards)
    PopTalkBox:ShowItems(items,0)
end

return ChaptRewardBox