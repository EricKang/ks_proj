using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.AddressableAssets;
using UnityEngine.ResourceManagement.AsyncOperations;
using UnityEngine.UI;

public class LoadAtlas:MonoBehaviour {
    public string Path;
    AsyncOperationHandle<IList<Sprite>> request;
    bool ownsRequest;
    IEnumerator Start() {
        yield return LuaFramework.RuntimeAssets.Initialize();
        if(!LuaFramework.RuntimeAssets.IsReady)yield break;
        var key=LuaFramework.RuntimeAssets.Resolve("Resources/"+Path);
        request=Addressables.LoadAssetAsync<IList<Sprite>>(key);ownsRequest=true;
        yield return request;
        if(request.Status!=AsyncOperationStatus.Succeeded){Debug.LogError("Atlas load failed: "+Path+" "+request.OperationException);yield break;}
        foreach(var sprite in request.Result) {
            var go=new GameObject(sprite.name);
            var image=go.AddComponent<Image>();image.sprite=sprite;image.SetNativeSize();
            go.transform.SetParent(transform,false);
            go.AddComponent<RuntimeSpriteAtlasLease>().Retain(request);
        }
        Release();
        Destroy(this);
    }
    void Release(){if(ownsRequest){ownsRequest=false;if(request.IsValid())Addressables.Release(request);}}
    void OnDestroy(){Release();}
}
public sealed class RuntimeSpriteAtlasLease:MonoBehaviour {
    AsyncOperationHandle<IList<Sprite>> handle;bool owned;
    public void Retain(AsyncOperationHandle<IList<Sprite>> value){handle=Addressables.ResourceManager.Acquire(value);owned=true;}
    void OnDestroy(){if(owned&&handle.IsValid())Addressables.Release(handle);owned=false;}
}
