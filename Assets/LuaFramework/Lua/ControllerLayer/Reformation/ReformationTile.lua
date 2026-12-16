local ReformationTile = {}

ReformationTile.__index = ReformationTile

local LuaResManager = require("Utils.LuaResManager");

function ReformationTile:New(x, y, tr)
    local self = {}
    setmetatable(self, ReformationTile)

    self.x = x
    self.y = y

    self.gameObject = tr.gameObject
    self.transform = tr
    -- self.head = self.transform:Find("headImg").gameObject
    -- self.headImg = self.head:GetComponent("Image")

    -- self.bg = self.transform:Find("bg").gameObject

    self.btn = self.gameObject:GetComponent("JButton")
    self:setHero(0)

    return self
end

function ReformationTile:initPosition()
    local v2 = self:getPosWithXY(self.x, self.y)
    self.gameObject.transform.localPosition = Vector3(v2.x, v2.y, v2.z)
end

function ReformationTile:setHero(heroId)
    self.UnitID = heroId
    -- if heroId ~= nil and heroId > 0 then
    --     self.head:SetActive(true)
    --     self.bg:SetActive(false)
    --     self.headImg.sprite = self:getHeadIcon()
    --     self.btn.enabled = true
    --     self:loadHero(heroId)
    -- else
    --     self.headImg.sprite = nil
    --     self.head:SetActive(false)
    --     self.bg:SetActive(true)
    --     self.btn.enabled = false
    --     if self.goHero ~= nil then
    --         destroy(self.goHero)
    --     end
    --     self.goHero = nil
    -- end
end

function ReformationTile:loadHero(heroId)
    if self.goHero ~= nil then
        destroy(self.goHero)
        self.goHero = nil
    end
    self.goHero = GameObject.Instantiate(LG.AssetMgr.LoadBattleHero(heroId));
    self.goHero.transform:SetParent(self.transform, false)
    self.goHero.transform:SetAsFirstSibling();
    self.goHero.transform.localPosition = Vector3(0, -39 , 0);
    self.goHero.transform.localScale = Vector3(80, 80, 1);
    self.goHero.transform.localEulerAngles = Vector3(0, 180, 0)
    local Spine = self.goHero.transform:Find("Spine"):GetComponent("SkeletonAnimation");
    Spine:GetComponent("Renderer").sortingOrder = 12 + (4 - self.y);
    self.goHero.transform:Find("Shadow"):GetComponent("SpriteRenderer").sortingOrder = 12 + (4 - self.y);
end

function ReformationTile:getHeadIcon(_SKIN)
    local skin = ""

    if self.UnitID <= 20000 then
        --pvprank才填写这个参数
        if type(_SKIN) == "number" then
            if _SKIN > 0 then
                skin = "_" .. _SKIN
            end
        else
            local hero = GBIns:getHeroWithHeroId(self.UnitID)
            if hero then
                if hero.skin > 0 then
                    skin = "_" .. hero.skin
                end
            end
        end
    end
    local heroSp = "min_" .. self.UnitID .. skin
    return DD.HeroAtlas[heroSp]
end

function ReformationTile:setBtnFunc(onDragStart, onDraging, onDragEnd, onClick)
    local jb = self.btn
    jb:SetOnDragStartLuaCallback(function()
        if onDragStart ~= nil then
            onDragStart(self)
        end
    end)
    jb:SetOnDragingLuaCallback(function()
        if onDraging ~= nil then
            onDraging(self)
        end
    end)
    jb:SetOnDragEndLuaCallback(function()
        if onDragEnd ~= nil then
            onDragEnd(self)
        end
    end)
    jb:SetOnClickLuaCallback(function()
        if onClick then
            onClick(self)
        end
    end)
end

return ReformationTile
