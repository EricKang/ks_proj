using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using LuaInterface;
using UnityEngine;
using UnityEngine.AddressableAssets;
using UnityEngine.ResourceManagement.AsyncOperations;
using UnityEngine.ResourceManagement.ResourceProviders;
using UnityEngine.SceneManagement;
using Object = UnityEngine.Object;

namespace LuaFramework {
    [Serializable] public sealed class RuntimeAssetEntry {
        public string path, address, resource, bundle, asset;
        public bool preload;
    }
    [Serializable] public sealed class RuntimeAssetCatalog { public RuntimeAssetEntry[] entries; }
    [Serializable] public sealed class RuntimeLuaEntry { public string path, text; }
    [Serializable] public sealed class RuntimeLuaPack { public RuntimeLuaEntry[] entries; }

    // Typed asset handles belong to the component which uses them. Only bootstrap data is pinned.
    public static class RuntimeAssets {
        public const string CatalogAddress = "Runtime/Catalog";
        static readonly Dictionary<string,RuntimeAssetEntry> entries = new Dictionary<string,RuntimeAssetEntry>(StringComparer.OrdinalIgnoreCase);
        static readonly Dictionary<string,object> loaded = new Dictionary<string,object>();
        static readonly Dictionary<string,byte[]> lua = new Dictionary<string,byte[]>(StringComparer.Ordinal);
        static readonly List<RuntimeAssetOwner> owners = new List<RuntimeAssetOwner>();
        static RuntimeAssetsHost host;
        static AsyncOperationHandle<TextAsset> catalogHandle;
        static bool initializing;
        public static bool IsReady { get; private set; }
        public static string Error { get; private set; }
        public static int ActiveHandleCount { get { return loaded.Count + (catalogHandle.IsValid()?1:0); } }

