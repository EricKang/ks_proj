local MenuTagItem = {
}

MenuTagItem.__index = MenuTagItem;

local LuaResManager = require("Utils.LuaResManager");

local ChapterDic = require "Config.ChapterConfig"
local Match3Config = import("Config.Match3Config")

function MenuTagItem:Init() 
    self.go_select = Util.FindChild(self.transform ,"select").gameObject
    self.go_notselect = Util.FindChild(self.transform ,"notselect").gameObject
    local text1 = self.go_select.transform:Find("engt")
    local text2 = self.go_notselect.transform:Find("engt")
  
    if text1 then
        self.selectIndexText = text1:GetComponent("Text")
    end
    if text2 then
        self.noselectIndexText = text2:GetComponent("Text")
    end

   if isENChannel() then
       if getCurrentLan() =="English" then
           if text1 then
               text1.gameObject:SetActive(false)
           end
           if text2 then
            text2.gameObject:SetActive(false)
           end
       end
   end
    local t1 = self.go_select.transform:Find("t")
    local t2 = self.go_notselect.transform:Find("t")
    if t1 then
        self.title1 = t1:GetComponent("Text")
    end
    if t2 then
        self.title2 = t2:GetComponent("Text")
    end

    if self.gameObject:GetComponent("Animator") ~= nil then
        self.anim = self.gameObject:GetComponent("Animator")
    end

    local redpoint = Util.FindChild(self.transform ,"new")
    if redpoint then
        self.redPoint = redpoint.gameObject
    end


    self.isLock=false;
end

function MenuTagItem:SetItem(_go)
    local self = {}; 
    setmetatable(self, MenuTagItem); 
    self.gameObject = _go;
    self.transform = _go.transform;
    self:Init();

    return self;
end

function MenuTagItem:setIndex(index) 
    if self.selectIndexText then
        self.selectIndexText.text = "0"..index
    end

    if self.noselectIndexText then
        self.noselectIndexText.text = "0"..index
    end
end

function MenuTagItem:setTitle(tex) 
    if self.title1 then
        self.title1.text = tex
    end

    if self.title2 then
        self.title2.text = tex
    end
end

function MenuTagItem:SetPoolItem(_go, _PJO)
    local self = {}; 
    setmetatable(self, MenuTagItem); 
    self.gameObject = _go;
    self.transform = _go.transform;
    self.go_select = Util.FindChild(self.transform ,"select").gameObject
    self.go_notselect = Util.FindChild(self.transform ,"notselect").gameObject

    self.Name1 = Util.FindChild(self.go_select.transform ,"t"):GetComponent("Text");
    self.Name2 = Util.FindChild(self.go_notselect.transform ,"t"):GetComponent("Text");
    self.Ename1 = Util.FindChild(self.go_select.transform ,"engt"):GetComponent("Text");
    self.Ename2 = Util.FindChild(self.go_notselect.transform ,"engt"):GetComponent("Text");
    self.bg1 = Util.FindChild(self.go_select.transform ,"bgc"):GetComponent("Image");
    self.bg2 = Util.FindChild(self.go_notselect.transform ,"bgc"):GetComponent("Image");

    self.Name1.text = _PJO.name
    self.Name2.text = _PJO.name
    self.Ename1.text = _PJO.en_name
    self.Ename2.text = _PJO.en_name
    
    -- if DD.Atlas:ContainsKey("ShopTag_" .. _SJO.id) then
    --     self.bg1.sprite = DD.Atlas:get_Item("ShopTag_" .. _SJO.id)
    --     self.bg2.sprite = DD.Atlas:get_Item("ShopTag_" .. _SJO.id)
    -- end

    return self;
end

function MenuTagItem:CustemItem(_go, _TeamIdx)
    local self = {}; 
    setmetatable(self, MenuTagItem); 
    self.gameObject = _go;
    self.transform = _go.transform;
    self.go_select = Util.FindChild(self.transform ,"select").gameObject
    self.go_notselect = Util.FindChild(self.transform ,"notselect").gameObject
    self.tex_name = Util.FindChild(self.go_select.transform ,"t"):GetComponent("Text");
    self.tex_name2 = Util.FindChild(self.go_notselect.transform ,"t"):GetComponent("Text");
    self.teamtex_name = Util.FindChild(self.go_select.transform ,"engt"):GetComponent("Text");
    self.teamtex_name2 = Util.FindChild(self.go_notselect.transform ,"engt"):GetComponent("Text");

    self.tex_name.text = "0" .. _TeamIdx;
    self.tex_name2.text = "0" .. _TeamIdx;
    self.teamtex_name.text =GBIns.teamnames[_TeamIdx]
    self.teamtex_name2.text = GBIns.teamnames[_TeamIdx]

    if _TeamIdx == 5 then
        self.tex_name.text = GetUITransTex(10794)
        self.tex_name2.text = GetUITransTex(10794)
        self.teamtex_name.text = GetUITransTex(10795)
        self.teamtex_name2.text = GetUITransTex(10795)
    end

    self.TeamIdx = _TeamIdx

    return self;
