local AsyncUI = require("Utils.AsyncUI")
local EventDispatcher = require("Common.EventDispatcher")

function handler(obj, method)
    return function(...)
        return method(obj, ...)
    end
end

function string.split(input, delimiter)
    input = tostring(input)
    delimiter = tostring(delimiter)
    if (delimiter == "") then
        return false
    end
    local pos, arr = 0, {}
    -- for each divider found
    for st, sp in function()
        return string.find(input, delimiter, pos, true)
    end do
        table.insert(arr, string.sub(input, pos, st - 1))
        pos = sp + 1
    end
    table.insert(arr, string.sub(input, pos))
    return arr
end

function string.splitCurrency(input)
    local pos = 1
    while true do
        if pos > string.len(input) then
            return
        end
        local tmp = string.sub(input, pos, pos  )
        --print('tmp:'..tmp)
        local tmp_num = tonumber(tmp)
        if tmp_num == nil then
            pos = pos + 1
        else
            pos = pos - 1
            break
        end 
    end
    if pos < 1 then
        pos = 1
    end
    local currency = string.sub(input, pos, pos)
    --print('pos:'..pos)
    --print('currency:'..currency)
    return currency
end

--输出日志--
function log(str)
    Util.Log(str)
end

--设置BGM
function SetBGM(_T)
    AudioManager.Instance:PlayBGM(_T)
    AudioManager.Instance:SetVol()
end

--获取时区
function getLocalTimeZone()
    local now = os.time()
    local timeZone = os.difftime(now, os.time(os.date("!*t", now)))/3600
    local now_time_table = os.date("*t",os.time());
    if now_time_table.isdst then --判断是否夏令时
    -- if timeZone <= 0 then
        timeZone = timeZone + 1
    end
    return timeZone
end

--日志信息
function getDeviceModel()
    if UnityEngine and UnityEngine.SystemInfo then
        return UnityEngine.SystemInfo.deviceModel
    end
    return ""
end
function getDeviceSystem()
    if UnityEngine and UnityEngine.SystemInfo then
        return UnityEngine.SystemInfo.operatingSystem
    end
    return ""
end
function getDeviceMemory()
    if UnityEngine and UnityEngine.SystemInfo then
        return UnityEngine.SystemInfo.systemMemorySize..""
    end
    return ""
end
function getDeviceUdid()
    if UnityEngine and UnityEngine.SystemInfo then
        return UnityEngine.SystemInfo.deviceUniqueIdentifier..""
    end --deviceUniqueIdentifier
    return ""
end
function getENPlatform()
    return "platform"
end

function getMediaid()
    return ""
end


function getCurrentLan()
   --[[
    do
        return "English"
    end--]]
    
    if CURRENT_LAN ~= nil then
        return CURRENT_LAN
    end
    if NativeCenter.GetCurrentLan ~= nil then
        CURRENT_LAN = NativeCenter.Instance:GetCurrentLan()
    else
        CURRENT_LAN = "English"
    end
    return CURRENT_LAN
end


--时间戳转化为时间
function getTimeStamp(t)
    return os.date("%Y%m%d%H", t)
end
--时间戳转化为日期
function getDateTimeStamp(t)
    return os.date("%Y/%m/%d", t)
end
--时间戳转化为日期
function getDateTimeStampPoint(t)
    return os.date("%Y.%m.%d", t)
end

--时间戳转化为日期
function getDateTimeStampPoint2(t)
    return os.date("%Y.%m.%d %H:%M", t)
end

--时间戳转化为日期
function getDateTimeStampTimeHour(t)
    return os.date("%H:%M", t)
end
--时间戳获得小时数
function getHourByStamp(t)
    return tonumber(os.date("%H", t))
end
--时间戳获得分钟数
function getMinuteByStamp(t)
    return tonumber(os.date("%M", t))
end
--小时，分钟，秒数单独格式话
function formatTime(h)
    if h < 10 then
        return "0" .. h
    else
        return "" .. h
    end
end

--卸载所有AB
function ClearAllAB()
    LG.AssetMgr.UnloadAllAb();
    local DontClear = {
        "font.unity3d",
        "logo.unity3d",
        "click.unity3d",
        "atlas_atlas.unity3d",
        "cur.unity3d",
        "twostage.unity3d",
        "loadingview.unity3d",
        "loadinganim.unity3d",
        "newuiassets.unity3d",
        "atlas_heroatlas.unity3d",
        "atlas_skillatlas.unity3d",
        "atlas_itematlas.unity3d"
    }
    resMgr:UnLoadAllAB(DontClear)
end

--清除战斗预加载
function ClearBattlePreLoad()
    for k, v in pairs(BattlePreLoad) do
        if BattleUsed[k] == nil then
            destroy(v)
        end
    end
    table.clearDic(BattlePreLoad)
    table.clearDic(BattleUsed)
end

--清理GC
function CollectGC()
    -- [[
    xpcall(function()
    if Util.GCCollect ~= nil then
        Util.GCCollect();
    end
    end,function()end)
    --]]
end

function timestampToDate(x)
    if x == nil or x == "" then --先判断要转换的数据是否为空，如果为空，直接返回
        return x
    end
    local n = tonumber(x) --把要转换的数据先转成数字类型，如果能转成数字，就去做转格式处理；否则直接返回
    if n then
        local hour = (n - n % (60 * 60)) / (60 * 60) --小时。Java中的除法结果是整数部分，可以直接n/(60*60)就行了，但是Lua的除法结果是保留小数的，所以需要先进行n - n%(60*60) ，再拿此结果去进行除法操作
        local minmills = n % (60 * 60) --除去小时之后，还剩下的所有秒数
        local min = (minmills - minmills % (60)) / (60) --分钟。跟上面的小时的算法一样
        local minStr = tostring(min)
        if min < 10 then
            minStr = "0" .. min
        end
        local sec = n - hour * 60 * 60 - min * 60 --除去小时分钟之后，还剩下的所有秒数
        local secStr = tostring(sec)
        if sec < 10 then
            secStr = "0" .. sec
        end
        return hour .. ":" .. minStr .. ":" .. secStr --分钟数大于等于 10 时，不需要拼接 0
    else
        return x
    end
