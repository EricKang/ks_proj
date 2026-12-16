local TalkItem = {}


TalkItem.__index = TalkItem

function TalkItem:New(go) 
    local self = {};    
    setmetatable(self, TalkItem);

    self.gameObject = go
    self.transform = go.transform

    self.name = self.transform:Find("top/name"):GetComponent("Text")
    self.info = self.transform:Find("bot/info"):GetComponent("Text")
    return self;
end

function TalkItem:SetItem(s)
    local ss = string.split(s, "|")
    if not string.IsNullOrEmpty(ss[1]) then
        self.name.text = ss[1]
    else
        self.name.text = "-"
    end
    self.info.text = ss[2]
end

return TalkItem