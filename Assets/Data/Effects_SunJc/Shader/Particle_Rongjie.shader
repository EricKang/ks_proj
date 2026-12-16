// Upgrade NOTE: replaced 'mul(UNITY_MATRIX_MVP,*)' with 'UnityObjectToClipPos(*)'

// Shader created with Shader Forge v1.30 
// Shader Forge (c) Neat Corporation / Joachim Holmer - http://www.acegikmo.com/shaderforge/
// Note: Manually altering this data may prevent you from opening it in Shader Forge
/*SF_DATA;ver:1.30;sub:START;pass:START;ps:flbk:,iptp:0,cusa:False,bamd:0,lico:1,lgpr:1,limd:0,spmd:1,trmd:0,grmd:0,uamb:True,mssp:True,bkdf:False,hqlp:False,rprd:False,enco:False,rmgx:True,rpth:0,vtps:0,hqsc:True,nrmq:1,nrsp:0,vomd:0,spxs:False,tesm:0,olmd:1,culm:2,bsrc:3,bdst:7,dpts:2,wrdp:False,dith:0,rfrpo:True,rfrpn:Refraction,coma:15,ufog:True,aust:False,igpj:True,qofs:0,qpre:3,rntp:2,fgom:False,fgoc:False,fgod:False,fgor:False,fgmd:0,fgcr:0,fgcg:0,fgcb:0,fgca:1,fgde:0.01,fgrn:0,fgrf:300,stcl:False,stva:128,stmr:255,stmw:255,stcp:6,stps:0,stfa:0,stfz:0,ofsf:0,ofsu:0,f2p0:False,fnsp:True,fnfb:True;n:type:ShaderForge.SFN_Final,id:4795,x:32877,y:32685,varname:node_4795,prsc:2|emission-1357-OUT,alpha-2476-OUT,clip-788-OUT;n:type:ShaderForge.SFN_Tex2d,id:6074,x:31785,y:32635,ptovrint:False,ptlb:MainTex,ptin:_MainTex,varname:_MainTex,prsc:2,glob:False,taghide:False,taghdr:False,tagprd:False,tagnsco:False,tagnrm:False,ntxv:0,isnm:False;n:type:ShaderForge.SFN_Multiply,id:2393,x:32045,y:32750,varname:node_2393,prsc:2|A-6074-RGB,B-2053-RGB,C-797-RGB,D-9248-OUT;n:type:ShaderForge.SFN_VertexColor,id:2053,x:31785,y:32806,varname:node_2053,prsc:2;n:type:ShaderForge.SFN_Color,id:797,x:31785,y:32964,ptovrint:True,ptlb:Color,ptin:_TintColor,varname:_TintColor,prsc:2,glob:False,taghide:False,taghdr:False,tagprd:False,tagnsco:False,tagnrm:False,c1:0.5,c2:0.5,c3:0.5,c4:1;n:type:ShaderForge.SFN_Vector1,id:9248,x:31785,y:33115,varname:node_9248,prsc:2,v1:2;n:type:ShaderForge.SFN_Multiply,id:798,x:32045,y:32957,varname:node_798,prsc:2|A-6074-A,B-2053-A;n:type:ShaderForge.SFN_Tex2d,id:9920,x:31601,y:33235,ptovrint:False,ptlb:Mask,ptin:_Mask,varname:node_9920,prsc:2,glob:False,taghide:False,taghdr:False,tagprd:False,tagnsco:False,tagnrm:False,ntxv:0,isnm:False;n:type:ShaderForge.SFN_Desaturate,id:6111,x:31888,y:33256,varname:node_6111,prsc:2|COL-9920-RGB;n:type:ShaderForge.SFN_Multiply,id:8192,x:32154,y:33272,varname:node_8192,prsc:2|A-6111-OUT,B-9920-A;n:type:ShaderForge.SFN_Step,id:788,x:32361,y:33046,varname:node_788,prsc:2|A-4219-OUT,B-798-OUT;n:type:ShaderForge.SFN_Slider,id:4219,x:32334,y:32893,ptovrint:False,ptlb:Threshold,ptin:_Threshold,varname:node_4219,prsc:2,glob:False,taghide:False,taghdr:False,tagprd:False,tagnsco:False,tagnrm:False,min:0,cur:0.2,max:1;n:type:ShaderForge.SFN_SwitchProperty,id:268,x:32520,y:32646,ptovrint:False,ptlb:Smooth,ptin:_Smooth,varname:node_268,prsc:2,glob:False,taghide:False,taghdr:False,tagprd:False,tagnsco:False,tagnrm:False,on:False|A-8982-OUT,B-798-OUT;n:type:ShaderForge.SFN_FaceSign,id:3169,x:32027,y:32178,varname:node_3169,prsc:2,fstp:0;n:type:ShaderForge.SFN_Vector1,id:8982,x:32188,y:32588,varname:node_8982,prsc:2,v1:1;n:type:ShaderForge.SFN_RemapRangeAdvanced,id:1588,x:32505,y:32326,varname:node_1588,prsc:2|IN-1132-OUT,IMIN-7745-OUT,IMAX-3225-OUT,OMIN-3953-OUT,OMAX-3225-OUT;n:type:ShaderForge.SFN_Vector1,id:7745,x:32188,y:32369,varname:node_7745,prsc:2,v1:0;n:type:ShaderForge.SFN_Vector1,id:3225,x:32289,y:32513,varname:node_3225,prsc:2,v1:1;n:type:ShaderForge.SFN_Slider,id:3953,x:31937,y:32455,ptovrint:False,ptlb:Brightness,ptin:_Brightness,varname:node_3953,prsc:2,glob:False,taghide:False,taghdr:False,tagprd:False,tagnsco:False,tagnrm:False,min:0,cur:0,max:1;n:type:ShaderForge.SFN_Multiply,id:1357,x:32612,y:32497,varname:node_1357,prsc:2|A-1588-OUT,B-2393-OUT;n:type:ShaderForge.SFN_OneMinus,id:1132,x:32257,y:32167,varname:node_1132,prsc:2|IN-3169-VFACE;n:type:ShaderForge.SFN_Multiply,id:2476,x:32625,y:33139,varname:node_2476,prsc:2|A-268-OUT,B-797-A;proporder:6074-797-9920-4219-268-3953;pass:END;sub:END;*/

