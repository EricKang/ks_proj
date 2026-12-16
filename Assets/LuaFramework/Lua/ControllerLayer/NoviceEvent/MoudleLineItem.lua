local MoudleLineItem = {
}

MoudleLineItem.__index = MoudleLineItem;



function MoudleLineItem:New(go)
    local self = {}; 
    setmetatable(self, MoudleLineItem); 
    self.transform =  go.transform;
    self.gameObject = go;

    self.img_line = self.transform:Find("img"):GetComponent("Image");
    self.tex_num = self.transform:Find("t"):GetComponent("Text");
    self.img_bg = self.transform:Find("bg"):GetComponent("Image");
    self.gameObject:SetActive(true);

    return self; 
end

function MoudleLineItem:SetExp(exp)
    self.tex_num.text = exp;
end
function MoudleLineItem:SetNoviceLineColor(type)
    if (type == 0) then
    
        self.img_line.gameObject:SetActive(true);
        self.img_bg.color =  Color(1, 1, 1, 1);
        self.tex_num.color =  Color(0, 0, 0, 1);
    
    else
    
        self.img_line.gameObject:SetActive(false);
        self.img_bg.color =  Color(55/255, 55/255, 55/255, 1);
        self.tex_num.color =  Color(105/255, 105/255, 105/255, 1);
    end
end


return MoudleLineItem