local GuildIcon = {}

GuildIcon.__index = GuildIcon

--local GuildUpdateIconBoxNew = import(".GuildUpdateIconBox")
function GuildIcon:New(transform, index, guib)
    local self = {}
    setmetatable(self, GuildIcon)

    self.guib = guib
    self.iconTr = transform

    self.iconIndex = index
    --logError(self.iconTr.gameObject.name)
    self.iconIndex = index
    self.iconBtn = self.iconTr:Find("icon"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onChooseClick))
    self.iconImg = self.iconTr:Find("icon"):GetComponent("Image")
    self.iconSelect = self.iconTr:Find("select").gameObject

    -- self.select = select
    self:showSelect(false)

    return self
end

function GuildIcon:onChooseClick()
    self.guib.select = true
    self.iconNum = self.iconIndex
    self.guib:getIconIndex(self.iconNum)
    self.guib:makeSelect(self.iconNum)

    --logError(self.iconNum)
end

function GuildIcon:showSelect(b)
    self.iconSelect:SetActive(b)
end

function GuildIcon:refreshMe(data)
    if data ~= nil then
        local img_name = "flag_" .. (25000 + data)
        loadSprite(self.iconImg, "eventbanner_"..img_name, img_name, "EventBanner", function(image, sprite)
            image:SetNativeSize()
        end)
    else
        self.gameObject:SetActive(false)
    end
end

return GuildIcon
