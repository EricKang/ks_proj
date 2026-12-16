local TerrainInfoBox = {}

TerrainInfoBox.__index = TerrainInfoBox

function TerrainInfoBox:New(transform, bs, onshow)
    local self = {}
    setmetatable(self, TerrainInfoBox)

    self.transform = transform
    self.gameObject = transform.gameObject
    self.battleScene = bs
    self.onshow = onshow

    local bgTr = self.transform:Find("bg")
    self.bgTr = bgTr
    self.initPos = self.bgTr.localPosition
    self.toPos = Vector3(self.initPos.x - 300, self.initPos.y, self.initPos.z)

    self.title = bgTr:Find("title"):GetComponent("Text")
    self.info = bgTr:Find("Info"):GetComponent("Text")
    self.icon = bgTr:Find("icon"):GetComponent("Image")

    local btn_close = bgTr:Find("Image"):GetComponent("JButton")
    btn_close:SetOnClickLuaCallback(handler(self, self.onCloseClick))

    self.gameObject:SetActive(false)

    return self
end

function TerrainInfoBox:ShowContent(jo, onend)
    self.onend = onend
    
    self:Show(true)
    
    self.title.text = GetUITransTex(10386) 
    if jo.type == 1 then
        self.title.text = GetUITransTex(10469) 
    elseif jo.type == 2 then
        self.title.text = GetUITransTex(10386) 
    end

    self.info.text = jo.name .. ":" .. jo.desc

    if DD.SkillAtlas:ContainsKey(jo.icon) then
        self.icon.sprite = DD.SkillAtlas:get_Item(jo.icon)
    end
end

function TerrainInfoBox:onCloseClick()
    if self.coroutine~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine=nil;
    end
    self.continue =coroutine.start(
        function()
            coroutine.step(1)
            EasyTouch.SetEnabled(true)
            self.coroutine=nil;
        end, self.transform
    )
    self:Show(false)
    if self.onend ~= nil then
        self.onend()
        self.onend = nil
    end
end

function TerrainInfoBox:Show(b)
    
    if self.onshow ~= nil then
        self.onshow(b, false)
    end
    if b then
        self.gameObject:SetActive(b)
        self.bgTr.localPosition = self.toPos
        self.bgTr:DOLocalMove(self.initPos, 0.3, true)
    else
        self.bgTr.localPosition = self.initPos
        self.bgTr:DOLocalMove(self.toPos, 0.3, true):OnComplete(
            funcToTweenAction(
                function()
                    self.gameObject:SetActive(b)
                end
            )
        )
        if self.coroutine~= nil then
            coroutine.stop(self.coroutine)
            self.coroutine=nil;
        end
    end
end

function TerrainInfoBox:destruct()
    self.onshow = nil
    self.battleScene = nil
    self.onend = nil
end

return TerrainInfoBox
