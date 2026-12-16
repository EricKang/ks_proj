local OperateCancel = {}

OperateCancel.__index = OperateCancel

function OperateCancel:New(tr, onclick, uiCam)
    local self = {}
    setmetatable(self, OperateCancel)

    self.transform = tr
    self.gameObject = tr.gameObject
    self.uiCam = uiCam
    self.org_posx = self.transform.localPosition.x
    self.img1 = tr:Find("img1").gameObject
    self.img2 = tr:Find("img2").gameObject
    self.img3 = tr:Find("img3").gameObject
    self.fromPos = Vector2(9 ,0)
    -- luaIdePrintWarn("worldpos is x:" .. worldPos.x .. " y:" .. worldPos.y .. " z:" .. worldPos.z)
    -- luaIdePrintWarn("transpos is x:" .. img3pos.x .. " y:" .. img3pos.y .. " z:" .. img3pos.z)

    local btn = tr:GetComponent("JButton")
    btn:SetOnClickLuaCallback(
        function()
            onclick()
        end
    )

    return self
end

function OperateCancel:SetActive(b)
    -- self.gameObject:SetActive(b)

    self.isIn = false

    local transform = self.transform
    local aimPos = self.transform.localPosition
    if self.tw ~= nil then
        self.tw:Kill()
        self.tw = nil
    end
    --UnityEngine.Debug.Log("self.org_posx:"..self.org_posx);
    if b then
        aimPos.x = self.org_posx
        self.transform.localPosition = Vector3( self.org_posx + (740 - 543 ), aimPos.y, aimPos.z)
    else
        aimPos.x = self.org_posx + (740 - 543 )
        self.transform.localPosition = Vector3( self.org_posx, aimPos.y, aimPos.z)
    end
    
    self.tw = transform:DOLocalMove(aimPos, 0.3):OnComplete(
        funcToTweenAction(
            function()
                self.gameObject:SetActive(b)
                self.tw = nil
            end
        )
    )
end

function OperateCancel:SetState(isin, dragPos)
    self.img1:SetActive(not isin)
    self.img2:SetActive(isin)
    self.img3:SetActive(isin)
    self.isIn = isin
    if isin then
        local toPos = self.uiCam:ScreenToWorldPoint(dragPos)
        local difx = toPos.x - self.fromPos.x
        local dify = toPos.y - self.fromPos.y
        local tan = dify / difx
        local angle = math.atan(tan) * 57.29578
        
        if angle > 90 then
            angle = 90
        elseif angle < -90 then
            angle = -90
        end

        self.img3.transform.eulerAngles = Vector3(0, 0, angle)
    else
    end
end

return OperateCancel
