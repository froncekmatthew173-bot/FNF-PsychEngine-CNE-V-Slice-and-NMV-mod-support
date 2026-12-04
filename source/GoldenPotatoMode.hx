package;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;

class GoldenPotatoMode {
	static var installed:Bool = false;
	static var nextSweep:Float = 0;

	public static function install():Void {
		if (installed) return;
		installed = true;
		FlxG.signals.postStateSwitch.add(function() {
			nextSweep = 0;
			apply();
		});
		FlxG.signals.postUpdate.add(function() {
			if (!GoldenQuality.potatoMode) return;
			nextSweep -= FlxG.elapsed;
			if (nextSweep <= 0) {
				nextSweep = .5;
				stripEffects(FlxG.state);
			}
		});
		apply();
	}

	public static function apply():Void {}

	public static function stripEffects(object:Dynamic):Void {
		if (object == null) return;
		if (Std.isOfType(object, FlxSprite)) {
			var sprite:FlxSprite = cast object;
			sprite.antialiasing = false;
			if (sprite.graphic != null && sprite.graphic.assetsKey != null)
				sprite.shader = null;
		}
		if (Std.isOfType(object, FlxTypedGroup)) {
			var group:FlxTypedGroup<Dynamic> = cast object;
			for (member in group.members)
				stripEffects(member);
		}
		if (Std.isOfType(object, FlxState)) {
			var state:FlxState = cast object;
			if (state.subState != null)
				stripEffects(state.subState);
		}
	}
}
