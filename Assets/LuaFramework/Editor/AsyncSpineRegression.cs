using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using LuaFramework;
using Spine;
using Spine.Unity;
using UnityEditor;
using UnityEngine;

public static class AsyncSpineRegression {
    [Serializable] public sealed class Fixtures { public Fixture[] entries; }
    [Serializable] public sealed class Fixture {
        public string path;
        public string[] first;
        public string[] latest;
        public bool prepared;
        public int particles;
    }
    private sealed class Snapshot {
        public SkeletonAnimation animation;
        public Spine.AnimationState state;
        public Skeleton skeleton;
        public TrackEntry latest;
        public int instance;
        public int starts;
    }
    private static readonly List<string> checks = new List<string>();
    private static Fixtures fixtures;
    private static int index;
    private static GameObject view;
    private static AsyncSpineInstance loader;
    private static readonly List<Snapshot> snapshots = new List<Snapshot>();
    private static double deadline;
    private static double releaseAt;
    public static string Status { get; private set; }
    private const string Folder = "MigrationBackup/AsyncSpine";

    public static void PrepareFixtures() {
        var catalog = JsonUtility.FromJson<AsyncSpineCatalogData>(File.ReadAllText(SpineAddressablesSetup.CatalogPath));
        var selected = new List<AsyncSpineCatalogEntry>();
        foreach (var prefix in new[] { "FgSpine/", "SpineHero/", "HeroSelect/", "SpineRoom/" }) {
            var entry = catalog.entries.FirstOrDefault(e => e.path.StartsWith(SpineAddressablesSetup.Root + prefix));
            if (entry != null) selected.Add(entry);
        }
        var utility = catalog.entries.FirstOrDefault(e =>
            e.nodes.Any(n => n.components.Any(c => c.StartsWith("Spine.Unity.SkeletonUtility,"))) &&
            AssetDatabase.LoadAssetAtPath<GameObject>(e.path).GetComponentsInChildren<SkeletonAnimation>(true)
                .All(a => a.skeletonDataAsset != null && a.skeletonDataAsset.GetSkeletonData(true) != null &&
                    a.skeletonDataAsset.GetSkeletonData(true).Animations.Count > 0));
        if (utility != null && !selected.Contains(utility)) selected.Add(utility);        var fx = catalog.entries.FirstOrDefault(e => e.path.Contains("/SkillFx/") &&
            e.nodes.Any(n => n.components.Any(c => c.StartsWith("BuffFx,"))) &&
            AssetDatabase.LoadAssetAtPath<GameObject>(e.path).GetComponentsInChildren<SkeletonAnimation>(true)
                .All(a => a.skeletonDataAsset != null && a.skeletonDataAsset.GetSkeletonData(true) != null &&
                    a.skeletonDataAsset.GetSkeletonData(true).Animations.Count > 0));
        if (fx != null) selected.Add(fx);
        var output = new List<Fixture>();
        foreach (var entry in selected) {
            var prefab = AssetDatabase.LoadAssetAtPath<GameObject>(entry.path);
            var animations = prefab.GetComponentsInChildren<SkeletonAnimation>(true);
            output.Add(new Fixture {
                path = entry.path,
                first = animations.Select(a => a.skeletonDataAsset.GetSkeletonData(false).Animations.Items[0].Name).ToArray(),
                latest = animations.Select(a => a.skeletonDataAsset.GetSkeletonData(false).Animations.Items[
                    a.skeletonDataAsset.GetSkeletonData(false).Animations.Count - 1].Name).ToArray(),
                prepared = entry.path.Contains("/SkillFx/"),
                particles = prefab.GetComponentsInChildren<ParticleSystem>(true).Length
            });
        }
        Directory.CreateDirectory(Folder);
        File.WriteAllText(Folder + "/fixtures.json", JsonUtility.ToJson(new Fixtures { entries = output.ToArray() }, true));
    }

    [MenuItem("Tools/Addressables/Validate Async Spine")]
    public static void Run() {
        if (!EditorApplication.isPlaying) throw new InvalidOperationException("Start hotupdate Play Mode before running this check.");
        fixtures = JsonUtility.FromJson<Fixtures>(File.ReadAllText(Folder + "/fixtures.json"));
        index = 0; view = null; loader = null; snapshots.Clear(); checks.Clear();
        Status = "running";
        Application.runInBackground = true;
        EditorApplication.update -= Step;
        EditorApplication.update += Step;
    }

    private static void Check(bool condition, string message) {
        checks.Add((condition ? "PASS " : "FAIL ") + message);
        if (!condition) throw new InvalidOperationException(message);
    }

