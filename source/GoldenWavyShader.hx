// Dependencies (must be provided by the user / ported separately):
// - flixel.graphics.tile.FlxGraphicsShader (base shader class, Haxe equivalent of flixel_graphics_tile_FlxGraphicsShader)
// - flixel.FlxSprite (base sprite class, Haxe equivalent of flixel_FlxSprite)
// - GoldenQuality (class with static potatoMode and savedSuperLow flags)
// - GoldenStageDepth (class with static draw(sprite) function returning Bool)

import flixel.FlxSprite;
import flixel.graphics.tile.FlxGraphicsShader;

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
	}
}

class GoldenWavySprite extends FlxSprite {
	public var tileWorld:Bool = false;
	public var waveShader:GoldenWavyShader;

	public function new(x:Float = 0, y:Float = 0) {
		if (y == null) {
			y = 0;
		}
		if (x == null) {
			x = 0;
		}
		this.tileWorld = false;
		super(x, y);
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
		if (!(GoldenQuality.potatoMode || GoldenQuality.savedSuperLow)) {
			this.waveShader.iTime.value[0] += elapsed;
		}
	}
}
