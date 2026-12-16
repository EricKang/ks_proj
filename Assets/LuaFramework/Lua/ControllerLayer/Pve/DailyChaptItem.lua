local DailyChaptItem = {
}

DailyChaptItem.__index = DailyChaptItem;

local User = require "Entity.User"

local StageDic = require "Config.StageConfig"
local ChapterDic = require "Config.ChapterConfig"
local ActiveConfig = import("Config.ActiveConfig")
local StageConfig = import("Config.StageConfig")

function DailyChaptItem:Init()
    self.tex_left = self.transform:Find("New/num"):GetComponent("Text");
    
    self.doubleGo = self.transform:Find("New/double").gameObject

    self.tex_title = self.transform:Find("Null/title"):GetComponent("Text");
    self.tex_title2 = self.transform:Find("New/title"):GetComponent("Text");

    self.go_null = self.transform:Find("Null").gameObject;
    self.go_new = self.transform:Find("New").gameObject;

    self.tex_openTitle = self.transform:Find("New/time"):GetComponent("Text");
    self.tex_openTitle2 = self.transform:Find("Null/time"):GetComponent("Text");

    self.img1 = self.transform:Find("Null/img"):GetComponent("Image");
    self.img2 = self.transform:Find("New/img"):GetComponent("Image");
    

    self.go_new:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:OnChaptClick()
    end);
    self.go_null:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:OnChaptClick()
    end);

    self.inActiveGo = self.transform:Find("New/inActive").gameObject
    
    self.icon1 = self.transform:Find("Null/itembg/icon"):GetComponent("Image")
    self.icon2 = self.transform:Find("New/itembg/icon"):GetComponent("Image")
    self.item_name1 = self.transform:Find("New/gett/t"):GetComponent("Text")
    self.item_name2 = self.transform:Find("Null/gett/t"):GetComponent("Text")
    self.ent1 = self.transform:Find("New/ent1"):GetComponent("Text")
    self.ent2 = self.transform:Find("New/ent2"):GetComponent("Text")
    self.null_ent1 = self.transform:Find("Null/ent1"):GetComponent("Text")
    self.null_ent2 = self.transform:Find("Null/ent2"):GetComponent("Text")

    --欧美适配 
    if isENChannel() then

        if getCurrentLan() == "English" then
            self.tr_ent1 = self.transform:Find("New/ent1")
            self.tr_ent2 = self.transform:Find("New/ent2")
            self.tr_null_ent1 = self.transform:Find("Null/ent1")
            self.tr_null_ent2 = self.transform:Find("Null/ent2")

            self.tr_ent1.gameObject:SetActive(false)
            self.tr_ent2.gameObject:SetActive(false)
            self.tr_null_ent1.gameObject:SetActive(false)
            self.tr_null_ent2.gameObject:SetActive(false)
        end
    end
    
    self.StageDic = StageDic.instance()
    self.ChapterDic = ChapterDic.instance()
    
end

