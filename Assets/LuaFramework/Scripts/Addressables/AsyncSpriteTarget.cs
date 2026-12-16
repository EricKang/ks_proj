using System;
using System.Collections;
using LuaInterface;
using UnityEngine;
using UnityEngine.UI;
using UnityEngine.AddressableAssets;
using UnityEngine.ResourceManagement.AsyncOperations;

namespace LuaFramework {
    public sealed class AsyncSpriteTarget : MonoBehaviour {
        public Component Target { get; internal set; }
        public bool IsReady { get; private set; }
        public string Error { get; private set; }
        sealed class Request {
            public bool cancelled, owns;
            public AsyncOperationHandle<Sprite> handle;
            public LuaFunction complete, failure;
            public void DisposeCallbacks() {
                if(complete!=null) {complete.Dispose();complete=null;}
                if(failure!=null) {failure.Dispose();failure=null;}
            }
            public void Release() {
                if(!owns)return;owns=false;AsyncSprite.ActiveHandleCount--;
                if(handle.IsValid())Addressables.Release(handle);
            }
        }
        Request current;
        void Assign(Sprite sprite) {
            var image=Target as Image;
            if(image!=null) {image.overrideSprite=null;image.sprite=sprite;}
            var renderer=Target as SpriteRenderer;
            if(renderer!=null)renderer.sprite=sprite;
        }
        internal void Begin(string bundle,string name,string folder,LuaFunction complete,LuaFunction failure) {
            Cancel(); IsReady=false;Error=null;
            Assign(AsyncSprite.Transparent);
            current=new Request {complete=complete,failure=failure};
            AsyncSprite.Start(Load(current,bundle,name,folder));
        }
        IEnumerator Load(Request request,string bundle,string name,string folder) {
            // Even cached assets complete later, so callers can finish assigning their fields.
            yield return null;
            if(request.cancelled)yield break;
            try {
                request.handle=Addressables.LoadAssetAsync<Sprite>(AsyncSprite.Resolve(bundle,name,folder));
                request.owns=true;AsyncSprite.ActiveHandleCount++;
            } catch(Exception exception) { Fail(request,exception.Message);yield break; }
            yield return request.handle;
            if(request.cancelled || this==null || Target==null) {
                request.DisposeCallbacks();request.Release();yield break;
            }
            if(request.handle.Status!=AsyncOperationStatus.Succeeded || request.handle.Result==null) {
                Fail(request,"Sprite load failed: "+folder+"/"+name+": "+request.handle.OperationException);yield break;
            }
            // A synchronous atlas assignment can supersede the pending request too.
            var imageTarget=Target as Image;
            var rendererTarget=Target as SpriteRenderer;
            if((imageTarget!=null && imageTarget.sprite!=AsyncSprite.Transparent) ||
                    (rendererTarget!=null && rendererTarget.sprite!=AsyncSprite.Transparent)) {
                request.DisposeCallbacks();request.Release();yield break;
            }
            Assign(request.handle.Result);IsReady=true;
            // Detach callback before invocation: it may immediately schedule another image.
            var callback=request.complete;request.complete=null;
            try { if(callback!=null)callback.Call(Target,request.handle.Result); }
            catch(Exception exception) {Debug.LogException(exception);}
            finally {if(callback!=null)callback.Dispose();request.DisposeCallbacks();}
        }
        void Fail(Request request,string message) {
            Error=message;var callback=request.failure;request.failure=null;
            try {
                if(callback!=null)callback.Call(Target,message);
                else Debug.LogError(message,this);
            } catch(Exception exception) {Debug.LogException(exception);}
            finally {if(callback!=null)callback.Dispose();request.DisposeCallbacks();request.Release();}
        }
        public void CopyFrom(Component source) {
            Cancel();IsReady=true;Error=null;
            var image=source as Image;var renderer=source as SpriteRenderer;
            Assign(image!=null?image.sprite:renderer!=null?renderer.sprite:AsyncSprite.Transparent);
            if(source==null)return;
            var sourceOwner=Array.Find(source.GetComponents<AsyncSpriteTarget>(),x=>x.Target==source);
            if(sourceOwner!=null && sourceOwner.current!=null && sourceOwner.current.owns &&
                    sourceOwner.current.handle.IsDone) {
                current=new Request {owns=true,handle=Addressables.ResourceManager.Acquire(sourceOwner.current.handle)};
                AsyncSprite.ActiveHandleCount++;
            }
        }
        public void Cancel() {
            var request=current;current=null;
            if(request==null)return;request.cancelled=true;request.DisposeCallbacks();
            // An in-flight operation releases in its coroutine after completion.
            if(request.owns && request.handle.IsDone) request.Release();
        }
        void OnDestroy() {Cancel();}
    }
}
