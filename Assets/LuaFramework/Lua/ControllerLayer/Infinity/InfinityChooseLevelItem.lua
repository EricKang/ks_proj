local InfinityChooseLevelItem = {}

local InfinityControllerLayer  = require("ControllerLayer.InfinityControllerLayer")

InfinityChooseLevelItem.__index = InfinityChooseLevelItem

function InfinityChooseLevelItem:New(Transform)
    local self = {}
    setmetatable(self, InfinityChooseLevelItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject

     
    self:Init()
    
    self.levelCotent = InfinityControllerLayer.LevelContent
    return self
end

function InfinityChooseLevelItem:Init()
    
    self.ChooseTex = self.transform:Find("chooseText"):GetComponent("Text")
  
   
end
function InfinityChooseLevelItem:refreshMe(_data,ID)
    self.data = _data
  
    self.ChooseTex.text = _data

    
end






return InfinityChooseLevelItem