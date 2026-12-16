local EventBuffItem = {
}

EventBuffItem.__index = EventBuffItem;

local BuffDic =require("Config.BuffConfig")

function EventBuffItem:New(go,index,onclick) 
    local self = {}; 
    setmetatable(self, EventBuffItem); 

    self.transform = go.transform
    self.gameObject = go

    --开启状态
    self.icon = self.transform:Find("icon"):GetComponent("Image");
    self.name = self.transform:Find("tex"):GetComponent("Text");
    self.Desc = self.transform:Find("desc"):GetComponent("Text");
    self.go_select = self.transform:Find("select").gameObject;

    self.Click = self.gameObject:GetComponent("JButton");
    self.Click:SetOnClickLuaCallback(function ()
        self:OnBuffCkick()
    end);

    self.go_numBg= self.transform:Find("numBg").gameObject;
    self.go_numBg.gameObject:SetActive(false);
    self.tex_num = self.transform:Find("numBg/num"):GetComponent("Text");

    self.Index = index

    self.OnBuffClick=onclick;

    return self;  
end

function EventBuffItem:SetNum(num)
    self.go_numBg:SetActive(true);
    self.tex_num.text = "x" .. num;
end

function EventBuffItem:SetItem(buffid,CanClick)
    self.Click.enabled = CanClick;

    local bj = BuffDic.instance():getCfgWithId(buffid);
    self.name.text = bj.name;
    self.Desc.text = bj.desc;
    
    self.icon.sprite = DD.SkillAtlas[bj.icon];
        
    self:MakeSelect(false);
    self.go_numBg:SetActive(false);
end

function EventBuffItem:OnBuffCkick()
    self.OnBuffClick(self.Index);
    self:MakeSelect(true);
end

function EventBuffItem:MakeSelect(b)
    self.go_select:SetActive(b);
end

return EventBuffItem