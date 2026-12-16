local EdgeBorderView = {
    colorTileAlly = Color32(0, 122, 255, 127),
    colorTileSkillRng = Color32(0, 125, 253, 30),
    colorTileCanSelect = Color32(0, 125, 253, 30),
    colorTileYueshu = Color32(0, 221, 255, 200),
    colorTileSkillCanWork = Color32(255, 190, 0, 100),
    colorTileSkillCanWork2 = Color32(255, 190, 0, 40)
}
EdgeBorderView.__index = EdgeBorderView

local EdgeBorderItemView = import(".EdgeBorderItemView")
local EdgeVrticesView = import(".EdgeVrticesView")

function EdgeBorderView:New(tileManager, _go,isBigMap)
    -- body
    local self = {}
    setmetatable(self, EdgeBorderView)

    self.gameObject = _go
    self.isBigMap = isBigMap
    if isBigMap then
        self.gameObject.layer = 1
    end
    self.edge_templet = self.gameObject.transform:Find("pf").gameObject
    self.edge_items = {}

    --图集
    self.markAtlas = {}
    self.markAtlas["m1"] = self.gameObject.transform:Find("m1"):GetComponent("SpriteRenderer").sprite
    self.markAtlas["m21"] = self.gameObject.transform:Find("m21"):GetComponent("SpriteRenderer").sprite
    self.markAtlas["m22"] = self.gameObject.transform:Find("m22"):GetComponent("SpriteRenderer").sprite
    self.markAtlas["m3"] = self.gameObject.transform:Find("m3"):GetComponent("SpriteRenderer").sprite

    self.tileManager = tileManager
    --多边形信息
    self.vrtices = {}
    self.gridx = self.tileManager.gridx
    self.gridy = self.tileManager.gridy
    local isP1 = self.tileManager:ImP1()

    for i = 1, self.gridx + 1 do
        for j = 1, self.gridy + 1 do
            local tx = i - 1
            local ty = j - 1
            local key = tx .. "_" .. ty

            self.vrtices[key] = EdgeVrticesView:New(tx, ty, {maxX = self.gridx + 1, isP1 = isP1 , isBigMap = self.isBigMap})
        end
    end

    return self
end

--获取对象池物体
function EdgeBorderView:GetEdgeItem()
    --从对象池中取
    for i = 1, #self.edge_items do
        local edge_item = self.edge_items[i]
        if edge_item.isShow == false then
            edge_item:show(true)
            return edge_item
        end
    end
    --创建新的对象
    local _go = newObject(self.edge_templet)
    _go.transform:SetParent(self.edge_templet.transform.parent)
    _go.transform.localPosition = Vector3(0, 0, 0)
    local scaleNum = 0.902
    if self.isBigMap then
        scaleNum = 1.15--0.902 * (1.1/0.88)
    end
    _go.transform.localScale = Vector3(scaleNum, scaleNum, 1)
    _go:GetComponent("SpriteRenderer").sortingOrder = 15 - self.gridy
    local ei = EdgeBorderItemView:New(_go)
    ei:show(true)
    table.insert(self.edge_items, ei)
    --self:SetEdgeSprite(ei,"m22");
    return ei
end

--设置元素的图片
function EdgeBorderView:SetEdgeSprite(edge, key)
    edge.gameObject:GetComponent("SpriteRenderer").sprite = self.markAtlas[key]
end

function EdgeBorderView:ResetVertices()
    for i = 1, self.gridx + 1 do
        for j = 1, self.gridy + 1 do
            local tx = i - 1
            local ty = j - 1

            local key = tx .. "_" .. ty
            self.vrtices[key].border.go = nil
            self.vrtices[key].border.sprite_name = ""
            self.vrtices[key].workborder.go = nil
            self.vrtices[key].workborder.sprite_name = ""
            self.vrtices[key].workborder2.go = nil
            self.vrtices[key].workborder2.sprite_name = ""
            self.vrtices[key].flag = 0
        end
    end

    --清空对象池
    for i = 1, #self.edge_items do
        local edge_item = self.edge_items[i]
        edge_item:show(false)
        local sr = edge_item.gameObject:GetComponent("SpriteRenderer")
        sr.color = Color(0, 0, 0, 0)
    end
end

--标记平A的范围
function EdgeBorderView:MarkPingARng(markEdge)
    --self:ResetVertices();
    --包围
    if markEdge == true then
        self:MarkEdgeBorder(1, 1, Color(1, 1, 1))
        self:SyncAllBorder()
    end

    --攻击
