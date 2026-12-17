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

public static class RuntimeAddressablesSetup {
    const string Root="Assets/LuaFramework/Generated/RuntimeAssets";
    const string LuaPack=Root+"/RuntimeLua.json";
    [Serializable] public sealed class Requests { public string[] resources; }
    [MenuItem("Tools/Addressables/Configure Remaining Runtime Resources")]
    public static void Configure() {
        Directory.CreateDirectory(Root);
        BuildLuaPack();
        var settings=AddressableAssetSettingsDefaultObject.GetSettings(true);
        var group=settings.FindGroup("Runtime_Content");
        if(group==null)group=settings.CreateGroup("Runtime_Content",false,false,true,null,typeof(BundledAssetGroupSchema),typeof(ContentUpdateGroupSchema));
        var schema=group.GetSchema<BundledAssetGroupSchema>();
        schema.BundleMode=BundledAssetGroupSchema.BundlePackingMode.PackSeparately;
        schema.Compression=BundledAssetGroupSchema.BundleCompressionMode.LZ4;
        schema.BuildPath.SetVariableByName(settings,AddressableAssetSettings.kLocalBuildPath);
        schema.LoadPath.SetVariableByName(settings,AddressableAssetSettings.kLocalLoadPath);
        var output=new List<RuntimeAssetEntry>();
        var byPath=new Dictionary<string,RuntimeAssetEntry>(StringComparer.OrdinalIgnoreCase);
        Action<string,string,string,bool> add=(path,resource,address,preload)=>{
            RuntimeAssetEntry item;
            if(byPath.TryGetValue(path,out item)){item.preload|=preload;return;}
            var guid=AssetDatabase.AssetPathToGUID(path);
            if(string.IsNullOrEmpty(guid))throw new InvalidOperationException("No GUID for runtime asset: "+path);
            var entry=settings.FindAssetEntry(guid);
            if(entry==null){entry=settings.CreateOrMoveEntry(guid,group,false,false);entry.address=address;}
            string relative=path.StartsWith("Assets/LuaFramework/AB_Datas/",StringComparison.OrdinalIgnoreCase)?path.Substring("Assets/LuaFramework/AB_Datas/".Length):null;
            item=new RuntimeAssetEntry{path=path,address=entry.address,resource=resource,preload=preload};
            if(relative!=null){
                item.asset=Path.GetFileNameWithoutExtension(path);
                item.bundle=relative.Substring(0,relative.Length-Path.GetExtension(relative).Length).Replace('/','_').ToLowerInvariant();
            }
            byPath[path]=item;output.Add(item);
        };
        add(LuaPack,null,"Runtime/Lua",true);
        var extensions=new HashSet<string>(new[]{".prefab",".mp3",".wav",".ogg",".png",".jpg",".jpeg",".tga",".psd",".mat",".json",".txt",".bytes"},StringComparer.OrdinalIgnoreCase);
        var paths=AssetDatabase.GetAllAssetPaths();
        foreach(var path in paths) {
            if(path.StartsWith("Assets/LuaFramework/AB_Datas/",StringComparison.Ordinal)&&extensions.Contains(Path.GetExtension(path)))
                add(path,null,"Runtime/"+path.Substring("Assets/LuaFramework/AB_Datas/".Length),false);
        }
        var requests=JsonUtility.FromJson<Requests>(File.ReadAllText("Assets/LuaFramework/Editor/RuntimeResourceRequests.json"));
        var missing=new List<string>();
        foreach(var resource in requests.resources.Distinct(StringComparer.OrdinalIgnoreCase)) {
            var matches=paths.Where(path=>{
                var i=path.LastIndexOf("/Resources/",StringComparison.Ordinal);
                if(i<0||path.StartsWith(Root+"/",StringComparison.Ordinal)||!extensions.Contains(Path.GetExtension(path))||AssetDatabase.IsValidFolder(path))return false;
                var name=path.Substring(i+11);
                return string.Equals(name.Substring(0,name.Length-Path.GetExtension(name).Length),resource,StringComparison.OrdinalIgnoreCase);
            }).ToArray();
            if(matches.Length>1&&resource.StartsWith("CameraFilterPack_",StringComparison.Ordinal))
                matches=matches.Where(x=>x.StartsWith("Assets/OtherTools/Camera Filter Pack/",StringComparison.Ordinal)).ToArray();
            if(matches.Length!=1){missing.Add(resource+" ["+string.Join(", ",matches)+"]");continue;}
            var source=matches[0];
            string destination=Root+"/Resources/"+resource+Path.GetExtension(source);
            Directory.CreateDirectory(Path.GetDirectoryName(destination));
            if(!AssetDatabase.IsValidFolder(Path.GetDirectoryName(destination).Replace('\\','/')))AssetDatabase.Refresh();
            if(!File.Exists(destination)) {
                if(!AssetDatabase.CopyAsset(source,destination))throw new IOException("Could not copy bootstrap asset: "+source);
            } else if(!File.ReadAllBytes(source).SequenceEqual(File.ReadAllBytes(destination))) {
                File.Copy(source,destination,true);AssetDatabase.ImportAsset(destination);
            }
            add(destination,resource,"Runtime/Resources/"+resource,true);
        }
        // Dynamic resource folders (audio and sprite atlases) are indexed but not eagerly loaded.
        foreach(var source in paths) {
            int at=source.LastIndexOf("/Resources/",StringComparison.Ordinal);
            if(at<0||source.StartsWith(Root+"/",StringComparison.Ordinal)||source.Contains("/Editor/")||!extensions.Contains(Path.GetExtension(source))||AssetDatabase.IsValidFolder(source))continue;
            var relative=source.Substring(at+11);
            var resource=relative.Substring(0,relative.Length-Path.GetExtension(relative).Length);
            if(output.Any(x=>string.Equals(x.resource,resource,StringComparison.OrdinalIgnoreCase)))continue;
            string destination=Root+"/Resources/"+relative;
            Directory.CreateDirectory(Path.GetDirectoryName(destination));
            if(!AssetDatabase.IsValidFolder(Path.GetDirectoryName(destination).Replace('\\','/')))AssetDatabase.Refresh();
            if(!File.Exists(destination)){if(!AssetDatabase.CopyAsset(source,destination))throw new IOException("Cannot copy "+source);}
            else if(!File.ReadAllBytes(source).SequenceEqual(File.ReadAllBytes(destination))){File.Copy(source,destination,true);AssetDatabase.ImportAsset(destination);}
            add(destination,resource,"Runtime/Resources/"+resource,false);
        }
        foreach(var path in paths.Where(x=>x.EndsWith(".unity",StringComparison.OrdinalIgnoreCase)&&
            (x.StartsWith("Assets/Scenes/",StringComparison.Ordinal)||EditorBuildSettings.scenes.Any(s=>s.path==x)))) {
            if(path=="Assets/hotupdate.unity")continue;
            add(path,null,"Scene/"+Path.GetFileNameWithoutExtension(path),false);
        }
        var scenes=EditorBuildSettings.scenes;
        // The player starts in hotupdate. Content scenes are supplied by Addressables.
        EditorBuildSettings.scenes=scenes.Select(s=>new EditorBuildSettingsScene(s.path,s.path=="Assets/hotupdate.unity")).ToArray();
        string catalog=Root+"/RuntimeAssetCatalog.json";
        Write(catalog,JsonUtility.ToJson(new RuntimeAssetCatalog{entries=output.ToArray()}));
        AssetDatabase.ImportAsset(catalog);
        var catalogEntry=settings.CreateOrMoveEntry(AssetDatabase.AssetPathToGUID(catalog),group,false,false);
        catalogEntry.address=RuntimeAssets.CatalogAddress;
        EditorUtility.SetDirty(schema);EditorUtility.SetDirty(group);EditorUtility.SetDirty(settings);AssetDatabase.SaveAssets();
        Directory.CreateDirectory("MigrationBackup/AsyncResources");
        File.WriteAllLines("MigrationBackup/AsyncResources/missing-bootstrap.txt",missing);
        Debug.Log("Runtime Addressables: "+output.Count+" assets, "+output.Count(x=>x.preload)+" bootstrap entries; missing "+missing.Count);
        if(missing.Count>0)throw new InvalidOperationException("Missing runtime Resources: "+string.Join(", ",missing));
    }
    public static void BuildLuaPack() {
        Directory.CreateDirectory(Root);
        var sources=new Dictionary<string,RuntimeLuaEntry>(StringComparer.Ordinal);
        foreach(var folder in new[]{"Assets/LuaFramework/ToLua/Lua","Assets/LuaFramework/Lua"}) {
            if(!Directory.Exists(folder))continue;
            foreach(var file in Directory.GetFiles(folder,"*.lua",SearchOption.AllDirectories)) {
                string path=file.Replace('\\','/');
                if(path.Contains("/Template/"))continue;
                string key=path.Substring(folder.Length+1);
                sources[key]=new RuntimeLuaEntry{path=key,text=File.ReadAllText(file)};
            }
        }
        Write(LuaPack,JsonUtility.ToJson(new RuntimeLuaPack{entries=sources.Values.OrderBy(x=>x.path,StringComparer.Ordinal).ToArray()}));
        AssetDatabase.Refresh();
        AssetDatabase.ImportAsset(LuaPack);
    }
    static void Write(string path,string text) {if(!File.Exists(path)||File.ReadAllText(path)!=text)File.WriteAllText(path,text);}
}
public sealed class RuntimeLuaPackPostprocessor:AssetPostprocessor {
    static bool queued;
    static void OnPostprocessAllAssets(string[] imported,string[] deleted,string[] moved,string[] oldPaths) {
        if(queued||!imported.Concat(deleted).Concat(moved).Any(p=>p.EndsWith(".lua",StringComparison.OrdinalIgnoreCase)))return;
        queued=true;EditorApplication.delayCall+=()=>{queued=false;RuntimeAddressablesSetup.BuildLuaPack();};
    }
}
