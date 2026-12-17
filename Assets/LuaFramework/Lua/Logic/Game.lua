local AsyncUI = require("Utils.AsyncUI")


--require "ServerEnd.json"

json = {};
json.encode = function ( obj )
    local cjson = require "cjson"
    return cjson.encode(obj)
end

json.foreachObj = function ( obj )
    for k,v in pairs(obj) do
        local _type = type(v);
        if _type == "table" then
            json.foreachObj(v)
        elseif _type == "userdata" then
            obj[k] = nil;
        end
    end
end

json.decode = function ( _str )
    local cjson = require "cjson"
    local obj = cjson.decode(_str)
    json.foreachObj(obj);
    return obj
end


require "RetimeEngine/RetimeAPI"
require "Common/functions"
require "Common/ApiFunctions"
local EventDispatcher = require("Common.EventDispatcher")

local MainScene = require("Scenes.MainScene");
local BattleScene = require ("Scenes.BattleScene");
local LoginScene = require "Scenes.LoginScene";
local PVPTestScene = require "Scenes.PVPTestScene"
local LuaResManager = require("Utils.LuaResManager");
local Ver = require("Scenes.BattleScene.Ver");
local GameConfig = require "Config.data.GameConfig"
local UITextTransConfig = require "Config.UITextTransConfig"
local BattleData = require "Scenes.BattleScene.BattleData"
local SkillConfig = import("Config.SkillConfig")
local MsgboxDic = import("Config.MsgboxDic")
--管理器--
Game = {};
local this = Game;

--初始化完成，发送链接服务器信息--
function Game.OnInitOK()
    --print("Game.OnInitOKGame.OnInitOKGame.OnInitOKGame.OnInitOKGame.OnInitOK")
    
    EventDispatcher.instance():addEvent("start_pvp", function (msg)
        -- body
        this.onStartPVP(msg)
    end )
end

function Game.GetVer(tex_ver)
    print("Ver:"..Ver.version())
    tex_ver.text="Ver:"..Ver.version();
end

function Game.SetUIText(tex,id)
    local cfg = UITextTransConfig.instance():getCfgWithId(id)
    if cfg or IS_EDITING then
        if cfg~=nil then
            tex.text=cfg.str;
        end
    end
end

function Game.OnGoInited()
    
end

function Game:OnGoInitedToMain(  )

end
function Game.onStartPVP(msg)
    -- body

    


    
end

function Game.OnMainSceneInited( )
    return AsyncUI.run(function()
    if GameObject.Find("CanvasLoading") ~= nil then
        destroy(GameObject.Find("CanvasLoading"))
    end

    AsyncUI.new(MainScene)

    end)
end

function Game.OnNativeMsg(msg)

    --UnityEngine.Debug.Log("LuaMsg:"..msg)
    local data = json.decode(msg);

    EventDispatcher.instance():dispatchEvent(data.cmd,data);
end

