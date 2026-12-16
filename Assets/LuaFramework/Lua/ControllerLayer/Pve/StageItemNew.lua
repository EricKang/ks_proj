local StageItemNew = {
}

StageItemNew.__index = StageItemNew;

local User = require "Entity.User"
local SubStageConfig = require "Config.SubStageConfig"
local StageDic = require "Config.StageConfig"
local ActiveConfig = import("Config.ActiveConfig")
local SubStageItem = import(".SubStageItem")

function StageItemNew:Init()



    self.bg1 = self.transform:Find("StageItem/bgClear").gameObject;
    self.bg2 = self.transform:Find("StageItem/bgNormal").gameObject;
    self.bg3 = self.transform:Find("StageItem/bgHard").gameObject;

    self.go_line1 = self.transform:Find("StageItem/bgl").gameObject;
    self.go_line2 = self.transform:Find("StageItem/bgl2").gameObject;

    self.go_line1:SetActive(false);
    self.go_line2:SetActive(true);
    

    self.tex_title = self.transform:Find("StageItem/title"):GetComponent("Text");
    self.tex_id = self.transform:Find("StageItem/id"):GetComponent("Text");
    self.tex_left = self.transform:Find("StageItem/left"):GetComponent("Text");
    self.achieve1 = self.transform:Find("StageItem/achieve/i1"):GetComponent("Image");
    self.achieve2 = self.transform:Find("StageItem/achieve/i2"):GetComponent("Image");

    self.line = self.transform:Find("StageItem/line"):GetComponent("RectTransform");

    self.subs={}
    for i=1,2 do 
        local tr=self.transform:Find("StageItem/subs/grids/sub"..i);
        local sb=SubStageItem:New(tr,function ( sub )
            self.onStoryClick(self,sub);
        end)
        tr.gameObject:SetActive(false);
        table.insert( self.subs, sb );
    end
    

    self.anim = self.transform:Find("StageItem"):GetComponent("Animator");
    
    self.btnClick = self.transform:Find("StageItem/click"):GetComponent("JButton")
    self.btnClick:SetOnClickLuaCallback(function ()
        self:OnStageClick()
    end);

    self.clear =  self.transform:Find("StageItem/clear")


    self.inActiveGo = self.transform:Find("StageItem/inActive").gameObject

    self.StageDic = StageDic.instance()
end

function StageItemNew:SetItem(Transform, _tp, _sjo, _isHard, onClick,onStoryClick)
    local self = {}; 
    setmetatable(self, StageItemNew); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    -- self.UnitID = _UnitID;
    self:Init();
    if _sjo == nil then
        self.IsNew = false
        return self;
    end

    

    self:refreshItem(_tp, _sjo, _isHard, onClick,onStoryClick)

    return self; 
end


function StageItemNew:refeshSubStages()
    --引导关卡
    local st = GBIns:getStageWithSId(self.stageId);

    for i=1,#self.subs do 
        self.subs[i].gameObject:SetActive(false);
    end

    self.go_line1:SetActive(false);
    self.go_line2:SetActive(true);

    --显示子关卡
    local subStages={}
    local cfgs=SubStageConfig.instance().cfgs;
    for k,v in pairs(cfgs) do
        if self.stageId==v.stage_id then
            table.insert( subStages,v);
        end
    end
    table.sort( subStages, function(a, b)
        return a.id < b.id
    end );

    local isHave=false;
    if #subStages>0 then
        --只显示第一关未解锁的
        if st.Sub_story==nil then
            self.subs[1].gameObject:SetActive(true);
            self.subs[1]:SetItem(subStages[1],0)
            isHave=true;
        else
            --显示全部已解锁的
            for i=1,#st.Sub_story do
                self.subs[i].gameObject:SetActive(true);
                self.subs[i]:SetItem(subStages[i],1)
                isHave=true;
            end
            --显示下一个未解锁的
            if (#st.Sub_story+1) <= #subStages then
                self.subs[#st.Sub_story+1].gameObject:SetActive(true);
                self.subs[#st.Sub_story+1]:SetItem(subStages[#st.Sub_story+1],0)
                isHave=true;
            end
        end
    end

    if isHave then
        self.go_line1:SetActive(true);
        self.go_line2:SetActive(false);
    end
end

function StageItemNew:refreshItem(_tp, _sjo, _isHard, onClick,onStoryClick)
    self.onClick = onClick;
    self.onStoryClick=onStoryClick;
    self.isHard = _isHard;

    self.type = _tp;
    self.SJO = _sjo;
    self.stageId = _sjo.id;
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

    
    self.line.gameObject:SetActive(true);

    self.achieve1:SetNativeSize();
    self.achieve2:SetNativeSize();


    self.bg1:SetActive(false);
    self.bg2:SetActive(false);
    self.bg3:SetActive(false);


    for i=1,#self.subs do 
        self.subs[i].gameObject:SetActive(false);
    end
    self.go_line1:SetActive(false);
    self.go_line2:SetActive(true);

    if self.type == 0 then
        --未解锁
        self.gameObject:SetActive(false);
    elseif self.type == 1 then
        --已经打完
        self.bg1:SetActive(true);

        self:refeshSubStages();

    elseif self.type == 2 then
        --准备打
        if _sjo.boss == 1 or self.isHard then
            self.bg3:SetActive(true);
        else
            self.bg2:SetActive(true);
        end
    end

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

function StageItemNew:SetAnim(index)

    do return end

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

function StageItemNew:OnStageClick()
    self.onClick(self)
end

function StageItemNew:EndLine()
    self.line.gameObject:SetActive(false);
end



return StageItemNew