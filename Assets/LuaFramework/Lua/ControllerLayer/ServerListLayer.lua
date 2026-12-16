local AsyncUI = require("Utils.AsyncUI")
local ServerListLayer = {}
ServerListLayer.__index = ServerListLayer
local LuaResManager = require("Utils.LuaResManager")
local GameConfig = require("Common.GameConfig")

function ServerListLayer:New(onend, onloadcomplete)
    local self = {}
    setmetatable(self, ServerListLayer)
    self.onend = onend
    self._uiClass = ServerListLayer
    return AsyncUI.begin(self, "ControllerLayer.ServerListLayer", AsyncUI.pack(onend), onloadcomplete)
end

function ServerListLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/ServerListPanel/ServerListPanel"
    }, oncomplete)
end

function ServerListLayer:afterpreload(onend)



    self.onend = onend

    LuaResManager:loadRes(
        "ServerListPanel",
        "ServerListPanel",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            _go.transform:SetParent(getRootPos())

            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one

            _go.transform.localPosition = Vector3(0, 0, 0)

            self.gameObject = _go
            --btn_server

            local btn_server = Util.FindChild(_go.transform, "btn_server")
            local closeBtn = Util.FindChild(_go.transform, "cover")
            closeBtn.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
                AsyncUI.action(function(_jb)
                    self:closeMe()
                end, true, false)
            )

            btn_server.gameObject:SetActive(false)
            local server_parent = btn_server.parent
            --enableUICameraBlur(true)

            for k, v in pairs(GameConfig.server_list) do
                local ng = newObject(btn_server.gameObject)
                ng.transform:SetParent(server_parent)
                ng.transform.localPosition = Vector3(0, 0, 0)
                ng.transform.localScale = Vector3.one

                local txt = Util.FindChild(ng.transform, "Text")

                local _txt = txt.gameObject:GetComponent("Text")
                _txt.text = v.name

                ng:SetActive(true)
                local btn = ng.gameObject:GetComponent("JButton")
        

                btn:SetOnClickLuaCallback(
                    AsyncUI.action(function(_jb)
                        self:onServerClick(v)
                    end, true, false)
                )
                
            end
        end, true, false)
    )

    return self

end

function ServerListLayer:onServerClick(v)
    --print('onServerClick');

    --print(v.name);
    --destroy(self.gameObject)
    self.onend(v)
end

function ServerListLayer:closeMe( )
    --enableUICameraBlur(false)
    destroy(self.gameObject)
end


AsyncUI.install(ServerListLayer, "ControllerLayer.ServerListLayer", 2, true)
return ServerListLayer
