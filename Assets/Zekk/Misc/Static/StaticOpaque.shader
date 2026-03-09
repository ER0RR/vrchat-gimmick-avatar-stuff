//Shader made by Zekk, come say hi at: discord.zekk.dev
//Or check out my gumroad at: shop.zekk.dev

// TOS:

// You may not sell this shader as a standalone product.

// You may not sell or distribute this shader as part of an sort of bundle or collection of shaders or unity assets unless otherwise specified in this TOS.

// You may transfer this shader between yourself and another individual freely. (Though it would be nice if you linked them the gumroad to download it themselves instead :)).

// You may include this shader on public and private avatars uploaded to vrchat.

// You may include this shader in free and paid avatar packages. 

Shader "Zekk/Misc/StaticOpaque"
{
    Properties
    {
        _MainTex ("Fallback Texture", 2D) = "white" {}
        [HDR] _Col1 ("Color 1", color) = (1,1,1,1)
        [HDR] _Col2 ("Color 2", color) = (1,1,1,1)
        _Static ("Static Density", range(0.0,1.0)) = .5
        [IntRange] _StencilRef ("Stencil Reference Value", Range(0, 255)) = 0
        [Enum(UnityEngine.Rendering.StencilOp)] _StencilPassOp ("Stencil Pass Op", Float) = 0
        [Enum(UnityEngine.Rendering.StencilOp)] _StencilFailOp ("Stencil Fail Op", Float) = 0
        [Enum(UnityEngine.Rendering.StencilOp)] _StencilZFailOp ("Stencil ZFail Op", Float) = 0
        [Enum(UnityEngine.Rendering.CompareFunction)] _StencilCompareFunction ("Stencil Compare Function", Float) = 8
    }
    SubShader
    {
        Tags { "RenderType"="Opaque"}
        LOD 100
        
        Stencil
        {
            Ref [_StencilRef]
            Comp [_StencilCompareFunction]
            Pass [_StencilPassOp]
            Fail [_StencilFailOp]
            ZFail [_StencilZFailOp]
        }

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            // make fog work
            #pragma multi_compile_fog

            #include "UnityCG.cginc"

            #define hash21(p) frac(sin(dot(p, float2(35.9898, 34.345))) * 39859.5453)

            struct appdata
            {
                UNITY_VERTEX_INPUT_INSTANCE_ID
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                UNITY_VERTEX_OUTPUT_STEREO
                float2 uv : TEXCOORD0;

                float4 vertex : SV_POSITION;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            float4 _Col1;
            float4 _Col2;

            float _Static;

            v2f vert (appdata v)
            {
                v2f o;
                UNITY_SETUP_INSTANCE_ID( v );
                UNITY_INITIALIZE_OUTPUT( v2f, o );
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO( o );

                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);

                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( i );
                _Static = (_Static*2)-1;
                fixed4 col = lerp(_Col1, _Col2, saturate(hash21(_Time.x * i.uv.y * i.uv.x )+_Static));
                return col;
            }
            ENDCG
            
        }
        
    }
    Fallback "Standard"
}