end

function MenuTagItem:SetShopItem(_go, _SJO)
    local self = {}; 
    setmetatable(self, MenuTagItem); 
    self.gameObject = _go;
    self.transform = _go.transform;
    self.go_select = Util.FindChild(self.transform ,"select").gameObject
    self.go_notselect = Util.FindChild(self.transform ,"notselect").gameObject

    self.Name1 = Util.FindChild(self.go_select.transform ,"t"):GetComponent("Text");
    self.Name2 = Util.FindChild(self.go_notselect.transform ,"t"):GetComponent("Text");
    self.Ename1 = Util.FindChild(self.go_select.transform ,"engt"):GetComponent("Text");
    self.Ename2 = Util.FindChild(self.go_notselect.transform ,"engt"):GetComponent("Text");
    self.Icon1 = Util.FindChild(self.go_select.transform ,"icon"):GetComponent("Image");
    self.Icon2 = Util.FindChild(self.go_notselect.transform ,"icon"):GetComponent("Image");
    self.bg1 = Util.FindChild(self.go_select.transform ,"bgc"):GetComponent("Image");
    self.bg2 = Util.FindChild(self.go_notselect.transform ,"bgc"):GetComponent("Image");

    self.Name1.text = _SJO.name
    self.Name2.text = _SJO.name
    self.Ename1.text = _SJO.en_name
    self.Ename2.text = _SJO.en_name
    
    if DD.Atlas:ContainsKey("ShopTag_" .. _SJO.id) then
        self.bg1.sprite = DD.Atlas:get_Item("ShopTag_" .. _SJO.id)
        self.bg2.sprite = DD.Atlas:get_Item("ShopTag_" .. _SJO.id)
    end
    if DD.Atlas:ContainsKey("ShopTagIcon_" .. _SJO.id .. "_1") then
        self.Icon2.sprite = DD.Atlas:get_Item("ShopTagIcon_" .. _SJO.id .. "_1")
        self.Icon2:SetNativeSize() 
    end
    if DD.Atlas:ContainsKey("ShopTagIcon_" .. _SJO.id .. "_2") then
        self.Icon1.sprite = DD.Atlas:get_Item("ShopTagIcon_" .. _SJO.id .. "_2")
        self.Icon1:SetNativeSize() 
    end

    return self;
end

function MenuTagItem:SetStoneMenu(ID) 
    self.bg = Util.FindChild(self.go_select.transform ,"bg"):GetComponent("Image");
    self.bg2 = Util.FindChild(self.go_notselect.transform ,"bg"):GetComponent("Image");

    self.Name = Util.FindChild(self.go_select.transform ,"Name"):GetComponent("Text");
    self.Name2 = Util.FindChild(self.go_notselect.transform ,"Name"):GetComponent("Text");
    self.Time = Util.FindChild(self.go_select.transform ,"Time"):GetComponent("Text"); 
    self.Time2 = Util.FindChild(self.go_notselect.transform ,"Time"):GetComponent("Text"); 
    self.Time.text = ""
    self.Time2.text = ""

    local isOpen = false
    local openDays = {}

    local Match3Dic = Match3Config.instance()
    for k,v in pairs(Match3Dic.cfgs) do
        if v.class == ID then
            local CanAdd = true
            for i2,v2 in ipairs(openDays) do
               if v2 == v.open then
                    CanAdd = false
               end     
            end

            if CanAdd then
                table.insert( openDays, v.open )
            end

            if not(isOpen) then
                isOpen = self:SetOpen(v.open)
                self.OpenID = v.id
            end
        end        
    end


    table.sort(openDays, function(a,b)
        return a < b
    end)
    for i,v in ipairs(openDays) do
        if v == 1 then
            self.Time.text = self.Time.text .. GetUITransTex(10015).." "
            self.Time2.text = self.Time2.text .. GetUITransTex(10015).." "
        elseif v == 2 then
            self.Time.text = self.Time.text .. GetUITransTex(10016).." "
            self.Time2.text = self.Time2.text .. GetUITransTex(10016).." "
        elseif v == 3 then
            self.Time.text = self.Time.text .. GetUITransTex(10017).." "
            self.Time2.text = self.Time2.text .. GetUITransTex(10017).." "
        elseif v == 4 then
            self.Time.text = self.Time.text .. GetUITransTex(10018).." "
            self.Time2.text = self.Time2.text .. GetUITransTex(10018).." "
        elseif v == 5 then
            self.Time.text = self.Time.text .. GetUITransTex(10019).." "
            self.Time2.text = self.Time2.text .. GetUITransTex(10019).." "
        elseif v == 6 then
            self.Time.text = self.Time.text .. GetUITransTex(10020).." "
            self.Time2.text = self.Time2.text .. GetUITransTex(10020).." "
        elseif v == 0 then
            self.Time.text = self.Time.text .. GetUITransTex(10021).." "
            self.Time2.text = self.Time2.text .. GetUITransTex(10021).." "
        end
    end

    
    if isOpen then
        self.IsOpen = true
        self.Name.color = Color(1, 1, 1)
        self.Name2.color = Color(1, 1, 1)

        self.bg2.sprite = DD.Atlas:get_Item("Stone_Tag_".. ID .. "_1");
    else
        self.IsOpen = false
        self.Name.color = Color(190/255, 190/255, 190/255)
        self.Name2.color = Color(190/255, 190/255, 190/255)

        self.bg2.sprite = DD.Atlas:get_Item("Stone_Tag_".. ID .. "_2");
    end
    self.bg.sprite = DD.Atlas:get_Item("Stone_Tag_".. ID .. "_3");
    self.bg:SetNativeSize() 
    self.bg2:SetNativeSize() 
    
    self.Time.text = self.Time.text .. GetUITransTex(10023)
    self.Time2.text = self.Time2.text .. GetUITransTex(10023)
