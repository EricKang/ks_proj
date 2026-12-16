using System;
using System.IO;
using System.Linq;
using System.Collections;
using System.Collections.Generic;
using LuaFramework;
using UnityEditor;
using UnityEngine;
using UnityEngine.UI;

public static class AsyncSpriteRegression {
    static IEnumerator routine;static List<string> checks=new List<string>();
    static List<GameObject> objects=new List<GameObject>();static double deadline;
    public static string Status {get;private set;}
    static void Check(bool condition,string text) {checks.Add((condition?"PASS ":"FAIL ")+text);if(!condition)throw new Exception(text);}
    static Image Image() {var go=new GameObject("SpriteRegression",typeof(RectTransform),typeof(CanvasRenderer),typeof(Image));objects.Add(go);return go.GetComponent<Image>();}
    static AsyncSpriteTarget Load(Component image,AsyncSpriteEntry entry) {return AsyncSprite.Load(image,"",entry.path,"");}
    public static void Run() {
        if(!EditorApplication.isPlaying)throw new Exception("Start Play Mode.");
        checks.Clear();objects.Clear();Status="running";Application.runInBackground=true;
        deadline=EditorApplication.timeSinceStartup+90;routine=Tests();
        EditorApplication.update-=Step;EditorApplication.update+=Step;
    }
    static IEnumerator Tests() {
        var entries=JsonUtility.FromJson<AsyncSpriteCatalog>(File.ReadAllText("Assets/LuaFramework/Resources/AsyncSpriteCatalog.json")).entries;
        Check(entries.Length>0,"generated Sprite catalog");
        var sources=new[]{"EventBanner/","Dress/","HeroList/","StoryBg/","StoryHero/","Common/TutoImg/"}
            .Select(folder=>entries.First(e=>e.path.Contains("/"+folder)&&!e.multiple)).ToArray();
        foreach(var source in sources) {
            var image=Image();image.color=new Color(.2f,.3f,.4f,.6f);
            image.rectTransform.sizeDelta=new Vector2(31,59);
            image.overrideSprite=AsyncSprite.Transparent;
            var owner=Load(image,source);
            Check(image.sprite==AsyncSprite.Transparent && image.overrideSprite==image.sprite && !owner.IsReady,"transparent image returned immediately");
            while(!owner.IsReady&&owner.Error==null)yield return null;
            Check(owner.Error==null && image.sprite!=AsyncSprite.Transparent,"real Addressable Sprite assigned "+source.path);
            Check(image.rectTransform.sizeDelta==new Vector2(31,59)&&Mathf.Approximately(image.color.a,.6f),"caller layout and color retained");
            var go=image.gameObject;UnityEngine.Object.Destroy(go);yield return null;yield return null;
        }
        var latest=Image();var first=Load(latest,sources[0]);Load(latest,sources[1]);
        while(!first.IsReady&&first.Error==null)yield return null;
        Check(latest.sprite.name==sources[1].name,"latest request wins");
        var hidden=Image();hidden.gameObject.SetActive(false);var hiddenOwner=Load(hidden,sources[0]);
        while(!hiddenOwner.IsReady&&hiddenOwner.Error==null)yield return null;
        Check(hiddenOwner.IsReady,"inactive Image finishes loading");
        var cancelled=Image();Load(cancelled,sources[2]);UnityEngine.Object.Destroy(cancelled.gameObject);
        yield return null;yield return null;yield return null;
        var goRenderer=new GameObject("SpriteRendererRegression",typeof(SpriteRenderer));objects.Add(goRenderer);
        var renderer=goRenderer.GetComponent<SpriteRenderer>();var rendererOwner=Load(renderer,sources[0]);
        Check(renderer.sprite==AsyncSprite.Transparent,"SpriteRenderer transparent placeholder");
        while(!rendererOwner.IsReady&&rendererOwner.Error==null)yield return null;
        Check(rendererOwner.IsReady&&renderer.sprite!=AsyncSprite.Transparent,"SpriteRenderer async assignment");
        foreach(var go in objects)if(go!=null)UnityEngine.Object.Destroy(go);
        for(int i=0;i<8;i++)yield return null;
        Check(AsyncSprite.ActiveHandleCount==0,"all sprite handles released after destroy/cancel");
    }
    static void Step() {
        try {
            if(EditorApplication.timeSinceStartup>deadline)throw new TimeoutException("Sprite regression timeout.");
            if(routine.MoveNext())return;
            Status="passed";Finish();
        }catch(Exception error) {
            checks.Add(error.ToString());Status="failed";
            foreach(var go in objects)if(go!=null)UnityEngine.Object.Destroy(go);
            Debug.LogException(error);Finish();
        }
    }
    static void Finish() {
        EditorApplication.update-=Step;Directory.CreateDirectory("MigrationBackup/AsyncSprite");
        File.WriteAllLines("MigrationBackup/AsyncSprite/runtime-validation.txt",checks);
    }
}
