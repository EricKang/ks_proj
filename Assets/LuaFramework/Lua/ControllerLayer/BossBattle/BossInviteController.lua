local AsyncUI = require("Utils.AsyncUI")
local BossInviteController = {
}

BossInviteController.__index = BossInviteController;

local BossInviteItem=require "ControllerLayer.BossBattle.BossInviteItem";
local StageDic = require "Config.StageConfig"
local UnitDic = require "Config.UnitConfig"
local GConfig = require("Config.data.GameConfig")
local LuaResManager = require("Utils.LuaResManager")

function BossInviteController:New(parentTransform, onloadcomplete)
    local self = {}
    setmetatable(self, BossInviteController)
    self.parentTransform = parentTransform
    self._uiClass = BossInviteController
    return AsyncUI.begin(self, "ControllerLayer.BossBattle.BossInviteController", AsyncUI.pack(parentTransform), onloadcomplete)
end

function BossInviteController:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/BossBattle/BossInviteController"
    }, oncomplete)
end

function BossInviteController:afterpreload(parentTransform)




    LuaResManager:loadRes(
        "BossBattle",
        "BossInviteController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
        end, true, false)
    )

    local tr=self.transform;


    self.isCanSelect=false;--是否是可选列表

    self.transform:Find("BtnAll"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnInviteClick(1);
    end, true, false));
    self.transform:Find("BtnFriend"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnInviteClick(2);
    end, true, false));
    self.transform:Find("BtnGuild"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnInviteClick(3);
    end, true, false));

    self.go_closeBtn=self.transform:Find("closeBtn").gameObject;
    self.go_closeBtn:SetActive(false);
    self.transform:Find("closeBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:CloseMenu2();
    end, true, false));


    self.go_BtnSelect=self.transform:Find("BtnSelect/select").gameObject;
    self.go_BtnSelect:SetActive(false);
    self.go_menu1=self.transform:Find("menu1").gameObject;
    self.go_menu1:SetActive(false);
    self.transform:Find("BtnSelect"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnMenu1Click();
    end, true, false));


    self.go_Btn1=self.transform:Find("menu1/Btn1/select").gameObject;
    self.go_Btn2=self.transform:Find("menu1/Btn2/select").gameObject;
    self.go_Btn1:SetActive(false);
    self.go_Btn2:SetActive(false);
    self.transform:Find("menu1/Btn1"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnMenu2Click(1);
    end, true, false));
    self.transform:Find("menu1/Btn2"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnMenu2Click(2);
    end, true, false));
    
    self.go_menu2=self.transform:Find("menu2").gameObject;
    self.go_menu2:SetActive(false);

    self.SCView = self.transform:Find("menu2/Scroll View"):GetComponent("SuperScrollViewController")
    self.go_inviteItem=self.transform:Find("menu2/InviteItem").gameObject;
    self.go_inviteItem:SetActive(false);


    self.gameObject:SetActive(false);

    local backBtn = self.transform:Find("backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:Show(false)
    end, true, false));

    self.transform:Find("menu2/Confirm"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        local ids={};
        for i=1,#self.infos do
            if self.infos[i].isInvite then
                table.insert( ids,tostring(self.infos[i].uid ) )
            end
        end
        if #ids==0 then
            PopBox:ShowPopID(20222);
        else
            GBIns:bossHelp(3,self.free_type,self.bossId,ids,AsyncUI.action(function (  )
                PopBox:ShowPopID(20223);
                self:CloseMenu2();
            end, true, false),AsyncUI.action(function (  )
                
            end, true, false))
        end
    end, true, false));

    self.tex_time=self.transform:Find("BossInfo/time"):GetComponent("Text")
    self.tex_lv=self.transform:Find("BossInfo/lv"):GetComponent("Text")
    self.tex_name=self.transform:Find("BossInfo/name"):GetComponent("Text")
    self.tex_hp=self.transform:Find("BossInfo/hp"):GetComponent("Text")
    self.hpCover=self.transform:Find("BossInfo/hpCover"):GetComponent("Image")

    self.UnitDic = UnitDic.instance()
    self.StageDic = StageDic.instance()

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    return self

end

--刷新
function BossInviteController:onUpdate( )
    self:RefeshLeftTime( );
end


