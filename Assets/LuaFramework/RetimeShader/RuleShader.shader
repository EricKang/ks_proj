// Upgrade NOTE: replaced 'mul(UNITY_MATRIX_MVP,*)' with 'UnityObjectToClipPos(*)'

Shader "Custom/RuleShader" {
	Properties {
		_MainTex ("Albedo (RGB)", 2D) = "white" {}//原图		
		_Mask ("Culling Mask", 2D) = "white" {}//遮罩
 		
 		_ColorChange ("Color Change", Range (0,1)) = 0 //改变遮罩的动态数据 		
 		_AlphaValue ("Alpha Value", Range (0,1)) = 0 //当为1的时候改变透明度

 
	}
	SubShader {
		LOD 200
		Tags {  "Queue" = "Transparent" 
				"IgnoreProjector" = "True" 
				"RenderType" = "Transparent" 
		}
	   
	    Cull Off
	    Lighting Off
	    ZWrite Off
	    Fog { Mode Off }
	    Offset -1, -1
	    ColorMask RGB
	    AlphaTest Greater .01
	    Blend SrcAlpha OneMinusSrcAlpha
	    ColorMaterial AmbientAndDiffuse
	
		Pass
		{
		
		   CGPROGRAM
		   #pragma vertex vert
		   #pragma fragment frag
		   #include "UnityCG.cginc"
		   
		   sampler2D _Mask;
		   sampler2D _MainTex;
		   
		   float _ColorChange;
		   float _AlphaValue;

		   struct appdata_t
		   {
			    float4 vertex : POSITION;
			    half4 color : COLOR;
			    float2 texcoord : TEXCOORD0;
		   };
		   struct v2f
		   {
			    float4 vertex : POSITION;
			    half4 color : COLOR;
			    float2 texcoord : TEXCOORD0;
		   };
		   v2f vert (appdata_t v)
		   {
			    v2f o;
			    o.vertex = UnityObjectToClipPos(v.vertex);
			    o.color = v.color;
			    o.texcoord = v.texcoord;
			    return o;
		   }
		   half4 frag (v2f IN) : COLOR
		   {
			    // Sample the texture
			    half4 col = tex2D(_MainTex, IN.texcoord) * IN.color;
	            fixed ca = tex2D(_Mask, IN.texcoord).r;
			    
		    	if(ca.r<_ColorChange)
			    {
			    	col.a=ca.r;
			    }
			    
		    	col.a-=_AlphaValue;
		    	if(col.a<0)
		    	{
		    		col.a=0;
		    	}
			    
			    return col;
		   }
		   
		   ENDCG
		   

		} 
	} 
		
  
}
