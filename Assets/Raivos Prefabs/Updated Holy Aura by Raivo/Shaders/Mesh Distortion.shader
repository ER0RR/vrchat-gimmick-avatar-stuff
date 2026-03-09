Shader "Raivo/Mesh/Distortion" {
    Properties {
        _Noise01 ("Noise 01", 2D) = "white" {}
        _FresnelExp1 ("Fresnel Exp 1", Range(0, 4)) = 1
        _Noise01Add ("Noise 01 Add", Float ) = 0.5
        _DistortionAmount ("Distortion Amount", Range(-1, 1)) = 0.1
        [MaterialToggle] _DepthBlendOn ("Depth Blend On", Float ) = 1
        _DepthBlend ("Depth Blend", Float ) = 0.25
        [HideInInspector]_Cutoff ("Alpha cutoff", Range(0,1)) = 0.5
    }
    SubShader {
        Tags {
            "IgnoreProjector"="True"
            "Queue"="Transparent"
            "RenderType"="Transparent"
        }
        GrabPass{ }
        Pass {
            Name "FORWARD"
            Tags {
                "LightMode"="ForwardBase"
            }
            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite Off
            
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #ifndef UNITY_PASS_FORWARDBASE
            #define UNITY_PASS_FORWARDBASE
            #endif //UNITY_PASS_FORWARDBASE
            #include "UnityCG.cginc"
            #pragma multi_compile_fwdbase
            #pragma multi_compile_fog
            #pragma only_renderers d3d9 d3d11 glcore gles gles3 metal d3d11_9x xboxone ps4 psp2 n3ds wiiu 
            #pragma target 3.0
            uniform sampler2D _GrabTexture;
            uniform sampler2D _CameraDepthTexture;
            uniform sampler2D _Noise01; uniform float4 _Noise01_ST;
            uniform float _FresnelExp1;
            uniform float _Noise01Add;
            uniform float _DistortionAmount;
            uniform float _DepthBlend;
            uniform fixed _DepthBlendOn;
            struct VertexInput {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float2 texcoord0 : TEXCOORD0;
                float4 vertexColor : COLOR;
            };
            struct VertexOutput {
                float4 pos : SV_POSITION;
                float2 uv0 : TEXCOORD0;
                float4 posWorld : TEXCOORD1;
                float3 normalDir : TEXCOORD2;
                float4 vertexColor : COLOR;
                float4 projPos : TEXCOORD3;
                UNITY_FOG_COORDS(4)
            };
            VertexOutput vert (VertexInput v) {
                VertexOutput o = (VertexOutput)0;
                o.uv0 = v.texcoord0;
                o.vertexColor = v.vertexColor;
                o.normalDir = UnityObjectToWorldNormal(v.normal);
                o.posWorld = mul(unity_ObjectToWorld, v.vertex);
                o.pos = UnityObjectToClipPos( v.vertex );
                UNITY_TRANSFER_FOG(o,o.pos);
                o.projPos = ComputeScreenPos (o.pos);
                COMPUTE_EYEDEPTH(o.projPos.z);
                return o;
            }
            float4 frag(VertexOutput i) : COLOR {
                i.normalDir = normalize(i.normalDir);
                float3 viewDirection = normalize(_WorldSpaceCameraPos.xyz - i.posWorld.xyz);
                float3 normalDirection = i.normalDir;
                float sceneZ = max(0,LinearEyeDepth (UNITY_SAMPLE_DEPTH(tex2Dproj(_CameraDepthTexture, UNITY_PROJ_COORD(i.projPos)))) - _ProjectionParams.g);
                float partZ = max(0,i.projPos.z - _ProjectionParams.g);
                float2 sceneUVs = (i.projPos.xy / i.projPos.w);
                float4 sceneColor = tex2D(_GrabTexture, sceneUVs);
////// Lighting:
////// Emissive:
                float4 _Noise01_var = tex2D(_Noise01,TRANSFORM_TEX(i.uv0, _Noise01));
                float node_8963 = pow(1.0-max(0,dot(normalDirection, viewDirection)),_FresnelExp1);
                float3 emissive = tex2D( _GrabTexture, (sceneUVs.rg+(saturate((_Noise01Add+_Noise01_var.r))*((1.0 - node_8963)*node_8963*lerp( 1.0, saturate((sceneZ-partZ)/_DepthBlend), _DepthBlendOn ))*_DistortionAmount*i.vertexColor.a*normalize((mul( UNITY_MATRIX_V, float4(i.normalDir,0) ).xyz.rgb-mul( UNITY_MATRIX_V, float4(viewDirection,0) ).xyz.rgb).rg)))).rgb;
                float3 finalColor = emissive;
                fixed4 finalRGBA = fixed4(finalColor,1.0);
                UNITY_APPLY_FOG(i.fogCoord, finalRGBA);
                return finalRGBA;
            }
            ENDCG
        }
    }
    CustomEditor "ShaderForgeMaterialInspector"
}