end

function timestampToDateTime(x)
    if x == nil or x == "" then --先判断要转换的数据是否为空，如果为空，直接返回
        return x
    end
    local n = tonumber(x) --把要转换的数据先转成数字类型，如果能转成数字，就去做转格式处理；否则直接返回
    if n then
        local hour = (n - n % (60 * 60)) / (60 * 60) --小时。Java中的除法结果是整数部分，可以直接n/(60*60)就行了，但是Lua的除法结果是保留小数的，所以需要先进行n - n%(60*60) ，再拿此结果去进行除法操作
        if hour < 10 then
            hour = "0" .. hour
        end
        local minmills = n % (60 * 60) --除去小时之后，还剩下的所有秒数
        local min = (minmills - minmills % (60)) / (60) --分钟。跟上面的小时的算法一样
        local minStr = tostring(min)
        if min < 10 then
            minStr = "0" .. min
        end
        local sec = n - hour * 60 * 60 - min * 60 --除去小时分钟之后，还剩下的所有秒数
        local secStr = tostring(sec)
        if sec < 10 then
            secStr = "0" .. sec
        end

        local times = {}
        times["Hour"] = hour
        times["Min"] = minStr
        times["Sec"] = secStr
        return times
    else
        return x
    end
end

function CloneTable(object)
    local lookup_table = {}
    local function copy(object)
        if type(object) ~= "table" then
            return object
        elseif lookup_table[object] then
            return lookup_table[object]
        end
        local new_table = {}
        lookup_table[object] = new_table
        for key, value in pairs(object) do
            new_table[copy(key)] = copy(value)
        end
        return setmetatable(new_table, getmetatable(object))
    end
    return copy(object)
end

--错误日志--
function logError(str)
    Util.LogError(str)
end

--警告日志--
function logWarn(str)
    Util.LogWarning(str)
end

--查找对象--
function find(str)
    return GameObject.Find(str)
end

function destroy(obj)
    --print(obj.childCount)
    
    obj:SetActive(false)
    GameObject.Destroy(obj,0.3)
end

-- Assign a transparent placeholder immediately; callback receives target and real Sprite.
function loadSprite(target, bundleName, spriteName, folder, oncomplete, onerror)
    LuaFramework.AsyncSprite.Load(target, tostring(bundleName), tostring(spriteName), folder or "", oncomplete, onerror)
end

-- Optional event overlays may legitimately have no second banner.
function loadEventSprite(target, name, oncomplete, onerror)
    name = tostring(name):gsub("^eventbanner_", "")
    loadSprite(target, "eventbanner_" .. name, name, "EventBanner", oncomplete, onerror or function() end)
end
-- Story transitions retain their sequential business code across asynchronous images.
function copySprite(target, source)
    LuaFramework.AsyncSprite.Copy(target, source)
end

function runSpriteSequence(action)
    local thread = coroutine.create(action)
    local ok, message = coroutine.resume(thread)
    if not ok then error(debug.traceback(thread, message)) end
end

function awaitSprite(target, bundleName, spriteName, folder, oncomplete, onerror)
    local thread = coroutine.running()
    assert(thread, "awaitSprite requires runSpriteSequence")
    local function resume(success, message)
        local ok, err = coroutine.resume(thread, success, message)
        if not ok then error(debug.traceback(thread, err)) end
    end
    loadSprite(target, bundleName, spriteName, folder, function(image, sprite)
        if oncomplete then oncomplete(image, sprite) end
        resume(true)
    end, function(image, message)
        if onerror then onerror(image, message) end
        resume(false, message)
    end)
    local success, message = coroutine.yield()
    if not success then error(message) end
end
-- Create a stable empty effect root; all component work belongs in onloadcomplete.
function newEffect(kind, resourceId, oncreated, onloadcomplete, onerror)
    local root = LuaFramework.AsyncEffect.Create(kind, tostring(resourceId))
    if oncreated then oncreated(root) end
    if onloadcomplete or onerror then
        LuaFramework.AsyncEffect.WhenReady(root, onloadcomplete, onerror)
    end
    return root
end

function whenEffectReady(root, oncomplete, onerror)
    LuaFramework.AsyncEffect.WhenReady(root, oncomplete, onerror)
end

function effectExists(kind, resourceId)
    return LuaFramework.AsyncEffect.Exists(kind, tostring(resourceId))
end

function keepEffectChild(root, child)
    LuaFramework.AsyncEffect.KeepChild(root, child)
end

-- Create one stable Spine instance; complete callback runs after resources are ready.
function newSpine(kind, resourceId, oncreated, onloadcomplete)
    local spine = LuaFramework.AsyncSpine.Create(kind, tostring(resourceId))
    if spine == nil then
        return nil
    end
    if oncreated then
        oncreated(spine)
    end
    if onloadcomplete then
        LuaFramework.AsyncSpine.WhenReady(spine, function()
            onloadcomplete(spine)
        end)
    end
    return spine
end
function newObject(prefab)
    local instance = GameObject.Instantiate(prefab)
    LuaFramework.AddressableResources.RetainContent(instance, prefab)
    return AsyncUI.created(instance)
end

--创建面板--
function createPanel(name)
    PanelManager:CreatePanel(name)
