local StageCondItem = {}

StageCondItem.__index = StageCondItem

local ItemDic = import("Config.ItemDic");

function StageCondItem:New(tr)
    local self = {}
    setmetatable(self, StageCondItem)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.img_f1 = tr:GetComponent("Image")
    self.img_f2 = tr:Find("icon"):GetComponent("Image")

    self.go_finish = tr:Find("finish").gameObject
    self.go_finish:SetActive(false)

    self.tex_title = tr:Find("t"):GetComponent("Text")

    self.tr_rewardRoot = tr:Find("rewards")

    self.tr_tex_reward =tr:Find("tt")

    --self.tr_finish = tr:Find("finish")



    self.rewards = {}

    self.tex_num = {};
    self.img_icon = {};
    
   local go_reward = self.tr_rewardRoot:Find("RewardItem").gameObject;

    table.insert( self.tex_num,go_reward.transform:Find("t"):GetComponent("Text") )
    table.insert( self.img_icon,go_reward.transform:Find("icon"):GetComponent("Image") )
    table.insert( self.rewards,go_reward)

    if self.tr_rewardRoot:Find("RewardItem2")~= nil then
        local go_reward2 = self.tr_rewardRoot:Find("RewardItem2").gameObject;
        table.insert( self.tex_num,go_reward2.transform:Find("t"):GetComponent("Text") )
        table.insert( self.img_icon,go_reward2.transform:Find("icon"):GetComponent("Image") )
        table.insert( self.rewards,go_reward2)
    end

    return self
end

function StageCondItem:SetCond(b, rewards, jo)

    if jo==nil then
        self.gameObject:SetActive(false);
        do return; end
    end
    self.gameObject:SetActive(true);
    --self.go_finish:SetActive(b);
    self.tr_rewardRoot.gameObject:SetActive(false);

    for i=1,#self.rewards do 
        self.rewards[i]:SetActive(false);
    end

    if jo then
        self.tex_title.text = jo.desc;
        local idx=1;
        if self.tr_tex_reward~= nil then
            self.tr_tex_reward.gameObject:SetActive(false);
        end
        for k, v in pairs(rewards) do
            if v.id~= nil then
                if idx<=#self.rewards then
                    self.tr_rewardRoot.gameObject:SetActive(true);
                    self.rewards[idx]:SetActive(true);
                    self.tex_num[idx].text = v.count;
                    local icon = ItemDic.instance():getItemCfgWithId(v.id).icon;
                    self.img_icon[idx].sprite = DD.SkillAtlas[icon];
                    idx=idx+1
                    if self.tr_tex_reward~= nil then
                        self.tr_tex_reward.gameObject:SetActive(true);
                    end
                end
            end
        end
    end

    if b then
        self.img_f1.sprite = DD.Atlas["achieveB2"];
        self.img_f2.sprite = DD.Atlas["achieveS2"];
        self.img_f2:SetNativeSize()
        self.tex_title.color = Color(1, 1, 1);
      
    else
        self.img_f1.sprite = DD.Atlas["achieveB1"];
        self.img_f2.sprite = DD.Atlas["achieveS1"];
        self.img_f2:SetNativeSize()
        self.tex_title.color = Color32(186, 186, 186, 255);

    end
    
end


return StageCondItem
