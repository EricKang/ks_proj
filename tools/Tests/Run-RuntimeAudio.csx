if (!UnityEngine.Application.isPlaying || !LuaFramework.RuntimeAssets.IsReady) return "Start hotupdate first.";
var manager=global::AudioManager.Instance;
var source=manager.audioMgr;
var originalKg=global::GameConfig.BGM_KG;
var originalCross=manager.CrossDuration;
var originalTarget=manager.bgmVolumeTarget;
var originalPause=UnityEngine.AudioListener.pause;
var originalPlaying=source.isPlaying;
var originalClip=source.clip?source.clip.name:null;
var report=new System.Collections.Generic.List<string>();
try {
    global::GameConfig.BGM_KG=1;UnityEngine.AudioListener.pause=false;manager.CrossDuration=0.05f;manager.bgmVolumeTarget=0;
    manager.Stop(0);await System.Threading.Tasks.Task.Delay(200);
    manager.PlayBGM("main");
    report.Add(source.clip==null?"PASS BGM waits for its asynchronous clip":"FAIL BGM changed synchronously");
    for(int i=0;i<100&&(!source.clip||!source.isPlaying);i++)await System.Threading.Tasks.Task.Delay(100);
    report.Add(source.clip&&source.clip.name=="main"&&source.isPlaying?"PASS BGM starts after loading":"FAIL BGM did not start");
    manager.Stop(0.4f);manager.PlayBGM("main");
    await System.Threading.Tasks.Task.Delay(700);
    report.Add(source.clip&&source.clip.name=="main"&&source.isPlaying?"PASS restart supersedes an earlier fade stop":"FAIL an earlier fade stop suppressed restart");
    manager.PlayBGM("logo");manager.PlayBGM("maintitle");
    for(int i=0;i<100&&(!source.clip||source.clip.name!="maintitle"||!source.isPlaying);i++)await System.Threading.Tasks.Task.Delay(100);
    report.Add(source.clip&&source.clip.name=="maintitle"&&source.isPlaying?"PASS latest requested BGM wins during rapid switches":"FAIL an older BGM overwrote the latest request");
    manager.Stop(0);await System.Threading.Tasks.Task.Delay(150);
    manager.PlayBGM("main");manager.Stop(0);
    await System.Threading.Tasks.Task.Delay(500);
    report.Add(source.clip==null&&!source.isPlaying?"PASS stopped pending BGM cannot start later":"FAIL stopped BGM restarted");
} finally {
    manager.Stop(0);global::GameConfig.BGM_KG=originalKg;manager.CrossDuration=originalCross;manager.bgmVolumeTarget=originalTarget;UnityEngine.AudioListener.pause=originalPause;
    if(originalPlaying&&originalKg!=0&&!string.IsNullOrEmpty(originalClip))manager.PlayBGM(originalClip);
}
var output=string.Join("\n",report);
System.IO.File.WriteAllText("MigrationBackup/AsyncResources/runtime-audio-results.txt",output);
return output;