_G.XXL = {
    width = 5,
    height = 5,
    seed = 0,
    recnt = 0,
    elements = {},
    grid = {},
    emptyCol = {},
    chains = {}
}

_G.XXL.__index = _G.XXL

function _G.XXL:new(cfg)
    local o = {}
    setmetatable(o, self)
    self.__index = self
    self.width = cfg.width
    self.height = cfg.height
    self.elements = cfg.elements
    self.seed = cfg.seed
    return o
end

function _G.XXL:newChain(type)
    local chain = {
        type = type,
        val = 1
    }
    return chain
end
function _G.XXL:newChange()
    local change = {}

    change.swap = {} --仅换位的
    change.destroy = {} --消除掉的
    change.lvUp = {} --升级的
    change.drop = {} --掉落

    return change
end

function _G.XXL:copyCell(cell1, cell2)
    cell1.type = cell2.type
    cell1.lv = cell2.lv
    cell1.add = cell2.add
end

function _G.XXL:cellSnapshot(cell)
    local c = {}
    self:copyCell(c, cell)
    c.x = cell.x
    c.y = cell.y
    return c
end

function _G.XXL:cellReset(cell)
    local idx = math.random(#self.elements)
    cell.type = self.elements[idx]
    cell.lv = 1
    cell.add = 0
    cell.empty = 0
end

function _G.XXL:newCell(x, y, id)
    local cell = {}
    self:cellReset(cell)
    cell.id = id
    cell.x = x
    cell.y = y
    cell.tempAdd = 0
    cell.empty = 0
    cell.selected = 0
    cell.col = 1
    cell.row = 1
    cell.dia1 = 1
    cell.dia2 = 1
    return cell
end

function _G.XXL:start()
    math.randomseed(self.seed)
    --初始化网格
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

function _G.XXL:link(s, cur, pre, getPre2)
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

            table.insert(self.chains, chain)
        elseif cur[s] > 3 then
            cur[ck] = pre[ck]
            cur[ck].val = cur[s]
            table.insert(pre[ck].members, cur)
        end
    end
end

function _G.XXL:clearCell(cell)
    cell.empty = 0
    cell.tempAdd = 0
    cell.fuse = 0
    cell.col = 1
    cell.row = 1
    cell.dia1 = 1
    cell.dia2 = 1
    cell.colChain = nil
    cell.rowChain = nil
    cell.dia1Chain = nil
    cell.dia2Chain = nil
end

function _G.XXL:clearChain()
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

function _G.XXL:markChain()
    self:clearChain()
    local doCol = function(x, y)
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

function _G.XXL:startDrop()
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

function _G.XXL:markFuse()
    local change = self:newChange()
    for _, chain in pairs(self.chains) do
        local cellLvUp = {}
        local maxCnt = 1
        for _, cell in pairs(chain.members) do
            cell.empty = 1
            self.emptyCol[cell.x] = 1
            local ccnt = 0
            if cell.colChain ~= nil then
                ccnt = ccnt + cell.colChain.val
            elseif cell.rowChain ~= nil then
                ccnt = ccnt + cell.rowChain.val
            elseif cell.dia1Chain ~= nil then
                ccnt = ccnt + cell.dia1Chain.val
            elseif cell.dia2Chain ~= nil then
                ccnt = ccnt + cell.dia2Chain.val
            end
            change.destroy[cell.id] = self:cellSnapshot(cell)

            local add = ccnt - 3
            if add > 0 then
                cell.tempAdd = cell.add + add
            end

            if cell.selected == 1 then
                cellLvUp = cell
            end
            if ccnt > maxCnt then
                maxCnt = ccnt
                cellLvUp = cell
            end
        end

        if maxCnt == 1 and _G.next(cellLvUp) == nil then
            cellLvUp = chain.members[2]
        end

        cellLvUp.empty = 0
        cellLvUp.lv = cellLvUp.lv + 1
        cellLvUp.add = cellLvUp.tempAdd
        change.lvUp[cellLvUp.id] = self:cellSnapshot(cellLvUp)
    end
    return change
end

--下落后的自动消除
function _G.XXL:dropFuse()
    self:markChain()

    local change = self:markFuse()
    return change
end

--换位消除
function _G.XXL:swapFuse(cell1, cell2)
    local ss1 = self:cellSnapshot(cell1)
    local ss2 = self:cellSnapshot(cell2)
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
function _G.XXL:fall()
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
                --到顶了
                if y == self.height then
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
                            break
                        end
                    end
                    if allEmpty then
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
function _G.XXL:swap(cell1, cell2)
    local changes = {}

    local change = self:swapFuse(cell1, cell2)
    table.insert(changes, change)

    if _G.next(change.destroy) ~= nil then
        while true do
            --下落
            local change2 = self:fall()
            if #change2.drop > 0 then
                table.insert(changes, change2)

                local change3 = self:dropFuse()
                if _G.next(change3.destroy) == nil then
                    break
                else
                    table.insert(changes, change3)
                end
            end
        end

    end
    return changes
end

---------------------------------------------------------------------------------
--test
local tcfg = {
    width = 5,
    height = 5,
    --seed = 224373823,
    seed = 24144211,
    elements = {1, 2, 3}
}

local txxl = _G.XXL:new(tcfg)
txxl:start()

--local s = "\n"

--print(s)
GameObject = _G.UnityEngine.GameObject
Color = _G.UnityEngine.Color
Vector2 = _G.UnityEngine.Vector2
Vector3 = _G.UnityEngine.Vector3
Input = _G.UnityEngine.Input
Util = _G.LuaFramework.Util

JButton = _G.LG.JButton

--local rootGo = GameObject.Find("root")

local goMap = {}

local cellPf = GameObject.Find("cell")
cellPf:SetActive(false)

local cam = GameObject.Find("cam"):GetComponent("Camera")

local function getPos(x, y)
    return Vector2(x * 64, y * 36)
    -- if x % 2 ~= 0 then
    --     return Vector2(x * 60 , y * 35 )
    -- else
    --     return Vector2(x * 60 , y * 35 )
    -- end
end

local function syncCell(goInfo, cell)
    if cell.type == 1 then
        Util.SetColor(goInfo.img, Color(1, 0, 0))
    elseif cell.type == 2 then
        Util.SetColor(goInfo.img, Color(1, 1, 0))
    elseif cell.type == 3 then
        Util.SetColor(goInfo.img, Color(0, 1, 0))
    end

    --local name = cell.x .. "_" .. cell.y
    local s = goInfo.go.name
    --goInfo.go.name = name
    -- if cell.rowChain ~= nil then
    --     s = s .. "\nrow:" .. cell.rowChain.val
    -- end
    -- if cell.colChain ~= nil then
    --     s = s .. "\ncol:" .. cell.colChain.val
    -- end
    -- if cell.dia1Chain ~= nil then
    --     s = s .. "\ndia1:" .. cell.dia1Chain.val
    -- end
    -- if cell.dia2Chain ~= nil then
    --     s = s .. "\ndia2:" .. cell.dia2Chain.val
    -- end
    s = s .. "\nlv:" .. cell.lv
    s = s .. "\nadd:" .. cell.add
    goInfo.pos = getPos(cell.x, cell.y)

    --goInfo.rt.sizeDelta = Vector2(60 + 8 * cell.lv,60 + 8 * cell.lv)

    goInfo.txt.text = s
    --goMap[name] = goInfo
end

local function playChanges(changes)
    _G.coroutine.start(
        function()
            for _, change in ipairs(changes) do
                if #change.swap == 2 then
                    local c1 = change.swap[1]
                    local c2 = change.swap[2]

                    local name1 = c1.x .. "_" .. c1.y
                    local name2 = c2.x .. "_" .. c2.y

                    local info1 = goMap[name1]
                    local info2 = goMap[name2]

                    info2.rt:DOAnchorPos(info1.pos, 1)
                    info1.rt:DOAnchorPos(info2.pos, 1)

                    _G.coroutine.wait(1)

                    syncCell(info1, c2)
                    syncCell(info2, c1)

                    info2.rt.anchoredPosition = info2.originPos
                    info1.rt.anchoredPosition = info1.originPos
                end
                --print("destroy cnt:" .. #change.destroy)
                for _, c in pairs(change.destroy) do
                    local name = c.x .. "_" .. c.y
                    --print("destroy " .. name)
                    local info = goMap[name]
                    info.go:SetActive(false)
                end

                for _, c in pairs(change.lvUp) do
                    local name = c.x .. "_" .. c.y
                    local info = goMap[name]

                    info.go:SetActive(true)

                    syncCell(info, c)
                    --print("lv up: " .. cell.x .. " " .. cell.y)
                end
                _G.coroutine.wait(0.5)

                for _, drop in ipairs(change.drop) do
                    --local name1 = drop.from.x .. "_" .. drop.from.y
                    local name1 = drop.to.x .. "_" .. drop.to.y
                    if drop.from.y <= txxl.height then
                    -- local name2 = drop.from.x .. "_" .. drop.from.y
                    -- local info2 = goMap[name2]
                    -- info2.go:SetActive(false)
                    end

                    local info = goMap[name1]
                    info.go:SetActive(true)
                    syncCell(info, drop.to)
                    info.rt.anchoredPosition = getPos(drop.from.x, drop.from.y)
                    info.rt:DOAnchorPos(getPos(drop.to.x, drop.to.y), 1)

                    print("drop from:" .. drop.from.y .. " to:" .. drop.to.x .. "_" .. drop.to.y)
                end

                _G.coroutine.wait(1)
            end
        end
    )
end

local function dragCellStart(goInfo)
    --print("drag start " .. cell.x .. ":" .. cell.y)
    goInfo.transform:SetAsLastSibling()
end
local function dragingCell(goInfo)
    goInfo.transform.position = Input.mousePosition
end

local function dragCellEnd(info)
    --cell.u3d.transform.position = Input.mousePosition
    local img = info.img
    img.raycastTarget = false
    local obj = JButton.PickUIObjAt(Input.mousePosition)
    if obj ~= nil and goMap[obj.name] ~= nil then
        --print("picked " .. obj.name)
        local info2 = goMap[obj.name]

        local cell1 = txxl.grid[info.x][info.y]
        local cell2 = txxl.grid[info2.x][info2.y]

        local changes = txxl:swap(cell1, cell2)
        playChanges(changes)
    else
        info.rt.anchoredPosition = info.pos
    end
    img.raycastTarget = true
end

local function newCellGo(cell)
    local go = GameObject.Instantiate(cellPf, cellPf.transform.parent, false)
    local rt = go:GetComponent("RectTransform")
    local txt = go.transform:GetChild(0):GetComponent("Text")
    go:SetActive(true)
    local img = go.transform:GetComponent("Image")

    local goInfo = {}
    local name = cell.x .. "_" .. cell.y

    goInfo.x = cell.x
    goInfo.y = cell.y
    goInfo.img = img
    goInfo.txt = txt
    goInfo.go = go
    goInfo.go.name = name
    goInfo.transform = go.transform
    goInfo.rt = rt

    local btn = go.transform:GetComponent("JButton")

    goInfo.btn = btn

    btn:SetOnDragingLuaCallback(
        function()
            if goMap[btn.name] ~= nil then
                dragingCell(goMap[btn.name])
            end
        end
    )

    btn:SetOnDragStartLuaCallback(
        function()
            if goMap[btn.name] then
                dragCellStart(goMap[btn.name])
            end
        end
    )

    btn:SetOnDragEndLuaCallback(
        function()
            if goMap[btn.name] ~= nil then
                dragCellEnd(goMap[btn.name])
            end
        end
    )

    goInfo.originPos = getPos(cell.x, cell.y)
    syncCell(goInfo, cell)
    goMap[go.name] = goInfo

    rt.anchoredPosition = goInfo.pos
end

for x = 1, txxl.width, 1 do
    if x % 2 ~= 0 then
        for y = 1, txxl.height * 2, 2 do
            local cell = txxl.grid[x][y]
            newCellGo(cell)
        end
    else
        for y = 2, txxl.height * 2 - 2, 2 do
            local cell = txxl.grid[x][y]
            newCellGo(cell)
        end
    end
end

-- for x = 1, #txxl.grid, 1 do
--     for y = 2, #txxl.grid[x], 1 do

--     end
-- end

--rootGo.name = "root"
--_G.Util = _GLuaFramework.Util
--local root = _G.Util.Fin