end

function child(str)
    return transform:FindChild(str)
end

function subGet(childNode, typeName)
    return child(childNode):GetComponent(typeName)
end

function findPanel(str)
    local obj = find(str)
    if obj == nil then
        error(str .. " is null")
        return nil
    end
    return obj:GetComponent("BaseLua")
end

function getUICamera() --找到ui层
    -- body
    local _go = GameObject.Find("UICam")
    return _go.transform
end

function getHomeCamera()
    local _go = GameObject.Find("HomeCamera")
    return _go.transform
end

blur_num=0;
function enableUICameraBlur(b)
    local blurComponent = getUICamera():GetComponent("SuperBlur")

    if b then

        blur_num=blur_num+1;
    else

        blur_num=blur_num-1;
        if blur_num<0 then
            blur_num=0;
        end
    end

    if blur_num>0  then
        SECOND_LAYER_OPEN = true
        if blurComponent then
            blurComponent.enabled =true;
        end
    else
        SECOND_LAYER_OPEN = false
        if blurComponent then
            blurComponent.enabled =false;
        end
    end

    --[[
    if blurComponent then
        blurComponent.enabled = b
    end
    SECOND_LAYER_OPEN = b
    ]]

   
end


function forceDisableUICameraBlur()
    local blurComponent = getUICamera():GetComponent("SuperBlur")
    blur_num=0;
    blurComponent.enabled =false;
end

function enableHomeCameraBlur(b)
    local blurComponent = getHomeCamera():GetComponent("SuperBlur")
    if blurComponent then
        blurComponent.enabled = b
    end
end

function getRootPos() --找到根目录
    -- body
    local _tr = GameObject.Find("CVS").transform
    return _tr
end

function get3DRootPos()
    local _tr = GameObject.Find("3DCVS").transform
    return _tr
end
function tableToDictionary(tbl)
    -- body
    return Util.TableToDic(tbl)
end

function funcToTweenAction(_func)
    local _tmp = Util.ToTweenCallback(_func)
    return _tmp
end

function funcToSliderChangeFunc(_func)
    return Util.ToSliderChangeCallBack(_func)
end

function LuaFunctionToAttributionChangedDelegate(_func)
    return Util.LuaFunctionToAttributionChangedDelegate(_func)
end

function LuaFunctionToDeferredDeeplinkCallback(_func)
    return Util.LuaFunctionToDeferredDeeplinkCallback(_func)
end

function LuaFunctionToAdjustSessionFailure(_func)
    return Util.LuaFunctionToAdjustSessionFailure(_func)
end

function LuaFunctionToAdjustSessionSuccess(_func)
    return Util.LuaFunctionToAdjustSessionSuccess(_func)
end

function LuaFunctionToAdjustEventFailure(_func)
    return Util.LuaFunctionToAdjustEventFailure(_func)
end

function LuaFunctionToAdjustEventSuccess(_func)
    return Util.LuaFunctionToAdjustEventSuccess(_func)
end

function LuaFunctionToEnjoyLoginCallback(_func)
    return Util.LuaFunctionToEnjoyLoginCallback(_func)
end


function LuaFunctionToEnjoyBuyProductCallback(_func)
    return Util.LuaFunctionToEnjoyBuyProductCallback(_func)
end




function registerSliderChangeFunc(s, _func)
    Util.RegisterSliderChangeFunc(s, funcToSliderChangeFunc(_func))
end

function AddInputFieldEndEditHandler(inputGo, _func)
    Util.AddInputFieldEndEditHandler(inputGo, _func)
end

function copyBlackBorder(_parent,_layer)
    return AsyncUI.run(function()


    --do return end

    local LuaResManager = require("Utils.LuaResManager")
    --[[]]
    LuaResManager:loadRes("Cover","blankborder",function(_prefab)
        -- body
        
        local _go = newObject(_prefab);
        local _go1 = newObject(_prefab);
        --self.gameObject = _go;
        _go.transform:SetParent(_parent)-- = _parent;
        _go1.transform:SetParent(_parent)--;
        
        _go.transform.localPosition = Vector3(-640,0,0)
        _go.transform.localScale = Vector3.one
        _go1.transform.localPosition = Vector3(640,0,0)
        _go1.transform.localScale = Vector3(-1,1,1)
        --_go.transform.localPosition = Vector3.one

        _go.name="BlackBorder1"
        _go1.name="BlackBorder2"

        local tmp = {_go,_go1}
        --if _layer ~= nil then
            for i=1,#tmp do
                local __g = tmp[i]-- _parent.gameObject.layer;
                __g.layer = _parent.gameObject.layer;
            end
        --end

        

    end);


    end)
end

function deleteBlackBorder(_parent)


    local tr1=_parent:Find("BlackBorder1")
    if tr1~= nil then
        destroy(tr1.gameObject)
    end

    local tr2=_parent:Find("BlackBorder2")
    if tr2~= nil then
        destroy(tr2.gameObject)
    end

end

function CreateLuaMPack()
    -- body
    return LuaFramework.LuaMPack.CreateLuaMPack()
end

function CreatePackArray()
    -- body
    return LuaFramework.LuaMPack.CreatePackArray()
end

function ByteToString(batarr)
    return Util.ByteToString(batarr)
end

--判断表中是否存在某值 （表，值）
function TableContains(table, value)
    local ComparTable = {}
    for k, v in pairs(table) do
        ComparTable[v] = true
    end

    if ComparTable[value] ~= nil then
        return true
    else
        return false
    end
end

--移除表中某值 （表，值）
function TableRemove(_table, value)
    for k, v in pairs(_table) do
        if value == v then
            table.remove(_table, k)
        end
    end
end

