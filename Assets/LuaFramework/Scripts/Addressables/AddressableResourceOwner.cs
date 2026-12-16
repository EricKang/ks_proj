using UnityEngine;

namespace LuaFramework
{
    public sealed class AddressableResourceOwner : MonoBehaviour
    {
        public int ScopeId { get; internal set; }

        private void OnDestroy()
        {
            AddressableResources.Release(ScopeId);
        }
    }
}