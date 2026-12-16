local testClass = {
    x = 1
}

testClass.__index = testClass

function testClass:New()
    local self = {}
    setmetatable(self, testClass)

    return self
end

function testClass:getX()
    print("testClass:" .. self.x)
end

return testClass
