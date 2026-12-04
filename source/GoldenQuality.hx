package;

import flixel.FlxG;
import openfl.Lib;
import openfl.display.StageQuality;
#if js
import js.Browser;
#end

class GoldenQuality {

	public static var savedSuperLow:Bool;
	public static var potatoMode:Bool;
	public static var depthBackgrounds:Bool;

	public static var superLow(get, never):Bool;

	public static function get_superLow():Bool {
		if (!potatoMode) {
			return savedSuperLow;
		} else {
			return true;
		}
	}

	public static function load():Void {
		if (FlxG.save.data.superLowQuality == null) {
			FlxG.save.data.superLowQuality = false;
		}
		savedSuperLow = FlxG.save.data.superLowQuality == true;
		potatoMode = FlxG.save.data.potatoMode == true || FlxG.save.data.potatoSprites == true;
		#if js
		var modeChoice:Dynamic = Reflect.field(Browser.window, "goldenPotatoMode");
		if (modeChoice != null) {
			potatoMode = modeChoice == true;
		} else {
			try {
				var storedMode:Null<String> = Browser.window.localStorage.getItem("goldenApple.potatoMode");
				if (storedMode != null) {
					potatoMode = storedMode == "true";
				}
			} catch (e:Dynamic) {
				haxe.NativeStackTrace.lastError = e;
			}
		}
		#end
		FlxG.save.data.potatoMode = potatoMode;
		Reflect.deleteField(FlxG.save.data, "potatoSprites");
		depthBackgrounds = FlxG.save.data.depthBackgrounds == true;
		#if js
		var depthChoice:Dynamic = Reflect.field(Browser.window, "goldenDepthBackgrounds");
		if (depthChoice != null) {
			depthBackgrounds = depthChoice == true;
		} else {
			try {
				var storedDepth:Null<String> = Browser.window.localStorage.getItem("goldenApple.depthBackgrounds");
				if (storedDepth != null) {
					depthBackgrounds = storedDepth == "true";
				}
			} catch (e:Dynamic) {
				haxe.NativeStackTrace.lastError = e;
			}
		}
		#end
		FlxG.save.data.depthBackgrounds = depthBackgrounds;
		apply();
	}

	public static function toggle():Void {
		savedSuperLow = !savedSuperLow;
		FlxG.save.data.superLowQuality = savedSuperLow;
		FlxG.save.flush();
		apply();
	}

	public static function togglePotatoMode():Void {
		potatoMode = !potatoMode;
		FlxG.save.data.potatoMode = potatoMode;
		FlxG.save.flush();
		#if js
		Reflect.setField(Browser.window, "goldenPotatoMode", potatoMode);
		try {
			Browser.window.localStorage.setItem("goldenApple.potatoMode", Std.string(potatoMode));
		} catch (e:Dynamic) {
			haxe.NativeStackTrace.lastError = e;
		}
		#end
		apply();
	}

	public static function toggleDepthBackgrounds():Void {
		depthBackgrounds = !depthBackgrounds;
		FlxG.save.data.depthBackgrounds = depthBackgrounds;
		FlxG.save.flush();
		#if js
		Reflect.setField(Browser.window, "goldenDepthBackgrounds", depthBackgrounds);
		try {
			Browser.window.localStorage.setItem("goldenApple.depthBackgrounds", Std.string(depthBackgrounds));
		} catch (e:Dynamic) {
			haxe.NativeStackTrace.lastError = e;
		}
		#end
	}

	public static function apply():Void {
		#if js
		Browser.document.body.classList.toggle("potato-mode", potatoMode);
		#end
		GoldenPotatoMode.apply();
		if (Lib.current.stage != null) {
			var tmp:Bool = potatoMode || savedSuperLow;
			Lib.current.stage.quality = tmp ? StageQuality.LOW : StageQuality.BEST;
		}
		if ((potatoMode || savedSuperLow) && FlxG.cameras != null) {
			for (camera in FlxG.cameras.list) {
				camera.setFilters([]);
			}
		}
	}

	public static function shadersEnabled():Bool {
		return !(potatoMode || savedSuperLow);
	}

	public static function antialiasingEnabled():Bool {
		return !(potatoMode || savedSuperLow);
	}
}
