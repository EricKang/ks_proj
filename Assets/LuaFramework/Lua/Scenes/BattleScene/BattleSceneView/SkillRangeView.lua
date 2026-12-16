local SkillRangeView = {}

SkillRangeView.__index = SkillRangeView

local SkillRangeConfig = import "Config.SkillRangeConfig"

function SkillRangeView:New(tr)
    local self = {}
    setmetatable(self, SkillRangeView)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.bg = tr:Find("bg"):GetComponent("Image")

    self.list_blanks = {}
    self.list_tiles = {}

    local index = 0
    local img = nil
    local img2 = nil
    for i = 1, 7 do
        self.list_blanks[i] = {}
        self.list_tiles[i] = {}
        for j = 1, 7 do
            index = index + 1
            img = self.transform:Find(string.format("wihte/tile (%d)", index)):GetComponent("Image")
            img.gameObject:SetActive(false)
            self.list_tiles[i][j] = img
            img2 = self.transform:Find(string.format("blank/tile (%d)", index)):GetComponent("Image")
            img2.gameObject:SetActive(false)
            self.list_blanks[i][j] = img2
        end
    end

    return self
end

function SkillRangeView:Set(id)
    for i = 1, 7 do
        for j = 1, 7 do
            self.list_blanks[i][j].gameObject:SetActive(false)
            self.list_tiles[i][j].gameObject:SetActive(false)
        end
    end

    local skillRng = SkillRangeConfig.instance():getCfgWithId(id)

    for i, v in ipairs(skillRng.Points) do
        local xx = v.X
        local yy = v.Y

        local type = skillRng.Types[i]

        if type == 0 then
            self.list_tiles[xx + 4][yy + 4].color = Color(23/255, 123/255, 1, 1)
        elseif type == 1 then
            self.list_tiles[xx + 4][yy + 4].color = Color(235/255, 224/255, 38/255, 1)
        elseif type == 2 then
            self.list_tiles[xx + 4][yy + 4].color = Color(235/255, 224/255, 38/255, 255/255)
            self.list_blanks[xx + 4][yy + 4].gameObject:SetActive(true)
        end

        self.list_tiles[xx + 4][yy + 4].gameObject:SetActive(true)
    end
end

function SkillRangeView:Set2(id)
    for i = 1, 7 do
        for j = 1, 7 do
            self.list_blanks[i][j].gameObject:SetActive(false)
            self.list_tiles[i][j].gameObject:SetActive(false)
        end
    end

    local skillRng = SkillRangeConfig.instance():getCfgWithId(id)

    for i, v in ipairs(skillRng.Points) do
        local xx = v.X
        local yy = v.Y
        local type = skillRng.Types[i]

        self.list_tiles[xx + 4][yy + 4].color = Color(0,0,0, 255/255)
        self.list_tiles[xx + 4][yy + 4].gameObject:SetActive(true)
    end
end

return SkillRangeView
