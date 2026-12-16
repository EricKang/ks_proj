local sSelectManager = {}

sSelectManager.__index = sSelectManager
local LuaResManager = require("Utils.LuaResManager");
function sSelectManager:New(tr) 
    local self = {};    
    setmetatable(self, sSelectManager); 
    


    self.gameObject=tr.gameObject;
    self.transform=tr;




    --存储的文字
    self.Tex={};
    --存储的脚本
    self.Scri={};
    
    --选项UI
    self.choice={};
    for i=1,4 do 
        local texS=self.transform:Find("grid/select"..i.."/t"):GetComponent("Text");
        table.insert( self.choice,texS);
        local btn=self.transform:Find("grid/select"..i):GetComponent("JButton");
        local idx=i;
        btn:SetOnClickLuaCallback(function ( )
            self:OnSelectClick(idx);
        end)
    end

    self.gameObject:SetActive(false);

    return self;    --返回自身
end

function sSelectManager:ResetLanguage()
    


    if #self.Scri == 0 then
        do return; end
    end

    for i = 1,#self.choice do
        self.choice[i].transform.parent.gameObject:SetActive(false);
    end

    for i = 1,#self.Tex do
    
        if (i <= #self.choice) then
        

            if self.Tex[i]=="" then
            
                self.choice[i].transform.parent.gameObject:SetActive(false);
            
            else
            
                self.choice[i].transform.parent.gameObject:SetActive(true);

                local ts=string.split(self.Tex[i], '|');
                local tt = "";

                if (Language == "zh") then
                
                    tt = ts[1];
                end
                if (Language == "zh_tw") then
                
                    if #ts > 1 then
                        tt = ts[2];
                    end
                end
                if (Language == "en") then
                
                    if #ts > 2 then
                        tt = ts[3];
                    end
                end

                self.choice[i].text = tt;
            end
        end
    end

    
end

function sSelectManager:Init(id,tex,scri,onfinish)



    self.Id = id;

    self.onfinish=onfinish;

    
    --self.anim.SetInteger("state",1);

    self.Tex = tex;
    self.Scri = scri;

    self:ResetLanguage();

    self:Show(true)
end

function sSelectManager:Close()


    self:Show(false)
end

function sSelectManager:Show(b)


    self.gameObject:SetActive(b);
    CanUseKeyBoard=not b;
end


function sSelectManager:OnSelectClick(idx)


    if self.onfinish~= nil then
        self.onfinish(self.Id,idx,self.Scri[idx])
    end
    --self:Close();

end


return sSelectManager;