--普通月卡
function DailyChaptItem:SetItem(Transform, _ChapterJO, onClick, OnBuyClick)
    local self = {}; 
    setmetatable(self, DailyChaptItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.OnBuyClick = OnBuyClick;
    -- chaptId = cID;
    
    self:Init()
    self:refreshMe(_ChapterJO)

    return self; 
end

function DailyChaptItem:refreshMe(_ChapterJO)
    
    self.ChapterId = _ChapterJO.id;
    self.ChapterJO = _ChapterJO;
 
    if self.ChapterId == 0 then
        return
    end

    self.inActiveGo:SetActive(false)


    local stageId = self.ChapterJO.StageIds[1]
    if self.ChapterJO.type==4 then
        self.stages = {}
         local sids=ConvertToItemStr(self.ChapterJO.stages);
        for k,v in pairs(sids)do
            local ss = string.split(v,"|")
            for i =1,#ss do
                local id = tonumber(ss[i])
                table.insert(self.stages,id)
            end 
        end
        stageId = self.stages[1]
    end

    if stageId then
        local sjo = StageConfig.instance():getCfgWithId(stageId)
        if sjo and sjo.stype then
            if ActiveConfig:isPveEventOpen(sjo.stype) or ActiveConfig:isPveEventOpenByAEnum(ActiveEnum.EXTRADROP, sjo.id, true) then
                self.inActiveGo:SetActive(true)
            end
        end
    end 

    self.tex_title.text = _ChapterJO.name;
    self.tex_title2.text = _ChapterJO.name;
    
    if self.ChapterId==100 then
        self.item_name1.text = "<color=#f5f720>" .. GetUITransTex(11103) .."</color>"
    elseif self.ChapterId==101 then
        self.item_name1.text =  "<color=#20aef7>" .. GetUITransTex(11104).."</color>"
    elseif self.ChapterId==102 then
        self.item_name1.text = "<color=#c557fe>" .. GetUITransTex(11105) .."</color>"
    elseif self.ChapterId==103 then
        self.item_name1.text= "<color=#20e69e>"..GetUITransTex(11106) .."</color>"
    end
    
    if self.ChapterId==100 then
        self.item_name2.text = "<color=#f5f720>" .. GetUITransTex(11103) .."</color>"
    elseif self.ChapterId==101 then
        self.item_name2.text =  "<color=#20aef7>" .. GetUITransTex(11104).."</color>"
    elseif self.ChapterId==102 then
        self.item_name2.text = "<color=#c557fe>" .. GetUITransTex(11105) .."</color>"
    elseif self.ChapterId==103 then
        self.item_name2.text= "<color=#20e69e>"..GetUITransTex(11106) .."</color>"
    end

    if self.ChapterId==100 then
        self.ent1.text = "CREDIT"
        self.ent2.text = "CDDPERATIVE"
    elseif self.ChapterId==101 then
        self.ent1.text = "TRAINING"
        self.ent2.text = "CAMP"
    elseif self.ChapterId==102 then
        self.ent1.text = "GENE"
        self.ent2.text = "RESEARCH"
    elseif self.ChapterId==103 then
        self.ent1.text = "ANALYSIS OF"
        self.ent2.text = "CHRONOLOGY"
    end

    if self.ChapterId==100 then
        self.null_ent1.text = "CREDIT"
        self.null_ent2.text = "CDDPERATIVE"
    elseif self.ChapterId==101 then
        self.null_ent1.text = "TRAINING"
        self.null_ent2.text = "CAMP"
    elseif self.ChapterId==102 then
        self.null_ent1.text = "GENE"
        self.null_ent2.text = "RESEARCH"
    elseif self.ChapterId==103 then
        self.null_ent1.text = "ANALYSIS OF"
        self.null_ent2.text = "CHRONOLOGY"
    end

    local icon = "item" .. self.ChapterId;
    local ids = "chapt" .. self.ChapterId;
    self.img1.sprite = DD.Atlas[ids];
    self.img2.sprite = DD.Atlas[ids];
    self.icon1.sprite = DD.Atlas[icon]
    self.icon2.sprite = DD.Atlas[icon]
    
    local isOpen = self:CheckOpen(self.ChapterJO.OpenDays);
    local left = GBIns:getinitDaily(self.ChapterId);
            
    if not(isOpen) then --未开启
        self.go_null:SetActive(true);
        self.go_new:SetActive(false);
    else--已开启
        self.go_null:SetActive(false);
        self.go_new:SetActive(true);

        if left < 10 then
            self.tex_left.text = "0" .. left;
        else
            self.tex_left.text = "" .. left;
        end
                         
        self.doubleGo:SetActive(left > 0)
    end
end

function DailyChaptItem:OnSmallStageClick(_bool)
    -- self.select.gameObject:SetActive(_bool)
end

function DailyChaptItem:OnChaptClick()
    if self.go_null.activeSelf then
        if Util.FindChild(self.transform,"PopBox(Clone)") == nil then

            PopBox:ShowPopID(20066)
        end
        return;
    end
    self.onClick(self);
end

function DailyChaptItem:CheckOpen (openday)
    local isOpen = false
    local weekNow = 0;
    local dt = os.date("%A",GBIns:getServerDateStamp())
    
    if dt == "Monday" then
        weekNow = 1;
    elseif dt == "Tuesday" then
        weekNow = 2;
    elseif dt == "Wednesday" then
        weekNow = 3;
    elseif dt == "Thursday" then
        weekNow = 4;
    elseif dt == "Friday" then
        weekNow = 5;
    elseif dt == "Saturday" then
        weekNow = 6;
    elseif dt == "Sunday" then
        weekNow = 0;
    end

    self.tex_openTitle.text = "";
    for i,v in ipairs(openday) do
        if v == 1 then
            self.tex_openTitle.text = self.tex_openTitle.text .. GetUITransTex(10015).." ";
        elseif v == 2 then
            self.tex_openTitle.text = self.tex_openTitle.text .. GetUITransTex(10016).." ";
        elseif v == 3 then
            self.tex_openTitle.text = self.tex_openTitle.text .. GetUITransTex(10017).." ";
        elseif v == 4 then
            self.tex_openTitle.text = self.tex_openTitle.text .. GetUITransTex(10018).." ";
        elseif v == 5 then
            self.tex_openTitle.text = self.tex_openTitle.text .. GetUITransTex(10019).." ";
        elseif v == 6 then
            self.tex_openTitle.text = self.tex_openTitle.text .. GetUITransTex(10020).." ";
        elseif v == 0 then
            self.tex_openTitle.text = self.tex_openTitle.text .. GetUITransTex(10021).." ";
        end

        if v == weekNow then
            isOpen = true;
        end
    end
    self.tex_openTitle.text = self.tex_openTitle.text .. GetUITransTex(10023)

    if #openday == 7 then
        self.tex_openTitle.text = GetUITransTex(10022).. "<color=#daff00>"..GetUITransTex(10023).."</color>"
    end

    self.tex_openTitle2.text = self.tex_openTitle.text

    return isOpen;
end



return DailyChaptItem