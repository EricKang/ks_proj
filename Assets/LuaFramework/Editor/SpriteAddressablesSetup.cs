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

public static class SpriteAddressablesSetup {
    [MenuItem("Tools/Addressables/Configure Async Sprites")]
    public static void Configure() {
        var settings=AddressableAssetSettingsDefaultObject.GetSettings(true);
        var group=settings.FindGroup("Sprites_Async");
        if(group==null)group=settings.CreateGroup("Sprites_Async",false,false,true,null,
            typeof(BundledAssetGroupSchema),typeof(ContentUpdateGroupSchema));
        var schema=group.GetSchema<BundledAssetGroupSchema>();
        schema.BundleMode=BundledAssetGroupSchema.BundlePackingMode.PackSeparately;
        schema.Compression=BundledAssetGroupSchema.BundleCompressionMode.LZ4;
        schema.BuildPath.SetVariableByName(settings,AddressableAssetSettings.kLocalBuildPath);
        schema.LoadPath.SetVariableByName(settings,AddressableAssetSettings.kLocalLoadPath);
        var entries=new List<AsyncSpriteEntry>();
        foreach(var guid in AssetDatabase.FindAssets("t:Texture2D",new[]{"Assets/LuaFramework/AB_Datas"})) {
            var path=AssetDatabase.GUIDToAssetPath(guid);
            var importer=AssetImporter.GetAtPath(path) as TextureImporter;
            if(importer==null || importer.textureType!=TextureImporterType.Sprite)continue;
            var relative=path.Substring("Assets/LuaFramework/AB_Datas/".Length);
            var bundle=Path.ChangeExtension(relative,null).Replace('/','_').ToLowerInvariant();
            var address="Sprite/"+Path.ChangeExtension(relative,null);
            settings.CreateOrMoveEntry(guid,group,false,false).address=address;
            foreach(var sprite in AssetDatabase.LoadAllAssetsAtPath(path).OfType<Sprite>()) {
                var multiple=importer.spriteImportMode==SpriteImportMode.Multiple;
                entries.Add(new AsyncSpriteEntry {path=path,name=sprite.name,bundle=bundle,
                    address=multiple?address+"["+sprite.name+"]":address,multiple=multiple});
                if(!string.IsNullOrEmpty(importer.assetBundleName) &&
                    importer.assetBundleName.Replace(".unity3d","")!=bundle)
                    entries.Add(new AsyncSpriteEntry {path=path,name=sprite.name,
                        bundle=importer.assetBundleName.Replace(".unity3d",""),
                        address=multiple?address+"["+sprite.name+"]":address,multiple=multiple});
            }
        }
        var catalog="Assets/LuaFramework/Resources/AsyncSpriteCatalog.json";
        File.WriteAllText(catalog,JsonUtility.ToJson(new AsyncSpriteCatalog {entries=entries.ToArray()}));
        AssetDatabase.ImportAsset(catalog);
        EditorUtility.SetDirty(schema);EditorUtility.SetDirty(group);EditorUtility.SetDirty(settings);
        AssetDatabase.SaveAssets();
        Debug.Log("Configured "+entries.Count+" Sprite catalog entries.");
    }
}
