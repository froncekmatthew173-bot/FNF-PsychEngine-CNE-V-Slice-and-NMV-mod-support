package states.stages;

import states.stages.objects.*;
import GoldenWavySprite;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.util.FlxAxes;

class GoldenInspicableStage extends GoldenDepthGroup {
	public var headroom:FlxSprite;
	public var headroomShader:GoldenHeadroomShader;
	public var shade:FlxSprite;
	public var sectionFlash:FlxSprite;
	public var zoomBlackout:FlxSprite;
	public var back:FlxSprite;
	public var front:FlxSprite;
	public var disruptor:GoldenWavySprite;
	public var backShader:GoldenTubeShader;
	public var frontShader:GoldenTubeShader;

	public function new() {
		super(0);

		// --- Disruptor ---
		disruptor = new GoldenWavySprite(-600, -200);
		disruptor.loadGraphic(Paths.getPath("images/golden/inspicable/disruptor.png", "IMAGE"));
		if (disruptor.waveShader.uSpeed != null)
			disruptor.waveShader.uSpeed.value = [1.45];
		if (disruptor.waveShader.uFrequency != null)
			disruptor.waveShader.uFrequency.value = [1.2];
		if (disruptor.waveShader.uWaveAmplitude != null)
			disruptor.waveShader.uWaveAmplitude.value = [.275];
		disruptor.alpha = .25;
		disruptor.scrollFactor.set(.1, .1);
		disruptor.scale.set(1.153846, 1.153846);
		add(disruptor);

		// --- Back Layer ---
		back = new FlxSprite(-275, 35).loadGraphic(Paths.getPath("images/golden/inspicable/backLayer.png", "IMAGE"));
		backShader = new GoldenTubeShader();
		if (!GoldenQuality.potatoMode && !GoldenQuality.savedSuperLow)
			back.shader = backShader;

		back.scale.set(1.153846, 1.153846);
		back.scrollFactor.set(.5, .75);
		add(back);

		// --- Front Layer ---
		front = new FlxSprite(-275, 35).loadGraphic(Paths.getPath("images/golden/inspicable/frontLayer.png", "IMAGE"));
		frontShader = new GoldenTubeShader();

		if (frontShader.speed != null)
			frontShader.speed.value = [.125];

		if (frontShader.verticalAmount != null)
			frontShader.verticalAmount.value = [.075];

		if (frontShader.verticalSpeed != null)
			frontShader.verticalSpeed.value = [.15];

		if (frontShader.verticalOffset != null)
			frontShader.verticalOffset.value = [.2];

		if (!GoldenQuality.potatoMode && !GoldenQuality.savedSuperLow)
			front.shader = frontShader;

		front.scale.set(1.153846, 1.153846);
		front.scrollFactor.set(.5, .75);
		add(front);

		// --- Shade ---
		shade = new FlxSprite().makeGraphic(1280, 720, -16777216);
		shade.scrollFactor.set(0, 0);
		add(shade);

		// --- Headroom ---
		headroom = new FlxSprite().makeGraphic(1280, 720, -1);
		headroomShader = new GoldenHeadroomShader();
		if (!GoldenQuality.potatoMode && !GoldenQuality.savedSuperLow)
			headroom.shader = headroomShader;

		headroom.alpha = 0;
		headroom.scrollFactor.set(0, 0);
		add(headroom);

		// --- Section Flash ---
		sectionFlash = new FlxSprite().makeGraphic(1280, 720, -1);
		sectionFlash.scrollFactor.set(0, 0);
		add(sectionFlash);

		// --- Zoom Blackout ---
		zoomBlackout = new FlxSprite().makeGraphic(1280, 720, -16777216);
		zoomBlackout.scrollFactor.set(0, 0);
		add(zoomBlackout);

		// --- Disable antialiasing for all sprites ---
		for (sprite in members)
			if (Std.isOfType(sprite, FlxSprite))
				cast(sprite, FlxSprite).antialiasing = false;

		sync(0);
	}

