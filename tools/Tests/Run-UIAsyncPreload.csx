var lua = LuaFramework.LuaManager._lua;
lua["UI_TEST_MODULES_JSON"] = System.IO.File.ReadAllText("tools/Tests/ui-preload-modules.json");
lua.DoString(System.IO.File.ReadAllText("tools/Tests/UIAsyncPreload.lua"));
return "UI_PRELOAD_STATUS started";
