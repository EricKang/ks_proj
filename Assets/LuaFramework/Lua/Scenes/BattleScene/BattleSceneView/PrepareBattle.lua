local PrepareBattle = {
}
PrepareBattle.__index = PrepareBattle;

local StageConfig = import("Config.StageConfig")

function PrepareBattle:New(bs,_go,isBigMap)
	-- body
	local self = {}; 
    setmetatable(self, PrepareBattle); 


    self.gameObject=_go;
    local tr=_go.transform;
    self.transform=tr;
    self.battleScene=bs;
    self.isBigMap = isBigMap


    self.formation_blanks = {};
    self.goBlankParent = self.transform:Find("Blanks").gameObject
    self.go_fblank= self.transform:Find("Blanks/FormationBlank1").gameObject;
    self.go_fblank:SetActive(false);

    self.goWarning = self.transform:Find("warning").gameObject
    self.goNotice = self.transform:Find("firsttip").gameObject

    --先加载15个
    local max = 15 
    if self.isBigMap then
        max = 27
    end
    for i = 1, max do
        local go =newObject(self.go_fblank) ;
        go.transform:SetParent(self.go_fblank.transform.parent);
        go.transform.localPosition=Vector3(10000,0,0);
        
        if isBigMap then
            go.layer = 0
            go.transform.localScale=Vector3((1.1/0.88)*Cam3DFieldOfView_TileScaleX, (1.1/0.88)*Cam3DFieldOfView_TileScaleY, 1);
        else
            go.transform.localScale=Vector3(Cam3DFieldOfView_TileScaleX, Cam3DFieldOfView_TileScaleY, 1);
        end
        table.insert( self.formation_blanks, go:GetComponent("SpriteRenderer"));
    end
    if isBigMap then
        self.go_fblank.transform.parent:SetParent(self.battleScene.bg_root)
        _go.layer = 0
    end
    self.BtnConfirm = self.transform:Find("ConfirmBtn"):GetComponent("JButton");
    self.BtnConfirm:SetOnClickLuaCallback(handler(self, self.ClickConfirm)); 

    
    self.BtnSaveTeam = self.transform:Find("SaveTeamBtn"):GetComponent("JButton");
    self.BtnSaveTeam:SetOnClickLuaCallback(handler(self, self.ClickSaveTeam)); 
    if isENChannel() then
        if getCurrentLan() == "English" then
            local  tr_SaveTeam = self.transform:Find("SaveTeamBtn")
            local  rect_SaveTeam = tr_SaveTeam:GetComponent("RectTransform")
            rect_SaveTeam.sizeDelta = Vector2(200,67.3)
            tr_SaveTeam.transform.localPosition = Vector3(348.5,30.7,0)
        end
    end

    self.BtnBack = self.transform:Find("BackBtn"):GetComponent("JButton");
    self.BtnBack:SetOnClickLuaCallback(handler(self, self.ClickBackBtn)); 
    if self.battleScene.isPVP or self.battleScene.isAsynPVP or self.battleScene.isTuto then
        self.BtnBack.gameObject:SetActive(false)
    end

    if self.battleScene.testMode == 2 then
        self.BtnSaveTeam.gameObject:SetActive(false)
    end

    self.sd_time = self.transform:Find("Time"):GetComponent("Slider");

    self.sd_time.gameObject:SetActive(false)
    self.tw_time = nil

    self.t_down = nil  --手指按下的位置 
    self.t_up = nil    --手指松开的位置

    self:Show(false);

    return self;
end

function PrepareBattle:ClickBackBtn()

    PopTalkBox:ShowContent(10063,function (  )
        SwitchToScene("MainScene")    
    end)

   
end

function PrepareBattle:disableSaveTeam()
    self.BtnSaveTeam.gameObject:SetActive(false)
end

function PrepareBattle:disbleBtnConfirm()
    self.BtnConfirm.gameObject:SetActive(false)
end

--点击保存编队
function PrepareBattle:ClickSaveTeam()  
    -- logError("save team")
    local team = self.battleScene.battleLogic.my_team 
    local posInfo = {}
    for k, v in pairs(team) do
        posInfo[tostring(v.id)] = {v.x, v.y}
    end

    GBIns:saveFormation(self.battleScene.battleLogic.teamIdx, posInfo, function()
        self.BtnConfirm:InvokeOnclick()
    end, function()
    end)
end

