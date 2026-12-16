local UIMenuCon = {
}

UIMenuCon.__index = UIMenuCon;

local UImenuBtn = import (".UImenuBtn");

function UIMenuCon:New(go,onclickItem)
    local self = {}; 
    setmetatable(self, UIMenuCon); 
    self.transform =  go.transform;
    self.gameObject = go;

    self.tr_items = self.transform:Find("btns");
    self.go_item = self.tr_items:Find("TypeItems").gameObject;
    self.go_item:SetActive(false);

    self.index = 0;
    self.items = {};

    self.IndexNow=0;
    self.items={};
    self.NowcheckBtn =nil;

    self.selects={GetUITransTex(10659),GetUITransTex(10660),GetUITransTex(10661),GetUITransTex(10662),GetUITransTex(10663)};
    self.onclickItem=onclickItem;

    return self; 
end

function UIMenuCon:RefeshMenu()
    self:CloseItems();
    self.index = 1;
    for i = 1,#self.selects do
    
        local udi = self:GetEventItem(self.index);
        udi.gameObject:SetActive(true);
        udi:Init(self.selects[i], i);
        self.index=self.index+1;
    end
    self.NowcheckBtn = self.items[1];
end


function UIMenuCon:SetMenuChange()
    local udi = self.NowcheckBtn;
    self.IndexNow = udi.Index;
    self:SetSelect();
end

function UIMenuCon:SetSelect()
    for i = 1,#self.items do
        self.items[i]:SetItem(false);
    end
    self.items[self.IndexNow]:SetItem(true);
end



function UIMenuCon:GetEventItem(index)
    for i = index,#self.items do
    
        if not self.items[i].gameObject.activeSelf then
        
            return self.items[i];
        end
    end
    local go = newObject(self.go_item);
    go.transform:SetParent(self.tr_items, false);
    go.transform.localPosition =  Vector3(0, 0, 0);
    go.transform.localScale =  Vector3(1, 1, 1);
    go:SetActive(false);
    local tb =UImenuBtn:New(go,self.onclickItem);
    table.insert( self.items,tb);
    return tb;
end


function UIMenuCon:CloseItems()
    for i = 1,#self.items do
        self.items[i].gameObject:SetActive(false);
    end
end


return UIMenuCon