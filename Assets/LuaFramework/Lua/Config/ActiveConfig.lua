local ActiveConfig = {}
local NetMgr = require("Utils.NetMgr")
local DressConfig = import("Config.DressConfig")
local ShopConfig = import("Config.ShopConfig")
local PurchaseConfig = import("Config.PurchaseConfig")
local ShopTagConfig = import("Config.ShopTagConfig")
local StageConfig = import("Config.StageConfig")
local OfflineQuestDic = require "Config.OfflineQuestConfig"
local PuppetReawrdConfig = import("Config.PuppetRewardConfig")
local ChapterDic = require "Config.ChapterConfig"
local ItemDic = import("Config.ItemDic")
local SkinConfig = import("Config.SkinConfig")
ActiveConfig.VER = -1

--下载活动配置 版本号， 结束回调
function ActiveConfig:downloadConfig(ver, onend)
    --onend();
end

function ActiveConfig:initCfg(onend)
    NetMgr:LockUI()

    LuaFramework.FileUtil.Instance:LoadFile(
        "act.txt",
        function(_data)
            NetMgr:UnLockUI()
            local zone = 8
            if _data == "" then
                ActiveConfig.VER = -1
            else
                xpcall(
                    function()
                        local cfg = json.decode(_data)

                        ActiveConfig.events = cfg.slideImgCfg or {}
                        if #ActiveConfig.events >= 2 then
                            table.sort(
                                ActiveConfig.events,
                                function(a, b)
                                    return a.sort_num < b.sort_num
                                end
                            )
                        end
                        local curLan = getCurrentLan()
                        if isENChannel() then
                            for k, v in pairs(ActiveConfig.events) do
                                if curLan == "English" then
                                    v.tag_tex = v.lan_entag or v.tag_tex
                                    v.btn_tex = v.lan_enbtn or v.btn_tex
                                    v.info = v.lan_endesc or v.info
                                elseif curLan == "Chinese" then
                                    v.tag_tex = v.lan_cntag or v.tag_tex
                                    v.btn_tex = v.lan_cnbtn or v.btn_tex
                                    v.info = v.lan_cndesc or v.info
                                elseif curLan == "Thai" then
                                    v.tag_tex = v.lan_tltag or v.tag_tex
                                    v.btn_tex = v.lan_tlbtn or v.btn_tex
                                    v.info = v.lan_tldesc or v.info
                                end
                            end
                        end
                  

                        
                     --累计充值
                       --[[ local icon_idx = 1
                        if cfg.totalRechargeCfg~=nil then
                            ActiveConfig.totalRechargeCfg = cfg.totalRechargeCfg.quests
                            for k,v in pairs(ActiveConfig.totalRechargeCfg) do
                                v.icon = icon_idx
                                icon_idx = icon_idx+1
                            end
                        --     start_time
                        -- end_time
                         end

                         --]]
                           local icon_idx = 1
                            ActiveConfig.totalRechargeCfg = {}
                            if cfg.totalRechargeCfg~=nil then
                                local scfg = cfg.totalRechargeCfg
                                ActiveConfig.totalRechargeCfg.startTime = scfg.start_time
                                ActiveConfig.totalRechargeCfg.endTime = scfg.end_time
                                ActiveConfig.totalRechargeCfg.quests = scfg.quests
    
                                for k,v in pairs(ActiveConfig.totalRechargeCfg.quests) do
                                    v.icon = icon_idx
                                    icon_idx = icon_idx+1
                                end
                             end
                        
                 

           
                      
                  

                        ActiveConfig.Cfgs = cfg
                  

                        --异兽入侵
                        local bossCfg = ActiveConfig.Cfgs.boss_cfg
                        if isENChannel() and bossCfg and bossCfg.quests then
                            for k, v in pairs(bossCfg.quests) do
                                if curLan == "English" then
                                    v.name = v.lan_enname or v.name
                                    v.qdesc = v.lan_endesc or v.qdesc
                                elseif curLan == "Chinese" then
                                    v.name = v.lan_cnname or v.name
                                    v.qdesc = v.lan_cndesc or v.qdesc
                                elseif curLan == "Thai" then
                                    v.name = v.lan_tlname or v.name
                                    v.qdesc = v.lan_tldesc or v.qdesc
                                end
                            end
                        end

                        --全部配置
                        ActiveConfig.monthSignState = cfg.monthlysign_stae

                        local shop_cfg = cfg.shop_cfg
                        if shop_cfg then
                            ShopConfig.instance(shop_cfg.shop)
                            PurchaseConfig.instance(shop_cfg.purchase)
                            ShopTagConfig.instance(shop_cfg.shopTag)
                        else
                            ShopConfig.instance(nil, true)
                            PurchaseConfig.instance(nil, true)
                            ShopTagConfig.instance(nil, true)
                        end
                        if isENChannel() and shop_cfg.shopRecom then
                            
                            local titleStr = shop_cfg.shopRecom.title
                            local shopRecomCfg = shop_cfg.shopRecom
                            if curLan == "English" then
                                shopRecomCfg.title = shopRecomCfg.lan_entitle or titleStr
                            elseif curLan == "Chinese" then
                                shopRecomCfg.title = shopRecomCfg.lan_cntitle or titleStr
                            elseif curLan == "Thai" then
                                shopRecomCfg.title = shopRecomCfg.lan_tltitle or titleStr
                            end
                            local recomList = shop_cfg.recom_list
                            if recomList then
                                for k, v in pairs(recomList) do
                                    local nameStr = v.name
                                    if curLan == "English" then
                                        v.name = v.lan_enname or nameStr
                                    elseif curLan == "Chinese" then
                                        v.name = v.lan_cnname or nameStr
                                    elseif curLan == "Thai" then
                                        v.name = v.lan_tlname or nameStr
                                    end
                                end
                            end
                        end
                        --]]

                        --新兵考核
                        local xingbing_arr = {}
                        xingbing_arr["xingbing101"] = cfg.xinbingCfg
                        xingbing_arr["xingbing102"] = cfg.xinbingCfg2

                        -- 等级礼包(包含新手礼包)
                        ActiveConfig.xsgiftCfg = {}
                        if cfg.xsgiftCfg ~= nil then
                            for k, v in pairs(cfg.xsgiftCfg) do
                                v.toggles = {}
                                if not string.IsNullOrEmpty(v.par) then
                                    for word in string.gmatch(v.par, "%d+#[%d|]+#?%a*") do
                                        local temp = {}
                                        local arr = string.split(word, "#")

                                        temp.condType = tonumber(arr[1])
                                        temp.condOP = arr[3] or "EQ"
                                        if string.find(arr[2], "|") and arr[3] == nil then
                                            temp.condOP = "OR"
                                        end
                                        if temp.condOP == "OR" then
                                            temp.condValue = {}

                                            local arr2 = string.split(arr[2], "|")
                                            for _k, val in pairs(arr2) do
                                                table.insert(temp.condValue, tonumber(val))
                                            end
                                        else
                                            temp.condValue = tonumber(arr[2])
                                        end

                                        table.insert(v.toggles, temp)
                                    end
                                end
                                table.insert(ActiveConfig.xsgiftCfg, v)
                            end
                        end

                        for xbkey, xinbingCfg in pairs(xingbing_arr) do
                            if xinbingCfg ~= nil then --新兵考核不为空
                                local xingbingcfg_key = "xinbingCfg"
                                local xingbingcfgqst_key = "xinbingQuestCfg"
                                if xbkey == "xingbing102" then
                                    xingbingcfg_key = "xinbingCfg2"
                                    xingbingcfgqst_key = "xinbingQuestCfg2"
                                end
                                ActiveConfig[xingbingcfg_key] = cfg[xingbingcfg_key] --新兵考核
                                ActiveConfig[xingbingcfgqst_key] = {}
                                if ActiveConfig[xingbingcfg_key] ~= "" then
                                    for k2, v2 in ipairs(ActiveConfig[xingbingcfg_key].QuestCfgs) do
                                        v2.Rewards = {}
                                        if v2.rewards ~= "" then
                                            if string.find(v2.rewards, "}{") == nil then
                                                v2.rewards = string.gsub(v2.rewards, "{", "")
                                                v2.rewards = string.gsub(v2.rewards, "}", "")
                                                local Item = JSToItem(v2.rewards)
                                                table.insert(v2.Rewards, Item)
                                            else
                                                local src_arr = string.split(v2.rewards, "}{")
                                                for k3, v3 in pairs(src_arr) do
                                                    v3 = string.gsub(v3, "{", "")
                                                    v3 = string.gsub(v3, "}", "")
                                                    local Item = JSToItem(v3)
                                                    table.insert(v2.Rewards, Item)
                                                end
                                            end
                                        end

                                        if isENChannel() then
                                            local curLan = getCurrentLan()
                                            if curLan == "English" then
                                                v2.name = v2.lan_enname or v2.name
                                                v2.qdesc = v2.lan_endesc or v2.qdesc
                                            elseif curLan == "Chinese" then
                                                v2.name = v2.lan_cnname or v2.name
                                                v2.qdesc = v2.lan_cndesc or v2.qdesc
                                            elseif curLan == "Thai" then
                                                v2.name = v2.lan_tlname or v2.name
                                                v2.qdesc = v2.lan_tldesc or v2.qdesc
                                            end
                                        end

                                        ActiveConfig[xingbingcfgqst_key][v2.cid] = v2
                                    end
                                end
                                ActiveConfig[xingbingcfg_key].startTime = cfg[xingbingcfg_key]["start"]
                                ActiveConfig[xingbingcfg_key].endTime = cfg[xingbingcfg_key]["end"]
                            end
                        end

                        --[[
                    if cfg.xinbingCfg~=nil then 
                        ActiveConfig.xinbingCfg = cfg.xinbingCfg;--新兵考核
                        ActiveConfig.xinbingQuestCfg={};
                        if ActiveConfig.xinbingCfg ~= "" then
                            for k2,v2 in ipairs(ActiveConfig.xinbingCfg.QuestCfgs) do

                                v2.Rewards = {};
                                if v2.rewards ~= "" then
                                    if string.find(v2.rewards , "}{") == nil then
                                        v2.rewards = string.gsub(v2.rewards,'{','')
                                        v2.rewards = string.gsub(v2.rewards,'}','')
                                        local Item = JSToItem(v2.rewards)
                                        table.insert( v2.Rewards, Item)
                                    else
                                        local src_arr = string.split( v2.rewards , '}{' )
                                        for k3,v3 in pairs(src_arr) do
                                            v3 = string.gsub(v3,'{','')
                                            v3 = string.gsub(v3,'}','')
                                            local Item = JSToItem(v3)
                                            table.insert( v2.Rewards, Item)
                                        end
                                    end	
                                end
                                ActiveConfig.xinbingQuestCfg[v2.cid]=v2;
                            end
                        end
                        ActiveConfig.xinbingCfg.startTime = cfg.xinbingCfg["start"];
                        ActiveConfig.xinbingCfg.endTime = cfg.xinbingCfg["end"];
                    end
                    ]]
                        -- 体力下降活动
                        if cfg.stagePhysicDownCfg ~= nil then
                            ActiveConfig.phyDec = {}
                            ActiveConfig.phyDec.startTime = cfg.stagePhysicDownCfg.start_time
                            ActiveConfig.phyDec.endTime = cfg.stagePhysicDownCfg.end_time
                            ActiveConfig.phyDec.usePer = (100 - cfg.stagePhysicDownCfg.red_percent) / 100
                            ActiveConfig.phyDec.types = {}
                            for k, v in pairs(cfg.stagePhysicDownCfg.stage_types) do
                                table.insert(ActiveConfig.phyDec.types, tonumber(v))
                            end
                        else
                            ActiveConfig.phyDec = nil
                        end

                        if cfg.stageDropUpCfg ~= nil then
                            ActiveConfig.rewardUp = {}
                            ActiveConfig.rewardUp.startTime = cfg.stageDropUpCfg.start_time
                            ActiveConfig.rewardUp.endTime = cfg.stageDropUpCfg.end_time
                            ActiveConfig.rewardUp.per = (100 + cfg.stageDropUpCfg.add_percent) / 100
                            ActiveConfig.rewardUp.types = {}
                            for k, v in pairs(cfg.stageDropUpCfg.stage_types) do
                                table.insert(ActiveConfig.rewardUp.types, tonumber(v))
                            end
                        else
                            ActiveConfig.rewardUp = nil
                        end

                        if cfg.dropStageCfg ~= nil and cfg.dropStageCfg ~= "" and type(cfg.dropStageCfg) == "table" then
                            ActiveConfig.extraDrop = {}
                            for k, cfg in pairs(cfg.dropStageCfg) do
                                local temp = {}

                                temp.startTime = cfg.start_time
                                temp.endTime = cfg.end_time
                                temp.stageInfo = {}
                                local stageInfo = nil
                                if type(cfg.zone_stages) == "string" then
                                    if not string.IsNullOrEmpty(cfg.zone_stages) then
                                        stageInfo = json.decode(cfg.zone_stages)
                                    end
                                elseif type(cfg.zone_stages) == "table" then
                                    stageInfo = cfg.zone_stages
                                end

                                temp.stageIds = {}
                                temp.types = {}
                                if stageInfo ~= nil then
                                    for _, v in pairs(stageInfo) do
                                        local tmp = {}
                                        tmp.sid = tonumber(v.id)
                                        tmp.drop = JS2Items(v.drop)
                                        table.insert(temp.stageInfo, tmp)
                                        table.insert(temp.stageIds, tonumber(v.id))
                                        local scfg = StageConfig.instance():getCfgWithId(v.id)
                                        if scfg then
                                            if table.indexOf(temp.types, scfg.stype) == nil then
                                                table.insert(temp.types, scfg.stype)
                                            end
                                        end
                                    end
                                end

                                table.insert(ActiveConfig.extraDrop, temp)
                            end
                        else
                            ActiveConfig.extraDrop = nil
                        end

                        --活动签到
                        if cfg.evenSignCfg then
                            ActiveConfig.evenSignCfg = {}
                            ActiveConfig.evenSignCfg.panel_img = cfg.evenSignCfg.panel_img
                            ActiveConfig.evenSignCfg.rewards = {}
                            ActiveConfig.evenSignCfg.startTime = cfg.evenSignCfg.start_time or 0
                            ActiveConfig.evenSignCfg.endTime = cfg.evenSignCfg.end_time or 0
                            if cfg.evenSignCfg.rw then
                                for i, v in ipairs(cfg.evenSignCfg.rw) do
                                    local item = {}
                                    local s = string.match(v, "%d+|%d+")
                                    local Item = JSToItem(s)
                                    table.insert(ActiveConfig.evenSignCfg.rewards, Item)
                                end
                            end
                        end
                        --创角签到
                        if cfg.createRoleCfg then
                            ActiveConfig.createRoleCfg = {}
                            local act = cfg.createRoleCfg[1]

                            ActiveConfig.createRoleCfg.panel_img = act.panel_img
                            ActiveConfig.createRoleCfg.rewards = {}
                            ActiveConfig.createRoleCfg.start_regday = act.start_regday or 1
                            ActiveConfig.createRoleCfg.end_regday = act.end_regday
                            if act.rewards then
                                ActiveConfig.createRoleCfg.rewards = JS2Items(act.rewards)
                            end
                        end

                        --pvp商店
                        ActiveConfig.asynpvpCfg = cfg.asynpvpCfg
                        if ActiveConfig.asynpvpCfg ~= nil and ActiveConfig.asynpvpCfg.rank_rews then
                            PuppetReawrdConfig.instance(ActiveConfig.asynpvpCfg.rank_rews)
                        else
                            PuppetReawrdConfig.instance(nil, true)
                        end

                        if ActiveConfig.asynpvpCfg ~= nil and ActiveConfig.asynpvpCfg.rew_defend then
                            local singleDefend = {}
                            for k, v in pairs(ActiveConfig.asynpvpCfg.rew_defend) do
                                singleDefend.id = tonumber(k) or 0
                                singleDefend.count = tonumber(v) or 0
                            end
                        end

                        ActiveConfig.VER = cfg.ver
                        ActiveConfig.firstPayCfg = cfg.firstPayCfg --首充奖励
                        ActiveConfig.fundLvCfg = cfg.fundLvCfg --基金
                        ActiveConfig.qichengCfg = cfg.qichengCfg --启程
                        ActiveConfig.junlinCfg = cfg.junlinCfg --君临
                        ActiveConfig.pvp = cfg.pvpCfg
                        --pvp
                        --爬塔
                        ActiveConfig.tower = cfg.towerCfg
                        if ActiveConfig.tower and ActiveConfig.tower.limit_lv then
                            -- SYSLOCK.tower = tonumber(ActiveConfig.tower.limit_lv)
                        end
                        ActiveConfig.towerTime = cfg.TowerOpenTime
                        ActiveConfig.monthCfg = cfg.monthCfg
                        zone = cfg.zone

                        if cfg.dcQuestCfg ~= nil then
                            local inv = cfg.dcQuestCfg
                            local stages = inv.stages or {}
                            local normalStage = {}
                            local secretStage = {}

                            
                            if isENChannel() then
                                for k, v in pairs(inv.dress) do
                                    if curLan == "English" then
                                        v.descr = v.lan_endesc or v.descr
                                    elseif curLan == "Chinese" then
                                        v.descr = v.lan_cndesc or v.descr
                                    elseif curLan == "Thai" then
                                        v.descr = v.lan_tldesc or v.descr
                                    end    
                                end

                                for k, v in pairs(inv.quests) do
                                    if curLan == "English" then
                                        v.name = v.lan_enname or v.name
                                        v.qdesc = v.lan_endesc or v.qdesc
                                    elseif curLan == "Chinese" then
                                        v.name = v.lan_cnname or v.name
                                        v.qdesc = v.lan_cndesc or v.qdesc
                                    elseif curLan == "Thai" then
                                        v.name = v.lan_tlname or v.name
                                        v.qdesc = v.lan_tldesc or v.qdesc
                                    end   
                                end

                                for k, v in pairs(inv.shops) do
                                    if curLan == "English" then
                                        v.title = v.lan_entitle or v.title
                                    elseif curLan == "Chinese" then
                                        v.title = v.lan_cntitle or v.title
                                    elseif curLan == "Thai" then
                                        v.title = v.lan_tltitle or v.title
                                    end  
                                end

                                for k, v in pairs(stages) do
                                    if curLan == "English" then
                                        v.title = v.lan_entitle or v.title
                                    elseif curLan == "Chinese" then
                                        v.title = v.lan_cntitle or v.title
                                    elseif curLan == "Thai" then
                                        v.title = v.lan_tltitle or v.title
                                    end
                                    if v.binfo then
                                        for _, info in pairs(v.binfo) do
                                            if curLan == "English" then
                                                v.sub_title = v.lan_envctitle or v.sub_title
                                                v.content = v.lan_envcdesc or v.content
                                            elseif curLan == "Chinese" then
                                                v.sub_title = v.lan_cnvctitle or v.sub_title
                                                v.content = v.lan_cnvcdesc or v.content
                                            elseif curLan == "Thai" then
                                                v.sub_title = v.lan_tlvctitle or v.sub_title
                                                v.content = v.lan_tlvcdesc or v.content
                                            end
                                        end
                                    end
                                    
                                    for _, stage in pairs(v.zone_stages) do
                                        if curLan == "English" then
                                            v.name = v.lan_enstage or v.name
                                        elseif curLan == "Chinese" then
                                            v.name = v.lan_cnstage or v.name
                                        elseif curLan == "Thai" then
                                            v.name = v.lan_tlstage or v.name
                                        end
                                    end
                                end
                            end

                            for i, v in pairs(stages) do
                                if v.zone_type == 0 then
                                    table.insert(normalStage, v)
                                else
                                    table.insert(secretStage, v)
                                end
                            end

                            local sortFuncN = function(a, b)
                                return a.id < b.id
                            end

                            local sortFuncS = function(a, b)
                                return a.start_time < b.start_time
                            end

                            table.sort(normalStage, sortFuncN)
                            table.sort(secretStage, sortFuncN)
                            sortFuncN = nil
                            sortFuncS = nil

                            ActiveConfig.investigate = {
                                startTime = inv.start_time,
                                endTime = inv.end_time,
                                normalStage = normalStage,
                                secretStage = secretStage,
                                dress = inv.dress or {}, --[dressitem]
                                shop = inv.shops, --[shopitem]
                                quests = inv.quests, --[questItem:]
                                currency = inv.itemid, --[currencyId]
                                lv = inv.limit_lv
                            }
                        else
                            ActiveConfig.investigate = nil
                        end

                        
                        if cfg.specialCommander_cfg ~= nil then
                            
                            local scfg = cfg.specialCommander_cfg

                            if isENChannel() then
                                for k, v in pairs(scfg.quests) do
                                    if curLan == "English" then
                                        v.name = v.lan_enname or v.name
                                        v.qdesc = v.lan_endesc or v.qdesc
                                    elseif curLan == "Chinese" then
                                        v.name = v.lan_cnname or v.name
                                        v.qdesc = v.lan_cndesc or v.qdesc
                                    elseif curLan == "Thai" then
                                        v.name = v.lan_tlname or v.name
                                        v.qdesc = v.lan_tldesc or v.qdesc
                                    end
                                end
                            end

                            local currency={}
                            table.insert( currency, scfg.item_id)
                            if scfg.rewards then
                                table.sort(
                                    scfg.rewards,
                                    function(a, b)
                                        return a.goal_val < b.goal_val
                                    end
                                )
                            end
                            ActiveConfig.specialCommander = {
                                startTime = scfg.start_time,
                                endTime = scfg.end_time,
                                quests = scfg.quests, --[questItem:]
                                rewards = scfg.rewards, --[currencyId]
                                currency = currency, --[currencyId]\
                                pay_itemid = scfg.pay_itemid, --[currencyId]
                                stock_id = scfg.stock_id, --[currencyId]
                            }

                            ActiveConfig.specialCommander.skinStr = nil
                            ActiveConfig.specialCommander.skinId = nil
                            if ActiveConfig.specialCommander.rewards then
                                for k,v in pairs(ActiveConfig.specialCommander.rewards) do
                                    if not string.IsNullOrEmpty(v.rewards2) then
                                        local arr = json.decode(v.rewards2)
                                        for itemId, count in pairs(arr) do
                                            local itemCfg = ItemDic.instance():getItemCfgWithId(itemId)
                                            if itemCfg.type == 20 then
                                                local skinCfg = SkinConfig.instance():getCfgBySkinId(itemCfg.value)
                                                if skinCfg then
                                                    ActiveConfig.specialCommander.skinStr = skinCfg.hero_id .. "_" .. skinCfg.id
                                                    ActiveConfig.specialCommander.skinId = skinCfg.id
                                                end
                                                break
                                            end
                                        end
                                    end
                                end
                            end

                        else
                            ActiveConfig.specialCommander = nil
                        end

                        ActiveConfig.totalConsume = nil
                        if cfg.totalConsumeCfg ~= nil then
                            local scfg = cfg.totalConsumeCfg

                            ActiveConfig.totalConsume = {}
                            ActiveConfig.totalConsume.startTime = scfg.start_time
                            ActiveConfig.totalConsume.endTime = scfg.end_time
                            ActiveConfig.totalConsume.quests = scfg.quests
                        end

                        if cfg.pvpCfg ~= nil then
                            local matchTime = cfg.pvpCfg.match_time
                            if matchTime ~= nil then
                                ActiveConfig.pvp.matchPeriods = {}
                                for i, v in ipairs(matchTime) do
                                    local temp = {}
                                    temp.startTime = v["start"]
                                    temp.endTime = v["end"]
                                    temp.startHour = formatTime(math.floor(v["start"] / 100))
                                    temp.startMinute = formatTime(v["start"] % 100)
                                    temp.endHour = formatTime(math.floor(v["end"] / 100))
                                    temp.endMinute = formatTime(v["end"] % 100)
                                    table.insert(ActiveConfig.pvp.matchPeriods, temp)
                                end
                                ActiveConfig.pvp.match_time = nil
                            end
                        end

                        ActiveConfig.Signs = {}
                        if cfg.signCfg ~= "" then
                            for k2, v2 in pairs(cfg.signCfg) do
                                local Item = JSToItem(v2)
                                table.insert(ActiveConfig.Signs, Item)
                            end
                        end

                        ActiveConfig.TotalSigns = {}
                        if  cfg.cumulasignCfg ~= nil and  cfg.cumulasignCfg ~= "" then
                            --for k2, v2 in ipairs(cfg.cumulasignCfg) do
                            for i=1,#cfg.cumulasignCfg do
                                v2=cfg.cumulasignCfg[i]
                                local it={};
                                local Item = JSToItem(v2.reward)
                                it.item=Item;
                                it.num=v2.cumulative_num;
                                table.insert(ActiveConfig.TotalSigns, it)
                            end
                        end

                        if cfg.expWeekQuestCfg ~= nil and cfg.expWeekQuestCfg ~= "" then
                            ActiveConfig.expWeekQuestCfg = cfg.expWeekQuestCfg
                        end

                        if cfg.goldWeekQuestCfg ~= nil and cfg.goldWeekQuestCfg ~= "" then
                            ActiveConfig.goldWeekQuestCfg = cfg.goldWeekQuestCfg
                        end
                   
                    end,
                    function(msg)
                        ActiveConfig.VER = -1
                        logError(msg)
                    end
                )
                  
            end
                   

            if onend ~= nil then
                onend(zone)
            end
        end
    )
