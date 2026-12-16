local TotalSignItem = {
}

TotalSignItem.__index = TotalSignItem;

local User = require "Entity.User"
local GBLua = import("Entity.GBLua")

local ItemDic = require "Config.ItemDic"

function TotalSignItem:Init() 
    if self.IsInit ~= nil and self.IsInit == true then
        return
    end
    self.Num =self.transform:Find("num2"):GetComponent("Text")
    self.Idx =self.transform:Find("num"):GetComponent("Text")
    --self.Count =self.transform:Find("num"):GetComponent("Text")
    self.Icon =self.transform:Find("icon"):GetComponent("Image")
    self.Icon2 =self.transform:Find("icon2"):GetComponent("Image")

    self.go_ps=self.transform:Find("ps").gameObject;
    self.go_ps:SetActive(false);

    self.go_get=self.transform:Find("get").gameObject;
    self.go_get:SetActive(false);

    if self.transform:GetComponent("JButton") ~= nil then
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
            self:OnItemClick();
        end);
    end

    self.IsInit = true
end

--显示道具信息
function TotalSignItem:OnItemClick() 

    if self.go_get.activeSelf then
        InfoBox:ShowContentBig(self.ItemId);
    else
        if self.totalDay>=self.Index then
            GBIns:getCumulativeSignReward(self.Index,function(_obj)
                self.onrefesh()
                PopRewardBox:ShowPopItems(_obj)
            end,function (  )
                
            end)  
        else
            InfoBox:ShowContentBig(self.ItemId);
        end
    end
end

function TotalSignItem:SetItem(_gameObject, _index, _Iteminfo,totalDay,onrefesh)
    local self = {}; 
    setmetatable(self, TotalSignItem); 
    self.transform = _gameObject.transform;
    self.gameObject = _gameObject;
    self.onrefesh=onrefesh;
    self.Index = _index
    self.Item = _Iteminfo
    self.ItemId = _Iteminfo.id;

    self.totalDay=totalDay;

    self:Init();
    
    if _Iteminfo.id == 0 then
        return self;
    end

    self.ItemJO = ItemDic.instance():getItemCfgWithId(self.ItemId);

    self.Num.text = "X ".._Iteminfo.count;

    

    if _index<10 then
        self.Idx.text ="0".. _index
    else
        self.Idx.text =_index
    end

    self.Icon.sprite = DD.SkillAtlas[self.ItemJO.icon]
    self.Icon2.sprite = self.Icon.sprite
    self.Icon:SetNativeSize() 

    self:MakeSelect(false)
    self:SetGet(false)

    return self; 
end


function TotalSignItem:MakeSelect(_bool)
    --self.select:SetActive(_bool)
end

function TotalSignItem:SetGet(_bool)
    self.go_get:SetActive(_bool);

    
    if self.go_get.activeSelf then
        self.go_ps:SetActive(false);
    else
        if self.totalDay>=self.Index then
            self.go_ps:SetActive(true);  
        else
            self.go_ps:SetActive(false);
        end
    end
    


end


return TotalSignItem