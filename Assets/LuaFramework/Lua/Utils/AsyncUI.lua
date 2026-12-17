-- Shared UI continuation and ownership. Prefab reads here only use Addressables.
local A = {}
local Native = LuaFramework.AddressableResources
local Res = require("Utils.AddressableResManager")
local threads = setmetatable({}, {__mode = "k"})
local context = setmetatable({}, {__mode = "k"})
local mainContext
local registry = setmetatable({}, {__mode = "k"})
local loading = 0
local function pack(...) return {n=select("#", ...), ...} end
A.pack = pack
local function current()
    local thread = coroutine.running()
    return thread and context[thread] or mainContext
end
A.current = current

local function gameObject(value)
    if type(value) ~= "userdata" then return nil end
    local ok, go = pcall(function() return value.gameObject end)
    if ok and go then return go end
    return nil
end

local function owner(args)
    for i=1,args.n or #args do
        local go = gameObject(args[i])
        if go then return go end
    end
    local parent = current()
    if parent then
        local go = gameObject(parent.gameObject) or gameObject(parent.transform) or parent._uiOwner
        if go then return go end
    end
    return GameObject.Find("GB/GBCVS") or GameObject.Find("GB") or GameObject.Find("CVS")
end

local function lock(view)
    if view._uiLoading then return end
    view._uiLoading = true
    loading = loading + 1
    require("Utils.NetMgr"):LockUI()
end
local function unlock(view)
    if not view._uiLoading then return end
    view._uiLoading = false
    loading = loading - 1
    require("Utils.NetMgr"):UnLockUI()
end
function A.loadingCount() return loading end

local function pickView(view)
    return gameObject(view.gameObject) or gameObject(view.gameobject) or gameObject(view.transform)
        or gameObject(view.go) or gameObject(view.root) or gameObject(view.canv) or gameObject(view._uiFirstCreated)
end

function A.inherit(view, base)
    for key, value in pairs(base) do view[key] = value end
    view._uiSuper = getmetatable(base)
    return view
end

function A.created(go)
    local view = current()
    if view and view._uiModule and not view._uiFirstCreated then view._uiFirstCreated = go end
    return go
end

local function alive(view)
    if not view then return true end
    if view._uiState == "cancelled" or view._uiState == "failed" then return false end
    if view._uiOwner and tolua and tolua.isnull and tolua.isnull(view._uiOwner) and view._uiState ~= "ready" then return false end
    if view._uiScopes then
        for _,id in ipairs(view._uiScopes) do if not Native.IsAlive(id) then return false end end
    end
    return true
end

function A.step(...)
    local view = current()
    coroutine.step(...)
    return alive(view)
end

function A.wait(...)
    local view = current()
    coroutine.wait(...)
    return alive(view)
end

local function bind(view)
    local go = pickView(view)
    if not go then return end
    for _,id in ipairs(view._uiScopes or {}) do
        if Native.IsAlive(id) then Native.Bind(id, go) end
    end
end

local function fail(view, message)
    if view._uiState == "failed" or view._uiState == "cancelled" then return end
    view._uiState = message == "cancelled" and "cancelled" or "failed"
    view.isPreloading = false
    view._uiError = message
    unlock(view)
    for _,id in ipairs(view._uiScopes or {}) do Native.Release(id) end
    view._uiBack = nil
    local go = pickView(view)
    if go then GameObject.Destroy(go) end
    local waiters = view._uiFailWaiters or {}
    view._uiFailWaiters = {}
    local readyWaiters = view._uiWaiters or {}
    view._uiWaiters = {}
    for _,callback in ipairs(readyWaiters) do callback(false,message) end
    for _,callback in ipairs(waiters) do callback(message) end
    for _,name in ipairs({"_instance","__instance","_ins","_Instance"}) do
        if view._uiClass and view._uiClass[name] == view then view._uiClass[name] = nil end
    end
end
function A.cancel(view) fail(view, "cancelled") end

local function flushHides(hides)
    for _, callback in ipairs(hides or {}) do callback() end
end

function A.deferHide(fn)
    local thread = coroutine.running()
    local info = thread and threads[thread]
    if not info then return fn() end
    info.hides = info.hides or {}
    table.insert(info.hides, A.action(fn, true, false))
end

