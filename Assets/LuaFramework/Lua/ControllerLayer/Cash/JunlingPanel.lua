local JunlingPanel = {}

JunlingPanel.__index = JunlingPanel

local JunlingTag = import(".JunlingTag")
local JunlingPacket = import(".JunlingPacket")

function JunlingPanel:New(transform, data) 
    local self = {};    
    setmetatable(self, JunlingPanel);

    self.transform = transform
    self.gameObject = transform.gameObject
    self.data = data

    self.imgBanner = self.transform:Find("banner"):GetComponent("Image")

    local tagGo = self.transform:Find("tags/mask/content/tag").gameObject
    local tagRoot = self.transform:Find("tags/mask/content")
    tagGo:SetActive(false)
    self.tags = {}
    for k, v in pairs(data) do
        local go = newObject(tagGo)
        go.transform:SetParent(tagRoot)
        local tag = JunlingTag:New(go, v, handler(self, self.makeSelect))
        tag.transform.localPosition = Vector3.zero
        tag.transform.localScale = Vector3(1, 1, 1)
        tag.gameObject:SetActive(true)
        table.insert(self.tags, tag)
    end

    self.packets = {}
    for i = 1,3 do
        local packet = JunlingPacket:New(self.transform:Find("list/packet"..i))
        table.insert(self.packets, packet)
    end
    for k, v in pairs(self.packets) do
        v:SetActive(false)
    end

    return self;
end

function JunlingPanel:SetActive(b)
    self.gameObject:SetActive(b)
    if b then
        if #self.tags > 0 then
            self:makeSelect(self.tags[1])
        end
    end
end

function JunlingPanel:makeSelect(tag)
    for k, v in pairs(self.tags) do
        v:doSelect(false)
    end
    tag:doSelect(true)

    local data = tag.data

    local banner = data.banner
    if not string.IsNullOrEmpty(banner) then
        local sp = LG.AssetMgr.LoadAbSprite("eventbanner_"..banner, banner, "EventBanner")
        if sp then
            self.imgBanner.sprite = sp
        end
    end

    local list = data.list or {}
    for k, v in pairs(self.packets) do
        v:SetActive(false)
    end
    local max = #list
    if max > 3 then
        max = 3
    end
    for i = 1, max do
        self.packets[i]:SetActive(true)
        self.packets[i]:refreshMe(list[i])
    end

    
end

return JunlingPanel