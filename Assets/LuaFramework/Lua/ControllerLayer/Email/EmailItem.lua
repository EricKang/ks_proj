local EmailItem = {
}

EmailItem.__index = EmailItem;


function EmailItem:Init() 
    self.title =Util.FindChild(self.transform ,"title"):GetComponent("Text")
    self.time =Util.FindChild(self.transform ,"time"):GetComponent("Text")
    self.lefttime =Util.FindChild(self.transform ,"lefttime"):GetComponent("Text")
    self.go_select = Util.FindChild(self.transform ,"select").gameObject
    self.go_new = Util.FindChild(self.transform ,"new").gameObject
    self.goFrom = Util.FindChild(self.transform ,"from").gameObject

    self.getGo= Util.FindChild(self.transform ,"get").gameObject
    self.id=0;
    self.rewards=nil;
    self.status=0;
    self.content="0";
    self.timeHour="";
    if isENChannel() then  
        self.title.fontSize = 30
    end

    self.btn_get= self.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(function (_jb)
        self:OnClick()
    end);
end

function EmailItem:SetItem(Transform, data, onClick)
    local self = {}; 
    setmetatable(self, EmailItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;

    self:Init();
    self:refreshMe(data)
    
    --status 0.未查看 1.已经查看 2.已领取
    --rewards
    --title
    --content
    --createtime

    --logError("self.status:"..data.status)
    

    return self; 
end

function EmailItem:refreshMe(data)
    self.data = data
    self.id=data.id;
    self.title.text = data.title;
    self.rewards=data.rewards;
    self.status=data.status;
    self.content=data.content;
    self.time.text=getDateTimeStampPoint(data.createtime);
    self.timeHour=getDateTimeStampTimeHour(data.createtime);

    local leftday=data.expire_day;

    if leftday==nil or leftday == 0 then
        self.lefttime.text = ""
    else
        local SeverTime = GBIns:GetServerTime( )
        local nextTime = data.createtime+leftday*86400;
        --最近的下一个刷新时间
        self.LeftTime = nextTime - SeverTime
        local ts =1;
        if self.LeftTime > 0 then
            ts =math.floor(self.LeftTime/86400);  
        end
        self.lefttime.text = string.format( GetUITransTex(10554),ts);
    end

    if self.status==0 or (self.status==1 and self.rewards~=nil) then
        self.goFrom:SetActive(false)
        self.go_new:SetActive(true); 
    else
        self.goFrom:SetActive(true)
        self.go_new:SetActive(false);
    end

    self.getGo:SetActive(self.status==2)

    self:MakeSelected(false);
end


function EmailItem:OnClick()
    self.onClick(self);
end

function EmailItem:MakeSelected(_bool)
    self.go_select:SetActive(_bool);
end

return EmailItem