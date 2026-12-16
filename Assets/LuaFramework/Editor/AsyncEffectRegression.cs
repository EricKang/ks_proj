using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using LuaFramework;
using UnityEditor;
using UnityEngine;

public static class AsyncEffectRegression {
    static IEnumerator routine;static double deadline;
    static readonly List<string> checks=new List<string>();
    static readonly List<GameObject> roots=new List<GameObject>();
    public static string Status {get;private set;}
    static void Check(bool condition,string text){checks.Add((condition?"PASS ":"FAIL ")+text);if(!condition)throw new Exception(text);}
    public static void Run(){
        if(!EditorApplication.isPlaying)throw new Exception("Start Play Mode.");
        Application.runInBackground=true;checks.Clear();roots.Clear();Status="running";
        deadline=EditorApplication.timeSinceStartup+120;routine=Tests();
        EditorApplication.update-=Step;EditorApplication.update+=Step;
    }
    static GameObject Create(string path){var root=AsyncEffect.Create("path",path);roots.Add(root);return root;}
    static IEnumerator Tests(){
        var catalog=JsonUtility.FromJson<AsyncEffectCatalog>(File.ReadAllText("Assets/LuaFramework/Resources/AsyncEffectCatalog.json"));
        var spine=JsonUtility.FromJson<AsyncSpineCatalogData>(File.ReadAllText("Assets/LuaFramework/Resources/AsyncSpineCatalog.json"));
        Check(catalog.entries.Length>0,"generated effect catalog");
        Check(catalog.entries.All(e=>!spine.entries.Any(s=>s.path==e.path && s.address!=e.address)),"compound Spine FX retain existing addresses");
        var entries=new List<AsyncEffectEntry>();
        entries.Add(catalog.entries.First(e=>e.path.EndsWith("/Buff/buff_faliqiu.prefab")));
        foreach(var prefix in new[]{"/Weather/","/SkillFx/10001/","/Common/TutoAnim/","/GachaController/"}){
            var entry=catalog.entries.FirstOrDefault(e=>e.path.Contains(prefix));
            if(entry!=null)entries.Add(entry);
        }
        foreach(var entry in entries){
            var root=Create(entry.path);var id=root.GetInstanceID();var tr=root.transform;
            var owner=root.GetComponent<AsyncEffectInstance>();
            Check(root.transform.childCount==0 && root.GetComponentsInChildren<ParticleSystem>(true).Length==0 &&
                root.GetComponentsInChildren<Renderer>(true).Length==0,"empty root before loading "+entry.path);
            var source=AssetDatabase.LoadAssetAtPath<GameObject>(entry.path);
            var particles=source.GetComponentsInChildren<ParticleSystem>(true).Length;
            root.SetActive(false);root.transform.localPosition=new Vector3(19,23,41);
            root.transform.localScale=new Vector3(2,3,4);root.layer=0;owner.SetRecursiveLayer(0);
            while(!owner.IsReady&&owner.Error==null)yield return null;
            Check(owner.IsReady&&owner.Error==null,"async completion");
            Check(root.GetInstanceID()==id && root.transform==tr,"root and Transform references unchanged");
            Check(owner.Payload!=null && owner.Payload.transform.parent==tr,"real prefab is child of original root");
            Check(root.transform.localPosition==new Vector3(19,23,41) && root.transform.localScale==new Vector3(2,3,4),"caller transforms retained");
            Check(owner.Payload.transform.localPosition==Vector3.zero&&owner.Payload.transform.localScale==Vector3.one,"payload transform normalized");
            Check(owner.Payload.GetComponentsInChildren<ParticleSystem>(true).Length==particles,"native particle configuration retained");
            Check(owner.Payload.GetComponentsInChildren<Transform>(true).All(t=>t.gameObject.layer==0),"pending recursive layer applied to loaded children");
            Check(!root.activeSelf,"inactive root loads without becoming visible");
            UnityEngine.Object.Destroy(root);
            for(int i=0;i<4;i++)yield return null;
        }
        var cancel=Create(entries[0].path);cancel.SetActive(false);UnityEngine.Object.Destroy(cancel);
        for(int i=0;i<4;i++)yield return null;
        Check(AsyncEffect.ActiveHandleCount==0,"never-active root cancellation releases resources");
        var pending=Create(entries[0].path);yield return null;UnityEngine.Object.Destroy(pending);
        while(AsyncEffect.ActiveHandleCount!=0)yield return null;
        Check(AsyncEffect.ActiveHandleCount==0,"in-flight cancellation releases resources");
        var reusable=Create(entries[0].path);reusable.SetActive(false);
        var instance=reusable.GetComponent<AsyncEffectInstance>();
        while(!instance.IsReady&&instance.Error==null)yield return null;
        reusable.SetActive(true);instance.Payload.SetActive(false);
        for(int i=0;i<2;i++)yield return null;
        Check(!reusable.activeSelf,"payload deactivation mirrors to reusable root");
        reusable.SetActive(true);
        Check(instance.Payload.activeSelf,"activating root reactivates payload");
        var extracted=instance.Payload.transform.GetChild(0).gameObject;
        instance.KeepChild(extracted);
        for(int i=0;i<2;i++)yield return null;
        Check(instance.Payload==extracted && extracted.transform.parent==reusable.transform,"extracted effect child retains stable owner");
        Check(AsyncEffect.ActiveHandleCount==1,"extracted child retains resource handle");
        UnityEngine.Object.Destroy(extracted);
        for(int i=0;i<5;i++)yield return null;
        Check(reusable==null&&AsyncEffect.ActiveHandleCount==0,"payload self-destruction cleans root and handle");
    }
    static void Step(){
        try{
            if(EditorApplication.timeSinceStartup>deadline)throw new TimeoutException("Effect validation timed out.");
            if(routine.MoveNext())return;Status="passed";Finish();
        }catch(Exception error){
            Status="failed";checks.Add(error.ToString());foreach(var root in roots)if(root!=null)UnityEngine.Object.Destroy(root);
            Debug.LogException(error);Finish();
        }
    }
    static void Finish(){EditorApplication.update-=Step;Directory.CreateDirectory("MigrationBackup/AsyncEffect");File.WriteAllLines("MigrationBackup/AsyncEffect/runtime-validation.txt",checks);}
}
