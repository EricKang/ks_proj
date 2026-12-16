local AsyncUI = require("Utils.AsyncUI")
local MovieManager = {}

MovieManager.__index = MovieManager

local LuaResManager = require("Utils.LuaResManager");


function MovieManager:New(tr)
    return AsyncUI.run(function()
    local self = {};
    setmetatable(self, MovieManager);

    local _go = GameObject.Instantiate(AsyncUI.change("storymovie"));
    _go.transform:SetParent(tr);
    _go.transform.localPosition = Vector3.zero
    _go.transform.localScale = Vector3.one
    _go.transform.localPosition = Vector3(0,0,0)
    self.gameObject=_go;
    self.transform=_go.transform;

    --[[
    LuaResManager:loadRes("RetimeEngineMovie","StoryMovie"  ,function ( _prefab )
        local _go = newObject(_prefab);
        _go.transform:SetParent(tr);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one
        _go.transform.localPosition = Vector3(0,0,0)
        self.gameObject=_go;
        self.transform=_go.transform;
    end);
    ]]


    local backBtn = Util.FindChild(self.gameObject.transform,"Btn_Skip"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:Show(false)
        if self.tw~= nil then
            self.tw:Kill();
            self.tw=nil;
        end
        self.onFinish(true);

    end);

    self.go_vp=self.transform:Find("Vp").gameObject;

    self.gameObject:SetActive(false);

    return self    --返回自身

    end)
end

function MovieManager:PlayMovie(name,time,onfinish)

    self.onFinish=onfinish;
    self:Show(true)

    self.tw=self.transform:DOScaleZ(1, 0):SetDelay(time):SetEase(Ease.Linear):OnComplete(
        funcToTweenAction(
            function()
                self:Show(false)
                onfinish();
            end
        )
    );

end

function MovieManager:Show(b)
    self.go_vp:SetActive(b);
    self.gameObject:SetActive(b);
end


return MovieManager