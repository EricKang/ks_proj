local ServerListLayer = {}
ServerListLayer.__index = ServerListLayer
local LuaResManager = require("Utils.LuaResManager")
local GameConfig = require("Common.GameConfig")

function ServerListLayer:New(onend)
    local self = {}
    setmetatable(self, ServerListLayer)

    self.onend = onend

    LuaResManager:loadRes(
        "ServerListPanel",
        "ServerListPanel",
        function(_prefab)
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
                function(_jb)
                    self:closeMe()
                end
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
                    function(_jb)
                        self:onServerClick(v)
                    end
                )
                
            end
        end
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

return ServerListLayer
