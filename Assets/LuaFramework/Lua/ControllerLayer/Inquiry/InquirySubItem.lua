local InquirySubItem = {}

InquirySubItem.__index = InquirySubItem

local SimpleItem = import("..Bag.SimpleItem")
local StageDic = require "Config.StageConfig"
local ActiveConfig = require "Config.ActiveConfig"
local DressJoConfig = require "Config.DressConfig"
function InquirySubItem:New(go, onselected)
    local self = {}
    setmetatable(self, InquirySubItem)

    self.gameObject = go
    self.transform = self.gameObject.transform
    local tr = self.transform

    self.onselected = onselected

    self.goName = tr:Find("name").gameObject
    self.Name = self.goName:GetComponent("Text")
    self.Name2 = tr:Find("lock/name"):GetComponent("Text")

    self.Recomend = tr:Find("recomend"):GetComponent("Text")

    self.items = {}
    for i = 1, 3 do
        local _go = self.transform:Find("Items/i" .. i).gameObject
        local si = SimpleItem:SetItem(_go.transform, 0, 0, 1,nil, nil)
        si.gameObject:SetActive(false)
        si:SetGet(false)
        table.insert(self.items, si)
    end

    self.itemsDrop = {}
    for i = 1, 5 do
        local _go = self.transform:Find("ItemsNormal/i" .. i).gameObject
        local si = SimpleItem:SetItem(_go.transform, 0, 0, 1,nil, nil)
        si.gameObject:SetActive(false)
        si:SetGet(false)
        table.insert(self.itemsDrop, si)
    end

    self.go_select = tr:Find("selected").gameObject
    self.go_select:SetActive(false)

    self.goLock = tr:Find("lock").gameObject

    --返回
    self.btn = tr:Find("bg"):GetComponent("JButton")
    self.btn:SetOnClickLuaCallback(
        function()
            self:OnSelectClick()
        end
    )

    self.StageId = 0
    self.cost = tr:Find("cost"):GetComponent("Text")

    return self
end

function InquirySubItem:SetItem(stage)
    self.Stage = stage
    self.Name.text = stage.name
    self.Name2.text = stage.name
    self.StageId = stage.id
    self.StageCost = stage.cost
    self.cost.text = GetUITransTex(10371) .. ":" .. stage.cost

    local stageJo = StageDic.instance():getCfgWithId(self.StageId)
    if stageJo.npc_lv == 255 then
        self.Recomend.text = GetUITransTex(10368) .. " LV-" .. GBIns.lv
    else
        self.Recomend.text = GetUITransTex(10368) .. " LV-" .. stageJo.npc_lv
    end

    --普通掉落
    local drops = JS2Items(stage.drop)

    for i = 1, #self.itemsDrop do
        self.itemsDrop[i].gameObject:SetActive(false)
        self.itemsDrop[i]:SetGet(false)
    end

    local st = GBIns:getStageWithSId(self.StageId)

    local max = #drops
    if max > #self.itemsDrop then
        max = #self.itemsDrop
    end
    for i = 1, max do
        local si = self.itemsDrop[i]
        si.gameObject:SetActive(true)
        si:RefeshItem(drops[i].count, drops[i].id)
    end


    --首通奖励

    for i = 1, #self.items do
        self.items[i].gameObject:SetActive(false)
    end

    local firstReward = JS2Items(stage.win_rewards)
    max = #firstReward
    if max > #self.items then
        max = #self.items
    end
    for i = 1, max do
        local si = self.items[i]
        si.gameObject:SetActive(true)
        si:RefeshItem(firstReward[i].count, firstReward[i].id)
        if st and st.cond1 > 0 then
            si:SetGet(true)
        else
            si:SetGet(false)
        end
    end

    
    if not GBIns:isStageUnlock(self.StageId) then
        self.btn.enabled = false
        self.goLock:SetActive(true)
        self.goName:SetActive(false)
    else
        self.goLock:SetActive(false)
        self.goName:SetActive(true)
        self.btn.enabled = true
    end

    self:CalculateDrop()
end


--计算普通掉落信息
function InquirySubItem:CalculateDrop()

    --普通掉落
    local drops = JS2Items(self.Stage.drop)

    for i = 1, #self.itemsDrop do
        self.itemsDrop[i].gameObject:SetActive(false)
        self.itemsDrop[i]:SetGet(false)
    end

    local st = GBIns:getStageWithSId(self.StageId)

    local itid=0;
    local itcount=0;
    for i = 1, #drops do
        --[[
        local si = self.itemsDrop[i]
        si.gameObject:SetActive(true)
        si:RefeshItem(drops[i].count, drops[i].id)
        ]]
        itid=""..drops[i].id;
        itcount=drops[i].count;
    end
    

    self.dropAdd={};
    local dropItemAll = ActiveConfig.investigate.currency
    for k, v in pairs(dropItemAll) do
        local addItem={}
        addItem.addNum=0;--加数量
        addItem.addTime=1;--加堆数
        addItem.addPer={};--加百分比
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

                        --1加伤害 2加数量 3.加堆数 4.加百分比
                        local type=eventDress.add_type;
                        local addItem=self.dropAdd[itemid];
                        if type==2 then
                            addItem.addNum=addItem.addNum+tonumber(itemnum);
                        end
                        if type==3 then
                            addItem.addTime=addItem.addTime+1;
                        end
                        if type==4 then
                            addItem.addTime=2;
                            table.insert( addItem.addPer, tonumber(itemnum)/100)
                            --addItem.addPer=addItem.addPer+tonumber(itemnum)/100;
                        end
                    end
                end
            end
        end
    end

    for i = 1, #self.itemsDrop do
        self.itemsDrop[i].gameObject:SetActive(false)
        self.itemsDrop[i]:SetGet(false)
    end

    --[[老的暂时不用
    local dropTemp=self.dropAdd[itid];
    for i=1,dropTemp.addTime do
        local si = self.itemsDrop[i]
        si.gameObject:SetActive(true);
        si:RefeshItem(itcount, tonumber(itid) )

        local goo=si.transform:Find("extra").gameObject;
        if dropTemp.addNum>0 then
            si.Count.text="x"..itcount.."<color=#00FF00>+"..dropTemp.addNum.."</color>"
        end

        goo:SetActive(i~=1);
    end
    ]]

    --新的
    local dropTemp=self.dropAdd[itid];
    if dropTemp then
        for i=1,dropTemp.addTime do
            local si = self.itemsDrop[i]
            si.gameObject:SetActive(true);
            si:RefeshItem(itcount, tonumber(itid) )
    
            local goo=si.transform:Find("extra").gameObject;
            if dropTemp.addNum>0 then
                si.Count.text="x"..itcount.."<color=#00FF00>+"..dropTemp.addNum.."</color>"
            end
    
            if i>1 then
                local ap=0;
                for p=1,#dropTemp.addPer do
                    ap=ap+math.ceil(itcount*dropTemp.addPer[p]);
                end
                si.Count.text="<color=#00FF00>+"..ap.."</color>"
            end
    
            goo:SetActive(i~=1);
        end
    end

    
end

function InquirySubItem:OnSelectClick()
    self:MakeSelected(true)
end

function InquirySubItem:MakeSelected(b)
    if b then
        self.onselected(self.Stage)
    end
    self.go_select:SetActive(b)
end

return InquirySubItem