function TableOneRemove(_table, value)
    for k, v in pairs(_table) do
        if value == v then
            table.remove(_table, k)
            break
        end
    end
end

function SwitchToScene(sceneName,delay_time)
    -- body
    if delay_time == nil then
        delay_time = 0.4
    else
        delay_time = delay_time + 0.4
    end
    
    NEXT_SCENE = sceneName --需要跳转的场景

    -- RUNNING_SCENE = nil
    -- local eventName = {"centerLvUp", "OnSurverFinishLogic", "onSkillChangeHp"}
    -- for k, v in pairs(eventName) do
    --     EventDispatcher.instance():removeAllEventByName(v)
    -- end

    -- print("RUNNING_SCENE IS " .. tostring(RUNNING_SCENE))
    -- EventDispatcher.instance():removeAllTemporaryEvent()

    -- eventName = nil    

    -- snapshotLuaMemory()
    if delay_time == nil then        
        LuaFramework.RuntimeScenes.Load("LoadingScene")
        return
    end
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    coroutine.start(function ()
        if not AsyncUI.wait(delay_time) then return end;
        LG.GB.LockUINum = LG.GB.LockUINum - 1
        LuaFramework.RuntimeScenes.Load("LoadingScene")

        doCollect()
        -- if NEXT_SCENE == "BattleScene" then
        --     if TO_BATTLE_COUNT > 1 then
        --         -- singleObjectSnapshot(TO_BATTLE_COUNT, "BattleScene", RUNNING_SCENE)
        --     end
        --     TO_BATTLE_COUNT = TO_BATTLE_COUNT + 1
        -- end
    end);--锁定UI1秒
end

function destructObj(obj)
    for k, v in pairs(obj) do
        obj[k] = nil
        -- if type(v) == "table" then
        --     destructObj(v)
        -- end
    end
end

local mri = require("Utils.MemoryReferenceInfo_kang")
mri.m_cConfig.m_bAllMemoryRefFileAddTime = false
mri.m_cConfig.m_bSingleMemoryRefFileAddTime = false
mri.m_cConfig.m_bComparedMemoryRefFileAddTime = false

function snapshotMemory(extraStr)    
    collectgarbage("collect")
    mri.m_cMethods.DumpMemorySnapshot("./", extraStr, -1)
end

function singleObjectSnapshot(extraStr, objName, obj)
    collectgarbage("collect")
    mri.m_cMethods.DumpMemorySnapshotSingleObject("./", extraStr, -1, objName, obj)
end

function compareSnapshot(count)
    local file1 = "./LuaMemRefInfo-Single-[" .. count-1 .. "-Before].txt"
    local file2 = "./LuaMemRefInfo-Single-[" .. count .. "-After].txt"
    local extraName = "Compared-" .. count
    mri.m_cMethods.DumpMemorySnapshotComparedFile("./", extraName, -1, file1, file2)
end

function CeilNum(num)
    local dif = num - math.floor(num)
    if dif < 10e-6 then
        return math.floor(num)
    end

    return math.ceil(num)
end

function FloorNum(num)
    local dif = math.ceil(num) - num
    if dif < 10e-6 then
        return math.ceil(num)
    end

    return math.floor(num)
end

function GetPreciseDecimal(nNum, n)
    if type(nNum) ~= "number" then
        return nNum
    end
    n = n or 0;
    n = math.floor(n)
    if n < 0 then
        n = 0;
    end
    local nDecimal = 10 ^ n
    local nTemp = math.floor(nNum * nDecimal);
    local nRet = nTemp / nDecimal;
    return nRet
end

--道具JS转数据
function JSToItem(t)
    local Item = {}
    local str = t
    str = string.match(str, "%d+|%d+")
    str = string.split(str, "|")
    Item["id"] = tonumber(str[1])
    Item["count"] = tonumber(str[2])
    return Item
end

function JS2Items(t)
    local Items = {}
    for itemstr in string.gmatch(t, "%d+|%d+") do
        local item = {}
        local arr = string.split(itemstr,"|")
        item["id"] = tonumber(arr[1])
        item["count"] = tonumber(arr[2])
        table.insert(Items, item)
    end
    return Items
end

--道具JS转数据
function CovertStrToTable(t)
    local Item = {}
    local str = string.gsub(t, "%[", "")
    str = string.gsub(str, "%]", "")
    str = string.split(str, "|")
    Item["k"] = str[1]
    Item["v"] = str[2]
    return Item
end

function JSToItemArr(str)
    local items = {}
    if str ~= nil then
        for w in string.gmatch(str, "%d+|%d+") do
            local sss = string.split(w, "|")
            local iid = tonumber(sss[1])
            local count = tonumber(sss[2])
            local item = {count = count, itemId = iid}
            table.insert(items, item)
        end
    end
    return items
end

--物品哈希映射转换成数组
function itemMap2Arr(map)
    local arr = {}
    for k, v in pairs(map) do
        local item = {count = v, id = tonumber(k)}
        table.insert(arr, item)
    end
    return arr
end

local print = print
local tconcat = table.concat
local tinsert = table.insert
local srep = string.rep
local type = type
local pairs = pairs
local tostring = tostring
local next = next

