var lua = LuaFramework.LuaManager._lua;
lua.DoString("__uiResults = json.encode({core=UI_CORE_STATUS,catalog=UI_CATALOG_STATUS,preload=UI_PRELOAD_STATUS,shop=UI_SHOP_STATUS,shopResults=UI_SHOP_RESULTS,menus=UI_SMOKE_STATUS,coreResults=UI_CORE_RESULTS,catalogResults=UI_CATALOG_RESULTS,preloadResults=UI_PRELOAD_RESULTS,menuResults=UI_SMOKE_RESULTS})");
return lua["__uiResults"];
