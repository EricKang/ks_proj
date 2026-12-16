
local DontDestroy = {
    isInited = false
}


DontDestroy.__index = DontDestroy
local SDKManager = require("Utils.SDKManager")
local LuaResManager = import("Utils.LuaResManager");
local LuaDictionary = import("Utils.LuaDictionary")
local InfoBoxLayer = import("ControllerLayer.TwoStageBox.InfoBoxLayer");
local BulletinBoxLayer = import("ControllerLayer.TwoStageBox.BulletinBoxLayer");
local FinishBoxLayer = import("ControllerLayer.TwoStageBox.FinishBoxLayer");
local FriendPvpPopBoxLayer = import("ControllerLayer.TwoStageBox.FriendPvpPopBoxLayer");
local RealPvpBoxLayer = import("ControllerLayer.TwoStageBox.RealPvpBoxLayer");
local PopBoxLayer = import("ControllerLayer.TwoStageBox.PopBoxLayer");
local PvpWaitRoom = import("ControllerLayer.RealtimePvp.PvpWaitRoom")
local ShopBoxLayer = import("ControllerLayer.TwoStageBox.ShopBoxLayer");
local PopTalkBoxLayer = import ("ControllerLayer.TwoStageBox.PopTalkBoxLayer");
local PopRewardBoxLayer= import("ControllerLayer.TwoStageBox.PopRewardBoxLayer");
local SkillInfoLayer= import("ControllerLayer.TwoStageBox.SkillInfoLayer");
local LoadingViewLayer = import("..Common.LoadingViewLayer")
local SortScreen = import("ControllerLayer.TwoStageBox.SortScreen")
local TutoInfoBoxLayer = import("ControllerLayer.TwoStageBox.TutoInfoBoxLayer");
local TutoInfoBoxLayerNew = import("ControllerLayer.TwoStageBox.TutoInfoBoxLayerNew");
local CoreExchangeBox = import("ControllerLayer.TwoStageBox.CoreExchangeBox");
local EventDispatcher = import("Common.EventDispatcher")
local ConditionGiftBox = import("ControllerLayer.TwoStageBox.ConditionGiftBox");
local TitleComponent = import("Common.TitleComponent")
local SystemLock = import("Common.SystemLock")
local GameConfig = require("Common.GameConfig")
InfoBoxD = import("ControllerLayer.TwoStageBox.InfoBoxLayer");
ItemGetBoxD = import("ControllerLayer.TwoStageBox.ItemGetBoxLayer")

--local TutoLayer= import("ControllerLayer.TutoLayer")

DD = nil;

function DontDestroy.instance()
    if DontDestroy.__instance == nil then
        DontDestroy.__instance = DontDestroy:New()
        DD = DontDestroy.__instance;
        CoreExchangeBox.instance()
        SortScreen.instance():Awake();
    end

    return DontDestroy.__instance;
end


