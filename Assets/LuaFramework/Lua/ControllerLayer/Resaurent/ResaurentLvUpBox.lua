local ResaurentLvUpBox = {
}

ResaurentLvUpBox.__index = ResaurentLvUpBox;
local ItemDic = require "Config.ItemDic"
local BaseBuildingDic = require "Config.BaseBuildingConfig"

function ResaurentLvUpBox:New(tr,onclick)
    local self = {}; 
    setmetatable(self, ResaurentLvUpBox); 

    self.onclick=onclick;

    self.gameObject = tr.gameObject;
    self.transform = tr;

    self.lv1=tr:Find("lv1"):GetComponent("Text");
    self.lv2=tr:Find("lv2"):GetComponent("Text");

    self.cooker1=tr:Find("num1"):GetComponent("Text");
    self.cooker2=tr:Find("num3"):GetComponent("Text");

    self.food1=tr:Find("num2"):GetComponent("Text");
    self.food2=tr:Find("num4"):GetComponent("Text");

    self.up1=tr:Find("up1").gameObject;
    self.up2=tr:Find("up2").gameObject;

    self.icon=tr:Find("icon"):GetComponent("Image");
    self.num=tr:Find("icon_num"):GetComponent("Text");

    tr:Find("confirmBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:OnLvUpClick()
    end);
    tr:Find("cancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:Show(false);
    end);
    tr:Find("white"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:Show(false);
    end);

    self.isHaveEnougnMoney=true;

    self.gameObject:SetActive(false);

    return self;
end

function ResaurentLvUpBox:OnLvUpClick()
    if not self.isHaveEnougnMoney then
        PopBox:ShowPopIDAddTex(20075, self.itemNam)
        return
    end
    self:Show(false);
    self.onclick();
end

function ResaurentLvUpBox:Show(b,resaurentInfo)

    self.gameObject:SetActive(b);

    if b then

        local buildCfg = BaseBuildingDic.instance():getCfgWithId(resaurentInfo.rno)
        local lvNow=resaurentInfo.lv;

        local buildingFunOld= buildCfg.BuildingFun[lvNow];
        local buildingFun= buildCfg.BuildingFun[lvNow+1];

        self.lv1.text="Lv "..lvNow
        self.lv2.text="Lv "..(lvNow+1)

        
        self.cooker1.text=buildingFunOld.fun_par1;
        self.cooker2.text=buildingFun.fun_par1;

        self.food1.text=buildingFunOld.fun_par2;
        self.food2.text=buildingFun.fun_par2;


        self.up1:SetActive(buildingFun.fun_par1>buildingFunOld.fun_par1);
        self.up2:SetActive(buildingFun.fun_par2>buildingFunOld.fun_par2);

        if buildingFun.fun_par1>buildingFunOld.fun_par1 then
            self.cooker2.color=Color(0,1,0)
        else
            self.cooker2.color=Color(1,1,1)
        end

        if buildingFun.fun_par2>buildingFunOld.fun_par2 then
            self.food2.color=Color(0,1,0)
        else
            self.food2.color=Color(1,1,1)
        end

        local costStr = buildingFun.build_cost1
        local it = ConvertToItem(costStr)
        local buildPriceItem = it[1] --升级需要的价格
        local buildPriceNum = it[2] --升级需要的价格

        --判断钱够不够

        local num = buildPriceNum
        local item=ItemDic.instance():getItemCfgWithId(buildPriceItem)
        local name = item.name

        self.itemNam=name;

        local num2 = 0
        local it = GBIns.items[tostring(buildPriceItem)]
        if it ~= nil then
            num2 = it
        end

    
        if num2 >= num then
            self.isHaveEnougnMoney=true;
            self.num.text ="<color=#0f0>"..num2.."</color>/" .. num
        else
            self.isHaveEnougnMoney=false;
            self.num.text ="<color=#f00>"..num2.."</color>/" .. num
        end

        self.icon.sprite= DD.SkillAtlas:get_Item(item.icon);


    end

end




return ResaurentLvUpBox