Shader "Imagine/ARShadowURP"
{
    Properties
    {
        _ShadowIntensity ("Intensity", Range (0, 1)) = 0.75
        [Toggle(_USE_SOFT_SHADOWS)]
        _UseSoftShadows ("Use Soft Shadows", Float) = 1
    }
 
    SubShader
    {
        PackageRequirements
        {
            "com.unity.render-pipelines.universal": "12.1.6"
        }

        Tags
        {
            "RenderPipeline"="UniversalPipeline"
            "Queue"="Geometry+10" "IgnoreProjector"="True" "RenderType"="Transparent"

        }
 
        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }
 
            Blend SrcAlpha OneMinusSrcAlpha
            Cull Back
            ZTest LEqual
   
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
 
  
 
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _SHADOWS_SOFT _MAIN_LIGHT_SHADOWS_SCREEN
            
            #pragma multi_compile_fog

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
 
            CBUFFER_START(UnityPerMaterial)
            float _ShadowIntensity;
            float _UseSoftShadows;
            CBUFFER_END
 
            struct Attributes
            {
                float4 positionOS : POSITION;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };
 
            struct Varyings
            {
                float4 positionCS               : SV_POSITION;
                float3 positionWS               : TEXCOORD0;
                float fogCoord                  : TEXCOORD1;
                UNITY_VERTEX_INPUT_INSTANCE_ID
                UNITY_VERTEX_OUTPUT_STEREO
            };
 
            Varyings vert (Attributes input)
            {
                Varyings output = (Varyings)0;
 
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_TRANSFER_INSTANCE_ID(input, output);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);
 
                VertexPositionInputs vertexInput = GetVertexPositionInputs(input.positionOS.xyz);
                output.positionCS = vertexInput.positionCS;
                output.positionWS = vertexInput.positionWS;
                output.fogCoord = ComputeFogFactor(vertexInput.positionCS.z);
 
                return output;
            }
 
            half4 frag (Varyings input) : SV_Target
            {
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);
 
                half4 color = half4(1,1,1,1);
 
                VertexPositionInputs vertexInput = (VertexPositionInputs)0;
                vertexInput.positionWS = input.positionWS;
 
                float4 shadowCoord = GetShadowCoord(vertexInput);

                half shadowAttenutation = 0.0;
                if (_UseSoftShadows > 0.5)
                {
                    // PCF-like sampling using small offsets in shadow UV space
                    float2 baseUV = shadowCoord.xy;
                    float depth = shadowCoord.z;

                    float2 offset = float2(0.0015, 0.0015); // tweak softness here

                    shadowAttenutation += SAMPLE_TEXTURE2D_SHADOW(_MainLightShadowmapTexture, sampler_MainLightShadowmapTexture, float3(baseUV + offset * float2(-1,-1), depth));
                    shadowAttenutation += SAMPLE_TEXTURE2D_SHADOW(_MainLightShadowmapTexture, sampler_MainLightShadowmapTexture, float3(baseUV + offset * float2( 0,-1), depth));
                    shadowAttenutation += SAMPLE_TEXTURE2D_SHADOW(_MainLightShadowmapTexture, sampler_MainLightShadowmapTexture, float3(baseUV + offset * float2( 1,-1), depth));

                    shadowAttenutation += SAMPLE_TEXTURE2D_SHADOW(_MainLightShadowmapTexture, sampler_MainLightShadowmapTexture, float3(baseUV + offset * float2(-1, 0), depth));
                    shadowAttenutation += SAMPLE_TEXTURE2D_SHADOW(_MainLightShadowmapTexture, sampler_MainLightShadowmapTexture, float3(baseUV, depth));
                    shadowAttenutation += SAMPLE_TEXTURE2D_SHADOW(_MainLightShadowmapTexture, sampler_MainLightShadowmapTexture, float3(baseUV + offset * float2( 1, 0), depth));

                    shadowAttenutation += SAMPLE_TEXTURE2D_SHADOW(_MainLightShadowmapTexture, sampler_MainLightShadowmapTexture, float3(baseUV + offset * float2(-1, 1), depth));
                    shadowAttenutation += SAMPLE_TEXTURE2D_SHADOW(_MainLightShadowmapTexture, sampler_MainLightShadowmapTexture, float3(baseUV + offset * float2( 0, 1), depth));
                    shadowAttenutation += SAMPLE_TEXTURE2D_SHADOW(_MainLightShadowmapTexture, sampler_MainLightShadowmapTexture, float3(baseUV + offset * float2( 1, 1), depth));

                    shadowAttenutation /= 9.0;
                }
                else{
                    shadowAttenutation = MainLightRealtimeShadow(shadowCoord);
                }


                return half4(0,0,0, (1-shadowAttenutation) * _ShadowIntensity);
            }
 
            ENDHLSL
        }
    }
}