end

function ActiveConfig:getEventDress(id)

    local dress=nil;

    if ActiveConfig:isActiveOpen(ActiveEnum.INV) then
        for k, v in pairs(ActiveConfig.investigate.dress) do
            if v.dress_id == id then
                if dress== nil then
                    dress={};
                end
                table.insert( dress,v )
            end
        end
    end
    return dress;
end

function ActiveConfig:isEventDress(id)
    if ActiveConfig:isActiveOpen(ActiveEnum.INV) then
        for k, v in pairs(ActiveConfig.investigate.dress) do
            if v.dress_id == id then
                return v;
            end
        end
    end
    return nil;
end

--活动商店红点
function ActiveConfig:isHaveRedPointEventShop()
    if ActiveConfig:isActiveOpen(ActiveEnum.INV) then
        local shop = ActiveConfig.investigate.shop

        for k, v in pairs(shop) do
            local PJ = v

            local cost = {}
            for k, v in pairs(PJ.cost) do
                cost.id = tonumber(k)
                cost.count = tonumber(v)
            end

            local limit = PJ.limit_num
            local buyCnt = GBIns:getInvCntByIdAndLimitType(PJ.id, PJ.limit_type)
            local leftTime = PJ.limit_num - buyCnt

            if limit > 0 then
                if (leftTime > 0) then
                    if cost.count==0 then
                        return true;
                    end
                end
            end
        end
    end
    return false;
