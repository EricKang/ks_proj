local FriendItem = {}

FriendItem.__index = FriendItem


local PortraitConfig = require "Config.PortraitConfig"
function FriendItem:Init()
    self.go_Friend = self.transform:Find("Friend").gameObject
    self.go_Apply = self.transform:Find("Apply").gameObject
    self.go_Recommend =  self.transform:Find("Recommend").gameObject
    self.go_Blacklist = self.transform:Find("Blacklist").gameObject


    self.tex_lv=self.transform:Find("Lv/lv"):GetComponent("Text");
    self.tex_name = self.transform:Find("name"):GetComponent("Text")
    self.tex_guildName = self.transform:Find("guildName"):GetComponent("Text")
    self.HandblankIcon = self.transform:Find("Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")
    self.transform:Find("Head"):GetComponent("JButton"):SetOnClickLuaCallback(
    function(_jb)
        self:ShowFriend()
    end);


    self.go_online =self.transform:Find("online").gameObject
    self.go_outline =self.transform:Find("outline").gameObject

    self.tex_outline = self.transform:Find("outline/t"):GetComponent("Text")


    self.go_new_talk = self.transform:Find("Friend/use/talkbtn/new").gameObject;



    self.fightbtn =self.transform:Find("Friend/use/fightbtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnFightBtnClick()
        end
    )
    self.receivebtn =self.transform:Find("Friend/use/receivebtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnReceiveBtnClick()
        end
    )
    self.givebtn =self.transform:Find("Friend/use/givebtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnGiveBtnClick()
        end
    )
    self.roombtn =self.transform:Find("Friend/use/roombtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnRoomBtnClick()
        end
    )

    self.fightbtn_go1 =self.transform:Find("Friend/use/fightbtn").gameObject;
    self.receivebtn_go1 =self.transform:Find("Friend/use/receivebtn").gameObject;
    self.givebtn_go1 =self.transform:Find("Friend/use/givebtn").gameObject;
    self.roombtn_go1 =self.transform:Find("Friend/use/roombtn").gameObject;
    self.roombtn_go1:SetActive(false)

    self.fightbtn_go2 =self.transform:Find("Friend/notuse/fightbtn").gameObject;
    self.receivebtn_go2 =self.transform:Find("Friend/notuse/receivebtn").gameObject;
    self.givebtn_go2 =self.transform:Find("Friend/notuse/givebtn").gameObject;
    self.roombtn_go2 =self.transform:Find("Friend/notuse/roombtn").gameObject;
    self.roombtn_go2:SetActive(false)

    self.talkbtn =self.transform:Find("Friend/use/talkbtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnTalkBtnClick()
        end
    )


    self.Apply_nobtn =self.transform:Find("Apply/nobtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnApplyNotClick()
        end
    )
    self.Apply_yesbtn =self.transform:Find("Apply/yesbtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnApplyYesClick()
        end
    )
    self.Recommend_addbtn  =self.transform:Find("Recommend/addbtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnRecommendAddClick()
        end
    )
    self.go_Recommend_add=self.transform:Find("Recommend/addbtn").gameObject;
    self.go_Recommend_not=self.transform:Find("Recommend/notadd"):GetComponent("Text");
    self.Recommend_type=0;--1可添加，0不可添加

    self.Blacklist_delbtn =self.transform:Find("Blacklist/delbtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnBlacklistDelClick()
        end
    )

    self.Item=nil;

end

