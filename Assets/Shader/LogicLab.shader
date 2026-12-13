Shader "ShaderCube/Logic"
{
  Properties
  {
    _Input("Input", Int) = 0
    _Buffer("BufferTexture", 2D) = "white" {}
  }
  SubShader
  {
    Tags
    {
      "RenderType"="Opaque"
    }
	Cull Off
	ZTest Off
	Lighting Off
	Blend One Zero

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

		int _Input;
		sampler2D _Buffer;
		float4 _Buffer_ST;

		v2f vert (appdata v)
		{
			v2f o;
			o.vertex = float4(0, 0, 0, 0);
			o.uv = float2(0, 0);
			float3 worldPos = mul(unity_ObjectToWorld, v.vertex);
			if (UNITY_MATRIX_P[3][3] == 1.0 && length(worldPos - _WorldSpaceCameraPos) < 0.2)
			{
				o.uv = TRANSFORM_TEX(v.uv, _Buffer);
				o.vertex = float4(o.uv.x * 2 - 1, 1 - o.uv.y * 2, 0, 1);
			}
			return o;
		}

		#include "Logic.hlsl"
		float4 frag(v2f IN) : SV_Target {
			return fragHLSL(_Buffer, IN.uv, _Input);
		}
		ENDCG
    }
  }
}
