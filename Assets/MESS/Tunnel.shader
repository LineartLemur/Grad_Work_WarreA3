Shader "Hidden/Protean/CloudsAdvanced"
{
    Properties
    {
        _RaySteps("Ray Steps", Range(30,130)) = 80
        _WobbleSpeed("Wobble Speed", Float) = 0.2
        _CoreBrightness("Core Brightness", Float) = 1.0
        _CloudDensity("Cloud Density", Range(0.1,0.6)) = 0.35

        _BaseColor("Base Cloud Color", Color) = (0.7, 0.8, 1.0, 1)
        _HighlightColor("Highlight Color", Color) = (1.0, 0.95, 0.9, 1)
        _FogColor("Fog Color", Color) = (0.05, 0.07, 0.08, 1)
        _BackgroundColor("Background Color", Color) = (0.02, 0.03, 0.05, 1)

        _Brightness("Brightness", Range(0,3)) = 1.0
        _Contrast("Contrast", Range(0,3)) = 1.0

        _NoiseScale("Noise Scale", Float) = 0.8
        _JitterAmount("Jitter Amount", Range(0,2)) = 0.8

        _WarpAmount("Warp Amount", Float) = 0.2
        _WarpFrequency("Warp Frequency", Float) = 1.0
        _WarpIterations("Warp Iterations", Float) = 4.0
        _NoiseTimeSpeed("Noise Time Speed", Float) = 0.5

    }
    SubShader
    {
        Tags { "RenderType"="Opaque" "Queue"="Geometry" }
        Cull Off ZWrite On ZTest LEqual

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"

            float _RaySteps;
            float _WobbleSpeed;
            float _CoreBrightness;
            float _CloudDensity;
            float4 _BaseColor;
            float4 _HighlightColor;
            float4 _FogColor;
            float4 _BackgroundColor;
            float _Brightness;
            float _Contrast;
            float _NoiseScale;
            float _JitterAmount;
            
            float _WarpAmount;
            float _WarpFrequency;
            float _NoiseTimeSpeed;
            float _WarpIterations;

            struct appdata { float4 vertex : POSITION; float2 uv : TEXCOORD0; };
            struct v2f { float4 pos : SV_POSITION; float2 uv : TEXCOORD0; };

            v2f vert(appdata v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                return o;
            }

            float hash21(float2 p)
            {
                return frac(sin(dot(p, float2(12.9898,78.233))) * 43758.5453);
            }

            fixed4 frag(v2f i) : SV_Target
            {
                float2 screenPos = i.uv * _ScreenParams.xy;
                float2 viewSize = _ScreenParams.xy;
                float time = _Time.y;

                float2 uv = screenPos / viewSize;
                float2 p = (screenPos - 0.5 * viewSize) / viewSize.y;

                float3 ro = float3(0,0,time*3.0);
                float3 target = normalize(float3(0,0,time*3.0+3.5) - ro);
                float3 up = float3(0,1,0);
                float3 right = normalize(cross(target, up));
                up = normalize(cross(right, target));
                float3 rd = normalize((p.x*right + p.y*up) - target);

                float a_rot = sin(time*_WobbleSpeed)*0.05;
                float2x2 Rr = float2x2(cos(a_rot),-sin(a_rot),sin(a_rot),cos(a_rot));
                rd.xy = mul(Rr, rd.xy);

                float4 acc = float4(_BackgroundColor.rgb, 1);
                acc.rgb = 0;
                acc.a = 0;

                float t = 1.4;
                float fogT = 0.0;
                int STEPS = (int)_RaySteps;

                // --- Adjustable jitter ---
                float seed = hash21(screenPos);
                float jitter = (seed - 0.5) * (_JitterAmount / max(1.0, _RaySteps));
                t += jitter;

                for(int i=0; i<STEPS; i++)
                {
                    if(acc.a>0.995) break;
                    float3 pos = ro + rd*t;

                    float3 p2 = pos;
                    float2 disp_val = float2(sin(pos.z*0.22), cos(pos.z*0.175))*_NoiseScale;
                    p2.xy -= disp_val;

                    float a = sin(pos.z + time)*0.06 + time*0.06;
                    float2x2 R = float2x2(cos(a),-sin(a),sin(a),cos(a));
                    p2.xy = mul(R, p2.xy);

                    float cl = dot(p2.xy, p2.xy);
                    float3 warpPos = pos*0.62;
                    float zf = 1.0;
                    float trk = 1.0;
                    float d = 0.0;

                    float3x3 M3 = float3x3(
                        float3(0.64,1.08,-1.39),
                        float3(-1.69,0.63,-0.29),
                        float3(0.31,1.34,1.19)
                    );

                    for(int j=0;j<_WarpIterations;j++)
                    {
                        float3 s_vec = sin(warpPos.zxy * _WarpFrequency * trk + time * _NoiseTimeSpeed * trk);
warpPos += s_vec * _WarpAmount;
                        float3 cvec = cos(warpPos);
                        float3 svec = sin(warpPos);
                        d += abs(dot(cvec,svec))*zf;
                        zf *= 0.6;
                        trk *= 1.3;
                        warpPos = mul(M3, warpPos);
                    }

                    d = abs(d) - 2.45;
                    float2 mapResult = float2(d + cl*0.18 + 0.25, cl);
                    float radialFalloff = exp(-mapResult.y * 0.55) * 0.9 + 0.1;
                    float den = smoothstep(0.0, 1.0, saturate(mapResult.x - 0.28)) * radialFalloff * _CloudDensity;
                    float dn = saturate(mapResult.x + 2.0);

                    float4 col = float4(0,0,0,0);
                    float mask = smoothstep(0.52, 0.78, mapResult.x);
                    if(mask > 0.001)
                    {
                        float3 base = sin(float3(5.0,0.4,0.2) + mapResult.y*0.11 + sin(pos.z*0.38)*0.5 + 1.8)*0.5 + 0.5;
                        base = lerp(_BaseColor.rgb * 0.8, _HighlightColor.rgb, base.r);
                        float denMult = den*den*1.5;
                        col.rgb = base * denMult * mask;
                        col.a   = 0.06 * mask;
                    }

                    float fogC = exp(t*0.1-2.0);
                    col += float4(_FogColor.rgb, 1.0)*saturate(fogC-fogT)*0.04;
                    fogT = fogC;

                    acc.rgb += col.rgb*(1.0 - acc.a);
                    acc.a += col.a*(1.0 - acc.a);
                    t += clamp(0.42 - dn*dn*0.035, 0.07, 0.18);
                }

                float centerRad = 0.06;
                float2 centerUV = p;
                float centerMask = exp(-dot(centerUV, centerUV)/centerRad);
                float3 coreCol = _CoreBrightness * centerMask * _HighlightColor.rgb;

                float3 col_out = saturate(acc.rgb + coreCol);
                float vign = pow(16.0*uv.x*uv.y*(1.0-uv.x)*(1.0-uv.y),0.12)*0.7 + 0.3;
                col_out *= vign;

                col_out = (col_out - 0.5) * _Contrast + 0.5;
                col_out *= _Brightness;

                float ditherSeed = hash21(screenPos);
                col_out += (ditherSeed - 0.5) * (1.0/255.0);

                return float4(col_out,1.0);
            }
            ENDCG
        }
    }
}
