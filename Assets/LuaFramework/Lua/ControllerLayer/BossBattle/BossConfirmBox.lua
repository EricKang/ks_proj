local BossConfirmBox = {
}

BossConfirmBox.__index = BossConfirmBox;
function BossConfirmBox:New(go)
    local self = {}; 
    setmetatable(self, BossConfirmBox); 

    self.gameObject = go;
    self.transform = self.gameObject.transform;

    local tr=self.transform;

    self.transform:Find("cancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self.gameObject:SetActive(false);
    end);

    --剩余挑战次数
    self.info = self.transform:Find("t1"):GetComponent("Text")

    self.cost = self.transform:Find("cost"):GetComponent("Text")
    self.energy_icon = self.transform:Find("icon"):GetComponent("Image")
    self.energy_icon.sprite=DD.SkillAtlas:get_Item("BPpt");

    self.gameObject:SetActive(false);
    
    return self;
end


--设置
function BossConfirmBox:Show(b,info,onConfirm)
    self.gameObject:SetActive(b);
    if b then
        local str=GetUITransTex(11018)

        local typeStr= GetUITransTex(10988)
        if info.style==2 then
            typeStr=GetUITransTex(10989)
        elseif info.style==3 then
            typeStr=GetUITransTex(10990)
        end

        local lv=info.boss_lv;

        local dif=GetUITransTex(10982)
        if info.diff==2 then
            dif=GetUITransTex(10983)
        elseif info.diff==3 then
            dif=GetUITransTex(10984)
        end


        local name=info.boss_name;
        local per=math.ceil(info.boss_hp/info.boss_Maxhp*100).. "%";

        self.info.text=string.format(str,typeStr,lv,dif,name,per);

        self.cost.text="-"..info.cost_bp;

        self.transform:Find("confirmBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
            onConfirm();
        end);
    
    end
end


return BossConfirmBox