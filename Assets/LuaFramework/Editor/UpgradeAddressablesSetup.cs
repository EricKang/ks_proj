using System;
using UnityEditor;
using UnityEditor.AddressableAssets;
using UnityEditor.AddressableAssets.Settings;
using UnityEditor.AddressableAssets.Settings.GroupSchemas;
using UnityEngine;

public static class UpgradeAddressablesSetup
{
    public const string GroupName = "UI_Upgrade";
    private const string PrefabFolder = "Assets/LuaFramework/Prefabs/UpgradeController/";
    private static readonly string[] Prefabs =
    {
        "UpgradeController",
        "UpgradeHeroItem",
        "UpgradeDressItem"
    };

    [MenuItem("Tools/Addressables/Configure Upgrade UI")]
    public static void Configure()
    {
        var settings = AddressableAssetSettingsDefaultObject.GetSettings(true);
        if (settings == null)
            throw new InvalidOperationException("Could not create Addressables settings.");

        var group = settings.FindGroup(GroupName);
        if (group == null)
            group = settings.CreateGroup(GroupName, false, false, true, null,
                typeof(BundledAssetGroupSchema), typeof(ContentUpdateGroupSchema));

        var schema = group.GetSchema<BundledAssetGroupSchema>();
        schema.IncludeInBuild = true;
        schema.BundleMode = BundledAssetGroupSchema.BundlePackingMode.PackTogether;
        schema.Compression = BundledAssetGroupSchema.BundleCompressionMode.LZ4;
        schema.BuildPath.SetVariableByName(settings, AddressableAssetSettings.kLocalBuildPath);
        schema.LoadPath.SetVariableByName(settings, AddressableAssetSettings.kLocalLoadPath);

        foreach (var prefab in Prefabs)
        {
            var path = PrefabFolder + prefab + ".prefab";
            var guid = AssetDatabase.AssetPathToGUID(path);
            if (string.IsNullOrEmpty(guid) || AssetDatabase.LoadAssetAtPath<GameObject>(path) == null)
                throw new InvalidOperationException("Missing Upgrade UI prefab: " + path);
            var entry = settings.CreateOrMoveEntry(guid, group, false, false);
            entry.address = "UI/Upgrade/" + prefab;
        }

        EditorUtility.SetDirty(schema);
        EditorUtility.SetDirty(group);
        EditorUtility.SetDirty(settings);
        AssetDatabase.SaveAssets();
    }
}