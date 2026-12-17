using System;
using System.Collections;
using System.Collections.Generic;
using System.Reflection;
using System.Linq;
using Spine.Unity;
using LuaInterface;
using UnityEngine;
using UnityEngine.AddressableAssets;
using UnityEngine.ResourceManagement.AsyncOperations;

namespace LuaFramework {
    // Cloning the empty template keeps all references returned to Lua stable.
    public sealed class AsyncSpineInstance : MonoBehaviour {
        public string catalogPath;
        [SerializeField] private bool hydratedTemplate;
        private bool prepareAsPrefab;
        public bool IsPreparedTemplate { get { return prepareAsPrefab; } }
        public GameObject PreparedPrefab { get; private set; }
        public bool IsReady { get; private set; }
        public string Error { get; private set; }
        public event Action<AsyncSpineInstance> Completed;
        private AsyncOperationHandle<GameObject> handle;
        private bool ownsHandle;
        public static int ActiveHandleCount { get; private set; }
        private readonly List<LuaFunction> readyCallbacks = new List<LuaFunction>();
        private bool started;
        private bool disposed;
        private static AsyncSpineLoadHost host;
        private static readonly FieldInfo[] noFields = new FieldInfo[0];

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
        private static void ResetStatics() { host = null; ActiveHandleCount = 0; }

        private void Awake() {
            if (string.IsNullOrEmpty(catalogPath)) return;
            if (hydratedTemplate) IsReady = true;
            else AsyncSpineCatalog.InitializeEmptySpines(gameObject);
            Begin();
        }

        private void Begin() {
            if (started) return;
            started = true;
            if (host == null) {
                var go = new GameObject("AsyncSpineLoader");
                DontDestroyOnLoad(go);
                host = go.AddComponent<AsyncSpineLoadHost>();
            }
            host.StartCoroutine(Load());
        }

        private IEnumerator Load() {
            yield return null; // Cached assets must also finish after the caller gets its references.
            if (disposed || this == null) yield break;
            var entry = AsyncSpineCatalog.Find(catalogPath);
            if (entry == null) { Fail("Unknown Spine prefab: " + catalogPath); yield break; }
            handle = Addressables.LoadAssetAsync<GameObject>(entry.address);
            ownsHandle = true;
            ActiveHandleCount++;
            while (!handle.IsDone) {
                if (disposed || this == null) yield break;
                yield return null;
            }
            if (disposed || this == null) yield break;
            if (handle.Status != AsyncOperationStatus.Succeeded || handle.Result == null) {
                Fail("Could not load Spine prefab " + catalogPath + ": " + handle.OperationException);
                yield break;
            }
            try {
                if (prepareAsPrefab) {
                    // No Spine instance has escaped to the caller yet for compound
                    // FX callbacks. Preserve Unity's native serialized hierarchy.
                    var prepared = UnityEngine.Object.Instantiate(handle.Result, transform.parent, false);
                    prepared.name = handle.Result.name;
                    var lifetime = prepared.GetComponent<AsyncSpineInstance>();
                    if (lifetime == null) lifetime = prepared.AddComponent<AsyncSpineInstance>();
                    lifetime.catalogPath = catalogPath;
                    lifetime.hydratedTemplate = true;
                    lifetime.prepareAsPrefab = true;
                    lifetime.started = true;
                    lifetime.IsReady = true;
                    lifetime.handle = handle;
                    lifetime.ownsHandle = true;
                    ownsHandle = false; // transfer the existing handle, not a second reference
                    PreparedPrefab = prepared;
                    AsyncSpineCatalog.SetPreparedTemplate(catalogPath, prepared);
                } else if (!hydratedTemplate) {
                    Hydrate(handle.Result, entry);
                }
                IsReady = true;
                while (readyCallbacks.Count > 0) {
                    var callback = readyCallbacks[0];
                    readyCallbacks.RemoveAt(0);
                    try { if (callback.IsAlive) callback.Call(PreparedPrefab != null ? PreparedPrefab : gameObject); }
                    finally { callback.Dispose(); }
                }
                var complete = Completed;
                Completed = null;
                if (complete != null) complete(this);
                if (PreparedPrefab != null) UnityEngine.Object.Destroy(gameObject);
            } catch (Exception exception) {
                Fail("Could not initialize Spine prefab " + catalogPath + ": " + exception);
            }
        }

