local InParlorItem = {}

InParlorItem.__index = InParlorItem
local UnitJoConfig = require "Config.UnitConfig"
local ItemDic = require "Config.ItemDic"
function InParlorItem:New(go,pm)
    local self = {}
    setmetatable(self, InParlorItem)

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform


    self.pm=pm;

    self.go_select = tr:Find("select").gameObject

    self.img = tr:Find("img"):GetComponent("Image")
    self.item = tr:Find("item"):GetComponent("Image")
    self.go_itemCover = tr:Find("itemCover").gameObject

    self.inbath=tr:Find("inbath").gameObject


    self:MakeSelect(false)
    self.Jid = 0
    self.Index = 0
    self.isSelected = false

    self.selfBtn =
        tr:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onSelectBtnClick()
        end
    )

    self.UnitJoDic = UnitJoConfig.instance()



    return self
end


--判断是否被领取了
function InParlorItem:checkIsClick(b)
    self.go_itemCover:SetActive(not b);
end


function InParlorItem:checkInBath()
    self.inbath:SetActive(false);
end

--切换选中
function InParlorItem:onSelectBtnClick()
    local s = not self.isSelected

    self:MakeSelect(s)
end


function InParlorItem:SetItem(jid, index)
    self.isSelected = false
    self.Jid = jid
    self.Index = index

    local hero = GBIns:getHeroWithHeroId(self.Jid)
    local hjo = self.UnitJoDic:getCfgWithId(self.Jid)

    local skin = "";
    if hero.skin > 0 then
        skin = "_" .. hero.skin;
    end
    local spID = "s_" .. self.Jid .. skin;
    self.img.sprite = DD.HeroAtlas[spID];


    self:MakeSelect(false);

    --金币1，训练营2，基因3，礼物4
    local action_type=hjo.action_type;
    local icon="";
    if action_type==1 then
        icon="jinbi"
    elseif action_type==2 then
        icon="jingyanyaoshui1"
    elseif action_type==3 then
        icon="jiaonang00"
    elseif action_type==4 then
        icon="jiyisuipian"
    end

    self.item.sprite = DD.SkillAtlas:get_Item(icon)


    if hero.click then
        self.item.color=Color(0.7,0.7,0.7,1)
    else
        self.item.color=Color(1,1,1,1)
    end

    self:checkInBath();

end



function InParlorItem:MakeSelect(b)

    if b then
        if self.pm.selected_num>=6 then
            do return; end
        end
    end

    self.isSelected = b
    self.go_select:SetActive(b)

    self.pm:CheckNum();
end

return InParlorItem
