local AsyncUI = require("Utils.AsyncUI")
local ResearchControllerLayer = {}

ResearchControllerLayer.__index = ResearchControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local CommonSkillEditPage = import("ControllerLayer.Team.CommonSkillEditPage")

function ResearchControllerLayer:New(parentTransform, onback, onHomeBack, initTeams, onloadcomplete)
    local self = {}
    setmetatable(self, ResearchControllerLayer)
    self.parentTransform = parentTransform
    self.onback = onback
    self.onHomeBack = onHomeBack
    self.initTeams = initTeams
    self._uiClass = ResearchControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.NewBase.ResearchControllerLayer", AsyncUI.pack(parentTransform, onback, onHomeBack, initTeams), onloadcomplete)
end

function ResearchControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Base/SkillResearch",
        "UI/Cover/blankborder",
        "UI/Team/ModuleSkillItem"
    }, oncomplete)
end

function ResearchControllerLayer:afterpreload(parentTransform, onback, onHomeBack, initTeams)



    self.onBack = onback
    self.onHomeBack = onHomeBack

    LuaResManager:loadRes(
        "Base",
        "SkillResearch",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one
        end, true, false)
    )


    self.page = AsyncUI.new(CommonSkillEditPage, self.transform, handler(self, self.onBackClick), handler(self, self.onHomeBackClick), initTeams)
    
    return self

end

function ResearchControllerLayer:Show(b, teamIdx)
    self.page:Show(b, teamIdx)
end

function ResearchControllerLayer:onBackClick()
    if self.onBack ~= nil then
        self.onBack()
    end
    destroy(self.gameObject)
end

function ResearchControllerLayer:onHomeBackClick( )
    if self.onHomeBack ~= nil then
        self.onHomeBack()
    end
    destroy(self.gameObject)
end


AsyncUI.install(ResearchControllerLayer, "ControllerLayer.NewBase.ResearchControllerLayer", 5, true)
return ResearchControllerLayer
