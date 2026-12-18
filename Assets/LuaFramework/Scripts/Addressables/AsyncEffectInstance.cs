using System;
using System.Collections;
using System.Collections.Generic;
using LuaInterface;
using UnityEngine;
using UnityEngine.AddressableAssets;
using UnityEngine.ResourceManagement.AsyncOperations;

namespace LuaFramework {
    public sealed class AsyncEffectInstance:MonoBehaviour {
        public GameObject Payload {get;private set;}
        public bool IsReady {get;private set;}
        public string Error {get;private set;}
        public string CatalogPath {get;private set;}
        AsyncOperationHandle<GameObject> handle;
        bool owns,disposed;
        int? recursiveLayer;
        sealed class Callback {public LuaFunction ready,error;public void Dispose(){if(ready!=null)ready.Dispose();if(error!=null)error.Dispose();ready=null;error=null;}}
        readonly List<Callback> callbacks=new List<Callback>();
        internal void Begin(AsyncEffectEntry entry,string path){CatalogPath=path;AsyncEffect.Start(Load(entry));}
        IEnumerator Load(AsyncEffectEntry entry){
            yield return null;
            if(disposed)yield break;
            if(entry==null){Fail("Effect is not in Addressables catalog: "+CatalogPath);yield break;}
            try{handle=Addressables.LoadAssetAsync<GameObject>(entry.address);owns=true;AsyncEffect.ActiveHandleCount++;}
            catch(Exception exception){Fail(exception.Message);yield break;}
            yield return handle;
            if(disposed || this==null){Release();yield break;}
            if(handle.Status!=AsyncOperationStatus.Succeeded || handle.Result==null){Fail("Effect load failed: "+CatalogPath+": "+handle.OperationException);yield break;}
            try {
                Payload=UnityEngine.Object.Instantiate(handle.Result,AsyncEffect.Staging,false);
                Payload.name=handle.Result.name;
                Payload.transform.localPosition=Vector3.zero;Payload.transform.localRotation=Quaternion.identity;Payload.transform.localScale=Vector3.one;
                var rect=Payload.transform as RectTransform;
                if(rect!=null && transform is RectTransform){rect.anchorMin=Vector2.zero;rect.anchorMax=Vector2.one;rect.sizeDelta=Vector2.zero;rect.anchoredPosition=Vector2.zero;}
                Payload.layer=gameObject.layer;
                if(recursiveLayer.HasValue)ApplyLayer(Payload,recursiveLayer.Value);
                Payload.SetActive(true);
                Payload.transform.SetParent(transform,false);
                Util.FixABSpineShaderBug(Payload);
                IsReady=true;
            }catch(Exception exception){Fail("Effect initialization failed: "+CatalogPath+": "+exception);yield break;}
            while(callbacks.Count>0 && !disposed){
                var callback=callbacks[0];callbacks.RemoveAt(0);
                try{if(callback.ready!=null)callback.ready.Call(gameObject,Payload);}
                catch(Exception exception){Debug.LogException(exception);}
                finally{callback.Dispose();}
            }
        }
        public void WhenReady(LuaFunction ready,LuaFunction error){
            var callback=new Callback{ready=ready,error=error};
            if(disposed){callback.Dispose();return;}
            if(IsReady || Error!=null){
                try{if(IsReady){if(ready!=null)ready.Call(gameObject,Payload);}else if(error!=null)error.Call(gameObject,Error);}
                finally{callback.Dispose();}
            }else callbacks.Add(callback);
        }
        public void SetRecursiveLayer(int layer){recursiveLayer=layer;if(Payload!=null)ApplyLayer(Payload,layer);}
        static void ApplyLayer(GameObject go,int layer){foreach(var tr in go.GetComponentsInChildren<Transform>(true))tr.gameObject.layer=layer;}
        public void KeepChild(GameObject child){
            if(!IsReady || child==null || !child.transform.IsChildOf(transform))throw new ArgumentException("Effect child is not ready or does not belong to this root.");
            var old=Payload;
            if(old==child)return;
            // Keep the selected node world rotation without changing the stable root pose.
            var rotation=child.transform.rotation;
            child.transform.SetParent(transform,false);
            child.transform.localPosition=Vector3.zero;child.transform.localRotation=Quaternion.identity;child.transform.localScale=Vector3.one;
            child.transform.rotation=rotation;
            Payload=child;
            if(old!=null)UnityEngine.Object.Destroy(old);
        }
        void Fail(string message){
            Error=message;
            bool handled=false;
            while(callbacks.Count>0){var callback=callbacks[0];callbacks.RemoveAt(0);
                try{if(callback.error!=null){handled=true;callback.error.Call(gameObject,message);}}
                catch(Exception exception){Debug.LogException(exception);}finally{callback.Dispose();}}
            if(!handled)Debug.LogError(message,this);
            DisposeResources();if(this!=null)UnityEngine.Object.Destroy(gameObject);
        }
        internal void CheckLifecycle(){
            if(!IsReady || disposed)return;
            if(Payload==null){DisposeResources();UnityEngine.Object.Destroy(gameObject);}
            else if(gameObject.activeSelf && !Payload.activeSelf)gameObject.SetActive(false);
        }
        void OnEnable(){if(IsReady && Payload!=null && !Payload.activeSelf)Payload.SetActive(true);}
        void OnDestroy(){DisposeResources();}
        public void DisposeResources(){
            if(disposed)return;disposed=true;
            foreach(var callback in callbacks)callback.Dispose();callbacks.Clear();
            if(!owns || handle.IsDone)Release();
        }
        void Release(){
            if(!owns)return;owns=false;AsyncEffect.ActiveHandleCount--;
            if(handle.IsValid())AsyncEffect.Start(ReleaseLater(handle));
        }
        static IEnumerator ReleaseLater(AsyncOperationHandle<GameObject> value){yield return null;if(value.IsValid())Addressables.Release(value);}
    }
}