Shader "Shader Forge/Particle_Rongjie" {
    Properties {
        _MainTex ("MainTex", 2D) = "white" {}
        _TintColor ("Color", Color) = (0.5,0.5,0.5,1)
        _Mask ("Mask", 2D) = "white" {}
        _Threshold ("Threshold", Range(0, 1)) = 0.2
        [MaterialToggle] _Smooth ("Smooth", Float ) = 1
        _Brightness ("Brightness", Range(0, 1)) = 0
        [HideInInspector]_Cutoff ("Alpha cutoff", Range(0,1)) = 0.5
    }
    SubShader {
        Tags {
            "IgnoreProjector"="True"
            "Queue"="Transparent"
            "RenderType"="Transparent"
        }
        Pass {
            Name "FORWARD"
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
            #pragma multi_compile_fog
            #pragma exclude_renderers gles3 metal d3d11_9x xbox360 xboxone ps3 ps4 psp2 
            #pragma target 3.0
            uniform sampler2D _MainTex; uniform float4 _MainTex_ST;
            uniform float4 _TintColor;
            uniform float _Threshold;
            uniform fixed _Smooth;
            uniform float _Brightness;
            struct VertexInput {
                float4 vertex : POSITION;
                float2 texcoord0 : TEXCOORD0;
                float4 vertexColor : COLOR;
            };
            struct VertexOutput {
                float4 pos : SV_POSITION;
                float2 uv0 : TEXCOORD0;
                float4 vertexColor : COLOR;
                UNITY_FOG_COORDS(1)
            };
            VertexOutput vert (VertexInput v) {
                VertexOutput o = (VertexOutput)0;
                o.uv0 = v.texcoord0;
                o.vertexColor = v.vertexColor;
                o.pos = UnityObjectToClipPos(v.vertex );
                UNITY_TRANSFER_FOG(o,o.pos);
                return o;
            }
            float4 frag(VertexOutput i, float facing : VFACE) : COLOR {
                float isFrontFace = ( facing >= 0 ? 1 : 0 );
                float faceSign = ( facing >= 0 ? 1 : -1 );
                float4 _MainTex_var = tex2D(_MainTex,TRANSFORM_TEX(i.uv0, _MainTex));
                float node_798 = (_MainTex_var.a*i.vertexColor.a);
                clip(step(_Threshold,node_798) - 0.5);
////// Lighting:
////// Emissive:
                float node_7745 = 0.0;
                float node_3225 = 1.0;
                float3 emissive = ((_Brightness + ( ((1.0 - isFrontFace) - node_7745) * (node_3225 - _Brightness) ) / (node_3225 - node_7745))*(_MainTex_var.rgb*i.vertexColor.rgb*_TintColor.rgb*2.0));
                float3 finalColor = emissive;
                fixed4 finalRGBA = fixed4(finalColor,(lerp( 1.0, node_798, _Smooth )*_TintColor.a));
                UNITY_APPLY_FOG(i.fogCoord, finalRGBA);
                return finalRGBA;
            }
            ENDCG
        }
    }
    CustomEditor "ShaderForgeMaterialInspector"
}
