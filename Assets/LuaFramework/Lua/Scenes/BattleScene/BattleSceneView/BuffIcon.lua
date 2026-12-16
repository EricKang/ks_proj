local BuffIcon = {
}
BuffIcon.__index = BuffIcon;

function BuffIcon:New(bs,_go, onClick)
	-- body
	local self = {}; 
    setmetatable(self, BuffIcon); 


    self.gameObject=_go;
    local tr=_go.transform;
    --self.tr = _go.transform;
    self.img=tr:Find("img"):GetComponent("Image");
    self.tex_ceng=tr:Find("turn"):GetComponent("Text");
    self.go_selected=tr:Find("select").gameObject;
    self.go_selected:SetActive(false);
    self.turn =0;
    self.buffId =0;

    self.battleScene=bs;

    self.onClick = onClick

    local _jbButton = tr:GetComponent("JButton")
    _jbButton:SetOnClickLuaCallback(handler(self, self.OnBuffClick))


    return self;
end

function BuffIcon:MakeSelected(b)
    self.go_selected:SetActive(b);
end

function BuffIcon:init()
    self.img=self.transform:Find("img"):GetComponent("Image");
    self.tex_ceng=self.transform:Find("turn"):GetComponent("Text");
    self.go_selected=self.transform:Find("select").gameObject;
    self.go_selected:SetActive(false);
    self.turn =0;
    self.buffId =0;
    
    local _jbButton =self.transform:GetComponent("JButton")
    _jbButton:SetOnClickLuaCallback(handler(self, self.OnBuffClick))

end

--SetBuff(cfg,t,ceng)
function BuffIcon:SetBuffInfo(Transfrom,buff,bs,onClick,onSelect)
    local self = {}; 
    setmetatable(self, BuffIcon); 

    self.transform =Transfrom
    self.gameObject = Transfrom.gameObject
    self.onClick = onClick
    self.battleScene = bs
    self.onSelect = onSelect
    self:init()
    self:MakeSelected(false);
    local cfg = buff.cfg
    self.turn = buff.count
    local ceng = buff.overlay
    --self.turn = t;
  

    if ceng > 0 then
    
        self.tex_ceng.gameObject:SetActive(true);
        local tt = ceng;
        self.tex_ceng.text =tostring(tt);
    
    else
    
        self.tex_ceng.gameObject:SetActive(false);
    end

    self.buffId = cfg.id;
    self.buffCfg = cfg

    self.img.gameObject:SetActive(true);
    if self.battleScene.SkillAtlas and self.battleScene.SkillAtlas:ContainsKey(cfg.icon) then
        self.img.sprite = self.battleScene.SkillAtlas:get_Item(cfg.icon);
    end
    return self;
end

function BuffIcon:SetBuff(cfg,t,ceng)
    self:MakeSelected(false);
 
    self.turn = t;
  

    if ceng > 0 then
    
        self.tex_ceng.gameObject:SetActive(true);
        local tt = ceng;
        self.tex_ceng.text =tostring(tt);
    
    else
    
        self.tex_ceng.gameObject:SetActive(false);
    end

    self.buffId = cfg.id;
    self.buffCfg = cfg

    self.img.gameObject:SetActive(true);
    if self.battleScene.SkillAtlas and self.battleScene.SkillAtlas:ContainsKey(cfg.icon) then
        self.img.sprite = self.battleScene.SkillAtlas:get_Item(cfg.icon);
    end

end

function BuffIcon:OnBuffClick()
    self.onClick(self.buffCfg, tostring(self.turn))
    --self:MakeSelected(true)
    self.onSelect(self)
end


return BuffIcon;