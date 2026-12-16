local AsyncUI = require("Utils.AsyncUI")
local RuleBoxLayer = {
}

RuleBoxLayer.__index = RuleBoxLayer;

local LuaResManager = require("Utils.LuaResManager");
local SystemNoteConfig = import("Config.SystemNoteConfig")

function RuleBoxLayer:New(parentTransform, index, onloadcomplete)
    local self = {}
    setmetatable(self, RuleBoxLayer)
    self.parentTransform = parentTransform
    self.index = index
    self._uiClass = RuleBoxLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.RuleBoxLayer", AsyncUI.pack(parentTransform, index), onloadcomplete)
end

function RuleBoxLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/RuleInfoBox"
    }, oncomplete)
end

function RuleBoxLayer:afterpreload(parentTransform, index)



    LuaResManager:loadRes("TwoStage",'RuleInfoBox'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform;
        _go.transform:SetParent(parentTransform);
        _go.transform.localScale = Vector3.one
        _go.transform.localPosition = Vector3(0,0,0)
    end, true, false));
    
    self.tex_info = Util.FindChild(self.transform,"desc"):GetComponent("Text")
    self.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnClickHideInfo()
    end, true, false));
    
    self:RefeshInfo(index)


    --返回键注册
    DD:AddBackBtn(AsyncUI.action(function (  )
        self:OnClickHideInfo()
    end, true, false));

    return self

end

--显示弹出字体
function RuleBoxLayer:RefeshInfo(index)
    if index ~= nil then
        local sysJo = SystemNoteConfig.instance():getCfgWithId(index);
        if sysJo then
            self.tex_info.text = sysJo.desc;
        else
            self.tex_info.text = ""
        end
    end
end

function RuleBoxLayer:showInfoByText(text)
    self.tex_info.text = text
end

function RuleBoxLayer:OnClickHideInfo()
    --删除一个返回键
    DD:DelOneBackBtn()
    destroy( self.gameObject)
end




AsyncUI.install(RuleBoxLayer, "ControllerLayer.TwoStageBox.RuleBoxLayer", 3, true)
return RuleBoxLayer