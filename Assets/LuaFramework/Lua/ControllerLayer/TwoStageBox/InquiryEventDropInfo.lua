local AsyncUI = require("Utils.AsyncUI")
local InquiryEventDropInfo = {
}

InquiryEventDropInfo.__index = InquiryEventDropInfo;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local ActiveConfig = require "Config.ActiveConfig"

local DressJoConfig = require "Config.DressConfig"
local ItemDic = import("Config.ItemDic")

function InquiryEventDropInfo:New(onloadcomplete)
    local self = {}
    setmetatable(self, InquiryEventDropInfo)

    self._uiClass = InquiryEventDropInfo
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.InquiryEventDropInfo", AsyncUI.pack(), onloadcomplete)
end

function InquiryEventDropInfo:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/InquiryEventDropInfo"
    }, oncomplete)
end

function InquiryEventDropInfo:afterpreload()



    LuaResManager:loadRes("TwoStage",'InquiryEventDropInfo'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform 
        _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one

        local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
        ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
	end, true, false));

    
    self.backBtn = self.transform:Find("close"):GetComponent("JButton")
    self.backBtn:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onBackBtnClick()
    end, true, false));
    

    self.droptxt={}
    self.droplist={};
    for j=1,3 do
        local txt=self.transform:Find("title"..j.."/t"):GetComponent("Text");
        table.insert( self.droptxt, txt )

        local lis={}
        for i=1,5 do
            local go=self.transform:Find("droplist/dropItem"..j.."_"..i).gameObject
            local it={};
            go:SetActive(false);
            it.go=go;
            it.go_drop=go.transform:Find("add").gameObject
            it.img=go.transform:Find("icon"):GetComponent("Image");
            it.num=go.transform:Find("num"):GetComponent("Text");
            table.insert( lis, it )
        end
        table.insert( self.droplist,lis);
    end
    
    
    self:Show(true);

    return self

end

--计算掉落信息
function InquiryEventDropInfo:CalculateDrop()

    self.dropAdd={};
    local dropItemAll = ActiveConfig.investigate.currency
    for k, v in pairs(dropItemAll) do
        local addItem={}
        addItem.addNum=0;--加数量
        addItem.addTime=1;--加堆数
        self.dropAdd[""..v]=addItem;
    end

    local idx = GBIns.cur_team
    local team = GBIns:GetTeam(idx)
    for i, v in ipairs(team) do
        if v ~= nil and v ~= 0 and v ~= -1 then

            local hero = GBIns:getHeroWithHeroId(v);
            local EDressID = hero["did" .. idx];
            if EDressID ~= nil then
                local dress = GBIns:getDressById(EDressID);
                local all_event_dress=ActiveConfig:getEventDress(dress.did)
                if all_event_dress~=nil then
                    for p=1,#all_event_dress do
                        local eventDress=all_event_dress[p];
                        local DJO = DressJoConfig.instance():getDressById(dress.did);
                        
                        local itemid=string.split(eventDress.add_value,"|")[1] 
                        local itemnum=string.split(eventDress.add_value,"|")[2] 

                        --1加伤害 2加数量 3.加堆数
                        local type=eventDress.add_type;
                        local addItem=self.dropAdd[itemid];
                        if type==2 then
                            addItem.addNum=addItem.addNum+tonumber(itemnum);
                        end
                        if type==3 then
                            addItem.addTime=addItem.addTime+1;
                        end
                    end
                end
            end
        end
    end

    for i=1,#self.droplist do
        local ls=self.droplist[i];
        for j=1,#ls do
            self.droplist[i][j].go:SetActive(false);
        end
    end

    local idxj=1;
    for k,v in pairs(self.dropAdd) do
        local JO = ItemDic.instance():getItemCfgWithId(k);
        local idx=1;
        for i=1,v.addTime do
            self.droplist[idxj][idx].go:SetActive(true);
            self.droplist[idxj][idx].img.sprite=DD.SkillAtlas[JO.icon];
            self.droplist[idxj][idx].num.text="<color=#ffffff>"..GetUITransTex(11260).."</color>".."+"..v.addNum;
            self.droplist[idxj][idx].go_drop:SetActive(i~=1);
            idx=idx+1
        end
        self.droptxt[idxj].text=JO.name;
        idxj=idxj+1;

    end
    
end

function InquiryEventDropInfo:Show(bool)
    enableUICameraBlur(bool)
    self.gameObject:SetActive(bool);
    if bool then
        self:CalculateDrop();
    end
    if not(bool) then
        
    end

    if bool then
        --返回键注册
        DD:AddBackBtn(AsyncUI.action(function (  )
            self:onBackBtnClick()
        end, true, false));
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end

end


function InquiryEventDropInfo:onBackBtnClick()
    self:Show(false);
    destroy(self.gameObject);
end


function InquiryEventDropInfo:onDestroy()
end



AsyncUI.install(InquiryEventDropInfo, "ControllerLayer.TwoStageBox.InquiryEventDropInfo", 1, true)
return InquiryEventDropInfo