function Game.OnSceneStart( _scenename)
    return AsyncUI.run(function()
    -- body

    print('_scenename:'.._scenename);
    if _scenename == "LoadingScene" then --LoadingScene
        ClearAllAB()
        CollectGC()--清理GC
        ClearBattlePreLoad()

        if EMPTYLOADING then
            EMPTYLOADING = false
            if emptyLoadingFunc ~= nil then
                emptyLoadingFunc()
                emptyLoadingFunc = nil
            end
            return
        end

        --LoadingAnim
        LuaResManager:loadRes( "LoadingAnim" ,"LoadingAnim" , function ( _prefab )
            local parentTrans = getRootPos();

            local _go = newObject( _prefab );

            _go.transform:SetParent(parentTrans);

            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one

            _go:SetActive(true);


            --随机加载图片
            --local tmp_arr = {1,2,3,4,5}
            local tmp_arr = {11}
            if Util.GetRunningPlatform() == "Android" then
                tmp_arr = {1,2,3,4,5}
            end
            local imgName="loading"..tmp_arr[math.random(1, #tmp_arr)];
            local loading_img = _go.transform:GetComponent("Image");
            loadSprite(loading_img, "eventbanner_"..imgName, imgName, "EventBanner");

            loading_img.color = Color(1, 1, 1, 0)
            loading_img:DOFade(1, 0.3);

            local tips_txt = _go.transform:Find("Text"):GetComponent("Text")
            local tps_rand = 40000 + math.random(1, 15);
            local msgcfg = MsgboxDic.instance():getItemCfgWithId(tps_rand)
            if msgcfg ~= nil then
                tips_txt.text = "TIPS:"..msgcfg.text;    
            end
            
            --40015

            coroutine.start(function ()
                -- body
                --ClearAllAB()
                
                --CollectGC()--清理GC
                --随机加载图片


                if not AsyncUI.wait(0.5) then return end;

                --_go.transform:GetComponent("Image").sprite=LG.AssetMgr.LoadAbSprite("eventbanner_"..imgName, imgName, "EventBanner");
                if NEXT_SCENE == "BattleScene" then
                    local data = BattleData.pms
                    if data ~= nil then
                            
                        local loadSkillFile = function(fileName, onfaild)
                            if BattlePreLoad[fileName] == nil and effectExists("skill", fileName) then
                                newEffect("skill", fileName,
                                    function(effectRoot)
                                        if effectRoot then
                                            -- print(fileName .. " exists")
                                            local go = effectRoot
                                            GameObject.DontDestroyOnLoad(go);
                                            go:SetActive(false)
                                            BattlePreLoad[fileName] = go
                                        end
                                    end
                                )
                            end
                        end

                        local checkFile = function(v)
                            local heroId = v.avatarid
                            local skinId = tonumber(v.skinid) or 0
                            local fileName = heroId .. "/"
                        
                            local skill1 = v.skills or {}
                            local skillfix = v.fix_skills or {}
                            local skills = mergeTables(skill1, skillfix)
            
                            for k, v in pairs(skills) do
                                local skillJo = SkillConfig.instance():getConfigWithId(v)
                                if skillJo then
                                    local prefabId = skillJo.prefab or ""
                                    fileName = fileName .. prefabId
                                    if skinId > 0 then
                                        fileName = fileName .. "_" .. skinId
                                    end

                                    --场外机枪塔
                                    if heroId==42001 then
                                        --上边
                                        if v.y <=0 then
                                            fileName=fileName.."_xia"
                                        --下边
                                        elseif v.y >= v.tileManager.gridy  then
                                            fileName=fileName.."_shang"
                                        --左右两边
                                        else
                                            fileName=fileName.."_you"
                                        end
                                        logError(fileName);
                                    end
                                        
                                    loadSkillFile(fileName)
                                    fileName = heroId .. "/"
                                end
                            end
            
                            fileName = heroId .. "/" .. "atk"
                            if skinId > 0 then
                                fileName = fileName .. "_" .. skinId
                            end
            
                            loadSkillFile(fileName)
                        end
                        if data.my_team_pms then

                            for k, v in pairs(data.my_team_pms) do
                                checkFile(v)
                            end
                        end
                        if data.enemy_team_pms then

                            for k, v in pairs(data.enemy_team_pms) do
                                checkFile(v)
                            end
                        end
                    end
                end

                if not AsyncUI.wait(0.5) then return end;

                LuaFramework.RuntimeScenes.Load(NEXT_SCENE);
            end);

        end);

        
    elseif _scenename == "LoginScene" then
        RUNNING_SCENE = AsyncUI.new(LoginScene)
    elseif _scenename == "MainScene" then
        --清空所有的返回键
        DD:EmptyBackBtn();
        RUNNING_SCENE = AsyncUI.new(MainScene)
    elseif _scenename == "BattleScene" then
        --清空所有的返回键
        DD:EmptyBackBtn();
        RUNNING_SCENE = AsyncUI.new(BattleScene)
    elseif _scenename == "PVPTestScene" then
        RUNNING_SCENE = AsyncUI.new(PVPTestScene)
    end


    end)
end

--销毁--
function Game.OnDestroy()

end



