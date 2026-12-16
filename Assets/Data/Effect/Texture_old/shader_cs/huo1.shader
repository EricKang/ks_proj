// Upgrade NOTE: replaced 'mul(UNITY_MATRIX_MVP,*)' with 'UnityObjectToClipPos(*)'

// Upgrade NOTE: replaced '_Object2World' with 'unity_ObjectToWorld'

// Shader created with Shader Forge v1.03 
// Shader Forge (c) Neat Corporation / Joachim Holmer - http://www.acegikmo.com/shaderforge/
// Note: Manually altering this data may prevent you from opening it in Shader Forge
/*SF_DATA;ver:1.03;sub:START;pass:START;ps:flbk:,lico:1,lgpr:1,nrmq:1,limd:1,uamb:True,mssp:True,lmpd:False,lprd:False,rprd:False,enco:False,frtr:True,vitr:True,dbil:False,rmgx:True,rpth:0,hqsc:True,hqlp:False,tesm:0,blpr:1,bsrc:3,bdst:7,culm:2,dpts:2,wrdp:False,dith:2,ufog:True,aust:True,igpj:True,qofs:0,qpre:3,rntp:2,fgom:False,fgoc:False,fgod:False,fgor:False,fgmd:0,fgcr:0.5,fgcg:0.5,fgcb:0.5,fgca:1,fgde:0.01,fgrn:0,fgrf:300,ofsf:0,ofsu:0,f2p0:False;n:type:ShaderForge.SFN_Final,id:7952,x:32719,y:32712,varname:node_7952,prsc:2|emission-5122-OUT,alpha-9718-OUT;n:type:ShaderForge.SFN_Tex2d,id:2260,x:31548,y:33842,ptovrint:False,ptlb:node_2260,ptin:_node_2260,varname:node_2260,prsc:2,tex:83a844108ca51c645aab07b81b04e992,ntxv:0,isnm:False|UVIN-841-OUT;n:type:ShaderForge.SFN_Tex2d,id:2980,x:31084,y:33220,ptovrint:False,ptlb:node_2980,ptin:_node_2980,varname:node_2980,prsc:2,tex:51167cfd0a279614d89716a8fe1f4a42,ntxv:0,isnm:False|UVIN-6488-UVOUT;n:type:ShaderForge.SFN_Panner,id:6488,x:30921,y:33293,varname:node_6488,prsc:2,spu:0,spv:1|UVIN-195-OUT;n:type:ShaderForge.SFN_TexCoord,id:2216,x:30618,y:33282,varname:node_2216,prsc:2,uv:0;n:type:ShaderForge.SFN_Tex2d,id:2829,x:31136,y:33455,ptovrint:False,ptlb:node_2829,ptin:_node_2829,varname:node_2829,prsc:2,tex:f781c1490a9c1a147be5d51c26cd6b93,ntxv:0,isnm:False|UVIN-8500-UVOUT;n:type:ShaderForge.SFN_Panner,id:8500,x:30848,y:33553,varname:node_8500,prsc:2,spu:0,spv:0.7|UVIN-692-UVOUT;n:type:ShaderForge.SFN_TexCoord,id:692,x:30676,y:33518,varname:node_692,prsc:2,uv:0;n:type:ShaderForge.SFN_Multiply,id:620,x:31290,y:33397,varname:node_620,prsc:2|A-2980-R,B-2829-R;n:type:ShaderForge.SFN_Add,id:841,x:31492,y:33311,varname:node_841,prsc:2|A-8018-UVOUT,B-620-OUT;n:type:ShaderForge.SFN_TexCoord,id:8018,x:31340,y:33124,varname:node_8018,prsc:2,uv:0;n:type:ShaderForge.SFN_Multiply,id:1290,x:31816,y:33453,varname:node_1290,prsc:2|A-8292-R,B-2260-R;n:type:ShaderForge.SFN_Tex2d,id:8292,x:31734,y:33184,ptovrint:False,ptlb:node_8292,ptin:_node_8292,varname:node_8292,prsc:2,tex:5e99a093d742f7040a2d9b0b6f75ac8b,ntxv:0,isnm:False;n:type:ShaderForge.SFN_OneMinus,id:6986,x:31945,y:33453,varname:node_6986,prsc:2|IN-1290-OUT;n:type:ShaderForge.SFN_Multiply,id:9718,x:32233,y:32957,varname:node_9718,prsc:2|A-3763-R,B-6986-OUT;n:type:ShaderForge.SFN_Tex2d,id:3763,x:31899,y:32899,ptovrint:False,ptlb:node_3763,ptin:_node_3763,varname:node_3763,prsc:2,tex:073a5f1e4f0abd541b1c9f09887a9edb,ntxv:0,isnm:False;n:type:ShaderForge.SFN_Multiply,id:7528,x:32157,y:33844,varname:node_7528,prsc:2|A-7014-OUT,B-3882-RGB;n:type:ShaderForge.SFN_Color,id:3882,x:31767,y:34010,ptovrint:False,ptlb:node_3882,ptin:_node_3882,varname:node_3882,prsc:2,glob:False,c1:0,c2:0,c3:0,c4:1;n:type:ShaderForge.SFN_TexCoord,id:9142,x:31951,y:32596,varname:node_9142,prsc:2,uv:0;n:type:ShaderForge.SFN_Multiply,id:195,x:30835,y:33144,varname:node_195,prsc:2|A-2303-OUT,B-2216-UVOUT;n:type:ShaderForge.SFN_Vector1,id:8905,x:30618,y:33144,varname:node_8905,prsc:2,v1:0;n:type:ShaderForge.SFN_Vector2,id:2303,x:30733,y:33059,varname:node_2303,prsc:2,v1:2,v2:1;n:type:ShaderForge.SFN_OneMinus,id:7014,x:31973,y:33733,varname:node_7014,prsc:2|IN-2260-R;n:type:ShaderForge.SFN_Fresnel,id:4910,x:31976,y:33201,varname:node_4910,prsc:2|EXP-9039-OUT;n:type:ShaderForge.SFN_Multiply,id:5122,x:32338,y:33420,varname:node_5122,prsc:2|A-8888-OUT,B-7528-OUT;n:type:ShaderForge.SFN_OneMinus,id:1586,x:32267,y:33340,varname:node_1586,prsc:2|IN-4910-OUT;n:type:ShaderForge.SFN_Multiply,id:8888,x:32291,y:33151,varname:node_8888,prsc:2|A-298-OUT,B-1586-OUT;n:type:ShaderForge.SFN_Vector1,id:298,x:32165,y:33114,varname:node_298,prsc:2,v1:2;n:type:ShaderForge.SFN_Vector1,id:9039,x:31828,y:33104,varname:node_9039,prsc:2,v1:0.15;proporder:2260-2980-2829-8292-3763-3882;pass:END;sub:END;*/

