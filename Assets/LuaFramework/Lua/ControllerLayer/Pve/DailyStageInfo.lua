local DailyStageInfo = {}


DailyStageInfo.__index = DailyStageInfo



function DailyStageInfo:New(transform) 
    local self = {};    
    setmetatable(self, DailyStageInfo);

    self.transform = transform;
    self.gameObject = transform.gameObject
   
    self.transform:Find("fire"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        if self.chapterId<9999 then
            self.afterClick(self.chapterId+9999+1)
        else
            self.afterClick(102+9999+1)
        end
    end);
    self.transform:Find("wind"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        if self.chapterId<9999 then
            self.afterClick(self.chapterId+9999+2)
        else
            self.afterClick(102+9999+2)
        end
    end);
    self.transform:Find("electric"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        if self.chapterId<9999 then
            self.afterClick(self.chapterId+9999+3)
        else
            self.afterClick(102+9999+3)
        end
    end);
    self.transform:Find("water"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        if self.chapterId<9999 then
            self.afterClick(self.chapterId+9999+4)
        else
            self.afterClick(102+9999+4)
        end
    end);
    self.transform:Find("light"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        if self.chapterId<9999 then
            self.afterClick(self.chapterId+9999+5)
        else
            self.afterClick(102+9999+5)
        end
    end);
    self.transform:Find("dark"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        if self.chapterId>9999 then
            self.afterClick(self.chapterId+9999+6)
        else
            self.afterClick(102+9999+6)
        end
    end);

    self.gameObject:SetActive(false);

    if isENChannel() then
        if getCurrentLan() =="English" then
            self.fire_t = self.transform:Find("fire/contain/tt1")
            self.fire_t.transform.localPosition = Vector3(self.fire_t.transform.localPosition.x-45.9,self.fire_t.transform.localPosition.y,self.fire_t.transform.localPosition.z)
            self.wind_t = self.transform:Find("wind/contain/tt1")
            self.wind_t.transform.localPosition = Vector3(self.wind_t.transform.localPosition.x-45.9,self.wind_t.transform.localPosition.y,self.wind_t.transform.localPosition.z)
            self.electric_t = self.transform:Find("electric/contain/tt1")
            self.electric_t.transform.localPosition = Vector3(self.electric_t.transform.localPosition.x-45.9,self.electric_t.transform.localPosition.y,self.electric_t.transform.localPosition.z)
            self.water_t = self.transform:Find("water/contain/tt1")
            self.water_t.transform.localPosition = Vector3(self.water_t.transform.localPosition.x-45.9,self.water_t.transform.localPosition.y,self.water_t.transform.localPosition.z)
            self.light_t = self.transform:Find("light/contain/tt1")
            self.light_t.transform.localPosition = Vector3(self.light_t.transform.localPosition.x-45.9,self.light_t.transform.localPosition.y,self.light_t.transform.localPosition.z)
            self.dark_t = self.transform:Find("dark/contain/tt1")
            self.dark_t.transform.localPosition = Vector3(self.dark_t.transform.localPosition.x-45.9,self.dark_t.transform.localPosition.y,self.dark_t.transform.localPosition.z)

            self.fire_eng =self.transform:Find("fire/contain/t")
            self.wind_eng =self.transform:Find("wind/contain/t")
            self.electric_eng =self.transform:Find("electric/contain/t")
            self.water_eng =self.transform:Find("water/contain/t")
            self.light_eng =self.transform:Find("light/contain/t")
            self.dark_eng =self.transform:Find("dark/contain/t")

            self.fire_eng.gameObject:SetActive(false)
            self.wind_eng.gameObject:SetActive(false)
            self.electric_eng.gameObject:SetActive(false)
            self.water_eng.gameObject:SetActive(false)
            self.light_eng.gameObject:SetActive(false)
            self.dark_eng.gameObject:SetActive(false)
        end
   
    end

    return self;
end


function DailyStageInfo:Show(b,chapterId,afterClick)
   
    self.gameObject:SetActive(b);
    if chapterId~=nil then
        self.afterClick = afterClick
        self.chapterId=chapterId;
    end
end

function DailyStageInfo:ClickChapter(chapterId)

    if self.afterClick~= nil then
        self.afterClick(chapterId)
    end
end


return DailyStageInfo