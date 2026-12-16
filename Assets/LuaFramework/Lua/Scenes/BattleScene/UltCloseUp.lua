local UltCloseUp = {}

UltCloseUp.__index = UltCloseUp

function UltCloseUp:New(transform)
    local self = {}
    setmetatable(self, UltCloseUp)

    self.transform = transform

    self.tr_spineRoot = transform:Find("frame/mask")
    --self.charname = transform:Find("Line/name"):GetComponent("Text")
    self.skillname = transform:Find("charname"):GetComponent("Text")
    self.animator = transform.gameObject:GetComponent("Animator")
    transform.gameObject:SetActive(false)

    self.gameObject = transform.gameObject
    return self
end

--[[
    @desc 
    time:2019-01-29 17:21:38
    @onend
    @spineid: 
    @skinid
    @skillid:
]]
function UltCloseUp:Show(onend, rolepms, skillpms)
    local heroid = tostring(rolepms.spineid)
    if (rolepms.skinid ~= 0 and rolepms.skinid ~= nil) then
        heroid = heroid .. "_" .. rolepms.skinid
    end

    --加载角色spine
    local gotemp = LG.AssetMgr.LoadSkillFgHero(heroid)
    if gotemp ~= nil then
        self.go_spine = newObject(gotemp)
        self.go_spine.transform:SetParent(self.tr_spineRoot)
        self.go_spine.transform:GetComponent("RectTransform").anchoredPosition = Vector3(655,65,0)
        self.go_spine.transform.localScale = Vector3(1, 1, 1)
        --self.go_spine.transform:GetComponent("RectTransform").anchoredPosition = Vector3(0, 0, 0)
        self.go_spine:SetActive(true)
    end
    gotemp = nil

    -- local skillJo = LG.AssetMgr.SkillDic[skillid];
    -- self.skillname.text = skillJo.Name
    self.skillname.text = skillpms.name

    self.gameObject:SetActive(true)

    Util.FixAnimationFrame(self.animator);
    --self.charname.text = rolepms.name

    self.transform:DOScaleZ(1, 0):SetDelay(4):OnComplete(
        funcToTweenAction(
            function()
                if self.go_spine ~= nil then
                    destroy(self.go_spine)
                end
                self.gameObject:SetActive(false)

                if onend ~= nil then
                    onend()
                end
            end
        )
    )
end

return UltCloseUp
