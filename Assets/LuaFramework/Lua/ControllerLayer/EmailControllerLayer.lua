local AsyncUI = require("Utils.AsyncUI")
local EmailControllerLayer = {
    --邮件列表
    tr_emailRoot = nil,
    eamil_item = nil,
    EmailItems = {},
    --无限列表
    SCView = nil
}

EmailControllerLayer.__index = EmailControllerLayer

local LuaResManager = require("Utils.LuaResManager")

local CurControllerLayer = require "ControllerLayer.CurControllerLayer"

local EmailItem = import(".Email.EmailItem")
local GBLua = require("Entity.GBLua")
local PopItem = import(".PopItem.PopItem")
local PopStone = import(".PopItem.PopStone")
local PopHero = import(".PopItem.PopHero")
local PopDress = import(".PopItem.PopDress")

function EmailControllerLayer:New(parentTransform, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, EmailControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = EmailControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.EmailControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish), onloadcomplete)
end

function EmailControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Email/EmailController",
        "UI/Email/EmailItem"
    }, oncomplete)
end

function EmailControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    LuaResManager:loadRes(
        "Email",
        "EmailController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform);
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one

            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
        end, true, false)
    )

    --标题栏货币
    self.Cur =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform:Find("title"),
        AsyncUI.action(function()
            self.Cur:RefeshTitle()
            self.gameObject:SetActive(true)
        end, true, false),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false),
        nil,
        5,
        AsyncUI.action(function()
            self.gameObject:SetActive(false)
        end, true, false)
    )

    --返回
    local backBtn =
        Util.FindChild(self.gameObject.transform, "backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
    local backHomeBtn =
        Util.FindChild(self.gameObject.transform, "backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    --一键领取
    local AllGetBtn =
        Util.FindChild(self.gameObject.transform, "getAllBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnAllGetClick()
        end, true, false)
    )

    --删除已读
    local AllGetBtn =
        Util.FindChild(self.gameObject.transform, "delAllBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnAllReadClick()
        end, true, false)
    )

    --领取
    local GetBtn =
        Util.FindChild(self.gameObject.transform, "getBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnGetCkick()
        end, true, false)
    )

    self.go_btn_get = self.gameObject.transform:Find("getBtn").gameObject
    self.go_btn_get:SetActive(false)
    self.tex_lingqu = self.gameObject.transform:Find("getBtn/title"):GetComponent("Text")

    --邮件
    self.EmailItems = {}
    self.tr_emailRoot = Util.FindChild(self.gameObject.transform, "ShowList")
    LuaResManager:loadRes(
        "Email",
        "EmailItem",
        AsyncUI.action(function(_prefab)
            self.eamil_item = newObject(_prefab)
        end, true, false)
    )
    self.eamil_item.transform:SetParent(self.tr_emailRoot.transform)
    self.eamil_item:SetActive(false)

    --邮件内容
    self.tr_list = self.transform:Find("info/info/content/list")
    self.infotitle = Util.FindChild(self.gameObject.transform, "InfoTitle"):GetComponent("Text")
    self.infofrom = Util.FindChild(self.gameObject.transform, "InfoFrom"):GetComponent("Text")
    self.nullMailGo = Util.FindChild(self.gameObject.transform, "nullMail").gameObject
    self.infotime = Util.FindChild(self.gameObject.transform, "InfoTime"):GetComponent("Text")
    self.info = Util.FindChild(self.gameObject.transform, "infocontent"):GetComponent("Text")

    --附件

    self.tr_itemRoot = self.transform:Find("items")
    self.go_item = self.tr_itemRoot:Find("PopItem").gameObject
    self.go_item:SetActive(false)

    self.go_hero = self.tr_itemRoot:Find("PopHero").gameObject
    self.go_hero:SetActive(false)

    self.go_dress = self.tr_itemRoot:Find("PopDress").gameObject
    self.go_dress:SetActive(false)

    self.go_stone = self.tr_itemRoot:Find("PopStone").gameObject
    self.go_stone:SetActive(false)

    self.popitems = {}

    --每个创建5个
    for i = 1, 5 do
        local go = newObject(self.go_item)
        go:SetActive(false)
        go.transform:SetParent(self.tr_itemRoot)
        go.transform.localScale = Vector3(0.6720597, 0.6720597, 1)
        go.transform.localPosition = Vector3(0, 0, 0)
        local psi = PopItem:New(go.transform)
        table.insert(self.popitems, psi)
    end
    for i = 1, 5 do
        local go = newObject(self.go_hero)
        go:SetActive(false)
        go.transform:SetParent(self.tr_itemRoot)
        go.transform.localScale = Vector3(0.6164717, 0.6164717, 1)
        go.transform.localPosition = Vector3(0, 0, 0)
        local psi = PopHero:New(go.transform)
        table.insert(self.popitems, psi)
    end
    for i = 1, 5 do
        local go = newObject(self.go_dress)
        go:SetActive(false)
        go.transform:SetParent(self.tr_itemRoot)
        go.transform.localScale = Vector3(0.6164717, 0.6164717, 1)
        go.transform.localPosition = Vector3(0, 0, 0)
        local psi = PopDress:New(go.transform)
        table.insert(self.popitems, psi)
    end
    for i = 1, 5 do
        local go = newObject(self.go_stone)
        go:SetActive(false)
        go.transform:SetParent(self.tr_itemRoot)
        go.transform.localScale = Vector3(0.6164717, 0.6164717, 1)
        go.transform.localPosition = Vector3(0, 0, 0)
        local psi = PopStone:New(go.transform)
        table.insert(self.popitems, psi)
    end

    self.selectedMail = nil

    self.SCView = self.tr_emailRoot:GetComponent("SuperScrollViewController")
    self:GetEmailList()

    self.SCView:NewScroll(
        self.eamil_item,
        0,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshEmail(Tr_item, _ItemId)
        end, true, false)
    )

    self:Show(true)

    return self