end

--条件礼包(新手礼包)
function ActiveConfig:getCondGiftCfg()
    local now = GBIns:GetServerTime()
    local list = {}
    for k, v in pairs(ActiveConfig.xsgiftCfg) do
        if v.start_time <= now and v.end_time >= now then
            table.insert(list, v)
        end
    end

    return list
end

function ActiveConfig:getCondGiftCfgById(_id)
    if _id == nil then
        return
    end
    local list = self:getCondGiftCfg()
    for k, v in pairs(list) do
        if tonumber(_id) == tonumber(v.id) then
            return v
        end
    end
    return nil
end

--新兵考核
function ActiveConfig:getXinbingQuestCfg(_type)
    local cfg_key = "xinbingQuestCfg"
    if _type == 102 then
        cfg_key = "xinbingQuestCfg2"
    end
    return ActiveConfig[cfg_key]
end

--新兵考核
function ActiveConfig:getXinbingCfg(_type)
    local cfg_key = "xinbingCfg"
    if _type == 102 then
        cfg_key = "xinbingCfg2"
    end
    return ActiveConfig[cfg_key]
end

function ActiveConfig:getPvpUnlockLevel()
    if ActiveConfig.pvp ~= nil then
        return ActiveConfig.pvp.limit_lv or 0
    else
        return 0
    end
