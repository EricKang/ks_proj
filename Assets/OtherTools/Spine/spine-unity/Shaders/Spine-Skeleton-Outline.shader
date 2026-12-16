Shader "Spine/Skeleton-Outline" {
	Properties{
		_Cutoff("Shadow alpha cutoff", Range(0,1)) = 0.1
		[NoScaleOffset] _MainTex("Main Texture", 2D) = "black" {}

		_OutLineSpread("Outline Spread", Range(0,0.01)) = 0.007
		_Color("Tint", Color) = (1,1,1,1)
		_ColorX("Tint", Color) = (1,1,1,1)
		_Alpha("Alpha", Range(0,1)) = 1.0
		// required for UI.Mask
		_StencilComp("Stencil Comparison", Float) = 8
		_Stencil("Stencil ID", Float) = 0
		_StencilOp("Stencil Operation", Float) = 0
		_StencilWriteMask("Stencil Write Mask", Float) = 255
		_StencilReadMask("Stencil Read Mask", Float) = 255
		_ColorMask("Color Mask", Float) = 15

	}

		SubShader{
		Tags{ "Queue" = "Transparent" "IgnoreProjector" = "True" "RenderType" = "Transparent" }

		Fog{ Mode Off }
		Cull Off
		ZWrite Off
		Blend One OneMinusSrcAlpha
		Lighting Off

		Pass{
		Fog{ Mode Off }
		ColorMaterial AmbientAndDiffuse
		SetTexture[_MainTex]{
		Combine texture * primary
	}
	}

		Pass{
		Name "Caster"
		Tags{ "LightMode" = "ShadowCaster" }
		Offset 1, 1
		ZWrite On
		ZTest LEqual

		Fog{ Mode Off }
		Cull Off
		Lighting Off

		CGPROGRAM
#pragma vertex vert
#pragma fragment frag
#pragma multi_compile_shadowcaster
#pragma fragmentoption ARB_precision_hint_fastest
#include "UnityCG.cginc"
		sampler2D _MainTex;
	fixed _Cutoff;

	struct v2f {
		V2F_SHADOW_CASTER;
		float2  uv : TEXCOORD1;
	};

	v2f vert(appdata_base v) {
		v2f o;
		TRANSFER_SHADOW_CASTER(o)
			o.uv = v.texcoord;
		return o;
	}

	float4 frag(v2f i) : COLOR{
		fixed4 texcol = tex2D(_MainTex, i.uv);
	clip(texcol.a - _Cutoff);
	SHADOW_CASTER_FRAGMENT(i)
	}
		ENDCG
	}
	}

		SubShader{
		Tags{ "Queue" = "Transparent" "IgnoreProjector" = "true" "RenderType" = "Transparent" }
		ZWrite Off Blend SrcAlpha OneMinusSrcAlpha Cull Off Lighting Off

		// required for UI.Mask
		Stencil
	{
		Ref[_Stencil]
		Comp[_StencilComp]
		Pass[_StencilOp]
		ReadMask[_StencilReadMask]
		WriteMask[_StencilWriteMask]
	}

		//Tags{ "Queue" = "Transparent" "IgnoreProjector" = "True" "RenderType" = "Transparent" }
		//Cull Off
		//ZWrite Off
		//Blend One OneMinusSrcAlpha
		//Lighting Off

/*		Pass{
		ColorMaterial AmbientAndDiffuse
		SetTexture[_MainTex]{
		Combine texture * primary DOUBLE, texture * primary
	}
	}*/


		Pass
	{

		CGPROGRAM
#pragma vertex vert
#pragma fragment frag
#pragma fragmentoption ARB_precision_hint_fastest
#include "UnityCG.cginc"

		struct appdata_t
	{
		float4 vertex   : POSITION;
		float4 color    : COLOR;
		float2 texcoord : TEXCOORD0;
	};

	struct v2f
	{
		float2 texcoord  : TEXCOORD0;
		float4 vertex   : SV_POSITION;
		float4 color    : COLOR;
	};

	sampler2D _MainTex;
	float _OutLineSpread;
	float4 _Color;
	float4 _ColorX;

	v2f vert(appdata_t IN)
	{
		v2f OUT;
		OUT.vertex = UnityObjectToClipPos(IN.vertex);
		OUT.texcoord = IN.texcoord;
		OUT.color = IN.color;
		return OUT;
	}

	float4 frag(v2f i) : COLOR
	{

		float4 mainColor = (tex2D(_MainTex, i.texcoord + float2(-_OutLineSpread,_OutLineSpread))
		+ tex2D(_MainTex, i.texcoord + float2(_OutLineSpread,-_OutLineSpread))
			+ tex2D(_MainTex, i.texcoord + float2(_OutLineSpread,_OutLineSpread))
			+ tex2D(_MainTex, i.texcoord - float2(_OutLineSpread,_OutLineSpread)));

	mainColor.rgb = _ColorX.rgb;

	float4 addcolor = tex2D(_MainTex, i.texcoord)*i.color;

	if (mainColor.a > 0.40) { mainColor = _ColorX; }
	if (addcolor.a > 0.40) { mainColor = addcolor; mainColor.a = addcolor.a; }

	return mainColor*i.color.a;
	}
		ENDCG
	}

	}
}
