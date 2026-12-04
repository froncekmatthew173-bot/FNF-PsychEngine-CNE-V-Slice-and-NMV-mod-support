import flixel.graphics.tile.FlxGraphicsShader;
import flixel.FlxSprite;
import GoldenQuality;
import GoldenStageDepth;

class GoldenWavyShader extends FlxGraphicsShader {
	public var iTime:Dynamic = null;
	public var uSpeed:Dynamic = null;
	public var uFrequency:Dynamic = null;
	public var uWaveAmplitude:Dynamic = null;
	public var frameUv:Dynamic = null;
	public var frameSize:Dynamic = null;
	public var wrap:Dynamic = null;

	public function new() {
		super();
		if (this.glFragmentSource == null) {
			this.glFragmentSource = "\nvarying float openfl_Alphav;\n\t\tvarying vec4 openfl_ColorMultiplierv;\n\t\tvarying vec4 openfl_ColorOffsetv;\n\t\tvarying vec2 openfl_TextureCoordv;\n\n\t\tuniform bool openfl_HasColorTransform;\n\t\tuniform vec2 openfl_TextureSize;\n\t\tuniform sampler2D bitmap;\n\n\t\tuniform bool hasTransform;\n\t\tuniform bool hasColorTransform;\n\n\t\tvec4 flixel_texture2D(sampler2D bitmap, vec2 coord)\n\t\t{\n\t\t\tvec4 color = texture2D(bitmap, coord);\n\t\t\tif (!hasTransform)\n\t\t\t{\n\t\t\t\treturn color;\n\t\t\t}\n\n\t\t\tif (color.a == 0.0)\n\t\t\t{\n\t\t\t\treturn vec4(0.0, 0.0, 0.0, 0.0);\n\t\t\t}\n\n\t\t\tif (!hasColorTransform)\n\t\t\t{\n\t\t\t\treturn color * openfl_Alphav;\n\t\t\t}\n\n\t\t\tcolor = vec4(color.rgb / color.a, color.a);\n\n\t\t\tmat4 colorMultiplier = mat4(0);\n\t\t\tcolorMultiplier[0][0] = openfl_ColorMultiplierv.x;\n\t\t\tcolorMultiplier[1][1] = openfl_ColorMultiplierv.y;\n\t\t\tcolorMultiplier[2][2] = openfl_ColorMultiplierv.z;\n\t\t\tcolorMultiplier[3][3] = openfl_ColorMultiplierv.w;\n\n\t\t\tcolor = clamp(openfl_ColorOffsetv + (color * colorMultiplier), 0.0, 1.0);\n\n\t\t\tif (color.a > 0.0)\n\t\t\t{\n\t\t\t\treturn vec4(color.rgb * color.a * openfl_Alphav, color.a * openfl_Alphav);\n\t\t\t}\n\t\t\treturn vec4(0.0, 0.0, 0.0, 0.0);\n\t\t}\n\t\n\n\nuniform float iTime;  // THE TIME.\n\nuniform float uSpeed;  // How fast the waves move over time\nuniform float uFrequency;  // Number of waves over time\nuniform float uWaveAmplitude;  // How much the pixels are going to stretch over the waves\nuniform vec4 frameUv;\nuniform vec2 frameSize;\n\nuniform bool wrap;\n\nfloat wrapMe(float value, float _min, float _max) {\n\tif (value < _min)\n\t\treturn value + _max;\n\telse if (value > _max)\n\t\treturn value - _max;\n\treturn value;\n}\n\nvoid main() {\n    float speed      = uSpeed         * 1.0;\n    float frequency  = uFrequency     * 3.0;\n    float wamplitude = uWaveAmplitude * 0.4;\n    \n    vec2 uv = (openfl_TextureCoordv - frameUv.xy) / (frameUv.zw - frameUv.xy);\n    \n    float offsetY = sin(uv.y * frequency - iTime * speed) * (wamplitude);\n    float offsetX = sin(uv.x * frequency + iTime * speed) * (wamplitude);\n    uv.x += (offsetX + (offsetY * sin(iTime * uSpeed) * 1.2));\n    uv.y += (offsetY + (offsetX * cos(iTime * uSpeed) * 1.5));\n    \n\tif (wrap) {\n\t\tuv.x = wrapMe(uv.x, 0.0, 1.0);\n\t\tuv.y = wrapMe(uv.y, 0.0, 1.0);\n\t} else {\n\t\tuv.x = clamp(uv.x, 0.0, 1.0);\n\t\tuv.y = clamp(uv.y, 0.0, 1.0);\n\t}\n    \n    uv = (uv * (frameUv.zw - frameUv.xy)) + frameUv.xy;\n    \n    gl_FragColor = flixel_texture2D(bitmap, uv);\n}\n";
		}
		if (this.glVertexSource == null) {
			this.glVertexSource = "\n\t\tattribute float openfl_Alpha;\n\t\tattribute vec4 openfl_ColorMultiplier;\n\t\tattribute vec4 openfl_ColorOffset;\n\t\tattribute vec4 openfl_Position;\n\t\tattribute vec2 openfl_TextureCoord;\n\n\t\tvarying float openfl_Alphav;\n\t\tvarying vec4 openfl_ColorMultiplierv;\n\t\tvarying vec4 openfl_ColorOffsetv;\n\t\tvarying vec2 openfl_TextureCoordv;\n\n\t\tuniform mat4 openfl_Matrix;\n\t\tuniform bool openfl_HasColorTransform;\n\t\tuniform vec2 openfl_TextureSize;\n\n\t\t\n\t\tattribute float alpha;\n\t\tattribute vec4 colorMultiplier;\n\t\tattribute vec4 colorOffset;\n\t\tuniform bool hasColorTransform;\n\t\t\n\t\tvoid main(void)\n\t\t{\n\t\t\topenfl_Alphav = openfl_Alpha;\n\t\topenfl_TextureCoordv = openfl_TextureCoord;\n\n\t\tif (openfl_HasColorTransform) {\n\n\t\t\topenfl_ColorMultiplierv = openfl_ColorMultiplier;\n\t\t\topenfl_ColorOffsetv = openfl_ColorOffset / 255.0;\n\n\t\t}\n\n\t\tgl_Position = openfl_Matrix * openfl_Position;\n\n\t\t\t\n\t\t\topenfl_Alphav = openfl_Alpha * alpha;\n\t\t\t\n\t\t\tif (hasColorTransform)\n\t\t\t{\n\t\t\t\topenfl_ColorOffsetv = colorOffset / 255.0;\n\t\t\t\topenfl_ColorMultiplierv = colorMultiplier;\n\t\t\t}\n\t\t}";
		}
		this.iTime.value = [0.0];
		this.uSpeed.value = [0.6];
		this.uFrequency.value = [0.8];
		this.uWaveAmplitude.value = [0.2];
		this.frameUv.value = [0.0, 0.0, 1.0, 1.0];
		this.frameSize.value = [1.0, 1.0];
		this.wrap.value = [false];
		this.isGenerated = true;
		this.initGL();
	}
}

