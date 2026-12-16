local XXL = {}

XXL.__index = XXL

local LuaResManager = require("Utils.LuaResManager")

local ParameterDic = require "Config.Parameter"
local Match3Dic = require "Config.Match3Config"
local ItemDic = require "Config.ItemDic"
local GameConfig = require "Config.GameConfig"

function XXL:new(cfg,ID)
    local self = {}
    setmetatable(self, XXL)
    self.recnt = 0
    self.emptyCol = {}
    self.chains = {}
    self.grid = {}
    self.width = cfg.width
    self.height = cfg.height
    self.seed = cfg.seed
    self.elements = {}    
    self.ShowStoneList = {}
    self.cfg = cfg
    self.ID = ID
    return self
end

function XXL:newChain(type)
    local chain = {
        type = type,
        val = 1,
        add = 0
    }
    return chain
end
function XXL:newChange()
    local change = {}

    change.swap = {} --仅换位的
    change.destroy = {} --消除掉的
    change.lvUp = {} --升级的
    change.drop = {} --掉落

    return change
end

function XXL:copyCell(cell1, cell2)
    cell1.type = cell2.type
    cell1.lv = cell2.lv
    cell1.add = cell2.add
end

function XXL:cellSnapshot(cell)
    local c = {}
    self:copyCell(c, cell)
    c.x = cell.x
    c.y = cell.y
    return c
end