function PrepareBattle:GetFormationBlank()
    
    for i = 1,#self.formation_blanks do  
        if not self.formation_blanks[i].gameObject.activeSelf then
            self.formation_blanks[i].gameObject:SetActive(true);
            return self.formation_blanks[i];
        end
    end

    local go =newObject(self.go_fblank) ;
    go.transform:SetParent(self.go_fblank.transform.parent);
    go.transform.localPosition=Vector3(10000,0,0);
    if self.isBigMap then
        go.layer = 0
        go.transform.localScale=Vector3((1.1/0.88)*Cam3DFieldOfView_TileScaleX, (1.1/0.88)*Cam3DFieldOfView_TileScaleY, 1);
    else
        go.transform.localScale=Vector3(Cam3DFieldOfView_TileScaleX, Cam3DFieldOfView_TileScaleY, 1);
    end
    table.insert( self.formation_blanks, go:GetComponent("SpriteRenderer"));
    return go:GetComponent("SpriteRenderer");
end


function PrepareBattle:ResetAllTile()  
    for i = 1,#self.formation_blanks do  
        self.formation_blanks[i].color = Color(0.39, 1, 1, 0.7);
        end
    end

function PrepareBattle:ResetAllColor()  
    for i = 1,#self.formation_blanks do  
        self.formation_blanks[i].gameObject:SetActive(false);
    end
end

function PrepareBattle:SetFormation(tiles)
    self:ResetAllTile();
    self:ResetAllColor();

    self.blankMap = {}
    for k, v in pairs(tiles) do
        local t=v.view;
        local f=self:GetFormationBlank();
        self.blankMap[v.x .. "_" .. v.y] = f
        f.transform.position=t.transform.position;
    end

end

function PrepareBattle:yellowBlank(blank)
    if blank then
        blank.color = Color(1, 0.82, 0.3, 0.7)
    end
end

function PrepareBattle:yellowUpBlank(blank)
    if blank == self.t_up then
        return
    end

    if self.t_up ~= nil and self.t_down ~= self.t_up then
        self.t_up.color = Color(0.39, 1, 1, 0.7);
    end

    if blank ~= nil then
        self.t_up = blank
        self:yellowBlank(blank)
    end
end

function PrepareBattle:onDragEnd()
    if self.t_down ~= nil then
        self.t_down.color = Color(0.39, 1, 1, 0.7);
        self.t_down = nil
    end

    if self.t_up ~= nil then
        self.t_up.color = Color(0.39, 1, 1, 0.7);
        self.t_up = nil
    end
end

function PrepareBattle:getBlankWithXY(x,y)
    return self.blankMap[x .. "_" .. y]
end

function PrepareBattle:Show(b )
    self.gameObject:SetActive(b);
    self.goBlankParent:SetActive(b)
    self.goWarning:SetActive(false)
    self.goNotice:SetActive(false)
    
    if self.battleScene.isPVP then
        --[[self.goWarning:SetActive(not self.battleScene.ImP1)
        if not self.battleScene.ImP1 then
            self.goWarning.transform.localPosition = Vector3(-294, 83, 0)
        end
        --]]
        if self.battleScene.isFirst==1 then
            self.goWarning:SetActive(not self.battleScene.ImP1)
            self.goNotice:SetActive(self.battleScene.ImP1)
            self.goWarning.transform.localPosition = Vector3(-294, 83, 0)
            self.goNotice.transform.localPosition = Vector3(-294, 100, 0)
            --print("先手")
        end
        if self.battleScene.isFirst==2 then
            self.goNotice:SetActive(not self.battleScene.ImP1)
            self.goWarning:SetActive( self.battleScene.ImP1)
            self.goWarning.transform.localPosition = Vector3(-294, 83, 0)
            self.goNotice.transform.localPosition = Vector3(-294, 100, 0)
        end
    
           --print("后手")
    elseif self.battleScene.isAsynPVP then
        self.goWarning:SetActive(true)
        self.goWarning.transform.localPosition = Vector3(-294, 83, 0)
    else
        local stageId = self.battleScene.battleLogic.stageID
        local sjo = StageConfig.instance():getCfgWithId(stageId)
        if sjo ~= nil then
            self.goWarning:SetActive(sjo.first == 2)    
        end
        
    end
    --[[
    if callback ~= nil then
        --if self.battleScene.isPVP then
            self.sd_time.gameObject:SetActive(true)
            self.sd_time.value = 1
            if self.tw_time ~= nil then
                self.tw_time:Kill()
            end

            self.tw_time = self.sd_time:DOValue(0, 20):OnComplete(
                funcToTweenAction(
                    --不需要客户端执行
                    --handler(self, self.ClickConfirm)

                    callback()
                )
            )
        --end
    end
    ]]
end

function PrepareBattle:Hide()
    self:Show(false);
end

function PrepareBattle:ClickConfirm()
    self.battleScene:onEndReformationClick()
    --self.BtnConfirm.gameObject:SetActive(false);
end

return PrepareBattle;