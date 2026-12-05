package;

import flixel.graphics.tile.FlxGraphicsShader;
import openfl.display.ShaderParameter;

@:glFragmentSource('
varying float openfl_Alphav;
varying vec4 openfl_ColorMultiplierv;
varying vec4 openfl_ColorOffsetv;
varying vec2 openfl_TextureCoordv;

uniform bool openfl_HasColorTransform;
uniform vec2 openfl_TextureSize;
uniform sampler2D bitmap;

uniform bool hasTransform;
uniform bool hasColorTransform;

vec4 flixel_texture2D(sampler2D bitmap, vec2 coord)
{
	vec4 color = texture2D(bitmap, coord);

	if (!hasTransform)
		return color;

	if (color.a == 0.0)
		return vec4(0.0);

	if (!hasColorTransform)
		return color * openfl_Alphav;

	color = vec4(color.rgb / color.a, color.a);

	mat4 colorMultiplier = mat4(0.0);
	colorMultiplier[0][0] = openfl_ColorMultiplierv.x;
	colorMultiplier[1][1] = openfl_ColorMultiplierv.y;
	colorMultiplier[2][2] = openfl_ColorMultiplierv.z;
	colorMultiplier[3][3] = openfl_ColorMultiplierv.w;

	color = clamp(
		openfl_ColorOffsetv + (color * colorMultiplier),
		0.0,
		1.0
	);

	if (color.a > 0.0)
	{
		return vec4(
			color.rgb * color.a * openfl_Alphav,
			color.a * openfl_Alphav
		);
	}

	return vec4(0.0);
}

const float PI = 3.141592653589793;
const float HALF_PI = 1.570796326794897;

uniform float roll;
uniform float pitch;
uniform float fake_pitch;
uniform float zoom;

uniform float colorR;
uniform float colorG;
uniform float colorB;
uniform float colourMult;

vec2 localise_vector(vec2 vec, float theta)
{
	return vec2(
		(vec.x * cos(theta)) + (vec.y * sin(theta)),
		(vec.x * sin(theta)) + (vec.y * cos(theta))
	);
}

float lines(vec2 uv, float intensity)
{
	uv -= vec2(0.5);

	float result =
		sin((uv.y - 0.01) * 160.0) + intensity;

	return min(1.0, max(result * 1.5, 0.0));
}

void main()
{
	vec2 uvUnrotated = openfl_TextureCoordv;

	uvUnrotated -= vec2(0.5);
	uvUnrotated *= zoom;

	vec2 uv = vec2(
		(uvUnrotated.x * cos(roll)) -
		(uvUnrotated.y * sin(roll)),
		(uvUnrotated.x * sin(roll)) +
		(uvUnrotated.y * cos(roll))
	);

	float localTheta = atan(0.5 * PI * uv.x);
	float theta = mod(localTheta + pitch, PI * 2.0);

	float r =
		sqrt((tan(theta) * tan(theta)) + 1.0);

	r = min(
		r,
		sqrt(
			(tan(theta + HALF_PI) * tan(theta + HALF_PI))
			+ 1.0
		)
	);

	float x = r * cos(localTheta);

	vec2 spaceUV = vec2(0.0);

	float perspMult = 0.5;
	float xPersp = perspMult / x;

	if (abs(uv.y + fake_pitch) < xPersp)
	{
		float percentage =
			(uv.y + fake_pitch + xPersp) /
			(2.0 * xPersp);

		spaceUV.x =
			fract(((theta / (2.0 * PI)) * 4.0) + 0.5);

		spaceUV.y = percentage * 0.995;
	}
	else
	{
		float floorDistance =
			tan(HALF_PI - atan(abs(uv.y + fake_pitch)));

		vec2 floorLocal = vec2(
			floorDistance * tan(localTheta),
			floorDistance
		);

		vec2 floorGlobal =
			localise_vector(floorLocal, pitch);

		spaceUV.y =
			((floorGlobal * 0.15 / perspMult) + 0.5).x;

		spaceUV.x =
			((floorGlobal * 0.15 / perspMult) + 0.5).y;
	}

	gl_FragColor.a = openfl_Alphav;

	gl_FragColor.rgb =
		(lines(spaceUV, -0.8)
			* vec3(colorR, colorG, colorB))
		+
		(lines(spaceUV, -0.965)
			* vec3(
				colorR * colourMult,
				colorG * colourMult,
				colorB * colourMult
			));
}
')
class GoldenHeadroomShader extends FlxGraphicsShader
{
	public var roll:ShaderParameter<Float>;
	public var pitch:ShaderParameter<Float>;
	public var fake_pitch:ShaderParameter<Float>;
	public var zoom:ShaderParameter<Float>;

	public var colorR:ShaderParameter<Float>;
	public var colorG:ShaderParameter<Float>;
	public var colorB:ShaderParameter<Float>;

	public var colourMult:ShaderParameter<Float>;

	public function new()
	{
		super();

		__isGenerated = true;
		__initGL();

		roll = cast data.roll;
		pitch = cast data.pitch;
		fake_pitch = cast data.fake_pitch;
		zoom = cast data.zoom;

		colorR = cast data.colorR;
		colorG = cast data.colorG;
		colorB = cast data.colorB;

		colourMult = cast data.colourMult;

		if (roll != null)
			roll.value = [0.0];

		if (pitch != null)
			pitch.value = [0.32];

		if (fake_pitch != null)
			fake_pitch.value = [0.0];

		if (zoom != null)
			zoom.value = [1.2];

		if (colorR != null)
			colorR.value = [0.0];

		if (colorG != null)
			colorG.value = [0.94117647];

		if (colorB != null)
			colorB.value = [0.0];

		if (colourMult != null)
			colourMult.value = [10.0];
	}
}
