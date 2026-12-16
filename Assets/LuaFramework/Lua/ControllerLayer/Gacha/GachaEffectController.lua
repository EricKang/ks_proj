local GachaEffectController = {
}

GachaEffectController.__index = GachaEffectController;

local LuaResManager = require("Utils.LuaResManager");

function GachaEffectController:New(parentTransform  ,onfinished) 

    DD.CanClickBackBtn=false;

    local self = {}; 
    setmetatable(self, GachaEffectController); 
    self.onfinished = onfinished;

    newEffect("path", "Assets/LuaFramework/Prefabs/GachaController/GachaEffectController.prefab", function(root)
        self.gameObject = root
        self.transform = root.transform
        root.transform:SetParent(parentTransform)
        root.transform.localScale = Vector3.one
        root.transform.localPosition = Vector3(0, 0, 7000)
    end, function(root, effectObject)
        copyBlackBorder(effectObject.transform)
        self.tr_effect = Util.FindChild(effectObject.transform, "chouka_bg")
        self:ShowAnim()
    end)
    return self;  
end

function GachaEffectController:Show(bool)
    self.gameObject:SetActive(bool);
    if bool then
    	-- GB.UICam.enabled = !b;
    end
    if not(bool) then
        if self.coroutine~= nil then
            coroutine.stop(self.coroutine)
            self.continue=nil
        end
    end
end

function GachaEffectController:ShowAnim()
	self:Show(true);

    self.tr_effect.localPosition = Vector3(0, 0, 0);
    -- self.tr_effect.transform:DOLocalMoveZ(7000, 0):SetDelay(0.45)
    --延时0.6秒执行
    if self.coroutine~= nil then
        coroutine.stop(self.coroutine)
        self.continue=nil
    end
    self.continue=coroutine.start(function ( )
        coroutine.wait(0.6); 
        self:Show(false);
        
        self:onfinished();
    end, self.transform);
end

return GachaEffectController