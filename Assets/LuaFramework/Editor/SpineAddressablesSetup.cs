using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using LuaFramework;
using Spine.Unity;
using UnityEditor;
using UnityEditor.AddressableAssets;
using UnityEditor.AddressableAssets.Settings;
using UnityEditor.AddressableAssets.Settings.GroupSchemas;
using UnityEngine;

public static class SpineAddressablesSetup {
    public const string Root = "Assets/LuaFramework/AB_Datas/";
    public const string CatalogPath = "Assets/LuaFramework/Resources/AsyncSpineCatalog.json";

    [MenuItem("Tools/Addressables/Configure Async Spine")]
    public static void Configure() {
        var settings = AddressableAssetSettingsDefaultObject.GetSettings(true);
        var group = settings.FindGroup("Spine_Async");
        if (group == null) group = settings.CreateGroup("Spine_Async", false, false, true, null,
            typeof(BundledAssetGroupSchema), typeof(ContentUpdateGroupSchema));
        var schema = group.GetSchema<BundledAssetGroupSchema>();
        schema.BundleMode = BundledAssetGroupSchema.BundlePackingMode.PackSeparately;
        schema.Compression = BundledAssetGroupSchema.BundleCompressionMode.LZ4;
        schema.BuildPath.SetVariableByName(settings, AddressableAssetSettings.kLocalBuildPath);
        schema.LoadPath.SetVariableByName(settings, AddressableAssetSettings.kLocalLoadPath);
        var entries = new List<AsyncSpineCatalogEntry>();
        foreach (var guid in AssetDatabase.FindAssets("t:Prefab", new[] { Root.TrimEnd('/') })) {
            var path = AssetDatabase.GUIDToAssetPath(guid);
            var prefab = AssetDatabase.LoadAssetAtPath<GameObject>(path);
            if (prefab == null || (prefab.GetComponentInChildren<SkeletonAnimation>(true) == null &&
                prefab.GetComponentInChildren<SkeletonGraphic>(true) == null)) continue;
            var transforms = prefab.GetComponentsInChildren<Transform>(true);
            var nodes = new List<AsyncSpineNode>();
            foreach (var transform in transforms) {
                var renderer = transform.GetComponent<Renderer>();
                var rect = transform as RectTransform;
                var node = new AsyncSpineNode {
                    name = transform.name,
                    parent = transform == prefab.transform ? -1 : Array.IndexOf(transforms, transform.parent),
                    rect = rect != null,
                    active = transform.gameObject.activeSelf,
                    layer = transform.gameObject.layer,
                    position = transform.localPosition,
                    rotation = transform.localRotation,
                    scale = transform.localScale,
                    components = transform.GetComponents<Component>().Where(c => c != null && !(c is Transform))
                        .Select(c => c.GetType().AssemblyQualifiedName).ToArray(),
                    sortingOrder = renderer == null ? 0 : renderer.sortingOrder,
                    sortingLayer = renderer == null ? 0 : renderer.sortingLayerID,
                    spriteColor = renderer is SpriteRenderer ? ((SpriteRenderer)renderer).color : Color.white
                };
                if (rect != null) {
                    node.anchorMin = rect.anchorMin; node.anchorMax = rect.anchorMax;
                    node.sizeDelta = rect.sizeDelta; node.anchoredPosition = rect.anchoredPosition;
                    node.pivot = rect.pivot;
                }
                nodes.Add(node);
            }
            var relative = path.Substring(Root.Length);
            var entry = new AsyncSpineCatalogEntry {
                path = path,
                address = "Spine/" + relative.Substring(0, relative.Length - ".prefab".Length),
                bundle = relative.Substring(0, relative.Length - ".prefab".Length).Replace('/', '_').ToLowerInvariant(),
                asset = Path.GetFileNameWithoutExtension(path),
                nodes = nodes.ToArray()
            };
            entries.Add(entry);
            settings.CreateOrMoveEntry(guid, group, false, false).address = entry.address;
        }
        Directory.CreateDirectory(Path.GetDirectoryName(CatalogPath));
        File.WriteAllText(CatalogPath, JsonUtility.ToJson(new AsyncSpineCatalogData { entries = entries.ToArray() }));
        AssetDatabase.ImportAsset(CatalogPath);
        EditorUtility.SetDirty(schema);
        EditorUtility.SetDirty(group);
        EditorUtility.SetDirty(settings);
        AssetDatabase.SaveAssets();
        Debug.Log("Configured " + entries.Count + " async Spine prefabs.");
    }
}