end

function MenuTagItem:SetPveChaptTypeMenu(_Text , Type) 
    self.name = self.transform:Find("select/t"):GetComponent("Text");
    self.name2 = self.transform:Find("notselect/t"):GetComponent("Text");
    if Type == 1 then
        self.name.text = _Text .. " "..GetUITransTex(10364);
        self.name2.text = _Text .. " "..GetUITransTex(10364);
    elseif Type == 2 then
        self.name.text = _Text .. " "..GetUITransTex(10365);
        self.name2.text = _Text .. " "..GetUITransTex(10365);
    elseif Type == 3 then
        self.name.text = _Text .. " "..GetUITransTex(10366);
        self.name2.text = _Text .. " "..GetUITransTex(10366);
    end
end

function MenuTagItem:SetGuideChapterItem(_CJO, onclick) 
    self.Name1 = Util.FindChild(self.go_select.transform ,"title"):GetComponent("Text");
    self.Name2 = Util.FindChild(self.go_notselect.transform ,"title"):GetComponent("Text");
    self.Ename1 = Util.FindChild(self.go_select.transform ,"eng"):GetComponent("Text");
    self.Ename2 = Util.FindChild(self.go_notselect.transform ,"eng"):GetComponent("Text");

    self.canvas = self.gameObject:GetComponent("CanvasGroup");

    self.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(function (_a)
        onclick(self)
    end);

    if _CJO.id < 10 then
        self.Ename1.text = "EP.0" .. _CJO.id
        self.Ename2.text = "EP.0" .. _CJO.id
    else
        self.Ename1.text = "EP." .. _CJO.id
        self.Ename2.text = "EP." .. _CJO.id
    end
    self.ChapterID = _CJO.id

    local stageIds = ChapterDic.instance():getCfgWithId(_CJO.id).StageIds

    if GBIns:isStageUnlock(stageIds[1]) then
        self.IsOpen = true;
        self.canvas.alpha = 1;

        self.Name1.text = string.format(GetUITransTex(10509) ,tostring(_CJO.id) )
        self.Name2.text = string.format(GetUITransTex(10509) ,tostring(_CJO.id) )
    else
        self.IsOpen = false;
        self.canvas.alpha = 0.6;

        self.Name1.text = GetUITransTex(10031).. _CJO.id
        self.Name2.text = GetUITransTex(10031) .. _CJO.id
    end
end

function MenuTagItem:SetOpen (index)
    local isOpen = false
    local weekNow = 0;
    local serverStamp = GBIns:getServerDateStamp()
    local weekNow = tonumber(os.date("%w", serverStamp))

    if index == weekNow then
        isOpen = true;
    end

    return isOpen;
end

function MenuTagItem:MakeSelected(_bool)
    self.go_select:SetActive(_bool);
    self.go_notselect:SetActive(not(_bool));
end

function MenuTagItem:MakeAllClose()
    self.go_select:SetActive(false);
    self.go_notselect:SetActive(false);
end