local function resume(thread, ...)
    local info = threads[thread]
    if not info then return end
    local result = pack(coroutine.resume(thread, ...))
    if not result[1] then
        local message = tostring(result[2])
        for _,view in ipairs(info.initializing or {}) do fail(view, message) end
        local failedView = context[thread]
        if failedView and failedView._uiState == "initializing" then fail(failedView, message) end
        threads[thread],context[thread] = nil,nil
        if not string.find(message, "cancelled", 1, true) then UnityEngine.Debug.LogError(debug.traceback(thread, message)) end
        return
    end
    if coroutine.status(thread) == "dead" then
        threads[thread],context[thread] = nil,nil
        return unpack(result, 2, result.n)
    end
end

function A.run(fn, ...)
    local thread = coroutine.running()
    if thread and threads[thread] then return fn(...) end
    local inherited = current()
    thread = coroutine.create(fn)
    threads[thread] = {initializing={}}
    context[thread] = inherited
    return resume(thread, ...)
end

local function withContext(view, fn, ...)
    local thread = coroutine.running()
    if thread and threads[thread] then
        local previous = context[thread]
        context[thread] = view
        local initializing = view and view._uiState == "initializing"
        if initializing then view._uiActiveCalls = (view._uiActiveCalls or 0) + 1 end
        local result = pack(fn(...))
        if initializing then view._uiActiveCalls = view._uiActiveCalls - 1 end
        context[thread] = previous
        return unpack(result,1,result.n)
    end
    return A.run(function(...)
        return withContext(view, fn, ...)
    end,...)
end

function A.action(fn, mayYield, cleanup)
    local captured = current()
    return function(...)
        if not cleanup and not alive(captured) then return end
        if mayYield then
            local thread = coroutine.running()
            if thread and not threads[thread] then
                -- Keep the ToLua coroutine handle so coroutine.stop still stops its timers.
                local info = {initializing={}}
                threads[thread], context[thread] = info, captured
                local initializing = captured and captured._uiState == "initializing"
                if initializing then captured._uiActiveCalls = (captured._uiActiveCalls or 0) + 1 end
                local result = pack(pcall(fn, ...))
                if initializing then captured._uiActiveCalls = captured._uiActiveCalls - 1 end
                if result[1] then flushHides(info.hides) end
                threads[thread], context[thread] = nil, nil
                if not result[1] then
                    if string.find(tostring(result[2]), "cancelled", 1, true) then return end
                    error(result[2])
                end
                return unpack(result, 2, result.n)
            end
            return withContext(captured, fn, ...)
        end
        local thread = coroutine.running()
        if thread and threads[thread] then return withContext(captured, fn, ...) end
        local previous = mainContext
        mainContext = captured
        local result = pack(pcall(fn,...))
        mainContext = previous
        if not result[1] then error(result[2]) end
        return unpack(result,2,result.n)
    end
end

local function waitReady(view)
    if not view or not view._uiModule then return view end
    if view._uiState == "ready" then return view end
    if view._uiError then error(view._uiError) end
    local thread = coroutine.running()
    assert(thread and threads[thread], "UI readiness must be awaited in an AsyncUI action")
    view._uiWaiters = view._uiWaiters or {}
    table.insert(view._uiWaiters,function(success,message) resume(thread,success,message) end)
    local success,message = coroutine.yield()
    if not success then error(message or "cancelled") end
    return view
end

function A.new(class,...)
    local meta = registry[class] or registry[getmetatable(class)]
    if not meta then return class:New(...) end
    local args = pack(...)
    local previous = args[meta.callbackIndex]
    local thread = coroutine.running()
    local info = thread and threads[thread]
    local hides = info and info.hides
    if info then info.hides = nil end
    local completed,value,waiting
    args[meta.callbackIndex] = function(view)
        if previous then previous(view) end
        flushHides(hides)
        completed,value = true,view
        if waiting then resume(thread,view) end
    end
    args.n = math.max(args.n,meta.callbackIndex)
    local view
    if meta.colon then view = class.New(class,unpack(args,1,args.n))
    else view = class.New(unpack(args,1,args.n)) end
    if completed then return value end
    if not(thread and threads[thread]) then return view end
    waiting = true
    view._uiFailWaiters = view._uiFailWaiters or {}
    table.insert(view._uiFailWaiters,function(message) resume(thread,nil,message) end)
    local result,message = coroutine.yield()
    if not result then error(message or "cancelled") end
    return result
