local AsyncUI = require("Utils.AsyncUI")
local BulletinBoxLayer = {
    isInited = false
}

BulletinBoxLayer.__index = BulletinBoxLayer;

local LuaResManager = require("Utils.LuaResManager");
local GBLua = require("Entity.GBLua")
local BulletinTag= import ("..Bulletin.BulletinTag");

BulletinBox = nil;

function BulletinBoxLayer.instance()
    if BulletinBoxLayer.__instance == nil then
        BulletinBoxLayer.__instance = BulletinBoxLayer:New(GameObject.Find("GB/GBCVS").transform)
        BulletinBox = BulletinBoxLayer.__instance;
    end

    return BulletinBoxLayer.__instance
end

function BulletinBoxLayer:New(parentTransform, onloadcomplete)
    local self = {}
    setmetatable(self, BulletinBoxLayer)
    self.parentTransform = parentTransform
    self._uiClass = BulletinBoxLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.BulletinBoxLayer", AsyncUI.pack(parentTransform), onloadcomplete)
end

function BulletinBoxLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/BulletinBox"
    }, oncomplete)
end

function BulletinBoxLayer:afterpreload(parentTransform)
    if self.isInited then
        return
    end
    self.isInited = true




    LuaResManager:loadRes("TwoStage",'BulletinBox'  ,AsyncUI.action(function ( _prefab )
        if _prefab then
    	    local _go = newObject(_prefab);
            self.gameObject = _go;
            self.transform = _go.transform;
            _go.transform:SetParent(parentTransform);
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0,0,0)
        else
            return self
        end
    end, true, false));


    self.anim = self.gameObject:GetComponent("Animator")
    self.tg_go = self.transform:Find("menu/btns/Mask/List/TonggaoItems").gameObject;
    self.tg_go:SetActive(false);
    self.menuList = self.transform:Find("menu/btns/Mask/List").gameObject;

    self.cover = self.transform:Find("cover"):GetComponent("JButton");
    self.cover:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:Hide();
    end, true, false));

    self.gocontent =self.transform:Find("content").gameObject;
    self.scroll = self.transform:Find("content"):GetComponent("ScrollRect")
    self.list = self.transform:Find("content/Mask/List").gameObject;
    self.listOrgPos = self.list.transform.localPosition
    self.title = self.transform:Find("content/Mask/List/title/tex"):GetComponent("Text")
    self.info = self.transform:Find("content/Mask/List/mianinfo/tex"):GetComponent("Text")
    self.banner = self.transform:Find("content/Mask/List/banner"):GetComponent("Image")


    self.bulletinTags={};

    self.gameObject:SetActive(false);

    return self

end


function BulletinBoxLayer:SetTonggao(list,_onfinish)

    self.onfinish=_onfinish;

    for i=1,#self.bulletinTags do
        local tt=self.bulletinTags[i];
        tt.gameObject:SetActive(false)
    end
    if isENChannel() then
        for k, v in pairs(list) do
            local tagStr = v.tag
            local titleStr = v.title
            local contentStr = v.content
            local curLan = getCurrentLan()
            if curLan == "English" then
                v.tag = v.lan_entag or tagStr
                v.title = v.lan_entitle or titleStr
                v.content = v.lan_encontent or contentStr
            elseif curLan == "Chinese" then
                v.tag = v.lan_cntag or tagStr
                v.title = v.lan_cntitle or titleStr
                v.content = v.lan_cncontent or contentStr
            elseif curLan == "Thai" then
                v.tag = v.lan_tltag or tagStr
                v.title = v.lan_tltitle or titleStr
                v.content = v.lan_tlcontent or contentStr
            end
        end
    end

    for i=1,#list do
        local tg=list[i];

        local tag=self:GetTag();
        tag:SetKaifuTonggaoInfo(tg);
        
    end

    self:ShowContent()
end

function BulletinBoxLayer:Show(onfinish)
    -- self.gameObject:SetActive(true)

    --返回键注册
    


    self:ShowContent()
end


function BulletinBoxLayer:GetTag()

    for i=1,#self.bulletinTags do
        local tt=self.bulletinTags[i];
        if not tt.gameObject.activeSelf then
            tt.gameObject:SetActive(true)
            return tt
        end
    end

    --创建新的对象
    local _go=newObject(self.tg_go);
    _go:SetActive(true);
    _go.transform:SetParent(self.tg_go.transform.parent);
    _go.transform.localPosition = Vector3( 0, 0, 0);
    _go.transform.localScale = Vector3( 1, 1, 1);
    local tt= BulletinTag:New(_go,AsyncUI.action(function(bt)
        self:OnTonggaoClick(bt);
    end, true, false));
    table.insert(self.bulletinTags , tt);
    return tt
end

function BulletinBoxLayer:OnTonggaoClick(bt)
    for i=1,#self.bulletinTags do
        local tt=self.bulletinTags[i];
        tt:MakeSelected(false);
    end

    bt:MakeSelected(true);


    local TJo = bt.KaifuTgJO;


    self.title.text = TJo.title;
    self.info.text = TJo.content;
    self.str_img = TJo.image;
    self.scroll.verticalNormalizedPosition = 1
    self.info.gameObject:SetActive(false);
    -- self.info.gameObject:SetActive(true);

    -- self.list.transform.localPosition = self.listOrgPos

    

    coroutine.start(AsyncUI.action(function()
        if not AsyncUI.step(1) then return end
        self.info.gameObject:SetActive(true);
    end, true, false))
end

function BulletinBoxLayer:ShowContent()

    if #self.bulletinTags==0 then
        do return end
    end

    --self:OnTonggaoClick(self.bulletinTags[#self.bulletinTags]);
    self:OnTonggaoClick(self.bulletinTags[1]);

    DD:AddBackBtn(AsyncUI.action(function (  )
        self:Hide();
    end, true, false));

    self.gameObject:SetActive(true);

    if self.str_img~= nil and self.str_img~="" then
        self.banner.gameObject:SetActive(true);
        self:LoadImage(self.str_img);
    else
        self.banner.gameObject:SetActive(false);
    end

end

function BulletinBoxLayer:LoadImage(str)
    
end

function BulletinBoxLayer:Hide()
    --[[
    for i=1,#self.bulletinTags do
        local tt=self.bulletinTags[i];
        tt.gameObject:SetActive(false);
    end
    ]]

    --删除一个返回键
    DD:DelOneBackBtn()
    self.gameObject:SetActive(false)
    if self.onfinish then
        self.onfinish();
        self.onfinish = nil
    end
end

AsyncUI.install(BulletinBoxLayer, "ControllerLayer.TwoStageBox.BulletinBoxLayer", 2, true)
return BulletinBoxLayer