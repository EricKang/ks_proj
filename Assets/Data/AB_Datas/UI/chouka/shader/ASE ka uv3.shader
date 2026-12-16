// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "FX/ASE ka1 uv2"
{
	Properties
	{
		[Enum(Addtive,1,AlphaBlend,10)]_BlendMode("BlendMode", Float) = 10
		[Enum(UnityEngine.Rendering.CullMode)]_CullMode("Cull Mode", Float) = 0
		[Enum(Off,0,On,1)]_DepthMode("DepthMode", Float) = 0
		[HDR]_Color("Color", Color) = (1,1,1,1)
		_Decoloring("Decoloring", Range( 0 , 1)) = 0
		_MainTex("MainTex", 2D) = "white" {}
		_Texture0("Texture 0", 2D) = "white" {}
		[KeywordEnum(RGB,Alpha)] _AlphaMode("AlphaMode", Float) = 0
		[HideInInspector] _texcoord( "", 2D ) = "white" {}
		[HideInInspector] _texcoord2( "", 2D ) = "white" {}
		[HideInInspector] __dirty( "", Int ) = 1
	}

	SubShader
	{
		Tags{ "RenderType" = "Custom"  "Queue" = "Transparent+0" "IgnoreProjector" = "True" "IsEmissive" = "true"  }
		Cull [_CullMode]
		ZWrite [_DepthMode]
		Blend SrcAlpha [_BlendMode] , SrcAlpha [_BlendMode]
		
		CGPROGRAM
		#pragma target 3.5
		#pragma shader_feature _ALPHAMODE_RGB _ALPHAMODE_ALPHA
		#pragma surface surf Unlit keepalpha noshadow 
		struct Input
		{
			half2 uv_texcoord;
			half2 uv2_texcoord2;
			float4 vertexColor : COLOR;
		};

		uniform half _DepthMode;
		uniform half _BlendMode;
		uniform half _CullMode;
		uniform sampler2D _MainTex;
		uniform float4 _MainTex_ST;
		uniform half _Decoloring;
		uniform sampler2D _Texture0;
		uniform float4 _Texture0_ST;
		uniform half4 _Color;

		inline half4 LightingUnlit( SurfaceOutput s, half3 lightDir, half atten )
		{
			return half4 ( 0, 0, 0, s.Alpha );
		}

		void surf( Input i , inout SurfaceOutput o )
		{
			float2 uv0_MainTex = i.uv_texcoord * _MainTex_ST.xy + _MainTex_ST.zw;
			half4 tex2DNode2 = tex2D( _MainTex, uv0_MainTex );
			float3 desaturateInitialColor14 = tex2DNode2.rgb;
			float desaturateDot14 = dot( desaturateInitialColor14, float3( 0.299, 0.587, 0.114 ));
			float3 desaturateVar14 = lerp( desaturateInitialColor14, desaturateDot14.xxx, _Decoloring );
			float grayscale4 = (tex2DNode2.rgb.r + tex2DNode2.rgb.g + tex2DNode2.rgb.b) / 3;
			#if defined(_ALPHAMODE_RGB)
				float staticSwitch5 = grayscale4;
			#elif defined(_ALPHAMODE_ALPHA)
				float staticSwitch5 = tex2DNode2.a;
			#else
				float staticSwitch5 = grayscale4;
			#endif
			float4 appendResult33 = (half4(desaturateVar14 , staticSwitch5));
			float2 uv0_Texture0 = i.uv_texcoord * _Texture0_ST.xy + _Texture0_ST.zw;
			float2 appendResult85 = (half2(uv0_Texture0.x , ( uv0_Texture0.y + i.uv2_texcoord2.x )));
			half4 tex2DNode84 = tex2D( _Texture0, appendResult85 );
			float clampResult76 = clamp( tex2DNode84.r , 0.0 , 1.0 );
			float4 temp_output_16_0 = ( ( appendResult33 + tex2DNode84.r ) * _Color * i.vertexColor * clampResult76 );
			o.Emission = temp_output_16_0.xyz;
			float clampResult64 = clamp( ( (temp_output_16_0).w * clampResult76 * i.vertexColor.a ) , 0.0 , 1.0 );
			o.Alpha = clampResult64;
		}

		ENDCG
	}
	CustomEditor "ASEMaterialInspector"
}
/*ASEBEGIN
Version=16900
1920;3;1920;1018;955.3548;742.4039;1.595571;True;True
Node;AmplifyShaderEditor.TexturePropertyNode;1;-1831.58,-335.4195;Float;True;Property;_MainTex;MainTex;6;0;Create;True;0;0;False;0;None;1d484392e6e975c4eb987688601add6f;False;white;Auto;Texture2D;0;1;SAMPLER2D;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;7;-1235.901,-113.5858;Float;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.TexturePropertyNode;87;-1568.343,168.9823;Float;True;Property;_Texture0;Texture 0;7;0;Create;True;0;0;False;0;None;41329345dfe3fa34a80e2f35cd48b22a;False;white;Auto;Texture2D;0;1;SAMPLER2D;0
Node;AmplifyShaderEditor.SamplerNode;2;-91,-177.5;Float;True;Property;_TextureSample0;Texture Sample 0;1;0;Create;True;0;0;False;0;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;6;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.TextureCoordinatesNode;78;-1160.312,484.1619;Float;False;1;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.TextureCoordinatesNode;83;-1219.82,264.0076;Float;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,2.78;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;15;282.4171,-180.9448;Float;False;Property;_Decoloring;Decoloring;5;0;Create;True;0;0;False;0;0;0.987;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.TFHCGrayscale;4;301.8773,44.72086;Float;True;2;1;0;FLOAT3;0,0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;71;-694.9476,318.1454;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;-1;False;1;FLOAT;0
Node;AmplifyShaderEditor.StaticSwitch;5;641,158.5;Float;False;Property;_AlphaMode;AlphaMode;8;0;Create;True;0;0;False;0;0;0;1;True;;KeywordEnum;2;RGB;Alpha;Create;False;9;1;FLOAT;0;False;0;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;4;FLOAT;0;False;5;FLOAT;0;False;6;FLOAT;0;False;7;FLOAT;0;False;8;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.DesaturateOpNode;14;588.5643,-262.0921;Float;True;2;0;FLOAT3;0,0,0;False;1;FLOAT;1;False;1;FLOAT3;0
Node;AmplifyShaderEditor.DynamicAppendNode;85;-457.5403,320.8762;Float;True;FLOAT2;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.DynamicAppendNode;33;995.6576,-177.6922;Float;False;FLOAT4;4;0;FLOAT3;0,0,0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.SamplerNode;84;156.056,374.3687;Float;True;Property;_Mask_060_tex;Mask_060_tex;8;0;Create;True;0;0;False;0;41329345dfe3fa34a80e2f35cd48b22a;41329345dfe3fa34a80e2f35cd48b22a;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;6;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.ColorNode;17;919,-31.5;Float;False;Property;_Color;Color;4;1;[HDR];Create;True;0;0;False;0;1,1,1,1;1,1,1,1;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.ClampOpNode;76;827.391,426.4703;Float;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.VertexColorNode;18;948,176.5;Float;False;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleAddOpNode;88;1179.059,-170.7366;Float;False;2;2;0;FLOAT4;0,0,0,0;False;1;FLOAT;0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;16;1327,-126.5;Float;False;4;4;0;FLOAT4;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;COLOR;0,0,0,0;False;3;FLOAT;0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.ComponentMaskNode;32;1522.646,42.57736;Float;False;False;False;False;True;1;0;FLOAT4;0,0,0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;74;1631.797,352.4549;Float;False;3;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;21;45.88038,-381.1445;Float;False;Property;_DepthMode;DepthMode;3;1;[Enum];Create;True;2;Off;0;On;1;0;True;0;0;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;19;225.8375,-369.1138;Float;False;Property;_BlendMode;BlendMode;0;1;[Enum];Create;True;2;Addtive;1;AlphaBlend;10;0;True;0;10;1;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.ClampOpNode;64;2023.072,245.0734;Float;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;20;392.2699,-367.485;Float;False;Property;_CullMode;Cull Mode;2;1;[Enum];Create;True;1;Option1;0;1;UnityEngine.Rendering.CullMode;True;0;0;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.StandardSurfaceOutputNode;29;2750.979,-443.9117;Half;False;True;3;Half;ASEMaterialInspector;0;0;Unlit;FX/ASE ka1 uv2;False;False;False;False;False;False;False;False;False;False;False;False;False;False;True;False;False;False;False;False;False;Back;0;True;21;0;False;-1;False;0;False;-1;0;False;-1;False;0;Custom;0.5;True;False;0;True;Custom;;Transparent;All;True;True;True;True;True;True;True;True;True;True;True;True;True;True;True;True;True;0;False;-1;False;0;False;-1;255;False;-1;255;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;False;2;15;10;25;False;0.5;False;2;5;False;-1;10;True;19;2;5;False;-1;10;True;19;0;False;-1;0;False;-1;0;False;0;0,0,0,0;VertexOffset;True;False;Cylindrical;False;Relative;0;;1;-1;-1;-1;0;False;0;0;True;20;-1;0;False;-1;0;0;0;False;0.1;False;-1;0;False;-1;15;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT;0;False;4;FLOAT;0;False;6;FLOAT3;0,0,0;False;7;FLOAT3;0,0,0;False;8;FLOAT;0;False;9;FLOAT;0;False;10;FLOAT;0;False;13;FLOAT3;0,0,0;False;11;FLOAT3;0,0,0;False;12;FLOAT3;0,0,0;False;14;FLOAT4;0,0,0,0;False;15;FLOAT3;0,0,0;False;0
WireConnection;7;2;1;0
WireConnection;2;0;1;0
WireConnection;2;1;7;0
WireConnection;83;2;87;0
WireConnection;4;0;2;0
WireConnection;71;0;83;2
WireConnection;71;1;78;1
WireConnection;5;1;4;0
WireConnection;5;0;2;4
WireConnection;14;0;2;0
WireConnection;14;1;15;0
WireConnection;85;0;83;1
WireConnection;85;1;71;0
WireConnection;33;0;14;0
WireConnection;33;3;5;0
WireConnection;84;0;87;0
WireConnection;84;1;85;0
WireConnection;76;0;84;1
WireConnection;88;0;33;0
WireConnection;88;1;84;1
WireConnection;16;0;88;0
WireConnection;16;1;17;0
WireConnection;16;2;18;0
WireConnection;16;3;76;0
WireConnection;32;0;16;0
WireConnection;74;0;32;0
WireConnection;74;1;76;0
WireConnection;74;2;18;4
WireConnection;64;0;74;0
WireConnection;29;2;16;0
WireConnection;29;9;64;0
ASEEND*/
//CHKSM=2D73D4AB4D85793D8BF2527BB9D4A85D06A165C1