        interface IAsset { void Dispose(); Object Value {get;} void Acquire(); void ReleaseLease(); }
        sealed class Asset<T>:IAsset where T:Object {
            public string address;
            public Object Value {get{return handle.IsValid()&&handle.Status==AsyncOperationStatus.Succeeded?handle.Result:null;}}
            public void Acquire(){users++;}
            public void ReleaseLease(){Release(this,address);}
            public void Dispose(){if(handle.IsValid())Addressables.Release(handle);}
            public AsyncOperationHandle<T> handle;
            public int users;
            public bool pinned;
        }
        static void EnsureHost() {
            if(host!=null)return;
            var go=new GameObject("RuntimeAssets");
            Object.DontDestroyOnLoad(go);
            host=go.AddComponent<RuntimeAssetsHost>();
        }
        public static IEnumerator Initialize() {
            EnsureHost();
            if(IsReady)yield break;
            if(initializing) { while(initializing)yield return null;yield break; }
            initializing=true;Error=null;
            catalogHandle=Addressables.LoadAssetAsync<TextAsset>(CatalogAddress);
            yield return catalogHandle;
            if(catalogHandle.Status!=AsyncOperationStatus.Succeeded) {
                Error="Addressables bootstrap catalog failed: "+catalogHandle.OperationException;
                initializing=false;Debug.LogError(Error);yield break;
            }
            var catalog=JsonUtility.FromJson<RuntimeAssetCatalog>(catalogHandle.Result.text);
            foreach(var e in catalog.entries) {
                Add(e.path,e);Add(WithoutExtension(e.path),e);Add(e.address,e);
                if(!string.IsNullOrEmpty(e.resource)){Add("Resources/"+e.resource,e);Add(e.resource,e);}
                if(!string.IsNullOrEmpty(e.bundle))Add(e.bundle.Replace(".unity3d","")+"|"+e.asset,e);
            }
            foreach(var e in catalog.entries.Where(x=>x.preload)) {
                if(e.path.EndsWith(".prefab",StringComparison.OrdinalIgnoreCase))yield return Pin<GameObject>(e.address);
                else if(IsTexture(e.path))yield return Pin<Texture2D>(e.address);
                else yield return Pin<TextAsset>(e.address);
                if(Error!=null){initializing=false;yield break;}
            }
            var pack=GetCached<TextAsset>("Runtime/Lua");
            foreach(var e in JsonUtility.FromJson<RuntimeLuaPack>(pack.text).entries)
                lua[e.path.Replace('\\','/')]=Encoding.UTF8.GetBytes(e.text);
            IsReady=true;initializing=false;RuntimeResourceCache.Flush();
        }
        static void Add(string key,RuntimeAssetEntry entry) {
            if(!string.IsNullOrEmpty(key))entries[key.Replace('\\','/')]=entry;
        }
        static string WithoutExtension(string path) {
            int dot=path.LastIndexOf('.'),slash=path.LastIndexOf('/');
            return dot>slash?path.Substring(0,dot):path;
        }
        static bool IsTexture(string path) {
            return new[]{".png",".jpg",".jpeg",".tga",".psd"}.Any(x=>path.EndsWith(x,StringComparison.OrdinalIgnoreCase));
        }
        public static string Resolve(string key) {
            key=key.Replace(".unity3d|","|");
            if(key.StartsWith("gameres_",StringComparison.OrdinalIgnoreCase))key=key.Substring(8);
            RuntimeAssetEntry e;
            if(entries.TryGetValue(key.Replace('\\','/'),out e))return e.address;
            throw new ArgumentException("Asset is missing from Runtime Addressables catalog: "+key);
        }
        public static bool TryResolve(string key,out string address) {
            key=key.Replace(".unity3d|","|");
            if(key.StartsWith("gameres_",StringComparison.OrdinalIgnoreCase))key=key.Substring(8);
            RuntimeAssetEntry e;bool found=entries.TryGetValue(key.Replace('\\','/'),out e);
            address=found?e.address:null;return found;
        }
        static Asset<T> Get<T>(string address) where T:Object {
            string key=typeof(T).FullName+"|"+address;object value;
            if(loaded.TryGetValue(key,out value))return (Asset<T>)value;
            var asset=new Asset<T>{address=address,handle=Addressables.LoadAssetAsync<T>(address)};
            loaded.Add(key,asset);return asset;
        }
        static IEnumerator Pin<T>(string address) where T:Object {
            var asset=Get<T>(address);asset.pinned=true;yield return asset.handle;
            if(asset.handle.Status!=AsyncOperationStatus.Succeeded) {
                Error="Addressables bootstrap asset failed: "+address+" "+asset.handle.OperationException;
                Debug.LogError(Error);
            }
        }
        public static T GetCached<T>(string key) where T:Object {
            object value;string address=Resolve(key);
            if(loaded.TryGetValue(typeof(T).FullName+"|"+address,out value)) {
                var asset=(Asset<T>)value;
                if(asset.handle.IsValid()&&asset.handle.Status==AsyncOperationStatus.Succeeded)return asset.handle.Result;
            }
            foreach(var pair in loaded)if(pair.Key.EndsWith("|"+address,StringComparison.Ordinal)){var item=(IAsset)pair.Value;if(item.Value is T)return (T)item.Value;}
            throw new InvalidOperationException("Asset has not completed asynchronous preload: "+key);
        }
        public static string ResourceFiles(){return string.Join("\n",entries.Values.Distinct().Where(e=>!string.IsNullOrEmpty(e.bundle)).Select(e=>e.bundle+".unity3d").Distinct());}
        public static byte[] ReadLua(string name) {
            byte[] bytes;var key=name.Replace('\\','/');
            foreach(var root in new[]{"/LuaFramework/Lua/","/LuaFramework/ToLua/Lua/"}){int at=key.IndexOf(root,StringComparison.Ordinal);if(at>=0){key=key.Substring(at+root.Length);break;}}
            if(lua.TryGetValue(key,out bytes)||lua.TryGetValue(key+".lua",out bytes))return bytes;
            if(key.EndsWith(".lua.bytes")&&lua.TryGetValue(key.Substring(0,key.Length-6),out bytes))return bytes;
            return null;
        }
        public static void Load<T>(Component target,string slot,string key,Action<T> complete,Action<string> failure=null) where T:Object {
            if(target==null)return;
            EnsureHost();
            var owner=target.GetComponent<RuntimeAssetOwner>();
            if(owner==null){owner=target.gameObject.AddComponent<RuntimeAssetOwner>();owners.Add(owner);}
            var ticket=owner.Begin(slot);
            host.StartCoroutine(LoadOwned(owner,slot,ticket,key,complete,failure));
        }
        static IEnumerator LoadOwned<T>(RuntimeAssetOwner owner,string slot,int ticket,string key,Action<T> complete,Action<string> failure) where T:Object {
            yield return null;
            if(!IsReady)yield return Initialize();
            if(!owner||!owner.Current(slot,ticket))yield break;
            if(!IsReady){if(failure!=null)failure(Error);yield break;}
            string address;
            if(!TryResolve(key,out address)){var message="Asset missing from catalog: "+key;if(failure!=null)failure(message);else Debug.LogError(message);yield break;}
            var asset=Get<T>(address);asset.users++;
            yield return asset.handle;
            // Completion is always deferred, including cache hits.
            yield return null;
            if(!owner||!owner.Current(slot,ticket)){Release(asset,address);yield break;}
            if(asset.handle.Status!=AsyncOperationStatus.Succeeded) {
                var message="Asset load failed: "+key+" "+asset.handle.OperationException;
                Release(asset,address);if(failure!=null)failure(message);else Debug.LogError(message);yield break;
            }
            var previous=owner.Replace(slot,()=>Release(asset,address));
            try { complete(asset.handle.Result); } finally { if(previous!=null)previous(); }
        }
        static void Release<T>(Asset<T> asset,string address) where T:Object {
            asset.users--;
            if(asset.users>0||asset.pinned)return;
            string key=typeof(T).FullName+"|"+address;
            if(loaded.Remove(key)&&asset.handle.IsValid())Addressables.Release(asset.handle);
        }
        public static void Retain(Component target,Object value) {
            if(!target||!value)return;
            foreach(var pair in loaded.ToArray()){var item=(IAsset)pair.Value;if(item.Value!=value)continue;
                var owner=target.GetComponent<RuntimeAssetOwner>();
                if(!owner){owner=target.gameObject.AddComponent<RuntimeAssetOwner>();owners.Add(owner);}
                item.Acquire();owner.Hold("cache/"+pair.Key,item.ReleaseLease);return;
            }
        }
        public static void ReleaseOwner(Component target){if(!target)return;var owner=target.GetComponent<RuntimeAssetOwner>();if(owner)owner.Clear();}
        public static void RetainAudio(Component target,AudioClip clip) {
            if(target==null||clip==null)return;
            foreach(var pair in loaded.ToArray()) {
                var asset=pair.Value as Asset<AudioClip>;
                if(asset==null||!asset.handle.IsValid()||asset.handle.Status!=AsyncOperationStatus.Succeeded||asset.handle.Result!=clip)continue;
                var owner=target.GetComponent<RuntimeAssetOwner>();
                if(!owner){owner=target.gameObject.AddComponent<RuntimeAssetOwner>();owners.Add(owner);}
                asset.users++;string address=pair.Key.Substring(typeof(AudioClip).FullName.Length+1);
                owner.Hold("retained-audio",()=>Release(asset,address));return;
            }
        }
        public static void Cancel(Component target,string slot) {
            if(!target)return;var owner=target.GetComponent<RuntimeAssetOwner>();if(owner)owner.Cancel(slot);
        }
        public static void Run(IEnumerator routine){EnsureHost();host.StartCoroutine(routine);}
        public static void LoadTexture(Component owner,string slot,string key,Action<Texture2D> complete) {Load(owner,slot,key,complete);}
        internal static void Sweep() {
            for(int i=owners.Count-1;i>=0;i--)if(!owners[i]){if(!ReferenceEquals(owners[i],null))owners[i].Clear();owners.RemoveAt(i);}
        }
        internal static void Shutdown() {
            RuntimeTextFiles.Shutdown();
            foreach(var owner in owners)if(!ReferenceEquals(owner,null))owner.Clear();
            owners.Clear();
            foreach(var item in loaded.Values.ToArray()) {
                ((IAsset)item).Dispose();
            }
            loaded.Clear();entries.Clear();lua.Clear();
            if(catalogHandle.IsValid())Addressables.Release(catalogHandle);
            IsReady=false;initializing=false;host=null;
        }
        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
        static void Reset(){loaded.Clear();entries.Clear();lua.Clear();owners.Clear();catalogHandle=default(AsyncOperationHandle<TextAsset>);host=null;IsReady=false;initializing=false;Error=null;}
    }
    public sealed class RuntimeAssetsHost:MonoBehaviour {
        void LateUpdate(){RuntimeAssets.Sweep();}
        void OnDestroy(){RuntimeAssets.Shutdown();}
    }
    public sealed class RuntimeAssetOwner:MonoBehaviour {
        readonly Dictionary<string,int> versions=new Dictionary<string,int>();
        readonly Dictionary<string,Action> leases=new Dictionary<string,Action>();
        int nextTicket;
        public int Begin(string slot){int n=++nextTicket;versions[slot]=n;return n;}
        public bool Current(string slot,int ticket){int n;return versions.TryGetValue(slot,out n)&&n==ticket;}
        public Action Replace(string slot,Action release){Action old;leases.TryGetValue(slot,out old);leases[slot]=release;return old;}
        public void Hold(string slot,Action release){Action old;if(leases.TryGetValue(slot,out old))old();leases[slot]=release;}
        public void Cancel(string slot){Begin(slot);Action release;if(leases.TryGetValue(slot,out release)){leases.Remove(slot);release();}}
        public void Clear(){versions.Clear();foreach(var release in leases.Values.ToArray())release();leases.Clear();}
        void OnDestroy(){Clear();}
    }
}
