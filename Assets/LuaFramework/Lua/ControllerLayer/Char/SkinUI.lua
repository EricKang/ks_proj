local SkinUI = {
}

SkinUI.__index = SkinUI;
local SkinItem=import(".SkinItem");
local SkinDic=require("Config.data.Skin");
local GBLua = import("Entity.GBLua");
local ItemDic = require "Config.ItemDic"
local LuaTextTransConfig = require "Config.LuaTextTransConfig";
function SkinUI:New(go,onCloseSkin,onForceLoadHeroFg,onReLoadHeroFg)
    local self = {}; 
    setmetatable(self, SkinUI); 


    self.OnCloseSkin=onCloseSkin;
    self.OnForceLoadHeroFg=onForceLoadHeroFg;
    self.OnReLoadHeroFg=onReLoadHeroFg;

    self.gameObject = go;
    self.transform = self.gameObject.transform;


    local tr=self.transform;


    self.Hero=nil;
    self.HeroId=0;
	self.OldSkinId=0;
    self.SelectedSkinId=0;
    

    self.skinItems ={};
    --先创建三个
    self.go_skinItem = self.transform:Find("Skins/Viewport/Content/SkinItem").gameObject;
    self.go_skinItem:SetActive(false);
    for i = 1,3 do
        local go = newObject(self.go_skinItem);
        go.transform:SetParent(self.go_skinItem.transform.parent);
        go.transform.localScale=Vector3(1,1,1);
        go.transform.localPosition=Vector3(0,0,0);
        go:SetActive(true);
        local si =SkinItem:New(go,self);
        table.insert(self.skinItems,si )
    end

    self.btn_confirm =  self.transform:Find("btnConfirm"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:OnConfirmClick()
    end);

    self.btn_cancel =  self.transform:Find("btnCancel"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:OnCloseClick()
    end);
    
    self.btn_cover =  self.transform:Find("bg"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:OnCloseClick()
    end);
   
    self.gameObject:SetActive(false);

    return self;
end

function SkinUI:HideAllSelect()
    for i = 1,#self.skinItems do
        self.skinItems[i]:MakeSelect(false);
    end 
end

function SkinUI:ShowAllSkin(hero)
    self.Hero=hero;
    self.HeroId = hero.hid;
    self:HideAllSelect();
    for i = 1,#self.skinItems do
        self.skinItems[i]:SetItem(nil);
        self.skinItems[i]:SetType(0);
        self.skinItems[i].gameObject:SetActive(false);
    end
    for i = 1,3 do
        self.skinItems[i].gameObject:SetActive(true);
    end


    --塞个本身的
    local si = self:GetSkinItem();
    si:SetDefault(self.HeroId);
    si:SetType(2);

    --获取角色皮肤列表
    for k,v in pairs(SkinDic) do
        if v.hero_id == self.HeroId then
        
                --翻译
                v.name=LuaTextTransConfig.instance():getStr(v.name);

            local si2 = self:GetSkinItem();
            si2:SetItem(v);
            si2:SetType(0);

            --对比已经有的道具列表
            local items=GBLua.Instance().items;
            for k2,v2 in pairs(items) do
                local itJo = ItemDic.instance():getItemCfgWithId(k2);
                if itJo.type == 20 and itJo.value == v.id then
                    si2:SetType(1);
                    si2.itemId=k2;
                end
            end
        end
    end

    self.OldSkinId = hero.skin;
    self.SelectedSkinId = self.OldSkinId;
    --设置选中状态
    for i = 1,#self.skinItems do
    
        if self.OldSkinId ~= 0 then
        
            if self.OldSkinId == self.skinItems[i].SkinId then
            
                self.skinItems[1]:SetType(1);
                self.skinItems[i]:SetType(2);
            end
        end
    end

end


function SkinUI:ChangeSkin(skinId)

    if self.SelectedSkinId ~= skinId then
        self.SelectedSkinId = skinId;
        self.OnForceLoadHeroFg(self.SelectedSkinId)
    end
end

function SkinUI:GetSkinItem()

    for i = 1,#self.skinItems do
        if self.skinItems[i].SkinId == 0 then
            self.skinItems[i].gameObject:SetActive(true);
            return self.skinItems[i];
        end
    end

    local go = newObject(self.go_skinItem);
    go.transform:SetParent(self.go_skinItem.transform.parent);
    go.transform.localScale = Vector3(1, 1, 1);
    go.transform.localPosition = Vector3(0, 0, 0);
    go:SetActive(true);
    local si =SkinItem:New(go,self);
    table.insert(self.skinItems,si )
    return si;
end


function SkinUI:OnConfirmClick()
    local ski = nil;
    local SkinId = 0;
    for i = 1,#self.skinItems do
        if self.skinItems[i].go_select.activeSelf then
            ski = self.skinItems[i];
            SkinId = self.skinItems[i].SkinId;
        end
    end

    --啥也没选
    if ski == nil then
        self:OnCloseClick();
        return;
    end
    --选择未解锁的
    if ski.Type == 0 then
        PopBox:ShowPopID(20171);
        return;
    end


    local isChangeSkin = false;
    local SkinNow = self.Hero.skin;
    if ski.SkinId > 1 then
    
        if SkinNow ~= ski.SkinId then
        
            SkinId = ski.SkinId;
            isChangeSkin = true;
        end
    
    else
    
        if ski.SkinId == 1 and SkinNow > 1 then
        
            SkinId = 0;
            isChangeSkin = true;
        end
    end


    if isChangeSkin==true then
        GBIns:heroChangeSkin(self.Hero.hid,ski.itemId,SkinId,function (  )
            -- body
            self:AfterChangeSkin();
        end,function ()
            -- body
            logError("切换皮肤失败");
        end)
    else
        self:OnCloseClick();
    end
    
end


function SkinUI:AfterChangeSkin()
    --装上皮肤
    self.OnReLoadHeroFg();
    self:OnCloseClick();
    PopBox:ShowPopID(20172);
    
end

function SkinUI:OnCloseClick()

    self:Show(false);
    self.OnCloseSkin();
    if self.SelectedSkinId ~= self.OldSkinId then
        self.OnReLoadHeroFg();
    end
    
end

function SkinUI:Show(b)
    self.gameObject:SetActive(b);

    if b then
        --返回键注册
        DD:AddBackBtn(function (  )
            self:OnCloseClick();
        end);
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

return SkinUI