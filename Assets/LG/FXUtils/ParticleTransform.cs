using UnityEngine;

[ExecuteInEditMode] 
[RequireComponent(typeof(ParticleSystem))]
public class ParticleTransform : MonoBehaviour
{
    public void OnWillRenderObject()
    {
    	if (Application.isEditor)
    	{
    		GetComponent<ParticleSystemRenderer>().sharedMaterial.SetVector("_Center", transform.position);
        	GetComponent<ParticleSystemRenderer>().sharedMaterial.SetVector("_Scaling", transform.lossyScale);
    	}
    	else
    	{
    		GetComponent<ParticleSystemRenderer>().material.SetVector("_Center", transform.position);
        	GetComponent<ParticleSystemRenderer>().material.SetVector("_Scaling", transform.lossyScale);
    	}
    }
}