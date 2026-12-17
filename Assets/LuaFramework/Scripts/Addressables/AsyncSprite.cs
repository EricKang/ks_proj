using System;
using System.Collections;
using System.Collections.Generic;
using LuaInterface;
using UnityEngine;
using UnityEngine.UI;
using UnityEngine.AddressableAssets;
using UnityEngine.ResourceManagement.AsyncOperations;

namespace LuaFramework {
    [Serializable] public class AsyncSpriteEntry { public string path, address, name, bundle; public bool multiple; }
    [Serializable] public class AsyncSpriteCatalog { public AsyncSpriteEntry[] entries; }
    public static class AsyncSprite {
        static Dictionary<string, AsyncSpriteEntry> paths, aliases;
        static Sprite transparent;
        static AsyncSpriteHost host;
        public static int ActiveHandleCount { get; internal set; }
        public static Sprite Transparent {
            get {
                if (transparent == null) {
                    var texture = new Texture2D(1, 1, TextureFormat.RGBA32, false);
                    texture.name = "AsyncSpriteTransparent"; texture.SetPixel(0,0,Color.clear); texture.Apply(false,true);
                    transparent = Sprite.Create(texture,new Rect(0,0,1,1),new Vector2(.5f,.5f));
                    transparent.name = "AsyncSpriteTransparent";
                }
                return transparent;
            }
        }
        public static void Initialize() {
            if(paths != null) return;
            paths = new Dictionary<string,AsyncSpriteEntry>(StringComparer.OrdinalIgnoreCase);
            aliases = new Dictionary<string,AsyncSpriteEntry>(StringComparer.OrdinalIgnoreCase);
            var json = RuntimeAssets.GetCached<TextAsset>("AsyncSpriteCatalog");
            if(json == null) throw new InvalidOperationException("Generate Async Sprite catalog before playing.");
            foreach(var entry in JsonUtility.FromJson<AsyncSpriteCatalog>(json.text).entries) {
                paths[entry.path+"|"+entry.name] = entry;
                if(!entry.multiple) paths[entry.path] = entry;
                aliases[entry.bundle+"|"+entry.name] = entry;
            }
        }
        public static string Resolve(string bundle,string name,string folder) {
            Initialize(); AsyncSpriteEntry entry;
            if(folder == "HeroList" || folder == "StoryHero" || folder == "Dress")
                if(AppConst.IsHexie) folder += "_hexie";
            var path = "Assets/LuaFramework/AB_Datas/"+folder+"/"+name;
            foreach(var extension in new[]{".png",".jpg",".jpeg",".tga",".psd"}) {
                if(paths.TryGetValue(path+extension,out entry)) return entry.address;
                if(paths.TryGetValue(path+extension+"|"+name,out entry)) return entry.address;
            }
            if(paths.TryGetValue(name,out entry)) return entry.address;
            if(aliases.TryGetValue(bundle.Replace(".unity3d","")+"|"+name,out entry)) return entry.address;
            throw new ArgumentException("Sprite is not in Addressables catalog: "+folder+"/"+name+" ("+bundle+")");
        }
        public static AsyncSpriteTarget Load(Component target,string bundle,string name,string folder,
                LuaFunction complete=null,LuaFunction failure=null) {
            if(target == null || (!(target is Image) && !(target is SpriteRenderer))) {
                if(complete!=null)complete.Dispose(); if(failure!=null)failure.Dispose();
                throw new ArgumentException("Sprite target must be a live Image or SpriteRenderer.");
            }
            var owner = Array.Find(target.GetComponents<AsyncSpriteTarget>(),x=>x.Target==target);
            if(owner==null) { owner=target.gameObject.AddComponent<AsyncSpriteTarget>(); owner.Target=target; }
            Register(owner);
            owner.Begin(bundle,name,folder,complete,failure);
            return owner;
        }
        internal static void Register(AsyncSpriteTarget owner) { EnsureHost(); host.Track(owner); }
        static void EnsureHost() {
            if(host==null) {
                var go=new GameObject("AsyncSpriteHost"); UnityEngine.Object.DontDestroyOnLoad(go);
                host=go.AddComponent<AsyncSpriteHost>();
            }
        }
        internal static void Start(IEnumerator routine) {
            EnsureHost();host.StartCoroutine(routine);
        }
        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
        static void Reset() { paths=null;aliases=null;host=null;ActiveHandleCount=0; }
    }
    public sealed class AsyncSpriteHost : MonoBehaviour {
        readonly List<AsyncSpriteTarget> owners=new List<AsyncSpriteTarget>();
        public void Track(AsyncSpriteTarget owner) {if(!owners.Contains(owner))owners.Add(owner);}
        void LateUpdate() {
            for(int i=owners.Count-1;i>=0;i--) {
                var owner=owners[i];
                if(owner==null || owner.Target==null) {
                    // Unity skips OnDestroy for components that were never active.
                    if(!ReferenceEquals(owner,null))owner.Cancel();
                    owners.RemoveAt(i);
                }
            }
        }
        void OnDestroy() {
            foreach(var owner in owners)if(!ReferenceEquals(owner,null))owner.Cancel();
            owners.Clear();
        }
    }
}
