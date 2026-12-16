local GachaSearchItem = {
}

GachaSearchItem.__index = GachaSearchItem;

local User = require "Entity.User"

function GachaSearchItem:Init(Transform, _Tr_Map) 
    local self = {}; 
    setmetatable(self, GachaSearchItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.Tr_Map = _Tr_Map;

    self.tr_eff1 = Util.FindChild(self.transform,"GachaSearch_eff1").gameObject
    self.tr_eff2 = Util.FindChild(self.transform,"GachaSearch_eff2").gameObject
    self.tr_eff3 = Util.FindChild(self.transform,"GachaSearch_eff3").gameObject

    -- self.go_eff1_1 = Util.FindChild(self.tr_eff1,"1").gameObject;
    -- self.go_eff1_1:SetActive(false);
    -- self.go_eff1_2 = Util.FindChild(self.tr_eff1,"2").gameObject;
    -- self.go_eff1_2:SetActive(false);

    -- self.go_eff2_1 = Util.FindChild(self.tr_eff2,"2").gameObject;
    -- self.go_eff2_1:SetActive(false);
    -- self.go_eff2_2 = Util.FindChild(self.tr_eff2,"2").gameObject;
    -- self.go_eff2_2:SetActive(false);

    self.tiles = {}
    for i=1,8 do
        table.insert( self.tiles, Util.FindChild(self.transform,"bg".. i).gameObject)
    end

    self.anim_show = Util.FindChild(self.transform,"show"):GetComponent("Animator");

    self.go_ps2 = self.transform:Find("GameObject").gameObject;
    self.go_ps2:SetActive(false)
    return self; 
end

function GachaSearchItem:Hide()
    self.gameObject:SetActive(false);

    self.tr_eff1:SetActive(false);
    self.tr_eff2:SetActive(false);
    self.tr_eff3:SetActive(false);
end

function GachaSearchItem:Show(rare)
    self.gameObject:SetActive(true);

--[[
    self.anim_show.gameObject:SetActive(true);
    self.anim_show:SetInteger("state",1);
    self.anim_show.enabled = false;
    self.anim_show:Update(0);
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            function()
                self.anim_show.enabled = true;        
            end
        )    
    ):Play();

]]

    self.tw = self.transform:DOScaleZ(1,0):SetDelay(0.7):OnComplete(
        funcToTweenAction(
            function()
                self.go_ps2:SetActive(true)
            end
        )
    );



    for i,v in ipairs(self.tiles) do
        v:SetActive(true);
    end

    local type= math.random(5, 8);
    for i=8,type,- 1 do
        self.tiles[i]:SetActive(false);
    end
end

function GachaSearchItem:ShakeCamera(dir, shakeNum, time)
    -- if (GB.Instance.LockShakeAndFps)
    -- {
    --     return;
    -- }
    ShakeManager.ShakeObj(self.Tr_Map.gameObject, time, dir, shakeNum)
end

function GachaSearchItem:CloseFinal(rare)
    
    self.anim_show:SetInteger("state",2);
    self.anim_show.enabled = false;
    self.anim_show:Update(0);
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            function()
                self.anim_show.enabled = true;        
            end
        )    
    ):Play();

    self.tr_eff1:SetActive(false);
    self.tr_eff2:SetActive(false);
    self.tr_eff3:SetActive(false);

    if rare <= 4 then
        self.tr_eff1:SetActive(true);
    elseif rare == 5 then
        self.tr_eff2:SetActive(true);
    elseif rare == 6 then
        self.tr_eff3:SetActive(true);
    end

    if self.tw ~= nil then
        self.tw:Kill()
    end
    self.tw = self.transform:DOScaleZ(1,0):SetDelay(0.25):OnComplete(
        funcToTweenAction(
            function()
                self:ShakeCamera(0, 0.25, 0.15);
            end
        )
    );
end

return GachaSearchItem