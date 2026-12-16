local MaintenanceBox = {}

MaintenanceBox.__index = MaintenanceBox

local LuaResManager = require("Utils.LuaResManager")

function MaintenanceBox:New(tr)
    local self = {}
    setmetatable(self, MaintenanceBox)

    self.transform=tr;
    self.gameObject=tr.gameObject;

    

    --self.tex_info = self.transform:Find(""):GetComponent("Text")

    local btnGo=self.transform:Find("confirm"):GetComponent("JButton");
    
    btnGo:SetOnClickLuaCallback(
        function()
            if isJPChannel() then
               UnityEngine.Application.OpenURL("https://twitter.com/borderreign_JP")
            elseif isENChannel() then
                UnityEngine.Application.OpenURL("https://www.facebook.com/Kingsensegame")
            else
               --点击【官方社区】按钮，跳转至官方社区H5 网页界面
               UnityEngine.Application.OpenURL("https://cafe.naver.com/kingsense")
            end

        end
    )

    if isCnChannel() then
        btnGo.gameObject:SetActive(false);
    end

   
    self.Txt=self.transform:Find("content"):GetComponent("Text");
    
    self.gameObject:SetActive(false)

    return self
end



function MaintenanceBox:Show(b,text)
    self.gameObject:SetActive(b)
    if b then
        self.Txt.text=text;
    else

    end

end

return MaintenanceBox