function FriendItem:SetItem(Type, Transform, item, onClick)
    local self = {}
    setmetatable(self, FriendItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self.onClick = onClick

    self:Init()

    self:refreshMe(Type, item)

    return self
end

function FriendItem:refreshMe(_type, item)
    self.Item=item;

    self.Uid = item.uid
    self.Id = item.id

       
    self.tex_name.text=item.nickname;
    self.tex_guildName.text = item.guild_name or GetUITransTex("10909")
    self.tex_lv.text=item.lv;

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


    --[[
            
    --获取当前称号
    local hid = item.title
    if hid == nil then
        self.info_title.text = GetUITransTex(10086);
    else
        local questJo = PortraitConfig.instance():getCfgWithId(hid)
        self.info_title.text = questJo.name;
    end
    ]]



    self:SetShowType(_type)
end

function FriendItem:SetShowType(Type)
    self.go_Friend:SetActive(false)
    self.go_Apply:SetActive(false)
    self.go_Recommend:SetActive(false)
    self.go_Blacklist:SetActive(false)
    self:SetNew(false)

    if Type == 1 then
        -- local x = 1 friendId = friend.UID.Replace('@', '_');
        -- SetNew(ChatroomController.Instance.IsPrivateHaveNewTalk(friendId));
        --好友
        self.go_Friend:SetActive(true)

        --看好友是否可以pvp
        if self.Item.online then
            self.fightbtn_go1:SetActive(self.Item.friend_invite==1)
            self.fightbtn_go2:SetActive(self.Item.friend_invite~=1)
        else
            self.fightbtn_go1:SetActive(false)
            self.fightbtn_go2:SetActive(true)
        end

        if GBIns:getBuildingByBid(101)==nil then
            self.roombtn_go1:SetActive(false)
            self.roombtn_go2:SetActive(true)
        else
            --判断是否可以进入房间
            self.roombtn_go1:SetActive( self.Item.parlor_state)
            self.roombtn_go2:SetActive(not self.Item.parlor_state)
        end

        self.roombtn_go1:SetActive(false)
        self.roombtn_go2:SetActive(false)
    

    elseif Type == 2 then
        --申请
        self.go_Apply:SetActive(true)
    elseif Type == 3 then
        --推荐
        self.go_Recommend:SetActive(true);

        if self.Item.recomendType==0 then
            self.go_Recommend_add:SetActive(true);
            self.go_Recommend_not.gameObject:SetActive(false);
        else
            self.go_Recommend_add:SetActive(false);
            self.go_Recommend_not.gameObject:SetActive(true);
            if self.Item.recomendType==1 then
                --申请中
                self.go_Recommend_not.text=GetUITransTex(10698);
            else
                --已添加
                self.go_Recommend_not.text=GetUITransTex(10699);
            end
        end
        
    elseif Type == 4 then
        --黑名单
        self.go_Blacklist:SetActive(true)
    end


    self.go_online:SetActive(self.Item.online)
    self.go_outline:SetActive(not self.Item.online)
    if not self.Item.online then
        local offlineInterval = GBIns:GetServerTime() - (self.Item.login_time or 0)
        local rs = timestamp2Common(offlineInterval)
        local str = ""
        -- if rs.year < 1 then
        --     if rs.month < 1 then
        if rs.day < 1 then
            if rs.hour < 1 then
                str = string.format( GetUITransTex(10175), "".. rs.minute)
            else    
                str = string.format( GetUITransTex(10176), "".. rs.hour)
            end
        else
            if rs.day >= 7 then
                str = GetUITransTex(10731)
            else
                str = string.format( GetUITransTex(10177), "".. rs.day)
            end
        end
        --     else
        --         str = rs.month .. "月前"
        --     end
        -- else
        --     str = rs.year.. " 年前" 
        -- end
        self.tex_outline.text = str
    end


    if self.Item.gain_point==1 then
        self.receivebtn_go1:SetActive(true)
        self.receivebtn_go2:SetActive(false)
    else
        self.receivebtn_go1:SetActive(false)
        self.receivebtn_go2:SetActive(true)
    end

    if self.Item.give_point==1 then
        self.givebtn_go1:SetActive(false)
        self.givebtn_go2:SetActive(true)
    else
        self.givebtn_go1:SetActive(true)
        self.givebtn_go2:SetActive(false)
    end

end



function FriendItem:OnRoomBtnClick()

    local pms={};
    pms.type="visitroom";
    pms.id=self.Uid;

    self.onClick(pms)

end

function FriendItem:SetNew(bool)
    self.go_new_talk:SetActive(bool)
end

--详情
function FriendItem:ShowFriend()
    local pms={};
    pms.type="showinfo";
    pms.item=self.Item;
    

    self.onClick(pms)
end

--战斗
function FriendItem:OnFightBtnClick()
    local pms={};
    pms.type="makepvp";
    pms.id=self.Item.id;

    self.onClick(pms)


end

--领取
function FriendItem:OnReceiveBtnClick()
    local pms={};
    pms.type="receivepoint";
    pms.id=self.Id;

    self.onClick(pms)
end
--赠送
function FriendItem:OnGiveBtnClick()
    local pms={};
    pms.type="givepoint";
    pms.id=self.Id;

    self.onClick(pms)
end

function FriendItem:OnTalkBtnClick()
    self.onClick(self)
end

--拒绝好友
function FriendItem:OnApplyNotClick()
    local pms={};
    pms.type="rejectfriend";
    pms.id=self.Id;

    self.onClick(pms)
end

--同意好友
function FriendItem:OnApplyYesClick()

    
    local pms={};
    pms.type="confirmfriend";
    pms.id=self.Id;

    self.onClick(pms)
end

--添加好友
function FriendItem:OnRecommendAddClick()


    local pms={};
    pms.type="addfriend";
    pms.uid=self.Uid;

    self.onClick(pms)
end

--从黑名单删除
function FriendItem:OnBlacklistDelClick()
    self.onClick(self)
end

return FriendItem
