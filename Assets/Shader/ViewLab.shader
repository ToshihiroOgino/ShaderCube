Shader "ShaderCube/View"
{
  Properties
  {
    _Buffer("BufferTexture", 2D) = "white" {}
    _Face("Face", Int) = 0
  }
  SubShader
  {
    Tags
    {
      "RenderType"="Opaque"
    }
    LOD 100

    Pass
    {
		CGPROGRAM
		#include "UnityCG.cginc"
		#pragma vertex vert
		#pragma fragment frag

		struct appdata
		{
			float4 vertex : POSITION;
			float2 uv : TEXCOORD0;
		};
		struct v2f {
			float2 uv : TEXCOORD0;
			float4 vertex : SV_POSITION;
		};

		int _Face;
		sampler2D _Buffer;
		float4 _Buffer_ST;

		v2f vert (appdata v)
		{
			v2f o;
			o.vertex = UnityObjectToClipPos(v.vertex);
			o.uv = TRANSFORM_TEX(v.uv, _Buffer);
			return o;
		}

		#include "View.hlsl"
		float4 frag(v2f IN) : SV_Target
		{
			return fragHLSL(_Buffer, IN.uv, _Face);
		}
	  ENDCG
	}
  }
}
