// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "FX/ASE Fangkuai Fresnel_2 "
{
	Properties
	{
		[HDR]_FresnelColor("Fresnel Color", Color) = (1,1,1,1)
		_FresnelIntensity("Fresnel Intensity", Range( 0 , 1)) = 1
		_FresnelSize("Fresnel Size", Range( 0 , 20)) = 0.7647059
		_FlakesColor1("Flakes Color 1", Color) = (1,0.9310344,0,0)
		_FlakesColor2("Flakes Color 2", Color) = (1,0.9310344,0,0)
		[HideInInspector] __dirty( "", Int ) = 1
	}

	SubShader
	{
		Tags{ "RenderType" = "Custom"  "Queue" = "Transparent+0" "IsEmissive" = "true"  }
		Cull Back
		ZWrite Off
		Blend SrcAlpha OneMinusSrcAlpha , SrcAlpha OneMinusSrcAlpha
		
		CGPROGRAM
		#pragma target 3.5
		#pragma surface surf Unlit keepalpha noshadow 
		struct Input
		{
			float3 worldPos;
			half3 worldNormal;
			float4 vertexColor : COLOR;
		};

		uniform float _FresnelSize;
		uniform float4 _FresnelColor;
		uniform float _FresnelIntensity;
		uniform float4 _FlakesColor1;
		uniform float4 _FlakesColor2;

		inline half4 LightingUnlit( SurfaceOutput s, half3 lightDir, half atten )
		{
			return half4 ( 0, 0, 0, s.Alpha );
		}

		void surf( Input i , inout SurfaceOutput o )
		{
			float3 ase_worldPos = i.worldPos;
			half3 ase_worldViewDir = normalize( UnityWorldSpaceViewDir( ase_worldPos ) );
			half3 ase_worldNormal = i.worldNormal;
			half fresnelNdotV1 = dot( ase_worldNormal, ase_worldViewDir );
			half fresnelNode1 = ( 0.0 + 1.64 * pow( 1.0 - fresnelNdotV1, _FresnelSize ) );
			half clampResult9 = clamp( fresnelNode1 , 0.0 , 1.0 );
			half fresnelNdotV100 = dot( ase_worldNormal, ase_worldViewDir );
			half fresnelNode100 = ( 0.01 + 1.04 * pow( 1.0 - fresnelNdotV100, 2.03 ) );
			half4 lerpResult78 = lerp( _FlakesColor1 , _FlakesColor2 , fresnelNode100);
			half4 clampResult106 = clamp( lerpResult78 , float4( 0,0,0,0 ) , float4( 1,1,1,1 ) );
			o.Emission = ( ( clampResult9 * _FresnelColor * _FresnelColor.a * _FresnelIntensity ) + clampResult106 ).rgb;
			half clampResult105 = clamp( i.vertexColor.a , 0.0 , 1.0 );
			o.Alpha = clampResult105;
		}

		ENDCG
	}
	CustomEditor "ASEMaterialInspector"
}
/*ASEBEGIN
Version=18400
1920;9;1920;1013;297.154;546.6535;1.823684;True;True
Node;AmplifyShaderEditor.RangedFloatNode;6;-724.9166,100.2363;Float;False;Property;_FresnelSize;Fresnel Size;3;0;Create;True;0;0;False;0;False;0.7647059;6.1;0;20;0;1;FLOAT;0
Node;AmplifyShaderEditor.FresnelNode;1;-277.324,11.3237;Inherit;True;Standard;TangentNormal;ViewDir;True;False;5;0;FLOAT3;0,0,1;False;4;FLOAT3;0,0,0;False;1;FLOAT;0;False;2;FLOAT;1.64;False;3;FLOAT;13.79;False;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;75;837.7865,218.2924;Float;False;Property;_FlakesColor1;Flakes Color 1;4;0;Create;True;0;0;False;0;False;1,0.9310344,0,0;0.3113208,0.3113208,0.3113208,1;False;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.ColorNode;76;832.756,412.4833;Float;False;Property;_FlakesColor2;Flakes Color 2;5;0;Create;True;0;0;False;0;False;1,0.9310344,0,0;0.549232,0.2588235,0.8980392,0.7607843;False;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.FresnelNode;100;805.312,606.8553;Inherit;True;Standard;WorldNormal;ViewDir;False;False;5;0;FLOAT3;0,0,0;False;4;FLOAT3;0,0,0;False;1;FLOAT;0.01;False;2;FLOAT;1.04;False;3;FLOAT;2.03;False;1;FLOAT;0
Node;AmplifyShaderEditor.ClampOpNode;9;208.4052,43.89117;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;5;20.94355,162.7301;Float;False;Property;_FresnelColor;Fresnel Color;1;1;[HDR];Create;True;0;0;False;0;False;1,1,1,1;0.240566,0.3849916,1,1;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;7;291.3129,265.6534;Float;False;Property;_FresnelIntensity;Fresnel Intensity;2;0;Create;True;0;0;False;0;False;1;1;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;78;1176.117,527.9544;Inherit;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.ClampOpNode;106;1478.003,210.585;Inherit;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;COLOR;1,1,1,1;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;3;685.0965,31.18833;Inherit;False;4;4;0;FLOAT;0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.VertexColorNode;108;1518.136,692.2468;Inherit;False;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleAddOpNode;104;1785.9,69.02601;Inherit;True;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.ClampOpNode;105;1985.33,680.819;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.StandardSurfaceOutputNode;102;2390.648,63.39699;Half;False;True;-1;3;ASEMaterialInspector;0;0;Unlit;FX/ASE Fangkuai Fresnel_2 ;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;Back;2;False;-1;0;False;-1;False;0;False;-1;0;False;-1;False;0;Custom;0.5;True;False;0;True;Custom;;Transparent;All;14;all;True;True;True;True;0;False;-1;False;0;False;-1;255;False;-1;255;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;False;2;15;10;25;False;0.5;False;2;5;False;-1;10;False;-1;2;5;False;-1;10;False;-1;0;False;-1;0;False;-1;0;False;0;0,0,0,0;VertexOffset;True;False;Cylindrical;False;Relative;0;;0;-1;-1;-1;0;False;0;0;False;-1;-1;0;False;-1;0;0;0;False;0.1;False;-1;0;False;-1;False;15;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT;0;False;4;FLOAT;0;False;6;FLOAT3;0,0,0;False;7;FLOAT3;0,0,0;False;8;FLOAT;0;False;9;FLOAT;0;False;10;FLOAT;0;False;13;FLOAT3;0,0,0;False;11;FLOAT3;0,0,0;False;12;FLOAT3;0,0,0;False;14;FLOAT4;0,0,0,0;False;15;FLOAT3;0,0,0;False;0
WireConnection;1;3;6;0
WireConnection;9;0;1;0
WireConnection;78;0;75;0
WireConnection;78;1;76;0
WireConnection;78;2;100;0
WireConnection;106;0;78;0
WireConnection;3;0;9;0
WireConnection;3;1;5;0
WireConnection;3;2;5;4
WireConnection;3;3;7;0
WireConnection;104;0;3;0
WireConnection;104;1;106;0
WireConnection;105;0;108;4
WireConnection;102;2;104;0
WireConnection;102;9;105;0
ASEEND*/
//CHKSM=27F56D0A100287DDBFEA32953C1559BC60CA81AD