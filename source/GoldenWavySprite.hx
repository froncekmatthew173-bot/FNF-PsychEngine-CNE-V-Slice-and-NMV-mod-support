package;

import flixel.FlxSprite;
import flixel.FlxCamera;
import flixel.graphics.tile.FlxGraphicsShader;
import openfl.display.ShaderParameter;

class GoldenWavyShader extends FlxGraphicsShader
{
	public var iTime:ShaderParameter<Float>;
	public var uSpeed:ShaderParameter<Float>;
	public var uFrequency:ShaderParameter<Float>;
	public var uWaveAmplitude:ShaderParameter<Float>;
	public var frameUv:ShaderParameter<Float>;
	public var wrap:ShaderParameter<Bool>;

	public function new()
	{
		super();

		__glFragmentSource = '
			varying float openfl_Alphav;
			varying vec2 openfl_TextureCoordv;

			uniform sampler2D bitmap;

			uniform float iTime;
			uniform float uSpeed;
			uniform float uFrequency;
			uniform float uWaveAmplitude;
			uniform vec4 frameUv;
			uniform bool wrap;

			float wrapMe(float value)
			{
				if (value < 0.0) return value + 1.0;
				if (value > 1.0) return value - 1.0;
				return value;
			}

			void main()
			{
				vec2 uv =
					(openfl_TextureCoordv - frameUv.xy)
					/ frameUv.zw;

				float offsetY =
					sin(
						uv.y * uFrequency * 3.0
						- (iTime * uSpeed)
					) * (uWaveAmplitude * 0.4);

				float offsetX =
					sin(
						uv.x * uFrequency * 3.0
						+ (iTime * uSpeed)
					) * (uWaveAmplitude * 0.4);

				uv.x +=
					offsetX +
					offsetY * sin(iTime * uSpeed) * 1.2;

				uv.y +=
					offsetY +
					offsetX * cos(iTime * uSpeed) * 1.5;

				if (wrap)
				{
					uv.x = wrapMe(uv.x);
					uv.y = wrapMe(uv.y);
				}
				else
				{
					uv = clamp(
						uv,
						vec2(0.0),
						vec2(1.0)
					);
				}

				uv = uv * frameUv.zw + frameUv.xy;

				gl_FragColor =
					texture2D(bitmap, uv)
					* openfl_Alphav;
			}
		';

		__glVertexSource = '
			attribute float openfl_Alpha;
			attribute vec4 openfl_Position;
			attribute vec2 openfl_TextureCoord;

			uniform mat4 openfl_Matrix;

			varying float openfl_Alphav;
			varying vec2 openfl_TextureCoordv;

			void main()
			{
				openfl_Alphav = openfl_Alpha;
				openfl_TextureCoordv = openfl_TextureCoord;
				gl_Position =
					openfl_Matrix *
					openfl_Position;
			}
		';

		__isGenerated = true;
		__initGL();

		iTime = cast data.iTime;
		uSpeed = cast data.uSpeed;
		uFrequency = cast data.uFrequency;
		uWaveAmplitude = cast data.uWaveAmplitude;
		frameUv = cast data.frameUv;
		wrap = cast data.wrap;

		if (iTime != null)
			iTime.value = [0.0];

		if (uSpeed != null)
			uSpeed.value = [1.0];

		if (uFrequency != null)
			uFrequency.value = [1.0];

		if (uWaveAmplitude != null)
			uWaveAmplitude.value = [0.0];

		if (frameUv != null)
			frameUv.value = [0.0, 0.0, 1.0, 1.0];

		if (wrap != null)
			wrap.value = [false];
	}
}

class GoldenWavySprite extends FlxSprite
{
	public var tileWorld:Bool = false;
	public var waveShader:GoldenWavyShader;

	public function new(x:Float = 0, y:Float = 0)
	{
		super(x, y);

		tileWorld = false;

		waveShader = new GoldenWavyShader();

		if (!(GoldenQuality.potatoMode || GoldenQuality.savedSuperLow))
			shader = waveShader;
	}

	override public function draw():Void
	{
		if (
			frame != null &&
			waveShader != null &&
			waveShader.frameUv != null
		)
		{
			var uv = frame.uv;
			var values:Array<Float> = cast waveShader.frameUv.value;

			if (values != null && values.length >= 4)
			{
				values[0] = uv.x;
				values[1] = uv.y;
				values[2] = uv.width;
				values[3] = uv.height;
			}
		}

		if (
			!tileWorld ||
			get_width() <= 0 ||
			get_height() <= 0
		)
		{
			super.draw();
			return;
		}

		var startX = x;
		var startY = y;

		var cam:FlxCamera = get_camera();

		if (cam == null)
		{
			super.draw();
			return;
		}

		var width = get_width();
		var height = get_height();

		var left =
			cam.scroll.x +
			cam.width * 0.5 -
			cam.width / (2 * cam.zoom);

		var top =
			cam.scroll.y +
			cam.height * 0.5 -
			cam.height / (2 * cam.zoom);

		var right =
			left +
			cam.width / cam.zoom;

		var bottom =
			top +
			cam.height / cam.zoom;

		var firstX =
			Std.int(
				Math.floor((left - startX) / width)
			);

		var lastX =
			Std.int(
				Math.ceil((right - startX) / width)
			);

		var firstY =
			Std.int(
				Math.floor((top - startY) / height)
			);

		var lastY =
			Std.int(
				Math.ceil((bottom - startY) / height)
			);

		for (row in firstY...lastY + 1)
		{
			for (col in firstX...lastX + 1)
			{
				x = startX + col * width;
				y = startY + row * height;

				super.draw();
			}
		}

		x = startX;
		y = startY;
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (
			!(GoldenQuality.potatoMode || GoldenQuality.savedSuperLow) &&
			waveShader != null &&
			waveShader.iTime != null
		)
		{
			waveShader.iTime.value[0] += elapsed;
		}
	}
}
