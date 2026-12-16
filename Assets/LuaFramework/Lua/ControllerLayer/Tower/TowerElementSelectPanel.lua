local AsyncUI = require("Utils.AsyncUI")
local TowerElementSelectPanel = {}

local TowerElementItem = import(".TowerElementItem")
local StoryControllerLayer = import("ControllerLayer.StoryControllerLayer")
TowerElementSelectPanel.__index = TowerElementSelectPanel

function TowerElementSelectPanel:New(transform,afterSelect)
    local self = {}
    setmetatable(self, TowerElementSelectPanel)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.btn_close = transform:Find("white"):GetComponent("JButton")
    self.btn_close:SetOnClickLuaCallback(handler(self, self.OnCloseClick))

    self.btn_confirm = transform:Find("confirm"):GetComponent("JButton")
    self.btn_confirm:SetOnClickLuaCallback(handler(self, self.OnConfirmClick))

    self.afterSelect=afterSelect;

    self.selectNow=0;
    self.items = {}
    for i = 1, 6 do
        local tr=transform:Find("element/el"..i);
        local it=TowerElementItem:New(tr,i,function ( idx )
            self.btn_confirm.enabled = true
            self.selectNow=idx;
            for j=1,6 do 
                self.items[j]:MakeSelected(false);
            end
            self.items[idx]:MakeSelected(true);
        end);

        table.insert( self.items, it)
    end

    self:Show(false)

    return self
end

function TowerElementSelectPanel:Show(b)
    self.gameObject:SetActive(b)


    if b then
        self.selectNow=0;
        self.btn_confirm.enabled = false
        for i = 1, 6 do
            self.items[i]:MakeSelected(false);
        end
    end

end

function TowerElementSelectPanel:OnCloseClick()
    self:Show(false)
end

function TowerElementSelectPanel:OnConfirmClick()
   
    if self.selectNow==0 then
        PopBox:ShowPopID(11226);
    else
        GBIns:choiceAttribute(self.selectNow,AsyncUI.action(function (  )
            
            self:OnCloseClick();


            local storyId=0;
            if self.selectNow==1 then
                storyId=652;
            elseif self.selectNow==2 then
                storyId=496;
            elseif self.selectNow==3 then
                storyId=128;
            elseif self.selectNow==4 then
                storyId=665;
            end

            local isfinish = UnityEngine.PlayerPrefs.GetInt("tower"..storyId);
            if isfinish==nil or isfinish==0 then

                local storyController =
                AsyncUI.new(StoryControllerLayer, getRootPos(), function()
                    end, function()
                    end)
                storyController:PlayStory(storyId, function (  )
                    UnityEngine.PlayerPrefs.SetInt("tower"..storyId, 1)
                    self.afterSelect();
                end)

            else
                self.afterSelect();
            end


        end, true, false) , function (  )
            
        end )
    end

end

return TowerElementSelectPanel
