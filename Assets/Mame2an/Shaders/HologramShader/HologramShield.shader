Shader "VRChat/Shield/HologramShield"
{
    Properties
    {
        _MainColor ("Hologram Color", Color) = (0.2, 0.8, 1.0, 0.8)
        _SecondaryColor ("Grid Color", Color) = (0.1, 0.6, 1.0, 1.0)
        _CoreColor ("Core Color", Color) = (0.8, 1.0, 1.0, 1.0)
        _GridScale ("Grid Scale", Range(1.0, 50.0)) = 20.0
        _GridWidth ("Grid Width", Range(0.01, 0.5)) = 0.1
        _FresnelPower ("Fresnel Power", Range(0.1, 5.0)) = 2.0
        _FresnelIntensity ("Fresnel Intensity", Range(0.0, 5.0)) = 2.0
        _ScanlineSpeed ("Scanline Speed", Range(0.1, 10.0)) = 3.0
        _ScanlineFreq ("Scanline Frequency", Range(1.0, 20.0)) = 8.0
        _FlickerSpeed ("Flicker Speed", Range(0.1, 20.0)) = 12.0
        _FlickerAmount ("Flicker Amount", Range(0.0, 1.0)) = 0.3
        _EmissionStrength ("Emission Strength", Range(0.0, 10.0)) = 3.0
        _Transparency ("Transparency", Range(0.0, 1.0)) = 0.7
        _PulseSpeed ("Pulse Speed", Range(0.1, 8.0)) = 2.0
    }
    
    SubShader
    {
        Tags 
        { 
            "RenderType"="Transparent" 
            "Queue"="Transparent"
            "IgnoreProjector"="True"
        }
        
        LOD 200
        Blend SrcAlpha One
        ZWrite Off
        Cull Back
        
        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_fog
            
            #include "UnityCG.cginc"
            
            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float2 uv : TEXCOORD0;
            };
            
            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
                float3 worldPos : TEXCOORD1;
                float3 worldNormal : TEXCOORD2;
                float3 viewDir : TEXCOORD3;
                UNITY_FOG_COORDS(4)
            };
            
            fixed4 _MainColor;
            fixed4 _SecondaryColor;
            fixed4 _CoreColor;
            float _GridScale;
            float _GridWidth;
            float _FresnelPower;
            float _FresnelIntensity;
            float _ScanlineSpeed;
            float _ScanlineFreq;
            float _FlickerSpeed;
            float _FlickerAmount;
            float _EmissionStrength;
            float _Transparency;
            float _PulseSpeed;
            
            // Simple grid function
            float grid(float2 uv, float scale, float width)
            {
                uv *= scale;
                float2 c = abs(frac(uv - 0.5) - 0.5);
                c = c / fwidth(uv) / width;
                return saturate(min(c.x, c.y));
            }
            
            // Simple noise
            float noise(float2 p)
            {
                return frac(sin(dot(p, float2(127.1, 311.7))) * 43758.5453123);
            }
            
            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                o.worldPos = mul(unity_ObjectToWorld, v.vertex).xyz;
                o.worldNormal = UnityObjectToWorldNormal(v.normal);
                o.viewDir = normalize(WorldSpaceViewDir(v.vertex));
                
                UNITY_TRANSFER_FOG(o, o.vertex);
                return o;
            }
            
            fixed4 frag (v2f i) : SV_Target
            {
                float time = _Time.y;
                
                // Fresnel effect for edges (reduced white glow)
                float fresnel = 1.0 - saturate(dot(normalize(i.viewDir), normalize(i.worldNormal)));
                fresnel = pow(fresnel, _FresnelPower) * _FresnelIntensity;
                
                // Much sharper grid pattern
                float gridPattern = 1.0 - grid(i.uv, _GridScale, _GridWidth);
                gridPattern = pow(gridPattern, 0.3); // Make lines much sharper
                
                // Sharper scanlines
                float scanline = sin(i.uv.y * _ScanlineFreq * 6.28318 + time * _ScanlineSpeed);
                scanline = pow((scanline + 1.0) * 0.5, 3.0); // Much sharper contrast
                
                // Flicker effect
                float flicker = sin(time * _FlickerSpeed) * _FlickerAmount + (1.0 - _FlickerAmount);
                flicker = saturate(flicker);
                
                // Pulse effect
                float pulse = sin(time * _PulseSpeed) * 0.2 + 0.8;
                
                // Create sharp line definition
                float sharpLines = max(gridPattern, scanline * 0.6);
                sharpLines = pow(sharpLines, 0.5); // Enhance line visibility
                
                // Reduce white mixing, keep blue dominant
                fixed4 baseColor = lerp(_MainColor, _SecondaryColor, sharpLines * 0.5);
                fixed4 finalColor = lerp(baseColor, _CoreColor, fresnel * 0.2); // Much less white mixing
                
                // Pattern intensity focused on lines
                float lineIntensity = sharpLines * 2.0 + fresnel * 0.8;
                float totalIntensity = lineIntensity * flicker * pulse;
                
                // Apply effects with reduced white glow
                finalColor.rgb *= totalIntensity * _EmissionStrength;
                finalColor.a = saturate(totalIntensity * _Transparency);
                
                // Minimal edge glow to reduce white
                finalColor.rgb += fresnel * _MainColor.rgb * 0.5; // Use main color instead of white
                
                // Keep blue base, not white
                finalColor.rgb = max(finalColor.rgb, _MainColor.rgb * 0.1);
                finalColor.a = max(finalColor.a, 0.15);
                
                UNITY_APPLY_FOG(i.fogCoord, finalColor);
                return finalColor;
            }
            ENDCG
        }
    }
    
    Fallback "Transparent/Diffuse"
}