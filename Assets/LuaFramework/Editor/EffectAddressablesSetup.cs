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

public static class EffectAddressablesSetup {
    [MenuItem("Tools/Addressables/Configure Async Effects")]
    public static void Configure(){
        var settings=AddressableAssetSettingsDefaultObject.GetSettings(true);
        var group=settings.FindGroup("Effects_Async");
        if(group==null)group=settings.CreateGroup("Effects_Async",false,false,true,null,typeof(BundledAssetGroupSchema),typeof(ContentUpdateGroupSchema));
        var schema=group.GetSchema<BundledAssetGroupSchema>();
        schema.BundleMode=BundledAssetGroupSchema.BundlePackingMode.PackSeparately;
        schema.Compression=BundledAssetGroupSchema.BundleCompressionMode.LZ4;
        schema.BuildPath.SetVariableByName(settings,AddressableAssetSettings.kLocalBuildPath);
        schema.LoadPath.SetVariableByName(settings,AddressableAssetSettings.kLocalLoadPath);
        var entries=new List<AsyncEffectEntry>();
        foreach(var guid in AssetDatabase.FindAssets("t:Prefab",new[]{"Assets/LuaFramework/AB_Datas/SkillFx","Assets/LuaFramework/AB_Datas/Common/TutoAnim"}).Concat(AssetDatabase.FindAssets("GachaEffectController t:Prefab")).Distinct()){
            var path=AssetDatabase.GUIDToAssetPath(guid);var prefab=AssetDatabase.LoadAssetAtPath<GameObject>(path);
            if(prefab==null)continue;
            // Reuse Spine addresses for compound FX: moving them would invalidate its catalog.
            var addressEntry=settings.FindAssetEntry(guid);
            if(addressEntry==null){addressEntry=settings.CreateOrMoveEntry(guid,group,false,false);addressEntry.address="Effect/"+path.Replace("Assets/LuaFramework/AB_Datas/","").Replace("Assets/LuaFramework/Prefabs/","UI/").Replace(".prefab","");}
            var transform=prefab.transform;var rect=transform as RectTransform;
            var entry=new AsyncEffectEntry{path=path,address=addressEntry.address,layer=prefab.layer,active=prefab.activeSelf,
                position=transform.localPosition,rotation=transform.localRotation,scale=transform.localScale,rect=rect!=null};
            if(rect!=null){entry.anchorMin=rect.anchorMin;entry.anchorMax=rect.anchorMax;entry.pivot=rect.pivot;entry.sizeDelta=rect.sizeDelta;entry.anchoredPosition=rect.anchoredPosition;}
            entries.Add(entry);
        }
        const string catalog="Assets/LuaFramework/Resources/AsyncEffectCatalog.json";
        File.WriteAllText(catalog,JsonUtility.ToJson(new AsyncEffectCatalog{entries=entries.ToArray()}));AssetDatabase.ImportAsset(catalog);
        EditorUtility.SetDirty(schema);EditorUtility.SetDirty(group);EditorUtility.SetDirty(settings);AssetDatabase.SaveAssets();
        Debug.Log("Configured "+entries.Count+" asynchronous effects.");
    }
}
