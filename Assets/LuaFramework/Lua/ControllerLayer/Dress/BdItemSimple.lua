local BdItemSimple = {}


BdItemSimple.__index = BdItemSimple

local SkillConfig = import("Config.SkillConfig")

function BdItemSimple:New(tr) 
    local self = {};    
    setmetatable(self, BdItemSimple);

    self.transform = tr;
    self.gameObject = tr.gameObject;

    self.tt = tr:Find("tt"):GetComponent("Text");
    self.desc = tr:Find("txt"):GetComponent("Text");

    if tr:Find("rare") then
        self.rareGo = tr:Find("rare").gameObject
    end
       --英文版适配
       if isENChannel() then
        if getCurrentLan() =="English" then
            self.tr_bg2 = self.transform:Find("bg2")
            if self.tr_bg2 then
                self.rect_bg2 = self.transform:Find("bg2"):GetComponent("RectTransform")
                self.rect_bg2.sizeDelta = Vector2(90,self.rect_bg2.sizeDelta.y)
                self.tr_bg2.transform.localPosition = Vector3(-3.5,self.tr_bg2.transform.localPosition.y,0)
                self.tr_tt = tr:Find("tt")
                self.tr_tt.transform.localPosition = Vector3(-3.5,self.tr_tt.transform.localPosition.y,0)
            end
        end
    end
    return self;
end

function BdItemSimple:Show(b)
    self.gameObject:SetActive(b);
end

function BdItemSimple:SetBd(itype, skillID, val, isRare, enable)
    self.skillId = skillID
    local skillJo = SkillConfig.instance():getConfigWithId(skillID);
    self.desc.text = "<color=#ff0>" .. skillJo.name .."</color>:" .. skillJo.desc;

    if itype == 1 then
        self.tt.text =GetUITransTex(10272)
        --self.tt.text = "通用";
    elseif itype == 2 then
        self.tt.text =GetUITransTex(10058)
        --self.tt.text = "角色";
    elseif itype == 3 then
        self.tt.text =GetUITransTex(10412)
        --self.tt.text = "职业"
    elseif itype == 4 then
        self.tt.text =GetUITransTex("类型")
        --self.tt.text = "类型"
    end

    if isRare == nil then
        isRare = false
    end
    if self.rareGo ~= nil then
        self.rareGo:SetActive(isRare)
    end

    if enable == true or enable == false then
        self:setEnable(enable)
    end
end

function BdItemSimple:setEnable(enabled)
    local skillJo = SkillConfig.instance():getConfigWithId(self.skillId);
    if skillJo then
        if enabled then
            self.desc.text = "<color=#ff0>" .. skillJo.name .."</color>:" .. skillJo.desc;
        else
            self.desc.text = "<color=#AEAEAE>" .. skillJo.name .. ":" .. skillJo.desc .. "</color>"
        end
    end
end

function BdItemSimple:setExDesc(exDesc)
    self.desc.text = self.desc.text .. "\n<color=#00FFFF>"..exDesc.."</color>"
end

return BdItemSimple