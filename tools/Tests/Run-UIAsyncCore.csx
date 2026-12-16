UnityEngine.Application.runInBackground = true;
LuaFramework.LuaManager._lua.DoString(System.IO.File.ReadAllText("tools/Tests/UIAsyncCore.lua"));
return "UI_CORE_STATUS started";
