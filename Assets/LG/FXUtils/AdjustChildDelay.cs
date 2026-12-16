using UnityEngine;

#if UNITY_EDITOR_64|| UNITY_EDITOR || UNITY_EDITOR_WIN  
using UnityEditor;
#endif

public class AdjustChildDelay : MonoBehaviour
{
    //public float Start = 0f;
    public float Add = .1f;

    //public List<ParticleSystem> PS = new List<ParticleSystem>();
}






#if UNITY_EDITOR_64|| UNITY_EDITOR || UNITY_EDITOR_WIN  

[CustomEditor(typeof(AdjustChildDelay))]
public class AdjustChildDelayEditor : Editor
{
    public override void OnInspectorGUI()
    {
        base.OnInspectorGUI();
        if (GUILayout.Button("Reset", GUILayout.Height(30f)))
        {
            var pp = serializedObject.targetObject as AdjustChildDelay;
            if (pp == null) return;
            var pps = pp.GetComponentsInChildren<ParticleSystem>();
            for (var i = 0; i < pps.Length; i++)
            {
                var p = pps[i];
                //p.main.startDelay = pp.Add;
                //p.velocityOverLifetime.
                //p.main.startDelayMultiplier = 2;
                //p.startDelay += pp.Add;
                var main = p.main;
                var before = main.startDelay.constant;
                main.startDelay = new ParticleSystem.MinMaxCurve(before + pp.Add);
            }
        }


    }
}

#endif