        private void Hydrate(GameObject prefab, AsyncSpineCatalogEntry entry) {
            var active = gameObject.activeSelf;
            gameObject.SetActive(false);
            GameObject staging = null;
            GameObject loaded = null;
            try {
                staging = new GameObject("AsyncSpineStaging");
                staging.SetActive(false);
                loaded = UnityEngine.Object.Instantiate(prefab, staging.transform, false);
                var sourceNodes = loaded.GetComponentsInChildren<Transform>(true);
                var targetNodes = new Transform[entry.nodes.Length];
                targetNodes[0] = transform;
                var assigned = new HashSet<Transform> { transform };
                for (int i = 1; i < targetNodes.Length; i++) {
                    var parent = targetNodes[entry.nodes[i].parent];
                    for (int j = 0; j < parent.childCount; j++) {
                        var child = parent.GetChild(j);
                        if (child.name == entry.nodes[i].name && assigned.Add(child)) {
                            targetNodes[i] = child; break;
                        }
                    }
                    if (targetNodes[i] == null) throw new InvalidOperationException("Spine placeholder hierarchy was removed.");
                }
                if (sourceNodes.Length != targetNodes.Length)
                    throw new InvalidOperationException("Spine hierarchy changed; rebuild the empty Spine catalog.");
                var objects = new Dictionary<UnityEngine.Object, UnityEngine.Object>();
                for (int i = 0; i < sourceNodes.Length; i++) {
                    objects[sourceNodes[i]] = targetNodes[i];
                    objects[sourceNodes[i].gameObject] = targetNodes[i].gameObject;
                    foreach (var source in sourceNodes[i].GetComponents<Component>()) {
                        if (source == null || source is Transform) continue;
                        // Particle modules are native Unity state. Retain their fully
                        // configured inactive instances rather than trying to reflect them.
                        if (source is ParticleSystem || source is ParticleSystemRenderer) {
                            objects[source] = source;
                            continue;
                        }
                        var target = targetNodes[i].GetComponent(source.GetType());
                        if (target == null) target = targetNodes[i].gameObject.AddComponent(source.GetType());
                        objects[source] = target;
                    }
                }
                foreach (var pair in objects) {
                    var source = pair.Key as Component;
                    var target = pair.Value as Component;
                    if (source == null || target == null || source is Transform || source == target) continue;
                    var animation = target as SkeletonAnimation;
                    var graphic = target as SkeletonGraphic;
                    var speed = animation != null ? animation.timeScale : graphic != null ? graphic.timeScale : 1;
                    CopySerializedFields(source, target, objects);
                    if (animation != null) {
                        animation.preserveRuntimeObjects = true;
                        animation.timeScale = speed;
                    }
                    if (graphic != null) {
                        graphic.preserveRuntimeObjects = true;
                        graphic.timeScale = speed;
                    }
                    var sprite = source as SpriteRenderer;
                    var targetSprite = target as SpriteRenderer;
                    if (sprite != null && targetSprite != null) {
                        var materials = sprite.sharedMaterials;
                        if (materials.Length > 0 && materials[0] != null)
                            targetSprite.sharedMaterials = materials;
                        targetSprite.sprite = sprite.sprite;
                    }
                    var mesh = source as MeshFilter;
                    if (mesh != null) ((MeshFilter)target).sharedMesh = mesh.sharedMesh;
                    var meshRenderer = source as MeshRenderer;
                    if (meshRenderer != null && source.GetComponent<SkeletonRenderer>() == null)
                        ((MeshRenderer)target).sharedMaterials = meshRenderer.sharedMaterials;
                    var box = source as BoxCollider2D;
                    if (box != null) {
                        var targetBox = (BoxCollider2D)target;
                        targetBox.offset = box.offset; targetBox.size = box.size;
                        targetBox.isTrigger = box.isTrigger; targetBox.enabled = box.enabled;
                    }
                }
                foreach (var animation in GetComponentsInChildren<SkeletonAnimation>(true))
                    animation.Initialize(true);
                foreach (var graphic in GetComponentsInChildren<SkeletonGraphic>(true)) {
                    graphic.Initialize(true);
                    graphic.Update(0);
                    graphic.UpdateMesh();
                    graphic.SetAllDirty();
                }
                // Keep only native particle state in the inactive loaded objects.
                // All SkeletonAnimation, Skeleton and AnimationState references remain
                // on the original placeholder objects returned to the caller.
                for (int i = 0; i < sourceNodes.Length; i++) {
                    var native = sourceNodes[i];
                    native.SetParent(targetNodes[i], false);
                    native.localPosition = Vector3.zero;
                    native.localRotation = Quaternion.identity;
                    native.localScale = Vector3.one;
                    native.name = "__spine_native";
                    native.gameObject.layer = targetNodes[i].gameObject.layer;
                    RemoveCopiedComponents(native);
                }
                loaded = null; // Native holders now belong to the original view.
                Util.FixABSpineShaderBug(gameObject);
            } finally {
                if (loaded != null) UnityEngine.Object.Destroy(loaded);
                if (staging != null) UnityEngine.Object.Destroy(staging);
                if (this != null && !disposed) gameObject.SetActive(active);
            }
        }
        private static void RemoveCopiedComponents(Transform native) {
            var pending = native.GetComponents<Component>().Where(component =>
                component != null && !(component is Transform) &&
                !(component is ParticleSystem) && !(component is ParticleSystemRenderer)).ToList();
            while (pending.Count > 0) {
                // Unity enforces RequireComponent during destruction too:
                // remove SkeletonUtility before SkeletonAnimation, then its renderer.
                var removable = pending.FirstOrDefault(candidate => !pending.Any(dependent =>
                    dependent != candidate && dependent.GetType()
                        .GetCustomAttributes(typeof(RequireComponent), true)
                        .Cast<RequireComponent>().Any(requirement =>
                            Requires(requirement.m_Type0, candidate) ||
                            Requires(requirement.m_Type1, candidate) ||
                            Requires(requirement.m_Type2, candidate))));
                if (removable == null)
                    throw new InvalidOperationException("Circular component dependencies in Spine staging object: " + native.name);
                pending.Remove(removable);
                UnityEngine.Object.DestroyImmediate(removable);
            }
        }

