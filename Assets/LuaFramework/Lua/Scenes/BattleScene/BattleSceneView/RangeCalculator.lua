local RangeCalculator = {}

RangeCalculator.__index = RangeCalculator

local RangeConfig = import("Config.RangeConfig")

function RangeCalculator:New(tileManager)
    local self = {}
    setmetatable(self, RangeCalculator)

    self.tileManager = tileManager

    self.rangeHandlers = {}
    --[[
    self.rangeHandlers["110"] = handler(self, self.RngFull)
    self.rangeHandlers["120"] = handler(self, self.RngSelectedNearestEnemy)
    self.rangeHandlers["150"] = handler(self, self.RngSelectedNearestAlly)
    self.rangeHandlers["115"] = handler(self, self.RngSelectedNearestEnemyAndEmptyBefore)
    self.rangeHandlers["113"] = handler(self, self.RngRowTilFurthestEmpty)
    self.rangeHandlers["114"] = handler(self, self.RngRowFurthestEmpty)
    self.rangeHandlers["112"] = handler(self, self.RngAroundAlly)
    self.rangeHandlers["111"] = handler(self, self.RngRightRow)
    self.rangeHandlers["109"] = handler(self, self.RngMouseFullColumn)
    self.rangeHandlers["108"] = handler(self, self.RngMouseFullRow)
    self.rangeHandlers["121"] = handler(self, self.RngAllEnemy)
    self.rangeHandlers["125"] = handler(self, self.RngAllAlly)
    self.rangeHandlers["129"] = handler(self, self.RngAllXTileObj)
    self.rangeHandlers["131"] = handler(self, self.RngAll3Row)
    self.rangeHandlers["133"] = handler(self, self.RngOneNearestEnemy)
    self.rangeHandlers["123"] = handler(self, self.RngOneNearestEnemyAndEmptyBefore)
    self.rangeHandlers["135"] = handler(self, self.RngAnyCardInLibAlly)
    self.rangeHandlers["101"] = handler(self, self.RngTarHasBuffID)
    self.rangeHandlers["102"] = handler(self, self.RngSelectedAndHisAllyHasBuffID)
    self.rangeHandlers["103"] = handler(self, self.RngSelectedAndAllEnemy)
    self.rangeHandlers["104"] = handler(self, self.RngSelectedAndA4Enemy)
    self.rangeHandlers["105"] = handler(self, self.RngSelectedAndSpecTile)
    self.rangeHandlers["107"] = handler(self, self.RngAllSelect)
    self.rangeHandlers["122"] = handler(self, self.RngAnyEnemyAllSelect)
    self.rangeHandlers["128"] = handler(self, self.RngAllEnemyInSelect)
    self.rangeHandlers["124"] = handler(self, self.RngSelectedEnemyAndEmptyBefore)
    self.rangeHandlers["149"] = handler(self, self.RngSelectedEnemyAndEmptyBefore2)
    self.rangeHandlers["127"] = handler(self, self.RngSelectedEnemyAndEmptyBack)
    self.rangeHandlers["136"] = handler(self, self.RngSelectedEnemyAndEmptyAway1)
    self.rangeHandlers["140"] = handler(self, self.RngAllSelectedAndAllXY)
    self.rangeHandlers["141"] = handler(self, self.RngAllAllyStandAtSpecTObj)
    self.rangeHandlers["137"] = handler(self, self.RngRnd1EnemyInSelect)
    self.rangeHandlers["138"] = handler(self, self.RngAllEnemyA8)
    self.rangeHandlers["132"] = handler(self, self.RngEnemyBetweenMouse)
    self.rangeHandlers["130"] = handler(self, self.RngSelectedA4)
    self.rangeHandlers["139"] = handler(self, self.RngRnd1Row)
    self.rangeHandlers["142"] = handler(self, self.RngSelectedUnitAndPreferEmptyRightOrLeft)
    self.rangeHandlers["143"] = handler(self, self.RngSelectedUnitAndAllEnemyA8)
    self.rangeHandlers["144"] = handler(self, self.RngFirstEnemyInRowAndItsUpDown)
    self.rangeHandlers["145"] = handler(self, self.RngFirstEnemyInRowAndItsA8)
    self.rangeHandlers["146"] = handler(self, self.RngRnd1EnemyAndItsCol)
    self.rangeHandlers["147"] = handler(self, self.RngHPLowestAlly)
    self.rangeHandlers["148"] = handler(self, self.RngTarHasBuffTag)
    ]]
    return self
end

function RangeCalculator:RngDefault(p)
    local list = {}

    local rng = RangeConfig.instance():getRangeWithId(true, p.ID)
    if #rng == 0 then
        return list
    end

    local t = nil
    local point = nil
    for i, point in ipairs(rng) do
        local x0 = point.x
        local y0 = point.y
        x0, y0 = self:Rotate(p.dir, x0, y0)
        t = self.tileManager:getTile(x0 + p.center.x, y0 + p.center.y)
        if t ~= nil then
            table.insert(list, t)
        end
    end
    return list
end

function RangeCalculator:Rotate(dir, x, y)
    for i = 0, dir - 1 do
        x = x + y
        y = x - y
        x = y - x
    end
    return x,y
end

return RangeCalculator