function BossInviteController:RefeshLeftTime()

    if self.starttime==nil or self.starttime==0 then
        return
    end

    local bt = GBIns:GetServerTime() -  self.starttime;
    local leftTime = self.bossAllTime-bt;

    if leftTime <= 0 then
        self:Show(false);
    else    
        self.tex_time.text =""..  timestampToDate(leftTime) --挑战时间
    end

end

function BossInviteController:CloseMenu2()
    self.go_menu1:SetActive(false);
    self.go_closeBtn:SetActive(false);
    self.go_menu2:SetActive(false);
    self.go_BtnSelect:SetActive(false);
    self.go_Btn1:SetActive(false);
    self.go_Btn2:SetActive(false);
end

function BossInviteController:OnMenu1Click()
    self.go_BtnSelect:SetActive(true);
    self.go_menu1:SetActive(true);
    self.go_closeBtn:SetActive(true);
end
 
function BossInviteController:OnMenu2Click(idx)

    self.free_type=idx;
    GBIns:getHelpUserList(idx,AsyncUI.action(function (data)
        self:SetItems(data)
        
        if idx==1 then
            self.go_Btn1:SetActive(true);
            self.go_Btn2:SetActive(false);
                    


        else
            self.go_Btn1:SetActive(false);
            self.go_Btn2:SetActive(true);


        end
        self.go_menu2:SetActive(true);
    end, true, false),AsyncUI.action(function (  )
        
    end, true, false))

end

--设置
function BossInviteController:OnInviteClick(idx)
    if idx==1 then
        GBIns:bossHelp(0,0,self.bossId,nil,AsyncUI.action(function (  )
            PopBox:ShowPopID(20223);
        end, true, false),AsyncUI.action(function (  )
            
        end, true, false))

    elseif idx==2 then
        GBIns:bossHelp(1,0,self.bossId,nil,AsyncUI.action(function (  )
            PopBox:ShowPopID(20223);
        end, true, false),AsyncUI.action(function (  )
            
        end, true, false))
    elseif idx==3 then

        GBIns:bossHelp(2,0,self.bossId,nil,AsyncUI.action(function (  )
            PopBox:ShowPopID(20223);
        end, true, false),AsyncUI.action(function (  )
            
        end, true, false))
    end
end

--设置
function BossInviteController:Show(b,bossInfo)
    self.gameObject:SetActive(b);
    if b then
        self.bossId=bossInfo.id;

        self.bossAllTime=GConfig.sboss_resettime ;
        self.starttime=bossInfo.boss_time --挑战时间
        
        local stageid=bossInfo.stage_id --关卡id


        local hp=bossInfo.boss_hp--boss剩余血量
        if hp<0 then
            hp=0;
        end

        
        if stageid== nil then
            stageid=30001
        end
        local sjo = self.StageDic:getCfgWithId(stageid)
        local bossjo = self.UnitDic:getCfgWithId(sjo.Npc[1])
        local sid=bossjo.sid;
        local bossMaxHp=bossInfo.max_hp;

        self.tex_name.text = bossjo.name --Boss名称
        self.tex_lv.text ="Lv " .. bossInfo.boss_lv  --boss_lv

        self.hpCover.fillAmount = hp/bossMaxHp --boss血量
        self.tex_hp.text ="HP:" .. hp

        self:RefeshLeftTime( );

    end

    if b then
        --返回键注册
        DD:AddBackBtn(AsyncUI.action(function (  )
            self:Show(false)
        end, true, false));
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end


function BossInviteController:OnRefeshInviteItem(_transform, ID)
    local info =self.infos[ID]
    local it = BossInviteItem:New(_transform.gameObject,AsyncUI.action(function (uid,isInvite)
        self:SetInvite(uid,isInvite)
    end, true, false))
    it:SetItem(info);
end


function BossInviteController:SetItems(infos)
    self.infos=infos;
    for i=1,#self.infos do
        self.infos[i].isInvite=false;
    end

    self.SCView:NewScroll(self.go_inviteItem, #self.infos, AsyncUI.action(function(Tr_item, _ItemId)
        self:OnRefeshInviteItem(Tr_item, _ItemId + 1)
    end, true, false))

end

function BossInviteController:SetInvite(uid,isInvite)
    for i=1,#self.infos do
        if self.infos[i].uid==uid then
            self.infos[i].isInvite=isInvite;
            break;
        end
    end
end


AsyncUI.install(BossInviteController, "ControllerLayer.BossBattle.BossInviteController", 2, true)
return BossInviteController