-- Constructor and pool cleanup from 333c6d6d, before effect async migration.
local SkillFx={}
SkillFx.__index=SkillFx
local ObjectPool=require("Utils.ObjectPool")
function SkillFx:New(transform, skillbase)
    local self = {}
    setmetatable(self, SkillFx)

    self.transform = transform
    self.skillbase = skillbase

    self.NeedButtleOffset = true
    self.ActGo = nil
    self.BustPoolList = {}
    self.BulletPoolList = {}

    self.bulletHit = 0 -- 已经命中的子弹
    self.bustHit = 0 --已经爆掉的爆点

    --挂在技能上的代码组件
    local fx = transform.gameObject:GetComponent("SkillFx")
    self.fx = fx
    if fx ~= nil then
        self.ske_delay = fx.ske_delay
        self.ske_time = fx.ske_time
        self.ske_dir = fx.ske_dir
        self.ske_num = fx.ske_num

        self.fps_delay = fx.fps_delay
        self.fps_time = fx.fps_time
        self.fps_num = fx.fps_num
    end

    self.tws = {}

    local t = transform:Find("Act")
    if t ~= nil then
        self.ActGO = t.gameObject
        self.ActGO:SetActive(false)

        self.sSound = self.ActGO:GetComponent("SkillSounds")
    end

    t = transform:Find("Bullet") --最上层Bullet
    if (t ~= nil) then
        self.bulletTr = t
        table.Clear(self.BulletPoolList)
        local t2 = nil
        for i = 1, t.childCount do
            t2 = t:GetChild(i - 1)
            t2.gameObject:SetActive(false);
            local pool = ObjectPool:New(newObject(t2.gameObject), 15, t)
            table.insert(self.BulletPoolList, pool)
        end
    end

    t = transform:Find("Bust") --最上层Bust
    if (t ~= nil) then
        self.bustTr = t
        table.Clear(self.BustPoolList)
        local t2 = nil
        for i = 1, t.childCount do
            t2 = t:GetChild(i - 1)
            t2.gameObject:SetActive(false);
            local pool = ObjectPool:New(newObject(t2.gameObject), 15, t)
            table.insert(self.BustPoolList, pool)
        end
    end

    return self
end
function SkillFx:Destroy()
    for i, v in ipairs(self.BulletPoolList) do
        v:Clear()
    end

    for i, v in ipairs(self.BustPoolList) do
        v:Clear()
    end
end
return SkillFx
