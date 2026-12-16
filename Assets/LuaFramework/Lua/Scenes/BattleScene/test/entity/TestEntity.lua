local TestEntity = {}

TestEntity.__index = TestEntity

testIns = nil

function TestEntity.Instance()
	
	if TestEntity._instance == nil then
		TestEntity._instance = TestEntity:New()
        testIns = TestEntity._instance;
	end

	return TestEntity._instance;
end

function TestEntity:New()
    local self = {}
    setmetatable(self, TestEntity)

    self:deserialize()

    return self
end

function TestEntity:getTeam()
    return self.team
end

function TestEntity:getEnemyTeam( )
    return self.enemyTeam
end

function TestEntity:serialize()
    LuaFramework.FileUtil.Instance:SaveFile(json.encode(testIns),"test.txt");
end

function TestEntity:deserialize()
    LuaFramework.FileUtil.Instance:LoadFile(
        "test.txt",
        function(data)
            if not string.IsNullOrEmpty(data) then
                local user = json.decode(data)
                self:initHeros(user.heros);
            else
                self.team = {-1, -1, -1, -1}
                self.enemyTeam = {-1, -1, -1, -1}
            end
        end
    )
end

function TestEntity:initHeros(heros)
    self.heros = {}
    for k,_hdata in pairs(heros) do
        local hero = Hero:New( _hdata ,self)
        table.insert(self.heros , hero) 
    end
end 

function TestEntity:newHero(data)
    local hero = Hero:New(data ,self )
    table.insert(self.heros , hero) 
    return hero
end


return TestEntity
