using System;
using System.Collections.Generic;
using UnityEngine;

namespace LuaFramework
{
    [Serializable] public sealed class AsyncUIAlias { public string group, name, path, address; }
    [Serializable] public sealed class AsyncUIAliasData { public AsyncUIAlias[] aliases; }
    public static class AsyncUICatalog
    {
        private static Dictionary<string, AsyncUIAlias> aliases;
        private static void Ensure()
        {
            if (aliases != null) return;
            aliases = new Dictionary<string, AsyncUIAlias>(StringComparer.OrdinalIgnoreCase);
            var json = RuntimeAssets.GetCached<TextAsset>("AsyncUICatalog");
            if (json == null) throw new InvalidOperationException("Configure UI Addressables before playing.");
            foreach (var entry in JsonUtility.FromJson<AsyncUIAliasData>(json.text).aliases)
                aliases[entry.group + "|" + entry.name] = entry;
        }
        public static string Resolve(string group, string name)
        {
            Ensure();
            AsyncUIAlias entry;
            if (!aliases.TryGetValue(group + "|" + name, out entry))
                {
                if (group == "@change" && aliases.TryGetValue("@change|ComicBox", out entry)) return entry.address;
                throw new ArgumentException("UI prefab is not in the Addressables catalog: " + group + "/" + name);
            }
            return entry.address;
        }
        public static string ResolveAtlas(string name)
        {
            Ensure();
            AsyncUIAlias entry;
            if (AppConst.IsHexie && aliases.TryGetValue("@atlas_hexie|" + name, out entry)) return entry.address;
            return Resolve("@atlas", name);
        }
        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
        private static void Reset() { aliases = null; }
    }
}
