local SpecialCmdItem = {
}

SpecialCmdItem.__index = SpecialCmdItem;

local ItemDic = require "Config.ItemDic"
local EventDispatcher = require("Common.EventDispatcher")
local SpecialItem = import(".SpecialItem")

function SpecialCmdItem:New(transform,data, onClick1,onClick2)
    local self = {}; 
    setmetatable(self, SpecialCmdItem);

    self.transform = transform
    self.gameObject = transform.gameObject

    --进度条
    self.num=self.transform:Find("t"):GetComponent("Text");

    self.isGetUp=0;
    self.isGetDown=0;


    --上下的item
    self.itUp={};
    self.itDown={};
    for i=1,2 do 
        local it1=self.transform:Find("RewardUp/i"..i);
        local it2=self.transform:Find("RewardDown/i"..i);
        it1.gameObject:SetActive(false);
        it2.gameObject:SetActive(false);
        local its1=SpecialItem:New(it1,true,function (  )
            onClick1(self.id);
        end);
        local its2=SpecialItem:New(it2,false,function (  )
            onClick2(self.id);
        end);
        table.insert( self.itUp, its1 )
        table.insert( self.itDown, its2 )
    end

    self.id=data.id;
    self.val=data.goal_val;
    self.num.text=data.goal_val;

    local rw1=json.decode(data.rewards1);
    local rw2=json.decode(data.rewards2);
    local idx1=1;
    local idx2=1;
    for k,v in pairs(rw1) do
        self.itUp[idx1].gameObject:SetActive(true);
        self.itUp[idx1]:RefeshItem(k,v);
        idx1=idx1+1
    end
    for k,v in pairs(rw2) do
        self.itDown[idx2].gameObject:SetActive(true);
        self.itDown[idx2]:RefeshItem(k,v);
        idx2=idx2+1
    end


    return self
end

function SpecialCmdItem:ResetItem(valNow)
    for i=1,#self.itUp do
        if valNow>=self.val then

            self.itUp[i]:RefeshState(1);
            self.itDown[i]:RefeshState(1);
        else

            self.itUp[i]:RefeshState(0);
            self.itDown[i]:RefeshState(0);
        end
    end
end

function SpecialCmdItem:RefeshItem(rew)

    if rew.rewards1==1 then
        for i=1,#self.itUp do
            self.itUp[i]:RefeshState(2);
        end
    end
    if rew.rewards2==1 then
        for i=1,#self.itDown do
            self.itDown[i]:RefeshState(2);
        end
    end

end


return SpecialCmdItem