local MapCir = {
}

MapCir.__index = MapCir;

--local User = require "Entity.User"

local PlayNameConfig = require "Config.PlayNameConfig"

function MapCir:Init() 
    self.go_sousuo = Util.FindChild(self.transform,"sousuo").gameObject

    self.pss ={};
    for i=1,4 do
        local _go = Util.FindChild(self.go_sousuo.transform,i).gameObject
        _go:SetActive(false)
        table.insert( self.pss, _go)
    end
    
    self.rect = self.transform:GetComponent("RectTransform")
    self.rect2 = Util.FindChild(self.transform,"cpos"):GetComponent("RectTransform")
    self.go_lock = Util.FindChild(self.transform,"aim").gameObject

    self.tex_lock1 = Util.FindChild(self.transform,"pos1"):GetComponent("Text")
    self.tex_lock2 = Util.FindChild(self.transform,"pos2"):GetComponent("Text")

    self.rect3 = Vector3(0, 0, 0);
end

function MapCir:SetItem(_go)
    local self = {}; 
    setmetatable(self, MapCir); 
    self.gameObject = _go;
    self.transform = _go.transform;
    self:Init();

    self.IsLock = false;

    self.go_lock:SetActive(false);

    for k,v in pairs(self.pss) do
        v.gameObject:SetActive(false);
    end
    local w = 350;
    self.rect.sizeDelta = Vector2(w, w);

    local ww = math.random(-w, w);
    local hh = math.random(-w, w);

    self.rect2.anchoredPosition = Vector2(ww/2/1.5,hh/2/1.5);

    self.go_sousuo:SetActive(true);
    self.rect2.gameObject:SetActive(true);

    local PlayerDic = PlayNameConfig.instance()
    
    local num = PlayerDic.cfgsNums
    local id = math.random(1, num);
    local PJO = PlayNameConfig.instance():getCfgWithId(id)
    self.PlayerName = PJO.words;

    local heroList = {}
    for i=10001,10013 do
        if i ~= 10017 then
            table.insert( heroList, i)  
        end
    end
    self.HeroId = heroList[math.random(1, #heroList)];

    return self; 
end

function MapCir:CheckIsInPos(mapPos)
    if self.IsLock then
        return false;
    end

    local r = self.rect.sizeDelta.x / 2;
    local l = Vector2.Distance(-self.rect.anchoredPosition * 1.5, mapPos);


    if l < r then
        return true;
    end
    
    for i=1,4 do
        self.pss[i].gameObject:SetActive(false);
    end
    return false;
end

function MapCir:ShowPss(index)
    if self.pss[index].gameObject.activeSelf then
        return;
    end

    for k,v in pairs(self.pss) do
        v:SetActive(false);
    end
    self.pss[index].gameObject:SetActive(false);
end

function MapCir:GetDisType(mapPos)
    local l2 = Vector2.Distance(self.rect3, mapPos);

    if self.IsLock and l2 < 50 then
        return 4;
    end

    if self:CheckIsInPos(mapPos) and GBIns:isTutoEnd('Chest')  then
        local r = self.rect.sizeDelta.x / 2;
        local l = Vector2.Distance(-self.rect.anchoredPosition * 1.5 - self.rect2.anchoredPosition, mapPos);
        if l < r * 1 then
            self:ShowPss(4);
            return 3;
        elseif (l < r* 2) then
            self:ShowPss(3);
            return 2;
        elseif (l < r* 3) then
            self:ShowPss(2);
            return 1;
        else
            self:ShowPss(1);
            return 0;
        end
        --[[if l < r / 4 * 1 then
            self:ShowPss(4);
            return 3;
        elseif (l < r / 4 * 2) then
            self:ShowPss(3);
            return 2;
        elseif (l < r / 4 * 3) then
            self:ShowPss(2);
            return 1;
        else
            self:ShowPss(1);
            return 0;
        end]]
    end
    return -1;
end

function MapCir:MakeLock(_bool, x, y)
    self.IsLock = true;
    for i=1,4 do
        self.pss[i].gameObject:SetActive(false);
    end
    self.go_lock:SetActive(true);
    self.go_sousuo:SetActive(false);
   
    self.rect2.gameObject:SetActive(false);

    self.go_lock.transform.position = Vector3(0,0);
    self.tex_lock1.text = x;
    self.tex_lock2.text = y;

    self.rect3 = Vector3(math.floor( x ), math.floor( y ), 0);
end

return MapCir