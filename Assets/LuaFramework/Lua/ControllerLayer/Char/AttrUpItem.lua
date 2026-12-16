local AttrUpItem = {}

AttrUpItem.__index = AttrUpItem

function AttrUpItem:New(tr)
    local self = {}
    setmetatable(self, AttrUpItem)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.num = tr:Find("num"):GetComponent("Text")
    self.upGo = tr:Find("up").gameObject
    self.upNum = tr:Find("up/upNum"):GetComponent("Text")

    if self.transform:Find("lv_up_n") ~= nil then
        self.upEffect = self.transform:Find("lv_up_n").gameObject
        self.upEffect:SetActive(false)
    end

    self.numOrgPos = self.num.transform.localPosition
    return self
end

function AttrUpItem:setAttr(val1, val2, doTweenTime)
    self.num.transform.localPosition = self.numOrgPos
    self.upGo:SetActive(true)
    if doTweenTime ~= nil then
        if self.dt1 ~= nil then
            self.dt1:Kill()
        end
        if self.dt2 ~= nil then
            self.dt2:Kill()
        end

        if self.upEffect then
            self.upEffect:SetActive(false)
            self.upEffect:SetActive(true)
            coroutine.start(function()
                coroutine.wait(2)
                self.upEffect:SetActive(false)
            end, self.transform)
        end

        self.dt1 = self.num:DOText(val1, doTweenTime)
        self.dt2 = self.upNum:DOText(val2, doTweenTime)
    else
        self.num.text = val1
        self.upNum.text = val2
    end
end

function AttrUpItem:setMax(val, changePos, doTweenTime)
    if changePos then
        self.num.transform.localPosition = self.upGo.transform.localPosition
    else
        self.num.transform.localPosition = self.numOrgPos
    end
    self.upGo:SetActive(false)

    if doTweenTime ~= nil then
        if self.dt3 ~= nil then
            self.dt1:Kill()
        end

        self.dt3 = self.num:DOText(val, doTweenTime)
    else
        self.num.text = val
    end
end

return AttrUpItem