end

function A.await(register)
    local thread = coroutine.running()
    assert(thread and threads[thread], "AsyncUI.await requires an AsyncUI action")
    local completed, result, waiting
    local function done(...)
        if completed then return end
        completed, result = true, pack(...)
        if waiting then resume(thread, result) end
    end
    register(done)
    if completed then return unpack(result, 1, result.n) end
    waiting = true
    local view = current()
    local cancelled = function(message) resume(thread, nil, message) end
    local failures
    if view then
        view._uiFailWaiters = view._uiFailWaiters or {}
        failures = view._uiFailWaiters
        table.insert(failures, cancelled)
    end
    local values, message = coroutine.yield()
    if failures then
        for i, callback in ipairs(failures) do
            if callback == cancelled then table.remove(failures, i); break end
        end
    end
    if not values then error(message or "cancelled") end
    return unpack(values, 1, values.n)
end

function A.instance(class, method, colon, ...)
    local thread = coroutine.running()
    local info = thread and threads[thread]
    local hides = info and info.hides
    if info then info.hides = nil end
    local view
    if colon then view=class[method](class,...) else view=class[method](...) end
    waitReady(view)
    flushHides(hides)
    return view
end

function A.preload(view, addresses, oncomplete)
    view.isPreloading = true
    lock(view)
    local resources = Res:New()
    view.resources = resources
    local parent = view._uiParent
    if parent and parent._uiState == "initializing" then
        local id = Native.TryPreloadCached(view._uiOwner, addresses)
        if id ~= 0 then
            resources.id = id
            table.insert(view._uiScopes,id)
            oncomplete()
            return
        end
    end
    if #addresses == 0 then
        Native.NextFrame(function()
            if alive(view) then oncomplete() else fail(view,"cancelled") end
        end)
        return
    end
    resources:preload(view._uiOwner,addresses,function(success,message)
        if not success then
            fail(view,message)
            if message ~= "cancelled" then UnityEngine.Debug.LogError(view._uiModule .. ": " .. message) end
            return
        end
        oncomplete()
    end)
    if resources.id then table.insert(view._uiScopes,resources.id) end
end

local function flushBack(view)
    local pending = view._uiBack or {}
    view._uiBack = nil
    local go = pickView(view)
    if go and not go.activeInHierarchy then return end
    for _,entry in ipairs(pending) do entry.dd:AddBackBtn(entry.callback) end
end

