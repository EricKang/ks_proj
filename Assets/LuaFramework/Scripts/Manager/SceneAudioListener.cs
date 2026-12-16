using UnityEngine;
using UnityEngine.SceneManagement;

namespace LuaFramework
{
    // Some legacy scenes instantiate their cameras without an AudioListener.
    // Keep audio available while preferring any listener supplied by the scene.
    public sealed class SceneAudioListener : MonoBehaviour
    {
        private AudioListener fallback;
        private AudioListener sceneListener;
        private float nextScan;

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        private static void Initialize()
        {
            var owner = new GameObject("Scene Audio Listener");
            DontDestroyOnLoad(owner);
            owner.AddComponent<SceneAudioListener>();
        }

        private void Awake()
        {
            fallback = gameObject.AddComponent<AudioListener>();
            SceneManager.sceneLoaded += OnSceneLoaded;
            RefreshListener();
        }

        private void OnSceneLoaded(Scene scene, LoadSceneMode mode) { RefreshListener(); }

        private void RefreshListener()
        {
            fallback.enabled = false;
            sceneListener = null;
            foreach (var listener in FindObjectsByType<AudioListener>(FindObjectsSortMode.None))
            {
                if (listener != fallback && listener.isActiveAndEnabled)
                {
                    sceneListener = listener;
                    break;
                }
            }
            fallback.enabled = sceneListener == null;
            nextScan = Time.unscaledTime + 0.5f;
        }

        private void LateUpdate()
        {
            if (Time.unscaledTime >= nextScan || (sceneListener != null && !sceneListener.isActiveAndEnabled))
                RefreshListener();
            if (fallback.enabled && Camera.main != null)
                transform.SetPositionAndRotation(Camera.main.transform.position, Camera.main.transform.rotation);
        }

        private void OnDestroy() { SceneManager.sceneLoaded -= OnSceneLoaded; }
    }
}
