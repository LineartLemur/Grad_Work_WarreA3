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
                half4 invert = 1 - color.rgba;
                color = lerp(color, invert, _influence);
                return color;
            }
            ENDHLSL
        }
    }
}