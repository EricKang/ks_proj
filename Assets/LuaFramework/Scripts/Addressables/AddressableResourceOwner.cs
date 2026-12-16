using System.Collections.Generic;
using UnityEngine;

namespace LuaFramework
{
    public sealed class AddressableResourceOwner : MonoBehaviour
    {
        private readonly List<int> scopes = new List<int>();
        public int ScopeId { get; internal set; }

        internal void Attach(int id)
        {
            ScopeId = id;
            if (!scopes.Contains(id)) scopes.Add(id);
        }

        private void OnDestroy()
        {
            foreach (var id in scopes) AddressableResources.Release(id);
            scopes.Clear();
        }
    }
}