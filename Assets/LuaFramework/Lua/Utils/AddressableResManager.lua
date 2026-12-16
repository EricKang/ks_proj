local AddressableResManager = {}
AddressableResManager.__index = AddressableResManager

local Native = LuaFramework.AddressableResources

function AddressableResManager:New()
    local self = {}
    setmetatable(self, AddressableResManager)
    return self
end

function AddressableResManager:preload(owner, addresses, oncomplete)
    assert(self.id == nil and not self.released, "A UI resource scope can only preload once")
    local ok, result = pcall(
        Native.Preload,
        owner,
        addresses,
        function(success, message)
            if not success then
                self:release()
            end
            oncomplete(success, message)
        end
    )
    if ok then
        self.id = result
    else
        self.released = true
        oncomplete(false, tostring(result))
    end
end

function AddressableResManager:getPrefab(address)
    assert(self.id ~= nil and not self.released, "The UI resource scope is no longer available")
    return Native.GetPrefab(self.id, address)
end

function AddressableResManager:bind(view)
    assert(self.id ~= nil and not self.released, "The UI resource scope is no longer available")
    Native.Bind(self.id, view)
end

function AddressableResManager:release()
    if self.released then
        return
    end
    self.released = true
    if self.id ~= nil then
        Native.Release(self.id)
        self.id = nil
    end
end

return AddressableResManager