function DontDestroy:New() 
    if self.isInited then
        return
    end

    local self = {};    
    setmetatable(self, DontDestroy);

    self.isInited = true

    self.gameObject = UnityEngine.GameObject.New("DontDestroy");
    self.transform = self.gameObject.transform;

    GameObject.DontDestroyOnLoad(self.gameObject);


    --纯黑摄像机
    --[[
    LuaResManager:loadRes("TwoStage", "BlackCamera", function(_prefab) 
        local _go = newObject(_prefab);
    end)
    ]]


    LuaResManager:loadRes("click", "dianji", function(_prefab) 
        local _go = newObject(_prefab);
        self.dianjiGo = _go;

        self.dianjiGo.transform:SetParent(GameObject.Find("GB/GBCVS").transform);
        self.dianjiGo.transform.localPosition=Vector3(0,0,0)
        self.dianjiGo:SetActive(false);
    end)
    LuaResManager:loadAtlas("atlas",function(_prefab) 
        local _go = newObject(_prefab);
        local childCount = _go.transform.childCount;
        self.Atlas = LuaDictionary:New();
        local go = nil
        for i = 0, childCount - 1 do
            go = _go.transform:GetChild(i).gameObject;
            self.Atlas[go.name] = go:GetComponent("Image").sprite;
        end
        --destroy(_go);
    end)

    LuaResManager:loadAtlas("heroatlas",function(_prefab) 
        local _go = newObject(_prefab);
        local childCount = _go.transform.childCount;
        self.HeroAtlas = LuaDictionary:New();
        local go = nil
        for i = 0, childCount - 1 do
            go = _go.transform:GetChild(i).gameObject;
            self.HeroAtlas[go.name] = go:GetComponent("Image").sprite;
        end
        --destroy(_go);
    end)

    LuaResManager:loadAtlas("skillatlas",function(_prefab) 
        local _go = newObject(_prefab);
        local childCount = _go.transform.childCount;
        self.SkillAtlas = LuaDictionary:New(); 
        local go = nil
        for i = 0, childCount - 1 do
            go = _go.transform:GetChild(i).gameObject;
            self.SkillAtlas[go.name] = go:GetComponent("Image").sprite;
        end
        --destroy(_go);
    end)


    --加载Title
    LuaResManager:loadRes("Cur",'CurController' ,function ( _prefab )
        local _go = newObject(_prefab);
        self.Cur = _go;
        self.Cur.gameObject:SetActive(false)
        self.Cur.transform:SetParent(GameObject.Find("GB/GBCVS").transform);
        self.Cur.transform.localScale = Vector3.one
        self.Cur.transform.localPosition = Vector3.zero
    end)


    --左右黑边
    self.CoverL=GameObject.Find("GB/GBCover").transform:Find("blank1").gameObject;
    self.CoverR=GameObject.Find("GB/GBCover").transform:Find("blank2").gameObject;
    --self:OpenCover(true);


    self.UICam = getUICamera():GetComponent("Camera")

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior));
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    LG.LocalInfoMgr.Load()
    InfoBoxLayer.instance();
    FinishBoxLayer.instance();
    -- SortScreen.instance();
    PopBoxLayer.instance();
    ShopBoxLayer.instance();
    PopTalkBoxLayer.instance();
    PopRewardBoxLayer.instance();
    LoadingViewLayer.instance();
    EventDispatcher.instance();
    TutoInfoBoxLayer.instance()
    TutoInfoBoxLayerNew.instance()
    SkillInfoLayer.instance()
    BulletinBoxLayer.instance()
    FriendPvpPopBoxLayer.instance()
    PvpWaitRoom.instance()
    RealPvpBoxLayer.instance()
    
    --[[ 
    if UnityEngine.Application.isEditor and IS_EDITING == true then
        LuaResManager:loadRes(
        "TwoStage",
        "Snapshot",
        function(_prefab)
            local _go = newObject(_prefab)
            _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)

            local btn = _go.transform:Find("snap"):GetComponent("JButton")
            btn:SetOnClickLuaCallback(function()
                snapshotLuaMemory()
            end)

            local btn = _go.transform:Find("bulletin"):GetComponent("JButton")
            btn:SetOnClickLuaCallback(function()
                self:OpenGonggao()
            end)

        end
    )
    end
]]
    CASHTAG = GetUITransTex(10811)
    if isENChannel() then
       local curLan = getCurrentLan() 
       if curLan == "English" then
            CASHTAG = "$"
       elseif curLan == "Chinese" then
            CASHTAG = "¥"
       elseif curLan == "Thai" then
            CASHTAG = "฿"
       end
    end
    --TutoLayer.instance()

    --返回按钮队列
    self.BackBtnQueen={};
    --锁住返回按钮
    self.CanClickBackBtn=true;
    --是否有新手引导
    self.IsHaveTuto=false;


    --是否活动跳转到编队
    self.isFromEvent = false--是否是从调查活动进来的


    return self;
end


function DontDestroy:InitComment()
    do return end

    --是否已经评分过
    local temp = UnityEngine.PlayerPrefs.GetInt("IsBilibiliNeedComment"..GBIns.id, 0)
    self.IsComment=(temp==1);
    
    --是否需要评分
    self.IsNeedComment=false;
end

function DontDestroy:openCondGiftBox(gid)
    if gid == nil then
        return
    end

    GBIns.condGiftFlag[tostring(gid)] = false
    if GBIns:isCondGiftExpire(gid) or not GBIns:IsFirstBuy(gid) then
        return
    end

    local ActiveConfig = import("Config.ActiveConfig")
    local cfg = ActiveConfig:getCondGiftCfgById(gid)
    if cfg ~= nil then
        ConditionGiftBox:New(cfg, function()
            GBIns:buyRMBItem(cfg.id, function()
            end)
        end)
    end
end

function DontDestroy:OpenCover(b)
    self.CoverL:SetActive(b);
    self.CoverR:SetActive(b);
end

function DontDestroy:getBulletinInfo(_pre_state,_channel_key, onsuccess,onfaild)
    -- body

    
    coroutine.start(
        function ()
            
            
            local wwwform = UnityEngine.WWWForm.New();
            local data = {pre_state = _pre_state,channel_key=_channel_key};
            for formk,formv in pairs(data) do
                wwwform:AddField(formk,formv)
            end
            local www = WWW(GameConfig.BG_API_ADDRESS  .."/getBulletinInfo",wwwform);
            coroutine.www(www);
            local _doresp = nil
            if www.error == nil then
                --break;
                --_doresp = {Data = www.bytes , DataAsText = www.text}

                local data = json.decode(www.text)
                if onsuccess ~= nil then
                    onsuccess(data.obj.bulletin_list);
                end

            else 
                
                --发送消息错误消息
                EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                if onfaild ~= nil then
                    
                end
            end

        end)

        
    --[[
    Util.CreateHttpDelegate(GameConfig.BG_API_ADDRESS  .."/getBulletinInfo",{pre_state = _pre_state,channel_key=_channel_key},nil,function ( req,resp )
        if resp == nil or resp.StatusCode ~= 200 then
            if onfaild ~= nil then
                onfaild();
            end
        else
            local data_txt = resp.DataAsText;
            --print("data_txt:"..data_txt)
            local data = json.decode(data_txt)

            if data.code == 0 then 
                local obj = data.obj

                if onsuccess ~= nil then
                    onsuccess(obj.bulletin_list);
                end
            else
                --????????
                EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                if onfaild ~= nil then
                    onfaild(data.code);
                end
            end
        end
    end,nil);]]
