// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "FX/ASE Mask Transition "
{
	Properties
	{
		[Enum(Addtive,1,AlphaBlend,10)]_BlendMode("BlendMode", Float) = 10
		[Enum(UnityEngine.Rendering.CullMode)]_CullMode("Cull Mode", Float) = 0
		_AlphaIntensity("Alpha Intensity", Range( 1 , 5)) = 1
		_MainTex("MainTex", 2D) = "white" {}
		[Enum(Off,0,On,1)]_DepthMode("DepthMode", Float) = 0
		_TexUV_USpeed("TexUV_U Speed", Float) = 0
		_TexUV_VSpeed("TexUV_V Speed", Float) = 0
		_TransitionTex("TransitionTex", 2D) = "white" {}
		_Float0("Float 0", Float) = 4.92
		[HideInInspector] _texcoord( "", 2D ) = "white" {}
		[HideInInspector] __dirty( "", Int ) = 1
	}

	SubShader
	{
		Tags{ "RenderType" = "Custom"  "Queue" = "Transparent+0" "IgnoreProjector" = "True" "IsEmissive" = "true"  }
		Cull [_CullMode]
		ZWrite [_DepthMode]
		Blend SrcAlpha [_BlendMode] , SrcAlpha [_BlendMode]
		
		CGPROGRAM
		#include "UnityShaderVariables.cginc"
		#pragma target 3.0
		#pragma surface surf Unlit keepalpha noshadow 
		struct Input
		{
			float4 vertexColor : COLOR;
			half2 uv_texcoord;
		};

		uniform half _CullMode;
		uniform half _DepthMode;
		uniform half _BlendMode;
		uniform half _AlphaIntensity;
		uniform sampler2D _TransitionTex;
		uniform sampler2D _MainTex;
		uniform half _TexUV_USpeed;
		uniform half _TexUV_VSpeed;
		uniform half _Float0;

		inline half4 LightingUnlit( SurfaceOutput s, half3 lightDir, half atten )
		{
			return half4 ( 0, 0, 0, s.Alpha );
		}

		void surf( Input i , inout SurfaceOutput o )
		{
			float2 appendResult79 = (half2(_TexUV_USpeed , _TexUV_VSpeed));
			half4 tex2DNode1 = tex2D( _MainTex, ( i.uv_texcoord + ( appendResult79 * _Time.y ) ) );
			float4 clampResult93 = clamp( ( tex2DNode1 * _Float0 ) , float4( 0,0,0,0 ) , float4( 1,1,1,1 ) );
			float2 panner2 = ( 1.0 * _Time.y * float2( 0,1 ) + clampResult93.rg);
			float3 desaturateInitialColor64 = tex2D( _TransitionTex, panner2 ).rgb;
			float desaturateDot64 = dot( desaturateInitialColor64, float3( 0.299, 0.587, 0.114 ));
			float3 desaturateVar64 = lerp( desaturateInitialColor64, desaturateDot64.xxx, 1.0 );
			float3 temp_output_9_0 = ( _AlphaIntensity * ( 1.0 - desaturateVar64 ) * tex2DNode1.a );
			o.Emission = ( i.vertexColor * half4( temp_output_9_0 , 0.0 ) ).rgb;
			float3 clampResult63 = clamp( ( temp_output_9_0 * i.vertexColor.a ) , float3( 0,0,0 ) , float3( 1,1,1 ) );
			o.Alpha = clampResult63.x;
		}

		ENDCG
	}
	CustomEditor "ASEMaterialInspector"
}
/*ASEBEGIN
Version=16900
1920;3;1920;1018;1072.03;639.3306;1;True;True
Node;AmplifyShaderEditor.RangedFloatNode;78;-2282.432,241.6093;Float;False;Property;_TexUV_VSpeed;TexUV_V Speed;6;0;Create;True;0;0;False;0;0;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;77;-2269.632,160.3093;Float;False;Property;_TexUV_USpeed;TexUV_U Speed;5;0;Create;True;0;0;False;0;0;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.DynamicAppendNode;79;-2022.632,159.3093;Float;False;FLOAT2;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleTimeNode;82;-2061.632,265.3093;Float;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;75;-2010.73,30.4471;Float;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;81;-1602.632,122.3093;Float;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.TexturePropertyNode;36;-1649.26,269.3302;Float;True;Property;_MainTex;MainTex;3;0;Create;True;0;0;False;0;e9f6cb4a03046d74b84657837764e116;aacd0b1aa6a761b4a915956a7f33507b;False;white;Auto;Texture2D;0;1;SAMPLER2D;0
Node;AmplifyShaderEditor.SimpleAddOpNode;80;-1535.632,-24.69072;Float;False;2;2;0;FLOAT2;0,0;False;1;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SamplerNode;1;-1139.504,132.1245;Float;True;Property;_TextureSample0;Texture Sample 0;1;0;Create;True;0;0;False;0;1310c389b00742944a196851ef347845;61c0b9c0523734e0e91bc6043c72a490;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;6;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;91;-953.3096,490.1884;Float;False;Property;_Float0;Float 0;9;0;Create;True;0;0;False;0;4.92;4.92;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;90;-800.3096,353.1884;Float;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.ClampOpNode;93;-625.3096,484.1884;Float;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;COLOR;1,1,1,1;False;1;COLOR;0
Node;AmplifyShaderEditor.PannerNode;2;-501.4644,317.9017;Float;False;3;0;FLOAT2;0,0;False;2;FLOAT2;0,1;False;1;FLOAT;1;False;1;FLOAT2;0
Node;AmplifyShaderEditor.TexturePropertyNode;26;-696.7576,1.92828;Float;True;Property;_TransitionTex;TransitionTex;8;0;Create;True;0;0;False;0;35a99c60f5bef974d8b7ebe7b708c0ed;5e4fb13cdf192d049a0198f1ee4f39b1;False;white;Auto;Texture2D;0;1;SAMPLER2D;0
Node;AmplifyShaderEditor.SamplerNode;5;-172.5845,207.0019;Float;True;Property;_T_Gra_V_01;T_Gra_V_01;4;0;Create;True;0;0;False;0;35a99c60f5bef974d8b7ebe7b708c0ed;35a99c60f5bef974d8b7ebe7b708c0ed;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;6;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.DesaturateOpNode;64;160.2235,274.9111;Float;False;2;0;FLOAT3;0,0,0;False;1;FLOAT;1;False;1;FLOAT3;0
Node;AmplifyShaderEditor.OneMinusNode;17;455.4362,274.4471;Float;True;1;0;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RangedFloatNode;62;669.3597,491.5574;Float;False;Property;_AlphaIntensity;Alpha Intensity;2;0;Create;True;0;0;False;0;1;1;1;5;0;1;FLOAT;0
Node;AmplifyShaderEditor.VertexColorNode;12;601.2043,96.91862;Float;False;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;9;1041.957,360.337;Float;True;3;3;0;FLOAT;0;False;1;FLOAT3;0,0,0;False;2;FLOAT;0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;95;1281.318,327.9942;Float;True;2;2;0;FLOAT3;0,0,0;False;1;FLOAT;0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RangedFloatNode;57;213.5583,-435.9438;Float;False;Property;_BlendMode;BlendMode;0;1;[Enum];Create;True;2;Addtive;1;AlphaBlend;10;0;True;0;10;10;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;73;57.51538,-433.8744;Float;False;Property;_CullMode;Cull Mode;1;1;[Enum];Create;True;3;TwoFace;0;Front;2;Back;1;1;UnityEngine.Rendering.CullMode;True;0;0;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;97;-137.0304,-433.3306;Float;False;Property;_DepthMode;DepthMode;4;1;[Enum];Create;True;2;Off;0;On;1;0;True;0;0;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.ClampOpNode;63;1630.466,322.4497;Float;False;3;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;2;FLOAT3;1,1,1;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RangedFloatNode;96;-439.3033,515.731;Float;False;Property;_Float1;Float 1;10;0;Create;True;0;0;False;0;4.92;4.92;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;94;1310.69,68.18842;Float;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT3;0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.StandardSurfaceOutputNode;15;1914.193,109.0096;Half;False;True;2;Half;ASEMaterialInspector;0;0;Unlit;FX/ASE Mask Transition ;False;False;False;False;False;False;False;False;False;False;False;False;False;False;True;False;False;False;False;False;False;Back;0;True;97;0;False;97;False;0;False;-1;0;False;-1;False;0;Custom;0.5;True;False;0;True;Custom;;Transparent;All;True;True;True;True;True;True;True;True;True;True;True;True;True;True;True;True;True;0;False;-1;False;0;False;-1;255;False;-1;255;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;False;2;15;10;25;False;0.5;False;2;5;False;-1;10;True;57;2;5;False;-1;10;True;57;0;False;-1;0;False;-1;0;False;0;0,0,0,0;VertexOffset;True;False;Cylindrical;False;Relative;0;;7;-1;-1;-1;0;False;0;0;True;73;-1;0;False;-1;0;0;0;False;0.1;False;-1;0;False;-1;15;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT;0;False;4;FLOAT;0;False;6;FLOAT3;0,0,0;False;7;FLOAT3;0,0,0;False;8;FLOAT;0;False;9;FLOAT;0;False;10;FLOAT;0;False;13;FLOAT3;0,0,0;False;11;FLOAT3;0,0,0;False;12;FLOAT3;0,0,0;False;14;FLOAT4;0,0,0,0;False;15;FLOAT3;0,0,0;False;0
WireConnection;79;0;77;0
WireConnection;79;1;78;0
WireConnection;81;0;79;0
WireConnection;81;1;82;0
WireConnection;80;0;75;0
WireConnection;80;1;81;0
WireConnection;1;0;36;0
WireConnection;1;1;80;0
WireConnection;90;0;1;0
WireConnection;90;1;91;0
WireConnection;93;0;90;0
WireConnection;2;0;93;0
WireConnection;5;0;26;0
WireConnection;5;1;2;0
WireConnection;64;0;5;0
WireConnection;17;0;64;0
WireConnection;9;0;62;0
WireConnection;9;1;17;0
WireConnection;9;2;1;4
WireConnection;95;0;9;0
WireConnection;95;1;12;4
WireConnection;63;0;95;0
WireConnection;94;0;12;0
WireConnection;94;1;9;0
WireConnection;15;2;94;0
WireConnection;15;9;63;0
ASEEND*/
//CHKSM=D770017DE120E77C4B44C74505AA1C29AFAAEA37