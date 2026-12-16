local AsyncUI = require("Utils.AsyncUI")
local ReformationControlleLayer = {}

ReformationControlleLayer.__index = ReformationControlleLayer

local LuaResManager = require("Utils.LuaResManager")
local ReformationTile = import(".Reformation.ReformationTile")
local PveHeroItem = import(".Pve.PveHeroItem")
local UnitConfig = import("Config.UnitConfig")

function ReformationControlleLayer:New(root, onfinished, onAllFinished, teamIndex, onloadcomplete)
    local self = {}
    setmetatable(self, ReformationControlleLayer)
    self.root = root
    self.onfinished = onfinished
    self.onAllFinished = onAllFinished
    self.teamIndex = teamIndex
    self._uiClass = ReformationControlleLayer
    return AsyncUI.begin(self, "ControllerLayer.ReformationControlleLayer", AsyncUI.pack(root, onfinished, onAllFinished, teamIndex), onloadcomplete)
end

function ReformationControlleLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Pvp/ReformationController"
    }, oncomplete)
end

function ReformationControlleLayer:afterpreload(root, onfinished, onAllFinished, teamIndex)



    self.onFinish = onfinished
    self.onAllFinish = onAllFinished
    self.teamIndex = teamIndex

    LuaResManager:loadRes(
        "Pvp",
        "ReformationController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            copyBlackBorder(self.transform);
            _go.transform:SetParent(root)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one
            
            -- local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            -- ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            -- ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
        end, true, false)
    )

    local title = self.transform:Find("title")
    title:Find("backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onBackClick))

    local bottom = self.transform:Find("bottom")
    bottom:Find("confirm"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onBackClick))
    bottom:Find("cancel"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onCancelClick))

    local tileRoot = self.transform:Find("bg/tileroot")
    self.unitRoot = self.transform:Find("unitroot")

    self.tiles = {}
    local gridX, gridY = 3, 5
    for x = gridX - 1, 0, -1 do
        for y = gridY - 1, 0, -1 do
            local tile = ReformationTile:New(x, y, tileRoot:Find(x.."-"..y))
            tile:setBtnFunc(handler(self, self.onHeroDragStart), handler(self, self.onHeroDraging), handler(self, self.onHeroDragEnd), handler(self, self.onTileClick))
            self.tiles[x .. "_" .. y] = tile
        end
    end

    local team = GBIns:GetTeam(teamIndex)
    local pos = GBIns.teams["pos" .. teamIndex]
    if pos == nil then
        pos = {}
        local defaultPos = {
            {2, 3},
            {2, 2},
            {2, 1},
            {1, 2}
        }
        local index = 1
        for k, v in pairs(team) do
            if v > 0 then
                pos[tostring(v)] = defaultPos[index]
            end
            index = index + 1
        end
    end

    self.team = {}
    for k, v in pairs(pos) do
        if tonumber(k) > 0 then
            local uInfo = {}
            uInfo.id = tonumber(k)
            uInfo.x = v[1]
            uInfo.y = v[2]

            local hero = GBIns:getHeroById(uInfo.id)
            local loadHid = (((hero.skin or 0) > 0) and {uInfo.id .. "_" .. hero.skin} or {uInfo.id})[1]

            uInfo.view = self:loadHero(loadHid)
            table.insert(self.team, uInfo)
        end
    end

    -- self.heroItems = {}
    -- for i = 1, 4 do
    --     local hjo = nil
    --     local hi = PveHeroItem:SetItem(self.transform:Find("teams/h" .. i - 1), hjo, 1)
    --     hi:setBtnFunc(handler(self, self.onHeroDragStart), handler(self, self.onHeroDraging), handler(self, self.onHeroDragEnd))
    --     table.insert(self.heroItems, hi)
    -- end

    self:refreshTeam()

    self.dragHead = self.transform:Find("DragHead"):GetComponent("Image")
    -- self.dragHead.gameObject:SetActive(false)

    return self

end

function ReformationControlleLayer:loadHero(heroId)
    local view = {}
    local goHero = newSpine("battle", heroId)
    view.gameObject = goHero
    view.transform = goHero.transform
    view.spineRender = goHero.transform:Find("Spine"):GetComponent("SkeletonAnimation"):GetComponent("Renderer")
    view.shadowRender = goHero.transform:Find("Shadow"):GetComponent("SpriteRenderer")
    goHero.transform:SetParent(self.unitRoot, false)
    goHero.transform:SetAsFirstSibling()
    goHero.transform.localScale = Vector3(70, 70, 1)
    goHero.transform.localEulerAngles = Vector3(0, 180, 0)

    local spine_go = Util.FindChild(goHero.transform, "Spine")
    spine_go:GetComponent("SkeletonAnimation").state:SetAnimation(0, "idle", true)
    -- goHero.transform.localPosition = Vector3(0, -39 , 0);
    return view
end

function ReformationControlleLayer:refreshTeam()
    for i, unit in pairs(self.team) do
        if unit.id > 0 then
            local hjo = UnitConfig.instance():getCfgWithId(unit.id)
            -- self.heroItems[i]:Refesh(hjo, 1)
            -- self.heroItems[i]:enableBtn(true)
            if unit.x > -1 and unit.y > -1 then
                self:putHeroIntoTile(unit.id, unit.x, unit.y)
            end
        else
            -- self.heroItems[i]:enableBtn(true)
        end
    end