end

--直接通过tile标记
function EdgeBorderView:MarkEdgeBorderWithTiles(tiles, borderType, color)
    if #tiles == 0 then
        return
    end

    local edgeVertices = {}
    local sname = {"m1", "m21", "m22", "m3"}

    local checkType = tiles[1].view.tile_type

    for k, t in ipairs(tiles) do
        local left = t.x
        local right = t.x + 1
        if not self.tileManager:ImP1() then
            left = t.x + 1
            right = t.x
        end

        --左下
        local vertex = self:GetVertex(left, t.y)
        table.insert(edgeVertices, vertex)
        --右下
        vertex = self:GetVertex(right, t.y)
        table.insert(edgeVertices, vertex)
        --左上
        vertex = self:GetVertex(left, t.y + 1)
        table.insert(edgeVertices, vertex)
        --右上
        vertex = self:GetVertex(right, t.y + 1)
        table.insert(edgeVertices, vertex)
    end

    for k, tv in ipairs(edgeVertices) do
        tv.flag = borderType
        local left = tv.x - 1
        local right = tv.x
        if not self.tileManager:ImP1() then
            left = tv.x
            right = tv.x - 1
        end

        --左下
        local t = self.tileManager:getTile(left, tv.y)
        local up1 = true
        up1 = self:CheckEdgeType(t, checkType)
        --右下
        t = self.tileManager:getTile(right, tv.y)
        local up2 = true
        up2 = self:CheckEdgeType(t, checkType)
        --左上
        t = self.tileManager:getTile(left, tv.y - 1)
        local down1 = true
        down1 = self:CheckEdgeType(t, checkType)
        --右上
        t = self.tileManager:getTile(right, tv.y - 1)
        local down2 = true
        down2 = self:CheckEdgeType(t, checkType)

        --移动范围
        local border = tv["border_"..borderType]

        --全空
        if up1 == false and up2 == false and down1 == false and down2 == false then
            --全不空
            border.color = Color(0, 0, 0, 0)
            border:Reset("", 0)
        elseif up1 == true and up2 == true and down1 == true and down2 == true then
            --空3个 m1
            border.color = Color(0, 0, 0, 0)
            border:Reset("", 0)
        elseif up1 == false and up2 == false and down1 == false and down2 == true then
            border.color = color
            border:Reset(sname[1], 0)
        elseif up1 == false and up2 == true and down1 == false and down2 == false then
            border.color = color
            border:Reset(sname[1], 90)
        elseif up1 == true and up2 == false and down1 == false and down2 == false then
            border.color = color
            border:Reset(sname[1], 180)
        elseif up1 == false and up2 == false and down1 == true and down2 == false then
            --空2个
            --m21
            border.color = color
            border:Reset(sname[1], 270)
        elseif up1 == false and up2 == false and down1 == true and down2 == true then
            border.color = color
            border:Reset(sname[2], 0)
        elseif up1 == false and up2 == true and down1 == false and down2 == true then
            border.color = color
            border:Reset(sname[2], 90)
        elseif up1 == true and up2 == true and down1 == false and down2 == false then
            border.color = color
            border:Reset(sname[2], 180)
        elseif up1 == true and up2 == false and down1 == true and down2 == false then
            --m22
            border.color = color
            border:Reset(sname[2], 270)
        elseif up1 == true and up2 == false and down1 == false and down2 == true then
            border.color = color
            border:Reset(sname[3], 0)
        elseif up1 == false and up2 == true and down1 == true and down2 == false then
            --空1个
            border.color = color
            border:Reset(sname[3], 90)
        elseif up1 == true and up2 == false and down1 == true and down2 == true then
            border.color = color
            border:Reset(sname[4], 0)
        elseif up1 == false and up2 == true and down1 == true and down2 == true then
            border.color = color
            border:Reset(sname[4], 90)
        elseif up1 == true and up2 == true and down1 == false and down2 == true then
            border.color = color
            border:Reset(sname[4], 180)
        elseif up1 == true and up2 == true and down1 == true and down2 == false then
            border.color = color
            border:Reset(sname[4], 270)
        end
    end
end

