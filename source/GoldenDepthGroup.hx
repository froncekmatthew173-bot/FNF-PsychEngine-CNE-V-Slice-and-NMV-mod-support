package;

import flixel.FlxBasic;
import flixel.FlxCamera;
import flixel.group.FlxTypedGroup;

class GoldenDepthGroup extends FlxTypedGroup<FlxBasic> {

	public function new(maxSize:Int) {
		super(maxSize);
	}

	override public function update(elapsed:Float):Void {
		if (!GoldenQuality.potatoMode) {
			super.update(elapsed);
			return;
		}
		var _g = 0;
		var _g1 = this.members;
		while (_g < _g1.length) {
			var sprite = _g1[_g];
			++_g;
			if (sprite != null && sprite.exists && sprite.active && (Std.isOfType(sprite, Character) || Std.isOfType(sprite, GoldenOCActor))) {
				sprite.update(elapsed);
			}
		}
	}

	override public function draw():Void {
		var previous = FlxCamera._defaultCameras;
		if (this.get_cameras() != null) {
			FlxCamera._defaultCameras = this.get_cameras();
		}
		var _g = 0;
		var _g1 = this.members;
		while (_g < _g1.length) {
			var sprite = _g1[_g];
			++_g;
			if (sprite != null && sprite.exists && sprite.visible) {
				if (!GoldenStageDepth.draw(sprite)) {
					sprite.draw();
				}
			}
		}
		FlxCamera._defaultCameras = previous;
	}
}
