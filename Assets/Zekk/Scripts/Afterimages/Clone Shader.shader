Shader "Zekk/AfterimageScript/Clone Shader"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        [HDR]_Col1 ("Color", color) = (1,0,1,.1)
        [HDR]_Col2 ("Outline Color", color) = (1,1,1,1)
        _OutlineWidth ("Outline Width", float) = .001 
        _InlineWidth ("Inline Width", float) = 0
        _CullDistance ("Cull Head Distance", float) = .5

        [HideInInspector] m_StencilPassOptions ("Stencil", Float) = 0
        [IntRange] _StencilRef ("Stencil Reference Value", Range(0, 255)) = 85
        [Enum(UnityEngine.Rendering.StencilOp)] _StencilPassOp ("Stencil Pass Op", Float) = 0
        [Enum(UnityEngine.Rendering.StencilOp)] _StencilFailOp ("Stencil Fail Op", Float) = 0
        [Enum(UnityEngine.Rendering.StencilOp)] _StencilZFailOp ("Stencil ZFail Op", Float) = 0
        [Enum(UnityEngine.Rendering.CompareFunction)] _StencilCompareFunction ("Stencil Compare Function", Float) = 6
    }
    SubShader
    {
        Tags { "RenderType"="Transparent" "Queue"="Transparent" }
        LOD 100

        Stencil
        {
            Ref [_StencilRef]
            Comp [_StencilCompareFunction]
            Pass [_StencilPassOp]
            Fail [_StencilFailOp]
            ZFail [_StencilZFailOp]
        } 
        
        //cull front
        //Depth Pass - Inspired by:
        //https://github.com/pema99/shader-knowledge/blob/main/tips-and-tricks.md#avoiding-draw-order-issues-with-transparent-shaders
        Pass
        {  
            ZWrite On
            ColorMask 0
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"

            float _InlineWidth;
            float _CullDistance;


            struct appdata
            {
                UNITY_VERTEX_INPUT_INSTANCE_ID
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 col : COLOR;
            };

            struct v2f
            {
                UNITY_VERTEX_OUTPUT_STEREO
                float4 vertex : SV_POSITION;
            };

            v2f vert (appdata v)
            {
                v2f o;
                UNITY_SETUP_INSTANCE_ID( v );
                UNITY_INITIALIZE_OUTPUT( v2f, o );
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO( o );
                
                o.vertex = UnityObjectToClipPos(v.vertex + v.normal * _InlineWidth);
                float cull = distance(mul(unity_ObjectToWorld, v.vertex), _WorldSpaceCameraPos);
                // if(cull < .1) {
                //     o.vertex = asfloat(-1); //NaN Moment
                // }
                if(cull < _CullDistance && (1-v.col.r)<1) {
                    o.vertex = asfloat(-1); //NaN Moment
                }

                return o;
            }
            fixed4 frag (v2f i) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( i );
                return 1;
            }
            ENDCG
        }

        blend srcalpha oneminussrcalpha
        zwrite off
        ztest lequal
        //cull front

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            // make fog work
            #pragma multi_compile_fog

            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
                float3 normal : NORMAL;
                float4 col : COLOR;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                UNITY_FOG_COORDS(1)
                float4 vertex : SV_POSITION;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            float4 _Col1;
            float _InlineWidth;
            float _CullDistance;

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex + v.normal * _InlineWidth);
                float cull = distance(mul(unity_ObjectToWorld, v.vertex), _WorldSpaceCameraPos);
                if(cull < _CullDistance && (1-v.col.r)<1) {
                    o.vertex = asfloat(-1); //NaN Moment
                }
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                UNITY_TRANSFER_FOG(o,o.vertex);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                // sample the texture
                fixed4 c = _Col1;//*((i.col.y*2)-2.2);//tex2D(_MainTex, i.uv);
                // apply fog
                return c;
            }
            ENDCG
        }

        cull front

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            // make fog work
            #pragma multi_compile_fog

            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 uv : TEXCOORD0;
                float4 col : COLOR;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                UNITY_FOG_COORDS(1)
                float4 vertex : SV_POSITION;
                float cull : TEXCOORD2;
                float4 col : COLOR;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            float4 _Col2;
            float _OutlineWidth;
            float _CullDistance;

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex + v.normal * _OutlineWidth);
                o.cull = distance(mul(unity_ObjectToWorld, v.vertex), _WorldSpaceCameraPos);
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                o.col = v.col;
                if(o.cull < _CullDistance && (1-v.col.r)<1) {
                    o.vertex = asfloat(-1); //NaN Moment
                }
                UNITY_TRANSFER_FOG(o,o.vertex);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                // sample the texture
                fixed4 c = _Col2;//tex2D(_MainTex, i.uv);
                // apply fog
                //UNITY_APPLY_FOG(i.fogCoord, col);
                return c.rgba;//float4(c.rgb, i.cull<1 ? c.a*(1-(i.col.r)) : c.a);//i.col.r;////float4(c.rgb, i.col.r);//(saturate(pow(i.cull*7, 5)));
            }
            ENDCG
        }
    }
}
