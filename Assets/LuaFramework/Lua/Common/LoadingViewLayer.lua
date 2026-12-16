local AsyncUI = require("Utils.AsyncUI")
local LoadingViewLayer = {
	
}
LoadingViewLayer.__index = LoadingViewLayer;

local LuaResManager = require("Utils.LuaResManager");


function LoadingViewLayer.instance()
    if LoadingViewLayer.__instance == nil then
        LoadingViewLayer.__instance = LoadingViewLayer:New(GameObject.Find("GB/GBCVS").transform,nil)
    end
    return LoadingViewLayer.__instance
end



function LoadingViewLayer:New(parentTrans, onloadcomplete)
    local self = {}
    setmetatable(self, LoadingViewLayer)
    self.parentTrans = parentTrans
    self._uiClass = LoadingViewLayer
    return AsyncUI.begin(self, "Common.LoadingViewLayer", AsyncUI.pack(parentTrans), onloadcomplete)
end

function LoadingViewLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/loadingview/LoadingView"
    }, oncomplete)
end

function LoadingViewLayer:afterpreload(parentTrans)
	


	LuaResManager:loadRes( "loadingview" ,"LoadingView" , AsyncUI.action(function ( _prefab )
        -- body
        local _go = newObject( _prefab );

        _go.transform:SetParent(parentTrans);

        _go.transform.localPosition = Vector3(0,-100,0)
        _go.transform.localScale = Vector3.one

        self.gameObject = _go;
        self.gameObject:SetActive(true);

        _go.transform:SetAsLastSibling();
        --onend();
		--LuaDelegateBehavior
		
		local _ld = _go:GetComponent('LuaDelegateBehavior');


		
		_ld:SetOnUpdateDelegate(AsyncUI.action(function ()
			self:onUpdate()
		end, true, false));
	end, true, false))
	
		
        

	return self

end

function LoadingViewLayer:onUpdate()
	-- body

	--print("onUpdate 1");
	--播放动画
	if LOADING_NUM > 0 then
		self.gameObject.transform.localPosition = self.gameObject.transform.localPosition + (Vector3.zero - self.gameObject.transform.localPosition)/10;
	else
		self.gameObject.transform.localPosition = self.gameObject.transform.localPosition + (Vector3(0,-220,0) - self.gameObject.transform.localPosition)/10;
	end

end





AsyncUI.install(LoadingViewLayer, "Common.LoadingViewLayer", 2, true)
return LoadingViewLayer