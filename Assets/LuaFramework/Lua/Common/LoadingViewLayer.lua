local LoadingViewLayer = {
	
}
LoadingViewLayer.__index = LoadingViewLayer;

local LuaResManager = require("Utils.LuaResManager");


function LoadingViewLayer.instance()
    if LoadingViewLayer.__instance == nil then
        LoadingViewLayer.__instance = LoadingViewLayer:New(GameObject.Find("GB/GBCVS").transform,nil)
    end
    return LoadingViewLayer.__instance;
end



function LoadingViewLayer:New(parentTrans)
	
	local self = {};    
	setmetatable(self, LoadingViewLayer);
	LuaResManager:loadRes( "loadingview" ,"LoadingView" , function ( _prefab )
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


		
		_ld:SetOnUpdateDelegate(function ()
			self:onUpdate()
		end);
	end)
	
		
        

	return self;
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




return LoadingViewLayer;