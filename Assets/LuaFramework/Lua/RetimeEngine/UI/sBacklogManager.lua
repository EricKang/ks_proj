local sBacklogManager = {}

sBacklogManager.__index = sBacklogManager

local LuaResManager = require("Utils.LuaResManager");

local BacklogItem =import(".sBacklogItem")

function sBacklogManager:New(tr) 
    local self = {};    
    setmetatable(self, sBacklogManager); 
    
    self.gameObject=tr.gameObject;
    self.transform=tr;

    local closeBtn = self.transform:Find("cancelBtn"):GetComponent("JButton");--开始游戏按钮
    closeBtn:SetOnClickLuaCallback(function ( )
        self:Show(false);
    end)

    self.Items={};
    self.itemGo=self.transform:Find("Mask/List/talkitem").gameObject;
    self.itemGo:SetActive(false);

    self.scRt=self.transform:Find("Mask/List/"):GetComponent("RectTransform");

    self.gameObject:SetActive(false);

    return self;    --返回自身
end

function sBacklogManager:Show(b)


    self.gameObject:SetActive(b);

end

function sBacklogManager:RefeshItems(items)


    self:Show(true);

    local index=1;
    if #items>50 then
        index=#items-50;
    end

    self:HideAllItem();
    for i=index,#items do
        local item=self:GetItem();
        item:InitItem(items[i]);
    end

    self.scRt.anchoredPosition = Vector2(0, 10000);
end

function sBacklogManager:HideAllItem()


    for i=1,#self.Items do 
        self.Items[i].gameObject:SetActive(false);
    end
end

--对象池
function sBacklogManager:GetItem()


    for i=1,#self.Items do 
        if not self.Items[i].gameObject.activeSelf then
            self.Items[i].gameObject:SetActive(true);
            return self.Items[i];
        end
    end

    local _go = newObject(self.itemGo);
    _go.transform:SetParent(self.itemGo.transform.parent);
    _go.transform.localPosition = Vector3.zero
    _go.transform.localScale = Vector3.one
    _go.transform.localPosition = Vector3(0,0,0)
    _go:SetActive(true);
    local item=BacklogItem:New(_go);
    table.insert( self.Items, item );
    return item;

end


return sBacklogManager;