function MenuTagItem:SetAnim(index)
    self.anim:SetInteger("state",0);
    self.anim.enabled = false;
    self.anim:Update(0);
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            function()
                self.anim:SetInteger("state",index);
                self.anim.enabled = true;        
            end
        )    
    ):Play();
end

function MenuTagItem:setNewShop(go, subShopCfg, _SJO, onClick)
    local self = {}; 
    setmetatable(self, MenuTagItem);
    self.subShopCfg = subShopCfg

    self.gameObject = go
    self.transform = go.transform

    self.go_select = Util.FindChild(self.transform ,"select").gameObject
    self.go_notselect = Util.FindChild(self.transform ,"notselect").gameObject

    self.Name1 = Util.FindChild(self.go_select.transform ,"t"):GetComponent("Text");
    self.Name2 = Util.FindChild(self.go_notselect.transform ,"t"):GetComponent("Text");
    self.Ename1 = Util.FindChild(self.go_select.transform ,"engt"):GetComponent("Text");
    self.Ename2 = Util.FindChild(self.go_notselect.transform ,"engt"):GetComponent("Text");
    self.Icon1 = Util.FindChild(self.go_select.transform ,"icon"):GetComponent("Image");
    self.Icon2 = Util.FindChild(self.go_notselect.transform ,"icon"):GetComponent("Image");
    self.redPoint = Util.FindChild(self.transform ,"new").gameObject

    self.SJo=_SJO;
    self.Name1.text = _SJO.name
    self.Name2.text = _SJO.name
    self.Ename1.text = _SJO.engname
    self.Ename2.text = _SJO.engname
    
    if DD.Atlas:ContainsKey("BigShopTag_" .. _SJO.id) then
        self.Icon2.sprite = DD.Atlas:get_Item("BigShopTag_" .. _SJO.id)
        self.Icon2:SetNativeSize() 
    end
    if DD.Atlas:ContainsKey("BigShopTag_" .. _SJO.id) then
        self.Icon1.sprite = DD.Atlas:get_Item("BigShopTag_" .. _SJO.id)
        self.Icon1:SetNativeSize() 
    end

    self.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(function()
        if onClick ~= nil then
            onClick(self)
        end
    end)

    return self
end

function MenuTagItem:checkNewShopRedPoint()
    for k, v in pairs(self.subShopCfg) do
        if GBIns:checkShopRedPoint(v.id) then
            self.redPoint:SetActive(true)
            return
        end
    end
    self.redPoint:SetActive(false)
end

function MenuTagItem:setSubShopItem(go, _SJO, onClick)
    local self = {}; 
    setmetatable(self, MenuTagItem);
    self.shopCfg = _SJO

    self.gameObject = go
    self.transform = go.transform

    self.go_select = Util.FindChild(self.transform ,"select").gameObject
    self.go_notselect = Util.FindChild(self.transform ,"notselect").gameObject

    self.Name1 = Util.FindChild(self.go_select.transform ,"t"):GetComponent("Text");
    self.Name2 = Util.FindChild(self.go_notselect.transform ,"t"):GetComponent("Text");
    self.Ename1 = Util.FindChild(self.go_select.transform ,"engt"):GetComponent("Text");
    self.Ename2 = Util.FindChild(self.go_notselect.transform ,"engt"):GetComponent("Text");

    self.redPoint = Util.FindChild(self.go_notselect.transform, "new").gameObject
    local cutLine = Util.FindChild(self.go_notselect.transform, "cutoff")
    if cutLine then
        self.cutLine = cutLine.gameObject
    end

    if _SJO then
        self:subTagRefreshMe(_SJO)
    end
    
    self.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(function()
        if onClick ~= nil then
            onClick(self)
        end
    end)

    return self
end

function MenuTagItem:checkSubTagRedPoint( )
    self.redPoint:SetActive(GBIns:checkShopRedPoint(self.shopCfg.id))
end

function MenuTagItem:checkRedPoint()
    if self.redPointFunc ~= nil then
        self.redPoint:SetActive(self.redPointFunc())
    else
        self.redPoint:SetActive(false)
    end
end

function MenuTagItem:setRedPointCheckFunc(func)
    self.redPointFunc = func
end

function MenuTagItem:showRedPoint(b)
    self.redPoint:SetActive(b)
end

function MenuTagItem:subTagRefreshMe(_SJO)
    if _SJO == nil then
        return
    end
    self.shopCfg = _SJO
    self.Name1.text = _SJO.name
    self.Name2.text = _SJO.name
    self.Ename1.text = _SJO.en_name
    self.Ename2.text = _SJO.en_name
end

function MenuTagItem:showCutLine(b)
    if self.cutLine then
        self.cutLine:SetActive(b)
    end
end

return MenuTagItem