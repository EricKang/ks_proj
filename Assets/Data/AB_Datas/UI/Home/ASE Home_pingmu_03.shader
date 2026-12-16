// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "FX/Home_pingmu_1"
{
	Properties
	{
		_Emission("Emission", 2D) = "white" {}
		[Enum(Addtive,1,AlphaBlend,10)]_BlendMode("BlendMode", Float) = 10
		_Texture0("Texture 0", 2D) = "black" {}
		[Enum(Off,0,On,1)]_DepthMode("DepthMode", Float) = 0
		_Specular("Specular", Range( 0 , 1)) = 0.5
		_Smoothness("Smoothness", Range( 0 , 1)) = 0.5
		_Color1("Color 1", Color) = (1,1,1,0)
		_Background("Background", Color) = (0,0,0,0)
		_AlbedoPower("Albedo Power", Range( 0 , 1)) = 0
		_EmissionPower("Emission Power", Range( 0 , 1)) = 0
		_Distort("Distort", Range( 0 , 1)) = 0.35
		_Tex0_speed("Tex0_speed", Vector) = (0,0,0,0)
		[HideInInspector] _texcoord( "", 2D ) = "white" {}
		[HideInInspector] __dirty( "", Int ) = 1
	}

	SubShader
	{
		Tags{ "RenderType" = "Custom"  "Queue" = "Transparent+0" "IsEmissive" = "true"  }
		Cull Back
		ZWrite [_DepthMode]
		ZTest LEqual
		Blend SrcAlpha [_BlendMode] , SrcAlpha [_BlendMode]
		
		CGPROGRAM
		#include "UnityShaderVariables.cginc"
		#pragma target 3.0
		#pragma surface surf StandardSpecular keepalpha addshadow fullforwardshadows 
		struct Input
		{
			float2 uv_texcoord;
			float4 vertexColor : COLOR;
		};

		uniform float _BlendMode;
		uniform float _DepthMode;
		uniform float4 _Background;
		uniform float4 _Color1;
		uniform sampler2D _Emission;
		uniform float4 _Emission_ST;
		uniform sampler2D _Texture0;
		uniform float4 _Texture0_ST;
		uniform float _Distort;
		uniform float2 _Tex0_speed;
		uniform float _AlbedoPower;
		uniform float _EmissionPower;
		uniform float _Specular;
		uniform float _Smoothness;

		void surf( Input i , inout SurfaceOutputStandardSpecular o )
		{
			float2 uv0_Emission = i.uv_texcoord * _Emission_ST.xy + _Emission_ST.zw;
			float2 uv0_Texture0 = i.uv_texcoord * _Texture0_ST.xy + _Texture0_ST.zw;
			float2 panner360 = ( 1.0 * _Time.y * float2( 7,9 ) + uv0_Texture0);
			float temp_output_362_0 = ( _Time.w * 20.0 );
			float clampResult372 = clamp( ( sin( ( temp_output_362_0 * 0.7 ) ) + sin( temp_output_362_0 ) + sin( ( temp_output_362_0 * 1.3 ) ) + sin( ( temp_output_362_0 * 2.5 ) ) ) , 0.0 , 1.0 );
			float ifLocalVar392 = 0;
			if( sin( _Time.y ) <= 0.9 )
				ifLocalVar392 = 0.0;
			else
				ifLocalVar392 = _Distort;
			float2 temp_output_361_0 = ( uv0_Emission + ( ( tex2D( _Texture0, panner360 ).b * clampResult372 ) * ifLocalVar392 ) );
			float4 tex2DNode308 = tex2D( _Emission, temp_output_361_0 );
			float2 panner312 = ( _Time.y * float2( 0,0.1 ) + temp_output_361_0);
			float2 panner331 = ( _Time.y * float2( -0.05,0 ) + temp_output_361_0);
			float temp_output_334_0 = ( ( ( ( tex2DNode308.g * tex2D( _Emission, panner312 ).a ) * 0.5 ) + ( ( tex2DNode308.b * tex2D( _Emission, panner331 ).a ) * 0.5 ) ) + tex2DNode308.r );
			float2 panner337 = ( _Time.y * float2( 0,0.5 ) + uv0_Texture0);
			float temp_output_343_0 = ( _Time.y * 20.0 );
			float clampResult349 = clamp( ( sin( ( temp_output_343_0 * 0.7 ) ) + sin( temp_output_343_0 ) + sin( ( temp_output_343_0 * 1.3 ) ) + sin( ( temp_output_343_0 * 2.5 ) ) ) , 0.7 , 1.0 );
			float2 panner395 = ( 1.0 * _Time.y * _Tex0_speed + uv0_Texture0);
			float4 lerpResult335 = lerp( _Background , _Color1 , ( ( ( temp_output_334_0 * ( tex2D( _Texture0, panner337 ).r + (0.0 + (( clampResult349 * tex2D( _Texture0, panner395 ).g ) - 0.0) * (0.5 - 0.0) / (1.0 - 0.0)) ) ) * 10.0 ) + temp_output_334_0 ));
			o.Albedo = ( ( lerpResult335 * _AlbedoPower ) * i.vertexColor ).rgb;
			o.Emission = ( ( lerpResult335 * _EmissionPower ) * i.vertexColor ).rgb;
			float3 temp_cast_2 = (_Specular).xxx;
			o.Specular = temp_cast_2;
			o.Smoothness = _Smoothness;
			o.Alpha = 1;
		}

		ENDCG
	}
	Fallback "Diffuse"
	CustomEditor "ASEMaterialInspector"
}
/*ASEBEGIN
Version=16900
87;221;1920;1004;-125.3804;1451.371;1.568311;True;True
Node;AmplifyShaderEditor.TimeNode;373;-2272.373,145.1848;Float;False;0;5;FLOAT4;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;362;-2068.26,232.3546;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;20;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;364;-1856.625,424.9066;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;2.5;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;363;-1853.156,331.4087;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;1.3;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;365;-1863.986,149.4627;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;0.7;False;1;FLOAT;0
Node;AmplifyShaderEditor.TexturePropertyNode;336;-2490.933,-376.9448;Float;True;Property;_Texture0;Texture 0;3;0;Create;True;0;0;False;0;None;eebd40d6b6924c4418151e711ff88803;False;black;Auto;Texture2D;0;1;SAMPLER2D;0
Node;AmplifyShaderEditor.SinOpNode;367;-1677.707,154.0108;Float;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SinOpNode;366;-1676.844,403.2466;Float;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SinOpNode;368;-1673.375,309.7485;Float;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SinOpNode;369;-1676.348,233.8337;Float;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;359;-2070.463,-92.18007;Float;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.TimeNode;391;-1208.191,434.8439;Float;False;0;5;FLOAT4;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleAddOpNode;370;-1474.65,286.8183;Float;False;4;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.PannerNode;360;-1729.047,-222.4371;Float;False;3;0;FLOAT2;0,0;False;2;FLOAT2;7,9;False;1;FLOAT;1;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RangedFloatNode;393;-971.191,488.8439;Float;False;Constant;_Float3;Float 3;12;0;Create;True;0;0;False;0;0.9;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SinOpNode;389;-958.191,417.8439;Float;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.ClampOpNode;372;-1320.38,291.8666;Float;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;375;-1218.845,587.8962;Float;False;Property;_Distort;Distort;11;0;Create;True;0;0;False;0;0.35;0.1135757;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;394;-956.191,646.8439;Float;False;Constant;_Float4;Float 4;12;0;Create;True;0;0;False;0;0;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;358;-1385.868,-256.9461;Float;True;Property;_TextureSample5;Texture Sample 5;4;0;Create;True;0;0;False;0;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;6;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;371;-1028.016,55.34688;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.TimeNode;315;-1523.654,286.8831;Float;False;0;5;FLOAT4;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.ConditionalIfNode;392;-728.191,450.8439;Float;False;False;5;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;4;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.TexturePropertyNode;303;-1488.125,-1172.365;Float;True;Property;_Emission;Emission;1;0;Create;True;0;0;False;0;None;076b1c9eb4f77c04ab1e7bc12d0aa956;False;white;Auto;Texture2D;0;1;SAMPLER2D;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;343;-638.699,269.0811;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;20;False;1;FLOAT;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;311;-1202.998,-932.9852;Float;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;374;-848.074,21.10257;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;0.4;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;352;-434.4254,186.1892;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;0.7;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;350;-429.5954,336.135;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;1.3;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;361;-898.5206,-915.6347;Float;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;346;-434.0639,469.6329;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;2.5;False;1;FLOAT;0
Node;AmplifyShaderEditor.SinOpNode;344;-247.2829,439.9729;Float;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SinOpNode;347;-243.8144,346.475;Float;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SinOpNode;348;-248.1461,190.7373;Float;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.PannerNode;312;-571.993,-694.0075;Float;False;3;0;FLOAT2;0,0;False;2;FLOAT2;0,0.1;False;1;FLOAT;1;False;1;FLOAT2;0
Node;AmplifyShaderEditor.PannerNode;331;-583.8158,-510.2855;Float;False;3;0;FLOAT2;0,0;False;2;FLOAT2;-0.05,0;False;1;FLOAT;1;False;1;FLOAT2;0
Node;AmplifyShaderEditor.Vector2Node;396;-1845.021,12.71622;Float;False;Property;_Tex0_speed;Tex0_speed;12;0;Create;True;0;0;False;0;0,0;0,0;0;3;FLOAT2;0;FLOAT;1;FLOAT;2
Node;AmplifyShaderEditor.SinOpNode;345;-246.7873,270.5602;Float;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;330;-317.3147,-577.1044;Float;True;Property;_TextureSample2;Texture Sample 2;4;0;Create;True;0;0;False;0;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;6;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SamplerNode;302;-312.5336,-795.0953;Float;True;Property;_TextureSample0;Texture Sample 0;4;0;Create;True;0;0;False;0;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;6;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.PannerNode;395;-1630.806,-0.4554276;Float;False;3;0;FLOAT2;0,0;False;2;FLOAT2;7,9;False;1;FLOAT;1;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SamplerNode;308;-340.1097,-1091.352;Float;True;Property;_TextureSample1;Texture Sample 1;4;0;Create;True;0;0;False;0;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;6;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleAddOpNode;351;16.91136,337.9051;Float;False;4;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;332;35.5304,-647.9023;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;326;47.096,-855.1948;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;356;-226.3016,-54.5453;Float;True;Property;_TextureSample4;Texture Sample 4;4;0;Create;True;0;0;False;0;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;6;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.ClampOpNode;349;177.2425,330.714;Float;False;3;0;FLOAT;0;False;1;FLOAT;0.7;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;381;219.9258,-962.0912;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;0.5;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;380;187.4258,-644.8913;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;0.5;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;354;459.1427,-62.6631;Float;True;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.PannerNode;337;-554.1598,-105.7197;Float;False;3;0;FLOAT2;0,0;False;2;FLOAT2;0,0.5;False;1;FLOAT;1;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleAddOpNode;333;276.2712,-749.6849;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.TFHCRemapNode;353;802.817,-38.30669;Float;False;5;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;0;False;4;FLOAT;0.5;False;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;338;-226.7079,-299.1002;Float;True;Property;_TextureSample3;Texture Sample 3;4;0;Create;True;0;0;False;0;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;6;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleAddOpNode;357;495.897,-479.3442;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;334;458.4073,-857.335;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;377;659.6888,-485.1366;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;378;850.6775,-361.2498;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;10;False;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;306;434.4192,-1011.991;Float;False;Property;_Color1;Color 1;7;0;Create;True;0;0;False;0;1,1,1,0;0,0.462069,1,0;False;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.ColorNode;304;469.4585,-1252.43;Float;False;Property;_Background;Background;8;0;Create;True;0;0;False;0;0,0,0,0;0,0,0,0;False;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleAddOpNode;339;796.3757,-739.7021;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;335;991.6193,-852.8586;Float;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.RangedFloatNode;323;900.2972,-617.338;Float;False;Property;_EmissionPower;Emission Power;10;0;Create;True;0;0;False;0;0;1;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;325;889.8395,-1020.572;Float;False;Property;_AlbedoPower;Albedo Power;9;0;Create;True;0;0;False;0;0;0.2;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;324;1177.695,-986.512;Float;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.VertexColorNode;400;1337.684,-882.0745;Float;False;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;322;1140.568,-747.0165;Float;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.RangedFloatNode;376;-627.7656,-1312.414;Float;False;Property;_BlendMode;BlendMode;2;1;[Enum];Create;True;2;Addtive;1;AlphaBlend;10;0;True;0;10;1;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;388;-947.191,210.8439;Float;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;220;965.6943,-502.3727;Float;False;Property;_Specular;Specular;5;0;Create;True;0;0;False;0;0.5;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;382;-819.4501,-1324.919;Float;False;Property;_DepthMode;DepthMode;4;1;[Enum];Create;True;2;Off;0;On;1;0;True;0;0;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;397;1609.855,-856.8903;Float;False;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;398;1632.527,-1040.474;Float;False;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.RangedFloatNode;216;1100.191,-353.2371;Float;False;Property;_Smoothness;Smoothness;6;0;Create;True;0;0;False;0;0.5;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.StandardSurfaceOutputNode;0;1996.954,-985.1465;Float;False;True;2;Float;ASEMaterialInspector;0;0;StandardSpecular;FX/Home_pingmu_1;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;Back;0;True;382;3;False;-1;False;0;False;-1;0;False;-1;False;0;Custom;0.5;True;True;0;True;Custom;;Transparent;All;True;True;True;True;True;True;True;True;True;True;True;True;True;True;True;True;True;0;False;-1;False;0;False;-1;255;False;-1;255;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;False;2;15;10;25;False;0.5;True;2;5;False;-1;10;True;376;2;5;False;-1;10;True;376;0;False;-1;0;False;-1;0;False;0;0,0,0,0;VertexOffset;True;False;Cylindrical;False;Relative;0;;0;-1;-1;-1;0;False;0;0;False;-1;-1;0;False;-1;0;0;0;False;0.1;False;-1;0;False;-1;16;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT3;0,0,0;False;4;FLOAT;0;False;5;FLOAT;0;False;6;FLOAT3;0,0,0;False;7;FLOAT3;0,0,0;False;8;FLOAT;0;False;9;FLOAT;0;False;10;FLOAT;0;False;13;FLOAT3;0,0,0;False;11;FLOAT3;0,0,0;False;12;FLOAT3;0,0,0;False;14;FLOAT4;0,0,0,0;False;15;FLOAT3;0,0,0;False;0
WireConnection;362;0;373;4
WireConnection;364;0;362;0
WireConnection;363;0;362;0
WireConnection;365;0;362;0
WireConnection;367;0;365;0
WireConnection;366;0;364;0
WireConnection;368;0;363;0
WireConnection;369;0;362;0
WireConnection;359;2;336;0
WireConnection;370;0;367;0
WireConnection;370;1;369;0
WireConnection;370;2;368;0
WireConnection;370;3;366;0
WireConnection;360;0;359;0
WireConnection;389;0;391;2
WireConnection;372;0;370;0
WireConnection;358;0;336;0
WireConnection;358;1;360;0
WireConnection;371;0;358;3
WireConnection;371;1;372;0
WireConnection;392;0;389;0
WireConnection;392;1;393;0
WireConnection;392;2;375;0
WireConnection;392;3;394;0
WireConnection;392;4;394;0
WireConnection;343;0;315;2
WireConnection;311;2;303;0
WireConnection;374;0;371;0
WireConnection;374;1;392;0
WireConnection;352;0;343;0
WireConnection;350;0;343;0
WireConnection;361;0;311;0
WireConnection;361;1;374;0
WireConnection;346;0;343;0
WireConnection;344;0;346;0
WireConnection;347;0;350;0
WireConnection;348;0;352;0
WireConnection;312;0;361;0
WireConnection;312;1;315;2
WireConnection;331;0;361;0
WireConnection;331;1;315;2
WireConnection;345;0;343;0
WireConnection;330;0;303;0
WireConnection;330;1;331;0
WireConnection;302;0;303;0
WireConnection;302;1;312;0
WireConnection;395;0;359;0
WireConnection;395;2;396;0
WireConnection;308;0;303;0
WireConnection;308;1;361;0
WireConnection;351;0;348;0
WireConnection;351;1;345;0
WireConnection;351;2;347;0
WireConnection;351;3;344;0
WireConnection;332;0;308;3
WireConnection;332;1;330;4
WireConnection;326;0;308;2
WireConnection;326;1;302;4
WireConnection;356;0;336;0
WireConnection;356;1;395;0
WireConnection;349;0;351;0
WireConnection;381;0;326;0
WireConnection;380;0;332;0
WireConnection;354;0;349;0
WireConnection;354;1;356;2
WireConnection;337;0;359;0
WireConnection;337;1;315;2
WireConnection;333;0;381;0
WireConnection;333;1;380;0
WireConnection;353;0;354;0
WireConnection;338;0;336;0
WireConnection;338;1;337;0
WireConnection;357;0;338;1
WireConnection;357;1;353;0
WireConnection;334;0;333;0
WireConnection;334;1;308;1
WireConnection;377;0;334;0
WireConnection;377;1;357;0
WireConnection;378;0;377;0
WireConnection;339;0;378;0
WireConnection;339;1;334;0
WireConnection;335;0;304;0
WireConnection;335;1;306;0
WireConnection;335;2;339;0
WireConnection;324;0;335;0
WireConnection;324;1;325;0
WireConnection;322;0;335;0
WireConnection;322;1;323;0
WireConnection;397;0;322;0
WireConnection;397;1;400;0
WireConnection;398;0;324;0
WireConnection;398;1;400;0
WireConnection;0;0;398;0
WireConnection;0;2;397;0
WireConnection;0;3;220;0
WireConnection;0;4;216;0
ASEEND*/
//CHKSM=F7657CA0D89EF51D3B0E53C5045BF0CD630ACBA8