Shader "Custom/huo1" {
    Properties {
        _node_2260 ("node_2260", 2D) = "white" {}
        _node_2980 ("node_2980", 2D) = "white" {}
        _node_2829 ("node_2829", 2D) = "white" {}
        _node_8292 ("node_8292", 2D) = "white" {}
        _node_3763 ("node_3763", 2D) = "white" {}
        _node_3882 ("node_3882", Color) = (0,0,0,1)
        [HideInInspector]_Cutoff ("Alpha cutoff", Range(0,1)) = 0.5
    }
    SubShader {
        Tags {
            "IgnoreProjector"="True"
            "Queue"="Transparent"
            "RenderType"="Transparent"
        }
        LOD 200
        Pass {
            Name "ForwardBase"
            Tags {
                "LightMode"="ForwardBase"
            }
            Blend SrcAlpha OneMinusSrcAlpha
            Cull Off
            ZWrite Off
            
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #define UNITY_PASS_FORWARDBASE
            #include "UnityCG.cginc"
            #pragma multi_compile_fwdbase
            #pragma exclude_renderers xbox360 ps3 flash d3d11_9x 
            #pragma target 3.0
            // Dithering function, to use with scene UVs (screen pixel coords)
            // 3x3 Bayer matrix, based on https://en.wikipedia.org/wiki/Ordered_dithering
            float BinaryDither3x3( float value, float2 sceneUVs ) {
                float3x3 mtx = float3x3(
                    float3( 3,  7,  4 )/10.0,
                    float3( 6,  1,  9 )/10.0,
                    float3( 2,  8,  5 )/10.0
                );
                float2 px = floor(_ScreenParams.xy * sceneUVs);
                int xSmp = fmod(px.x,3);
                int ySmp = fmod(px.y,3);
                float3 xVec = 1-saturate(abs(float3(0,1,2) - xSmp));
                float3 yVec = 1-saturate(abs(float3(0,1,2) - ySmp));
                float3 pxMult = float3( dot(mtx[0],yVec), dot(mtx[1],yVec), dot(mtx[2],yVec) );
                return round(value + dot(pxMult, xVec));
            }
            uniform float4 _TimeEditor;
            uniform sampler2D _node_2260; uniform float4 _node_2260_ST;
            uniform sampler2D _node_2980; uniform float4 _node_2980_ST;
            uniform sampler2D _node_2829; uniform float4 _node_2829_ST;
            uniform sampler2D _node_8292; uniform float4 _node_8292_ST;
            uniform sampler2D _node_3763; uniform float4 _node_3763_ST;
            uniform float4 _node_3882;
            struct VertexInput {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float2 texcoord0 : TEXCOORD0;
            };
            struct VertexOutput {
                float4 pos : SV_POSITION;
                float2 uv0 : TEXCOORD0;
                float4 posWorld : TEXCOORD1;
                float3 normalDir : TEXCOORD2;
                float4 screenPos : TEXCOORD3;
            };
            VertexOutput vert (VertexInput v) {
                VertexOutput o = (VertexOutput)0;
                o.uv0 = v.texcoord0;
                o.normalDir = mul(unity_ObjectToWorld, float4(v.normal,0)).xyz;
                o.posWorld = mul(unity_ObjectToWorld, v.vertex);
                o.pos = UnityObjectToClipPos(v.vertex);
                o.screenPos = o.pos;
                return o;
            }
            fixed4 frag(VertexOutput i) : COLOR {
                #if UNITY_UV_STARTS_AT_TOP
                    float grabSign = -_ProjectionParams.x;
                #else
                    float grabSign = _ProjectionParams.x;
                #endif
                i.normalDir = normalize(i.normalDir);
                i.screenPos = float4( i.screenPos.xy / i.screenPos.w, 0, 0 );
                i.screenPos.y *= _ProjectionParams.x;
                float2 sceneUVs = float2(1,grabSign)*i.screenPos.xy*0.5+0.5;
/////// Vectors:
                float3 viewDirection = normalize(_WorldSpaceCameraPos.xyz - i.posWorld.xyz);
                float3 normalDirection = i.normalDir;
                
                float nSign = sign( dot( viewDirection, i.normalDir ) ); // Reverse normal if this is a backface
                i.normalDir *= nSign;
                normalDirection *= nSign;
                
////// Lighting:
////// Emissive:
                float4 node_1226 = _Time + _TimeEditor;
                float2 node_6488 = ((float2(2,1)*i.uv0)+node_1226.g*float2(0,1));
                float4 _node_2980_var = tex2D(_node_2980,TRANSFORM_TEX(node_6488, _node_2980));
                float2 node_8500 = (i.uv0+node_1226.g*float2(0,0.7));
                float4 _node_2829_var = tex2D(_node_2829,TRANSFORM_TEX(node_8500, _node_2829));
                float2 node_841 = (i.uv0+(_node_2980_var.r*_node_2829_var.r));
                float4 _node_2260_var = tex2D(_node_2260,TRANSFORM_TEX(node_841, _node_2260));
                float3 emissive = ((2.0*(1.0 - pow(1.0-max(0,dot(normalDirection, viewDirection)),0.15)))*((1.0 - _node_2260_var.r)*_node_3882.rgb));
                float3 finalColor = emissive;
                float4 _node_3763_var = tex2D(_node_3763,TRANSFORM_TEX(i.uv0, _node_3763));
                float4 _node_8292_var = tex2D(_node_8292,TRANSFORM_TEX(i.uv0, _node_8292));
                return fixed4(finalColor,(_node_3763_var.r*(1.0 - (_node_8292_var.r*_node_2260_var.r))));
            }
            ENDCG
        }
    }
    FallBack "Diffuse"
    CustomEditor "ShaderForgeMaterialInspector"
}