end

function ReformationControlleLayer:refreshTiles()
    for k, v in pairs(self.tiles) do
    end
end

function ReformationControlleLayer:onTileClick(hi)
    if self.chooseHero == nil then
        if hi.UnitID > 0 then
            self:setChooseHero(hi.UnitID)
        end
    else
        self:putHeroIntoTile(self.chooseHero.id, hi.x, hi.y)
        self:setChooseHero(0)
    end
end

function ReformationControlleLayer:setChooseHero(id)
    if id > 0 then
        self.chooseHero = self:getHeroByHid(id)
        self.chooseHero.view.transform.localScale = Vector3(80, 80, 1)
    else
        if self.chooseHero then
            self.chooseHero.view.transform.localScale = Vector3(70, 70, 1)
        end
        self.chooseHero = nil
    end
end

function ReformationControlleLayer:onHeroDragStart(hi)
    self:setChooseHero(0)
    if hi.UnitID > 0 then
        -- self.dragHead.gameObject:SetActive(true)
        -- self.dragHead.sprite = hi:getHeadIcon()
        local unit = self:getHeroByHid(hi.UnitID)
        self.dragHero = unit
    -- local pos = Vector3(hi.transform.position.x, hi.transform.position.y, 0)
    -- self.dragHead.transform.position = pos
    end
end

function ReformationControlleLayer:onHeroDraging(hi)
    if hi.UnitID > 0 then
        local mousePos = UnityEngine.Input.mousePosition
        local wPos = getUICamera():GetComponent("Camera"):ScreenToWorldPoint(mousePos)
        self.dragHero.view.transform.position = Vector3(wPos.x, wPos.y, 0)
    end
end

function ReformationControlleLayer:onHeroDragEnd(hi)
    if hi.UnitID > 0 then
        -- self.dragHead.gameObject:SetActive(false)
        local mousePos = UnityEngine.Input.mousePosition
        local isIn = false
        for k, v in pairs(self.tiles) do
            if UnityEngine.RectTransformUtility.RectangleContainsScreenPoint(v.transform, Vector2(mousePos.x, mousePos.y), getUICamera():GetComponent("Camera")) then
                isIn = true
                self:putHeroIntoTile(hi.UnitID, v.x, v.y)
                break
            end
        end
        if not isIn then
            self:putHeroIntoTile(self.dragHero.id, self.dragHero.x, self.dragHero.y)
        end

        self.dragHero = nil
    end
end

function ReformationControlleLayer:putHeroIntoTile(heroId, tileX, tileY)
    if heroId > 0 then
        local tile = self.tiles[tileX .. "_" .. tileY]

        -- switchHero
        local unit = self:getHeroByHid(heroId)
        if unit then
            local oldTile = self.tiles[unit.x .. "_" .. unit.y]
            if oldTile then
                if tile.UnitID > 0 then
                    self:setHeroPos(tile.UnitID, oldTile.x, oldTile.y)
                    oldTile:setHero(tile.UnitID)
                else
                    oldTile:setHero(0)
                end
            end
        end

        self:setHeroPos(heroId, tile.x, tile.y)
        tile:setHero(heroId)
    end
end

function ReformationControlleLayer:setHeroPos(heroId, x, y)
    local unit = self:getHeroByHid(heroId)
    if unit and x > -1 and y > -1 then
        local tile = self.tiles[x .. "_" .. y]
        unit.x = x
        unit.y = y
        local view = unit.view
        tile:setHero(heroId)
        view.transform:SetParent(tile.transform, false)
        view.transform:SetAsFirstSibling()
        -- local pos = tile.transform.position
        view.transform.localPosition = Vector3(0, -15, 0)
        view.spineRender.sortingOrder = 12 + (4 - y)
        view.shadowRender.sortingOrder = 12 + (4 - y)
    end
end

function ReformationControlleLayer:getHeroByHid(heroId)
    local unit = nil
    for k, v in pairs(self.team) do
        if v.id == heroId then
            unit = v
            break
        end
    end
    return unit
end

function ReformationControlleLayer:onCancelClick( )
    destroy(self.gameObject)
    if self.onFinish then
        self:onFinish()
    end
end

function ReformationControlleLayer:onBackClick()
    self:SaveTeam(
        AsyncUI.action(function()
            destroy(self.gameObject)
            if self.onFinish then
                self:onFinish()
            end
        end, true, false)
    )
end

function ReformationControlleLayer:onBackHomeClick()
    self:SaveTeam(
        AsyncUI.action(function()
            destroy(self.gameObject)
            if self.onAllFinish then
                self:onFinish()
            end
        end, true, false)
    )
end

function ReformationControlleLayer:SaveTeam(onRequestEnd)
    local teamPos = {}
    for k, v in pairs(self.team) do
        teamPos[tostring(v.id)] = {v.x, v.y}
    end
    
    GBIns:saveFormation(self.teamIndex, teamPos, AsyncUI.action(function()
        onRequestEnd()
    end, true, false), AsyncUI.action(function()
    end, true, false))
end

function ReformationControlleLayer:onUpdate()
end


AsyncUI.install(ReformationControlleLayer, "ControllerLayer.ReformationControlleLayer", 5, true)
return ReformationControlleLayer
