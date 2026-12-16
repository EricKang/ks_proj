local AsyncUI = require("Utils.AsyncUI")
local NewEnemyWarning = {}

NewEnemyWarning.__index = NewEnemyWarning

local LuaResManager = require("Utils.LuaResManager")
local UnitConfig = import("Config.UnitConfig")

function NewEnemyWarning:New(parent, npcId, onEnd, onShow, onloadcomplete)
    local self = {}
    setmetatable(self, NewEnemyWarning)
    self.parent = parent
    self.npcId = npcId
    self.onEnd = onEnd
    self.onShow = onShow
    self._uiClass = NewEnemyWarning
    return AsyncUI.begin(self, "Scenes.BattleScene.BattleSceneView.NewEnemyWarning", AsyncUI.pack(parent, npcId, onEnd, onShow), onloadcomplete)
end

function NewEnemyWarning:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/NewEnemyBox"
    }, oncomplete)
end

function NewEnemyWarning:afterpreload(parent, npcId, onEnd, onShow)



    self.onEnd = onEnd
    self.onShow = onShow

    LuaResManager:loadRes(
        "TwoStage",
        "NewEnemyBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parent)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
        end, true, false)
    )

    self.transform:Find("white"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onCloseClick))

    local bgTr = self.transform:Find("bg")
    self.bgTr = bgTr
    self.initPos = self.bgTr.localPosition
    self.toPos = Vector3(self.initPos.x - 300, self.initPos.y, self.initPos.z)
    self.name = bgTr:Find("name"):GetComponent("Text")
    self.desc = bgTr:Find("desc"):GetComponent("Text")
    self.icon = bgTr:Find("img"):GetComponent("Image")

    local npcJo = UnitConfig.instance():getCfgWithId(npcId)
    if npcJo then
        self.name.text = npcJo.name
        self.desc.text = npcJo.npc_desc
        local headImg = "min_" .. tostring(npcJo.sid)
        self.icon.sprite = DD.HeroAtlas[headImg]
        self.skillItem = bgTr:Find("item").gameObject
        self.skillItem:SetActive(false)

        local listTr = bgTr:Find("skillScroll/Mask/List")
        local skillInfos = npcJo.warning_txt
        local arr = string.split(skillInfos or "", "|")
        for k, v in pairs(arr) do
            local item = newObject(self.skillItem)
            item:SetActive(true)
            item.transform:SetParent(listTr)
            item.transform.localScale = Vector3.one
            item:GetComponent("Text").text = v
        end
    end

    self:Show(true)

    return self

end

function NewEnemyWarning:Show(b)
    self.gameObject:SetActive(b)
    if b then
        self.bgTr.localPosition = self.toPos
        self.bgTr:DOLocalMove(self.initPos, 0.3, true)
        DD:AddBackBtn(handler(self, self.onCloseClick))
    else
        DD:DelOneBackBtn()
    end
    if self.onShow ~= nil then
        self.onShow(b, false)
    end
end

function NewEnemyWarning:onCloseClick()
    self.bgTr:DOLocalMove(self.toPos, 0.3, true):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self:Show(false)
                destroy(self.gameObject)
                if self.onEnd ~= nil then
                    self.onEnd()
                    self.onEnd = nil
                end
            end, true, false)
        )
    )
end


AsyncUI.install(NewEnemyWarning, "Scenes.BattleScene.BattleSceneView.NewEnemyWarning", 5, true)
return NewEnemyWarning
