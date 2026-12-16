local PvpEnemyItem = {
}

PvpEnemyItem.__index = PvpEnemyItem;

local QuestJODic = require "Config.QuestConfig"
local PortraitConfig = require "Config.PortraitConfig"
local ItemDic = require "Config.ItemDic"
function PvpEnemyItem:New(Transform,onclick)
    local self = {}; 
    setmetatable(self, PvpEnemyItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;

    
    
    self.btn = self.transform:Find("Costbg"):GetComponent("JButton");
    self.btn:SetOnClickLuaCallback(function (_jb)
        onclick(self.Item);
    end);

    self.HandblankIcon = self.transform:Find("Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")

    self.item = self.transform:Find("icon"):GetComponent("Image") ;
    self.additemnum=self.transform:Find("additemnum"):GetComponent("Text") ;
    self.addpoint=self.transform:Find("addpoint"):GetComponent("Text") ;

    self.name=self.transform:Find("Name"):GetComponent("Text") ;
    self.info_title=self.transform:Find("Title"):GetComponent("Text") ;

    self.lv=self.transform:Find("Lv/lv"):GetComponent("Text") ;
    self.teamlv=self.transform:Find("TeamLv/lv"):GetComponent("Text") ;
    self.score=self.transform:Find("Score/lv"):GetComponent("Text") ;

    self.Item=nil;

    return self; 
end


function PvpEnemyItem:SetItem(item)
    self.name.text=item.uname;
    self.lv.text=item.lv;
    self.teamlv.text=item.tlv;

    self.score.text=item.score;
    self.addpoint.text="+"..item.wscore;
    self.additemnum.text="X"..item.wbrand;

    --获取当前头像框
    self.HandBlankID = item.fhead
    if self.HandBlankID==nil then
        self.HandBlankID=22001;
    end
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    if questJo then
        self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
    end
    self.HandblankIcon:SetNativeSize()
    
    --获取当前头像
    self.HandID = item.head
    if self.HandID==nil then
        self.HandID=10001;
    end
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
    if questJo then
        self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]
    end

   
    --获取当前称号
    local hid = item.title
    if hid == nil then
        self.info_title.text = GetUITransTex(10086);
    else
        local questJo = PortraitConfig.instance():getCfgWithId(hid)
        self.info_title.text = questJo.name;
    end

    local itjo = ItemDic.instance():getItemCfgWithId(211);
    self.item.sprite= DD.SkillAtlas[itjo.icon];


    self.Item=item;
end


return PvpEnemyItem