local FetterRewardItem = {}

FetterRewardItem.__index = FetterRewardItem

local SimpleItem = import("..Bag.SimpleItem")
local SkillConfig = import("Config.SkillConfig")

function FetterRewardItem:New(go, pfi)
    local self = {}
    setmetatable(self, FetterRewardItem)

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform

    self.go_item = tr:Find("FetterRewardItem").gameObject
    self.go_item:SetActive(false)
    self.go_select = tr:Find("select").gameObject
    self.go_select:SetActive(false)
    self.go_get = tr:Find("get").gameObject
    self.go_get:SetActive(false)

    self.buff = tr:Find("buff"):GetComponent("Text")
    self.num = tr:Find("num"):GetComponent("Text")

    self.cangetTex = tr:Find("tt"):GetComponent("Text")

    self.Type = 0

    self.CanGet = false
    self.JbId = 0
    self.RewardId = 0
    self.IsGet = false

    self.pfitem = pfi

    if self.transform:GetComponent("JButton") ~= nil then
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
            function()
                self:OnClick()
            end
        )
    end

    return self
end

function FetterRewardItem:OnClick()
    -- if self.Type == 1 and self.CanGet then
    if true then
        print("getFetterReward:" .. tostring(self.JbId) .. " rid:" .. tostring(self.RewardId))
        GBIns:getShiliReward(self.JbId, self.RewardId, 
        function(items)
            self.pfitem:RefeshItem()
            PopRewardBox:ShowPopItems({items = items})
        end,
        function (  )
            print("领取失败")
        end)
    end
end

function FetterRewardItem:SetItem(rijo, fid)
    self:MakeSelect(false)

    self.JbId = fid
    self.RewardId = rijo.id

    self.go_item:SetActive(false)
    self.buff.gameObject:SetActive(false)

    --点数
    local pt = rijo.relation_pt
    self.num.text = tostring(pt)

    --技能
    if (rijo.rew_skill1 or 0) > 0 then
        self.buff.gameObject:SetActive(true)
        local skillJo = SkillConfig.instance():getConfigWithId(rijo.rew_skill1)
        self.buff.text = skillJo.desc
        self.Type = 0
    else
        --奖励
        if #rijo.Rew_items > 0 then
            self.go_item:SetActive(true)
            local item = rijo.Rew_items[1]
            SimpleItem:SetItem(self.go_item.transform, item.Count, item.ItemID, nil, nil)
            self.Type = 1
        else
            --全体属性
            if rijo.rew_attr ~= nil then
                self.buff.gameObject:SetActive(true)
                self.buff.text = self:GetRewStr(rijo.rew_attr)
                self.Type = 2
            else
                --小队属性
                if rijo.team_attr ~= nil then
                    self.buff.gameObject:SetActive(true)
                    self.buff.text = self:GetTeamStr(rijo.team_attr)
                    self.Type = 3
                end
            end
        end
    end

    self.cangetTex.text = ""
    self.go_get:SetActive(false)
    self.CanGet = false
    self.IsGet = false
    --判断当前状态
    if self.Type == 1 then
        if GBIns:getShiliWithId(fid) then
            local jb = GBIns:getShiliWithId(fid)
            if jb.exp >= pt then
                --可以领取
                if table.indexOf(jb.rewards, rijo.id) ~= nil or rijo.id == 1 then
                -- if false then
                    --已经领取
                    self.go_get:SetActive(true)
                    self.IsGet = true
                else
                    --self.cangetTex.text = "可领取"
                    self.cangetTex.text=GetUITransTex(10446)
                    self.CanGet = true
                end
            end
        end
    else
        --其他属性自动领取
        if GBIns:getShiliWithId(fid) then
            local jb = GBIns:getShiliWithId(fid)
            if jb.exp >= pt then
                --已经领取
                self.go_get:SetActive(true)
                self.CanGet = false
                self.IsGet = true
            end
        end
    end
end

function FetterRewardItem:GetRewStr(str)
    local s1 = ""
    local strs = string.split(str, "|")

    if strs[1] == "1" then
        --s1 = "生命"
        s1 =GetUITransTex(10007)
    end
    if strs[1] == "2" then
        --s1 = "攻击"
        s1 =GetUITransTex(10008)
    end
    if strs[1] == "3" then
        --s1 = "防御"
        s1 =GetUITransTex(10009)
    end
    if strs[1] == "4" then
        --s1 = "抗性"
        s1 =GetUITransTex(10010)
    end

    --local ss = "战斗中，所有角色<color=#ffff00>" .. s1 .. "</color>提升<color=#ffff00>" .. strs[2] .. "</color>点"
    local ss =string.format(GetUITransTex(10160),s1,strs[2]) 

    return ss
end

function FetterRewardItem:GetTeamStr(str)
    local s1 = ""
    local strs = string.split(str, "|")

    if strs[1] == "1" then
        --s1 = "生命"
        s1 =GetUITransTex(10007)
    end
    if strs[1] == "2" then
        --s1 = "攻击"
        s1 =GetUITransTex(10008)
    end
    if strs[1] == "3" then
        --s1 = "防御"
        s1 =GetUITransTex(10009)
    end
    if strs[1] == "4" then
        --s1 = "抗性"
        s1 =GetUITransTex(10010)
    end

    --local ss =string.format( "羁绊激活时，队伍中所有角色<color=#ffff00>%s</color>提升<color=#ffff00>%s</color>点",s1,strs[2]) 
    local ss =string.format(GetUITransTex(10158),s1,strs[2]) 

    return ss
end

function FetterRewardItem:MakeSelect(b)
    self.go_select:SetActive(b)

    if self.IsGet then
        self.go_select:SetActive(false)
    end
end

return FetterRewardItem
