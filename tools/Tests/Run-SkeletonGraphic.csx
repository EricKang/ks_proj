if(!UnityEngine.Application.isPlaying || !LuaFramework.RuntimeAssets.IsReady)throw new System.Exception("Start hotupdate and wait at the normal login page first.");
var results=new System.Collections.Generic.List<string>();
void Check(bool value,string message){if(!value)throw new System.Exception(message);results.Add("PASS "+message);}
int baseline=LuaFramework.AsyncSpineInstance.ActiveHandleCount;
var catalog=UnityEngine.JsonUtility.FromJson<LuaFramework.AsyncSpineCatalogData>(System.IO.File.ReadAllText("Assets/LuaFramework/Resources/AsyncSpineCatalog.json"));
var paths=new System.Collections.Generic.List<string>();
paths.Add("Assets/LuaFramework/AB_Datas/FgSpine_hexie/SkillSpine10010.prefab");
foreach(var e in catalog.entries)if(e.path!=paths[0] && UnityEditor.AssetDatabase.LoadAssetAtPath<UnityEngine.GameObject>(e.path).GetComponentInChildren<Spine.Unity.SkeletonGraphic>(true)!=null)paths.Add(e.path);
Check(paths.Count>1,"SkeletonGraphic prefabs are included in the async catalog");
foreach(var path in paths){
 var source=UnityEditor.AssetDatabase.LoadAssetAtPath<UnityEngine.GameObject>(path).GetComponentInChildren<Spine.Unity.SkeletonGraphic>(true);
 var data=source.skeletonDataAsset.GetSkeletonData(false);
 UnityEngine.GameObject go=null;
 try{
  go=LuaFramework.AsyncSpineFactory.Create("path",path);
  var owner=go.GetComponent<LuaFramework.AsyncSpineInstance>();
  var graphic=go.GetComponentInChildren<Spine.Unity.SkeletonGraphic>(true);
  var skeleton=graphic.Skeleton;var state=graphic.AnimationState;
  Check(!owner.IsReady && graphic.skeletonDataAsset==null && skeleton.Bones.Count==0 && graphic.mainTexture==null,"empty graphic returned immediately: "+path);
  Check(state!=null && state.IsDeferredLoading,"stable empty animation state: "+path);
  var first=data.Animations.Items[0].Name;var latest=data.Animations.Items[data.Animations.Count-1].Name;
  state.SetAnimation(0,first,true);var track=state.SetAnimation(0,latest,false);track.TimeScale=0.7f;graphic.timeScale=0.35f;
  go.SetActive(false);
  for(int i=0;i<600&&!owner.IsReady&&owner.Error==null;i++)await System.Threading.Tasks.Task.Delay(50);
  Check(owner.IsReady && owner.Error==null,"inactive graphic completes loading: "+path+" "+owner.Error);
  Check(object.ReferenceEquals(skeleton,graphic.Skeleton)&&object.ReferenceEquals(state,graphic.AnimationState)&&go.GetComponentInChildren<Spine.Unity.SkeletonGraphic>(true)==graphic,"root, component, skeleton and state pointers retained: "+path);
  Check(object.ReferenceEquals(track,state.GetCurrent(0))&&track.Animation.Name==latest&&!track.Loop&&System.Math.Abs(track.TimeScale-0.7f)<0.001f&&System.Math.Abs(graphic.timeScale-0.35f)<0.001f,"latest animation, loop and speed restored: "+path);
  go.SetActive(true);graphic.Update(0);graphic.UpdateMesh();
  Check(graphic.GetLastMesh()!=null && graphic.mainTexture!=null,"mesh and texture hydrated: "+path);
 }finally{if(go!=null)UnityEngine.Object.Destroy(go);}
}
var lua=LuaFramework.LuaManager._lua;
lua.DoString("SG_LUA_COUNT=0; SG_LUA_ROOT=newSpine('skill','10010',nil,function(go) SG_LUA_COUNT=SG_LUA_COUNT+1 end)");
var luaRoot=(UnityEngine.GameObject)lua["SG_LUA_ROOT"];var luaOwner=luaRoot.GetComponent<LuaFramework.AsyncSpineInstance>();
for(int i=0;i<600&&!luaOwner.IsReady&&luaOwner.Error==null;i++)await System.Threading.Tasks.Task.Delay(50);
Check(luaOwner.IsReady && (double)lua["SG_LUA_COUNT"]==1,"original Lua newSpine skill10010 path and callback");
UnityEngine.Object.Destroy(luaRoot);lua.DoString("SG_LUA_ROOT=nil");
var cancel=LuaFramework.AsyncSpineFactory.Create("skill","10010");UnityEngine.Object.Destroy(cancel);
await System.Threading.Tasks.Task.Delay(500);
Check(LuaFramework.AsyncSpineInstance.ActiveHandleCount==baseline,"destroyed and cancelled graphic handles released");
var old=UnityEditor.AssetDatabase.LoadAssetAtPath<UnityEngine.GameObject>("Assets/LuaFramework/AB_Datas/SpineHero/Hero10010.prefab");
if(old!=null){
 var normal=LuaFramework.AsyncSpineFactory.Create("battle","10010");try{var a=normal.GetComponentInChildren<Spine.Unity.SkeletonAnimation>(true);var state=a.state;var sk=a.skeleton;var o=normal.GetComponent<LuaFramework.AsyncSpineInstance>();for(int i=0;i<600&&!o.IsReady&&o.Error==null;i++)await System.Threading.Tasks.Task.Delay(50);Check(o.IsReady&&object.ReferenceEquals(state,a.state)&&object.ReferenceEquals(sk,a.skeleton),"existing SkeletonAnimation loading and pointers retained");}finally{UnityEngine.Object.Destroy(normal);}
}
await System.Threading.Tasks.Task.Delay(250);
var json=Newtonsoft.Json.JsonConvert.SerializeObject(new {status="passed",checks=results.Count,graphics=paths.Count,results=results});
System.IO.Directory.CreateDirectory("MigrationBackup/AsyncSkeletonGraphic");
System.IO.File.WriteAllText("MigrationBackup/AsyncSkeletonGraphic/runtime-results.json",json);
return new {status="passed",checks=results.Count,graphics=paths.Count};