end

function ActiveConfig:getPvpMatchPeriods()
    if ActiveConfig.pvp ~= nil then
        return ActiveConfig.pvp.matchPeriods or {}
    else
        return {}
    end
end

function ActiveConfig:getActiveLv(aEnum)
    if aEnum == ActiveEnum.TOWER then
        return self:getTowerUnlockLevel()
    elseif aEnum == ActiveEnum.INV then
        return self:getInvestigateLv()
    end
end

function ActiveConfig:getTowerUnlockLevel()
    -- if ActiveConfig.tower ~= nil then
    --     return ActiveConfig.tower.limit_lv or 0
    -- else
    --     return 0
    -- end
    return SYSLOCK.tower
end

function ActiveConfig:getInvestigateLv()
    if ActiveConfig.investigate ~= nil then
        return tonumber(ActiveConfig.investigate.lv) or 0
    else
        return 0
    end
end

function ActiveConfig:getTowerOpenTime()
    if ActiveConfig.towerTime == nil or ActiveConfig.towerTime == false then
        return {start_time = 0, end_time = 0}
    else
        return ActiveConfig.towerTime
    end
end

function ActiveConfig:getInvOpenTime()
    if ActiveConfig.investigate == nil then
        return {start_time = 0, end_time = 0}
    else
        return {start_time = ActiveConfig.investigate.startTime, end_time = ActiveConfig.investigate.endTime}
    end
