using System.Collections;
using System.IO;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.Video;

public class LogoAction : MonoBehaviour
{
    public string movieName;
    private bool moviePlaying;

    public void LoadHotUpdate() { LuaFramework.RuntimeScenes.Load("hotupdate"); }

    public void PlayMovie()
    {
        if (!moviePlaying) StartCoroutine(PlayLogoMovie());
    }

    private IEnumerator PlayLogoMovie()
    {
        moviePlaying = true;
        var movieObject = new GameObject("Logo Video");
        var camera = Camera.main;
        if (camera == null)
        {
            camera = movieObject.AddComponent<Camera>();
            camera.clearFlags = CameraClearFlags.SolidColor;
            camera.backgroundColor = Color.black;
        }
        var player = movieObject.AddComponent<VideoPlayer>();
        player.playOnAwake = false;
        player.source = VideoSource.Url;
        player.url = Path.Combine(Application.streamingAssetsPath, "AVProVideoSamples/logo2.mp4");
        player.renderMode = VideoRenderMode.CameraNearPlane;
        player.targetCamera = camera;
        player.aspectRatio = VideoAspectRatio.FitInside;
        player.audioOutputMode = VideoAudioOutputMode.Direct;
        bool finished = false;
        player.loopPointReached += _ => finished = true;
        player.errorReceived += (_, message) => { Debug.LogWarning("Logo video: " + message); finished = true; };
        player.Prepare();
        float deadline = Time.realtimeSinceStartup + 15f;
        while (!player.isPrepared && !finished && Time.realtimeSinceStartup < deadline) yield return null;
        if (player.isPrepared && !finished)
        {
            player.Play();
            while (!finished) yield return null;
        }
        Destroy(movieObject);
        moviePlaying = false;
    }
}
