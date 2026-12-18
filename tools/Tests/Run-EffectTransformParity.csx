if(!UnityEngine.Application.isPlaying||!LuaFramework.RuntimeAssets.IsReady)throw new System.Exception("Start hotupdate and wait for resources first.");
var lua=LuaFramework.LuaManager._lua;
lua["ET_BASELINE"]=System.IO.File.ReadAllText("tools/Tests/Fixtures/SkillFx-before-async.lua");
var catalog=UnityEngine.JsonUtility.FromJson<LuaFramework.AsyncEffectCatalog>(System.IO.File.ReadAllText("Assets/LuaFramework/Resources/AsyncEffectCatalog.json"));
int checkedPrefabs=0,checks=0;
var results=new System.Collections.Generic.List<string>();
foreach(var entry in catalog.entries){
 var source=UnityEditor.AssetDatabase.LoadAssetAtPath<UnityEngine.GameObject>(entry.path);
 var bullet=source.transform.Find("Bullet");var bust=source.transform.Find("Bust");
 if((bullet==null||bullet.childCount==0)&&(bust==null||bust.childCount==0))continue;
 var stage=new UnityEngine.GameObject("EffectTransformParity");stage.SetActive(false);UnityEngine.GameObject root=null;
 try{
  var hero=new UnityEngine.GameObject("Caster");hero.transform.SetParent(stage.transform,false);hero.transform.position=new UnityEngine.Vector3(3,2,0);
  var target=new UnityEngine.GameObject("Target");target.transform.SetParent(stage.transform,false);target.transform.position=new UnityEngine.Vector3(8,-1,0);
  var direct=UnityEngine.Object.Instantiate(source,stage.transform,false);direct.transform.SetParent(hero.transform);direct.transform.localScale=UnityEngine.Vector3.one;direct.transform.localPosition=UnityEngine.Vector3.zero;
  root=LuaFramework.AsyncEffect.Create("path",entry.path);root.transform.SetParent(hero.transform);root.transform.localScale=UnityEngine.Vector3.one;root.transform.localPosition=UnityEngine.Vector3.zero;
  var owner=root.GetComponent<LuaFramework.AsyncEffectInstance>();
  for(int i=0;i<600&&!owner.IsReady&&owner.Error==null;i++)await System.Threading.Tasks.Task.Delay(50);
  if(!owner.IsReady)throw new System.Exception(entry.path+": "+owner.Error);
  if(UnityEngine.Vector3.Distance(direct.transform.position,owner.Payload.transform.position)>0.001f)throw new System.Exception("Initial root differs "+entry.path);
  // Freeze only random rotation in both temporary copies to compare coordinate semantics deterministically.
  foreach(var random in direct.GetComponentsInChildren<LG.RandomRotate>(true))random.enabled=false;
  foreach(var random in owner.Payload.GetComponentsInChildren<LG.RandomRotate>(true))random.enabled=false;
  lua["ET_DIRECT"]=direct;lua["ET_WRAPPER"]=root;lua["ET_PAYLOAD"]=owner.Payload;lua["ET_TARGET"]=target;
  try{lua.DoString(System.IO.File.ReadAllText("tools/Tests/EffectTransformParity.lua"));}
  catch(System.Exception e){throw new System.Exception(entry.path+": "+e.Message,e);}
  checks+=(int)(double)lua["ET_PARITY_CHECKS"];checkedPrefabs++;results.Add(entry.path);
 }finally{if(root!=null)UnityEngine.Object.Destroy(root);UnityEngine.Object.Destroy(stage);}
 await System.Threading.Tasks.Task.Delay(60);
 System.IO.Directory.CreateDirectory("MigrationBackup/EffectTransformReview");
 System.IO.File.WriteAllText("MigrationBackup/EffectTransformReview/parity-progress.json",Newtonsoft.Json.JsonConvert.SerializeObject(new{checkedPrefabs,checks,last=entry.path}));
}
lua.DoString("ET_BASELINE=nil;ET_DIRECT=nil;ET_WRAPPER=nil;ET_PAYLOAD=nil;ET_TARGET=nil;ET_PARITY_CHECKS=nil");
await System.Threading.Tasks.Task.Delay(500);
if(LuaFramework.AsyncEffect.ActiveHandleCount!=0)throw new System.Exception("Effect handles were not released");
var report=new{status="passed",prefabs=checkedPrefabs,checks,paths=results};
System.IO.File.WriteAllText("MigrationBackup/EffectTransformReview/parity-results.json",Newtonsoft.Json.JsonConvert.SerializeObject(report));
return new{status="passed",prefabs=checkedPrefabs,checks};
