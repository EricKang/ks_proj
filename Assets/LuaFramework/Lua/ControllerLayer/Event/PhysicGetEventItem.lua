local PhysicGetEventItem = {}

PhysicGetEventItem.__index = PhysicGetEventItem

local ActiveConfig = import("Config.ActiveConfig")

--内部跳转
function PhysicGetEventItem:New(transform,onClick)
    local self = {}
    setmetatable(self, PhysicGetEventItem)

    self.gameObject = transform.gameObject
    self.transform = transform

    self.btn_get = self.transform:Find("btnGet"):GetComponent("JButton");
    self.btn_get:SetOnClickLuaCallback(function ()
        onClick();

    end);


    self.time= self.transform:Find("doing/time"):GetComponent("Text");
    self.slider= self.transform:Find("doing/slider"):GetComponent("Image");

    self.go_doing=self.transform:Find("doing").gameObject;
    self.go_done=self.transform:Find("down").gameObject;


    return self
end


function PhysicGetEventItem:UpdateTime()


    if self.Info==nil then
        return;
    end

    local finishTime=self.Info.finish_time;
    local serverTime=GBIns:GetServerTime();
    if serverTime>=finishTime then
        self.leftTime=0;
        self.btn_get.gameObject:SetActive(true);
        self.go_doing:SetActive(false);
        self.go_done:SetActive(true);
    else

        self.btn_get.gameObject:SetActive(false);
        self.go_doing:SetActive(true);
        self.go_done:SetActive(false);


        self.leftTime=finishTime -serverTime;

        if self.leftTime<0 then
            self.leftTime=0;
        end


        local rs = timestamp2Common(self.leftTime)
        self.time.text =formatNum(rs.hour) .. ":".. formatNum(rs.minute) .. ":" .. formatNum(rs.second)

        self.slider.fillAmount=1-self.leftTime/self.Info.left_time;

    end
end

function PhysicGetEventItem:RefeshInfo(info)
    self.Info=info;

    self:UpdateTime();
end


return PhysicGetEventItem
