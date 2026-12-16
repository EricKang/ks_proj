var lua = LuaFramework.LuaManager._lua;
lua["UI_TEST_CATALOG_JSON"] = System.IO.File.ReadAllText("Assets/LuaFramework/Resources/AsyncUICatalog.json");
lua.DoString(System.IO.File.ReadAllText("tools/Tests/UIAsyncCatalog.lua"));
return "UI_CATALOG_STATUS started";
