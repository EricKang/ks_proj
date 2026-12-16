local LeaderInfo = {
}

LeaderInfo.__index = LeaderInfo;

function LeaderInfo:New(Transform,onClose) 

    local self = {}; 
    setmetatable(self, LeaderInfo); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;

    self.tex = self.transform:Find("tt"):GetComponent("Text")
 
    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function (_jb)
        --关闭
        self.gameObject:SetActive(false);
        onClose();
    end);

    
    self.gameObject:SetActive(false);

    return self; 
end


function LeaderInfo:SetInfo(txt)

    self.gameObject:SetActive(true);

    self.tex.text=txt;
    
end




return LeaderInfo