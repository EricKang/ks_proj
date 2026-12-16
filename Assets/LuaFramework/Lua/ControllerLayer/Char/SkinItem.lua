local SkinItem = {
}

SkinItem.__index = SkinItem;

local UnitDic = require "Config.UnitConfig"

function SkinItem:New(go,skinUI)
    local self = {}; 
    setmetatable(self, SkinItem); 

    self.SkinUI=skinUI;

    self.gameObject = go;
    self.transform = self.gameObject.transform;


    local tr=self.transform;

    self.SkinId=0;
    self.Type=0;
    self.itemId=0;


    self.go_content = self.transform:Find("content").gameObject;
    self.go_use= self.transform:Find("content/use").gameObject;
    self.go_notuse = self.transform:Find("content/notuse").gameObject;
    self.go_lock = self.transform:Find("content/lock").gameObject;

    self.go_select = self.transform:Find("select").gameObject;
    self.go_select:SetActive(false);

    self.go_null = self.transform:Find("null").gameObject;

    self.name1 = self.transform:Find("content/name"):GetComponent("Text");
    self.name2 = self.transform:Find("content/name2"):GetComponent("Text");


    if isENChannel() then
        self.go_name1 = self.transform:Find("content/name").gameObject
        self.go_name2 = self.transform:Find("content/name2").gameObject
        self.rect_name1 = self.transform:Find("content/name"):GetComponent("RectTransform");
        self.rect_name2 = self.transform:Find("content/name2"):GetComponent("RectTransform");
        self.rect_name1.sizeDelta = Vector2(138.7,166.9)
        self.rect_name2.sizeDelta = Vector2(138.7,166.9)
        self.go_name1.transform.localPosition = Vector3(self.go_name1.transform.localPosition.x+14.5,self.go_name1.transform.localPosition.y,self.go_name1.transform.localPosition.z)
        self.go_name2.transform.localPosition = Vector3(self.go_name2.transform.localPosition.x+14.5,self.go_name2.transform.localPosition.y,self.go_name2.transform.localPosition.z)
       -- self.name1 =Util.VerticalWrapMode(self.name1,2)
         --UnityEngine.VerticalWrapMode.Overflow


    end

    self.img_char = self.transform:Find("content/mask/char"):GetComponent("Image");

    self:SetItem(nil);

    self.btnClick=self.transform:Find("content"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:OnSelectClick()
    end);



    return self;
end

function SkinItem:OnSelectClick()
    if self.SkinId == 0 then
        return;
    end
    self.SkinUI:HideAllSelect();
    self:MakeSelect(true); 
end

function SkinItem:SetItem(sjo)

    if sjo==nil then
    
        self.SkinId = 0;
        self.go_content:SetActive(false);
        self.go_null:SetActive(true);
    
    else
    
        self.SkinId = sjo.id;
        self.go_content:SetActive(true);
        self.go_null:SetActive(false);

        local str_name=sjo.name;
        str_name= string.gsub(str_name,"%(","︵")   
        str_name= string.gsub(str_name,"%)","︶")   

        self.name1.text = str_name;
        self.name2.text = str_name;
        --图片

        local skin = "";
        if self.SkinId > 1 then
            skin = "_" .. self.SkinId;
        end
        loadSprite(self.img_char, "herolist_mid_" .. sjo.hero_id .. skin, "mid_" .. sjo.hero_id .. skin,"HeroList", function(image, sprite)
            image:SetNativeSize()
        end)
    end
end

function SkinItem:SetDefault(jid)
    self.go_content:SetActive(true);
    self.go_null:SetActive(false);
    self.SkinId = 1;
    self.itemId=0;

    local HeroJo =UnitDic.instance():getCfgWithId(jid);
    self.name1.text = GetUITransTex(10521);
    self.name2.text = GetUITransTex(10521);

    --图片
    local skin = "";
    loadSprite(self.img_char, "herolist_mid_" .. jid .. skin, "mid_" .. jid .. skin,"HeroList", function(image, sprite)
        image:SetNativeSize()
    end)

end

function SkinItem:SetType(type)

    self.Type = type;
    self.go_lock:SetActive(false);
    self.go_notuse:SetActive(false);
    self.go_use:SetActive(false);
    if type == 0 then
        self.img_char.color=Color(0,0,0);
        self.go_lock:SetActive(true);
    end
    if type == 1 then
        self.img_char.color=Color(1,1,1);
        self.go_notuse:SetActive(true);
    end
    if type == 2 then
        self.img_char.color=Color(1,1,1);
        self.go_use:SetActive(true);
    end
end


function SkinItem:MakeSelect(b)
    if b then
        if self.SkinId == 1 then
            self.SkinUI:ChangeSkin(0);
        else
            if self.Type==0 then
                PopBox:ShowPopID(20186);
                do return; end
            else
                self.SkinUI:ChangeSkin(self.SkinId);
            end
        end
    end
    
    self.go_select:SetActive(b);
    
end


return SkinItem