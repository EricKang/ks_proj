////////////////////////////////////////////
// CameraFilterPack - by VETASOFT 2016 /////
////////////////////////////////////////////
using UnityEngine;

[ExecuteInEditMode]
[AddComponentMenu ("Camera Filter Pack/Glasses/Classic Glasses")]
public class CameraFilterPack_Glasses_On : MonoBehaviour {
#region Variables
public Shader SCShader;
private float TimeX = 1.0f;
[Range(0f, 1f)]
public float Fade = 0.2f;
[Range(0f, 0.1f)]
public float VisionBlur = 0.0095f;
public Color GlassesColor = new Color(0, 0, 0, 1);
public Color GlassesColor2 = new Color(0.25f, 0.25f, 0.25f, 0.25f);
[Range(0f, 1f)]
public float GlassDistortion = 0.45f;
[Range(0f, 1f)]
public float GlassAberration = 0.5f;
[Range(0f, 1f)]
public float UseFinalGlassColor = 0f;

[Range(0f, 1f)]
public float UseScanLine = 0f;
[Range(1f, 512f)]
public float UseScanLineSize = 1f;

public Color GlassColor = new Color(0, 0, 0, 1);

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

Texture2 = LuaFramework.RuntimeResourceCache.Load<Texture2D>("CameraFilterPack_Glasses_On2");
SCShader = Shader.Find("CameraFilterPack/Glasses_On");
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
material.SetFloat("UseFinalGlassColor", UseFinalGlassColor);
material.SetFloat("Fade", Fade);
material.SetFloat("VisionBlur", VisionBlur);
material.SetFloat("GlassDistortion", GlassDistortion);
material.SetFloat("GlassAberration", GlassAberration);
material.SetColor("GlassesColor", GlassesColor);
material.SetColor("GlassesColor2", GlassesColor2);
material.SetColor("GlassColor", GlassColor);
material.SetFloat("UseScanLineSize", UseScanLineSize);
material.SetFloat("UseScanLine", UseScanLine);
material.SetTexture("_MainTex2", Texture2);

Graphics.Blit(sourceTexture, destTexture, material);
}
else
{
Graphics.Blit(sourceTexture, destTexture);	
}
}
// Update is called once per frame
void Update () 
{
        if(Application.isPlaying&&!LuaFramework.RuntimeAssets.IsReady)return;


#if UNITY_EDITOR
if (Application.isPlaying!=true)
{
SCShader = Shader.Find("CameraFilterPack/Glasses_On");
Texture2 = LuaFramework.RuntimeResourceCache.Load<Texture2D>("CameraFilterPack_Glasses_On2");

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