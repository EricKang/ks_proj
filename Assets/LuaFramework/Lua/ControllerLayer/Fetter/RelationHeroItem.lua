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
    if tr:Find("null") then
        self.go_null = tr:Find("null").gameObject;
        self.go_null:SetActive(false);
    end
    self.IsOpen=false;
  

    self.icon = tr:Find("content/img"):GetComponent("Image");

    return self;
end


function RelationHeroItem:SetHeroItem(hjo)
    local hero = GBIns:getHeroWithHeroId(hjo.sid);

    local spID="s_"..tostring(hjo.sid)
    if hero and hero.skin>0 then
         spID="s_"..tostring(hjo.sid).."_"..hero.skin;
      
    end

    if DD.HeroAtlas:ContainsKey(spID) then
        self.icon.sprite = DD.HeroAtlas:get_Item(spID);
    else
        self.icon.sprite = nil;
    end

    self.go_content:SetActive(true);
    self.white:SetActive(true);
    self.go_select:SetActive(true);
 
  
    if hero then
        self.white:SetActive(false);
        self.go_select:SetActive(true);
        self.IsOpen=true;
    end
    
end




function RelationHeroItem:MakeSelect(b)
    self.go_select:SetActive(b);
    if self.go_null~=nil then
        self.go_null:SetActive(not(b));
    end

    
end

function RelationHeroItem:setInTeam(b)
    self.go_select:SetActive(b)
end

function RelationHeroItem:SetNull()
    self.go_content:SetActive(false);
    self.go_select:SetActive(false);
    self.white:SetActive(false);
    if self.go_null~=nil then
        self.go_null:SetActive(true);
    end
   
    
end

return RelationHeroItem