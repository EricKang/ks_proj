using System;
using System.Collections.Generic;
using Spine;
using Spine.Unity;
using UnityEngine;

namespace LuaFramework {
    [Serializable] public sealed class AsyncSpineCatalogData {
        public AsyncSpineCatalogEntry[] entries = new AsyncSpineCatalogEntry[0];
    }
    [Serializable] public sealed class AsyncSpineCatalogEntry {
        public string path;
        public string address;
        public string bundle;
        public string asset;
        public AsyncSpineNode[] nodes;
    }
    [Serializable] public sealed class AsyncSpineNode {
        public string name;
        public int parent = -1;
        public bool rect;
        public bool active = true;
        public int layer;
        public Vector3 position;
        public Quaternion rotation;
        public Vector3 scale = Vector3.one;
        public Vector2 anchorMin, anchorMax, pivot, sizeDelta, anchoredPosition;
        public string[] components;
        public int sortingOrder, sortingLayer;
        public Color spriteColor = Color.white;
    }

    // Only hierarchy metadata is synchronous. The catalog contains no references
    // to SkeletonDataAsset, atlases, materials, textures or source prefabs.
    public static class AsyncSpineCatalog {
        private static Dictionary<string, AsyncSpineCatalogEntry> paths;
        private static Dictionary<string, AsyncSpineCatalogEntry> aliases;
        private static readonly Dictionary<string, GameObject> templates = new Dictionary<string, GameObject>();
        private static Transform templateParent;

        private static void EnsureCatalog() {
            if (paths != null) return;
            paths = new Dictionary<string, AsyncSpineCatalogEntry>(StringComparer.OrdinalIgnoreCase);
            aliases = new Dictionary<string, AsyncSpineCatalogEntry>(StringComparer.OrdinalIgnoreCase);
            var text = RuntimeAssets.GetCached<TextAsset>("AsyncSpineCatalog");
            if (text == null) return;
            foreach (var entry in JsonUtility.FromJson<AsyncSpineCatalogData>(text.text).entries) {
                paths[entry.path] = entry;
                var key = entry.bundle + "|" + entry.asset;
                if (!aliases.ContainsKey(key)) aliases.Add(key, entry);
            }
        }

        public static bool TryGetTemplate(string path, out GameObject template) {
            template = null;
            if (!Application.isPlaying) return false;
            EnsureCatalog();
            AsyncSpineCatalogEntry entry;
            if (!paths.TryGetValue(path.Replace('\\', '/'), out entry)) return false;
            template = GetTemplate(entry);
            return true;
        }

        public static bool TryGetBundleTemplate(string bundle, string asset, out GameObject template) {
            template = null;
            if (!Application.isPlaying) return false;
            EnsureCatalog();
            AsyncSpineCatalogEntry entry;
            bundle = bundle.Replace(".unity3d", "");
            if (!aliases.TryGetValue(bundle + "|" + asset, out entry)) return false;
            template = GetTemplate(entry);
            return true;
        }

        public static AsyncSpineCatalogEntry Find(string path) {
            EnsureCatalog();
            AsyncSpineCatalogEntry entry;
            return paths.TryGetValue(path, out entry) ? entry : null;
        }

        private static GameObject GetTemplate(AsyncSpineCatalogEntry entry) {
            GameObject existing;
            if (templates.TryGetValue(entry.path, out existing) && existing != null) return existing;
            if (templateParent == null) {
                var parent = new GameObject("AsyncSpineTemplates");
                UnityEngine.Object.DontDestroyOnLoad(parent);
                parent.SetActive(false);
                templateParent = parent.transform;
            }
            var nodes = new Transform[entry.nodes.Length];
            for (int i = 0; i < nodes.Length; i++) {
                var node = entry.nodes[i];
                var go = node.rect ? new GameObject(node.name, typeof(RectTransform)) : new GameObject(node.name);
                nodes[i] = go.transform;
                go.transform.SetParent(i == 0 ? templateParent : nodes[node.parent], false);
                go.layer = node.layer;
                go.transform.localPosition = node.position;
                go.transform.localRotation = node.rotation;
                go.transform.localScale = node.scale;
                var rect = go.transform as RectTransform;
                if (rect != null) {
                    rect.anchorMin = node.anchorMin; rect.anchorMax = node.anchorMax;
                    rect.pivot = node.pivot; rect.sizeDelta = node.sizeDelta;
                    rect.anchoredPosition = node.anchoredPosition;
                }
                foreach (var typeName in node.components) {
                    Type type = Type.GetType(typeName);
                    if (type == null || typeof(Transform).IsAssignableFrom(type)) continue;
                    // Instantiate only empty components whose references callers retain.
                    if (type == typeof(SkeletonAnimation) || type == typeof(SkeletonRenderer) ||
                        type == typeof(SkeletonGraphic) ||
                        type == typeof(MeshFilter) || type == typeof(MeshRenderer) ||
                        type == typeof(SpriteRenderer) || type == typeof(CanvasRenderer) ||
                        typeof(Collider2D).IsAssignableFrom(type)) {
                        if (go.GetComponent(type) == null) go.AddComponent(type);
                        var collider = go.GetComponent<Collider2D>();
                        if (collider != null) collider.enabled = false;
                    }
                }
                var renderer = go.GetComponent<Renderer>();
                if (renderer != null) {
                    renderer.sortingOrder = node.sortingOrder;
                    renderer.sortingLayerID = node.sortingLayer;
                    if (renderer is MeshRenderer) renderer.sharedMaterials = new Material[0];
                }
                var sprite = go.GetComponent<SpriteRenderer>();
                if (sprite != null) sprite.color = node.spriteColor;
                go.SetActive(node.active);
            }
            var root = nodes[0].gameObject;
            var loader = root.AddComponent<AsyncSpineInstance>();
            loader.catalogPath = entry.path;
            InitializeEmptySpines(root);
            templates[entry.path] = root;
            return root;
        }

        public static void SetPreparedTemplate(string path, GameObject prefab) {
            templates[path] = prefab;
        }

        public static void ReleasePreparedTemplates() {
            var remove = new List<string>();
            foreach (var pair in templates) {
                if (pair.Value == null) { remove.Add(pair.Key); continue; }
                var loader = pair.Value.GetComponent<AsyncSpineInstance>();
                if (loader != null && loader.IsPreparedTemplate) {
                    loader.DisposeResources();
                    UnityEngine.Object.Destroy(pair.Value);
                    remove.Add(pair.Key);
                }
            }
            foreach (var key in remove) templates.Remove(key);
        }

        public static void InitializeEmptySpines(GameObject root) {
            foreach (var graphic in root.GetComponentsInChildren<SkeletonGraphic>(true))
                graphic.InitializeDeferred();
            foreach (var animation in root.GetComponentsInChildren<SkeletonAnimation>(true)) {
                animation.preserveRuntimeObjects = true;
                if (animation.skeleton == null) animation.skeleton = new Skeleton(new SkeletonData());
                if (animation.state == null) {
                    animation.state = new Spine.AnimationState(new AnimationStateData(animation.skeleton.Data));
                    animation.state.BeginDeferredLoading();
                }
            }
        }

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
        private static void Reset() {
            paths = null; aliases = null; templates.Clear(); templateParent = null;
        }
    }
}