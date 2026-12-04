import flixel.FlxSprite;
import GoldenWavyShader;

class GoldenWavySprite extends FlxSprite {
	public var tileWorld:Bool = false;
	public var waveShader:GoldenWavyShader;

	public function new(?x:Float, ?y:Float) {
		super(x == null ? 0 : x, y == null ? 0 : y);
		waveShader = new GoldenWavyShader();
		if (!GoldenQuality.potatoMode && !GoldenQuality.savedSuperLow)
			shader = waveShader;
	}

	override public function draw():Void {
		if (frame != null) {
			var uv = frame.uv;
			var values = waveShader.frameUv.value;
			values[0] = uv.x;
			values[1] = uv.y;
			values[2] = uv.width;
			values[3] = uv.height;
			var size = waveShader.frameSize.value;
			size[0] = frame.sourceSize.x;
			size[1] = frame.sourceSize.y;
		}
		if (!tileWorld || width <= 0 || height <= 0) {
			super.draw();
			return;
		}

		var startX = x;
		var startY = y;
		var cam = get_camera();
		var left = cam.scroll.x + cam.width * .5 - cam.width / (2 * cam.zoom);
		var top = cam.scroll.y + cam.height * .5 - cam.height / (2 * cam.zoom);
		var right = left + cam.width / cam.zoom;
		var bottom = top + cam.height / cam.zoom;
		var firstX = Std.int(Math.floor((left - startX) / width));
		var lastX = Std.int(Math.ceil((right - startX) / width));
		var firstY = Std.int(Math.floor((top - startY) / height));
		var lastY = Std.int(Math.ceil((bottom - startY) / height));
		for (row in firstY...(lastY + 1)) {
			for (col in firstX...(lastX + 1)) {
				x = startX + col * width;
				y = startY + row * height;
				super.draw();
			}
		}
		x = startX;
		y = startY;
	}

	override public function update(elapsed:Float):Void {
		super.update(elapsed);
		if (!GoldenQuality.potatoMode && !GoldenQuality.savedSuperLow)
			waveShader.iTime.value[0] += elapsed;
	}
}
