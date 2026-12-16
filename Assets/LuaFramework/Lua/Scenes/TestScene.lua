local TestScene = {}

TestScene.__index = TestScene

function TestScene:New()
    local self = {}
    setmetatable(self, TestScene)

    print("test scene new")

    self.root = getRootPos()

    local btn_main = Util.FindChild(self.root, "btn_main").gameObject:GetComponent("JButton")
    btn_main:SetOnClickLuaCallback(
        function()
            SwitchToScene("MainScene")
        end
    )

    local btn_battle = Util.FindChild(self.root, "btn_battle").gameObject:GetComponent("JButton")
    btn_battle:SetOnClickLuaCallback(
        function()
            SwitchToScene("BattleScene")
        end
    )

    local btn_skillTest = Util.FindChild(self.root, "btn_skilltest").gameObject:GetComponent("JButton")
    btn_skillTest:SetOnClickLuaCallback(
        function()
            SwitchToScene("BattleScene")
        end
    )

    return self
end



return TestScene
