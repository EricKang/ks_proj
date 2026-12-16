local BathSkinItem = {
}

BathSkinItem.__index = BathSkinItem;


function BathSkinItem:New(go,onClick,data)
    local self = {}; 
    setmetatable(self, BathSkinItem); 

    self.gameObject = go;
    self.transform = self.gameObject.transform;


    local tr=self.transform;

    self.Data=data;

    self.onClick=onClick;
    self.click=tr:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        onClick(self)
    end);

    self.itemId=self.Data.item_id;

    self.img=tr:Find("img"):GetComponent("Image");
    self.name=tr:Find("name"):GetComponent("Text");

    self.go_Select=tr:Find("select").gameObject;
    self.go_Get=tr:Find("get").gameObject;
    self.go_Lock=tr:Find("lock").gameObject;

    self.img.sprite=DD.HeroAtlas:get_Item("bskin"..data.id);
    self.name.text=data.name;

    self.isLock=false;

    return self;
end

--检查状态
function BathSkinItem:CheckState(skinNowId)
    local id=self.Data.id;
    self.go_Get:SetActive(true);
    self.go_Lock:SetActive(false);

    if skinNowId==id then
        self.go_Get:SetActive(true);
        self.go_Lock:SetActive(false);
        self.isLock=false;
        self.onClick(self)
    else
        self.go_Get:SetActive(false);

        --判断是否解锁
        if id==2001 then
            --默认皮肤自动解锁
            self.isLock=false;
            self.go_Lock:SetActive(false);
        else
            self.isLock=(GBIns:getItemCountById(self.Data.item_id)==0);
            self.go_Lock:SetActive(self.isLock)
        end

    end

end

--选中
function BathSkinItem:MakeSelect(b)
    self.go_Select:SetActive(b);
end


return BathSkinItem