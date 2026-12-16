local ParlorProgress = {}

ParlorProgress.__index = ParlorProgress
local UnitJoConfig = require "Config.UnitConfig"
local ItemDic = require "Config.ItemDic"
local ParlorProgressItem = import(".ParlorProgressItem")
local ParlorGiftInfo= import(".ParlorGiftInfo")
local DailyActionPrg = import("Config.data.DailyActionPrg")


function ParlorProgress:New(go,pcl)
    local self = {}
    setmetatable(self, ParlorProgress)

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform

    local infoTr=self.transform.parent:Find("GiftInfoBox")
    self.parlorGiftInfo=ParlorGiftInfo:New(infoTr)

    self.transform:Find("title/backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:Show(false)
        end
    )

    self.transform:Find("title/backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:Show(false)
            pcl:onBackHomeBtnClick()
        end
    )

    self.transform:Find("btnlog"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self.parlorGiftInfo:Show(true);
        end
    )

    --进度条们
    local max = #DailyActionPrg

    self.items={}
    for i=1,4 do
        local itgo=self.transform:Find("progress"..i).gameObject;
        local it=ParlorProgressItem:New(itgo,pcl);
        it.gameObject:SetActive(i <= max)
        if i <= max then
            table.insert( self.items,it);
        end
    end

    self.gameObject:SetActive(false);


    --当前资源
    self.icons={}
    self.nums={}
    for i=1,4 do
        local go = self.transform:Find("itemRoot/item"..i).gameObject
        go:SetActive(i <= max)
        local icon=self.transform:Find("itemRoot/item"..i.."/icon"):GetComponent("Image");
        local num=self.transform:Find("itemRoot/item"..i.."/num"):GetComponent("Text");
        if i <= max then
            table.insert( self.icons, icon );
            table.insert( self.nums, num );
        end
    end

    

    self.UnitJoDic = UnitJoConfig.instance()



    return self
end


function ParlorProgress:Show(b)

    self.gameObject:SetActive(b);

    if b then
        --返回键注册
        DD:AddBackBtn(function (  )
            self:Show(false)
        end);
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end


function ParlorProgress:SetIcons(action_type)


    local id=0;
    if action_type==1 then
        id=2301;
    elseif action_type==2 then
        id=2302;
    elseif action_type==3 then
        id=2303;
    elseif action_type==4 then
        id=2304;
    end

    local ItemJO = ItemDic.instance():getItemCfgWithId(id);
    self.icons[action_type].sprite = DD.SkillAtlas:get_Item(ItemJO.icon)

    self.icons[action_type]:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            InfoBox:ShowContentBig(id);
        end
    )

    self.nums[action_type].text = GBIns:getItemCountById(id);
end

function ParlorProgress:RefeshOneItem(exp)
    self.items[exp.etype]:SetItem(exp);
end

function ParlorProgress:RefeshHeros()
    for i=1,#DailyActionPrg do
        self.items[i]:RefeshHero();
    end
end

function ParlorProgress:RefeshItems(data)


    --[[
    local hero = GBIns:getHeroWithHeroId(self.Jid)
    local hjo = self.UnitJoDic:getCfgWithId(self.Jid)
    local spID = "s_" .. self.Jid
    self.img.sprite = DD.HeroAtlas:get_Item(spID)
    ]]


    local parlorexps=data.parlorexps;

    for i=1,#DailyActionPrg do
        self.items[i]:SetNull(i);
        for j=1,#parlorexps do
            local exp=parlorexps[j];
            if exp.etype==i then
                self.uid=exp.uid;
                
                self.items[i]:SetItem(exp);

                break;
            end
        end
    end

    self:RefeshTitle();

end

function ParlorProgress:RefeshTitle( )
    for i=1,#DailyActionPrg do
        self:SetIcons(i)
    end
end



return ParlorProgress
