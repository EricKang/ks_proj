if(!UnityEngine.Application.isPlaying||!LuaFramework.RuntimeAssets.IsReady)throw new System.Exception("Start hotupdate first");
int checks=0;
void Check(bool value,string label){if(!value)throw new System.Exception(label);checks++;}
void Same(UnityEngine.Transform a,UnityEngine.Transform b,string label){
 Check(UnityEngine.Vector3.Distance(a.position,b.position)<0.001f,label+" position");
 Check(UnityEngine.Quaternion.Angle(a.rotation,b.rotation)<0.05f,label+" rotation");
 Check(UnityEngine.Vector3.Distance(a.lossyScale,b.lossyScale)<0.001f,label+" scale");
}
foreach(var id in new[]{"10001/Atk","10005/20041","10005/20041_1011"})foreach(var facing in new[]{0,180}){
 var stage=new UnityEngine.GameObject("EffectExtractionParity");stage.SetActive(false);UnityEngine.GameObject root=null;
 try{
  var hero=new UnityEngine.GameObject("Caster");hero.transform.SetParent(stage.transform,false);hero.transform.position=new UnityEngine.Vector3(3,2,0);
  var target=new UnityEngine.GameObject("Target");target.transform.SetParent(stage.transform,false);target.transform.position=new UnityEngine.Vector3(8,-1,0);target.transform.localEulerAngles=new UnityEngine.Vector3(0,facing,0);
  var source=UnityEditor.AssetDatabase.LoadAssetAtPath<UnityEngine.GameObject>("Assets/LuaFramework/AB_Datas/SkillFx/"+id+".prefab");
  var old=UnityEngine.Object.Instantiate(source,stage.transform,false);old.transform.SetParent(hero.transform);old.transform.localScale=UnityEngine.Vector3.one;old.transform.localPosition=UnityEngine.Vector3.zero;
  UnityEngine.Transform Select(UnityEngine.GameObject go){return id.StartsWith("10001")?go.transform.Find("Bust").GetComponentInChildren<LG.AutoDeactive>(true).transform:go.transform.Find("buff_jufeng");}
  var oldNode=Select(old);oldNode.SetParent(target.transform);oldNode.localScale=UnityEngine.Vector3.one;oldNode.localPosition=UnityEngine.Vector3.zero;
  root=LuaFramework.AsyncEffect.Create("skill",id);root.transform.SetParent(hero.transform);root.transform.localScale=UnityEngine.Vector3.one;root.transform.localPosition=UnityEngine.Vector3.zero;
  var owner=root.GetComponent<LuaFramework.AsyncEffectInstance>();
  for(int i=0;i<600&&!owner.IsReady&&owner.Error==null;i++)await System.Threading.Tasks.Task.Delay(50);
  Check(owner.IsReady&&owner.Error==null,id+" ready");
  var child=Select(owner.Payload);var transform=root.transform;var pos=transform.position;var rot=transform.rotation;var scale=transform.localScale;var matrix=transform.localToWorldMatrix;int pointer=root.GetInstanceID();
  owner.KeepChild(child.gameObject);
  Check(root.GetInstanceID()==pointer&&owner.Payload==child.gameObject,id+" stable root and selected child");
  float rootDelta=0;for(int k=0;k<16;k++)rootDelta=UnityEngine.Mathf.Max(rootDelta,UnityEngine.Mathf.Abs(matrix[k]-transform.localToWorldMatrix[k]));
  Check(rootDelta<0.0001f,id+" caller root pose retained, delta="+rootDelta+", before="+rot.eulerAngles+", after="+transform.eulerAngles);
  transform.SetParent(target.transform);transform.localScale=UnityEngine.Vector3.one;transform.localPosition=UnityEngine.Vector3.zero;
  Same(oldNode,child,id+" facing "+facing);
  var before=oldNode.GetComponentsInChildren<LG.RandomRotate>(true);var after=child.GetComponentsInChildren<LG.RandomRotate>(true);Check(before.Length==after.Length,"same random rotation components");
  var saved=UnityEngine.Random.state;
  try{for(int i=0;i<before.Length;i++){var method=typeof(LG.RandomRotate).GetMethod("OnEnable",System.Reflection.BindingFlags.Instance|System.Reflection.BindingFlags.NonPublic);UnityEngine.Random.InitState(4000+i);method.Invoke(before[i],null);UnityEngine.Random.InitState(4000+i);method.Invoke(after[i],null);}Same(oldNode,child,id+" random rotation reactivation");}
  finally{UnityEngine.Random.state=saved;}
 }finally{if(root!=null)UnityEngine.Object.Destroy(root);UnityEngine.Object.Destroy(stage);}
 await System.Threading.Tasks.Task.Delay(200);
}
await System.Threading.Tasks.Task.Delay(300);
Check(LuaFramework.AsyncEffect.ActiveHandleCount==0,"all extracted handles released");
var result=new{status="passed",cases=6,checks};System.IO.Directory.CreateDirectory("MigrationBackup/EffectTransformReview");System.IO.File.WriteAllText("MigrationBackup/EffectTransformReview/extraction-results.json",Newtonsoft.Json.JsonConvert.SerializeObject(result));return result;
