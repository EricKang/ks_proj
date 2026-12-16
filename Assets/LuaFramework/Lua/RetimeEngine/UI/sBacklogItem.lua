local sBacklogItem = {}

sBacklogItem.__index = sBacklogItem

function sBacklogItem:New(_go) 
    local self = {};    
    setmetatable(self, sBacklogItem); 
    
    self.gameObject=_go;
    self.transform=_go.transform;

    self.go_name=self.transform:Find("top").gameObject;
    self.name=self.transform:Find("top/name"):GetComponent("Text");

    self.txt=self.transform:Find("bot/info"):GetComponent("Text");
    self.go_voice=self.transform:Find("top/btn_repeat").gameObject;
    self.Voice=nil;

    local voiceBtn =self.go_voice:GetComponent("JButton");
    voiceBtn:SetOnClickLuaCallback(function ( )
        if self.Voice~= nil and  self.Voice~= "" then
            VoiceMgr:PlayVoice(self.Voice,function (  )
                
            end);
        end
    end)

    return self;    --返回自身
end

function sBacklogItem:InitItem(item)
    self.Voice=item.voice;
    self.go_voice:SetActive(item.voice~=nil);

    if item.name==nil or item.name=="" then
        self.txt.text= item.txt;
        self.go_name:SetActive(false);
    else
        self.name.text= item.name
        self.txt.text= item.txt;
        self.go_name:SetActive(true);
    end
end


return sBacklogItem;