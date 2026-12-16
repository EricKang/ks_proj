local LvUpQuestBox = {}


LvUpQuestBox.__index = LvUpQuestBox

function LvUpQuestBox:New(transform, afterGet) 
    local self = {};    
    setmetatable(self, LvUpQuestBox);

    self.transform = transform;
    self.gameObject = transform.gameObject
    self.afterGet = afterGet

    local btn = transform:GetComponent("JButton")
    btn:SetOnClickLuaCallback(handler(self, self.onClick))
    btn:SetOnLongPressDownLuaCallback(handler(self, self.onLongPress))

    self.go_light = transform:Find("bg2").gameObject;
    self.go_light:SetActive(false);

    self.go_ps = transform:Find("baoxiang_effect").gameObject;
    self.go_ps:SetActive(false);

    self.texNum = transform:Find("num"):GetComponent("Text")
    self.img = transform:Find("reimg"):GetComponent("Image")
    self.spriteClose = self.img.sprite
    self.spriteOpen = transform:Find("img_open"):GetComponent("Image").sprite
    return self;
end

function LvUpQuestBox:setItem(cfg)
    self.cfg = cfg;
    self.cond = cfg.goal_val
    self.texNum.text = cfg.goal_val;
    self:refreshState()
end

function LvUpQuestBox:refreshState( )
    local dailyPt = GBIns.quest_growup;
    self.go_ps:SetActive(false);
    if dailyPt < self.cond then
        self.go_light:SetActive(false);
        self.img.sprite = self.spriteClose
    elseif GBIns:canLvUpQuestBoxGet(self.cond) then
        self.go_light:SetActive(true);
        self.img.sprite = self.spriteClose
        self.go_ps:SetActive(true);
    else
        self.go_light:SetActive(true);
        self.img.sprite = self.spriteOpen
    end
    
end

function LvUpQuestBox:onClick()
    -- 0:未达成 1：已达成，未领取，2：已领取
    local dailyPt = GBIns.quest_growup;
    if dailyPt < self.cond then
        print("can't get it")
        PopBox:ShowPopID(20084)
    elseif GBIns:canLvUpQuestBoxGet(self.cond) then
        GBIns:getLvUpQuestReward(self.cond, function(data)
            if self.afterGet then
                self.afterGet()
            end
            self.img.sprite = self.spriteOpen
            self.go_ps:SetActive(false);
        end,function ( )
            
        end)
    else
        PopBox:ShowPopID(20083)
    end
end

function LvUpQuestBox:onLongPress( )
    print("on lv up quest box long press")
    local items = JS2Items(self.cfg.rewards)
    PopTalkBox:ShowItems(items,0)
end

return LvUpQuestBox