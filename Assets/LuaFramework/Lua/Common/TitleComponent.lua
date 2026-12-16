TitleComponent = {}

TitleComponent.__index = TitleComponent

--physicalPower, gold, diamond, fragment
function TitleComponent:New(tr_p, tr_g, tr_d, tr_f)
    local self = {}
    setmetatable(self, TitleComponent)

    local notNil = tr_p or tr_g or tr_d or tr_f
    if notNil == nil then
        luaIdePrintErr("all arguments are nil")
        return self
    end

    if tr_p then
        -- self.tr_p = tr_p
        local go_p = tr_p.gameObject
        self.tex_p = go_p:GetComponentInChildren(typeof(UnityEngine.UI.Text))
        -- local btn_p = self.tex_p.gameObject:AddComponent(typeof(LG.JButton))
        -- btn_p:SetOnClickLuaCallback(handler(self, self.onPhysicalClick))
        self.physicalListener = G_EventDispatcher:addEvent("RefreshPhysical", handler(self, self.refreshPhysical))
    end
    
    if tr_g then
        -- self.tr_g = tr_g
        local go_g = tr_g.gameObject
        self.tex_g = go_g:GetComponentInChildren(typeof(UnityEngine.UI.Text))
    end
    
    if tr_d then
        -- self.tr_d = tr_d
        local go_d = tr_d.gameObject
        self.tex_d = go_d:GetComponentInChildren(typeof(UnityEngine.UI.Text))
    end
    
    if tr_f then
        -- self.tr_f = tr_f
        local go_f = tr_f.gameObject
        self.tex_f = go_f:GetComponentInChildren(typeof(UnityEngine.UI.Text))
    end
    local parent = notNil.parent
    
    local ld = parent.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
    
    return self
end

function TitleComponent:onPhysicalClick()
    luaIdePrintWarn("TILECOMPONENT ON PHYSICAL CLICK")
end

function TitleComponent:onDestroy()
    luaIdePrintWarn("on tilecomponent destroy")
    if self.physicalListener then
        G_EventDispatcher:removeEvent(self.physicalListener.ename, self.physicalListener.el)
    end
    self.physicalListener = nil
    self.tex_p = nil
    self.tex_g = nil
    self.tex_d = nil
    self.tex_f = nil
end

function TitleComponent:refreshPhysical()
    if self.tex_p then
        self.tex_p.text = GBIns:getTili()
    end
end

function TitleComponent:refreshGold()
    if self.tex_g then
        self.tex_g.text = GBIns:getGold()
    end
end

function TitleComponent:refreshDiamond( )
    if self.tex_d then
        self.tex_d.text = GBIns:getGem()
    end
end

function TitleComponent:refreshFragment()
    if self.tex_f then
        self.tex_f.text = GBIns:getItemCountById(3601)
    end
end

function TitleComponent:refreshTitle()
    self:refreshGold()
    self:refreshDiamond()
    self:refreshPhysical()
    self:refreshFragment()
end

return TitleComponent
