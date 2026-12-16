local AsyncUI = require("Utils.AsyncUI")
local Skill1 = {
}

Skill1.__index = Skill1;


function Skill1:New( parentTranform ,  onend )
    return AsyncUI.run(function()


	LuaResManager:loadRes( "battle_test_skill" , "TestSkillPrefab" , function ( _prefab ) 
		--携程1
		--携程1
		--携程1
		--携程1
		
		onend()
	end);

    end)
end

return Skill1
