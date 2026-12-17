using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using LuaInterface;
using UnityEngine;
using UnityEngine.AddressableAssets;
using UnityEngine.ResourceManagement.AsyncOperations;
using UnityEngine.ResourceManagement.ResourceLocations;
using UnityEngine.ResourceManagement.ResourceProviders;

namespace LuaFramework {
    // Persistent configuration is not a catalog asset. A provider gives it the same async handle lifecycle.
    public sealed class RuntimeLocalTextProvider:ResourceProviderBase {
        public override Type GetDefaultType(IResourceLocation location){return typeof(TextAsset);}
        public override async void Provide(ProvideHandle handle){
            TextAsset asset=null;Exception error=null;
            try{asset=new TextAsset(await ReadText(handle.Location.InternalId));}catch(Exception exception){error=exception;}
            handle.Complete(asset,error==null,error);
        }
        static async Task<string> ReadText(string path) {
            if(!File.Exists(path))return "";
            using(var stream=new FileStream(path,FileMode.Open,FileAccess.Read,FileShare.Read,4096,true))
            using(var reader=new StreamReader(stream))return await reader.ReadToEndAsync();
        }
        static IEnumerator Read(ProvideHandle handle) {
            var task=ReadText(handle.Location.InternalId);
            while(!task.IsCompleted)yield return null;
            if(task.IsFaulted){handle.Complete<TextAsset>(null,false,task.Exception);yield break;}
            handle.Complete(new TextAsset(task.Result),true,null);
        }
        public override void Release(IResourceLocation location,object asset) {
            var text=asset as TextAsset;if(text!=null){if(Application.isPlaying)UnityEngine.Object.Destroy(text);else UnityEngine.Object.DestroyImmediate(text);}
        }
    }
    public static class RuntimeTextFiles {
        static bool registered;
        static int nextId;
        static readonly Dictionary<string,string> cache=new Dictionary<string,string>(StringComparer.OrdinalIgnoreCase);
        public static bool TryGetCached(string path,out string value){return cache.TryGetValue(path,out value);}
        sealed class Request {
            public AsyncOperationHandle<TextAsset> handle; public LuaFunction callback; public bool finished;public string path;
        }
        static readonly Dictionary<int,Request> requests=new Dictionary<int,Request>();
        public static int ActiveRequestCount {get{return requests.Count;}}
        public static void Load(string path,LuaFunction callback) {
            if(!registered) {
                if(!Addressables.ResourceManager.ResourceProviders.Any(x=>x.ProviderId==typeof(RuntimeLocalTextProvider).FullName))
                    Addressables.ResourceManager.ResourceProviders.Add(new RuntimeLocalTextProvider());
                registered=true;
            }
            var location=new ResourceLocationBase("LocalText/"+path,path,typeof(RuntimeLocalTextProvider).FullName,typeof(TextAsset));
            var request=new Request{path=path,callback=callback,handle=Addressables.LoadAssetAsync<TextAsset>(location)};
            int id=++nextId;requests[id]=request;
            RuntimeAssets.Run(Complete(id,request));
        }
        static IEnumerator Complete(int id,Request request) {
            while(!request.finished&&request.handle.IsValid()&&!request.handle.IsDone)yield return null;
            yield return null;
            if(request.finished||!request.handle.IsValid())yield break;
            try {
                if(request.handle.Status==AsyncOperationStatus.Succeeded)cache[request.path]=request.handle.Result.text;
                if(request.callback!=null&&request.callback.IsAlive) {
                    if(request.handle.Status==AsyncOperationStatus.Succeeded)request.callback.Call(request.handle.Result.text);
                    else {Debug.LogError("Configuration load failed: "+request.handle.OperationException);request.callback.Call("");}
                }
            } finally {Release(id,request);}
        }
        static void Release(int id,Request request) {
            if(request.finished)return;request.finished=true;requests.Remove(id);
            if(request.callback!=null){request.callback.Dispose();request.callback=null;}
            if(request.handle.IsValid())Addressables.Release(request.handle);
        }
        public static void Shutdown(){foreach(var pair in new List<KeyValuePair<int,Request>>(requests))Release(pair.Key,pair.Value);registered=false;}
        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
        static void Reset(){requests.Clear();cache.Clear();nextId=0;registered=false;}
    }
}
