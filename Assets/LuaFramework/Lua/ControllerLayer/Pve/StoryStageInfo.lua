local StoryStageInfo = {}


StoryStageInfo.__index = StoryStageInfo
local ItemDic = require "Config.ItemDic"


function StoryStageInfo:New(transform) 
    local self = {};    
    setmetatable(self, StoryStageInfo);

    self.transform = transform;
    self.gameObject = transform.gameObject
   
    self.index=self.transform:Find("idx"):GetComponent("Text");
    self.desc=self.transform:Find("desc"):GetComponent("Text");
    --泰文适配
    if getCurrentLan() =="Thai" then
        self.desc.lineSpacing = 1
    end
    self.title=self.transform:Find("title"):GetComponent("Text");
    
    

    self.go_item1=self.transform:Find("item1").gameObject;
    self.go_item2=self.transform:Find("item2").gameObject;

    self.go_icon1=self.transform:Find("item1/icon"):GetComponent("Image");
    self.go_icon2=self.transform:Find("item2/icon"):GetComponent("Image");

    self.go_num1=self.transform:Find("item1/num"):GetComponent("Text");
    self.go_num2=self.transform:Find("item2/num"):GetComponent("Text");

    --关闭
    self.transform:Find("click"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self.gameObject:SetActive(false);
    end);

    --开始
    self.transform:Find("btnGo"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self.gameObject:SetActive(false);
        self.onclick();
    end);

    self.gameObject:SetActive(false);

    return self;
end


function StoryStageInfo:Show(cfg,onclick)
    self.onclick=onclick;
    self.gameObject:SetActive(true);

    self.index.text=cfg.chapter.."-"..cfg.sub_stage;
    self.desc.text=cfg.desc;
    self.title.text=cfg.name;


    self.go_item1:SetActive(false);
    self.go_item2:SetActive(false);

    local rewards = JS2Items(cfg.rewards)

    if #rewards>1 then
        self.go_item2:SetActive(true);
        local rw=rewards[2];

        local icon=ItemDic.instance():getItemCfgWithId(rw.id).icon;
        self.go_icon2.sprite=DD.SkillAtlas[icon];
        self.go_num2.text="x"..rw.count;

    end
    if #rewards>0 then
        self.go_item1:SetActive(true);
        local rw=rewards[1];
        
        local icon=ItemDic.instance():getItemCfgWithId(rw.id).icon;
        self.go_icon1.sprite=DD.SkillAtlas[icon];
        self.go_num1.text="x"..rw.count;
    end

end


return StoryStageInfo