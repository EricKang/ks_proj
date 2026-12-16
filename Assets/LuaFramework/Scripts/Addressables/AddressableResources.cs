using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using LuaInterface;
using UnityEngine;
using UnityEngine.AddressableAssets;
using UnityEngine.ResourceManagement.AsyncOperations;
using UnityEngine.SceneManagement;

namespace LuaFramework
{
    /// <summary>Per-view Addressables ownership. Lua receives an ID, never a generic operation handle.</summary>
    public static class AddressableResources
    {
        private sealed class Scope
        {
            public int Id;
            public GameObject Owner;
            public GameObject View;
            public int Scene;
            public string[] Addresses;
            public LuaFunction Callback;
            public bool Ready;
            public bool Bound;
            public bool ReleaseRequested;
            public readonly Dictionary<string, AsyncOperationHandle<GameObject>> Handles =
                new Dictionary<string, AsyncOperationHandle<GameObject>>(StringComparer.Ordinal);
        }

        private static readonly Dictionary<int, Scope> Scopes = new Dictionary<int, Scope>();
        private static AddressableResourceHost host;
        private static int nextId;
        private static bool shuttingDown;

        public static int ActiveScopeCount { get { return Scopes.Count; } }
        public static int ActiveHandleCount { get { return Scopes.Values.Sum(s => s.Handles.Count); } }
        public static int PendingRequestCount { get { return Scopes.Values.Count(s => s.Callback != null); } }

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
        private static void ResetStatics()
        {
            Scopes.Clear();
            host = null;
            nextId = 0;
            shuttingDown = false;
        }

        public static int Preload(GameObject owner, string[] addresses, LuaFunction onComplete)
        {
            if (shuttingDown || !Application.isPlaying)
                throw new InvalidOperationException("Addressable UI preloading requires a running player.");
            if (onComplete == null)
                throw new ArgumentNullException(nameof(onComplete));

            if (host == null)
            {
                var go = new GameObject("AddressableResources");
                UnityEngine.Object.DontDestroyOnLoad(go);
                host = go.AddComponent<AddressableResourceHost>();
            }

            var scope = new Scope
            {
                Id = ++nextId,
                Owner = owner,
                Scene = SceneManager.GetActiveScene().handle,
                Addresses = addresses == null ? new string[0] : addresses.Distinct(StringComparer.Ordinal).ToArray(),
                Callback = onComplete
            };
            Scopes.Add(scope.Id, scope);
            host.StartCoroutine(Load(scope));
            return scope.Id;
        }

        private static bool OwnerIsValid(Scope scope)
        {
            return scope.Bound ? scope.View != null :
                scope.Owner != null && SceneManager.GetActiveScene().handle == scope.Scene;
        }

        private static IEnumerator Load(Scope scope)
        {
            // Cached and uncached requests both complete asynchronously, never inside New().
            yield return null;
            if (scope.ReleaseRequested)
                yield break;
            if (!OwnerIsValid(scope))
            {
                Fail(scope, "cancelled");
                yield break;
            }

            string error = null;
            try
            {
                if (scope.Addresses.Length == 0)
                    throw new ArgumentException("The UI preload list is empty.");
                foreach (var address in scope.Addresses)
                {
                    if (string.IsNullOrWhiteSpace(address))
                        throw new ArgumentException("The UI preload list contains an empty address.");
                    scope.Handles.Add(address, Addressables.LoadAssetAsync<GameObject>(address));
                }
            }
            catch (Exception exception)
            {
                error = exception.Message;
            }

            if (error != null)
            {
                Fail(scope, error);
                yield break;
            }

            while (!scope.ReleaseRequested && scope.Handles.Values.Any(h => !h.IsDone))
            {
                if (!OwnerIsValid(scope))
                {
                    Fail(scope, "cancelled");
                    yield break;
                }
                yield return null;
            }

            if (scope.ReleaseRequested)
                yield break;
            if (!OwnerIsValid(scope))
            {
                Fail(scope, "cancelled");
                yield break;
            }

            foreach (var pair in scope.Handles)
            {
                if (pair.Value.Status != AsyncOperationStatus.Succeeded || pair.Value.Result == null)
                {
                    Fail(scope, "Could not preload " + pair.Key + ": " +
                        (pair.Value.OperationException == null ? "no prefab returned" : pair.Value.OperationException.Message));
                    yield break;
                }
            }

            scope.Ready = true;
            Notify(scope, true, string.Empty);
        }

        public static GameObject GetPrefab(int scopeId, string address)
        {
            Scope scope;
            AsyncOperationHandle<GameObject> handle;
            if (!Scopes.TryGetValue(scopeId, out scope) || scope.ReleaseRequested || !scope.Ready ||
                !scope.Handles.TryGetValue(address, out handle))
                throw new InvalidOperationException("Prefab was not preloaded for this UI: " + address);
            return handle.Result;
        }

        public static void Bind(int scopeId, GameObject view)
        {
            Scope scope;
            if (!Scopes.TryGetValue(scopeId, out scope) || scope.ReleaseRequested || !scope.Ready)
                throw new InvalidOperationException("Cannot bind a released or incomplete UI preload.");
            if (view == null)
                throw new ArgumentNullException(nameof(view));
            if (scope.View != null && scope.View != view)
                throw new InvalidOperationException("A UI resource scope can only own one view.");

            scope.Owner = view;
            scope.View = view;
            scope.Bound = true;
            var lifetime = view.GetComponent<AddressableResourceOwner>();
            if (lifetime == null)
                lifetime = view.AddComponent<AddressableResourceOwner>();
            lifetime.Attach(scopeId);
        }

