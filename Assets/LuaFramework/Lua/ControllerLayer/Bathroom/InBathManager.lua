local InBathManager = {
}

InBathManager.__index = InBathManager;

local InBathItem=import(".InBathItem");
local SkinConfig= require "Config.SkinConfig"
local ItemDic = require "Config.ItemDic"

function InBathManager:New(go,btc)
    local self = {}; 
    setmetatable(self, InBathManager); 

    self.bathroom=btc;

    self.gameObject = go;
    self.transform = self.gameObject.transform;


    local tr=self.transform;



    self.btnconswitch=tr:Find("btnswitch"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:Show(false);
        self.bathroom.BathSkinMgr:Show(true);
    end);



    --池子里的UI角色
    self.outBtn = self.transform:Find("btnout"):GetComponent("JButton")
    self.outBtn:SetOnClickLuaCallback(
        function()
            self:onOutBtnClick()
        end
    )
    self.outBtnIcon = self.transform:Find("btnout/icon"):GetComponent("Image")
    self.outBtnNum = self.transform:Find("btnout/num"):GetComponent("Text")
    self.hidemanagerBtn = self.transform:Find("cover"):GetComponent("JButton")
    self.hidemanagerBtn:SetOnClickLuaCallback(
        function()
            self:onHideManagerBtnClick()
        end
    )
    self.outBtn.gameObject:SetActive(false)
    self.inbaths = {}
    self.go_inbathitem = self.transform:Find("Heros/Mask/List/InBathItem").gameObject
    self.go_inbathitem:SetActive(false)

        
    self.selectedInbaths = nil


    self.gameObject:SetActive(false);
    
    return self;
end

function InBathManager:InitRoom()

    local HeroList = GBIns:getHeroList()

    for i = 1, 8 do
        --创建新的对象
        local _go = newObject(self.go_inbathitem)
        _go:SetActive(true)
        _go.transform:SetParent(self.go_inbathitem.transform.parent)
        _go.transform.localPosition = Vector3(0, 0, 0)
        _go.transform.localScale = Vector3(1.47344, 1.47344, 1)
        local ibi = InBathItem:New(_go, self)
        table.insert(self.inbaths, ibi)
    end

end

function InBathManager:RefeshRoom()

    local bathinfo = self.bathroom.selectedBuild:GetBathinfo()

    --刷新格子
    for i = 1, #self.inbaths do
        self.inbaths[i].gameObject:SetActive(false)
    end

    for k, v in pairs(bathinfo) do
        local bath = v
        local idx = tonumber(k)
        local jid = tonumber(bath.hid)
        local ts = bath.start
        if jid > 0 then
            self.inbaths[idx].gameObject:SetActive(true)
            self.inbaths[idx]:SetItem(jid, idx, ts)
        end
    end

end


function InBathManager:RefeshBathTime()
    for i = 1, #self.inbaths do
        self.inbaths[i]:SetLeftTime()
    end
end

function InBathManager:onSkinClick(sk)
    for i=1, #self.skinList do
        self.skinList[i]:MakeSelect(false); 
    end
    sk:MakeSelect(true); 
    self.selectedSkin=sk;
end



--选择泡澡的人
function InBathManager:SelectInbath(bs)
    self:UnSelectAllInbath()
    self.selectedInbaths = bs

    self.outBtn.gameObject:SetActive(true)
end

--取消选中所有泡澡的人
function InBathManager:UnSelectAllInbath()
    for i = 1, #self.inbaths do
        self.inbaths[i]:MakeSelect(false)
    end
    self.selectedInbaths = nil
    self.outBtn.gameObject:SetActive(false)
end

--点击出浴
function InBathManager:onOutBtnClick()
    self:MakeGirlOutofBath(self.selectedInbaths)
end

function InBathManager:MakeGirlOutofBath(girl)
    local num = self.selectedInbaths.finishPriceNumNow
    local name = ItemDic.instance():getItemCfgWithId(self.selectedInbaths.finishPriceItem).name

    local num2 = 0

    local it = GBIns.items[tostring(self.selectedInbaths.finishPriceItem)]
    if it ~= nil then
        num2 = it
    end

    if num > num2 then
        PopBox:ShowPopIDAddTex(20075, name)
        do
            return
        end
    end

    PopTalkBox:ShowContentWithIdAndItemifno4(
        10034,
        num,
        name,
        "",
        "",
        function()
            self.bathroom:overBathing(girl)
        end
    )
end

--点击关闭管理
function InBathManager:onHideManagerBtnClick()
    self:Show(false)
    self.bathroom:SetManagerBackBtn(false);
    self.bathroom.managerBtn.gameObject:SetActive(true)
end

function InBathManager:Show(b)
    self.gameObject:SetActive(b);
    if b then
        self:UnSelectAllInbath();
    end
end

return InBathManager