local SystemInfoBoardLayer = {
}

SystemInfoBoardLayer.__index = SystemInfoBoardLayer;

-- local LuaResManager = require("Utils.LuaResManager");
local SystemNoteConfig = import("Config.SystemNoteConfig")

function SystemInfoBoardLayer:New(transform) 
    local self = {}; 
    setmetatable(self, SystemInfoBoardLayer); 

    self.gameObject = transform.gameObject;
    self.transform = transform;

    self.tex_info = self.transform:Find("desc"):GetComponent("Text")
    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onHideClick));

    -- self:ShowContent(_Text)
    return self;  
end

function SystemInfoBoardLayer:refreshInfo(n)
    local sysJo = SystemNoteConfig.instance():getCfgWithId(n)
    if sysJo then
        self.tex_info.text = sysJo.desc 
    else
        self.tex_info.text = ""
    end
end

function SystemInfoBoardLayer:onCloseClick()
end

function SystemInfoBoardLayer:onHideClick( )
    --删除一个返回键
    DD:DelOneBackBtn()
    self:Show(false)
end

function SystemInfoBoardLayer:Show(b)
    self.gameObject:SetActive(b)
    if b then
        --返回键注册
        DD:AddBackBtn(function (  )
            self:onHideClick();
        end);
    end
end


function SystemInfoBoardLayer:ShowContent(_text)
    -- var sysJo = AssetMgr.SystemNoteDic[n];
    self.tex_info.text = _text;
end


return SystemInfoBoardLayer