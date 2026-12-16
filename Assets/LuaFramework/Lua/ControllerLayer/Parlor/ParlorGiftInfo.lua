local ParlorGiftInfo = {
}

ParlorGiftInfo.__index = ParlorGiftInfo;

local ParlorGiftInfoItem = import(".ParlorGiftInfoItem")

function ParlorGiftInfo:New(Transform)
    local self = {}; 
    setmetatable(self, ParlorGiftInfo); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;

    self.SCView = self.transform:Find("Scroll View"):GetComponent("SuperScrollViewController")
    self.go_rewardItem = self.transform:Find("GiftInfoItem").gameObject
    self.go_rewardItem:SetActive(false);

    self.rewardItems={};

    self.transform:Find("white"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:Show(false)
        end
    )

    self.gameObject:SetActive(false);

    return self; 
end


function ParlorGiftInfo:Show(b)

    self.gameObject:SetActive(b);

    if b then
        self:SetItems();
        --返回键注册
        DD:AddBackBtn(function (  )
            self:OnCloseClick();
        end);
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function ParlorGiftInfo:OnRefeshGiftItem(_transform, ID)
    local info = self.rewardItems[ID]
    local it = ParlorGiftInfoItem:New(_transform);
    it:SetItem(info);
end


function ParlorGiftInfo:SetItems()

    table.Clear(self.rewardItems);


    GBIns:getParlorVisitLog( function ( datas )
        

        for k,v in ipairs(datas) do
            table.insert( self.rewardItems,v)
        end

        self.SCView:NewScroll(self.go_rewardItem, #self.rewardItems, function(Tr_item, _ItemId)
            self:OnRefeshGiftItem(Tr_item, _ItemId + 1)
        end)
    end , function (  )
        
    end )

    --[[
    for i=1,10 do
        local info={}
        info.text="ssss";
        info.fhead=GBIns.fhead;
        info.head=GBIns.head;
        table.insert( self.rewardItems,info )
    end
    ]]

    --[[
    local cfgsNum= table.length(PvpRankConfig.instance().cfgs);
    for i=1,cfgsNum do
        local v=PvpRankConfig.instance():getCfgWithId(i);
        table.insert( self.rewardItems,v )
        --logError(items[i].id)
    end
    ]]




end




return ParlorGiftInfo