function print_r(root)
    local cache = {[root] = "."}
    local function _dump(t, space, name)
        local temp = {}
        for k, v in pairs(t) do
            local key = tostring(k)
            if cache[v] then
                tinsert(temp, "+" .. key .. " {" .. cache[v] .. "}")
            elseif type(v) == "table" then
                local new_key = name .. "." .. key
                cache[v] = new_key
                tinsert(temp, "+" .. key .. _dump(v, space .. (next(t, k) and "|" or " ") .. srep(" ", #key), new_key))
            else
                tinsert(temp, "+" .. key .. " [" .. tostring(v) .. "]")
            end
        end
        return tconcat(temp, "\n" .. space)
    end
    print(_dump(root, "", ""))
end

function table.Clear(tab)
    local count = #tab
    for i = count, 1, -1 do
        tab[i] = nil
    end
end

function ConvertToItem(str)
    local item = {}
    if str ~= nil then
        str = string.gsub(str, "{", "")
        str = string.gsub(str, "}", "")
        if string.find(str, "|") == nil then
            table.insert(item, tonumber(str))
        else
            local src_arr = string.split(str, "|")
            for k2, v2 in pairs(src_arr) do
                table.insert(item, tonumber(v2))
            end
        end
    end
    return item
end


function ConvertToItemStr(str)
    local items = {}
    if str ~= nil then
        str = string.gsub(str, "}{", ",")
        str = string.gsub(str, "{", "")
        str = string.gsub(str, "}", "")
        local src_arr = string.split(str, ",")
        for i=1,#src_arr do
            table.insert(items, src_arr[i])
        end
    end
    return items
end

function ConvertToItem2(str)
    local item = {}
    if str ~= nil then
        str = string.gsub(str, "%[", "")
        str = string.gsub(str, "%]", "")
        if string.find(str, "|") == nil then
            table.insert(item, tonumber(str))
        else
            local src_arr = string.split(str, "|")
            for k2, v2 in pairs(src_arr) do
                table.insert(item, tonumber(v2))
            end
        end
    end
    return item
end

function clone(object)
    local lookup_table = {}
    local function copyObj(object)
        if type(object) ~= "table" then
            return object
        elseif lookup_table[object] then
            return lookup_table[object]
        end

        local new_table = {}
        lookup_table[object] = new_table
        for key, value in pairs(object) do
            new_table[copyObj(key)] = copyObj(value)
        end
        return setmetatable(new_table, getmetatable(object))
    end
    return copyObj(object)
end

function table.indexOf(tab, val)
    for k, v in pairs(tab) do
        if v == val then
            return k
        end
    end

    return nil
end

function table.keys(t)
    local ks = {}
    for k, _ in pairs(t) do
        table.insert(ks, k)
    end
    return ks
end

function table.clearDic(dic)
    local ks = table.keys(dic)
    for k, v in ipairs(ks) do
        dic[v] = nil
    end
end

function table.length(t)
    local length = 0
    if type(t) == "table" then
        for _, _ in pairs(t) do
            length = length + 1
        end
    end
    return length
end

function getRequest()
end

function revtab(tab)
    local revtab = {}
    for k, v in pairs(tab) do
        revtab["" .. v] = true
    end
    return revtab
end

function randomTable(tab)

    math.randomseed(os.time())
	for i = 1, #tab do
		local temp = tab[i];
        local randomIndex = math.random(#tab);
        tab[i] = tab[randomIndex];
        tab[randomIndex] = temp;
	end

end

function reverseTable(tab)
	local tmp = {}
	for i = 1, #tab do
		local key = #tab
		tmp[i] = table.remove(tab)
	end

	return tmp
end

function testCalculation(a, b)
    -- body
    return a + b
end

local preLuaSnapshot = nil
function snapshotLuaMemory(sender, menu, value)
    -- 首先统计Lua内存占用的情况
    print("GC前, Lua内存为:", collectgarbage("count"))
    collectgarbage()
    print("GC后, Lua内存为:", collectgarbage("count"))
 
    local snapshot = require "snapshot"
    local curLuaSnapshot = snapshot.snapshot()
    local ret = {}
    local count = 0
    if preLuaSnapshot ~= nil then
        for k,v in pairs(curLuaSnapshot) do
            if preLuaSnapshot[k] == nil then
                count = count + 1
                ret[k] = v
            end
        end
    end
    
    for k, v in pairs(ret) do
        print(k)
        print(v)
    end
    
 
    print ("Lua snapshot diff object count is " .. count)
    preLuaSnapshot = curLuaSnapshot
end

local lastMemoryCount = 0
function doCollect()
    -- print("GC前, Lua内存为:", collectgarbage("count"))
    collectgarbage("collect")
    -- local nowMemoryCount = collectgarbage("count")
    -- print("GC后, Lua内存为:", nowMemoryCount .. "KB")
    -- local dif = nowMemoryCount - lastMemoryCount
    -- print("增加内存为：" .. dif .. "KB")
    -- lastMemoryCount = nowMemoryCount
end

function string.IsNullOrEmpty(str)
    if str == nil or string.trim(str) == "" then
        return true
    end
    return false
end

--注解
function decorator(wrapfunc, func)
    return function(...)
        wrapfunc(func, ...)
    end
end

function timeStampToDay(stamp, delimiter)
    local str = ""
    if delimiter == nil then
        str = os.date("%Y%m%d", tonumber(stamp))
    else
        str = os.date("%Y" .. delimiter .. "%m" .. delimiter .. "%d", tonumber(stamp))
    end
    return str
end

function dateToTimeStamp(date)
    local arr = {}
    for w in string.gmatch(date, "%d+") do
        table.insert(arr, tonumber(w))
    end
    local timeStamp = os.time{year = arr[1] or 1970, month = arr[2] or 1, day = arr[3] or 1, hour = arr[4] or 0, min=arr[5] or 0, sec=arr[6] or 0}
    return timeStamp
end


function timeStampToHour(stamp, delimiter)
    local str = ""
    if delimiter == nil then
        str = os.date("%Y%m%d%H", tonumber(stamp))
    else
        str = os.date("%Y" .. delimiter .. "%m" .. delimiter .. "%d" .. delimiter .. "%H", tonumber(stamp))
    end
    return str
end

function timeStampToHourMin(stamp)
    return os.date("%Y-%m-%d %H:%M", tonumber(stamp))
end


function __G__TRACKBACK__(errorMessage)
    local msg = "----- Lua error begin -----\n"
    msg = msg .. "Lua error: " .. tostring(errorMessage) .. "\n" .."####"
    msg = msg .. debug.traceback("", 2)
    msg = msg .. "\n----- Lua error end -----"
    Debugger.LogError(msg)
    -- errorHandle(errorMessage, msg) -- 日志处理，上传给sentry
end

function GetServerIP()
    if RUNNING_SERVERIP ~= nil then
        return RUNNING_SERVERIP
    end
    local GameConfig = require("Common.GameConfig")
    local addr = GameConfig.API_ADDRESS

    addr = string.gsub(addr, "https://", "") 
    addr = string.gsub(addr, "http://", "") 
    local arr = string.split(addr,":")

    RUNNING_SERVERIP = arr[1]
    return RUNNING_SERVERIP

end
function GetServerPort()
    if RUNNING_SERVERPORT ~= nil then
        return RUNNING_SERVERPORT
    end
    local GameConfig = require("Common.GameConfig")
    local addr = GameConfig.API_ADDRESS

    addr = string.gsub(addr, "https://", "") 
    addr = string.gsub(addr, "http://", "") 
    addr = string.gsub(addr, "/index.php/Api/", "")
    
    local arr = string.split(addr,":")

    RUNNING_SERVERPORT = arr[2]
    return RUNNING_SERVERPORT

end

function isJP()
    do
        -- return true;
        return ACCOUNT_SYS == SysEnum.jp
    end
end

function isCN()
    do
        -- return true;
        return ACCOUNT_SYS == SysEnum.cn
    end
end



function isOversea()
    do 
        return true 
    end
end


function isBiliBili()
    do
        -- return true;
        return ACCOUNT_SYS == SysEnum.bilibili
    end
end

function isENChannel()
    do return true end;

    local GameConfig = require("Common.GameConfig")
    return GameConfig.channel == "EN" or GameConfig.channel == "EN_IOS" or GameConfig.channel == "EN_WH"
end

function isWHChannel()
    do return true end;

    local GameConfig = require("Common.GameConfig")
    return GameConfig.channel == "EN_WH"
end


function isJPChannel()
    local GameConfig = require("Common.GameConfig")
    return GameConfig.channel == "jp" or GameConfig.channel == "jp_ios"
end

function isCnChannel()
    local GameConfig = require("Common.GameConfig")
    return GameConfig.channel == "CnIOSRelease" or GameConfig.channel == "CnAndroidRelease"
end



function isHWChannel()
    
    if UnityEngine.Application.isEditor then
        return false
    end
    if not isCnChannel() then
        return false
    end

    
    local cn_channel = NativeCenter.Instance:ReadMeta("IsChannelName");
    if cn_channel == "huawei" then
        return true
    end

    return false
end
function isVivoChannel()
    
    if UnityEngine.Application.isEditor then
        return false
    end
    if not isCnChannel() then
        return false
    end

    
    local cn_channel = NativeCenter.Instance:ReadMeta("IsChannelName");
    if cn_channel == "vivo" then
        return true
    end

    return false
end
function isYYBChannel()
    
    if UnityEngine.Application.isEditor then
        return false
    end
    if not isCnChannel() then
        return false
    end

    
    local cn_channel = NativeCenter.Instance:ReadMeta("IsChannelName");
    if cn_channel == "ysdk" then
        return true
    end

    return false
end

function isShowCNLaw()

    if isCnBiliBiliChannel() or isVivoChannel() or isYYBChannel() then
        return true
    end

    return false
end

function isXiaomiChannel()
    
    if UnityEngine.Application.isEditor then
        return false
    end
    if not isCnChannel() then
        return false
    end

    
    local cn_channel = NativeCenter.Instance:ReadMeta("IsChannelName");
    if cn_channel == "xiaomi" then
        return true
    end

    return false
end

function isTapChannel()
    if UnityEngine.Application.isEditor then
        return false
    end
    if not isCnChannel() then
        return false
    end
    --[[if NativeCenter.ReadMeta == nil then
        return false
    end]]
    local cn_channel = NativeCenter.Instance:ReadMeta("IsChannelName");
    if cn_channel == "TapTap" then
        return true
    end
    return false
end

--国内B站渠道
function isCnBiliBiliChannel()
    if UnityEngine.Application.isEditor then
        return false
    end
    if not isCnChannel() then
        return false
    end
    --[[if NativeCenter.ReadMeta == nil then
        return false
    end]]
    local cn_channel = NativeCenter.Instance:ReadMeta("IsChannelName");
    if cn_channel == "bilibili" then
        return true
    end
    return false
end

--国内官网渠道
function isCnJYChannel()
    if UnityEngine.Application.isEditor then
        return false
    end
    if not isCnChannel() then
        return false
    end
    --[[if NativeCenter.ReadMeta == nil then
        return false
    end]]
    local cn_channel = NativeCenter.Instance:ReadMeta("IsChannelName");
    if cn_channel == "jy" then
        return true
    end
    return false
end

function isBiliBiliChannel()
    local GameConfig = require("Common.GameConfig")
    return GameConfig.channel == "BiliBili" or GameConfig.channel == "BiliBiliQA" or GameConfig.channel == "BiliBili_ios" or GameConfig.channel == "BiliBili_android" or GameConfig.channel == "BiliBiliIOSRelease" or GameConfig.channel == "BiliBiliAndroidRelease"
end


function isHideQQ()

    if UnityEngine.Application.isEditor then
        return false
    end
    
    if Util.GetRunningPlatform() == "IOS" then
        return true
    end

    if isCnBiliBiliChannel() then
        return false
    end

    if isCnJYChannel() then
        return false
    end

    
    return true

end


function Get_BG_API_ADDRESS()
    local GameConfig = require("Common.GameConfig")
    return GameConfig.BG_API_ADDRESS
end

--[[
    @desc: 获取日服引继码状态 0：(default)引继码尚未填写； 1：引继码已填写
]]
function GetJPSwitchCodeFlag()
    return UnityEngine.PlayerPrefs.GetInt("JPSwitchCodeFlag", 0)
end

function GetUITransTex(id)
    if id == nil then
        return nil
    end
    local UITextTransConfig = require "Config.UITextTransConfig"
    local cfg = UITextTransConfig.instance():getCfgWithId(id)
    if cfg == nil then
        return id
    end
    return cfg.str
end


function timestamp2Common(t)
    local rs = {}
    rs.year = math.floor(t / 86400 / 365)
    rs.month = math.floor((t % (86400*365)) / (86400 * 30))
    rs.day = math.floor(t / 86400)
    rs.hour = math.floor((t % 86400) / 3600)
    rs.minute = math.floor((t % 3600) / 60)
    rs.second = t % 60
    return rs
end

function timestamp2CommonMaxHour(t)
    local rs = {}
    rs.hour = math.floor(t / 3600)
    rs.minute = math.floor((t % 3600) / 60)
    rs.second = t % 60
    return rs
end

function formatNum(t)
    if tonumber(t) < 10 then
        return "0" .. t
    end
    return tostring(t)
end

function getTimeCommonStr(t)
    local rs = timestamp2Common(t)
    
    if rs.day > 0 then
        return string.format(GetUITransTex(10722), rs.day, rs.hour)
    elseif rs.hour > 0 then
        return string.format(GetUITransTex(10723), rs.hour, rs.minute)
    elseif rs.minute >= 0 then
        return string.format(GetUITransTex(10724), rs.minute)
    end
end

function getTimeCommonStr4(t)
    local rs = timestamp2Common(t)
    
    if rs.day > 0 then
        return string.format(GetUITransTex(11244), rs.day, rs.hour)
    elseif rs.hour > 0 then
        return string.format(GetUITransTex(11245), rs.hour, rs.minute)
    elseif rs.minute >= 0 then
        return string.format(GetUITransTex(11246), rs.minute)
    end
end

function getTimeCommonStr2(t)
    local rs = timestamp2Common(t)
    
    if rs.day > 0 then
        return string.format(GetUITransTex(11132), rs.day) 
    elseif rs.hour > 0 then
        return string.format(GetUITransTex(11133), rs.hour)
    elseif rs.minute > 0 then
        return string.format(GetUITransTex(11134), rs.minute)
    elseif rs.second > 0 then
        return string.format(GetUITransTex(11135), rs.minute)
    end
end


function getTimeCommonStr3(t)
    local rs = timestamp2Common(t)
    
    if rs.day > 0 then
        return rs.day..GetUITransTex(10737)
    elseif rs.hour > 0 then
        return rs.hour..GetUITransTex(10736)
    elseif rs.minute > 0 then
        return rs.minute..GetUITransTex(10735)
    elseif rs.second > 0 then
        return "1"..GetUITransTex(10735)
    end
end

function stringToTable(s)
    local tb = {}

    --[[
    UTF8的编码规则：
    1. 字符的第一个字节范围： 0x00—0x7F(0-127),或者 0xC2—0xF4(194-244);
        UTF8 是兼容 ascii 的，所以 0~127 就和 ascii 完全一致
    2. 0xC0, 0xC1,0xF5—0xFF(192, 193 和 245-255)不会出现在UTF8编码中
    3. 0x80—0xBF(128-191)只会出现在第二个及随后的编码中(针对多字节编码，如汉字)
    ]]
    for utfChar in string.gmatch(s, "[%z\1-\127\194-\244][\128-\191]*") do
        table.insert(tb, utfChar)
    end

    return tb
end

-- 获取字符串长度,英文字符为一个单位长, 中文字符为2个单位长
function getUTFLen(s)
    local sTable = stringToTable(s)
    local len = 0
    local charLen = 0

    for i=1,#sTable do
        local utfCharLen = string.len(sTable[i])
        -- 长度大于1可认为为中文
        if utfCharLen > 1 then
            charLen = 2         --将charLen设为1，可获取中文，英文的字符个数，以下举例，将其方法命名为:function getNewUTFLen(s)
        else
            charLen = 1
        end
        -- charLen = 1
        len = len + charLen
    end

    return len
end

-- 获取字符串长度,不管中文，英文一律一个字符为1单位长
function getNewUTFLen(s)
    local sTable = stringToTable(s)
    local len = 0
    local charLen = 0

    for i = 1, #sTable do
        local utfCharLen = string.len(sTable[i])
        if utfCharLen > 1 then
            charLen = 1         -- 修改为1
        else
            charLen = 1
        end

        len = len + charLen
    end

    return len
end

function timeToDate( _time )
    local Y = os.date("%Y", tonumber(_time))
    local M = os.date("%m", tonumber(_time))
    local D = os.date("%d", tonumber(_time))
    local H = os.date("%H", tonumber(_time))
    local m = os.date("%M", tonumber(_time))
    local s = os.date("%S", tonumber(_time))
    
    return {year = tonumber(Y) , month = tonumber(M) , day = tonumber(D) , hour = tonumber(H) , min = tonumber(m) ,sec = tonumber(s) }
end

-- 日期转时间:参数,{year, month, day, hour, min|minute, sec|second}
function dateToTime(osDate)

	local hour = osDate.hour or 0

	local minute = osDate.min or osDate.minute or 0

	local second = osDate.sec or osDate.second or 0

	return os.time{year=osDate.year, month=osDate.month, day=osDate.day, hour=hour, min=minute, sec=second}

end



-- 获取某年某月的天数

function getMonthDays(year, month)

	local time1 = dateToTime({year=year, month=month, day=1})

	local nextYear, nextMonth = year, month + 1

	if nextMonth > 12 then

		nextYear = year + 1

		nextMonth = 1

	end

	local time2 = dateToTime({year=nextYear, month=nextMonth, day=1})

	return math.floor((time2 - time1)/(24*3600))

end

function getDaysBetweenDate(start_time, now_time)



    local leftDays = 0

    if start_time==0 or now_time==0 then
        return leftDays
    end
    

    local nowTb = timeToDate(start_time)
    local endTb = timeToDate(now_time)

    if endTb.year > nowTb.year then
        for i = nowTb.year,endTb.year,1 do
            if i == nowTb.year then
                for month = nowTb.month,12,1 do
                    local monthDays = getMonthDays(nowTb.year, month)
                    if month == nowTb.month then
                        leftDays = monthDays - nowTb.day
                    else
                        leftDays = leftDays  + monthDays
                    end
                end
            elseif i == endTb.year then
                for month = 1,endTb.month,1 do
                    local monthDays = getMonthDays(i, month)
                    if month == endTb.month then
                        leftDays = leftDays + endTb.day
                    else
                        leftDays = leftDays  + monthDays
                    end
                end
            else
                for month =1,12,1 do
                    local monthDays = getMonthDays(i, month)
                    leftDays = leftDays  + monthDays
                end
            end
        end
    else	--比较月
        if endTb.month > nowTb.month then
            for i = nowTb.month,endTb.month,1 do
                local monthDays = getMonthDays(endTb.year, i)
                if i == nowTb.month then
                    leftDays = monthDays - nowTb.day
                elseif i == endTb.month then
                    leftDays = leftDays + endTb.day
                else
                    leftDays = leftDays  + monthDays
                end
            end

        else	--比较日
            leftDays = endTb.day - nowTb.day
        end
    end 
    return leftDays  
end

function mergeTables(...)
    local tabs = {...}
    if not tabs then
        return {}
    end
    local origin = {}
    for i = 1,#tabs do
        if origin then
            if tabs[i] then
                for k,v in pairs(tabs[i]) do
                    table.insert(origin,v)
                end
            end
        end
    end
    return origin
end

function exchangeCoreOpen()
    return isJPChannel()
end

function setLayer(go, num, isAll)
    if isAll then LuaFramework.AsyncEffect.SetLayer(go, num) end
    go.layer = num
    if isAll then
        local tr = go.transform
        for i = 1, tr.childCount do
            local child = tr:GetChild(i - 1).gameObject
            setLayer(child, num, isAll)
        end
    end 
end

function inWhiteList()
    local IDList = {1700115}
    return UnityEngine and UnityEngine.Application.isEditor and GBIns and table.indexOf(IDList, GBIns.id) ~= nil
end

--是否用新的升星系统
function isUseNewCharStarSystem()
    -- do return false end
    return false
    -- return isBiliBili();
end

--是否用新的升星系统
function isUseNewCharSystem()
    -- do return false end
    return true
    -- return isBiliBili();
end

--将大于maxNum的数值改为k
function ResetNumber(num,maxNum)
    -- do return false end

    if num>=maxNum then

        local n=math.floor(num/1000).."k";
        return n
    end

    return num
end

function GetActions(str)
    local acts={};
    local str1=string.split(str, ")");
    for i=1,#str1 do
        if str1[i]~="" then
            local temps=string.split(str1[i], "(")[2];
            local str2=string.split(temps, ",");
            local act=Vector3( tonumber(str2[1]),tonumber(str2[2]),tonumber(str2[3]) )
            table.insert( acts, act)
        end
    end

    return acts

end


function ShakeObj( obj, time, dir)

    --四周晃动
    if (dir == 0) then
        obj.transform:DOShakePosition(time, Vector3(20,20, 0));
    end
    --上下晃动
    if (dir == 1)  then
        obj.transform:DOShakePosition(time, Vector3(0,20,0));
    end
    --左右晃动
    if (dir == 2)  then
        obj.transform:DOShakePosition(time, Vector3(20,0,0));
    end
end

function calculateGachaRate(num)
    local GGameConfig = require "Config.data.GameConfig"
    local dynamicPool = require "Config.data.DynamicPool"
    local dynamic_pool_cond=GGameConfig.dynamic_pool_cond;

    local weight_init=0;
    local weight_add=0;

    local pool = nil
    if isENChannel() then
        pool = dynamicPool[1].PoolDetail
    else
        pool = dynamicPool
    end

    for k, v in pairs(pool) do
        if v.rarity==6 and  v.type==6 then
            weight_init= v.weight_init;
            weight_add= v.weight_add;
        end
    end

    if num>= dynamic_pool_cond then
        return  ((num-dynamic_pool_cond+1)*weight_add+weight_init)/1000
    else
        return  weight_init/1000
    end
end

function readfile(path)
    local file = io.open(path, "r")
    if file then
      local content = file:read("*a")
      io.close(file)
      return content
    end
    return nil
end

function writefile(fileName, content, mode)
    -- local path = cc.FileUtils:getInstance():getWritablePath()
    path = path..filename                 --得到可读写文件的路径

    mode = mode or "w+b"
    local file = io.open(path, mode)
    if file then
      if file:write(content) == nil then return false end
      io.close(file)
      return true
    else
      return false
    end
end