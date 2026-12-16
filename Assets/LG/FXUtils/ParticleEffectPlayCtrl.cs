#if UNITY_EDITOR || UNITY_EDITOR_64 || UNITY_EDITOR_WIN 
using UnityEditor;
#endif
using UnityEngine;

public class ParticleEffectPlayCtrl : EffectPlayCtrl
{
    public bool isLoop;
    public ParticleSystem[] ps { get; private set; }

    private int _sortingOrder;
    public int sortingOrder
    {
        get { return _sortingOrder; }
        set
        {
            for (int i = 0; i < ps.Length; i++)
            {
                var renderer = ps[i].GetComponent<Renderer>();
                if (renderer != null && renderer.sortingLayerID == 0)
                    renderer.sortingOrder += value - _sortingOrder;
            }
            _sortingOrder = value;
        }
    }

    protected override void CollectEffectComponents()
    {
        base.CollectEffectComponents();
        ps = GetComponentsInChildren<ParticleSystem>(true);
    }

    public override void PlayEffect()
    {
        base.PlayEffect();
        if (ps != null)
        {
            for (int i = 0; i < ps.Length; i++)
                ps[i].Play(false);
        }
    }

    public override void StopEffect()
    {
        base.StopEffect();

        if (ps != null)
        {
            for (int i = 0; i < ps.Length; i++)
            {
                ps[i].Stop(false);

                if (ps[i].startLifetime >= 2.0f)
                    ps[i].Clear(false);
            }
        }
    }

    public void SimulateAtTime(float newTime)
    {
        if (newTime < 0)
            newTime = 0f;

        if (ps != null)
        {
            for (int i = 0; i < ps.Length; i++)
            {
                float delay = ps[i].startDelay;
                ps[i].startDelay = 0f;
                ps[i].Simulate(Mathf.Max(0f, newTime - delay), false, true);
                ps[i].startDelay = delay;
            }
        }

        time = newTime;
    }

    public override void SetEffectSpeed(float v)
    {
        if (ignoreTimeScale)
            return;

        base.SetEffectSpeed(v);
        for (int i = 0; i < ps.Length; i++)
            ps[i].playbackSpeed = v;
    }
}


#if UNITY_EDITOR || UNITY_EDITOR_64 || UNITY_EDITOR_WIN 

[CustomEditor(typeof(ParticleEffectPlayCtrl))]
public class ParticleEffectPlayCtrlEditor : Editor
{
    public override void OnInspectorGUI()
    {
        base.OnInspectorGUI();

        if (GUILayout.Button("Play", GUILayout.Height(30f)))
        {
            //            if (time > 0)
            //                SimulateAtTime(0); // Reset particle time//
            //            Play();
            var pp = serializedObject.targetObject as ParticleEffectPlayCtrl;
			pp.gameObject.SetActive (false);
			pp.gameObject.SetActive (true);
			pp.PlayEffect();
        }
    }
}




#endif

