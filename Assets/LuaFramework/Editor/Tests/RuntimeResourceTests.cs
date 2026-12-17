using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using LuaInterface;
using LuaFramework;
using LG;
using UnityEditor;
using UnityEngine;

public static class RuntimeResourceTests {
    [Serializable] public sealed class Report {public string status;public int failed;public List<string> results=new List<string>();}
    public static Report Result=new Report{status="idle"};
    static readonly List<Action> cleanup=new List<Action>();
    static readonly List<GameObject> temporary=new List<GameObject>();
    static void Check(bool value,string message){Result.results.Add((value?"PASS ":"FAIL ")+message);if(!value)Result.failed++;Save();}
    static void Save(){Directory.CreateDirectory("MigrationBackup/AsyncResources");File.WriteAllText("MigrationBackup/AsyncResources/runtime-tests.json",JsonUtility.ToJson(Result,true));}
    static GameObject Go(string name){var go=new GameObject("RuntimeTests_"+name);temporary.Add(go);return go;}
    static IEnumerator Frames(int count){for(int i=0;i<count;i++)yield return null;}
    static IEnumerator Wait(Func<bool> ready,float seconds=20){float end=Time.realtimeSinceStartup+seconds;while(!ready()&&Time.realtimeSinceStartup<end)yield return null;Check(ready(),"operation completed before timeout");}
    public static void Run(){Result=new Report{status="running"};temporary.Clear();cleanup.Clear();Save();RuntimeAssets.Run(Guard(Execute()));}
    static IEnumerator Guard(IEnumerator test) {
        while(true){bool next;object item;try{next=test.MoveNext();item=next?test.Current:null;}catch(Exception error){Check(false,error.ToString());Cleanup();Result.status="failed";Save();yield break;}if(!next)break;yield return item;}
        Cleanup();Result.status=Result.failed==0?"passed":"failed";Save();
    }
    static void Cleanup(){foreach(var action in cleanup)action();cleanup.Clear();foreach(var go in temporary)if(go)UnityEngine.Object.Destroy(go);temporary.Clear();}
    static IEnumerator Execute() {
        Check(RuntimeAssets.IsReady&&string.IsNullOrEmpty(RuntimeAssets.Error),"bootstrap initialized without error");
        var bytes=RuntimeAssets.ReadLua("Main.lua");
        Check(bytes!=null&&bytes.Length>0,"Lua source is available in the prefetched pack");
        Check(ReferenceEquals(bytes,LuaFileUtils.Instance.ReadFile("Main.lua")),"Lua loader returns the preloaded byte array");
        Check(ReferenceEquals(bytes,RuntimeAssets.ReadLua(Application.dataPath+"/LuaFramework/Lua/Main.lua")),"absolute editor script paths resolve to memory");
        var tex=RuntimeAssets.GetCached<Texture2D>("_2dxFX_WaterTXT");
        Check(tex!=null,"third-party texture is available from bootstrap cache");
        var owner=Go("texture");
        bool complete=false;
        RuntimeAssets.Load<Texture2D>(owner.transform,"texture","_2dxFX_WaterTXT",value=>complete=value==tex);
        Check(!complete,"cached success callback is deferred");
        yield return Wait(()=>complete);
        Check(complete,"cached texture callback returns the expected asset");
        bool old=false,latest=false;
        RuntimeAssets.Load<Texture2D>(owner.transform,"replace","_2dxFX_WaterTXT",value=>old=true);
        RuntimeAssets.Load<Texture2D>(owner.transform,"replace","CameraFilterPack_TV_Noise",value=>latest=true);
        yield return Wait(()=>latest);
        Check(!old&&latest,"replacement suppresses a stale completion");
        bool clearedOld=false,reused=false;
        RuntimeAssets.Load<Texture2D>(owner.transform,"clear-reuse","_2dxFX_WaterTXT",value=>clearedOld=true);
        RuntimeAssets.ReleaseOwner(owner.transform);
        RuntimeAssets.Load<Texture2D>(owner.transform,"clear-reuse","_2dxFX_WaterTXT",value=>reused=true);
        yield return Wait(()=>reused);
        Check(!clearedOld&&reused,"clearing and reusing an owner cannot revive an earlier request");
        GameObject legacySpine=null;
        RuntimeAssets.Run(RuntimeLegacyResources.Instance("spinehero_hero10001","Hero10001",value=>legacySpine=value));
        Check(legacySpine!=null,"legacy Spine instance callback returns an empty object immediately");
        temporary.Add(legacySpine);
        var legacyAnimation=legacySpine.GetComponentInChildren<Spine.Unity.SkeletonAnimation>(true);
        var legacyState=legacyAnimation.state;
        Check(legacyState!=null&&legacyAnimation.skeleton!=null,"inactive legacy Spine instance already has stable runtime pointers");
        legacyAnimation.state.SetAnimation(0,"idle",true);
        legacySpine.SetActive(true);
        yield return Wait(()=>legacySpine.GetComponent<AsyncSpineInstance>().IsReady);
        Check(ReferenceEquals(legacyState,legacyAnimation.state),"legacy Spine hydration preserves the animation state pointer");
        UnityEngine.Object.Destroy(legacySpine);yield return Frames(4);
        bool bad=false;
        RuntimeAssets.Load<Texture2D>(owner.transform,"missing","Missing/RuntimeTest",value=>bad=true,error=>bad=true);
        Check(!bad,"failure callback is deferred");
        yield return Wait(()=>bad);
        bool destroyed=false;var pending=Go("pending");
        RuntimeAssets.Load<Texture2D>(pending.transform,"texture","_2dxFX_WaterTXT",value=>destroyed=true);
        UnityEngine.Object.Destroy(pending);yield return Frames(4);
        Check(!destroyed,"destroyed owner suppresses pending completion");
        var inactive=Go("inactive");inactive.SetActive(false);bool hidden=false;
        RuntimeAssets.Load<Texture2D>(inactive.transform,"texture","_2dxFX_WaterTXT",value=>hidden=true);
        yield return Wait(()=>hidden);
        Check(hidden,"inactive live owner can finish preloading");
        UnityEngine.Object.Destroy(inactive);UnityEngine.Object.Destroy(owner);yield return Frames(4);

        var catalog=JsonUtility.FromJson<RuntimeAssetCatalog>(File.ReadAllText("Assets/LuaFramework/Generated/RuntimeAssets/RuntimeAssetCatalog.json"));
        var audio=catalog.entries.First(x=>x.path.IndexOf("/Sound/Se/",StringComparison.OrdinalIgnoreCase)>=0);
        var parent=Go("audioParent");var child=Go("audioChild").AddComponent<AudioSource>();AudioClip clip=null;
        int baseline=RuntimeAssets.ActiveHandleCount;
        RuntimeAssets.Load<AudioClip>(parent.transform,"clip",audio.address,value=>clip=value);
        yield return Wait(()=>clip!=null);
        if(clip!=null) {
            child.clip=clip;RuntimeAssets.RetainAudio(child,clip);
            UnityEngine.Object.Destroy(parent);yield return Frames(4);
            Check(child.clip==clip&&clip!=null,"child audio source retains its clip after the loader owner is destroyed");
            UnityEngine.Object.Destroy(child.gameObject);yield return Frames(4);
            Check(RuntimeAssets.ActiveHandleCount==baseline,"audio handle releases after the final owner is destroyed");
        }
        var prefabEntry=catalog.entries.First(x=>x.path.EndsWith("/Atlas/HeroAtlas.prefab",StringComparison.OrdinalIgnoreCase));
        var request=Go("prefabRequest");GameObject prefab=null,instance=null;
        baseline=RuntimeAssets.ActiveHandleCount;
        RuntimeAssets.Load<GameObject>(request.transform,"prefab",prefabEntry.address,value=>{
            prefab=value;instance=UnityEngine.Object.Instantiate(value);temporary.Add(instance);RuntimeAssets.Retain(instance.transform,value);
        });
        yield return Wait(()=>instance!=null);
        UnityEngine.Object.Destroy(request);yield return Frames(4);
        Check(instance!=null&&prefab!=null,"instantiated view retains its prefab and dependencies");
        UnityEngine.Object.Destroy(instance);yield return Frames(4);
        Check(RuntimeAssets.ActiveHandleCount==baseline,"prefab handle releases with the final view");

        var lua=LuaManager._lua;
        string fixture=Path.Combine(Directory.GetParent(Application.dataPath).FullName,"MigrationBackup","AsyncResources","config-fixture.txt");
        File.WriteAllText(fixture,"async-config-fixture");
        lua["RT_CONFIG_PATH"]=fixture;
        lua.DoString("RT_CONFIG_DONE=false; RT_CONFIG_VALUE=nil; LuaFramework.FileUtil.Instance:LoadFile(RT_CONFIG_PATH,function(value) RT_CONFIG_VALUE=value; RT_CONFIG_DONE=true end)");
        Check(!(bool)lua["RT_CONFIG_DONE"],"configuration callback is deferred");
        yield return Wait(()=>(bool)lua["RT_CONFIG_DONE"]);
        Check((string)lua["RT_CONFIG_VALUE"]=="async-config-fixture","custom Addressables provider reads persistent text");
        Check(LuaFramework.Util.GetFileText(fixture)=="async-config-fixture","synchronous compatibility accessor uses the async text cache");
        yield return Frames(2);
        Check(RuntimeTextFiles.ActiveRequestCount==0,"text operation releases its handle after completion");
        lua["RT_CONFIG_PATH"]=fixture+".missing";
        lua.DoString("RT_CONFIG_DONE=false;LuaFramework.FileUtil.Instance:LoadFile(RT_CONFIG_PATH,function(value)RT_CONFIG_VALUE=value;RT_CONFIG_DONE=true end)");
        yield return Wait(()=>(bool)lua["RT_CONFIG_DONE"]);
        Check((string)lua["RT_CONFIG_VALUE"]=="","missing optional configuration returns empty text");
        yield return Frames(2);
        Check(RuntimeTextFiles.ActiveRequestCount==0,"missing-file operation also releases");

        var voice=global::VoiceManager.Instance;float volume=voice.audioMgr.volume;int originalVoice=GameConfig.VOICE_KG;cleanup.Add(()=>{voice.audioMgr.volume=volume;GameConfig.VOICE_KG=originalVoice;});GameConfig.VOICE_KG=1;voice.audioMgr.volume=0;
        var voiceEntry=catalog.entries.Where(x=>x.path.IndexOf("/Sound/Voice/",StringComparison.OrdinalIgnoreCase)>=0)
            .Where(x=>LG.LocalInfoMgr.Info.VoiceLanguage!=2||x.asset.StartsWith("jp_",StringComparison.Ordinal))
            .OrderBy(x=>new FileInfo(x.path).Length).First();
        string voiceName=LG.LocalInfoMgr.Info.VoiceLanguage==2?voiceEntry.asset.Substring(3):voiceEntry.asset;
        lua.DoString("RT_VOICE_STARTED=0;RT_VOICE_FINISHED=0;RT_VOICE_DURATION=-1;function RT_VOICE_START(duration)RT_VOICE_STARTED=RT_VOICE_STARTED+1;RT_VOICE_DURATION=duration end;function RT_VOICE_END()RT_VOICE_FINISHED=RT_VOICE_FINISHED+1 end");
        voice.PlayVoiceAsync(voiceName,lua.GetFunction("RT_VOICE_START"),lua.GetFunction("RT_VOICE_END"));
        Check(Convert.ToDouble(lua["RT_VOICE_STARTED"])==0,"voice start callback waits for asynchronous audio loading");
        yield return Wait(()=>Convert.ToDouble(lua["RT_VOICE_STARTED"])>0);
        Check(Convert.ToDouble(lua["RT_VOICE_DURATION"])>0,"voice start callback reports clip duration");
        yield return Wait(()=>Convert.ToDouble(lua["RT_VOICE_FINISHED"])>0,40);
        Check(Convert.ToDouble(lua["RT_VOICE_STARTED"])==1&&Convert.ToDouble(lua["RT_VOICE_FINISHED"])==1,"voice start and finish callbacks each run once");
        lua.DoString("RT_VOICE_STARTED=0;RT_VOICE_FINISHED=0");
        voice.PlayVoiceAsync(voiceName,lua.GetFunction("RT_VOICE_START"),lua.GetFunction("RT_VOICE_END"));
        voice.Stop();yield return Frames(6);
        Check(Convert.ToDouble(lua["RT_VOICE_STARTED"])==0&&Convert.ToDouble(lua["RT_VOICE_FINISHED"])==0,"stopped voice ignores pending callbacks");
        voice.audioMgr.volume=volume;

        var frozen=Go("thirdParty").AddComponent<UnityEngine.UI.Image>();
        var fx=frozen.gameObject.AddComponent<_2dxFX_Frozen>();
        yield return Frames(3);
        Check(fx.__MainTex2==RuntimeAssets.GetCached<Texture2D>("_2dxFX_FrozenTXT"),"2DxFX component uses the Addressables bootstrap texture");
        var camera=Go("camera").AddComponent<Camera>();camera.enabled=false;
        camera.gameObject.AddComponent<CameraFilterPack_Noise_TV>();yield return Frames(3);
        Check(camera.GetComponent<CameraFilterPack_Noise_TV>()!=null,"camera filter initializes after bootstrap");
        var atlas=Go("atlas");var atlasLoader=atlas.AddComponent<LoadAtlas>();atlasLoader.Path="Atlas/Stones";
        yield return Wait(()=>atlas.transform.childCount>0);
        yield return Frames(3);
        Check(atlasLoader==null&&atlas.GetComponentsInChildren<UnityEngine.UI.Image>().All(x=>x.sprite!=null),"async atlas children retain their sprites after the loader component is destroyed");
        UnityEngine.Object.Destroy(atlas);UnityEngine.Object.Destroy(frozen.gameObject);UnityEngine.Object.Destroy(camera.gameObject);yield return Frames(4);

        lua.DoString("RT_BG_DONE=false;require('Utils.AsyncUI').run(function() require('Utils.LuaResManager'):loadBg(0,function(p)RT_BG_GO=newObject(p);RT_BG_GO:SetActive(false);RT_BG_DONE=true end) end)");
        Check(!(bool)lua["RT_BG_DONE"],"battle background is deferred");
        yield return Wait(()=>(bool)lua["RT_BG_DONE"]);
        var bg=lua["RT_BG_GO"] as GameObject;
        Check(bg!=null,"battle background loads and instantiates through the Lua resource facade");
        if(bg)temporary.Add(bg);
        lua.DoString("RT_SELECT_DONE=false;resMgr:LoadFgHeroSelectAysn('10001',function(go)RT_SELECT_GO=go;RT_SELECT_DONE=true end)");
        Check(!(bool)lua["RT_SELECT_DONE"],"hero selection prefab callback is asynchronous");
        yield return Wait(()=>(bool)lua["RT_SELECT_DONE"]);
        var select=lua["RT_SELECT_GO"] as GameObject;Check(select!=null,"legacy hero selection wrapper loads a real Addressables instance");if(select)temporary.Add(select);
        var shader=AssetDatabase.LoadAssetAtPath<Shader>("Assets/LuaFramework/RetimeShader/RuleShader.shader");
        var maskMaterial=new Material(shader);cleanup.Add(()=>{if(maskMaterial)UnityEngine.Object.Destroy(maskMaterial);});
        lua["RT_MASK_MATERIAL"]=maskMaterial;
        lua.DoString("RT_MASK_DONE=false;runSpriteSequence(function() require('RetimeEngine.Manager.BgManager'):ChangeRuleImg(RT_MASK_MATERIAL,'10');RT_MASK_DONE=true end)");
        Check(!(bool)lua["RT_MASK_DONE"],"story mask waits for its asynchronous texture");
        yield return Wait(()=>(bool)lua["RT_MASK_DONE"]);
        Check(maskMaterial.GetTexture("_Mask")!=null&&maskMaterial.GetTexture("_Mask").name=="10","story mask is assigned before the Lua sequence resumes");
        lua.DoString("RT_MASK_OLD=false;RT_MASK_NEW=false;runSpriteSequence(function()require('RetimeEngine.Manager.BgManager'):ChangeRuleImg(RT_MASK_MATERIAL,'9');RT_MASK_OLD=true end);runSpriteSequence(function()require('RetimeEngine.Manager.BgManager'):ChangeRuleImg(RT_MASK_MATERIAL,'5');RT_MASK_NEW=true end)");
        yield return Wait(()=>(bool)lua["RT_MASK_NEW"]);
        Check(!(bool)lua["RT_MASK_OLD"]&&maskMaterial.GetTexture("_Mask").name=="5","superseded story mask cannot overwrite the newest transition");
        UnityEngine.Object.Destroy(maskMaterial);yield return Frames(5);

        var se=global::SeManager.Instance;int originalSe=GameConfig.SE_KG;GameConfig.SE_KG=1;cleanup.Add(()=>GameConfig.SE_KG=originalSe);
        var loops=(Dictionary<int,GameObject>)typeof(global::SeManager).GetField("loopSes",System.Reflection.BindingFlags.Instance|System.Reflection.BindingFlags.NonPublic).GetValue(se);
        se.PlayStoryLoopSe(audio.asset,987001,0);se.PlayStoryLoopSe(audio.asset,987002,0);
        yield return Wait(()=>loops.ContainsKey(987001)&&loops.ContainsKey(987002)&&loops[987001].GetComponent<AudioSource>().clip&&loops[987002].GetComponent<AudioSource>().clip);
        Check(loops[987001]!=loops[987002],"concurrent story loops have independent owners and callbacks");
        se.StopStoryLoopSe(987001,0);se.StopStoryLoopSe(987002,0);
        se.PlayStoryLoopSe(audio.asset,987003,0);var cancelledLoop=loops[987003];se.StopStoryLoopSe(987003,0);yield return Frames(6);
        Check(!loops.ContainsKey(987003)&&cancelledLoop==null,"stopping a pending story loop prevents it from starting later");


        lua.DoString("RT_TEXT_CANCELLED_CALLBACK=false;function RT_TEXT_CANCEL()RT_TEXT_CANCELLED_CALLBACK=true end");
        RuntimeTextFiles.Load(fixture,lua.GetFunction("RT_TEXT_CANCEL"));
        RuntimeTextFiles.Shutdown();yield return Frames(5);
        Check(!(bool)lua["RT_TEXT_CANCELLED_CALLBACK"]&&RuntimeTextFiles.ActiveRequestCount==0,"configuration shutdown suppresses pending callbacks and releases handles");
        Check(RuntimeTextFiles.ActiveRequestCount==0,"configuration operations remain balanced after the suite");
    }
}
