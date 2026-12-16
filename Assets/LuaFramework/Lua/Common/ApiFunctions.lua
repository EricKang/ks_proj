
function GetDressCfgWithId( dressid )
    -- body
    local DressAll = require("Config.data.Dress");
    local dressAll = DressAll.Dress
    for k,v in pairs(dressAll) do
        if v.id == dressid then
            return v;
        end
    end
    return nil;
end


function GetDressAttr(rank)
    -- body
    local DressAll = require("Config.data.Dress");
    local Attr = DressAll.Attr;

    for k,v in pairs(Attr) do
        if v.id == rank then
            return v.p;
        end 
    end
    return 0;

end

--计算dress 属性 类型， 等级，星级
function CalcDressProp( dressid , orgstar , org_lv ,  gt , rank  , lv , star)
    lv = lv or 0;
    star = star or 0;

    local PanelDic = require("Config.data.Panel");
    local g = require("Config.data.GameConfig");



    local jo = GetDressCfgWithId(dressid);
    
    local attr = GetDressAttr(rank);
    local pcfg = PanelDic[org_lv + lv];
    local gtdata = pcfg[gt]* (g.dress_factor + g.dress_star * g["star_"..(orgstar + star)] / 100)* jo[gt] * attr / (100 * 100 * 100);
    return math.floor(  gtdata );
end


function GetHeroCfgWithID(unitid)
    local Unit = require("Config.data.Unit");

    for k,v in pairs(Unit) do
        if v.id == unitid then
            return v;
        end
    end
    return nil;
end

function CalcHeroProp(unitid, lv , gt,star , add_lv , star2)
    if add_lv == nil or add_lv == -1 then
        add_lv = 0;
    end
    local g = require("Config.data.GameConfig");
    local jo = GetHeroCfgWithID(unitid);


    local PanelDic = require("Config.data.Panel");
    local pcfg = PanelDic[lv+add_lv];
    
    local star_pct = g["star_"..star]
    if star2 ~= nil then
        --gtdata = gtdata + 
        local starup2 = require "Config.data.StarUp2"
        local star2cfg = starup2[star2]
        star_pct = star2cfg.attr_rate
    end
    
    local gtdata = pcfg[gt]*(g.role_factor + g.role_star*star_pct/100)*jo[gt]/(100*100);

    

    return math.floor(gtdata);
end


