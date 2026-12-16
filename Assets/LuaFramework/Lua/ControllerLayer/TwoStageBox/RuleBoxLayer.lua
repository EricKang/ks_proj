local RuleBoxLayer = {
}

RuleBoxLayer.__index = RuleBoxLayer;

local LuaResManager = require("Utils.LuaResManager");
local SystemNoteConfig = import("Config.SystemNoteConfig")

function RuleBoxLayer:New(parentTransform, index) 
    local self = {}; 
    setmetatable(self, RuleBoxLayer); 

    LuaResManager:loadRes("TwoStage",'RuleInfoBox'  ,function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform;
        _go.transform:SetParent(parentTransform);
        _go.transform.localScale = Vector3.one
        _go.transform.localPosition = Vector3(0,0,0)
    end);
    
    self.tex_info = Util.FindChild(self.transform,"desc"):GetComponent("Text")
    self.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:OnClickHideInfo()
    end);
    
    self:RefeshInfo(index)


    --返回键注册
    DD:AddBackBtn(function (  )
        self:OnClickHideInfo()
    end);

    return self;  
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



return RuleBoxLayer