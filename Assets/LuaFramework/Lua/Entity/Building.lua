local Building = {}

local BaseRoom = import(".BaseRoom")

Building.__index = Building

function Building:New(data)
    local self = {}
    setmetatable(self, Building)

    self:refreshMe(data)
    return self
end

function Building:refreshMe(data)
    self.id = data.id --DB unique id
    self.bid = data.bid --Building id
    self.btype = data.btype --Building type
    self.uid = data.uid
    self.sproom_unlock = data.sproom_unlock --special room unlock state
    self.lv = data.lv --Building level
    self.exp = data.exp
    self.open_visit = data.open_visit or 0
    self.daily_visit_num = data.daily_visit_num
    self.daily_bevisit_num = data.daily_bevisit_num

    self.rooms = {}
    if data.room_info ~= nil then
        local roomData = json.decode(data.room_info)
        for k, v in pairs(roomData) do
            self:newRoom(v)
        end
    end
end

function Building:getRoomByRid(rid)
    return self.rooms[tostring(rid)]
end

function Building:newRoom(roomData)
    if self.rooms[tostring(roomData.id)] ~= nil then
        self.rooms[tostring(roomData.id)]:refreshMe(roomData, self)
    else
        local room = BaseRoom:New(roomData, self)
        self.rooms[tostring(room.rid)] = room
    end
end

return Building