end

function DontDestroy:OpenGonggao()

    self:getBulletinInfo(PRESTATE,CHANNELKEY, function(gonggao) 
        --CHECK POINT 46

        if #gonggao>0 then
            --??
            BulletinBox:SetTonggao(gonggao,function() 
                
            end);
        else 
            
        end

    end,function() 
        self:onBulletEnd();
    end )
end


--检查是否评论了
function DontDestroy:CheckComment()
    do return end

    --URMR角色数量评分
    if not DD.IsComment then
        local numMR=GBIns:GetMRNum();
        --logError("DD.MRNum:"..numMR)
        --首次抽到mr需要评分
        if DD.MRNum<numMR then
            DD.IsNeedComment=true;
        end

    end
end
--准备开始评论
function DontDestroy:ReadyToComment()
    do return end

    --B站评分
    if DD.IsNeedComment then
        DD.IsNeedComment=false;
        DD.IsComment=true;
        UnityEngine.PlayerPrefs.SetInt("IsBilibiliNeedComment"..GBIns.id, 1)
        PopTalkBox:ShowContentTex(
            "",
            GetUITransTex(10788),
            function()
                SDKManager:openResponds();
            end
        )

        --前往评论 GetUITransTex(10789)
    end
end

--注册返回键
function DontDestroy:AddBackBtn(onclick)
    -- logError("add");
    table.insert( self.BackBtnQueen, onclick);
end


--删除一个返回键
function DontDestroy:DelOneBackBtn()
    -- logError("del");
    if #self.BackBtnQueen>0 then
        table.remove( self.BackBtnQueen, #self.BackBtnQueen)
    end
end

--相应返回键
function DontDestroy:InvokBackBtn()

    if #self.BackBtnQueen>0 then
        local idx=#self.BackBtnQueen;
        self.BackBtnQueen[idx]();--调用
    end
end

--清空返回键
function DontDestroy:EmptyBackBtn()
    self.CanClickBackBtn=true;
    self.BackBtnQueen={}
end


function DontDestroy:onUpdate()
    if not self.isInited then
        return
    end

    if UnityEngine.Input.GetMouseButtonDown(0) then
        --[[local _go = GameObject.Find("UICam")
        if _go == nil then --找不到摄像机， 不要显示特效
            return
        end]]
        if self.UICam == nil then
            return;
        end
        self.dianjiGo:SetActive(false)
        self.dianjiGo:SetActive(true)
        local worldPos1 = self.UICam:ScreenToWorldPoint(UnityEngine.Input.mousePosition);
        local pos = Vector3(worldPos1.x, worldPos1.y, 0)
        self.dianjiGo.transform.position=pos;
        self.dianjiGo.transform.localPosition= Vector3(self.dianjiGo.transform.localPosition.x, self.dianjiGo.transform.localPosition.y, 0)
    end

    if GBIns then
        
    end

    --返回键
    if not self.IsHaveTuto then
        if self.CanClickBackBtn then
            if UnityEngine.Input.GetKeyDown(UnityEngine.KeyCode.Escape) or UnityEngine.Input.GetKeyDown(UnityEngine.KeyCode.W) then
                self:InvokBackBtn();
            end
        end
    end
end

function DontDestroy:onDestroy()
    LG.LocalInfoMgr.Save()
end

function DontDestroy:resetUICam( )
    self.UICam = getUICamera():GetComponent("Camera")
    

    local ld = self.UICam.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(function ( )
        self.UICam = nil;
        UnityEngine.Debug.Log("self.UICam nil");
    end)
end



function DontDestroy:HideAllPopBox( )

    BulletinBox:Hide();
    FriendPvpPopBox:Show(false);
    SkillInfoBox:hideSelf();
    TutoInfoBox:Show(false);
    TutoInfoBoxNew:Show(false);
    -- ItemGetBox:Show(false);
    PopRewardBox:Show(false);
    ShopBox:Show(false);
    InfoBox:Hide();
    CoreExchange:Show(false)
    WaitRoom:Show(false)
end

return DontDestroy