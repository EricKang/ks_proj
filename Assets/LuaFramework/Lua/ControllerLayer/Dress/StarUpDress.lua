local StarUpDress = {
    DInfo = nil,
}


StarUpDress.__index = StarUpDress

local DressConfig = import("Config.DressConfig");

function StarUpDress:New(tr,showDressClick) 
    local self = {};    
    setmetatable(self, StarUpDress);

    self.transform = tr;
    self.gameObject = tr.gameObject;
    self.ShowDressClick=showDressClick;

    local btn = tr:GetComponent("JButton");
    btn:SetOnClickLuaCallback(handler(self, self.OnSelectClick2))

    local tr_co = tr:Find("content");

    self.go_content = tr_co.gameObject;

    self.go_null = self.transform:Find("null").gameObject;

    self.tx_name = tr_co:Find("name"):GetComponent("Text");
    self.img_icon = tr_co:Find("mask/img"):GetComponent("Image");
    self.img_rarity = tr:Find("rarity"):GetComponent("Image");

    self.go_raritys = {}
    for i = 3,6 do
        local rarity = tr:Find(string.format("null/rarity%d", i)).gameObject;
        table.insert( self.go_raritys, rarity);
        rarity:SetActive(false);
    end


    self.img_stars = {}
    for i = 0,5 do
        local star = tr:Find(string.format("rate/star (%d)", i)):GetComponent("Image");
        table.insert( self.img_stars, star);
        star.gameObject:SetActive(false);
    end

    self.go_content:SetActive(false);
    self.go_null:SetActive(false);
    return self;
end

function StarUpDress:GetTotalExp( )
    return 0;
end

function StarUpDress:SetDress(di)
    self.DInfo = di;

    self.go_content:SetActive(true);

    local dJo = DressConfig.instance():getDressById(di.did);
    local spID = string.format("%d_min", di.did);

    if DD.HeroAtlas[spID] ~= nil then
        self.img_icon.sprite = DD.HeroAtlas[spID]
    else
        self.img_icon.sprite = nil;
    end

    self.tx_name.text = dJo.name;

    for i,v in ipairs(self.img_stars) do
        v.sprite = DD.Atlas["star1"];
    end

    for i = 1, di.star do
        self.img_stars[i].sprite = DD.Atlas["star2"];
    end




    if dJo.rarity == 3 then
        self.img_rarity.sprite = DD.Atlas['rrare1'];
    elseif dJo.rarity == 4 then
        self.img_rarity.sprite = DD.Atlas['rrare2'];
    elseif dJo.rarity == 5 then
        self.img_rarity.sprite = DD.Atlas['rrare3'];
    elseif dJo.rarity == 6 then
        self.img_rarity.sprite = DD.Atlas['rrare4'];
    end


    self.go_null:SetActive(false);
end

function StarUpDress:SetNull(di)
    if di then
        for i,v in ipairs(self.img_stars) do
            v.sprite = DD.Atlas["star1"];
        end

        for i = 1, di.star do
            self.img_stars[i].sprite = DD.Atlas["star2"];
        end

        local dJo = DressConfig.instance():getDressById(di.did);

        for i = 1,#self.go_raritys do
            self.go_raritys[i]:SetActive(false);
        end

        if dJo.rarity == 3 then
            self.img_rarity.sprite = DD.Atlas['rrare1'];
        elseif dJo.rarity == 4 then
            self.img_rarity.sprite = DD.Atlas['rrare2'];
        elseif dJo.rarity == 5 then
            self.img_rarity.sprite = DD.Atlas['rrare3'];
        elseif dJo.rarity == 6 then
            self.img_rarity.sprite = DD.Atlas['rrare4'];
        end

        self.go_raritys[dJo.rarity-2]:SetActive(true);
    end

    self.DInfo = nil;
    self.go_content:SetActive(false);
    self.go_null:SetActive(true);
    for i,v in ipairs(self.img_stars) do
        v.sprite = DD.Atlas["star1"];
    end
end

function StarUpDress:OnSelectClick2( )
    -- print("show dress select layer");
    -- DressSelectController.instance():Show();
    self.ShowDressClick();
end

function StarUpDress:IsHaveItem( )
    return self.go_content.activeSelf;
end

return StarUpDress