    private static void BeginFixture(Fixture fixture) {
        GameObject template;
        Check(AsyncSpineCatalog.TryGetTemplate(fixture.path, out template), "catalog " + fixture.path);
        snapshots.Clear();
        if (fixture.prepared) {
            view = template;
            loader = template.GetComponent<AsyncSpineInstance>();
            loader.Completed += ready => {
                view = ready.PreparedPrefab;
                loader = view.GetComponent<AsyncSpineInstance>();
            };
            loader.PrepareAsPrefab(null);
        } else {
            view = AsyncSpineFactory.Create("path", fixture.path);
            loader = view.GetComponent<AsyncSpineInstance>();
            view.transform.localPosition = new Vector3(21, 34, 55);
            var animations = view.GetComponentsInChildren<SkeletonAnimation>(true);
            Check(animations.Length == fixture.first.Length, "empty Spine component count");
            for (int i = 0; i < animations.Length; i++) {
                var animation = animations[i];
                Check(animation.skeletonDataAsset == null && animation.skeleton.Bones.Count == 0 &&
                    animation.GetComponent<MeshRenderer>().sharedMaterials.All(material => material == null), "no skeleton asset, bones or materials before load");
                var snapshot = new Snapshot { animation = animation, skeleton = animation.skeleton,
                    state = animation.state, instance = animation.GetInstanceID() };
                animation.state.Start += track => snapshot.starts++;
                animation.state.SetAnimation(0, fixture.first[i], false);
                snapshot.latest = animation.state.SetAnimation(0, fixture.latest[i], true);
                animation.state.Update(9);
                Check(snapshot.latest.TrackTime == 0, "pending animation does not advance");
                animation.skeleton.R = 0.37f;
                animation.skeleton.FlipX = true;
                animation.GetComponent<MeshRenderer>().sortingOrder = 53;
                snapshots.Add(snapshot);
            }
        }
        deadline = EditorApplication.timeSinceStartup + 90;
    }

    private static void ValidateFixture(Fixture fixture) {
        Check(loader.IsReady && loader.Error == null, "async load completes");
        if (fixture.prepared) {
            Check(view.GetComponentsInChildren<ParticleSystem>(true).Length == fixture.particles, "native particle configurations retained");
            Check(view.GetComponentInChildren<SkeletonAnimation>(true).skeletonDataAsset != null, "compound FX prefab prepared before callback");
            AsyncSpineCatalog.ReleasePreparedTemplates();
        } else {
            Check(view.transform.localPosition == new Vector3(21, 34, 55), "caller root position retained");
            for (int i = 0; i < snapshots.Count; i++) {
                var snapshot = snapshots[i];
                var animation = snapshot.animation;
                Check(animation.GetInstanceID() == snapshot.instance, "Spine component reference unchanged");
                Check(ReferenceEquals(animation.skeleton, snapshot.skeleton), "Skeleton reference unchanged");
                Check(ReferenceEquals(animation.state, snapshot.state), "AnimationState reference unchanged");
                var current = animation.state.GetCurrent(0);
                Check(ReferenceEquals(current, snapshot.latest) && current.Animation.Name == fixture.latest[i] &&
                    current.Loop, "latest animation and loop applied to original TrackEntry");
                Check(snapshot.starts == 1, "latest animation starts once");
                Check(Mathf.Approximately(animation.skeleton.R, 0.37f) && animation.skeleton.FlipX &&
                    animation.GetComponent<MeshRenderer>().sortingOrder == 53, "caller color, direction and sorting retained");
            }
            UnityEngine.Object.Destroy(view);
        }
        view = null; loader = null;
        releaseAt = EditorApplication.timeSinceStartup + 0.3;
        index++;
    }

    private static void Step() {
        try {
            if (!EditorApplication.isPlaying) throw new InvalidOperationException("Play Mode stopped during validation.");
            if (view == null) {
                if (EditorApplication.timeSinceStartup < releaseAt) return;
                if (index == fixtures.entries.Length) {
                    Check(AsyncSpineInstance.ActiveHandleCount == 0, "all Spine handles released");
                    Status = "passed";
                    EditorApplication.update -= Step;
                    File.WriteAllText(Folder + "/runtime-validation.txt", string.Join("\n", checks));
                    return;
                }
                BeginFixture(fixtures.entries[index]);
                return;
            }
            if (loader.Error != null) throw new InvalidOperationException(loader.Error);
            if (loader.IsReady) ValidateFixture(fixtures.entries[index]);
            else if (EditorApplication.timeSinceStartup > deadline) throw new TimeoutException("Spine asset load timed out.");
        } catch (Exception exception) {
            Status = "failed";
            EditorApplication.update -= Step;
            if (view != null && (loader == null || !loader.IsPreparedTemplate)) UnityEngine.Object.Destroy(view);
            AsyncSpineCatalog.ReleasePreparedTemplates();
            checks.Add(exception.ToString());
            File.WriteAllText(Folder + "/runtime-validation.txt", string.Join("\n", checks));
            Debug.LogException(exception);
        }
    }
}