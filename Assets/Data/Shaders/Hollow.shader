// Upgrade NOTE: replaced 'mul(UNITY_MATRIX_MVP,*)' with 'UnityObjectToClipPos(*)'

//Shader "2DxFX/Standard/Hollow"
//{
//	Properties
//	{
//		_MainTex ("Base (RGB) Trans (A)", 2D) = "white" {}
//		//_Mask ("Culling Mask", 2D) = "white" {}
//		//_MaskColor ("Discard Color", Color) = (1,1,1,1)
//		//_AlphaMultiplier ("Alpha Multiplier", float) = 2
//		//_Color("_Color", Color) = (1,1,1,1)
//		_X("X", Range(0,1)) = 1
//		_Y("Y", Range(0,1)) = 1
//		_W("W", Range(0,1)) = 1
//		_H("H", Range(0,1)) = 1
//	}
//	SubShader
//	{
//		LOD 100
//
//		Tags
//		{
//			"Queue" = "Transparent"
//			"IgnoreProjector" = "True" 
//			"RenderType" = "Transparent"
//		}
//
//		Pass
//		{	
//			Cull Off
//			Lighting Off
//			ZWrite Off
//			Fog { Mode Off }
//			Offset -1, -1
//			Blend SrcAlpha OneMinusSrcAlpha
//			
//			CGPROGRAM
//				#pragma vertex Vert
//				#pragma fragment Frag
//
//				#include "UnityCG.cginc"
//				
//				//uniform float _AlphaMultiplier;
//				//uniform fixed4 _Color;
//				//uniform float4x4 _Matrix; 
//				//uniform float4x4 _Matrix2; 
//				uniform sampler2D _MainTex;
//				//uniform sampler2D _Mask;
//				//float3 _MaskColor;
//				//float3 _Color
//				float _X;
//				float _Y;
//				float _W;
//				float _H;
//
//				struct v2f
//                {
//                    //float4 pos  : SV_POSITION;
//                    float2 uv  : TEXCOORD0;
//					//float2 pos2;
//                    //float2 uv2  : TEXCOORD1;
//					//half2 texcoord  : TEXCOORD0;
//					//fixed4 color : COLOR;
//                };
//                               
//                void Vert(appdata_full i, out v2f o)
//                {
//					//o.pos = mul(UNITY_MATRIX_MVP, i.vertex);
//                    //o.uv = mul(_Matrix, i.texcoord).xy;
//					//o.pos2 = o.pos.xy;
//					o.uv = i.texcoord.xy;
//					//o.uv2 = mul(_Matrix2, i.texcoord).xy;    
//					//o.color = _Color;
//                }
//				
//				void Frag(v2f i)
//                {
//                    float4 tex = tex2D(_MainTex, i.uv);
//					if (i.uv.x >= _X - _W / 2 && i.uv.x < _X + _W / 2 && i.uv.y >= _Y - _H / 2 && i.uv.y < _Y + _H / 2) {
//						tex.a = 0;
//					}
//					else {
//						tex.a = 1;
//					}
//                }
//			ENDCG
//		} 
//	}
//}


//////////////////////////////////////////////
/// 2DxFX - 2D SPRITE FX - by VETASOFT 2015 //
/// http://unity3D.vetasoft.com/            //
//////////////////////////////////////////////

Shader "2DxFX/Standard/Hollow"
{
	Properties
	{
		_MainTex("Base (RGB)", 2D) = "white" {}
		_Color("_Color", Color) = (1,1,1,1)
		//_ColorRight("_ColorRight", Color) = (1,1,1,1)
		_X("X", Range(0,1)) = 0
		_Y("Y", Range(0,1)) = 0
		_W("W", Range(0,1)) = 0
		_H("H", Range(0,1)) = 0

		// required for UI.Mask
		_StencilComp("Stencil Comparison", Float) = 8
		_Stencil("Stencil ID", Float) = 0
		_StencilOp("Stencil Operation", Float) = 0
		_StencilWriteMask("Stencil Write Mask", Float) = 255
		_StencilReadMask("Stencil Read Mask", Float) = 255
		_ColorMask("Color Mask", Float) = 15

	}

	SubShader
	{

		Tags{ "Queue" = "Transparent" "IgnoreProjector" = "true" "RenderType" = "Transparent" }
		ZWrite Off Blend SrcAlpha OneMinusSrcAlpha Cull Off
		// required for UI.Mask
	Stencil
	{
		Ref[_Stencil]
		Comp[_StencilComp]
		Pass[_StencilOp]
		ReadMask[_StencilReadMask]
		WriteMask[_StencilWriteMask]
	}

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
		half2 texcoord  : TEXCOORD0;
		float4 vertex   : SV_POSITION;
		fixed4 color : COLOR;
	};

	sampler2D _MainTex;
	fixed4 _Color;
	//fixed4 _ColorRight;
	float _X;
	float _Y;
	float _W;
	float _H;


	v2f vert(appdata_t IN)
	{
		v2f OUT;
		OUT.vertex = UnityObjectToClipPos(IN.vertex);
		OUT.texcoord = IN.texcoord;
		//OUT.color = IN.color;
		OUT.color = IN.color;
		return OUT;
	}

	float4 frag(v2f i) : COLOR
	{
		fixed4 c = tex2D(_MainTex, i.texcoord)*i.color;
		c = _Color;
		if (i.texcoord.x >= _X && 
			i.texcoord.x < _X + _W && 
			i.texcoord.y >= _Y &&
			i.texcoord.y < _Y + _H) {
			c.a = 0;
		}
		else {
			c.a = _Color.a;
		}
		//c.a = 1;
		return c;
	}
		ENDCG
	}
	}
		Fallback "Sprites/Default"
}