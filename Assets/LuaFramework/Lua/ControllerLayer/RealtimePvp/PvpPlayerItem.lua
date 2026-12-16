local PvpPlayerItem = {
}
PvpPlayerItem.__index = PvpPlayerItem;
local PortraitConfig = require "Config.PortraitConfig"


function PvpPlayerItem:init()
    self.room_idx = self.transform:Find("roomId"):GetComponent("Text")
    self.head_icon =  self.transform:Find("headIcon"):GetComponent("Image")
    self.head_blank =  self.transform:Find("headBlank"):GetComponent("Image")
    self.creater = self.transform:Find("createrName"):GetComponent("Text")
    self.lv = self.transform:Find("lv"):GetComponent("Text")
    self.attackBtn = self.transform:Find("attackBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onAttackClick()
        end

    )
    --self.roomid = self.transform:Find("roomid"):GetComponent("Text")
end

--SetBuff(cfg,t,ceng)
function PvpPlayerItem:SetItem(Transform,data)
    local self = {}; 
    setmetatable(self, PvpPlayerItem);
    self.transform = Transform
    self:init()
    self:refreshMe(data)
    return self;
end

function PvpPlayerItem:refreshMe(data,idx)
    self.lv.text =GetUITransTex(10047)..":" ..data.ulv
    local questJo = PortraitConfig.instance():getCfgWithId(data.uhead)
    local questJo1 = PortraitConfig.instance():getCfgWithId(data.ufhead)
    self.head_icon.sprite = DD.HeroAtlas[questJo.icon]
    self.head_blank.sprite = DD.HeroAtlas[questJo1.icon]
    self.creater.text = data.uname
    self.room_idx.text = idx
    self.room_code = data.id
    --self.roomId = data.id

end
function PvpPlayerItem:isHavepeople()
    local teams =  GBIns:GetTeam(8)
    local ishave =false
    for k,v in pairs(teams) do
       if v~=(-1) then
           return true
       end  
     end
     return false
 
 end



function PvpPlayerItem:onAttackClick()
    print(self.roomId)
    if self:isHavepeople() then
        GBIns:invitePvp(
            self.room_code,
            function (data)
                RealPvpBox:Show(true,1,nil,data,nil)
            end,
            function()
                print("邀请失败")
            end
        )
    else
        PopBox:ShowPopID(20242)
    end
 

end


return PvpPlayerItem;