        public static bool IsAlive(int scopeId)
        {
            Scope scope;
            return Scopes.TryGetValue(scopeId, out scope) && !scope.ReleaseRequested && OwnerIsValid(scope);
        }

        public static GameObject FindPrefab(int scopeId, string address)
        {
            Scope scope;
            AsyncOperationHandle<GameObject> handle;
            return Scopes.TryGetValue(scopeId, out scope) && !scope.ReleaseRequested && scope.Ready &&
                OwnerIsValid(scope) && scope.Handles.TryGetValue(address, out handle) && handle.IsValid() &&
                handle.Status == AsyncOperationStatus.Succeeded ? handle.Result : null;
        }

        public static GameObject FindCached(string address)
        {
            foreach (var scope in Scopes.Values)
            {
                var prefab = FindPrefab(scope.Id, address);
                if (prefab != null) return prefab;
            }
            return null;
        }

        // Used only for nested initialization whose assets were already preloaded
        // by its parent. Acquire existing handles; this never starts synchronous I/O.
        public static int TryPreloadCached(GameObject owner, string[] addresses)
        {
            if (owner == null || shuttingDown || !Application.isPlaying) return 0;
            var found = new Dictionary<string, AsyncOperationHandle<GameObject>>(StringComparer.Ordinal);
            foreach (var address in addresses.Distinct(StringComparer.Ordinal))
            {
                var existing = Scopes.Values.FirstOrDefault(scope => scope.Ready && !scope.ReleaseRequested &&
                    OwnerIsValid(scope) && scope.Handles.ContainsKey(address) &&
                    scope.Handles[address].IsValid() && scope.Handles[address].Status == AsyncOperationStatus.Succeeded);
                if (existing == null) return 0;
                found.Add(address, existing.Handles[address]);
            }
            if (host == null)
            {
                var go = new GameObject("AddressableResources");
                UnityEngine.Object.DontDestroyOnLoad(go);
                host = go.AddComponent<AddressableResourceHost>();
            }
            var result = new Scope { Id = ++nextId, Owner = owner,
                Scene = SceneManager.GetActiveScene().handle, Addresses = found.Keys.ToArray(), Ready = true };
            foreach (var pair in found)
                result.Handles.Add(pair.Key, Addressables.ResourceManager.Acquire(pair.Value));
            Scopes.Add(result.Id, result);
            return result.Id;
        }

        public static void NextFrame(LuaFunction callback)
        {
            if (host == null)
            {
                var go = new GameObject("AddressableResources");
                UnityEngine.Object.DontDestroyOnLoad(go);
                host = go.AddComponent<AddressableResourceHost>();
            }
            host.StartCoroutine(InvokeNextFrame(callback));
        }

        private static IEnumerator InvokeNextFrame(LuaFunction callback)
        {
            yield return null;
            try { if (!shuttingDown && callback.IsAlive) callback.Call(); }
            finally { callback.Dispose(); }
        }

        internal static void Sweep()
        {
            foreach (var scope in Scopes.Values.ToArray())
                if (!scope.ReleaseRequested && !OwnerIsValid(scope)) Release(scope.Id);
        }
        public static void Release(int scopeId)
        {
            Scope scope;
            if (!Scopes.TryGetValue(scopeId, out scope) || scope.ReleaseRequested)
                return;
            scope.ReleaseRequested = true;
            if (scope.Callback != null)
                Notify(scope, false, "cancelled");

            if (host != null && !shuttingDown)
                host.StartCoroutine(ReleaseAfterDestroy(scope));
            else
                ReleaseNow(scope);
        }

        private static IEnumerator ReleaseAfterDestroy(Scope scope)
        {
            // Unity destroys the view and its children before its asset handles are released.
            yield return null;
            ReleaseNow(scope);
        }

        private static void Fail(Scope scope, string error)
        {
            Notify(scope, false, error);
            Release(scope.Id);
        }

        private static void Notify(Scope scope, bool success, string error)
        {
            var callback = scope.Callback;
            scope.Callback = null;
            if (callback == null)
                return;
            try
            {
                if (!shuttingDown && callback.IsAlive)
                    callback.Call(success, error);
            }
            catch (Exception exception)
            {
                if (scope.View != null)
                    UnityEngine.Object.Destroy(scope.View);
                Release(scope.Id);
                Debug.LogException(exception);
            }
            finally
            {
                callback.Dispose();
            }
        }

        private static void ReleaseNow(Scope scope)
        {
            if (!Scopes.Remove(scope.Id))
                return;
            foreach (var handle in scope.Handles.Values)
            {
                if (handle.IsValid())
                    Addressables.Release(handle);
            }
            scope.Handles.Clear();
            if (scope.Callback != null)
            {
                scope.Callback.Dispose();
                scope.Callback = null;
            }
        }

        internal static void Shutdown()
        {
            shuttingDown = true;
            foreach (var scope in Scopes.Values.ToArray())
                ReleaseNow(scope);
            host = null;
        }
    }
}