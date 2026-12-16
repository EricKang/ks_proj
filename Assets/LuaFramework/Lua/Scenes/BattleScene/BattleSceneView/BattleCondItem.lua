local BattleCondItem = {}


BattleCondItem.__index = BattleCondItem

function BattleCondItem:New(transform) 
    local self = {};    
    setmetatable(self, BattleCondItem);

    self.transform = transform
    self.gameObject = transform.gameObject

    self.go_finish = transform:Find("get").gameObject
    self.go_finish:SetActive(false)

    self.go_notfinish = transform:Find("not").gameObject
    self.go_notfinish:SetActive(false)

    self.tex_title = transform:Find("tex"):GetComponent("Text")
    self.tex_info = transform:Find("info"):GetComponent("Text")

    return self;
end

function BattleCondItem:SetCond(b, jo)
    self.go_finish:SetActive(b)
    self.go_notfinish:SetActive(not b)
    if isENChannel() then
        if getCurrentLan() == "English" then
            self.go_notfinish:SetActive(false)
        end
    end

    self.tex_info.text = jo.desc
end

function BattleCondItem:SetTitle(tex)
    self.tex_title.text = tex
end

function BattleCondItem:SetContent(tex)
    self.go_finish:SetActive(false)
    self.go_notfinish:SetActive(true)
    self.tex_info.text = tex
    if isENChannel() then
        if getCurrentLan() == "English" then
            self.go_notfinish:SetActive(false)
        end
    end
end

return BattleCondItem