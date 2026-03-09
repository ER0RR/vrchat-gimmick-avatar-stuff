// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "Varneon/GlitchView_1"
{
	Properties
	{
		_Blend("Blend", Range( 0 , 1)) = 0.5
		[HideInInspector] _texcoord( "", 2D ) = "white" {}
		[HideInInspector] __dirty( "", Int ) = 1
	}

	SubShader
	{
		Tags{ "RenderType" = "Transparent"  "Queue" = "Overlay+0" "IsEmissive" = "true"  }
		Cull Front
		Blend DstColor Zero , SrcAlpha OneMinusSrcAlpha
		BlendOp Min , Min
		CGPROGRAM
		#include "UnityShaderVariables.cginc"
		#pragma target 3.0
		#pragma surface surf Unlit keepalpha addshadow fullforwardshadows noshadow 
		struct Input
		{
			float2 uv_texcoord;
		};

		uniform float _Blend;

		inline half4 LightingUnlit( SurfaceOutput s, half3 lightDir, half atten )
		{
			return half4 ( 0, 0, 0, s.Alpha );
		}

		void surf( Input i , inout SurfaceOutput o )
		{
			float4 color21 = IsGammaSpace() ? float4(0,0,0,0) : float4(0,0,0,0);
			float4 color22 = IsGammaSpace() ? float4(1,0,0,1) : float4(1,0,0,1);
			float4 color45 = IsGammaSpace() ? float4(0,0.8022599,1,1) : float4(0,0.6076649,1,1);
			float2 appendResult60 = (float2(_Time.y , i.uv_texcoord.y));
			float div61=256.0/float(32);
			float4 posterize61 = ( floor( float4( appendResult60, 0.0 , 0.0 ) * div61 ) / div61 );
			float dotResult4_g2 = dot( posterize61.rg , float2( 12.9898,78.233 ) );
			float lerpResult10_g2 = lerp( 2.0 , 8.0 , frac( ( sin( dotResult4_g2 ) * 43758.55 ) ));
			float temp_output_62_0 = exp2( lerpResult10_g2 );
			float pixelWidth33 =  1.0f / 1.0;
			float pixelHeight33 = 1.0f / temp_output_62_0;
			half2 pixelateduv33 = half2((int)(i.uv_texcoord.x / pixelWidth33) * pixelWidth33, (int)(i.uv_texcoord.y / pixelHeight33) * pixelHeight33);
			float dotResult4_g9 = dot( pixelateduv33 , float2( 12.9898,78.233 ) );
			float lerpResult10_g9 = lerp( 0.0 , 1.0 , frac( ( sin( dotResult4_g9 ) * 43758.55 ) ));
			float4 lerpResult44 = lerp( color22 , color45 , lerpResult10_g9);
			float4 color89 = IsGammaSpace() ? float4(1,1,1,1) : float4(1,1,1,1);
			float temp_output_93_0 = pow( ( 1.0 - _Blend ) , 10.0 );
			float4 lerpResult90 = lerp( lerpResult44 , color89 , temp_output_93_0);
			float2 break34 = pixelateduv33;
			float2 appendResult32 = (float2(( break34.x + _Time.y ) , break34.y));
			float dotResult4_g3 = dot( appendResult32 , float2( 12.9898,78.233 ) );
			float lerpResult10_g3 = lerp( 0.0 , 1.0 , frac( ( sin( dotResult4_g3 ) * 43758.55 ) ));
			float temp_output_30_0 = lerpResult10_g3;
			float2 appendResult68 = (float2(break34.y , temp_output_30_0));
			float dotResult4_g7 = dot( appendResult68 , float2( 12.9898,78.233 ) );
			float lerpResult10_g7 = lerp( 1.0 , 10.0 , frac( ( sin( dotResult4_g7 ) * 43758.55 ) ));
			float temp_output_69_0 = lerpResult10_g7;
			float lerpResult87 = lerp( 2.0 , 2.0 , _Blend);
			float lerpResult88 = lerp( 0.5 , 0.5 , _Blend);
			float2 break72 = i.uv_texcoord;
			float2 appendResult79 = (float2(( ( 1.0 / temp_output_69_0 ) + break72.x ) , break72.y));
			float pixelWidth59 =  1.0f / temp_output_69_0;
			float pixelHeight59 = 1.0f / 1.0;
			half2 pixelateduv59 = half2((int)(appendResult79.x / pixelWidth59) * pixelWidth59, (int)(appendResult79.y / pixelHeight59) * pixelHeight59);
			float dotResult4_g8 = dot( pixelateduv59 , float2( 12.9898,78.233 ) );
			float lerpResult10_g8 = lerp( ( temp_output_69_0 - lerpResult87 ) , ( temp_output_69_0 + lerpResult88 ) , frac( ( sin( dotResult4_g8 ) * 43758.55 ) ));
			float ifLocalVar26 = 0;
			if( ( temp_output_30_0 * (( lerpResult10_g8 >= pixelateduv59.x && lerpResult10_g8 <= temp_output_69_0 ) ? 1.0 :  0.0 ) ) >= _Blend )
				ifLocalVar26 = 1.0;
			float4 lerpResult28 = lerp( color21 , lerpResult90 , ifLocalVar26);
			float4 color84 = IsGammaSpace() ? float4(0,0,0,1) : float4(0,0,0,1);
			float clampResult86 = clamp( ( temp_output_93_0 - ifLocalVar26 ) , 0.0 , 1.0 );
			float4 lerpResult82 = lerp( lerpResult28 , color84 , clampResult86);
			o.Emission = lerpResult82.rgb;
			o.Alpha = 1;
		}

		ENDCG
	}
	Fallback "Diffuse"
	CustomEditor "ASEMaterialInspector"
}
/*ASEBEGIN
Version=18912
-1618;73;1279;966;1769.22;752.595;1.743336;True;False
Node;AmplifyShaderEditor.TextureCoordinatesNode;17;-3538.344,-5.3066;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleTimeNode;37;-3448.851,-154.1571;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.DynamicAppendNode;60;-3274.001,-143.284;Inherit;False;FLOAT2;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.PosterizeNode;61;-3101.701,-251.084;Inherit;True;32;2;1;COLOR;0,0,0,0;False;0;INT;32;False;1;COLOR;0
Node;AmplifyShaderEditor.FunctionNode;35;-2834.216,-168.3188;Inherit;False;Random Range;-1;;2;7b754edb8aebbfb4a9ace907af661cfc;0;3;1;FLOAT2;0,0;False;2;FLOAT;2;False;3;FLOAT;8;False;1;FLOAT;0
Node;AmplifyShaderEditor.Exp2OpNode;62;-2614.571,-224.2365;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.TFHCPixelate;33;-2464.088,-36.32146;Inherit;True;3;0;FLOAT2;0,0;False;1;FLOAT;1;False;2;FLOAT;1;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleTimeNode;19;-2658.121,410.5257;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.BreakToComponentsNode;34;-2115.451,30.96278;Inherit;False;FLOAT2;1;0;FLOAT2;0,0;False;16;FLOAT;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4;FLOAT;5;FLOAT;6;FLOAT;7;FLOAT;8;FLOAT;9;FLOAT;10;FLOAT;11;FLOAT;12;FLOAT;13;FLOAT;14;FLOAT;15
Node;AmplifyShaderEditor.SimpleAddOpNode;63;-2480.694,347.195;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.DynamicAppendNode;32;-2362.583,437.776;Inherit;False;FLOAT2;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.FunctionNode;30;-2170.371,443.0382;Inherit;True;Random Range;-1;;3;7b754edb8aebbfb4a9ace907af661cfc;0;3;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.DynamicAppendNode;68;-1834.476,245.3016;Inherit;False;FLOAT2;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.FunctionNode;69;-2726.457,641.405;Inherit;False;Random Range;-1;;7;7b754edb8aebbfb4a9ace907af661cfc;0;3;1;FLOAT2;0,0;False;2;FLOAT;1;False;3;FLOAT;10;False;1;FLOAT;0
Node;AmplifyShaderEditor.BreakToComponentsNode;72;-2668.974,962.6619;Inherit;False;FLOAT2;1;0;FLOAT2;0,0;False;16;FLOAT;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4;FLOAT;5;FLOAT;6;FLOAT;7;FLOAT;8;FLOAT;9;FLOAT;10;FLOAT;11;FLOAT;12;FLOAT;13;FLOAT;14;FLOAT;15
Node;AmplifyShaderEditor.SimpleDivideOpNode;80;-2642.731,828.1953;Inherit;False;2;0;FLOAT;1;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;29;-1361.383,-35.02719;Inherit;False;Property;_Blend;Blend;1;0;Create;True;0;0;0;False;0;False;0.5;0.5;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;81;-2501.231,911.9567;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;87;-2194.561,963.2092;Inherit;False;3;0;FLOAT;2;False;1;FLOAT;2;False;2;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;88;-2163.104,1117.606;Inherit;False;3;0;FLOAT;0.5;False;1;FLOAT;0.5;False;2;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.DynamicAppendNode;79;-2356.036,981.7158;Inherit;False;FLOAT2;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;75;-1924.607,962.1435;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;2;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;74;-1915.207,1074.243;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0.5;False;1;FLOAT;0
Node;AmplifyShaderEditor.TFHCPixelate;59;-1996.077,737.3561;Inherit;True;3;0;FLOAT2;0,0;False;1;FLOAT;1;False;2;FLOAT;1;False;1;FLOAT2;0
Node;AmplifyShaderEditor.BreakToComponentsNode;71;-1718.199,732.1136;Inherit;False;FLOAT2;1;0;FLOAT2;0,0;False;16;FLOAT;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4;FLOAT;5;FLOAT;6;FLOAT;7;FLOAT;8;FLOAT;9;FLOAT;10;FLOAT;11;FLOAT;12;FLOAT;13;FLOAT;14;FLOAT;15
Node;AmplifyShaderEditor.RangedFloatNode;18;-1219.311,78.53314;Inherit;False;Constant;_Float0;Float 0;0;0;Create;True;0;0;0;False;0;False;1;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.FunctionNode;73;-1677.486,438.9434;Inherit;True;Random Range;-1;;8;7b754edb8aebbfb4a9ace907af661cfc;0;3;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT;8;False;1;FLOAT;0
Node;AmplifyShaderEditor.TFHCCompareWithRange;70;-1446.909,602.8855;Inherit;True;5;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;4;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;76;-1170.273,446.4442;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.FunctionNode;43;-1397.389,-254.3767;Inherit;False;Random Range;-1;;9;7b754edb8aebbfb4a9ace907af661cfc;0;3;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;22;-1498.954,-657.8196;Inherit;False;Constant;_Color1;Color 1;0;0;Create;True;0;0;0;False;0;False;1,0,0,1;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.ColorNode;45;-1489.471,-471.19;Inherit;False;Constant;_Color2;Color 1;0;0;Create;True;0;0;0;False;0;False;0,0.8022599,1,1;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.OneMinusNode;83;-1059.071,-12.6618;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;89;-1105.93,-549.9438;Inherit;False;Constant;_Color4;Color 1;0;0;Create;True;0;0;0;False;0;False;1,1,1,1;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.LerpOp;44;-1148.28,-257.5854;Inherit;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.PowerNode;93;-915.0123,-104.6144;Inherit;False;False;2;0;FLOAT;0;False;1;FLOAT;10;False;1;FLOAT;0
Node;AmplifyShaderEditor.ConditionalIfNode;26;-954.3895,441.5848;Inherit;False;False;5;0;FLOAT;0;False;1;FLOAT;0.9;False;2;FLOAT;0;False;3;FLOAT;0;False;4;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;85;-396.3457,168.3331;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;90;-869.4603,-262.5416;Inherit;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.ColorNode;21;-597.973,-307.4868;Inherit;False;Constant;_Color0;Color 0;0;0;Create;True;0;0;0;False;0;False;0,0,0,0;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.ClampOpNode;86;-141.2488,302.2143;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;84;-302.8295,-269.4876;Inherit;False;Constant;_Color3;Color 0;0;0;Create;True;0;0;0;False;0;False;0,0,0,1;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.LerpOp;28;-465.5894,373.9847;Inherit;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleTimeNode;40;-2860.885,-333.9699;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.FunctionNode;67;-2943.062,96.21625;Inherit;False;Random Range;-1;;11;7b754edb8aebbfb4a9ace907af661cfc;0;3;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.DynamicAppendNode;39;-2574.735,-334.9574;Inherit;False;FLOAT2;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.LerpOp;82;-71.97343,140.9232;Inherit;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.FunctionNode;38;-2377.449,-327.5316;Inherit;False;Random Range;-1;;10;7b754edb8aebbfb4a9ace907af661cfc;0;3;1;FLOAT2;0,0;False;2;FLOAT;1;False;3;FLOAT;10;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;65;-2667.184,68.71198;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.StandardSurfaceOutputNode;14;200.6343,92.13831;Float;False;True;-1;2;ASEMaterialInspector;0;0;Unlit;Varneon/GlitchView_1;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;Front;0;False;-1;0;False;-1;False;0;False;-1;0;False;-1;False;0;Custom;0.5;True;True;0;True;Transparent;;Overlay;All;18;all;True;True;True;True;0;False;-1;False;0;False;-1;255;False;-1;255;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;False;2;15;10;25;False;0.5;False;6;2;False;-1;0;False;-1;2;5;False;-1;10;False;-1;4;False;-1;4;False;-1;0;False;0;0,0,0,0;VertexOffset;True;False;Cylindrical;False;Relative;0;;0;-1;-1;-1;0;False;0;0;False;-1;-1;0;False;-1;0;0;0;False;0.1;False;-1;0;False;-1;False;15;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT;0;False;4;FLOAT;0;False;6;FLOAT3;0,0,0;False;7;FLOAT3;0,0,0;False;8;FLOAT;0;False;9;FLOAT;0;False;10;FLOAT;0;False;13;FLOAT3;0,0,0;False;11;FLOAT3;0,0,0;False;12;FLOAT3;0,0,0;False;14;FLOAT4;0,0,0,0;False;15;FLOAT3;0,0,0;False;0
WireConnection;60;0;37;0
WireConnection;60;1;17;2
WireConnection;61;1;60;0
WireConnection;35;1;61;0
WireConnection;62;0;35;0
WireConnection;33;0;17;0
WireConnection;33;2;62;0
WireConnection;34;0;33;0
WireConnection;63;0;34;0
WireConnection;63;1;19;0
WireConnection;32;0;63;0
WireConnection;32;1;34;1
WireConnection;30;1;32;0
WireConnection;68;0;34;1
WireConnection;68;1;30;0
WireConnection;69;1;68;0
WireConnection;72;0;17;0
WireConnection;80;1;69;0
WireConnection;81;0;80;0
WireConnection;81;1;72;0
WireConnection;87;2;29;0
WireConnection;88;2;29;0
WireConnection;79;0;81;0
WireConnection;79;1;72;1
WireConnection;75;0;69;0
WireConnection;75;1;87;0
WireConnection;74;0;69;0
WireConnection;74;1;88;0
WireConnection;59;0;79;0
WireConnection;59;1;69;0
WireConnection;71;0;59;0
WireConnection;73;1;59;0
WireConnection;73;2;75;0
WireConnection;73;3;74;0
WireConnection;70;0;73;0
WireConnection;70;1;71;0
WireConnection;70;2;69;0
WireConnection;70;3;18;0
WireConnection;76;0;30;0
WireConnection;76;1;70;0
WireConnection;43;1;33;0
WireConnection;83;0;29;0
WireConnection;44;0;22;0
WireConnection;44;1;45;0
WireConnection;44;2;43;0
WireConnection;93;0;83;0
WireConnection;26;0;76;0
WireConnection;26;1;29;0
WireConnection;26;2;18;0
WireConnection;26;3;18;0
WireConnection;85;0;93;0
WireConnection;85;1;26;0
WireConnection;90;0;44;0
WireConnection;90;1;89;0
WireConnection;90;2;93;0
WireConnection;86;0;85;0
WireConnection;28;0;21;0
WireConnection;28;1;90;0
WireConnection;28;2;26;0
WireConnection;67;1;60;0
WireConnection;39;1;40;0
WireConnection;82;0;28;0
WireConnection;82;1;84;0
WireConnection;82;2;86;0
WireConnection;38;1;39;0
WireConnection;65;0;62;0
WireConnection;65;1;67;0
WireConnection;14;2;82;0
ASEEND*/
//CHKSM=D2CA397B2910E82D4121CB69C3CC7560E7E16E3B