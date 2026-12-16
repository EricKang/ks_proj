using UnityEngine;

namespace LuaFramework
{
    public sealed class AddressableResourceHost : MonoBehaviour
    {
        private void LateUpdate() { AddressableResources.Sweep(); }
        private void OnApplicationQuit()
        {
            AddressableResources.Shutdown();
        }

        private void OnDestroy()
        {
            AddressableResources.Shutdown();
        }
    }
}