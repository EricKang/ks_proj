// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "FX/ASE Fangkuai Fresnel "
{
	Properties
	{
		_Main_Tex("Main_Tex", 2D) = "white" {}
		[HDR]_FresnelColor("Fresnel Color", Color) = (1,1,1,1)
		_FresnelIntensity("Fresnel Intensity", Range( 0 , 1)) = 1
		_FresnelSize("Fresnel Size", Range( 0 , 20)) = 0.7647059
		_FlakeColorVariationAmount("Flake Color Variation Amount", Range( 0 , 1)) = 0
		_FlakesColor1("Flakes Color 1", Color) = (1,0.9310344,0,0)
		_FlakesColor2("Flakes Color 2", Color) = (1,0.9310344,0,0)
		[HDR]_Color0("Color 0", Color) = (0,0,0,0)
		_MaskTex("MaskTex", 2D) = "white" {}
		[HideInInspector] _texcoord( "", 2D ) = "white" {}
		[HideInInspector] __dirty( "", Int ) = 1
	}

	SubShader
	{
		Tags{ "RenderType" = "Custom"  "Queue" = "Transparent+0" "IsEmissive" = "true"  }
		Cull Back
		ZWrite Off
		Blend SrcAlpha OneMinusSrcAlpha , SrcAlpha OneMinusSrcAlpha
		
		CGPROGRAM
		#include "UnityShaderVariables.cginc"
		#pragma target 3.5
		#pragma surface surf Unlit keepalpha noshadow 
		struct Input
		{
			float3 worldPos;
			float3 worldNormal;
			half2 uv_texcoord;
			float4 vertexColor : COLOR;
		};

		uniform half _FresnelSize;
		uniform half4 _FresnelColor;
		uniform half _FresnelIntensity;
		uniform half4 _FlakesColor1;
		uniform half4 _FlakesColor2;
		uniform sampler2D _Main_Tex;
		uniform half4 _Main_Tex_ST;
		uniform sampler2D _MaskTex;
		uniform half4 _Color0;
		uniform half _FlakeColorVariationAmount;

		inline half4 LightingUnlit( SurfaceOutput s, half3 lightDir, half atten )
		{
			return half4 ( 0, 0, 0, s.Alpha );
		}

		void surf( Input i , inout SurfaceOutput o )
		{
			float3 ase_worldPos = i.worldPos;
			half3 ase_worldViewDir = normalize( UnityWorldSpaceViewDir( ase_worldPos ) );
			half3 ase_worldNormal = i.worldNormal;
			float fresnelNdotV1 = dot( ase_worldNormal, ase_worldViewDir );
			float fresnelNode1 = ( 0.0 + 1.64 * pow( 1.0 - fresnelNdotV1, _FresnelSize ) );
			float clampResult9 = clamp( fresnelNode1 , 0.0 , 1.0 );
			float fresnelNdotV100 = dot( ase_worldNormal, ase_worldViewDir );
			float fresnelNode100 = ( 0.01 + 1.04 * pow( 1.0 - fresnelNdotV100, 2.03 ) );
			float4 lerpResult78 = lerp( _FlakesColor1 , _FlakesColor2 , fresnelNode100);
			float2 uv_Main_Tex = i.uv_texcoord * _Main_Tex_ST.xy + _Main_Tex_ST.zw;
			float3 desaturateInitialColor210 = tex2D( _Main_Tex, uv_Main_Tex ).rgb;
			float desaturateDot210 = dot( desaturateInitialColor210, float3( 0.299, 0.587, 0.114 ));
			float3 desaturateVar210 = lerp( desaturateInitialColor210, desaturateDot210.xxx, 1.0 );
			float2 appendResult250 = (half2(0.0 , 0.5));
			float4 lerpResult88 = lerp( lerpResult78 , ( half4( ( desaturateVar210 * tex2D( _MaskTex, ( i.uv_texcoord + ( appendResult250 * _Time.y ) ) ).a ) , 0.0 ) * _Color0 ) , _FlakeColorVariationAmount);
			float4 clampResult106 = clamp( lerpResult88 , float4( 0,0,0,0 ) , float4( 1,1,1,1 ) );
			o.Emission = ( ( clampResult9 * _FresnelColor * _FresnelColor.a * _FresnelIntensity ) + clampResult106 ).rgb;
			float clampResult105 = clamp( i.vertexColor.a , 0.0 , 1.0 );
			o.Alpha = clampResult105;
		}

		ENDCG
	}
	CustomEditor "ASEMaterialInspector"
}
/*ASEBEGIN
Version=16900
1920;3;1920;1018;4863.269;2349.125;5.452233;True;True
Node;AmplifyShaderEditor.RangedFloatNode;248;-1215.856,976.6563;Float;False;Constant;_Float0;Float 0;7;0;Create;True;0;0;False;0;0;0.12;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;249;-1230.856,1055.656;Float;False;Constant;_Float2;Float 2;9;0;Create;True;0;0;False;0;0.5;0.54;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.DynamicAppendNode;250;-974.8564,975.6563;Float;False;FLOAT2;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleTimeNode;251;-1006.856,1071.656;Float;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;252;-1246.856,815.6563;Float;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;253;-814.8564,959.6563;Float;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SamplerNode;191;-1068.34,411.0924;Float;True;Property;_Main_Tex;Main_Tex;1;0;Create;True;0;0;False;0;None;d7bf02e5b6811b64fb14abfc1d70b37e;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;6;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleAddOpNode;254;-652.8564,777.6563;Float;False;2;2;0;FLOAT2;0,0;False;1;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.ColorNode;75;-620.0596,981.6671;Float;False;Property;_FlakesColor1;Flakes Color 1;6;0;Create;True;0;0;False;0;1,0.9310344,0,0;0.3113208,0.3113208,0.3113208,1;False;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.DesaturateOpNode;210;-542.791,464.8601;Float;True;2;0;FLOAT3;0,0,0;False;1;FLOAT;1;False;1;FLOAT3;0
Node;AmplifyShaderEditor.ColorNode;76;-625.09,1175.858;Float;False;Property;_FlakesColor2;Flakes Color 2;7;0;Create;True;0;0;False;0;1,0.9310344,0,0;0.549232,0.2588235,0.8980392,0.7607843;False;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SamplerNode;246;-277.3122,717.6872;Float;True;Property;_MaskTex;MaskTex;9;0;Create;True;0;0;False;0;None;d5c98d1fedc47ca4699428ebc1704755;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;6;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.FresnelNode;100;-652.5341,1370.23;Float;True;Standard;WorldNormal;ViewDir;False;5;0;FLOAT3;0,0,0;False;4;FLOAT3;0,0,0;False;1;FLOAT;0.01;False;2;FLOAT;1.04;False;3;FLOAT;2.03;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;247;28.42957,604.942;Float;False;2;2;0;FLOAT3;0,0,0;False;1;FLOAT;0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RangedFloatNode;6;-724.9166,100.2363;Float;False;Property;_FresnelSize;Fresnel Size;4;0;Create;True;0;0;False;0;0.7647059;6.1;0;20;0;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;78;-281.7287,1291.329;Float;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.ColorNode;115;61.46746,844.8001;Float;False;Property;_Color0;Color 0;8;1;[HDR];Create;True;0;0;False;0;0,0,0,0;0.7120417,1.403776,4,1;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;81;331.6104,1016.639;Float;False;Property;_FlakeColorVariationAmount;Flake Color Variation Amount;5;0;Create;True;0;0;False;0;0;0.539;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.WireNode;83;350.0287,982.0763;Float;False;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.FresnelNode;1;-277.324,11.3237;Float;True;Standard;TangentNormal;ViewDir;True;5;0;FLOAT3;0,0,1;False;4;FLOAT3;0,0,0;False;1;FLOAT;0;False;2;FLOAT;1.64;False;3;FLOAT;13.79;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;113;854.2048,415.2419;Float;True;2;2;0;FLOAT3;0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.ClampOpNode;9;208.4052,43.89117;Float;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;5;20.94355,162.7301;Float;False;Property;_FresnelColor;Fresnel Color;2;1;[HDR];Create;True;0;0;False;0;1,1,1,1;0.240566,0.3849916,1,1;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;7;422.3129,243.6534;Float;False;Property;_FresnelIntensity;Fresnel Intensity;3;0;Create;True;0;0;False;0;1;1;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;88;959.8143,669.9936;Float;True;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.ClampOpNode;106;1478.003,210.585;Float;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;COLOR;1,1,1,1;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;3;685.0965,31.18833;Float;False;4;4;0;FLOAT;0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.VertexColorNode;108;1472.805,652.3557;Float;False;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.ClampOpNode;105;1979.89,713.4572;Float;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;104;1785.9,69.02601;Float;True;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.StandardSurfaceOutputNode;102;2390.648,63.39699;Half;False;True;7;Half;ASEMaterialInspector;0;0;Unlit;FX/ASE Fangkuai Fresnel ;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;Back;2;False;-1;0;False;-1;False;0;False;-1;0;False;-1;False;0;Custom;0.5;True;False;0;True;Custom;;Transparent;All;True;True;True;True;True;True;True;True;True;True;True;True;True;True;True;True;True;0;False;-1;False;0;False;-1;255;False;-1;255;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;False;2;15;10;25;False;0.5;False;2;5;False;-1;10;False;-1;2;5;False;-1;10;False;-1;0;False;-1;0;False;-1;0;False;0;0,0,0,0;VertexOffset;True;False;Cylindrical;False;Relative;0;;0;-1;-1;-1;0;False;0;0;False;-1;-1;0;False;-1;0;0;0;False;0.1;False;-1;0;False;-1;15;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT;0;False;4;FLOAT;0;False;6;FLOAT3;0,0,0;False;7;FLOAT3;0,0,0;False;8;FLOAT;0;False;9;FLOAT;0;False;10;FLOAT;0;False;13;FLOAT3;0,0,0;False;11;FLOAT3;0,0,0;False;12;FLOAT3;0,0,0;False;14;FLOAT4;0,0,0,0;False;15;FLOAT3;0,0,0;False;0
WireConnection;250;0;248;0
WireConnection;250;1;249;0
WireConnection;253;0;250;0
WireConnection;253;1;251;0
WireConnection;254;0;252;0
WireConnection;254;1;253;0
WireConnection;210;0;191;0
WireConnection;246;1;254;0
WireConnection;247;0;210;0
WireConnection;247;1;246;4
WireConnection;78;0;75;0
WireConnection;78;1;76;0
WireConnection;78;2;100;0
WireConnection;83;0;78;0
WireConnection;1;3;6;0
WireConnection;113;0;247;0
WireConnection;113;1;115;0
WireConnection;9;0;1;0
WireConnection;88;0;83;0
WireConnection;88;1;113;0
WireConnection;88;2;81;0
WireConnection;106;0;88;0
WireConnection;3;0;9;0
WireConnection;3;1;5;0
WireConnection;3;2;5;4
WireConnection;3;3;7;0
WireConnection;105;0;108;4
WireConnection;104;0;3;0
WireConnection;104;1;106;0
WireConnection;102;2;104;0
WireConnection;102;9;105;0
ASEEND*/
//CHKSM=DEB20B3ED703E9411D31983721373101F77DAD00