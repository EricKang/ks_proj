local InquiryItem = {
}

InquiryItem.__index = InquiryItem;


local InquirySubItem = import (".InquirySubItem");

function InquiryItem:New(go,onSubSelected,index,onOpen)
    local self = {}; 
    setmetatable(self, InquiryItem); 

    self.gameObject = go;
    self.transform = self.gameObject.transform;
    local tr=self.transform;

    self.go_main=tr:Find("main").gameObject;
    self.go_close=tr:Find("close").gameObject;
    self.go_sub=tr:Find("sub").gameObject;
    self.go_sub:SetActive(false);

    self.subs={};

    self.Limit=tr:Find("close/name"):GetComponent("Text");
    self.chaptName=tr:Find("main/name"):GetComponent("Text");

    self.onSubSelected=onSubSelected;
    self.onOpen=onOpen;
    self.isOpen=false;

    -- self.imgBg=self.transform:GetComponent("Image");

    self.completedGo = self.transform:Find("main/complete").gameObject
    self.completedGo:SetActive(false)


    self.arrow=tr:Find("main/arrow");
    self.selectedIndex=index;

    --返回
    local openBtn = tr:Find("main"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:onOpenBtnClick()
    end);

    return self;
end


function InquiryItem:SetItem(chaptName,startTime)
    local serverTime = GBIns:GetServerTime()
    self.IsOpen = serverTime > startTime

    if self.IsOpen then
        self.Limit.text="";
        self.go_main:SetActive(true);
        self.go_close:SetActive(false);
    else
        local left = startTime - serverTime
        self.Limit.text = getTimeCommonStr(left)
        self.go_main:SetActive(false);
        self.go_close:SetActive(true);
    end

    self.chaptName.text=chaptName;
    self:SetOpen( false);
end

function InquiryItem:SetCompleted(b)
    self.completedGo:SetActive(b)
end

function InquiryItem:AddStage(stage)
    
    local _go = newObject(self.go_sub);
    _go:SetActive(true);
    _go.transform:SetParent(self.go_sub.transform.parent);
    _go.transform.localPosition=Vector3(0,0,0)
    _go.transform.localScale=Vector3(1,1,1)
    local isi=InquirySubItem:New(_go,self.onSubSelected)
    isi:SetItem(stage);
    table.insert( self.subs,isi)
    self:SetOpen( false);
    
end

function InquiryItem:SetOpen( b)
    self.isOpen=b;
    -- self.imgBg.enabled=b;

    if b then
        self.arrow.localEulerAngles=Vector3(0,0,180);

        self.onOpen(self.selectedIndex);
    else
        self.arrow.localEulerAngles=Vector3(0,0,0);
    end

    for i=1,#self.subs do
        self.subs[i].gameObject:SetActive(b);
    end
end

function InquiryItem:onOpenBtnClick(b)
    if #self.subs ==0 then

        PopBox:ShowPopID(20184);
        return;
    end

    self.isOpen=not self.isOpen;
    self:SetOpen( self.isOpen);
end


function InquiryItem:ClearAllSelect()
    for i=1,#self.subs do
        self.subs[i]:MakeSelected(false);
    end
end

return InquiryItem