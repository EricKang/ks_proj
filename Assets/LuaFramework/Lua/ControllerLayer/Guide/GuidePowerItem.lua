local GuidePowerItem = {
}

GuidePowerItem.__index = GuidePowerItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local UnitConfig = import("Config.UnitConfig")

local RelationHeroItem = import(".RelationHeroItem")

function GuidePowerItem:Init() 
    if self.IsInit ~= nil and self.IsInit == true then
        return
    end
    self.bg = self.transform:Find("content/coverbg"):GetComponent("Image");
    self.icon = self.transform:Find("content/mask/hand/img"):GetComponent("Image");
    self.icon2 = self.transform:Find("out/img"):GetComponent("Image");
    self.info = self.transform:Find("out/img/t"):GetComponent("Text");
    self.par = self.transform:Find("content/info"):GetComponent("Text");

    self.go_List = self.transform:Find("out/List").gameObject;
    self.go_List:SetActive(false);
    self.tr_heroRoot = self.transform:Find("out/List/Mask/List");
    self.go_heroItem = self.tr_heroRoot:Find("heroItem").gameObject;
    self.go_heroItem:SetActive(false);

    self.tr_num = self.transform:Find("content/nums");

    self.name = self.transform:Find("content/name"):GetComponent("Text");
    
    self.go_select = self.transform:Find("content").gameObject;

    self.go_not = self.transform:Find("out").gameObject;
    self.go_not:SetActive(false);

    self.lockimg = self.transform:Find("content/lock").gameObject;
    self.lockimg:SetActive(false);
    self.white = self.transform:Find("content/white"):GetComponent("Image");
    self.white.gameObject:SetActive(false);

    self.ShowBtn = self.transform:Find("content"):GetComponent("JButton");
    self.ShowBtn:SetOnClickLuaCallback(function (_jb)
        self:OnFetterItemClick()
    end);

    self.herolist = {}

    self.IsInit = true
end

function GuidePowerItem:SetItem(_go, _RJO, onClick)
    local self = {}; 
    setmetatable(self, GuidePowerItem); 
    self.transform = _go.transform;
    self.gameObject = _go;
    self.onClick = onClick;
    self.OnLongPress = onClick;
    self.RJO = _RJO;

    self:Init();

    self.IsOpen = false

    self.info.text = self.RJO.desc;
    self.name.text = self.RJO.name;

    local index = 1;
    self:CloseALLhero();
    
    local heros = UnitConfig.instance():getHeroCfgs()
    for k, v in pairs(heros) do
        if v.influence_id == self.RJO.id then
            --创建新的对象
            local go = self:GetHeroItem(index);
            local ri = RelationHeroItem:New(go)
            ri:SetHeroItem(v)
            self.herolist[index] = ri
            index = index + 1
        end
    end

    for i,v in ipairs(self.herolist) do
        if v.go_content.gameObject.activeSelf then
            v.transform:SetAsFirstSibling(); 
        end
    end

    local sid = "Camp_" .. self.RJO.id
    self.icon.sprite = DD.Atlas[sid];
    self.icon:SetNativeSize();
    self.icon2.sprite = DD.Atlas[sid];
    self.icon2:SetNativeSize();

    if GBIns.lv < tonumber(self.RJO.cond) then
        local lv = self.RJO.cond;
        self.par.text = string.format(GetUITransTex(10551) ,tostring(lv))
        self.lockimg:SetActive(true);
        self.white.gameObject:SetActive(false);
        self.bg.sprite = DD.Atlas["fetter_bg4"];
        self.par.gameObject:SetActive(true)
    else
        self.par.text = "";
        self.lockimg:SetActive(false);
        self.white.gameObject:SetActive(false);
        self.bg.sprite = DD.Atlas["fetter_bg3"];
        self.par.gameObject:SetActive(false);
    end

    self.gameObject:SetActive(true)
        
    return self; 
end

function GuidePowerItem:CloseALLhero( )
    for i,v in ipairs(self.herolist) do
        v.gameObject:SetActive(false)
    end
end

function GuidePowerItem:GetHeroItem(index)
    for i=1,#self.herolist do
        if not self.herolist[i].gameObject.activeSelf then
            self.herolist[i].gameObject:SetActive(true)
            return self.herolist[i].gameObject 
        end
    end

    local go = GameObject.Instantiate(self.go_heroItem);
    go.transform:SetParent(self.tr_heroRoot, false);
    go:SetActive(true);
    table.insert( self.herolist, go)

    return go;
end

function GuidePowerItem:OnFetterItemClick()
    self.onClick(self);
end

function GuidePowerItem:Makeselect()
    if not self.IsOpen then
        self.IsOpen = true
        self.icon.gameObject:SetActive(false);
        self.go_not:SetActive(true);
        self.go_List:SetActive(true);
        if self.lockimg.gameObject.activeSelf then
            self.white.gameObject:SetActive(false);
        end
    else
        self.IsOpen = false
        self.icon.gameObject:SetActive(true);
        self.go_not:SetActive(false);
        self.go_List:SetActive(false);
        if self.lockimg.gameObject.activeSelf then
            self.white.gameObject:SetActive(false);
        end
    end
end

return GuidePowerItem