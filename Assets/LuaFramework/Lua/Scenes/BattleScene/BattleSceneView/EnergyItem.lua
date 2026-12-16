local EnergyItem = {
}
EnergyItem.__index = EnergyItem;

function EnergyItem:New(_go)
	-- body
	local self = {}; 
    setmetatable(self, EnergyItem); 


    self.gameObject=_go;
    self.transform=_go.transform;

    self.go_dark = self.transform:Find("dark").gameObject;
    self.go_light = self.transform:Find("light").gameObject;

    self.go_usePs = self.transform:Find("energy_shifang").gameObject;
    self.go_usePs:SetActive(false);

    self.go_dark:SetActive(true);
    self.go_light:SetActive(false);

    self.tw_use=nil;

    return self;
end

function EnergyItem:Show(b)
    
    if self.go_usePs~=nil then
    
        self.go_usePs:SetActive(false);
    end
    if not b then
        self:MakeSelectPs(false);
    end

    self.go_dark:SetActive(not b);
    self.go_light:SetActive(b);    

end


function EnergyItem:MakeUsePs(delay)
    

    if self.tw_use~=nil then
        self.tw_use:Kill();
    end


    self.tw_use=self.transform:DOScaleZ(1, 0):SetDelay(delay):OnComplete(
        funcToTweenAction(
            function()
                self:Show(false);
                if self.go_usePs ~= nil then                
                    self.go_usePs:SetActive(false);
                    self.go_usePs:SetActive(true);
                end     
            end
        )
    )

end


function EnergyItem:CleanTween()

end

function EnergyItem:MakeSelectPs(b)
    if  not self.go_light.activeSelf then
        do return; end
    end
    
    self:CleanTween();


end

function EnergyItem:Hide()
    self.go_dark:SetActive(false);
    self.go_light:SetActive(false);
end

function EnergyItem:DarkEnter()
    self.go_dark:SetActive(true);
    self.go_light:SetActive(false);
end


function EnergyItem:LightEnter(delay)  
    self.transform:DOScaleZ(1, 0):SetDelay(delay-0.001):OnComplete(
        funcToTweenAction(
            function()
                self.go_dark:SetActive(false);
                self.go_light:SetActive(true);   
            end
        )
    )
end




return EnergyItem;