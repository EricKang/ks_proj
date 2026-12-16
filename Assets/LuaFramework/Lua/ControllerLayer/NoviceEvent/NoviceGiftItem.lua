local NoviceGiftItem = {
}

NoviceGiftItem.__index = NoviceGiftItem;

local ItemDic = require "Config.ItemDic"
local QuestJoDic = require "Config.QuestConfig"

function NoviceGiftItem:New(go,onclick)
    local self = {}; 
    setmetatable(self, NoviceGiftItem); 
    self.transform =  go.transform;
    self.gameObject = go;

    self.IsGet=false; 
    self.CanGet=true;

    self.ItemId=0;
    self.ItemCount=0;

    self.IJo=nil;
    self.Quest=nil;

    if self.transform:Find("content/select") ~= nil then
    
        self.go_get = self.transform:Find("content/select").gameObject;
    end
    if self.transform:Find("content/white") ~= nil then
        self.go_not = self.transform:Find("content/white").gameObject;
    end
    self.img_icon = self.transform:Find("content/img"):GetComponent("Image");

    if self.transform:Find("content/name")~=nil then
        self.tex_name = self.transform:Find("content/name"):GetComponent("Text");
    end

    self.tex_num = self.transform:Find("content/num"):GetComponent("Text");

    if self.transform:GetComponent("JButton") ~= nil then
    
        self.btn = self.transform:GetComponent("JButton");
        self.btn:SetOnClickLuaCallback(function ()
            onclick(self);
        end);
        --self.btn.OnLongPressDown = ShowDesc;
        --self.btn.OnLongPressUp = HideDesc;
    end

    self.QuestJoDic = QuestJoDic.instance()

    return self; 
end

function NoviceGiftItem:ShowDesc()
    --InfoBox.ShowContent(Desc, go.transform.position - new Vector3(0, -1.3f, 0));
end

function NoviceGiftItem:HideDesc()
    --if (InfoBox.Insatnce.gameObject.activeSelf)
    --{
    --    InfoBox.Hide();
    --}
end

function NoviceGiftItem:SetItem(index,it,tp)
    self.Index=index;
    self.ItemId = it.id;
    local itJo =  ItemDic.instance():getItemCfgWithId(self.ItemId);
    self.IJo = itJo;
    self.ItemCount = it.count;
    self.tex_num.text = "x" ..  self.ItemCount;

    if self.tex_name ~= nil then
        self.tex_name.text = itJo.name;
    end
    self.Desc = "<color=#ff0>" .. itJo.name .. ":</color>" .. itJo.desc;

    --local itp = self.img_icon.gameObject:GetComponent("ItemPress");
    --itp.ItemID = self.ItemId;

    self.img_icon.sprite = DD.SkillAtlas[itJo.icon];


    --未领取
    if tp == 1 then
        self.go_not.gameObject:SetActive(false);
        self.go_get.gameObject:SetActive(false);
        self.IsGet = false;
        self.CanGet = true;  
    --已经领取
    elseif tp == 2 then
        self.go_not.gameObject:SetActive(false);
        self.go_get.gameObject:SetActive(true);
        self.IsGet = true;
        self.CanGet = true;  
    --未达成
    elseif tp == 0 then
        self.go_not.gameObject:SetActive(true);
        self.go_get.gameObject:SetActive(false);
        self.CanGet = false;
    end


end




return NoviceGiftItem