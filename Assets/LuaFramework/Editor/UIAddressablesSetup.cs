using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using LuaFramework;
using UnityEditor;
using UnityEditor.AddressableAssets;
using UnityEditor.AddressableAssets.Settings;
using UnityEditor.AddressableAssets.Settings.GroupSchemas;
using UnityEngine;

public static class UIAddressablesSetup
{
    [Serializable] public sealed class Request { public string group, folder; public string[] names; public bool all; }
    [Serializable] public sealed class Requests { public Request[] requests; }
    [MenuItem("Tools/Addressables/Configure All UI")]
    public static void Configure()
    {
        var requests = JsonUtility.FromJson<Requests>(File.ReadAllText("Assets/LuaFramework/Editor/UIResourceRequests.json"));
        var settings = AddressableAssetSettingsDefaultObject.GetSettings(true);
        var group = settings.FindGroup("UI_Async");
        if (group == null) group = settings.CreateGroup("UI_Async", false, false, true, null,
            typeof(BundledAssetGroupSchema), typeof(ContentUpdateGroupSchema));
        var schema = group.GetSchema<BundledAssetGroupSchema>();
        schema.BundleMode = BundledAssetGroupSchema.BundlePackingMode.PackSeparately;
        schema.Compression = BundledAssetGroupSchema.BundleCompressionMode.LZ4;
        schema.BuildPath.SetVariableByName(settings, AddressableAssetSettings.kLocalBuildPath);
        schema.LoadPath.SetVariableByName(settings, AddressableAssetSettings.kLocalLoadPath);
        var aliases = new List<AsyncUIAlias>();
        var missing = new List<string>();
        foreach (var request in requests.requests)
        {
            var paths = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
            if (!string.IsNullOrEmpty(request.folder) && AssetDatabase.IsValidFolder(request.folder))
            {
                foreach (var guid in AssetDatabase.FindAssets("t:Prefab", new[] { request.folder }))
                {
                    var path = AssetDatabase.GUIDToAssetPath(guid);
                    var name = path.Substring(request.folder.Length + 1).Replace(".prefab", "");
                    paths[name] = path;
                }
            }
            var names = request.all ? paths.Keys.ToArray() : request.names;
            foreach (var name in names)
            {
                string path;
                if (!paths.TryGetValue(name, out path))
                {
                    var found = AssetDatabase.FindAssets(Path.GetFileName(name) + " t:Prefab")
                        .Select(AssetDatabase.GUIDToAssetPath)
                        .Where(candidate => Path.GetFileNameWithoutExtension(candidate) == Path.GetFileName(name)).ToArray();
                    if (found.Length != 1) { missing.Add(request.group + "/" + name); continue; }
                    path = found[0];
                }
                var guid = AssetDatabase.AssetPathToGUID(path);
                var entry = settings.FindAssetEntry(guid);
                if (entry == null)
                {
                    entry = settings.CreateOrMoveEntry(guid, group, false, false);
                    entry.address = "UI/" + request.group.TrimStart('@') + "/" + name;
                }
                aliases.Add(new AsyncUIAlias { group = request.group, name = name, path = path, address = entry.address });
            }
        }
        const string output = "Assets/LuaFramework/Resources/AsyncUICatalog.json";
        File.WriteAllText(output, JsonUtility.ToJson(new AsyncUIAliasData { aliases = aliases.ToArray() }));
        File.WriteAllLines("MigrationBackup/AsyncUI/missing-resources.txt", missing);
        AssetDatabase.ImportAsset(output);
        EditorUtility.SetDirty(schema); EditorUtility.SetDirty(group); EditorUtility.SetDirty(settings);
        AssetDatabase.SaveAssets();
        Debug.Log("Configured " + aliases.Count + " UI aliases; missing references: " + missing.Count);
    }
}
