if (!UnityEngine.Application.isPlaying || !LuaFramework.RuntimeAssets.IsReady || LuaFramework.LuaManager._lua == null)
    return "Start hotupdate and wait for the normal login page first.";
RuntimeResourceTests.Run();
return "Runtime resource tests started; inspect MigrationBackup/AsyncResources/runtime-tests.json or RuntimeResourceTests.Result.";
