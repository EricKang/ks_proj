local BulletinTag = {
}

BulletinTag.__index = BulletinTag;


function BulletinTag:New(go,onclick)
    local self = {}; 
    setmetatable(self, BulletinTag); 



    self.gameObject = go;
    self.transform = self.gameObject.transform;


    local tr=self.transform;



    self.go_select = self.transform:Find("select").gameObject;
    self.go_notSelect = self.transform:Find("bg").gameObject;

    self.tab_type = self.go_select.transform:Find("typet"):GetComponent("Text")
    self.tab_head = self.go_select.transform:Find("t1"):GetComponent("Text")
    self.tab_subhead = self.go_select.transform:Find("t2"):GetComponent("Text")
    self.tab_img = self.go_select.transform:Find("typeimg"):GetComponent("Image")
    self.tab_head2 = self.go_notSelect.transform:Find("t1"):GetComponent("Text")
    self.tab_subhead2 = self.go_notSelect.transform:Find("t2"):GetComponent("Text")
    self.tab_type2 = self.go_notSelect.transform:Find("typet"):GetComponent("Text")
    self.tab_img2 = self.go_notSelect.transform:Find("typeimg"):GetComponent("Image")


    self:MakeSelected(false);


    self.selfBtn=self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        onclick(self)
    end);


    return self;
end

--设置
function BulletinTag:MakeSelected(b)
    self.go_select:SetActive(b);
    self.go_notSelect:SetActive(not b);
end

--设置
function BulletinTag:SetKaifuTonggaoInfo(tgJO)
    self.KaifuTgJO=tgJO;

    self.tab_head.text = "";
    self.tab_head2.text = "";
    self.tab_subhead.text = tgJO.tag;
    self.tab_subhead2.text = tgJO.tag;

    --[[
    tab_img.sprite = GB.Atlas["tg" + tgJO.Type];
    tab_img2.sprite = GB.Atlas["tg" + tgJO.Type];
    if (tgJO.Type == 1)
    {
        tab_type.text = "公告";
        tab_type2.text = "公告";
    }
    if (tgJO.Type == 2)
    {
        tab_type.text = "活动";
        tab_type2.text = "活动";
    }
    if (tgJO.Type == 3)
    {
        tab_type.text = "补给";
        tab_type2.text = "补给";
    }
    ]]

end




return BulletinTag