function A.begin(view,module,args,oncomplete)
    view._uiModule = module
    view._uiParent = current()
    view._uiOwner = owner(args)
    view._uiScopes,view._uiWaiters,view._uiBack = {},{},{}
    view._uiState = "loading"
    view.onloadcomplete = oncomplete
    view:preload(function()
        if not alive(view) then fail(view,"cancelled");return end
        local watch
        watch = function()
            if view._uiState ~= "initializing" then return end
            if not alive(view) then fail(view, "cancelled"); return end
            Native.NextFrame(watch)
        end
        Native.NextFrame(watch)
        withContext(view,function()
            local thread=coroutine.running()
            local info=threads[thread]
            view._uiState="initializing"
            view._uiInitThread=thread
            table.insert(info.initializing,view)
            view:afterpreload(unpack(args,1,args.n))
            local deadline = UnityEngine.Time.realtimeSinceStartup + 120
            while (#view._uiScopes > 0 and not pickView(view)) or (view._uiActiveCalls or 0) > 0 do
                if UnityEngine.Time.realtimeSinceStartup > deadline then
                    error("UI initialization timed out: " .. module)
                end
                A.await(function(done) Native.NextFrame(done) end)
            end
            bind(view)
            view._uiState="ready"
            view.isPreloading=false
            unlock(view)
            table.remove(info.initializing)
            local callback=view.onloadcomplete
            view.onloadcomplete=nil
            if callback then callback(view) end
            local waiters=view._uiWaiters
            view._uiWaiters={}
            view._uiFailWaiters={}
            for _,waiter in ipairs(waiters) do waiter(true) end
            flushBack(view)
        end)
    end)
    return view
end

function A.captureBack(dd, callback)
    local view=current()
    if not view or not view._uiBack then return false end
    table.insert(view._uiBack,{dd=dd,callback=callback})
    return true
end
function A.captureBackPop()
    local view=current()
    if not view or not view._uiBack then return false end
    if #view._uiBack>0 then table.remove(view._uiBack) end
    return true
end

function A.install(class,module,callbackIndex,colon)
    registry[class]={module=module,callbackIndex=callbackIndex,colon=colon}
    for name,fn in pairs(class) do
        if type(fn)=="function" and name~="New" and name~="preload" and name~="afterpreload"
            and name~="instance" and name~="Instance" and name~="getInstance"
            and name~="AddBackBtn" and name~="DelOneBackBtn" and name~="EmptyBackBtn" and name~="InvokBackBtn" then
            local method,methodName=fn,name
            class[name]=function(self,...)
                if type(self)~="table" or not self._uiModule then return A.run(method,self,...) end
                local cleanup=methodName=="onDestroy" or methodName=="OnDestroy" or methodName=="release"
                if cleanup and self._uiState ~= "ready" and coroutine.running() ~= self._uiInitThread then A.cancel(self); return end
                if not cleanup and not alive(self) then return end
                local thread=coroutine.running()
                if self._uiState~="ready" and thread~=self._uiInitThread and string.find(string.lower(methodName),"update") then return end
                local canEnter = cleanup or self._uiState == "ready" or
                    self._uiState == "initializing" and (current() == self or self._uiModule == "Scenes.DontDestroy")
                if not canEnter then
                    return A.run(function(...)
                        waitReady(self)
                        return withContext(self, method, self, ...)
                    end, ...)
                end
                return withContext(self, method, self, ...)
            end
        end
    end
end

function A.resolve(group,name) return Native.ResolveUI(tostring(group),tostring(name)) end
function A.atlas(name) return Native.ResolveAtlas(tostring(name)) end

local function cached(view,address)
    if view then
        for _,id in ipairs(view._uiScopes or {}) do
            local value=Native.FindPrefab(id,address)
            if value then return value end
        end
    end
    return nil
end

local function loadAddress(address,oncomplete)
    local view=current()
    local prefab=cached(view,address)
    if prefab then return oncomplete(prefab) end
    local thread=coroutine.running()
    if not(thread and threads[thread]) then
        return A.run(function() return loadAddress(address,oncomplete) end)
    end
    local transient=not view
    if transient then
        view={_uiModule="shared-resource",_uiState="ready",_uiOwner=owner({n=0}),_uiScopes={}}
        context[thread]=view
    end
    local borrowed = Native.TryPreloadCached(view._uiOwner or owner({n=0}), {address})
    if borrowed ~= 0 then
        table.insert(view._uiScopes, borrowed)
        local result = pack(oncomplete(Native.GetPrefab(borrowed, address)))
        bind(view)
        if transient then context[thread] = nil end
        return unpack(result, 1, result.n)
    end
    local resources=Res:New()
    local requestLoading = {}
    lock(requestLoading)
    resources:preload(view._uiOwner or owner({n=0}),{address},function(success,message)
        resume(thread,success,message)
    end)
    if resources.id then table.insert(view._uiScopes,resources.id) end
    local success,message=coroutine.yield()
    unlock(requestLoading)
    if not success then error(message) end
    local result=pack(oncomplete(resources:getPrefab(address)))
    bind(view)
    if transient then context[thread]=nil end
    return unpack(result,1,result.n)
end

function A.loadContent(path,oncomplete)
    return loadAddress(Native.ResolveContent(path),oncomplete)
end

function A.loadRes(group,name,oncomplete)
    return loadAddress(A.resolve(group,name),oncomplete)
end
function A.loadAtlas(name,oncomplete)
    return loadAddress(A.atlas(name),oncomplete)
end
function A.change(name)
    local prefab
    loadAddress(Native.ResolveChange(tostring(name)),function(value) prefab=value end)
    return prefab
end
function A.loadPrefabs(group,names,oncomplete)
    local values={Length=#names}
    for i,name in ipairs(names) do
        A.loadRes(group,name,function(prefab) values[i-1]=prefab end)
    end
    return oncomplete(values)
end

return A
