local AsyncUI = require("Utils.AsyncUI")
local PvpWaitRoom = {}
PvpWaitRoom.__index = PvpWaitRoom

local LuaResManager = require("Utils.LuaResManager")
local EventDispatcher = require("Common.EventDispatcher")
local PortraitConfig = require "Config.PortraitConfig"
local RealtimePvpController = require "ControllerLayer.RealtimePvpController"
WaitRoom = nil

function PvpWaitRoom.instance()
    if PvpWaitRoom.__instance == nil then
        PvpWaitRoom.__instance = PvpWaitRoom:New(GameObject.Find("GB/GBCVS").transform, nil)
        WaitRoom = PvpWaitRoom.__instance
    end

    return PvpWaitRoom.__instance
end

function PvpWaitRoom:New(transform, showcreate, onloadcomplete)
    local self = {}
    setmetatable(self, PvpWaitRoom)
    self.transform = transform
    self.showcreate = showcreate
    self._uiClass = PvpWaitRoom
    return AsyncUI.begin(self, "ControllerLayer.RealtimePvp.PvpWaitRoom", AsyncUI.pack(transform, showcreate), onloadcomplete)
end

function PvpWaitRoom:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/TwoStage/PvpWaitRoom"
    }, oncomplete)
end

function PvpWaitRoom:afterpreload(transform, showcreate)
    if self.isInited then
        return
    end
    self.isInited = true


    self.showcreate =showcreate
    LuaResManager:loadRes(
        "TwoStage",
        "PvpWaitRoom",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform);
            _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one

        end, true, false)
    )

    self.tr_content = self.transform:Find("wait/content")
    self.go_content = self.transform:Find("wait/content").gameObject
    --self.tt_wait = self.tr_content:Find("waitt"):GetComponent("Text")
    self.createRoomBtn = self.tr_content:Find("exitRoomBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onCloseRoom()
        end, true, false)
    )
    self.content_t = self.tr_content:Find("roomId/Text"):GetComponent("Text")
    self.roomId = self.tr_content:Find("roomId/roomName"):GetComponent("Text")
    self.head_icon = self.tr_content:Find("head/icon"):GetComponent("Image")
    self.head_blank = self.tr_content:Find("head/blank"):GetComponent("Image")
    self.go_searcht = self.tr_content:Find("t").gameObject
    self.hide_anim = self.transform:GetComponent("Animator")
    self.go_backBtn = self.tr_content:Find("backBtn").gameObject

    self.content_exitBtn = self.tr_content:Find("exitRoomBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onCloseRoom()
        end, true, false)
    )

  
    self.backBtn = self.tr_content:Find("backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function ()
            self:onBackClick()
        end, true, false)
    )
 

    self.tr_smallwait =self.transform:Find("wait/smallwait")
    self.go_wait = self.transform:Find("wait/smallwait").gameObject
    self.smallname = self.tr_smallwait:Find("roomId/roomName"):GetComponent("Text")
    self.smallt = self.tr_smallwait:Find("roomId/Text"):GetComponent("Text")
    self.smallhead = self.tr_smallwait:Find("head/icon"):GetComponent("Image")
    self.smallheadblank = self.tr_smallwait:Find("head/blank"):GetComponent("Image")
    self.go_showBtn = self.tr_smallwait:Find("showBtn").gameObject
    self.go_hideBtn = self.tr_smallwait:Find("hideBtn").gameObject
    self.go_lookBtn = self.tr_smallwait:Find("lookBtn").gameObject
    self.go_searchtt = self.tr_smallwait:Find("t").gameObject
    self.exitBtn = self.tr_smallwait:Find("exitRoomBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onCloseRoom()
        end, true, false)
    )
    self.showBtn = self.tr_smallwait:Find("showBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function ()
            self:onShowClick()
        end, true, false)
    )
    self.hideBtn = self.tr_smallwait:Find("hideBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function ()
            self:onHideClick()
        end, true, false)
    )
    self.lookBtn = self.tr_smallwait:Find("lookBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function ()
            self:onLookClick()
        end, true, false)
    )
    self.go_content:SetActive(true)
    self.gameObject:SetActive(false)
    return self

end

function PvpWaitRoom:GetBackFunc(func)
    self.back = func
end

