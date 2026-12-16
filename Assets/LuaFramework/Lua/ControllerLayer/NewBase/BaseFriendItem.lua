local BaseFriendItem = {}

BaseFriendItem.__index = BaseFriendItem

local PortraitConfig = require "Config.PortraitConfig"
local NewBaseBuildConfig = import("Config.NewBaseBuildConfig")

function BaseFriendItem:New(tr, onVisit)
    local self = {}
    setmetatable(self, BaseFriendItem)

    self.transform = tr
    self.gameObject = tr.gameObject

    local lvbg = tr:Find("lvbg")
    local lv = lvbg:Find("lv")
    self.tex_lv = lv:GetComponent("Text")
    self.HandblankIcon = self.transform:Find("Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")

    self.tex_name = self.transform:Find("name"):GetComponent("Text")
    self.tex_guildName = self.transform:Find("guild"):GetComponent("Text")

    self.roomName = self.transform:Find("room/t"):GetComponent("Text")
    self.roomLv = self.transform:Find("room/lv"):GetComponent("Text")

    self.onlineTxt = self.transform:Find("isonline/Text"):GetComponent("Text")

    tr:Find("visitbtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            onVisit(self.data)
        end
    )

    --泰文适配
    if getCurrentLan() == "Thai" then
        self.tr_onlineTxt = self.transform:Find("isonline/Text")
        self.tr_onlineTxt.sizeDelta = Vector2(self.tr_onlineTxt.sizeDelta.x, self.tr_onlineTxt.sizeDelta.y + 10)
        self.tr_roomName = self.transform:Find("room/t")
        self.tr_roomLv = self.transform:Find("room/lv")
        self.tr_roomName.sizeDelta = Vector2(self.tr_roomName.sizeDelta.x, self.tr_roomName.sizeDelta.y + 15)
        self.tr_roomLv.sizeDelta = Vector2(self.tr_roomLv.sizeDelta.x, self.tr_roomLv.sizeDelta.y + 10)
    end

    return self
end

function BaseFriendItem:refreshMe(data)
    self.data = data

    self.tex_name.text = data.nickname
    self.tex_guildName.text = data.guild_name or GetUITransTex("10909")
    self.tex_lv.text = data.lv

    --获取当前头像框
    self.HandBlankID = data.fhead
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    if questJo then
        self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
        self.HandblankIcon:SetNativeSize()
    end

    --获取当前头像
    self.HandID = data.head
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
    if questJo then
        self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]
    end

    if self.data.online then
        self.onlineTxt.text = GetUITransTex(10173)
    else
        self.onlineTxt.text = GetUITransTex(10174)
    end

    local openId = tonumber(self.data.base_open_visit)
    local bid = math.floor(openId / 100)

    local bcfg = NewBaseBuildConfig.instance():getCfgWithId(bid)
    local buildName = bcfg.name
    if bid == 104 then
        buildName = buildName .. openId % 10
    end
    self.roomName.text = buildName
    self.roomLv.text = tostring(data.base_build_lv)
end

return BaseFriendItem
