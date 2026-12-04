package;

import flixel.FlxG;
import flixel.FlxCamera;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxTypedGroup;
import PlayState;
import GoldenQuality;
import GoldenMenuRGBShader;

class GoldenPotatoMode {
	static var installed:Bool = false;
	static var nextSweep:Float = 0;
	static var lastMode:Dynamic = null;
	static var cameraFlashes:Array<{camera:FlxCamera, alpha:Float}> = [];

	public static function install():Void {
		if (installed) {
			return;
		}
		installed = true;
		FlxG.signals.postStateSwitch.add(function() {
			nextSweep = 0;
			apply();
		});
		FlxG.signals.postUpdate.add(function() {
			if (!GoldenQuality.potatoMode) {
				return;
			}
			nextSweep -= FlxG.elapsed;
			if (nextSweep <= 0) {
				nextSweep = .5;
				stripEffects(FlxG.game._state);
			}
		});
		FlxG.signals.preDraw.add(beforeDraw);
		FlxG.signals.postDraw.add(afterDraw);
		apply();
	}

	public static function beforeDraw():Void {
		cameraFlashes.resize(0);
		if (!GoldenQuality.potatoMode) {
			return;
		}
		for (camera in FlxG.cameras.list) {
			cameraFlashes.push({camera: camera, alpha: camera._fxFlashAlpha});
			camera._fxFlashAlpha = 0;
			camera.updateFlashSpritePosition();
			camera.angle = 0;
			camera.filtersEnabled = false;
			if (camera._filters != null && camera._filters.length > 0) {
				camera.setFilters([]);
			}
			camera.flashSprite.filters = null;
		}
		if (Std.isOfType(FlxG.game._state, PlayState)) {
			var state:PlayState = FlxG.game._state;
			if (state.camHUD != null) {
				state.camHUD.zoom = 1;
			}
			if (state.tunnelVision != null) {
				var tunnel = state.tunnelVision;
				if (tunnel.dim != null) {
					tunnel.dim.visible = false;
				}
				if (tunnel.explosion != null) {
					tunnel.explosion.visible = false;
				}
				if (tunnel.trail != null) {
					tunnel.trail.visible = false;
				}
				if (tunnel.finalFade != null && tunnel.finalFade.color != -16777216) {
					tunnel.finalFade.alpha = 0;
				}
			}
			if (state.frustExtras != null) {
				var extras = state.frustExtras;
				var sprite = extras.dim;
				if (sprite != null) {
					sprite.visible = false;
				}
				sprite = extras.topBar;
				if (sprite != null) {
					sprite.visible = false;
				}
				sprite = extras.bottomBar;
				if (sprite != null) {
					sprite.visible = false;
				}
				if (extras.orthoExtras != null) {
					for (sprite in extras.orthoExtras.border) {
						if (sprite != null) {
							sprite.visible = false;
						}
					}
				}
			}
			if (state.frustrationStage != null && state.frustrationStage.screen != null) {
				state.frustrationStage.screen.visible = false;
			}
			if (state.frustStage != null) {
				if (state.frustStage.overlay != null) {
					state.frustStage.overlay.visible = false;
				}
				if (state.frustStage.light != null) {
					state.frustStage.light.visible = false;
				}
				var sceneLayers = state.frustStage.sceneLayers;
				var nameKeys = [for (k in sceneLayers.keys()) k];
				for (name in nameKeys) {
					if (name.indexOf("particle") >= 0 || name.indexOf("Glow") >= 0 || name == "gradient") {
						sceneLayers.get(name).visible = false;
					}
				}
			}
		}
	}

	public static function afterDraw():Void {
		for (saved in cameraFlashes) {
			if (saved.camera != null) {
				saved.camera._fxFlashAlpha = saved.alpha;
			}
		}
		cameraFlashes.resize(0);
	}

	public static function apply():Void {
		if (installed && FlxG.game != null) {
			if (lastMode != GoldenQuality.potatoMode) {
				nextSweep = 0;
			}
			lastMode = GoldenQuality.potatoMode;
		}
	}

	public static function stripEffects(object:Dynamic):Void {
		if (object == null) {
			return;
		}
		if (Std.isOfType(object, FlxSprite)) {
			var sprite:FlxSprite = object;
			sprite.antialiasing = false;
			if (sprite.graphic != null && sprite.graphic.assetsKey != null && !Std.isOfType(sprite.shader, GoldenMenuRGBShader)) {
				sprite.shader = null;
			}
		}
		if (Std.isOfType(object, FlxTypedGroup)) {
			var group:FlxTypedGroup<Dynamic> = object;
			for (member in group.members) {
				stripEffects(member);
			}
		}
		if (Std.isOfType(object, FlxState)) {
			var state:FlxState = object;
			if (state.subState != null) {
				stripEffects(state.subState);
			}
		}
	}
}
