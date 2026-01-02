Shader "Fullscreen/Example"
{
    Properties
    {
       _influence ("influence", Float) = 1
    }
    SubShader
    {
         Tags { "RenderType"="Opaque" "RenderPipeline" = "UniversalPipeline"}
       ZWrite Off Cull Off
        Pass
        {
            Name "FullscreenExample"
          
            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.core/Runtime/Utilities/Blit.hlsl"

             float _influence;

            float4 Frag(Varyings input) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);
                float2 uv = UnityStereoTransformScreenSpaceTex(input.texcoord);
                half4 color = SAMPLE_TEXTURE2D_X(_BlitTexture, sampler_PointClamp, uv);
                
                //Simple color invert. Replace with your own logic.
                float gray = dot(color.rgb, float3(0.299, 0.587, 0.114));
                color = lerp(color, gray, _influence);
                return color;
            }
            ENDHLSL
        }
    }
}