end

function ActiveConfig:getSignCfg()
    -- body
    return ActiveConfig.Signs
end

function ActiveConfig:getTotalSignCfg()
    -- body
    return ActiveConfig.TotalSigns
end

--七日签到
function ActiveConfig:getEventSignCfg()
    return ActiveConfig.evenSignCfg
end

function ActiveConfig:getCreateRoleSignCfg()
    return ActiveConfig.createRoleCfg
end

function ActiveConfig:getShouChongCfg()
    return ActiveConfig.firstPayCfg
end

function ActiveConfig:getJiJinCfg()
    return ActiveConfig.fundLvCfg
end

function ActiveConfig:getQichengCfg()
    return ActiveConfig.qichengCfg.list
end

function ActiveConfig:getJunlinCfg(getAll)
    if getAll == true then
        return ActiveConfig.junlinCfg
    end

    -- if ActiveConfig.JLArr ~= nil then
    --     return ActiveConfig.JLArr
    -- end

    ActiveConfig.JLArr = {}
    if ActiveConfig.junlinCfg == nil then
        return ActiveConfig.JLArr
    end

    local now = GBIns:GetServerTime()

    local canShow = function(data)
        local time_type = data.time_type
        if time_type == 2 then
            return true
        end

        local now = GBIns:GetServerTime()
        if time_type == 1 then
            return now >= (tonumber(data.start_time) or 0) and now <= (tonumber(data.end_time) or 0)
        end

        if time_type == 3 then
            --注册天数
            local regDayLimit = data.reg_days or 0
            local expireTime = GBIns.reg_time + regDayLimit * 24 * 60 * 60
            return now <= expireTime
        end
    end

    local getExpireTime = function(data)
        local time_type = data.time_type
        if time_type == 2 then
            return nil
        end

        local now = GBIns:GetServerTime()
        if time_type == 1 then
            return tonumber(data.end_time)
        end

        if time_type == 3 then
            --注册天数
            local regDayLimit = data.reg_days or 0
            local expireTime = GBIns.reg_time + regDayLimit * 24 * 60 * 60
            return expireTime
        end
    end

    for k, v in pairs(ActiveConfig.junlinCfg) do
        if canShow(v) then
            local tagData = {
                id = v.id,
                desc = v.desc,
                title = v.title,
                banner = v.banner,
                start_time = v.start_time,
                end_time = v.end_time,
                time_type = v.time_type,
                expireTime = getExpireTime(v)
            }
            tagData.list = {}
            for _k, packet in pairs(v.list) do
                if canShow(packet) then
                    local packetExpireTime = getExpireTime(packet)

                    if packetExpireTime ~= nil and tagData.expireTime ~= nil then
                        if packetExpireTime > tagData.expireTime then
                            packetExpireTime = tagData.expireTime
                        end
                    end
                    packet.expireTime = packetExpireTime
                    table.insert(tagData.list, packet)
                end
            end
            if #tagData.list > 0 then
                table.sort(
                    tagData.list,
                    function(a, b)
                        return a.id < b.id
                    end
                )
                table.insert(ActiveConfig.JLArr, tagData)
            end
        end
    end

    table.sort(
        ActiveConfig.JLArr,
        function(a, b)
            local aSort = a.sort or 0
            local bSort = b.sort or 0
            if aSort == bSort then
                return a.id < b.id
            else
                return aSort < bSort
            end
        end
    )

    return ActiveConfig.JLArr
end

function ActiveConfig:getInvestigateCfg()
    return ActiveConfig.investigate
end

--判断实时pvp是否开启
function ActiveConfig:checkIsRealPvpOpen()
    local nowStamp = GBIns:getServerDateStamp()
    local nowDate = getDateTimeStampPoint(nowStamp)
    local dateArr = string.split(nowDate, ".")
    local nowHour = tonumber(getHourByStamp(nowStamp))
    local nowMinute = tonumber(getMinuteByStamp(nowStamp))
    local nowNumber = nowHour * 100 + nowMinute
    local pvpMatchPeriods = ActiveConfig:getPvpMatchPeriods()
    local inMatchPeriod = true
    local nextOpenIndex = 1
    local countOfPeriods = #pvpMatchPeriods
    for i, v in ipairs(pvpMatchPeriods) do
        if nowNumber >= v.startTime and nowNumber < v.endTime then
            inMatchPeriod = true
            break
        elseif nowNumber < v.startTime then
            inMatchPeriod = false
            nextOpenIndex = i
            break
        elseif nowNumber > v.endTime and i == countOfPeriods then
            inMatchPeriod = false
            nextOpenIndex = 1
        end
    end

    return inMatchPeriod, nextOpenIndex
end

--判断远征是否完成
function ActiveConfig:checkIsEnstructFinish()
    if GBIns == nil or GBIns.lx_quest == nil then
        return false
    end
    for i = 1, #GBIns.lx_quest do
        local v = GBIns.lx_quest[i]
        local ts = tonumber(tostring(v.start_time))
        --进行中判断是否已完成
        if ts ~= 0 and v.state == 0 then
            local cfg = OfflineQuestDic.instance():getItemCfgWithId(v.qid)
            if cfg then
                local cost_time = cfg.cost_time
                local serverdt = GBIns:GetServerTime()
                local leftRwTime = cost_time * 60 - (serverdt - v.start_time)
                if leftRwTime <= 0 then
                    return true
                end
            end
        end
        --已完成未领取
        if ts ~= 0 and v.state > 0 then
            return true
        end
    end

    return false
end

--判断新兵考核剩余天数
function ActiveConfig:getXingbingLeftDay(_type)
    local xingbingcfg_key = "xinbingCfg"
    if _type == 102 then
        xingbingcfg_key = "xinbingCfg2"
    end
    local huodong = ActiveConfig[xingbingcfg_key]
    if huodong == nil or huodong == "" then
        return nil
    end

    local LeftDays = 0

    --开服
    if huodong.begin_type == "server" then
        --注册
        LeftDays = huodong.begin_days - GBIns.server_days
    elseif huodong.begin_type == "reg" then
        --其他类型
        LeftDays = huodong.begin_days - GBIns.reg_days
    else
        LeftDays = nil
    end

    return LeftDays
end

