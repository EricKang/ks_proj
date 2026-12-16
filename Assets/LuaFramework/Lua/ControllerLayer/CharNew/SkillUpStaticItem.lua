local SkillUpStaticItem = {
}

SkillUpStaticItem.__index = SkillUpStaticItem;
local GBLua = import("Entity.GBLua")
local UnitJoConfig = require "Config.UnitConfig"
local ItemDic = require "Config.ItemDic"
local SkillDic=require("Config.SkillConfig")
function SkillUpStaticItem:New(go,onLvUp,onShow)
    local self = {}; 
    setmetatable(self, SkillUpStaticItem); 

    self.onShow=onShow;
    self.OnLvUp=onLvUp;
    self.gameObject = go;
    self.transform = self.gameObject.transform;


    local tr=self.transform;


	self.IsHaveEnoughLv = false;
    self.SkillLv=1;
    self.State=0;
    self.SkillID=0;

    self.cant = self.transform:Find("cant").gameObject;
    self.cant:SetActive(false);
    self.tex_check = self.transform:Find("cant/tex"):GetComponent("Text");
    self.tex_check2 = self.transform:Find("not/tex"):GetComponent("Text");

    self._not = self.transform:Find("not").gameObject;
    self._not:SetActive(false);
    
    self.icon = self.transform:Find("sure/icon"):GetComponent("Image");
    self.icon2 = self.transform:Find("not/icon"):GetComponent("Image");
    self.ready = self.transform:Find("sure").gameObject;

    if self.transform:Find("cant/lock")~= nil then
        self.lock = self.transform:Find("cant/lock").gameObject;
    end

    self.cant:GetComponent("CanvasGroup").alpha = 0;
    self._not:GetComponent("CanvasGroup").alpha = 0;
    self.ready:GetComponent("CanvasGroup").alpha = 0;

    self.transform:GetComponent("JButton"):SetOnLongPressDownLuaCallback(handler(self, self.OnLongPressDown))
    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.OnClick))

    self.poptext="";

    return self;
end


function SkillUpStaticItem:OnClick()

    if self.State<2 then
        if self.poptext~= "" then
            if not self.IsHaveEnoughLv then
                PopBox:ShowPopTex(self.poptext);
            elseif self.State == 0 then
                PopBox:ShowPopTex(self.poptext);
            else
                self.onShow();
                --PopBox:ShowPopTex(GetUITransTex(10852));
            end
        end
    end

end

function SkillUpStaticItem:OnLongPressDown()


    if self.suJO then
        local sid = self.suJO.skill1
        SkillInfoBox:Show(self.hero.hid, sid)
    end

end

function SkillUpStaticItem:OnBtnClick()


    

    if self.State == 1 then
    

        if not self.IsHaveEnoughLv then
            PopBox:ShowPopTex(self.poptext);
            return;
        end

        self.OnLvUp();



    end
    

end

function SkillUpStaticItem:SetLockState(s)

    

    --解锁等级
    local heroId=self.hero.hid;
    local hJo=UnitJoConfig.instance():getCfgWithId(heroId);
    local lv1 = self.hero.lv;
    local lv2 = self.suJO.unlock_lv;

    self.State = s;
    --未解锁
    if self.State==0 then
    
        self.cant:SetActive(true);
        self.cant.transform:SetAsLastSibling();
        self.cant:GetComponent("CanvasGroup").alpha = 1;
        self._not:GetComponent("CanvasGroup").alpha = 0;
        self.ready:GetComponent("CanvasGroup").alpha = 0;
        self.ready:SetActive(false);        

        if lv1 < lv2 then
            if self.lock~= nil then
                self.lock:SetActive(false);
            end
            self.tex_check.text =string.format( GetUITransTex(10460),tostring(lv2));
            self.IsHaveEnoughLv = false;
        
            self.poptext= self.tex_check.text;
        else
        
            if self.suJO.unlock_id==1 then
                self.tex_check.text = GetUITransTex(10851);
                if self.lock~= nil then
                    self.lock:SetActive(false);
                end
            else
                self.tex_check.text ="";
                if self.lock~= nil then
                    self.lock:SetActive(true);
                end
            end
            

            self.poptext=GetUITransTex(10461);

            self.IsHaveEnoughLv = true;
        end
    end
    --待解锁
    if self.State == 1 then
    
        self._not:SetActive(true);
        self._not.transform:SetAsLastSibling();
        self.cant:GetComponent("CanvasGroup").alpha = 0;
        self._not:GetComponent("CanvasGroup").alpha = 1;
        self.ready:GetComponent("CanvasGroup").alpha = 0;
        self.ready:SetActive(false);  

        if lv1 < lv2 then
            self.tex_check.text =string.format( GetUITransTex(10460),tostring(lv2));
            self.IsHaveEnoughLv = false;   

            self.poptext= self.tex_check.text;
        else

            if self.suJO.unlock_id==1 then
                self.tex_check.text = GetUITransTex(10851);
            else
                self.tex_check.text ="";
            end
        
            self.poptext=GetUITransTex(10461);

            self.IsHaveEnoughLv = true;
        end
    end
    --已解锁
    if self.State == 2 then
    
        self.ready:SetActive(true);
        self.ready.transform:SetAsLastSibling();
        self.cant:GetComponent("CanvasGroup").alpha = 0;
        self._not:GetComponent("CanvasGroup").alpha = 0;
        self.ready:GetComponent("CanvasGroup").alpha = 1;
        
        if lv1 < lv2 then
        
            self.tex_check.text =string.format( GetUITransTex(10460),tostring(lv2));
            self.IsHaveEnoughLv = false;

            self.poptext= self.tex_check.text;
        
        else
        
            if self.suJO.unlock_id==1 then
                self.tex_check.text = GetUITransTex(10851);
            else
                self.tex_check.text ="";
            end
        
            self.poptext=GetUITransTex(10461);
            
            self.IsHaveEnoughLv = true;
        end
    end

    self.tex_check2.text=self.tex_check.text;
end

function SkillUpStaticItem:SetInfo( h , suJO)

    self.hero = h;

    local cost_Item =  suJO.UnlockItems;


    self.suJO=suJO;


    self.SJ = SkillDic.instance():getConfigWithId(suJO.skill1);
    if self.SJ then
        self.icon.sprite =  DD.SkillAtlas[self.SJ.icon];
        self.icon2.sprite =  DD.SkillAtlas[self.SJ.icon];
    end
end



return SkillUpStaticItem