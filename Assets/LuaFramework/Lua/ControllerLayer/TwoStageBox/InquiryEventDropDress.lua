local AsyncUI = require("Utils.AsyncUI")
local InquiryEventDropDress = {
}

InquiryEventDropDress.__index = InquiryEventDropDress;

local LuaResManager = require("Utils.LuaResManager");

local ActiveConfig = require "Config.ActiveConfig"

local DressJoConfig = require "Config.DressConfig"
local ItemDic = import("Config.ItemDic")

local InquiryEventDropDressItem = import(".InquiryEventDropDressItem")

function InquiryEventDropDress:New(onloadcomplete)
    local self = {}
    setmetatable(self, InquiryEventDropDress)

    self._uiClass = InquiryEventDropDress
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.InquiryEventDropDress", AsyncUI.pack(), onloadcomplete)
end

function InquiryEventDropDress:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/InquiryEventDropDress"
    }, oncomplete)
end

function InquiryEventDropDress:afterpreload()



    LuaResManager:loadRes("TwoStage",'InquiryEventDropDress'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform 
        _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one

        local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
        ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
	end, true, false));

    
    self.backBtn = self.transform:Find("close"):GetComponent("JButton")
    self.backBtn:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onBackBtnClick()
    end, true, false));
    

    self.dress={}
    for i=1,4 do
        local go=self.transform:Find("Dress/Mask/List/add"..i).gameObject
        local d=InquiryEventDropDressItem:New(go)
        table.insert( self.dress,d);
    end
    
    
    self:Show(true);

    return self

end

--计算掉落信息
function InquiryEventDropDress:CalculateDrop()

    for i=1,#self.dress do
        self.dress[i].gameObject:SetActive(false);
    end


    local idx=1;
    local addDress={}
    if ActiveConfig:isActiveOpen(ActiveEnum.INV) then
        for k, v in pairs(ActiveConfig.investigate.dress) do
            if addDress[v.dress_id] == nil then
                addDress[v.dress_id]=v.dress_id;
                self.dress[idx].gameObject:SetActive(true);
                self.dress[idx]:Refesh(v.dress_id)
                idx=idx+1
            end
        end
    end


    
end

function InquiryEventDropDress:Show(bool)
    enableUICameraBlur(bool)
    self.gameObject:SetActive(bool);
    if bool then
        self:CalculateDrop();
    end
    if not(bool) then
        
    end

    if bool then
        --返回键注册
        DD:AddBackBtn(AsyncUI.action(function (  )
            self:onBackBtnClick()
        end, true, false));
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end

end


function InquiryEventDropDress:onBackBtnClick()
    self:Show(false);
    destroy(self.gameObject);
end


function InquiryEventDropDress:onDestroy()
end



AsyncUI.install(InquiryEventDropDress, "ControllerLayer.TwoStageBox.InquiryEventDropDress", 1, true)
return InquiryEventDropDress