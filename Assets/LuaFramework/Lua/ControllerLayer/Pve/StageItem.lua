local StageItem = {
}

StageItem.__index = StageItem;

local User = require "Entity.User"

local StageDic = require "Config.StageConfig"
local ActiveConfig = import("Config.ActiveConfig")

function StageItem:Init()
    self.bg = self.transform:Find("Sbg"):GetComponent("Image");
    -- self.bglight = self.transform:Find("light"):GetComponent("Image");
    self.ying = self.transform:Find("white"):GetComponent("Image");
    self.bgline = self.transform:Find("bgl").gameObject;

    self.tex_title = self.transform:Find("title"):GetComponent("Text");
    self.tex_id = self.transform:Find("id"):GetComponent("Text");
    self.tex_left = self.transform:Find("left"):GetComponent("Text");
    self.achieve1 = self.transform:Find("achieve/i1"):GetComponent("Image");
    self.achieve2 = self.transform:Find("achieve/i2"):GetComponent("Image");

    self.tr_achieve= self.transform:Find("achieve");

    self.line = self.transform:Find("line"):GetComponent("RectTransform");

    self.anim = self.transform:GetComponent("Animator");
    
    self.btnClick = self.gameObject:GetComponent("JButton")
    self.btnClick:SetOnClickLuaCallback(function ()
        self:OnStageClick()
    end);

    self.clear =  self.transform:Find("clear")


    self.inActiveGo = self.transform:Find("inActive").gameObject

    self.StageDic = StageDic.instance()
end

function StageItem:SetItem(Transform, _tp, _sjo, _isHard, onClick)
    local self = {}; 
    setmetatable(self, StageItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    -- self.UnitID = _UnitID;
    self:Init();
    if _sjo == nil then
        self.IsNew = false
        return self;
    end

    self:refreshItem(_tp, _sjo, _isHard, onClick)

    return self; 
end

function StageItem:refreshItem(_tp, _sjo, _isHard, onClick)
    self.onClick = onClick;
    self.isHard = _isHard;

    self.type = _tp;
    self.SJO = _sjo;
    self.stageId = _sjo.id;
    self.gameObject.name = "StageItem_"..self.stageId
    self.tex_title.text = _sjo.name;

    self.tex_id.text = _sjo.title

    self.inActiveGo:SetActive(false)
    if ActiveConfig:isPveEventOpen(self.SJO.stype) or ActiveConfig:isPveEventOpenByAEnum(ActiveEnum.EXTRADROP, self.SJO.id, true) then
        self.inActiveGo:SetActive(true)
    end

    self.tex_id.gameObject:SetActive(true);

    
    self.transform.localPosition = Vector3(_sjo.UIPos[1], _sjo.UIPos[2]);

    --引导关卡
    local st = GBIns:getStageWithSId(self.stageId);
    if self.SJO.stype == 0 then
        self.achieve1.gameObject:SetActive(false)
        self.achieve2.gameObject:SetActive(true)

        self.achieve2.sprite = DD.Atlas["achieveS2"]
        self.clear.gameObject:SetActive(false)
    else
        self.achieve1.gameObject:SetActive(true)
        self.achieve2.gameObject:SetActive(true)
    
        if st then
            if st.cond1 > 0 then
                if self.isHard then
                    self.achieve1.sprite = DD.Atlas["achieveS3"];
                else
                    self.achieve1.sprite = DD.Atlas["achieveS2"];
                end
                self:SetAnim(3);
            else
                self.achieve1.sprite = DD.Atlas["achieveS1"];
                self:SetAnim(2);
                self.IsNew = true;
            end
            if st.cond2 > 0 then
                if self.isHard then
                    self.achieve2.sprite = DD.Atlas["achieveS3"];
                else
                    self.achieve2.sprite = DD.Atlas["achieveS2"];
                end
            else
                self.achieve2.sprite = DD.Atlas["achieveS1"];
            end
            if st.cond1>0 and st.cond2>0 then
                self.clear.gameObject:SetActive(true)
            else
                self.clear.gameObject:SetActive(false)
            end
        else
            self.achieve1.sprite = DD.Atlas["achieveS1"];
            self.achieve2.sprite = DD.Atlas["achieveS1"];
            self:SetAnim(2);
            self.IsNew = true;
            self.clear.gameObject:SetActive(false)
        end
    end


    self.achieve1:SetNativeSize();
    self.achieve2:SetNativeSize();


    if self.type == 0 then
        self.gameObject:SetActive(false);
    elseif self.type == 1 then
        self.bg.sprite = DD.Atlas["stage2"];
        self.bgline:SetActive(false);
        self.tr_achieve.localPosition = Vector3(99.5, -9.5, 0);
    elseif self.type == 2 then
        self.bg.sprite = DD.Atlas["stage1"];
        self.bgline:SetActive(true);
        self.tr_achieve.localPosition = Vector3(112.5, -9.5, 0);
    elseif self.type == 3 then
        self.bg.sprite = DD.Atlas["stage3"];
        self.bgline:SetActive(false);
        self.tr_achieve.localPosition = Vector3(116.8, -9.5, 0);
    end

    if _sjo.boss == 1 then
        self.bg.sprite = DD.Atlas["stage3"];
        self.bgline:SetActive(false);
        self.tr_achieve.localPosition = Vector3(116.8, -9.5, 0);
    end

    if self.isHard then
        self.bg.sprite = DD.Atlas["stage4"];
        self.bgline:SetActive(false);
        self.tr_achieve.localPosition = Vector3(116.8, -9.5, 0);
    end

    self.line.sizeDelta = Vector2(4, 4);

    if _sjo.clear_times ~= nil then
        local playCount = _sjo.clear_times
        if playCount > 0 then
            if st ~= nil then
                local playLeftCount = playCount - st.dplayed;
                if playLeftCount <= 0 then
                    self.tex_left.text = string.format( GetUITransTex(10071),"0")
                    return;
                else
                    self.tex_left.text =string.format( GetUITransTex(10071),tostring(playLeftCount))
                end
            else
                self.tex_left.text =string.format( GetUITransTex(10071),tostring(playCount))
            end
        else
            self.tex_left.text = ""
        end
    else
        self.tex_left.text = "";
    end
end

function StageItem:SetAnim(index)
    if self.gameObject.activeSelf then
        self.anim:SetInteger("state",index);
        self.anim.enabled = false;
        self.anim:Update(0);
        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                function()
                    self.anim.enabled = true;        
                end
            )    
        ):Play();
    end
end

function StageItem:OnStageClick()
    self.onClick(self)
end

function StageItem:SetLine(ssI)
    local pos1 = self.transform.localPosition;
    local pos2 = ssI.transform.localPosition;

    local dis = Vector3.Distance(pos1, pos2);

    local angle = self:angle_360(pos1, pos2);


    self.line.sizeDelta = Vector2(dis, 4);
    self.line.transform.localEulerAngles = Vector3(0, 0, angle);
end

function StageItem:angle_360(from_ , to_)
    --计算物体在朝向某个向量后的正前方
    local forwardDir = to_ - from_;

    --计算朝向这个正前方时的物体四元数值
    local lookAtRot = Quaternion.LookRotation(forwardDir);

    --把四元数值转换成角度
    local resultEuler = lookAtRot.eulerAngles;

    local z = resultEuler.x;
    if to_.x >= from_.x then
        z = -z;
    else
        z = 180+z;
    end

    return z;
end

return StageItem