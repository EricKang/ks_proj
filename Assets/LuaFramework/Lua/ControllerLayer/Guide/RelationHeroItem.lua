local RelationHeroItem = {
}

RelationHeroItem.__index = RelationHeroItem;


function RelationHeroItem:New(go)
    local self = {}; 
    setmetatable(self, RelationHeroItem); 

    self.gameObject = go;
    self.transform = self.gameObject.transform;


    local tr=self.transform;

    self.go_content = tr:Find("content").gameObject;
    self.go_content:SetActive(false);
    self.go_select = tr:Find("content/select").gameObject;
    self.go_select:SetActive(false);
    self.white = tr:Find("content/white").gameObject;
    self.white:SetActive(false);
    self.go_null = tr:Find("null").gameObject;
    self.go_null:SetActive(false);

  
    self.IsOpen=false;
    if tr:Find("content/select1") then
        self.go_select1 = tr:Find("content/select1").gameObject
    end

    self.icon = tr:Find("content/img"):GetComponent("Image");

    return self;
end


function RelationHeroItem:SetHeroItem( hjo)


    local spID="s_"..tostring(hjo.sid);
    if DD.HeroAtlas:ContainsKey(spID) then
        self.icon.sprite = DD.HeroAtlas:get_Item(spID);
    else
        self.icon.sprite = nil;
    end

    self.go_content:SetActive(true);
    self.white:SetActive(true);
    if self.go_select1~=nil then
        self.go_select1:SetActive(true)
    end
    self.go_select:SetActive(false);
    local hero = GBIns:getHeroWithHeroId(hjo.sid);
    if hero then
        self.white:SetActive(false);
        self.go_select:SetActive(true);
        if self.go_select1 ~=nil then
            self.go_select1:SetActive(false)
        end
        self.IsOpen=true;
    end
    
end

function RelationHeroItem:MakeSelect(b)
    self.go_select:SetActive(b);
  
    --self.go_null:SetActive(not(b));

    
    
end

function RelationHeroItem:SetNull()
    self.go_content:SetActive(false);
    self.go_select:SetActive(false);
    self.white:SetActive(false);
    --self.go_null:SetActive(true);
   
    
    
end

return RelationHeroItem