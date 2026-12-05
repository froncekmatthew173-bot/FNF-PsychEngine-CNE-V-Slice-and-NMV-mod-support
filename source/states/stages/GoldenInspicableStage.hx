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
		this.disruptor = new GoldenWavySprite(-600, -200);
		this.disruptor.loadGraphic(Paths.getPath("images/" + "golden/inspicable/disruptor" + ".png", "IMAGE"));
		if (this.disruptor.waveShader.uSpeed != null) this.disruptor.waveShader.uSpeed.value = [1.45];
		if (this.disruptor.waveShader.uFrequency != null) this.disruptor.waveShader.uFrequency.value = [1.2];
		if (this.disruptor.waveShader.uWaveAmplitude != null) this.disruptor.waveShader.uWaveAmplitude.value = [.275];
		this.disruptor.alpha = .25;
		this.disruptor.scrollFactor.set(.1, .1);
		this.add(this.disruptor);
		this.back = new FlxSprite(-275, 35).loadGraphic(Paths.getPath("images/" + "golden/inspicable/backLayer" + ".png", "IMAGE"));
		this.backShader = new GoldenTubeShader();
		if (!((GoldenQuality.potatoMode == true) || (GoldenQuality.savedSuperLow == true))) {
			this.back.shader = this.backShader;
		}
		this.add(this.back);
		this.front = new FlxSprite(-275, 35).loadGraphic(Paths.getPath("images/" + "golden/inspicable/frontLayer" + ".png", "IMAGE"));
		this.frontShader = new GoldenTubeShader();
		this.frontShader.speed.value = [.125];
		this.frontShader.verticalAmount.value = [.075];
		this.frontShader.verticalSpeed.value = [.15];
		this.frontShader.verticalOffset.value = [.2];
		if (!((GoldenQuality.potatoMode == true) || (GoldenQuality.savedSuperLow == true))) {
			this.front.shader = this.frontShader;
		}
		this.add(this.front);
		var s = this.disruptor;
		s.scale.set(1.15384615384615374, 1.15384615384615374);
		var s = this.back;
		s.scale.set(1.15384615384615374, 1.15384615384615374);
		var s = this.front;
		s.scale.set(1.15384615384615374, 1.15384615384615374);
		this.backShader.verticalAmount.value = [.075];
		this.backShader.verticalSpeed.value = [.15];
		this.backShader.verticalOffset.value = [.2];
		this.back.scrollFactor.set(.5, .75);
		this.front.scrollFactor.set(.5, .75);
		this.shade = new FlxSprite().makeGraphic(1280, 720, -16777216);
		this.add(this.shade);
		this.headroom = new FlxSprite().makeGraphic(1280, 720, -1);
		this.headroomShader = new GoldenHeadroomShader();
		if (!((GoldenQuality.potatoMode == true) || (GoldenQuality.savedSuperLow == true))) {
			this.headroom.shader = this.headroomShader;
		}
		this.headroom.alpha = 0;
		this.add(this.headroom);
		this.sectionFlash = new FlxSprite().makeGraphic(1280, 720, -1);
		this.add(this.sectionFlash);
		this.zoomBlackout = new FlxSprite().makeGraphic(1280, 720, -16777216);
		this.add(this.zoomBlackout);
		var s = this.shade;
		s.scrollFactor.set();
		var s = this.headroom;
		s.scrollFactor.set();
		var s = this.sectionFlash;
		s.scrollFactor.set();
		var s = this.zoomBlackout;
		s.scrollFactor.set();
		var _g = 0;
		var _g1 = this.members;
		while (_g < _g1.length) {
			var s = _g1[_g];
			++_g;
			if (Std.isOfType(s, FlxSprite)) {
				var sprite:FlxSprite = cast s;
				sprite.antialiasing = false;
			}
		}
		this.sync(0);
	}

	public static function clamp(value:Float):Float {
		return Math.max(0, Math.min(1, value));
	}

	public static function mix(a:Float, b:Float, t:Float):Float {
		t = GoldenInspicableStage.clamp(t);
		t = t * t * (3 - 2 * t);
		return a + (b - a) * t;
	}

	public static function headroomPose(seconds:Float):Array<Float> {
		var t = seconds % 7.9;
		var vertical = GoldenInspicableStage.mix(.32, 0, (t - .1) / 3);
		var zoom = GoldenInspicableStage.mix(1.2, 2.3, t / 1.5);
		var yaw = GoldenInspicableStage.mix(45, 0, t - .75);
		var roll = t < 1.75 ? 0 : t < 2.75 ? GoldenInspicableStage.mix(0, -115, t - 1.75) : t < 4.75 ? GoldenInspicableStage.mix(-115, 75, (t - 2.75) / 2) : GoldenInspicableStage.mix(75, 180, (t - 4.75) / 1.2);
		if (t >= 4.75) {
			yaw = GoldenInspicableStage.mix(0, 135, (t - 4.75) / 1.195);
		}
		if (t >= 5.95) {
			vertical = GoldenInspicableStage.mix(0, .32, (t - 5.95) / 1.95);
			zoom = GoldenInspicableStage.mix(2.3, 1.2, (t - 5.95) / 1.95);
			yaw = GoldenInspicableStage.mix(135, 45, (t - 5.95) / 1.95);
			roll = GoldenInspicableStage.mix(180, 0, (t - 5.95) / 1.95);
		}
		return [vertical, yaw, roll, zoom];
	}

	public function sync(time:Float):Void {
		if (GoldenQuality.potatoMode == true) {
			var s = this.shade;
			s.visible = false;
			var s = this.headroom;
			s.visible = false;
			var s = this.sectionFlash;
			s.visible = false;
			var s = this.zoomBlackout;
			s.visible = false;
			return;
		}
		var seconds = Math.max(0, time) / 1000;
		if (this.backShader.iTime != null) this.backShader.iTime.value[0] = seconds + 1;
		if (this.frontShader.iTime != null) this.frontShader.iTime.value[0] = seconds;
		if (this.disruptor.waveShader.iTime != null) this.disruptor.waveShader.iTime.value[0] = seconds;
		var beat = Math.max(0, time) * 201 / 60000;
		var base = beat >= 228 && beat < 356 ? 0.6 : 0.4;
		this.shade.alpha = Math.max(0, Math.min(1, base + Math.sin(seconds) / 2.5));
		var entry = seconds - 68.0597014925373145;
		var exit = seconds - 106.268656716417908;
		this.headroom.alpha = entry >= 0 && exit < 1 ? 1 : 0;
		var pose = GoldenInspicableStage.headroomPose(Math.max(0, entry));
		this.headroomShader.fake_pitch.value[0] = pose[0];
		this.headroomShader.pitch.value[0] = pose[1] * Math.PI / 180;
		this.headroomShader.roll.value[0] = pose[2] * Math.PI / 180;
		this.headroomShader.zoom.value[0] = pose[3];
		this.headroomShader.colorR.value[0] = exit >= 0 ? 0.36862745098039218 * (1 - GoldenInspicableStage.clamp(exit)) : 0;
		this.headroomShader.colorG.value[0] = exit >= 0 ? 0 : 0.941176470588235281;
		this.sectionFlash.alpha = .76 * (entry >= 0 && entry < .5 ? 1 - entry / .5 : exit >= 0 && exit < .5 ? 1 - exit / .5 : 0);
		var flash = seconds - 86.8656716417910388;
		var rise = 0.199004975124378092;
		this.zoomBlackout.alpha = flash < 0 ? 0 : flash < rise ? flash / rise : 1 - GoldenInspicableStage.clamp((flash - rise) / .2);
		var s = this.shade;
		s.scale.set(1 / FlxG.camera.zoom, 1 / FlxG.camera.zoom);
		s.updateHitbox();
		var axes = FlxAxes.XY;
		var tmp:Bool;
		switch (axes) {
			case X, XY:
				tmp = true;
			default:
				tmp = false;
		}
		if (tmp) {
			s.x = (FlxG.width - s.width) / 2;
		}
		var tmp:Bool;
		switch (axes) {
			case Y, XY:
				tmp = true;
			default:
				tmp = false;
		}
		if (tmp) {
			s.y = (FlxG.height - s.height) / 2;
		}
		var s = this.headroom;
		s.scale.set(1 / FlxG.camera.zoom, 1 / FlxG.camera.zoom);
		s.updateHitbox();
		var axes = FlxAxes.XY;
		var tmp:Bool;
		switch (axes) {
			case X, XY:
				tmp = true;
			default:
				tmp = false;
		}
		if (tmp) {
			s.x = (FlxG.width - s.width) / 2;
		}
		var tmp:Bool;
		switch (axes) {
			case Y, XY:
				tmp = true;
			default:
				tmp = false;
		}
		if (tmp) {
			s.y = (FlxG.height - s.height) / 2;
		}
		var s = this.sectionFlash;
		s.scale.set(1 / FlxG.camera.zoom, 1 / FlxG.camera.zoom);
		s.updateHitbox();
		var axes = FlxAxes.XY;
		var tmp:Bool;
		switch (axes) {
			case X, XY:
				tmp = true;
			default:
				tmp = false;
		}
		if (tmp) {
			s.x = (FlxG.width - s.width) / 2;
		}
		var tmp:Bool;
		switch (axes) {
			case Y, XY:
				tmp = true;
			default:
				tmp = false;
		}
		if (tmp) {
			s.y = (FlxG.height - s.height) / 2;
		}
		var s = this.zoomBlackout;
		s.scale.set(1 / FlxG.camera.zoom, 1 / FlxG.camera.zoom);
		s.updateHitbox();
		var axes = FlxAxes.XY;
		var tmp:Bool;
		switch (axes) {
			case X, XY:
				tmp = true;
			default:
				tmp = false;
		}
		if (tmp) {
			s.x = (FlxG.width - s.width) / 2;
		}
		var tmp:Bool;
		switch (axes) {
			case Y, XY:
				tmp = true;
			default:
				tmp = false;
		}
		if (tmp) {
			s.y = (FlxG.height - s.height) / 2;
		}
	}
}
