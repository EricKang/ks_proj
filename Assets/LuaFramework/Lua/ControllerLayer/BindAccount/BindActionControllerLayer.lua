local AsyncUI = require("Utils.AsyncUI")
local BindActionControllerLayer = {
}

BindActionControllerLayer.__index = BindActionControllerLayer;

local LuaResManager = require("Utils.LuaResManager");
local SDKManager = require("Utils.SDKManager")


local EventDispatcher = require("Common.EventDispatcher")
function BindActionControllerLayer:New(data, parentTransform, onfinished, onloadcomplete)
    local self = {}
    setmetatable(self, BindActionControllerLayer)
    self.data = data
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self._uiClass = BindActionControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.BindAccount.BindActionControllerLayer", AsyncUI.pack(data, parentTransform, onfinished), onloadcomplete)
end

function BindActionControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/BindActionControllerLayer/BindActionControllerLayer"
    }, oncomplete)
end

function BindActionControllerLayer:afterpreload(data, parentTransform, onfinished)




    self.onfinished = onfinished;
    self.data = data
    LuaResManager:loadRes("BindActionControllerLayer",'BindActionControllerLayer'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform
        
        _go.transform:SetParent(parentTransform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one

        self.txt_id = self.transform:Find("txt_id"):GetComponent("Text")


    end, true, false));

    --解除
    --local btn_unbind = self.transform:Find("btn_unbind"):GetComponent("JButton")
    --self.btn_unbind = btn_unbind
    --绑定
    local btn_confirm = self.transform:Find("btn_confirm"):GetComponent("JButton")
    self.btn_confirm = btn_confirm
    --覆盖
    local btn_cover = self.transform:Find("btn_cover"):GetComponent("JButton")
    self.btn_cover = btn_cover
    --继承
    local btn_inherit = self.transform:Find("btn_inherit"):GetComponent("JButton")
    self.btn_inherit = btn_inherit


    local btn_cancel = self.transform:Find("btn_cancel"):GetComponent("JButton")
    
    btn_cancel:SetOnClickLuaCallback(handler(self,self.onCancelClick))

    self.arr_btns = { self.btn_confirm , self.btn_cover ,self.btn_inherit , btn_cancel}
    for k,v in pairs(self.arr_btns) do
        v.gameObject:SetActive(false)
    end
    

    btn_inherit:SetOnClickLuaCallback(handler(self,self.onInheritClick))
    btn_confirm:SetOnClickLuaCallback(handler(self,self.onBindClick))
    btn_cover:SetOnClickLuaCallback(handler(self,self.onCoverClick))

    


    if self.data.bind == 0 then
        local userId = UnityEngine.PlayerPrefs.GetString("UserId", "")
        if userId == "" then
        else
            
        end
        self.txt_id.text = GetUITransTex(11228) ..userId
        self.btn_confirm.gameObject:SetActive(true)
        btn_cancel.gameObject:SetActive(true)

        self.btn_confirm.transform.localPosition = Vector3(250,self.btn_confirm.transform.localPosition.y,0)
        btn_cancel.transform.localPosition = Vector3(-250,btn_cancel.transform.localPosition.y,0)
    else
        self.txt_id.text = GetUITransTex(11229) ..data.bind
        self.btn_inherit.gameObject:SetActive(true)
        self.btn_cover.gameObject:SetActive(true)
        btn_cancel.gameObject:SetActive(true)

        self.btn_inherit.transform.localPosition = Vector3(0,btn_cancel.transform.localPosition.y,0)
        self.btn_cover.transform.localPosition = Vector3(400,btn_cancel.transform.localPosition.y,0)
        btn_cancel.transform.localPosition = Vector3(-400,btn_cancel.transform.localPosition.y,0)
        --self.btn_unbind.gameObject:SetActive(true)

    end

    --inherit

    return self

end

function BindActionControllerLayer:refreshUI( )

end

--绑定
function BindActionControllerLayer:onBindClick()
    --bindToPlatform
    SDKManager.instance():bindToPlatform(self.data.account,0,self.data,AsyncUI.action(function (data)
        if data.code == 0 then
            self:doExit(1)    
        else
            EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
        end
    end, true, false))
end


--覆盖点击
function BindActionControllerLayer:onCoverClick()

    SDKManager.instance():bindToPlatform(self.data.account,1,self.data,AsyncUI.action(function ()
        self:doExit(1)
    end, true, false))
    
end

--继承
function BindActionControllerLayer:onInheritClick()
    --inheritAccount
    --[[

    if self.data.bind == 0 then
        self.txt_id.text = "您要绑定的ID是:"..UnityEngine.PlayerPrefs.GetString("UserId", "")

        self.btn_confirm.gameObject:SetActive(true)
    else
        self.txt_id.text = "您已经绑定的ID是:"..data.bind
        self.btn_inherit.gameObject:SetActive(true)
        self.btn_cover.gameObject:SetActive(true)
        self.btn_unbind.gameObject:SetActive(true)

    end
    ]]
    SDKManager.instance():inheritAccount(self.data.account,self.data,AsyncUI.action(function ()
        self:doExit(1)
    end, true, false))
end

function BindActionControllerLayer:onCancelClick( )
    self:doExit()
end

function BindActionControllerLayer:doExit(rs)
    
    destroy(self.gameObject);
    self.onfinished(rs)
end



AsyncUI.install(BindActionControllerLayer, "ControllerLayer.BindAccount.BindActionControllerLayer", 4, true)
return BindActionControllerLayer