--判断活动是否开启
function ActiveConfig:isActiveOpen(aEnum)
    if aEnum == nil then
        return true
    end

    if ActiveConfig.VER == -1 then
        return false
    end

    local now = GBIns:GetServerTime()
    if aEnum == ActiveEnum.XB then
        if ActiveConfig.xinbingCfg ~= nil and ActiveConfig.xinbingCfg ~= "" then
            local LeftDay = ActiveConfig:getXingbingLeftDay()
            if LeftDay == nil then
                if now > (ActiveConfig.xinbingCfg.startTime or 0) and now < (ActiveConfig.xinbingCfg.endTime or 0) then
                    return true
                end
            else
                if LeftDay >= 0 then
                    return true
                else
                    return false
                end
            end
        end
    elseif aEnum == ActiveEnum.ESIGN then
        if ActiveConfig.evenSignCfg ~= nil and ActiveConfig.evenSignCfg ~= "" and now > (ActiveConfig.evenSignCfg.startTime or 0) and now < (ActiveConfig.evenSignCfg.endTime or 0) then
            return true
        end
    elseif aEnum == ActiveEnum.REGSIGN then
        if ActiveConfig.createRoleCfg ~= nil and ActiveConfig.createRoleCfg ~= "" then
            local act = ActiveConfig.createRoleCfg

            local allday = #act.rewards
            if (GBIns.activity.createrole_sign or 9999) >= allday then
                return false
            end

            if act.end_regday ~= nil and act.end_regday ~= 0 then
                if now < GBIns.reg_time + act.end_regday * 24 * 60 * 60 then
                    return true
                end
            else
                return true
            end
        end
    elseif aEnum == ActiveEnum.INV then
        if ActiveConfig.investigate ~= nil and ActiveConfig.investigate ~= "" and now > (ActiveConfig.investigate.startTime or 0) and now < (ActiveConfig.investigate.endTime or 0) then
            return true
        end
    elseif aEnum == ActiveEnum.YY then
        if ActiveConfig.yy ~= nil and ActiveConfig.yy ~= "" and now > (ActiveConfig.yy.startTime or 0) and now < (ActiveConfig.yy.endTime or 0) then
            return true
        end
    elseif aEnum == ActiveEnum.XDL then
        if ActiveConfig.xdl ~= nil and ActiveConfig.xdl ~= "" and now > (ActiveConfig.xdl.startTime or 0) and now < (ActiveConfig.xdl.endTime or 0) then
            return true
        end
    elseif aEnum == ActiveEnum.TOWER then
        local towerTime = ActiveConfig:getTowerOpenTime()
        if now > towerTime.start_time and now < towerTime.end_time then
            return true
        end
    elseif aEnum == ActiveEnum.PHYDEC then
        if ActiveConfig.phyDec ~= nil and ActiveConfig.phyDec ~= "" and now > (ActiveConfig.phyDec.startTime or 0) and now < (ActiveConfig.phyDec.endTime or 0) then
            return true
        end
    elseif aEnum == ActiveEnum.REWARDUP then
        if ActiveConfig.rewardUp ~= nil and ActiveConfig.rewardUp ~= "" and now > (ActiveConfig.rewardUp.startTime or 0) and now < (ActiveConfig.rewardUp.endTime or 0) then
            return true
        end
    elseif aEnum == ActiveEnum.EXTRADROP then
        if type(ActiveConfig.extraDrop) == "table" then
            for k, cfg in pairs(ActiveConfig.extraDrop) do
                local startTime = cfg.startTime or 0
                local endTime = cfg.endTime or 0
                if now > startTime and now < endTime then
                    return true
                end
            end
            return false
        end
    elseif aEnum == ActiveEnum.SC then
        if type(ActiveConfig.specialCommander) == "table" then
            local startTime = ActiveConfig.specialCommander.startTime
            local endTime = ActiveConfig.specialCommander.endTime 
            if now > startTime and now < endTime then
                return true
            else
                return false
            end 
        else
            return false
        end
    elseif aEnum == ActiveEnum.ALLCONSUME then
        if type(ActiveConfig.totalConsume) == "table" then
            local startTime = ActiveConfig.totalConsume.startTime
            local endTime = ActiveConfig.totalConsume.endTime 
            if now > startTime and now < endTime then
                return true
            else
                return false
            end 
        else
            return false
        end
    elseif aEnum == ActiveEnum.ALLCHARGE then
        if type(ActiveConfig.totalRechargeCfg) == "table" then
            local startTime = ActiveConfig.totalRechargeCfg.startTime or 0
            local endTime = ActiveConfig.totalRechargeCfg.endTime  or 0
            if now > startTime and now < endTime then
                return true
            else
                return false
            end 
        else
            return false
        end
    else
        return true
    end

    return false
end

--设置奖励
function ActiveConfig:getRewards(act_cfg)
    if act_cfg.Rewards == nil then
        if act_cfg.rw ~= "" then
            act_cfg.Rewards = {}
            local itemStr = string.split(act_cfg.rw, "][")
            for i, v in ipairs(itemStr) do
                local item = {}
                local s = string.match(v, "%d+|%d+")
                local Item = JSToItem(s)
                table.insert(act_cfg.Rewards, Item)
            end
        else
            act_cfg.Rewards = {}
        end
    end
    return act_cfg.Rewards
end

--获取所有已经开启的轮播图
function ActiveConfig:getAllOpenBanner()
    local cfgs = {}
    --活动轮播按钮
    local events = ActiveConfig.events

    for i, v in pairs(events) do
        --活动开放
        if ActiveConfig:checkIsActCfgOpen(v) then
            table.insert(cfgs, v)
        end
    end

    return cfgs
end

--获取轮播图活动配置
function ActiveConfig:getActCfg(act_key)
    if act_key == "createRoleCfg" then
        return ActiveConfig.createRoleCfg
    end
    return ActiveConfig.Cfgs[act_key]
end

--获取活动开始时间
function ActiveConfig:getStartTime(cfg)
    return cfg["start"] or cfg["start_time"] or cfg["startTime"] or 0
end
--获取活动结束时间
function ActiveConfig:getEndTime(cfg)
    return cfg["end"] or cfg["end_time"] or cfg["endTime"] or 0
end