	// --- Utility functions ---
	public static function clamp(value:Float):Float
		return Math.max(0, Math.min(1, value));

	public static function mix(a:Float, b:Float, t:Float):Float {
		t = clamp(t);
		t = t * t * (3 - 2 * t);
		return a + (b - a) * t;
	}

	public static function headroomPose(seconds:Float):Array<Float> {
		var t = seconds % 7.9;
		var vertical = mix(.32, 0, (t - .1) / 3);
		var zoom = mix(1.2, 2.3, t / 1.5);
		var yaw = mix(45, 0, t - .75);
		var roll = t < 1.75 ? 0 : t < 2.75 ? mix(0, -115, t - 1.75) : t < 4.75 ? mix(-115, 75, (t - 2.75) / 2) : mix(75, 180, (t - 4.75) / 1.2);

		if (t >= 4.75)
			yaw = mix(0, 135, (t - 4.75) / 1.195);
		if (t >= 5.95) {
			vertical = mix(0, .32, (t - 5.95) / 1.95);
			zoom = mix(2.3, 1.2, (t - 5.95) / 1.95);
			yaw = mix(135, 45, (t - 5.95) / 1.95);
			roll = mix(180, 0, (t - 5.95) / 1.95);
		}

		return [vertical, yaw, roll, zoom];
	}

	public function sync(time:Float):Void {
		if (GoldenQuality.potatoMode) {
			shade.visible = false;
			headroom.visible = false;
			sectionFlash.visible = false;
			zoomBlackout.visible = false;
			return;
		}

		var seconds = Math.max(0, time) / 1000;

		// Shader time updates
		if (backShader.iTime != null)
			backShader.iTime.value[0] = seconds + 1;
		if (frontShader.iTime != null)
			frontShader.iTime.value[0] = seconds;
		if (disruptor.waveShader.iTime != null)
			disruptor.waveShader.iTime.value[0] = seconds;

		// Shade pulsing
		var beat = Math.max(0, time) * 201 / 60000;
		var base = (beat >= 228 && beat < 356) ? 0.6 : 0.4;
		shade.alpha = clamp(base + Math.sin(seconds) / 2.5);

		// Headroom animation
		var entry = seconds - 68.0597;
		var exit = seconds - 106.2686;
		headroom.alpha = (entry >= 0 && exit < 1) ? 1 : 0;

		var pose = headroomPose(Math.max(0, entry));
		if (headroomShader.fake_pitch != null)
			headroomShader.fake_pitch.value[0] = pose[0];

		if (headroomShader.pitch != null)
			headroomShader.pitch.value[0] = pose[1] * Math.PI / 180;

		if (headroomShader.roll != null)
			headroomShader.roll.value[0] = pose[2] * Math.PI / 180;

		if (headroomShader.zoom != null)
			headroomShader.zoom.value[0] = pose[3];

		if (headroomShader.colorR != null)
			headroomShader.colorR.value[0] = exit >= 0 ? 0.3686 * (1 - clamp(exit)) : 0;

		if (headroomShader.colorG != null)
			headroomShader.colorG.value[0] = exit >= 0 ? 0 : 0.9411;

		// Section flash
		sectionFlash.alpha = .76 * (entry >= 0 && entry < .5 ? 1 - entry / .5 : exit >= 0 && exit < .5 ? 1 - exit / .5 : 0);

		// Zoom blackout
		var flash = seconds - 86.8656;
		var rise = 0.199;
		zoomBlackout.alpha = flash < 0 ? 0 : flash < rise ? flash / rise : 1 - clamp((flash - rise) / .2);

		// Center & scale overlays
		for (overlay in [shade, headroom, sectionFlash, zoomBlackout]) {
			overlay.scale.set(1 / FlxG.camera.zoom, 1 / FlxG.camera.zoom);
			overlay.updateHitbox();
			overlay.x = (FlxG.width - overlay.width) / 2;
			overlay.y = (FlxG.height - overlay.height) / 2;
		}
	}
}