end

function EmailControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        self:RefeshEmail()
    end
    if not (bool) then
    end

    if bool then
        --返回键注册
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:onBackBtnClick()
            end, true, false)
        )
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end
function EmailControllerLayer:onBackBtnClick()
    self:Show(false)
    self:ClearGC()
    destroy(self.gameObject)
    self:onfinished()
end

function EmailControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    self:ClearGC()
    destroy(self.gameObject)
    self:onAllfinish()
end

function EmailControllerLayer:ClearGC()
    self.MenuTags = {}
    self.EmailItems = {}
    self.AchiItems = {}
    self.ShowList = {}
end

--刷新邮件
function EmailControllerLayer:RefeshEmail()
    self.infotitle.text = ""
    self.infofrom.text = ""
    self.infotime.text = ""
    self.info.text = ""
    self.go_btn_get:SetActive(false)
    self.Cur:RefeshTitle()

    self:ContiRefeshEmail()
    self.nullMailGo:SetActive((#self.ShowList == 0))
end

--刷新邮件内容
function EmailControllerLayer:ShowMailInfo(_ei)
    self.selectedMail = _ei

    self.tr_list.localPosition = Vector3(self.tr_list.localPosition.x, 146.4, 0)
    self.infotitle.text = _ei.title.text
    --self.infofrom.text = "来自：系统";
    self.infofrom.text = ""
    self.infotime.text = _ei.timeHour
    self.info.text = _ei.content

    --清空附件
    for i = 1, #self.popitems do
        self.popitems[i].gameObject:SetActive(false)
    end

    --刷新道具
    if _ei.rewards ~= nil then
        --if(_ei.status ~= 2) then
        self:RefeshMailItem(_ei)
    --end
    end

    --按钮
    if _ei.status == 0 or _ei.status == 1 then
        self.tex_lingqu.text = GetUITransTex(10137)
    elseif _ei.status == 2 then
        self.tex_lingqu.text = GetUITransTex(10222)
    end

    if _ei.rewards == nil then
        self.go_btn_get:SetActive(false)
    else
        self.go_btn_get:SetActive(true)
    end

    --[[//刷新道具
    --logError(it.Mail.ID + " read " + it.Mail.Read);
    if (!string.IsNullOrEmpty(_ei.Mail.Template.RewardStr) &&
        string.IsNullOrEmpty(_ei.Mail.Template.Url))
    {
        if(_ei.Mail.Read == 0)
            self：RefeshMailItem(_ei);
    }

    if (!string.IsNullOrEmpty(_ei.Mail.Template.Url))
    {
        self.tex_lingqu.text = "跳转";
    }
    else
    {
        self.tex_lingqu.text = _ei.Mail.Read == 0 ? "领取" : "已领取";
    }--]]
end

function EmailControllerLayer:RefeshMailItem(_ei)
    local show = _ei.rewards

    local data = json.decode(show)

    local maxNum = 0

    -- for k, v in pairs(self.popitems) do
    --     v.gameObject:SetActive(false)
    -- end

    --物品
    if data.items ~= nil then
        for k, v in pairs(data.items) do
            if maxNum == 5 then
                break
            end
            for i = 1, #self.popitems do
                local it = self.popitems[i]
                if (not it.gameObject.activeSelf) and it.type == 1 then
                    maxNum = maxNum + 1
                    it.gameObject:SetActive(true)
                    it:SetItem(k, v)
                    it:SetGet(_ei.status == 2)
                    break
                end
            end
            --print(k.."  "..v);
        end
    end

    --角色
    if data.heros ~= nil then
        for i = 1, #data.heros do
            if maxNum == 5 then
                break
            end
            local hero = data.heros[i]
            for j = 1, #self.popitems do
                local it = self.popitems[j]
                if (not it.gameObject.activeSelf) and it.type == 2 then
                    maxNum = maxNum + 1
                    it.gameObject:SetActive(true)
                    it:SetItem(hero)
                    break
                end
            end
            --print(hero.hid.."  "..hero.lv);
        end
    end

    --礼装
    if data.dress ~= nil then
        for i = 1, #data.dress do
            if maxNum == 5 then
                break
            end
            local dress = data.dress[i]
            for j = 1, #self.popitems do
                local it = self.popitems[j]
                if (not it.gameObject.activeSelf) and it.type == 3 then
                    maxNum = maxNum + 1
                    it.gameObject:SetActive(true)
                    it:SetItem(dress)
                    break
                end
            end
            --print(dress.did.."  "..dress.lv);
        end
    end

    --铭文
end

--刷新邮件(不删除原有邮件,切Tag的时候用)
function EmailControllerLayer:ContiRefeshEmail()
    self:GetEmailList()
    self.SCView:ContinueScroll(#self.ShowList)
end

--刷新单个邮件
function EmailControllerLayer:OnRefeshEmail(_transform, ID)
    for k, v in pairs(self.EmailItems) do
        if v.transform == _transform then
            v:refreshMe(self.ShowList[ID + 1])
            return
        end
    end

    local ei =
        EmailItem:SetItem(
        _transform,
        self.ShowList[ID + 1],
        AsyncUI.action(function(_ei)
            self:OnEmailClick(_ei)
        end, true, false)
    )
    table.insert(self.EmailItems, ei)
end

--从表里拿邮件
function EmailControllerLayer:GetEmailList()
    self.ShowList = {}
    -- self.EmailItems = {};

    local mails = GBLua.Instance().mails

    if mails ~= nil then
        for i = 1, #mails do
            table.insert(self.ShowList, mails[i])
        end
    end

    table.sort(
        self.ShowList,
        AsyncUI.action(function(a, b)
            if a.status == b.status then
                if a.status == 0 then
                    local leftDayA = self:getExpireDay(a)
                    local leftDayB = self:getExpireDay(a)
                    --有一个过期时间在三天内，排到前面
                    if not (leftDayA > 3 and leftDayB > 3) then
                        return leftDayA < leftDayB
                    end
                end
                return a.createtime > b.createtime
            else
                return a.status < b.status
            end
        end, true, false)
    )
end

function EmailControllerLayer:getExpireDay(mail)
    local leftday = mail.expire_day

    if leftday == nil or leftday == 0 then
        return 9999
    else
        local SeverTime = GBIns:GetServerTime()
        local nextTime = mail.createtime + leftday * 86400
        --最近的下一个刷新时间
        local LeftTime = nextTime - SeverTime
        local ts = 1
        if LeftTime > 0 then
            ts = math.floor(LeftTime / 86400)
        end
        return ts
    end
end

--一键领取按钮
function EmailControllerLayer:OnAllGetClick()
    --logError("一键领取")

    local isHave = false
    local mails = GBLua.Instance().mails
    if mails ~= nil then
        for i = 1, #mails do
            local mail = mails[i]
            if mail.status ~= 2 and mail.rewards ~= nil then
                isHave = true
            end
        end
    else
        return
    end

    if not isHave then
        PopBox:ShowPopID(20036)
        return
    end

    --点击领取
    GBLua.Instance():getAllMailRewards(
        AsyncUI.action(function()
            self:RefeshEmail()
            if self.selectedMail ~= nil then
                --清空附件
                self.selectedMail.status = 2
                self:ShowMailInfo(self.selectedMail)
                self.selectedMail:MakeSelected(true)
            end
            self.Cur:RefeshTitle()
        end, true, false),
        AsyncUI.action(function(msg)
        end, true, false)
    )
end

--删除已读按钮
function EmailControllerLayer:OnAllReadClick()
    local isHave = false
    local mails = GBLua.Instance().mails
    if mails ~= nil then
        for i = 1, #mails do
            local mail = mails[i]
            if mail.status == 2 or (mail.rewards == nil and mail.status == 1) then
                isHave = true
                break
            end
        end
    else
        return
    end

    if not isHave then
        PopBox:ShowPopID(20183)
        return
    end

    --置空
    self.infotitle.text = ""
    self.info.text = ""
    self.infofrom.text = ""
    self.infotime.text = ""
    --清空附件
    for i = 1, #self.popitems do
        self.popitems[i].gameObject:SetActive(false)
    end
    self.go_btn_get:SetActive(false)

    --点击删除已读
    GBLua.Instance():deleteAllMails(
        AsyncUI.action(function()
            self:RefeshEmail()
            --[[
        if self.selectedMail~=nil then
            self.selectedMail:MakeSelected(true);
            self:ShowMailInfo(self.selectedMail);
        end
        ]]
        end, true, false),
        AsyncUI.action(function(msg)
        end, true, false)
    )
end

--领取按钮
function EmailControllerLayer:OnGetCkick()
    --logError("领取")

    if self.selectedMail == nil then
        return
    end

    --点击领取
    if self.selectedMail.status == 0 or self.selectedMail.status == 1 then
        local id = self.selectedMail.id
        GBLua.Instance():getMailRewards(
            id,
            AsyncUI.action(function(data)
                self:RefeshEmail()
                for k, v in pairs(self.EmailItems) do
                    if v.id == id then
                        self.selectedMail = v
                        v.status = 2
                        self:ShowMailInfo(v)
                        v:MakeSelected(true)
                    end
                end

                PopRewardBox:ShowPopItems(
                    data,
                    AsyncUI.action(function()
                    end, true, false)
                )
            end, true, false),
            AsyncUI.action(function(msg)
                -- PopBox:ShowPopTex(msg);
            end, true, false)
        )
    end
end

--点击邮件
function EmailControllerLayer:OnEmailClick(_ei)
    --点击查阅过
    self:ShowMailInfo(_ei)

    local id = _ei.id
    if _ei.status == 0 then
        GBLua.Instance():readMail(
            _ei.id,
            AsyncUI.action(function()
                -- self:RefeshEmail();
                _ei.data.status = 1
                _ei:refreshMe(_ei.data)
                _ei:MakeSelected(true)
                -- for k, v in pairs(self.EmailItems) do
                --     if v.id == id then
                --         self:ShowMailInfo(v);
                --         v:MakeSelected(true);
                --     end
                -- end
            end, true, false),
            AsyncUI.action(function(msg)
            end, true, false)
        )
    end

    --logError("点击邮件")

    for k, v in pairs(self.EmailItems) do
        v:MakeSelected(false)
    end
    _ei:MakeSelected(true)
end

function EmailControllerLayer:onDestroy()
end


AsyncUI.install(EmailControllerLayer, "ControllerLayer.EmailControllerLayer", 4, true)
return EmailControllerLayer
