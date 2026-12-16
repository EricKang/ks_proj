local Room = {}

Room.__index = Room;

local BaseBuildingConfig = require("Config.BaseBuildingConfig")
local EventDispatcher = require("Common.EventDispatcher")

local NetMgr = require("Utils.NetMgr")


function Room:New( jobj ,gblua )

	local self = {}; 
    setmetatable(self, Room); 

    self.gblua = gblua
    self.skin = jobj.skin;
    self.id = jobj.id;
    self.no = jobj.rno;
    self.lv = jobj.lv or 0;
    if jobj.bathinfo ~= nil then
        self.bathinfo = json.decode(jobj.bathinfo)
    else
        self.bathinfo = {};
    end

    self.status = jobj.status;
    self.buildtime = jobj.buildtime;
    
    return self; 
end

--获取当前池子当前等级的格子数量
function Room:getMaxBathRoomNum()
    local buildCfg = BaseBuildingConfig.instance():getCfgWithId(self.no);
    local lvCfg = nil;
    if self.lv>#buildCfg.BuildingFun then
        lvCfg = buildCfg.BuildingFun[#buildCfg.BuildingFun];
    else
        lvCfg = buildCfg.BuildingFun[self.lv];
    end
    return lvCfg.fun_par1;
end

function Room:isBuildEnd()
    if self.status == 1 then
        return true
    end

    --[[local buildCfg = BaseBuildingConfig.instance():getCfgWithId(self.no);

    local bt = self.gblua:GetServerTime() -  self.buildtime;]]

    if self:getBuildLeftTime() == 0 then
        return true
    end

    return false;
    --buildCfg.build_time;
end

function Room:getBuildLeftTime( )



    local buildCfg = BaseBuildingConfig.instance():getCfgWithId(self.no);
    if self.lv== #buildCfg.BuildingFun then
        return 0
    end
    local bt = self.gblua:GetServerTime() -  self.buildtime;
    local lvCfg = buildCfg.BuildingFun[self.lv + 1];
    local lefttime = lvCfg.build_time - bt;

    if lefttime < 0 then
        return 0
    end
    
    return lefttime;
end


function Room:lvup(onsuccess,onfaild)
    NetMgr:RequestAPI( 
        "Room/lvupBuilding",
        {rno = self.no },
        function(resp)
            if resp == nil then
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self.gblua:applyCommonMsg(data)

                if data.code == 0 then
                    
                    self.status = 0;
                    self.buildtime = self.gblua:GetServerTime();

                    local obj = data.obj
                    for k, v in pairs(obj.items) do
                        GBIns:refeshItem(k, v)
                    end

                    onsuccess()
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.msg);
                end
            end
        end
    )
end

function Room:speedUp(onsuccess , onfaild)

    NetMgr:RequestAPI( 
        "Room/speedUp",
        {rno = self.no },
        function(resp)
            if resp == nil then
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self.gblua:applyCommonMsg(data)
                if data.code == 0 then 
                    
                    self.status = 1;
                    self.buildtime = 0;
                    self.lv=self.lv+1;

                    local obj = data.obj
                    for k, v in pairs(obj.items) do
                        GBIns:refeshItem(k, v)
                    end

                    onsuccess()
                else
                    --发送消息错误消息
                    -- EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.msg);
                    onfaild(data.msg);
                end
            end
        end
    )
end

function Room:getRoomLv()
    local _lv=self.lv;

    if self.status==0 and self:isBuildEnd() then
        _lv=self.lv+1;
    end
    
    return _lv;
end



return Room;