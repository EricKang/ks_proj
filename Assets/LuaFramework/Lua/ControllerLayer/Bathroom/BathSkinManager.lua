local BathSkinManager = {
}

BathSkinManager.__index = BathSkinManager;

local BathSkinItem=import(".BathSkinItem");
local SkinConfig= require "Config.SkinConfig"


function BathSkinManager:New(go,btc)
    local self = {}; 
    setmetatable(self, BathSkinManager); 

    self.bathroom=btc;

    self.gameObject = go;
    self.transform = self.gameObject.transform;


    local tr=self.transform;


    self.btnconfirm=tr:Find("btnconfirm"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:onConfirmClick()
    end);

    self.btnconswitch=tr:Find("btnswitch"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:Show(false);
        self.bathroom.InBathMgr:Show(true);
    end);

    self.hidemanagerBtn = self.transform:Find("cover"):GetComponent("JButton")
    self.hidemanagerBtn:SetOnClickLuaCallback(
        function()
            self:onHideManagerBtnClick();
        end
    )

    local skinGo=self.transform:Find("Skins/Mask/List/BathSkinItem").gameObject;
    skinGo:SetActive(false);
    local skinCfgs = SkinConfig.instance().cfgs
    self.skinList={}
    for k,v in pairs(skinCfgs) do
        if v.type==1 then
            local skGo=newObject(skinGo);
            skGo.transform:SetParent(skinGo.transform.parent);
            skGo.transform.localScale=Vector3(1,1,1)
            skGo:SetActive(true);
            local skinItem=BathSkinItem:New(skGo,function (sk)
                self:onSkinClick(sk)
            end,v);
            table.insert( self.skinList, skinItem )
        end
    end

    --当前选中的皮肤
    self.selectedSkin=nil;

    self.gameObject:SetActive(false);

    return self;
end


function BathSkinManager:onSkinClick(sk)
    for i=1, #self.skinList do
        self.skinList[i]:MakeSelect(false); 
    end
    sk:MakeSelect(true); 
    self.selectedSkin=sk;
end

--点击关闭管理
function BathSkinManager:onHideManagerBtnClick()
    self:Show(false)
    self.bathroom:SetManagerBackBtn(false);
    self.bathroom.managerBtn.gameObject:SetActive(true)
end

--点击确认
function BathSkinManager:onConfirmClick()

    if self.selectedSkin.isLock then
        PopBox:ShowPopTex(self.selectedSkin.Data.source_desc);--主题未解锁 
        return;
    end


    self:onHideManagerBtnClick();
    if self.selectedSkin~= nil then
        if self.selectedSkin.Data.id~=self.bathroom.SkinNow then
            local itemid=self.selectedSkin.itemId;
            GBIns:changeRoomSkin(self.bathroom.selectedBuild.Room.no,itemid,function (data)
                --刷新皮肤
                self.bathroom.selectedBuild.Room.skin=data.skin
                self.bathroom.selectedBuild:RefeshSkin();
                self.bathroom:ChangeBg(data.skin);
            end,function (  )
                logError("切换浴室皮肤失败");
            end)
        end
    end
end


function BathSkinManager:Show(b)
    self.gameObject:SetActive(b);
    if b then
        for i=1, #self.skinList do
            self.skinList[i]:CheckState(self.bathroom.SkinNow); 
        end
    end
end

return BathSkinManager