function XXL:cellReset(cell)
    local idx = math.random(#self.elements)
    cell.type = self.elements[idx]
    cell.lv = 1
    cell.add = 0
    cell.empty = 0
end

function XXL:newCell(x, y, id)
    local cell = {}
    self:cellReset(cell)
    cell.id = id
    cell.x = x
    cell.y = y
    --cell.tempAdd = 0
    cell.empty = 0
    cell.selected = 0
    cell.col = 1
    cell.row = 1
    cell.dia1 = 1
    cell.dia2 = 1
    return cell
end

function XXL:start()
    --初始化网格
    math.randomseed(self.seed)

    local Parameter = ParameterDic.instance()
    local Match3Dic = Match3Dic.instance()

    for i2, v2 in ipairs(Match3Dic:getItemCfgWithId(self.ID).Pars) do
        if v2 > 3 then
            for k, v in pairs(Parameter.cfgs) do
                if v.type == v2 then
                    table.insert(self.elements, v.id)
                    -- local si = self:SetShowStone(v.id)
                    -- table.insert(self.ShowStoneList, si)
                    table.insert(self.ShowStoneList, v.id)
                end
            end
        end
    end

    for k, v in pairs(self.cfg.elements) do
        local PJO = Parameter:getItemCfgWithId(v)
        if PJO.type > 3 then
            table.remove(self.cfg.elements, k)
        end
    end

    for i = 1, 2 do
        local idx = math.random(#self.cfg.elements)
        table.insert(self.elements, self.cfg.elements[idx])
        -- local si = self:SetShowStone(cfg.elements[idx])
        -- table.insert(self.ShowStoneList, si)
        table.insert(self.ShowStoneList, self.cfg.elements[idx])

        local newList = {}
        local PJO1 = Parameter:getItemCfgWithId(self.cfg.elements[idx])
        for k, v in pairs(self.cfg.elements) do
            local PJO2 = Parameter:getItemCfgWithId(v)
            if PJO2.type ~= PJO1.type then
                table.insert(newList, v)
            end
        end
        self.cfg.elements = newList
    end




    local id = 1
    for col = 1, self.width, 1 do
        self.grid[col] = {}

        if col % 2 ~= 0 then
            for row = 1, self.height * 2, 2 do
                self.grid[col][row] = self:newCell(col, row, id)
                id = id + 1
            end
        else
            for row = 2, self.height * 2 - 2, 2 do
                self.grid[col][row] = self:newCell(col, row, id)
                id = id + 1
            end
        end
    end
    self:startDrop() --
end

function XXL:link(s, cur, pre, getPre2)
    local ck = s .. "Chain"
    if cur.type == pre.type and cur.lv == pre.lv then
        pre[s] = pre[s] + 1
        cur[s] = pre[s]
        if cur[s] == 3 then
            --pre.fuse = 1
            local chain = self:newChain(cur.type)
            chain.val = cur[s]
            local pre2 = getPre2()
            pre2[ck] = chain
            pre[ck] = chain
            cur[ck] = chain
            chain.members = {pre2, pre, cur}
            chain.add = 3 + pre2.add + pre.add + cur.add

            table.insert(self.chains, chain)
        elseif cur[s] > 3 then
            cur[ck] = pre[ck]
            cur[ck].val = cur[s]
            cur[ck].add = cur[ck].add + cur.add + 1
            table.insert(pre[ck].members, cur)
        end
    else        
        
    end
end

function XXL:clearCell(cell)
    cell.empty = 0
    --cell.tempAdd = 0
    cell.fuse = 0
    cell.selected = 0
    cell.col = 1
    cell.row = 1
    cell.dia1 = 1
    cell.dia2 = 1
    cell.colChain = nil
    cell.rowChain = nil
    cell.dia1Chain = nil
    cell.dia2Chain = nil  
end

function XXL:clearChain()
    self.chains = {}
    self.emptyCol = {}
    for x = 1, self.width, 1 do
        if x % 2 ~= 0 then
            for y = 1, self.height * 2, 2 do
                local cell = self.grid[x][y]
                self:clearCell(cell)
            end
        else
            for y = 2, self.height * 2 - 2, 2 do
                local cell = self.grid[x][y]
                self:clearCell(cell)
            end
        end
    end
end

function XXL:markChain()
    self:clearChain()
    local doCol =
        function(x, y)
        local pre = self.grid[x][y - 2]
        local cur = self.grid[x][y]
        self:link(
            "col",
            cur,
            pre,
            function()
                return self.grid[x][y - 4]
            end
        )
    end

    --竖行
    for x = 1, self.width, 1 do
        if x % 2 ~= 0 then
            for y = 3, self.height * 2, 2 do
                doCol(x, y)
            end
        else
            for y = 4, self.height * 2 - 2, 2 do
                doCol(x, y)
            end
        end
    end

    -- --斜线 左下->右上
    for y = self.height * 2 - 3, 1, -2 do
        local y2 = y + 1
        local x2 = 2
        while y2 < self.height * 2 and x2 <= self.width do
            local cur = self.grid[x2][y2]
            local pre = self.grid[x2 - 1][y2 - 1]
            self:link(
                "dia1",
                cur,
                pre,
                function()
                    return self.grid[x2 - 2][y2 - 2]
                end
            )
            x2 = x2 + 1
            y2 = y2 + 1
        end
    end

    for x = 1 + 2, self.width, 2 do
        local y2 = 2
        local x2 = x + 1
        while y2 < self.height and x2 <= self.width do
            local cur = self.grid[x2][y2]
            -- if cur == nil then
            --     print(x2 .. " " .. y2)
            -- end
            local pre = self.grid[x2 - 1][y2 - 1]
            self:link(
                "dia1",
                cur,
                pre,
                function()
                    return self.grid[x2 - 2][y2 - 2]
                end
            )
            x2 = x2 + 1
            y2 = y2 + 1
        end
    end

    -- --斜线 左上->右下

    for y = self.height * 2 - 1, 1, -2 do
        local y2 = y - 1
        local x2 = 2
        while y2 >= 1 and x2 <= self.width do
            local cur = self.grid[x2][y2]
            local pre = self.grid[x2 - 1][y2 + 1]
            self:link(
                "dia2",
                cur,
                pre,
                function()
                    return self.grid[x2 - 2][y2 + 2]
                end
            )
            x2 = x2 + 1
            y2 = y2 - 1
        end
    end

    for x = 1 + 2, self.width, 2 do
        local y2 = self.height * 2 - 2
        local x2 = x + 1

        while y2 >= 1 and x2 <= self.width do
            local cur = self.grid[x2][y2]
            local pre = self.grid[x2 - 1][y2 + 1]
            self:link(
                "dia2",
                cur,
                pre,
                function()
                    return self.grid[x2 - 2][y2 + 2]
                end
            )
            x2 = x2 + 1
            y2 = y2 - 1
        end
    end
end

function XXL:startDrop()
    self:markChain()
    local retry = false

    local check = function(cell)
        local r = false
        if cell.colChain ~= nil then
            cell.type = self.elements[math.random(#self.elements)]
            r = true
        elseif cell.rowChain ~= nil then
            cell.type = self.elements[math.random(#self.elements)]
            r = true
        elseif cell.dia1Chain ~= nil then
            cell.type = self.elements[math.random(#self.elements)]
            r = true
        elseif cell.dia2Chain ~= nil then
            cell.type = self.elements[math.random(#self.elements)]
            r = true
        end
        return r
    end

    for x = 1, self.width, 1 do
        if x % 2 ~= 0 then
            for y = 1, self.height * 2, 2 do
                local cell = self.grid[x][y]
                if check(cell) then
                    retry = true
                end
            end
        else
            for y = 2, self.height * 2 - 2, 2 do
                local cell = self.grid[x][y]
                if check(cell) then
                    retry = true
                end
            end
        end
    end
    if retry then
        self.recnt = self.recnt + 1
        self:startDrop()
        return
    end

    print("start done recnt:" .. self.recnt)
end

function XXL:markFuse()
    local change = self:newChange()
    local cellUpMap = {}
    for _, chain in pairs(self.chains) do
        local cellLvUp = {}
        local maxCnt = 1
        --local maxAdd = 0
        for _, cell in pairs(chain.members) do
            cell.empty = 1
            self.emptyCol[cell.x] = 1
            local ccnt = 0
            if cell.colChain ~= nil then
                ccnt = ccnt + cell.colChain.val 
            end
            if cell.rowChain ~= nil then
                ccnt = ccnt + cell.rowChain.val
            end
            if cell.dia1Chain ~= nil then
                ccnt = ccnt + cell.dia1Chain.val
            end
            if cell.dia2Chain ~= nil then
                ccnt = ccnt + cell.dia2Chain.val
            end
            change.destroy[cell.id] = self:cellSnapshot(cell)

            -- if cell.add > maxAdd then
            --     maxAdd = cell.add
            -- end
            -- local add = ccnt - 3
            -- if add < 0 then
            --     add = 0
            -- elseif add > 0 then
            --     --cell.tempAdd = cell.add + add
            --     --cell.tempAdd = maxAdd + add
            -- end

            if cell.selected == 1 then
                --产生高一级的方块
                --cell.empty = 0
                --cell.lv = cell.lv + 1

                --cell.add = cell.add + ccnt - 3
                cellLvUp = cell
            end
            if ccnt > maxCnt then
                maxCnt = ccnt
                if next(cellLvUp) == nil then
                    cellLvUp = cell
                end
            end
        end

        if maxCnt == 1 and next(cellLvUp) == nil then
            cellLvUp = chain.members[2]
        end

        cellUpMap[cellLvUp.id] = cellLvUp

        --table.insert(change.lvUp, cellLvUp)
    end

    for _, cell in pairs(cellUpMap) do
        cell.empty = 0
        cell.lv = cell.lv + 1

        local add = 0
        if cell.colChain ~= nil then            
            add = add + cell.colChain.add
        end
        if cell.rowChain ~= nil then           
            add = add + cell.rowChain.add
        end
        if cell.dia1Chain ~= nil then           
            add = add + cell.dia1Chain.add
        end
        if cell.dia2Chain ~= nil then           
            add = add + cell.dia2Chain.add            
        end
        add = add - 3
        --print("add " .. add)
		if add > 5 then 
			add = 2
		elseif add > 0 then
			add = 1
		end
		
        if cell.add < add then						
            cell.add = add
        end

        --print("cell " .. cell.x .. "_" .. cell.y .. " lv up to " .. cell.lv)
        --cell.add = cell.tempAdd

        change.lvUp[cell.id] = self:cellSnapshot(cell)
    end

    return change
end



--下落后的自动消除
function XXL:dropFuse()
    self:markChain()

    local change = self:markFuse()
    return change
end

--换位消除
function XXL:swapFuse(cell1, cell2)
    local ss1 = self:cellSnapshot(cell1)
    local ss2 = self:cellSnapshot(cell2)
    --local change = self:newChange()

    self:copyCell(cell1, ss2)
    self:copyCell(cell2, ss1)

    --3 手动交换的两个点 2 自动消除 交叉点 1 自动消除 单组的第二个
    self:markChain()
    cell1.selected = 1
    cell2.selected = 1

    local change = self:markFuse()

    table.insert(change.swap, ss1)
    table.insert(change.swap, ss2)

    return change
end

function XXL:mockSwap(cell1, cell2)
    local ss1 = self:cellSnapshot(cell1)
    local ss2 = self:cellSnapshot(cell2)

    self:copyCell(cell1, ss2)
    self:copyCell(cell2, ss1)
    
    self:markChain()    

    self:copyCell(cell1, ss1)
    self:copyCell(cell2, ss2)    

    return #self.chains > 0   
end

function XXL:fall()
    local change = self:newChange()
    for x, _ in pairs(self.emptyCol) do
        local y = 1
        if x % 2 == 0 then
            y = 2
        end
        local groud = 1
        while y < self.height * 2 do
            local cell = self.grid[x][y]
            if cell.empty > 0 then
                --print("empty cell:" .. cell.x .. "_" .. cell.y)
                --到顶了
                if y >= self.height * 2 - 2 then
                    self:cellReset(cell)
                    local drop = {}
                    drop.from = {
                        lv = 0,
                        add = 0,
                        type = 0,
                        x = cell.x,
                        y = groud + cell.y
                    }
                    drop.to = self:cellSnapshot(cell)

                    table.insert(change.drop, drop)
                else
                    local allEmpty = true
                    for y2 = y + 2, self.height * 2 - 1, 2 do
                        local cell2 = self.grid[x][y2]
                        --把cell2拉到cell1
                        if cell2.empty == 0 then
                            allEmpty = false

                            self:copyCell(cell, cell2)
                            cell.empty = 0
                            cell2.empty = 1

                            local drop = {}
                            drop.from = self:cellSnapshot(cell2)
                            drop.to = self:cellSnapshot(cell)
                            table.insert(change.drop, drop)
                            groud = cell.y
                            --print("drop from:" .. drop.from.y .. " to:" .. cell.x .. "_" .. cell.y)

                            break
                        end
                    end
                    if allEmpty then
                        self:cellReset(cell)
                        --print("reset " .. cell.x .. "_" .. cell.y)
                        local drop = {}
                        drop.from = {
                            lv = 0,
                            add = 0,
                            type = 0,
                            x = cell.x,
                            y = groud + cell.y
                        }
                        drop.to = self:cellSnapshot(cell)
                        table.insert(change.drop, drop)
                    --print("drop from:" .. drop.from.y .. " to:" .. cell.x .. "_" .. cell.y)
                    end
                end
            else
                groud = y
            end

            y = y + 2
        end
    end
    return change
end

--交换
function XXL:swap(cell1, cell2)
    local changes = {}

    local change = self:swapFuse(cell1, cell2)
    table.insert(changes, change)

    if next(change.destroy) ~= nil then
        while true do
            --下落
            local change2 = self:fall()
            if #change2.drop > 0 then
                table.insert(changes, change2)

                local change3 = self:dropFuse()
                if next(change3.destroy) == nil then
                    break
                else
                    table.insert(changes, change3)
                end
            end
        end

    -- while true do

    -- end
    end
    return changes
end

return XXL