--判断轮播图活动是否开启
--[[
    act_cfg: 活动key
    act_type: UI板子类型
    act_id: 某些活动关联id
        君临福利： 相关礼包id，判断礼包是否开启，是否购买
]]
function ActiveConfig:checkIsActCfgOpen(act)
    local act_cfg = act.act_key
    local act_type = act.act_type
    local act_id = act.act_id
    local cfg = ActiveConfig:getActCfg(act_cfg)
    local now = GBIns:GetServerTime()
    if cfg and cfg ~= "" then
        --判断是否达到等级
        if act_type == 2 then
            if GBIns:getLv() < SYSLOCK["novice"] then
                return false
            end
        end
        --问卷调查
        --[[if act_type == 6 then
            if GBIns:getLv() < SYSLOCK["wenjuan"] then
                return false
            end
        end
        --]]
        --boss战斗
        if act_type == 7 then
            if GBIns:getLv() < SYSLOCK["boss"] then
                return false
            end
        end

        if not string.IsNullOrEmpty(act_id) then
            if act_cfg == "junlinCfg" then
                local JLArr = ActiveConfig:getJunlinCfg()
                if JLArr ~= nil then
                    for k, tagData in pairs(JLArr) do
                        for _k, pv in pairs(tagData.list) do
                            if pv.id == tonumber(act_id) then
                                return GBIns:IsFirstBuy(pv.id)
                            end
                        end
                    end
                end
                return false
            end
        end

        if act_cfg == "createRoleCfg" then
            local allday = #ActiveConfig:getCreateRoleSignCfg().rewards
            if GBIns.activity.createrole_sign >= allday then
                return false
            end
        end

        --处理特殊的
        local LeftDays = 0
        --开服
        if cfg.begin_type == "server" then
            --注册
            LeftDays = cfg.begin_days - GBIns.server_days
        elseif cfg.begin_type == "reg" then
            --正常时间
            LeftDays = cfg.begin_days - GBIns.reg_days
        else
            LeftDays = nil
        end
        if LeftDays == nil then
            if now > (cfg["start"] or cfg["start_time"] or cfg["startTime"] or 0) and now < (cfg["end"] or cfg["end_time"] or cfg["endTime"] or 0) then
                return true
            end
        else
            if LeftDays >= 0 then
                return true
            else
                return false
            end
        end
    end

    return false
end

--爬塔商店开启时间
function ActiveConfig.shopTimeCheck(func)
    --获取当前开启的商店
    local isOpen = ActiveConfig.checkTowerShopOpen()

    if not isOpen then
        PopBox:ShowPopID(20040)
        return
    end

    if type(func) == "function" then
        func()
    end
end

function ActiveConfig.checkTowerShopOpen()
    local isOpen = false
    local twCfg = ActiveConfig.tower --爬塔配置
    local openCfg = nil
    if twCfg.shopsCfg ~= nil then
        for i = 1, #twCfg.shopsCfg do
            local cfg = twCfg.shopsCfg[i]
            local ds = GBIns:GetServerTime()
            if ds < tonumber(cfg.end_time) and ds > tonumber(cfg.start_time) then
                isOpen = true
                break
            end
        end
    end
    return isOpen
end

--[[
    @desc: 根据活动枚举获取活动配置
    --@aEnum: 
]]
function ActiveConfig:getActCfgByAEnum(aEnum)
    if aEnum == ActiveEnum.PHYDEC then
        return ActiveConfig.phyDec
    elseif aEnum == ActiveEnum.REWARDUP then
        return ActiveConfig.rewardUp
    elseif aEnum == ActiveEnum.EXTRADROP then
        return ActiveConfig.extraDrop
    end
    return nil
end
--[[
    @desc: 根据副本类型判断副本活动是否开启
	--@stype: 副本类型
    @return:
]]
function ActiveConfig:isPveEventOpen(stype)
    local aEnums = {
        ActiveEnum.PHYDEC,
        ActiveEnum.REWARDUP
    }
    for k, v in pairs(aEnums) do
        if ActiveConfig:isPveEventOpenByAEnum(v, stype, false) then
            return true
        end
    end
    return false
end

function ActiveConfig:isPveEventOpenSid(sid)
    local aEnums = {
        ActiveEnum.EXTRADROP
    }
    for k, v in pairs(aEnums) do
        if ActiveConfig:isPveEventOpenByAEnum(v, sid, true) then
            return true
        end
    end
    return false
end
--[[
    @desc: 根据副本类型和活动类型判断副本活动是否开启
    --@aEnum: 活动枚举
    --@stype: 副本类型
    --@checkBySid: 根据副本id判断
    @return:
]]
function ActiveConfig:isPveEventOpenByAEnum(aEnum, stype, checkBySid)
    if ActiveConfig:isActiveOpen(aEnum) then
        local cfg = ActiveConfig:getActCfgByAEnum(aEnum)

        local checkFunc = function(arr, stype)
            if type(stype) == "number" then
                if table.indexOf(arr, stype) ~= nil then
                    return true
                end
            elseif type(stype) == "table" then
                for k, v in pairs(stype) do
                    if table.indexOf(arr, tonumber(v)) ~= nil then
                        return true
                    end
                end
            end

            return false
        end

        if cfg ~= nil and cfg ~= "" then
            if aEnum == ActiveEnum.EXTRADROP then
                local now = GBIns:GetServerTime()

                for k, v in pairs(cfg) do
                    local startTime = v.startTime or 0
                    local endTime = v.endTime or 0
                    if now > startTime and now < endTime then
                        local arr = nil
                        if checkBySid then
                            arr = v.stageIds
                        else
                            arr = v.types
                        end
                        if checkFunc(arr, stype) then
                            return true
                        end
                    end
                end
            else
                if checkFunc(cfg.types, stype) then
                    return true
                end
            end
        end
    end

    return false
end

--爬塔等级检查
function ActiveConfig.lvCheck(func, ...)
    local rescueUnlock = ActiveConfig:getTowerUnlockLevel()
    if GBIns:getLv() < rescueUnlock then
        PopBox:ShowPopIDAddTex(20039, rescueUnlock)
        return
    end

    if func then
        func(...)
    end
end

--爬塔时间检查
function ActiveConfig.timeCheck(func)
    -- print("CHECK TOWER TIME")
    if not ActiveConfig:isActiveOpen(ActiveEnum.TOWER) then
        PopBox:ShowPopID(20040)
        return
    end

    if type(func) == "function" then
        func()
    end
end

--检查pvp商店是否开启
function ActiveConfig.checkPvpShopOpen()

    --[[

    local cfg = ActiveConfig.asynpvpCfg

    if cfg == nil then
        return false
    end

    local isOpen = false
    if cfg.shopsCfg ~= nil then
        for i = 1, #cfg.shopsCfg do
            local cfg = cfg.shopsCfg[i]
            local ds = GBIns:GetServerTime()
            if ds < tonumber(cfg.end_time) and ds > tonumber(cfg.start_time) then
                isOpen = true
                break
            end
        end
    end
    ]]




    local isOpen = true
    local cfg = ShopConfig.instance():getCfgWithId(16)
    if cfg ~= nil and cfg.show == 1 then
        if not string.IsNullOrEmpty(cfg.close) then
            local openTime = 0
            local now = GBIns:GetServerTime()
            local timeZoneD = GBIns.timeZoneD
            if not string.IsNullOrEmpty(cfg.open) then
                local openArr = {}
                for num in string.gmatch(cfg.open, "%d+") do
                    table.insert(openArr, tonumber(num))
                end

                openTime =
                    os.time(
                    {
                        day = tonumber(openArr[3]) or 1,
                        month = tonumber(openArr[2]) or 1,
                        year = tonumber(openArr[1]) or 1970,
                        hour = tonumber(openArr[4]) or 0,
                        minute = tonumber(openArr[5]) or 0,
                        second = tonumber(openArr[6]) or 0
                    }
                ) - timeZoneD
            end

            local closeArr = {}
            for num in string.gmatch(cfg.close, "%d+") do
                table.insert(closeArr, tonumber(num))
            end
            local closeTime =
                os.time(
                {
                    day = tonumber(closeArr[3]) or 1,
                    month = tonumber(closeArr[2]) or 1,
                    year = tonumber(closeArr[1]) or 1970,
                    hour = tonumber(closeArr[4]) or 0,
                    minute = tonumber(closeArr[5]) or 0,
                    second = tonumber(closeArr[6]) or 0
                }
            ) - timeZoneD

            if now < openTime or now > closeTime then
                isOpen = false
            end

        end
    else
        isOpen = false
    end







    return isOpen
