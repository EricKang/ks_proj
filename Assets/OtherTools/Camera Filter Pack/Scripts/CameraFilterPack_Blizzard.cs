////////////////////////////////////////////
// CameraFilterPack - by VETASOFT 2016 /////
////////////////////////////////////////////

using UnityEngine;

[ExecuteInEditMode]
[AddComponentMenu ("Camera Filter Pack/Weather/Blizzard")]
public class CameraFilterPack_Blizzard : MonoBehaviour {
#region Variables
public Shader SCShader;
private float TimeX = 1.0f;
[Range(0, 2)]
public float _Speed = 1f;
[Range(0.2f, 2)]
public float _Size = 1f;
[Range(0, 1)]
public float _Fade = 1f;
private Material SCMaterial;
private Texture2D Texture2;

#endregion

#region Properties
Material material
{
get
{
if(SCMaterial == null)
{
SCMaterial = new Material(SCShader);
SCMaterial.hideFlags = HideFlags.HideAndDontSave;	
}
return SCMaterial;
}
}
#endregion
void Start () 
{
        if(LuaFramework.RuntimeResourceCache.Defer(this,"Start",()=>Start()))return;

Texture2 = LuaFramework.RuntimeResourceCache.Load<Texture2D>("CameraFilterPack_Blizzard1");
SCShader = Shader.Find("CameraFilterPack/Blizzard");
if(!SystemInfo.supportsImageEffects)
{
enabled = false;
return;
}
}

void OnRenderImage (RenderTexture sourceTexture, RenderTexture destTexture)
{
if(SCShader != null)
{
TimeX+=Time.deltaTime;
if (TimeX>100)  TimeX=0;
material.SetFloat("_TimeX", TimeX);
material.SetFloat("_Value",_Speed);
material.SetFloat("_Value2",_Size);
material.SetFloat("_Value3",_Fade);
material.SetTexture("_MainTex2", Texture2);

Graphics.Blit(sourceTexture, destTexture, material);
}
else
{
Graphics.Blit(sourceTexture, destTexture);	
}


}

void Update () 
{
        if(Application.isPlaying&&!LuaFramework.RuntimeAssets.IsReady)return;


#if UNITY_EDITOR
if (Application.isPlaying!=true)
{
SCShader = Shader.Find("CameraFilterPack/Blizzard");
Texture2 = LuaFramework.RuntimeResourceCache.Load<Texture2D>("CameraFilterPack_Blizzard1");

}
#endif

}

void OnDisable ()
{
if(SCMaterial)
{
DestroyImmediate(SCMaterial);	
}

}


}