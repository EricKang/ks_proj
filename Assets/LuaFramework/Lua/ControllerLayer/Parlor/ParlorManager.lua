local ParlorManager = {}

ParlorManager.__index = ParlorManager
local UnitJoConfig = require "Config.UnitConfig"
local ItemDic = require "Config.ItemDic"
local InParlorItem = import(".InParlorItem")

function ParlorManager:New(go,onclickReward,onRefeshHeros,onclose)
    local self = {}
    setmetatable(self, ParlorManager)

    self.gameObject = go
    self.transform = self.gameObject.transform

    self.onclose=onclose;
    local tr = self.transform


    self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:Show(false)
        end
    )

    
    self.transform:Find("btnconfirm"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onSetBtnClick();
        end
    )


    --角色们
    self.heros={}
    self.heroGo=self.transform:Find("Heros/Mask/List/InParlorItem").gameObject;
    self.heroGo:SetActive(false);


    --查看进度
    self.transform:Find("btnreward"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            onclickReward();
        end
    )

    --最大上限
    self.tex_num=self.transform:Find("num"):GetComponent("Text")
    self.selected_num=0;


    self.onRefeshHeros=onRefeshHeros;

    self.gameObject:SetActive(false);


    self.UnitJoDic = UnitJoConfig.instance()

    self:InitItems();


    return self
end


function ParlorManager:Show(b)

    self.gameObject:SetActive(b);

    if b then
        -- self:SetItems();
        --返回键注册
        DD:AddBackBtn(function (  )
            self:Show(false);
        end);
    else
        --删除一个返回键
        DD:DelOneBackBtn()

        self.onclose();
    end


end

--点击设置
function ParlorManager:onSetBtnClick()
    self.selected={};
    for i=1,#self.heros do
        if self.heros[i].isSelected then
            table.insert( self.selected,self.heros[i].Jid)
        end
    end

    GBIns:resetParlorHeros(self.selected,function (data)

        self.onRefeshHeros(data);


    end,function ( )
        
    end)
end

--检查当前的数量
function ParlorManager:CheckNum()
    local num=0;
    for i = 1, #self.heros do

        if self.heros[i].isSelected then
            num=num+1;
        end
    end

    self.selected_num=num;
    self.tex_num.text="<color=#D5F10B>"..num.."</color>".."/6";
end

--加载我方全角色
function ParlorManager:InitItems()
    local HeroList = GBIns:getHeroList()
    --初始化选择角色
    for i = 1, #HeroList do
        local hero = HeroList[i]

        --创建新的对象
        local _go = newObject(self.heroGo)
        _go:SetActive(true)
        _go.transform:SetParent(self.heroGo.transform.parent)
        _go.transform.localPosition = Vector3(0, 0, 0)
        _go.transform.localScale = Vector3(1,1, 1)
        local ibi = InParlorItem:New(_go,self)
        ibi:SetItem(hero.hid)
        table.insert(self.heros, ibi)
        
    end

    self:CheckNum();
end

function ParlorManager:RefeshItems(data)

    for i=1,#self.heros do
        self.heros[i]:MakeSelect(false);
    end

    --刷新所有的角色
    local hData=data.heros;
    for k,v in pairs(hData) do
        for i=1,#self.heros do
            if self.heros[i].Jid==v.hid  then
                self.heros[i]:checkIsClick(v.click);
                if v.isselect then
                    self.heros[i]:MakeSelect(true);
                end
            end
        end
        
    end



    --金币1，训练营2，基因3，礼物4
    local action_type=data.action_type;
    local icon="";
    if action_type==1 then
        icon="jinbi"
    elseif action_type==2 then
        icon="jingyanbao1"
    elseif action_type==3 then
        icon="gongganjiejing1"
    elseif action_type==4 then
        icon="gift4136"
    end

    --self.item.sprite = DD.SkillAtlas:get_Item(icon)

end



return ParlorManager
