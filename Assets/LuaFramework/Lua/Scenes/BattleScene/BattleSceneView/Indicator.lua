local Indicator = {}


Indicator.__index = Indicator

function Indicator:New(hero, go, onclick) 
    local self = {};    
    setmetatable(self, Indicator);

    self.hero = hero
    self.dir = 0
    local heroid = hero.id

    self.gameObject = go
    self.transform = go.transform
    local _tr = go.transform
    _tr:GetComponent("JButton"):SetOnClickLuaCallback(function()
        onclick(hero)
    end)
    self.arrowPivot = _tr:Find("arrowPivot")
    local headImg = _tr:Find("headBot/headIcon"):GetComponent("Image")
    self.hpBar = _tr:Find("hpBot/hp"):GetComponent("Image")
    local skin = "";
    -- if hero.skin > 0 then
    --     skin = "_" .. hero.skin;
    -- end
    local spID = "tx_" .. heroid .. "_1";
    headImg.sprite = DD.HeroAtlas[spID]

    self.gameObject:SetActive(false)

    return self;
end

function Indicator:SetActive(dir, parent)
    if self.dir ~= dir and not self.hero:isDead() then
        self.dir = dir
        if dir == 0 then
            self.gameObject:SetActive(false)
        else
            self.gameObject:SetActive(true)
    
            self.arrowPivot.localEulerAngles = Vector3(0, 0, (dir - 1) * 90)
            self.transform:SetParent(parent)
        end
    end
end

function Indicator:syncHp(per)
    if (self.hpTw ~= nil) then
        self.hpTw:Kill()
        self.hpTw = nil
    end
    self.hpTw = self.hpBar:DOFillAmount(per,0.2)
    if per >= 0.7 then
        self.hpBar.color = Color(0.24, 1, 0.61)
    elseif per >=0.3 then
        self.hpBar.color = Color(0.97, 0.99, 0.36)
    else
        self.hpBar.color = Color(0.97, 0.15, 0.35)
    end
end

return Indicator