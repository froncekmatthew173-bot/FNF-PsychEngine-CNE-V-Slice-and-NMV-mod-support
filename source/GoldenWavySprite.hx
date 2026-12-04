package;

import flixel.FlxSprite;
import flixel.graphics.tile.FlxGraphicsShader;

class GoldenWavyShader extends FlxGraphicsShader {
	public var iTime:Dynamic = null;
	public var uSpeed:Dynamic = null;
	public var uFrequency:Dynamic = null;
	public var uWaveAmplitude:Dynamic = null;
	public var frameUv:Dynamic = null;
	public var wrap:Dynamic = null;

	public function new() {
		super();
		if (__glFragmentSource == null) {
			__glFragmentSource = "
				varying float openfl_Alphav;
				varying vec2 openfl_TextureCoordv;
				uniform sampler2D bitmap;
				uniform float iTime;
				uniform float uSpeed;
				uniform float uFrequency;
				uniform float uWaveAmplitude;
				uniform vec4 frameUv;
				uniform bool wrap;

				float wrapMe(float value) {
					if (value < 0.0) return value + 1.0;
					if (value > 1.0) return value - 1.0;
					return value;
				}

				void main() {
					vec2 uv = (openfl_TextureCoordv - frameUv.xy) / frameUv.zw;
					float offsetY = sin(uv.y * uFrequency * 3.0 - iTime * uSpeed) * (uWaveAmplitude * 0.4);
					float offsetX = sin(uv.x * uFrequency * 3.0 + iTime * uSpeed) * (uWaveAmplitude * 0.4);
					uv.x += offsetX + offsetY * sin(iTime * uSpeed) * 1.2;
					uv.y += offsetY + offsetX * cos(iTime * uSpeed) * 1.5;
					if (wrap) {
						uv.x = wrapMe(uv.x);
						uv.y = wrapMe(uv.y);
					} else {
						uv = clamp(uv, vec2(0.0), vec2(1.0));
					}
					uv = uv * frameUv.zw + frameUv.xy;
					gl_FragColor = texture2D(bitmap, uv) * openfl_Alphav;
				}";
		}
		if (__glVertexSource == null) {
			__glVertexSource = "
				attribute float openfl_Alpha;
				attribute vec4 openfl_Position;
				attribute vec2 openfl_TextureCoord;
				uniform mat4 openfl_Matrix;
				varying float openfl_Alphav;
				varying vec2 openfl_TextureCoordv;

				void main() {
					openfl_Alphav = openfl_Alpha;
					openfl_TextureCoordv = openfl_TextureCoord;
					gl_Position = openfl_Matrix * openfl_Position;
				}";
		}
		__isGenerated = true;
		__initGL();
		if (iTime != null) iTime.value = [0];
		if (uSpeed != null) uSpeed.value = [1];
		if (uFrequency != null) uFrequency.value = [1];
		if (uWaveAmplitude != null) uWaveAmplitude.value = [0];
		if (frameUv != null) frameUv.value = [0, 0, 1, 1];
		if (wrap != null) wrap.value = [false];
	}
}

class GoldenWavySprite extends FlxSprite {
	public var tileWorld:Bool = false;
	public var waveShader:GoldenWavyShader;

	public function new(x:Float = 0, y:Float = 0) {
		this.tileWorld = false;
		super(x, y);
		this.waveShader = new GoldenWavyShader();
		if (!(GoldenQuality.potatoMode || GoldenQuality.savedSuperLow)) {
			this.shader = this.waveShader;
		}
	}

	override public function draw():Void {
		if (this.frame != null && this.waveShader.frameUv != null) {
			var uv = this.frame.uv;
			var values = this.waveShader.frameUv.value;
			values[0] = uv.x;
			values[1] = uv.y;
			values[2] = uv.width;
			values[3] = uv.height;
		}
		if (!this.tileWorld || this.get_width() <= 0 || this.get_height() <= 0) {
			super.draw();
			return;
		}
		var startX = this.x;
		var startY = this.y;
		var cam = this.get_camera();
		var left = cam.scroll.x + cam.width * .5 - cam.width / (2 * cam.zoom);
		var top = cam.scroll.y + cam.height * .5 - cam.height / (2 * cam.zoom);
		var right = left + cam.width / cam.zoom;
		var bottom = top + cam.height / cam.zoom;
		var firstX = Std.int(Math.floor((left - startX) / this.get_width()));
		var lastX = Std.int(Math.ceil((right - startX) / this.get_width()));
		var firstY = Std.int(Math.floor((top - startY) / this.get_height()));
		var lastY = Std.int(Math.ceil((bottom - startY) / this.get_height()));
		var _g = firstY;
		var _g1 = lastY + 1;
		while (_g < _g1) {
			var row = _g++;
			var _g2 = firstX;
			var _g3 = lastX + 1;
			while (_g2 < _g3) {
				var col = _g2++;
				this.set_x(startX + col * this.get_width());
				this.set_y(startY + row * this.get_height());
				super.draw();
			}
		}
		this.set_x(startX);
		this.set_y(startY);
	}

	override public function update(elapsed:Float):Void {
		super.update(elapsed);
		if (!(GoldenQuality.potatoMode || GoldenQuality.savedSuperLow) && this.waveShader.iTime != null) {
			this.waveShader.iTime.value[0] += elapsed;
		}
	}
}