class GoldenWavySprite extends FlxSprite {
	public var tileWorld:Bool = false;
	public var waveShader:GoldenWavyShader;

	public function new(?x:Float, ?y:Float) {
		if (y == null) {
			y = 0;
		}
		if (x == null) {
			x = 0;
		}
		super(x, y);
		this.tileWorld = false;
		this.waveShader = new GoldenWavyShader();
		if (!(GoldenQuality.potatoMode || GoldenQuality.savedSuperLow)) {
			this.shader = this.waveShader;
		}
	}

	override public function draw():Void {
		if (GoldenStageDepth.draw(this)) {
			return;
		}
		if (this.frame != null) {
			var uv = this.frame.uv;
			var values = this.waveShader.frameUv.value;
			values[0] = uv.x;
			values[1] = uv.y;
			values[2] = uv.width;
			values[3] = uv.height;
			var size = this.waveShader.frameSize.value;
			size[0] = this.frame.sourceSize.x;
			size[1] = this.frame.sourceSize.y;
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
		var g = firstY;
		var g1 = lastY + 1;
		while (g < g1) {
			var row = g++;
			var g2 = firstX;
			var g3 = lastX + 1;
			while (g2 < g3) {
				var col = g2++;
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
		if (!(GoldenQuality.potatoMode || GoldenQuality.savedSuperLow)) {
			this.waveShader.iTime.value[0] += elapsed;
		}
	}
}
