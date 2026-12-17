////////////////////////////////////////////
// CameraFilterPack - by VETASOFT 2016 /////
////////////////////////////////////////////
using UnityEngine;

[ExecuteInEditMode]
[AddComponentMenu ("Camera Filter Pack/Vision/Fly_Vision")]
public class CameraFilterPack_Fly_Vision : MonoBehaviour {
#region Variables
public Shader SCShader;
private float TimeX = 1.0f;
private Vector4 ScreenResolution;
private Material SCMaterial;
[Range(0.04f, 1.5f)]
public float Zoom = 0.25f;
[Range(0f, 1f)]
public float Distortion = 0.4f;
[Range(0f, 1f)]
public float Fade = 0.4f;
[Range(0f, 10f)]
private float Value4 = 1f;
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

Texture2 = LuaFramework.RuntimeResourceCache.Load<Texture2D>("CameraFilterPack_Fly_VisionFX");
SCShader = Shader.Find("CameraFilterPack/Fly_Vision");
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
material.SetFloat("_Value", Zoom);
material.SetFloat("_Value2", Distortion);
material.SetFloat("_Value3", Fade);
material.SetFloat("_Value4", Value4);
material.SetVector("_ScreenResolution",new Vector4(sourceTexture.width,sourceTexture.height,0.0f,0.0f));
material.SetTexture("Texture2", Texture2);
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
SCShader = Shader.Find("CameraFilterPack/Fly_Vision");
Texture2 = LuaFramework.RuntimeResourceCache.Load<Texture2D>("CameraFilterPack_Fly_VisionFX");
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