        private static bool Requires(Type required, Component candidate) {
            return required != null && required.IsAssignableFrom(candidate.GetType());
        }
        private static void CopySerializedFields(Component source, Component target,
                Dictionary<UnityEngine.Object, UnityEngine.Object> objects) {
            for (var type = source.GetType(); type != null && type != typeof(MonoBehaviour) &&
                    type != typeof(Behaviour) && type != typeof(Component); type = type.BaseType) {
                var fields = type.IsDefined(typeof(SerializableAttribute), false) || typeof(MonoBehaviour).IsAssignableFrom(type)
                    ? type.GetFields(BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly)
                    : noFields;
                foreach (var field in fields) {
                    if (field.IsInitOnly || field.IsNotSerialized ||
                        (!field.IsPublic && !field.IsDefined(typeof(SerializeField), true))) continue;
                    field.SetValue(target, Remap(field.GetValue(source), objects));
                }
            }
        }

        private static object Remap(object value, Dictionary<UnityEngine.Object, UnityEngine.Object> objects) {
            var unityObject = value as UnityEngine.Object;
            UnityEngine.Object target;
            if (unityObject != null && objects.TryGetValue(unityObject, out target)) return target;
            var array = value as Array;
            if (array != null) {
                var copy = (Array)array.Clone();
                for (int i = 0; i < copy.Length; i++) copy.SetValue(Remap(copy.GetValue(i), objects), i);
                return copy;
            }
            return value;
        }

        public void PrepareAsPrefab(LuaFunction callback) {
            prepareAsPrefab = true;
            if (IsReady) hydratedTemplate = true;
            AsyncSpineCatalog.InitializeEmptySpines(gameObject);
            if (callback != null) WhenReady(callback);
            Begin();
        }

        public void WhenReady(LuaFunction callback) {
            if (disposed || Error != null) { callback.Dispose(); return; }
            if (IsReady) {
                try { callback.Call(PreparedPrefab != null ? PreparedPrefab : gameObject); }
                finally { callback.Dispose(); }
            } else readyCallbacks.Add(callback);
        }

        private void DisposeCallbacks() {
            foreach (var callback in readyCallbacks) callback.Dispose();
            readyCallbacks.Clear();
        }

        private void Fail(string message) {
            DisposeCallbacks();
            Error = message;
            Completed = null;
            Debug.LogError(message, this);
            Release();
        }

        public void DisposeResources() {
            disposed = true;
            DisposeCallbacks();
            Completed = null;
            Release();
        }

        private void OnDestroy() { DisposeResources(); }

        private void Release() {
            if (!ownsHandle) return;
            ownsHandle = false;
            ActiveHandleCount--;
            var ownedHandle = handle;
            if (host != null) host.StartCoroutine(ReleaseAfterDestroy(ownedHandle));
            else if (ownedHandle.IsValid()) Addressables.Release(ownedHandle);
        }

        private static IEnumerator ReleaseAfterDestroy(AsyncOperationHandle<GameObject> ownedHandle) {
            yield return null;
            if (ownedHandle.IsValid()) Addressables.Release(ownedHandle);
        }
    }


}