Shader "UI/UIBlur"
{
    Properties
    {
        _MainTex("Texture", 2D) = "white" {}
        _BlurSize("Blur Size", Range(0, 4)) = 1
        _Iterations("Samples", Range(1, 8)) = 3
        _Tint("Tint", Color) = (1,1,1,1)
    }

    SubShader
    {
        Tags { "Queue"="Transparent" "IgnoreProjector"="True" "RenderType"="Transparent" "CanvasModulateColor"="True" }
        Cull Off ZWrite Off Blend SrcAlpha OneMinusSrcAlpha

        Pass
        {
            Name "UIBlurOptimized"
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);
            float4 _MainTex_TexelSize;
            float _BlurSize;
            float _Iterations;
            float4 _Tint;

            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            Varyings vert(Attributes v)
            {
                Varyings o;
                o.positionCS = TransformObjectToHClip(v.positionOS);
                o.uv = v.uv;
                return o;
            }

            half4 frag(Varyings i) : SV_Target
            {
                float2 ts = _MainTex_TexelSize.xy * _BlurSize;
                int n = min((int)_Iterations, 8); // clamp iterations for safety
                half4 col = 0;

                // Separable approximation in a single pass
                // Horizontal + vertical samples combined
                int count = 0;
                for (int offset = -n; offset <= n; offset++)
                {
                    float2 offH = float2(offset * ts.x, 0);
                    float2 offV = float2(0, offset * ts.y);
                    col += SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, i.uv + offH);
                    col += SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, i.uv + offV);
                    count += 2;
                }

                col /= count;
                col *= _Tint;
                return col;
            }
            ENDHLSL
        }
    }
}
