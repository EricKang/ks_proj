using System;
using UnityEngine;

namespace LuaFramework {
    // All Spine resource lookup and instance allocation goes through this factory.
    public static class AsyncSpineFactory {
        public static GameObject Create(string kind, string id) {
            GameObject prefab;
            switch (kind) {
                case "home": prefab = LG.AssetMgr.LoadHomeFg(id); break;
                case "battle": prefab = LG.AssetMgr.LoadBattleHero(id); break;
                case "skill": prefab = LG.AssetMgr.LoadSkillFgHero(id); break;
                case "select": return LG.AssetMgr.LoadFgHeroSelect(id);
                case "room":
                    var roomPath = "Assets/LuaFramework/AB_Datas/SpineRoom/RoomHero" + id + ".prefab";
                    if (!AsyncSpineCatalog.TryGetTemplate(roomPath, out prefab)) {
#if UNITY_EDITOR
                        prefab = LG.AssetMgr.LoadWindowsPrefab(roomPath);
#else
                        prefab = LG.AssetMgr.LoadMobilePrefab("spineroom_roomhero" + id + ".unity3d", "RoomHero" + id);
#endif
                    }
                    break;
                case "path":
                    var path = id.StartsWith("Assets/") ? id : "Assets/LuaFramework/AB_Datas/" + id;
                    if (!path.EndsWith(".prefab")) path += ".prefab";
                    if (!AsyncSpineCatalog.TryGetTemplate(path, out prefab))
                        throw new ArgumentException("Spine prefab is not in the async catalog: " + path);
                    break;
                default: throw new ArgumentException("Unknown Spine kind: " + kind);
            }
            return prefab == null ? null : UnityEngine.Object.Instantiate(prefab);
        }
    }
}