--标记
function EdgeBorderView:MarkEdgeBorder(checkType, borderType, color)
    local tiles = {}

    for i = 1, self.gridx do
        for j = 1, self.gridy do
            local tx = i - 1
            local ty = j - 1

            local key = tx .. "_" .. ty

            local tile = self.tileManager:getTileByKey(key)

            if self:CheckEdgeType(tile, checkType) then
                table.insert(tiles, tile)
            end
        end
    end

    self:MarkEdgeBorderWithTiles(tiles, borderType, color)
end

function EdgeBorderView:GetVertex(_x, _y)
    if _x < 0 or _x >= self.gridx + 1 then
        return nil
    end

    if _y < 0 or _y >= self.gridy + 1 then
        return nil
    end

    local key = _x .. "_" .. _y
    return self.vrtices[key]
end

function EdgeBorderView:CheckEdgeType(t, checktype)
    if t ~= nil and t.view.tile_type == checktype then
        return true
    end

    return false
end

--[[
function EdgeBorderView:CheckMoveEdge(t)
    if t ~= nil and t.view.tile_type == 1 then
        return true
    end

    return false
end

function EdgeBorderView:CheckAttackEdge(t)
    if t ~= nil and t.view.tile_type == 2 then
        return true
    end

    return false
end

function EdgeBorderView:CheckEnemyEdge(t)
    if t ~= nil and t.view.tile_type == 3 then
        return true
    end

    return false
end

function EdgeBorderView:CheckSelectEdge(t)
    if t ~= nil and t.view.tile_type == 4 then
        return true
    end

    return false
end

function EdgeBorderView:CheckWorkEdge(t)
    if t ~= nil and t.view.tile_type == 5 then
        return true
    end

    return false
end
]]

--真正实现绘制
function EdgeBorderView:SyncAllBorder()
    self:SyncBorders()
    self:SyncWorkBorders()
    self:SyncWorkBorders2()
    -- for i = 1, self.gridx + 1 do
    --     for j = 1, self.gridy + 1 do
    --         local tx = i - 1
    --         local ty = j - 1
    --         local key = tx .. "_" .. ty
    --         local flag = self.vrtices[key].flag
    --         self:SyncBorder(self.vrtices[key], self.vrtices[key]["border_"..flag])
    --     end
    -- end
end

function EdgeBorderView:SyncBorders()
    for i = 1, self.gridx + 1 do
        for j = 1, self.gridy + 1 do
            local tx = i - 1
            local ty = j - 1
            local key = tx .. "_" .. ty
            self:SyncBorder(self.vrtices[key], self.vrtices[key].border)
        end
    end
end

function EdgeBorderView:SyncWorkBorders()
    for i = 1, self.gridx + 1 do
        for j = 1, self.gridy + 1 do
            local tx = i - 1
            local ty = j - 1
            local key = tx .. "_" .. ty
            self:SyncBorder(self.vrtices[key], self.vrtices[key].workborder)
        end
    end
end

function EdgeBorderView:SyncWorkBorders2( )
    for i = 1, self.gridx + 1 do
        for j = 1, self.gridy + 1 do
            local tx = i - 1
            local ty = j - 1
            local key = tx .. "_" .. ty
            self:SyncBorder(self.vrtices[key], self.vrtices[key].workborder2)
        end
    end
end

function EdgeBorderView:SyncBorder(tv, bd)
    local go = bd.go

    if bd.sprite_name ~= "" then
        if go == nil then
            go = self:GetEdgeItem()
            bd.go = go
        end
        
        go.gameObject.name = bd.name

        self:SetEdgeSprite(go, bd.sprite_name)
        local sr = go.gameObject:GetComponent("SpriteRenderer")
        sr.color = bd.color
        go.gameObject.transform.localEulerAngles = Vector3(0, 0, bd.rotate)
        if self.isBigMap then
            go.gameObject.layer = 0;
            go.gameObject.transform.position = Vector3(tv.pos.x, tv.pos.y, 0.5)
        else
            go.gameObject.transform.localPosition = Vector3(tv.pos.x, tv.pos.y, 0.5)
        end
        
    else
        if go ~= nil then
            go:show(false)
            local sr = go.gameObject:GetComponent("SpriteRenderer")
            sr.color = Color(0, 0, 0, 0)
            bd.go = nil
        end
    end
end

function EdgeBorderView:destruct( )
    table.clearDic(self.vrtices)
    table.clearDic(self.markAtlas)
    table.clearDic(self.edge_items)
end

return EdgeBorderView
