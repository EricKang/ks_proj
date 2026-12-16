local StoryManager = {}

StoryManager.__index = StoryManager

local LuaResManager = require("Utils.LuaResManager");


function StoryManager:New(tr) 
    local self = {};    
    setmetatable(self, StoryManager); 
    
    self.gameObject=tr.gameObject;
    self.transform=tr;
    
    self.lb_story=self.transform:Find("text"):GetComponent("Text");

    self.gameObject:SetActive(false);

    return self;    --返回自身
end


function StoryManager:ChangeStory(str,onfinish)
    self.gameObject:SetActive (true);
    self.lb_story.text = str;


    if self.tw1~=nil then
        self.tw1:Kill();
    end
    
    if self.tw2~=nil then
        self.tw2:Kill();
    end

    self.lb_story.color=Color(1,1,1,0)
    self.tw1=self.lb_story:DOFade(1,1);
    self.tw2=self.lb_story:DOFade(0,1):SetDelay(2):OnComplete(funcToTweenAction(function ( )
        if onfinish~= nil then
            onfinish();
        end
        self.gameObject:SetActive(false);
    end));

end


return StoryManager;