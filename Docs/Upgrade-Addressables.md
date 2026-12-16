# Upgrade UI asynchronous loading

Only UpgradeControllerLayer is migrated in this step. Other screens keep their existing loaders.

## Calling convention

    UpgradeControllerLayer:New(parentTransform, onfinished, onAllfinish, isToDress, function(layer)
        self:Show(false)
        layer:MakeSelect(targetTab)
    end)

The fifth argument, onloadcomplete(layer), runs once after the three prefabs are available and afterpreload has finished initializing the screen. New returns immediately. Put origin-screen hiding, tab selection, and other operations that need the new screen in this callback. Return/home callbacks keep their existing meaning. The new screen registers its back handler after onloadcomplete so hiding the origin cannot remove the new handler. Cancellation or load failure never invokes onloadcomplete.

New stores arguments, preload declares the resource list and starts/stops the existing loading indicator, and afterpreload contains the original initialization. The common AddressableResManager owns a separate resource scope per view. GetPrefab only retrieves prefabs already loaded by that scope; it does not load synchronously.

Three addresses in the UI_Upgrade group:

- UI/Upgrade/UpgradeController
- UI/Upgrade/UpgradeHeroItem
- UI/Upgrade/UpgradeDressItem

Global DD.Cur and atlas resources remain shared by the existing application. Child detail screens retain their original loaders.

## Editor and player resources

Addressables is pinned to 2.7.6. The newer build pipeline conflicted with the existing CString plugin's global ArrayPool type. No vendor DLL or package-cache source was patched.

Tools > Addressables > Configure Upgrade UI recreates the three entries from their existing prefab GUIDs. Keep all prefab .meta files.

For ordinary editor work, Addressables Play Mode Script can use Asset Database (default). For real bundle testing, build the Addressables content in the Groups window and select Use Existing Build. Build the content for the intended player target before making a player build. Generated bundle files and content-state snapshots are excluded from source control; StreamingAssets remains excluded.

The existing editor source mode also starts Lua from Assets/LuaFramework/Lua and ToLua/Lua when LuaBundleMode and UpdateMode are off. It no longer requires the deleted StreamingAssets/files.txt. Packaged-player startup is unchanged.

## Validation

Unity 6000.3.29f1: C# compilation and Addressables Windows content build succeeded. The normal Login button and local-server selector were used to enter MainScene. The upgrade menu opened with Use Existing Build: New returned with the origin visible, and the origin hid after initialization.

Runtime checks cover callback ordering, deferred tab selection, all three tabs, return/home, three repeated opens, cancellation before completion, owner destruction, loading balance, and release of all scope/asset/callback handles. Test scripts, captured images, and detailed results are under the ignored MigrationBackup/AddressablesUpgrade directory.