using System;
using System.Collections;
using UnityEngine;
using UnityEngine.AddressableAssets;
using UnityEngine.ResourceManagement.AsyncOperations;
using UnityEngine.ResourceManagement.ResourceLocations;
using UnityEngine.ResourceManagement.ResourceProviders;
using UnityEngine.SceneManagement;

namespace LuaFramework {
    public static class RuntimeScenes {
        static bool busy;
        static AsyncOperationHandle<SceneInstance> current;
        public static bool IsLoading {get{return busy;}}
        public static void Load(string name){RuntimeAssets.Run(LoadRoutine(name));}
        static IEnumerator LoadRoutine(string name) {
            while(busy)yield return null;
            busy=true;
            try {
                if(!RuntimeAssets.IsReady)yield return RuntimeAssets.Initialize();
                if(!RuntimeAssets.IsReady)yield break;
                AsyncOperationHandle<SceneInstance> operation;
                if(name=="hotupdate") {
                    // The initial player scene remains built in; SceneProvider still owns its asynchronous load.
                    var location=new ResourceLocationBase("hotupdate","Assets/hotupdate.unity",typeof(SceneProvider).FullName,typeof(SceneInstance));
                    operation=Addressables.LoadSceneAsync(location,LoadSceneMode.Single,true);
                } else {
                    var address=RuntimeAssets.Resolve("Scene/"+System.IO.Path.GetFileNameWithoutExtension(name));
                    operation=Addressables.LoadSceneAsync(address,LoadSceneMode.Single,true);
                }
                yield return operation;
                if(operation.Status!=AsyncOperationStatus.Succeeded) {
                    Debug.LogError("Addressables scene load failed: "+name+" "+operation.OperationException);
                    if(operation.IsValid())Addressables.Release(operation);
                    yield break;
                }
                var old=current;current=operation;
                if(old.IsValid())Addressables.Release(old);
            } finally {busy=false;}
        }
        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
        static void Reset(){busy=false;current=default(AsyncOperationHandle<SceneInstance>);}
    }
}
