local FriendInfo = {}

FriendInfo.__index = FriendInfo
local PortraitConfig = require "Config.PortraitConfig"

function FriendInfo:New(Transform,onAddClick,onDelClick)
    local self = {}; 
    setmetatable(self, FriendInfo)
    self.transform = Transform
    self.gameObject = Transform.gameObject

    self.name = self.transform:Find("name"):GetComponent("Text")
    self.id = self.transform:Find("id"):GetComponent("Text")
    self.lv = self.transform:Find("lv"):GetComponent("Text")

    self.HandblankIcon = self.transform:Find("Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")

    self.gameObject:SetActive(false);

    self.closeBtn = self.transform:Find("btn");
    self.closeBtn:GetComponent("JButton"):SetOnClickLuaCallback(function (_jb)
        self:OnClose()
    end);


    self.Item=nil;

    self.addBtn = self.transform:Find("addBtn");
    self.addBtn:GetComponent("JButton"):SetOnClickLuaCallback(function (_jb)
        
        local pms={};
        pms.type="addfriend";
        pms.uid=self.Item.uid;
        onAddClick(pms);
        self:OnClose()
    end);

    self.delBtn = self.transform:Find("delBtn");
    self.delBtn:GetComponent("JButton"):SetOnClickLuaCallback(function (_jb)
        
        local pms={};
        pms.type="delfriend";
        pms.id=self.Item.id;
        pms.nickname=self.Item.nickname;
        onDelClick(pms);
        self:OnClose()
    end);

    return self
end

function FriendInfo:OnClose()
    self.gameObject:SetActive(false);
    --删除一个返回键
    DD:DelOneBackBtn()
end

function FriendInfo:Show(item,type)

    --返回键注册
    DD:AddBackBtn(function (  )
        self:OnClose();
    end);

    self.Item=item;

    self.gameObject:SetActive(true);

    self.name.text=item.nickname;
    self.lv.text="LV."..item.lv;
    self.id.text="UID:"..item.uid;

    --获取当前头像框
    self.HandBlankID = item.fhead
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    if questJo then
        self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
        self.HandblankIcon:SetNativeSize()
    end


    
    --获取当前头像
    self.HandID = item.head
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
    if questJo then
        self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]
    end

    --添加好友
    if type==1 then
        self.addBtn.gameObject:SetActive(true)
        self.delBtn.gameObject:SetActive(false)
    end
    --删除好友
    if type==2 then
        self.addBtn.gameObject:SetActive(false)
        self.delBtn.gameObject:SetActive(true)
    end

end

return FriendInfo