end



--检查掉落商店是否开启
function ActiveConfig.checkDropShopOpen()
    local cfg = ActiveConfig.Cfgs["dropShopCfg"]

    if cfg == nil then
        return false
    end

    local isOpen = false
    local ds = GBIns:GetServerTime()
    if ds < tonumber(cfg.end_time) and ds > tonumber(cfg.start_time) then
        isOpen = true
    end

    return isOpen
end


--检查Boss战是否开启
function ActiveConfig.checkBossOpen()
    local cfg = ActiveConfig.Cfgs.boss_cfg

    if cfg == nil then
        return false
    end

    local isOpen = false
    local ds = GBIns:GetServerTime()
    if ds < tonumber(cfg.end_time) and ds > tonumber(cfg.start_time) then
        isOpen = true
    end

    return isOpen
end

--检查是否有掉落商店红点
function ActiveConfig.checkIsHaveDropShopOpenRedPoint()

    if not ActiveConfig.checkDropShopOpen() then
        return false;
    end


    local cfg = ActiveConfig.Cfgs["dropShopCfg"]

    if cfg == nil then
        return false
    end

    local isHave = false


    local buy_state=GBIns.dropShop;
    local itemList=cfg.list;

    for i=1,#itemList do

        local il=itemList[i];

        il.cost2=json.decode(il.cost)
        il.reward2=json.decode(il.reward)

        il.idx=i;
        local canCheckBuy=true;--是否可以检查购买

        if buy_state~= nil and #buy_state>0 then
            for j=1,#buy_state do
                local bs=buy_state[j];
                if bs.id==il.id then

                    local limit_type=il.limit_type;
                    local limit_num=il.limit_num;
                    local buy_state=bs;

                    --全卖完了
                    if limit_type>0 then
                        if buy_state.buy_num>=limit_num then
                            canCheckBuy=false;
                        end
                    end

                end
            end
        end

        if canCheckBuy then
            --检查购买
            --判断数量是否充足
            local isEnough=true;
            for k,v in pairs(il.cost2) do
                local id=tonumber(k);
                local num=GBIns:getItemCountById(id);
                if num<tonumber(v) then
                    isEnough=false;
                end
            end
            if isEnough then
                isHave = true
            end
        end
    end


    return isHave
end

function ActiveConfig.checkIsHaveChaptRewardRedPoint(chaptid,star)
    local ChaptId = chaptid
    local Star = star
    local haveChaptReward = false
    local ChapterJO = ChapterDic.instance():getCfgWithId(ChaptId)
    local gs=string.split(ChapterJO.cond,"|");
    local goals={} 
    for i=1,#gs do
        local g={};
        g.goal_val=tonumber(gs[i]);
        if i==1 then
            g.rewards=ChapterJO.rewards;
        elseif i==2 then
            g.rewards=ChapterJO.rewards2;
        elseif i==3 then
            g.rewards=ChapterJO.rewards3;
        end
        table.insert(goals,g)
    end

    if ChaptId>0 then
        for i=1,3 do
            if Star<goals[i].goal_val  then
                haveChaptReward = false
            elseif not GBIns:CheckGetReward(ChaptId,goals[i].goal_val)  then
                haveChaptReward = true
              break
            else
                haveChaptReward = false    
            end
        end
      end
    
    return haveChaptReward

end

function  ActiveConfig.checkIsHaveHardChaptRewardRedPoint(hardChaptId,hardStar)
    local HardStar = hardStar
    local haveChaptReward =false
    local HardChaptId = hardChaptId
    local ChapterJOHard = ChapterDic.instance():getCfgWithId(HardChaptId)


    if ChapterJOHard==nil then
        return false
    end

    local gs1=string.split(ChapterJOHard.cond,"|");
    local goals1={} 
    for i=1,#gs1 do
        local g1={};
        g1.goal_val=tonumber(gs1[i]);
        if i==1 then
            g1.rewards=ChapterJOHard.rewards;
        elseif i==2 then
            g1.rewards=ChapterJOHard.rewards2;
        elseif i==3 then
            g1.rewards=ChapterJOHard.rewards3;
        end
        table.insert(goals1,g1)
    end

    if  hardChaptId>0 then
       for i=1,3 do
        if HardStar<goals1[i].goal_val  then
            haveChaptReward = false
          elseif not GBIns:CheckGetReward(HardChaptId,goals1[i].goal_val)then
            haveChaptReward = true
            break
          else
            haveChaptReward = false
        end
       end
       
    end
    --print(hardChaptId)
    --print
    return haveChaptReward
end


function ActiveConfig.getChapterStarCount(chapterId)
  
    local cfg = ChapterDic.instance():getCfgWithId(chapterId)
    if cfg ~= nil then
        local stageIds = cfg.StageIds
        local starCount = 0
        for k, v in pairs(stageIds) do
            local st = GBIns:getStageWithSId(v)
            if st ~= nil then
                if st.cond1 > 0 then
                    starCount = starCount + 1
                    if st.cond2 > 0 then
                        starCount = starCount + 1
                    end
                end
            end
        end
        return starCount
    else
        return 0
    end
    
end

--[[
   1.获取全部章节ID配置
   2.获取每章节的条件达成数量
   3.从配置拿到奖励需要达成的数量 10 20 30
   4.对红点激活做判断
]]
function ActiveConfig.getAllReward()
    --1
   local  cfg = ChapterDic.instance().cfgs
   local  show_chapt = {}
   for k,v in pairs(cfg) do
       if v.id<100 then
        table.insert(show_chapt, v.id)
       end
       if v.id>200 and v.id<300 then
        table.insert(show_chapt, v.id)
       end
   end
   table.sort(show_chapt,function(a,b)
    return a<b      
   end)
   
   --local star = ActiveConfig.getChapterStarCount(v)
   --2
   local allStar = {}
   for k,v in pairs(show_chapt) do
       local star = ActiveConfig.getChapterStarCount(v)
       table.insert(allStar,star)
       --print(v)
   end
   --3
   local isHave = false
   local k = 1
   for i=1,#show_chapt do
      --print(allStar[i])
      local chaptJo =  ChapterDic.instance():getCfgWithId(show_chapt[i])
      local gs1=string.split(chaptJo.cond,"|");
      local goals1={} 
      for i=1,#gs1 do
        local g1={};
        g1.goal_val=tonumber(gs1[i]);
        if i==1 then
            g1.rewards=chaptJo.rewards;
        elseif i==2 then
            g1.rewards=chaptJo.rewards2;
        elseif i==3 then
            g1.rewards=chaptJo.rewards3;
        end
        table.insert(goals1,g1)
       end
       --4
       if show_chapt[i]>0 then
        for j = 1,3 do
         if allStar[k]<goals1[j].goal_val  then
            isHave = false
           elseif not GBIns:CheckGetReward(show_chapt[k],goals1[j].goal_val)then
             isHave = true
             break
           else
            isHave = false
         end
      
        end
        if isHave then  
            break
        end
     
      end
      k = k+1
   end
       
   return isHave
   
   --print(#show_chapt)
end


return ActiveConfig