function PvpWaitRoom:onLookClick()
    return AsyncUI.run(function()
    AsyncUI.new(RealtimePvpController, GameObject.Find("CVS").transform, NOP, NOP, NOP, true)
    --self.go_lookBtn:SetActive(false)
    self.go_backBtn:SetActive(true)
    self.go_hideBtn:SetActive(false)
    self.go_showBtn:SetActive(true)
    self.go_content:SetActive(true)
    self.go_wait:SetActive(false)

    end)
end
function PvpWaitRoom:onShowClick()
      self.go_hideBtn:SetActive(true)
      self.go_showBtn:SetActive(false)
      self.hide_anim:SetInteger("state", 2)
end

function PvpWaitRoom:FromBackClick()
    self.go_wait:SetActive(true)
    self.go_content:SetActive(false)
    self.go_hideBtn:SetActive(false)
    self.go_showBtn:SetActive(true)
    self.hide_anim:SetInteger("state", 1)
end


function PvpWaitRoom:onBackClick()
    --self.go_lookBtn:SetActive(true)
    self.go_wait:SetActive(true)
    self.go_content:SetActive(false)
    self.go_hideBtn:SetActive(false)
    self.go_showBtn:SetActive(true)
    self.hide_anim:SetInteger("state", 1)
    EventDispatcher.instance():dispatchEvent("onBackPvp")
end
function PvpWaitRoom:onHideClick()
    self.go_hideBtn:SetActive(false)
    self.go_showBtn:SetActive(true)
    self.hide_anim:SetInteger("state", 1)
end
function PvpWaitRoom:StartWait()
    self.go_hideBtn:SetActive(true)
    self.go_showBtn:SetActive(false)
    --[[if self.tw_waitt~= nil then
        self.tw_waitt:Kill()
    end
    --]]
    --self.tt_wait.text = GetUITransTex(10373)
    --self.tw_waitt = self.tt_wait:DOText(GetUITransTex(10373) .. "...", 1.8):SetLoops(-1)
    --self.room_name.text = "myRoom"
end

function PvpWaitRoom:getData(data,state)
    self.room_id = data.id
    self.state= state
  
end

function PvpWaitRoom:ShowWait()
    self.go_wait:SetActive(true)

    self.go_content:SetActive(false)

end

function PvpWaitRoom:isShowContent()

        self.go_content:SetActive(true)
        self.go_wait:SetActive(false)
     
end

function PvpWaitRoom:Show(b)
    self.gameObject:SetActive(b)
    if b then
        self:StartWait()
        self:onShowClick()
        self.roomId.text =self.room_id
        self.content_t.text = GetUITransTex(11299)..":"
        local questJo = PortraitConfig.instance():getCfgWithId(GBIns.head)
        local questJo1 = PortraitConfig.instance():getCfgWithId(GBIns.fhead)
        self.head_icon.sprite = DD.HeroAtlas[questJo.icon]
        self.head_blank.sprite = DD.HeroAtlas[questJo1.icon]
        self.smallhead.sprite = DD.HeroAtlas[questJo.icon]
        self.smallheadblank.sprite = DD.HeroAtlas[questJo1.icon]
        self.smallname.text =self.room_id
        self.smallt.text = GetUITransTex(11299)..":"
        --self.go_content:SetActive(true)
        
        --self.go_wait:SetActive(false)
        if self.state==1 then
            self.go_searcht:SetActive(true)
            self.go_searchtt:SetActive(true)
            
        else
            self.go_searcht:SetActive(false)
            self.go_searchtt:SetActive(false)

        end
    else
            EventDispatcher.instance():dispatchEvent("ShowCreate")
        
    end

end

function PvpWaitRoom:isShow()
    if self.gameObject.activeSelf then
        return false
    else
        return true
    end
end

function PvpWaitRoom:onCloseRoom()
    --[[if self.tw_waitt~= nil then
        self.tw_waitt:Kill()
    end
    --]]
    GBIns:closeRoom(
        nil,
        AsyncUI.action(function ()
            EventDispatcher.instance():dispatchEvent("ShowCreate");
            self:Show(false)
        end, true, false),
        AsyncUI.action(function ()
            
        end, true, false)
    )

    
end




AsyncUI.install(PvpWaitRoom, "ControllerLayer.RealtimePvp.PvpWaitRoom", 3, true)
return PvpWaitRoom