package;

import flixel.graphics.tile.FlxGraphicsShader;

class GoldenTubeShader extends FlxGraphicsShader
{
	public var speed(default, null):Dynamic;
	public var iTime(default, null):Dynamic;
	public var horizSize(default, null):Dynamic;
	public var verticalAmount(default, null):Dynamic;
	public var verticalSpeed(default, null):Dynamic;
	public var verticalOffset(default, null):Dynamic;

	public function new()
	{
		super();

		#if !macro

		__glFragmentSource = '
			varying float openfl_Alphav;
			varying vec4 openfl_ColorMultiplierv;
			varying vec4 openfl_ColorOffsetv;
			varying vec2 openfl_TextureCoordv;

			uniform bool openfl_HasColorTransform;
			uniform vec2 openfl_TextureSize;
			uniform sampler2D bitmap;

			uniform bool hasTransform;
			uniform bool hasColorTransform;

			uniform float speed;
			uniform float iTime;
			uniform float horizSize;
			uniform float verticalAmount;
			uniform float verticalSpeed;
			uniform float verticalOffset;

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

			const float depth = 5.0;

			void main()
			{
				vec2 uv = openfl_TextureCoordv;

				float dx = distance(uv.x, 0.5) * 1.5;
				float dy = distance(uv.y, 0.5);

				float offset = (dx * 0.2) * dy;

				float dir = (uv.y <= 0.5) ? 1.0 : -1.0;

				uv.y += sin(iTime * verticalSpeed * 10.0) * verticalAmount;
				uv.y += verticalOffset;
				uv.y = mod(uv.y, 1.0);

				vec2 coords = vec2(
					uv.x,
					uv.y + dx * (offset * depth * dir)
				);

				float xuv = mod(
					(coords.x * horizSize) - (iTime * speed),
					1.0
				);

				gl_FragColor = texture2D(
					bitmap,
					vec2(xuv, coords.y)
				);
			}
		';

		__initGL();

		// Grab actual shader parameters
		speed = data.speed;
		iTime = data.iTime;
		horizSize = data.horizSize;
		verticalAmount = data.verticalAmount;
		verticalSpeed = data.verticalSpeed;
		verticalOffset = data.verticalOffset;

		// Defaults
		if (speed != null)
			speed.value = [0.075];

		if (iTime != null)
			iTime.value = [0.0];

		if (horizSize != null)
			horizSize.value = [0.75];

		if (verticalAmount != null)
			verticalAmount.value = [0.0];

		if (verticalSpeed != null)
			verticalSpeed.value = [0.0];

		if (verticalOffset != null)
			verticalOffset.value = [0.0];

		#end
	}
}
