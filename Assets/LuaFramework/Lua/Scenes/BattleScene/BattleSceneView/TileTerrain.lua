local TileTerrain = {
    tex_name = nil,
    tex_name2 = nil,
    tex_info = nil,
    tex_turn = nil,
    tex_turn2 = nil,
    icon = nil,
    go_select = nil
}

local TileObjConfig = import("Config.TileObjConfig")
local NpcConfig = import "Config.NpcConfig"

TileTerrain.__index = TileTerrain

function TileTerrain:New(go)
    local self = {}
    setmetatable(self, TileTerrain)

    self.gameObject = go
    self.transform = go.transform

    self.tex_name = self.transform:Find("name"):GetComponent("Text")
    self.tex_turn = self.transform:Find("t"):GetComponent("Text")
    self.tex_info = self.transform:Find("select/List/bot/bg/info"):GetComponent("Text")
    self.tex_name2 = self.transform:Find("select/List/top/name"):GetComponent("Text")
    self.tex_turn2 = self.transform:Find("select/List/top/t"):GetComponent("Text")
    self.go_select = self.transform:Find("select").gameObject
    self.go_select:SetActive(false)
    self.icon = self.transform:Find("img"):GetComponent("Image")
    self.icon.gameObject:SetActive(false)
    self.gameObject:SetActive(false)

    if isENChannel() then
        if getCurrentLan() == "English" then
            self.rect_namebg = self.transform:Find("namebg"):GetComponent("RectTransform")
            self.rect_namebg.sizeDelta = Vector2(122.74,62.14)
            self.tr_namebg = self.transform:Find("namebg")
            self.tr_namebg.transform.localPosition = Vector3(2.4,25.7,0)
        end
    end

    return self
end

function TileTerrain:ShowInfo(b)
    self.go_select:SetActive(b)
end

--地形
function TileTerrain:SetTileObj(obj)
    -- local cfg = TileObjConfig.instance():getCfgWithId(obj.id)
    if not obj then
        return
    end

    local cfg = obj.tcfg
    if cfg == nil or cfg.is_show == 0 then
        return
    end

    self.tex_name.text = cfg.name
    self.tex_name2.text = cfg.name

    if cfg.buff_show_type == "immediately" then
        self.tex_turn.text = GetUITransTex(10467) 
        self.tex_turn2.text = GetUITransTex(10467) 
    elseif cfg.buff_show_type == "forever" then
        self.tex_turn.text = GetUITransTex(10465)
        self.tex_turn2.text = GetUITransTex(10465)
    elseif cfg.buff_show_type == "round" then
        local count = obj.count or cfg.count or 0
        local round = math.ceil(count/2)
        self.tex_turn.text = string.format(GetUITransTex(10468) , round)
        self.tex_turn2.text = string.format(GetUITransTex(10468) , round)
    else
        self.tex_turn.text = GetUITransTex(10469)
        self.tex_turn2.text = GetUITransTex(10469)
    end

    self.tex_info.text = cfg.desc

    if DD.SkillAtlas and DD.SkillAtlas:ContainsKey(cfg.icon) then
        self.icon.gameObject:SetActive(true)
        self.icon.sprite = DD.SkillAtlas:get_Item(cfg.icon)
        self.icon:SetNativeSize()
    else
        self.icon.gameObject:SetActive(false)
    end
end

function TileTerrain:ShowTile(t)
    --教程

    self.gameObject:SetActive(true)

    self.tex_name.text = GetUITransTex(10463) 
    self.tex_name2.text = GetUITransTex(10463) 
    self.tex_turn.text = GetUITransTex(10465) 
    self.tex_turn2.text = GetUITransTex(10465) 
    self.tex_info.text = GetUITransTex(10323) 

    self.icon.gameObject:SetActive(false)

    local tObj = nil

    --check resource ball
    local battleLogic = t.battlelogic
    if battleLogic.res_ball ~= nil and battleLogic.res_ball.tile.x == t.x and battleLogic.res_ball.tile.y == t.y then
        tObj = {tcfg = battleLogic.res_ball.cfg, count = battleLogic.res_ball.count}
    elseif t.obs ~= nil then
        tObj = {tcfg = TileObjConfig.instance():getCfgWithId(tonumber(t.obs)), count = t.obs_count}
    elseif t.current ~= nil and t.current.isBlock > 0 then
        local npcCfg = NpcConfig.instance():getNpcBaseDataWithId(t.current.cfg_id)
        if npcCfg then
            tObj = {tcfg = {name = npcCfg.name, desc = npcCfg.npc_desc, icon = npcCfg.tips_icon}}
        end
    elseif t.isBlockTile then
        local npcCfg = NpcConfig.instance():getNpcBaseDataWithId(t.cfg_id)
        if npcCfg then
            tObj = {tcfg = {name = npcCfg.name, desc = npcCfg.npc_desc, icon = npcCfg.tips_icon}}
        end
    else
        tObj = t.black_hole or t.tpTile or t.pre_warning or t.terrain or t.light_cfg or t.round_terrain
    end

    self:SetTileObj(tObj)
end

function TileTerrain:HideTile()
    self.gameObject:SetActive(false)
end

return TileTerrain
