local JufengLogic = {}
JufengLogic.__index = JufengLogic;


function JufengLogic:New(x,y)
    local self = {}; 
    setmetatable(self, JufengLogic); 
    self.x = x;
    self.y = y;
    self.isEnemy = nil;
    return self;
end

function JufengLogic:setFlag(_isEnemy)
    self.isEnemy = _isEnemy
end

function JufengLogic:hurtHero(_hero)
    --不伤害队友
    if self.isEnemy == _hero.isEnemy then
        return
    end
    local max_hp = _hero:getMaxHP();
    local hurt_hp = math.ceil(  max_hp*0.1 );

    _hero:addHp( -1*hurt_hp , {forceAttr = 2,hurttype = "fly",flytime = 0.3 ,isPct = 1} )
end

return JufengLogic;