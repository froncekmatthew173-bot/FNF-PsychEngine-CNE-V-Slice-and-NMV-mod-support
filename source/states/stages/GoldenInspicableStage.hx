package states.stages;

import flixel.FlxG;
import flixel.FlxSprite;

import states.stages.objects.*;
import GoldenWavySprite;

class GoldenInspicableStage extends GoldenDepthGroup
{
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

	public function new()
	{
		super(0);

		createDisruptor();
		createBackground();
		createForeground();
		createOverlays();

		for (sprite in members)
		{
			if (Std.isOfType(sprite, FlxSprite))
				cast(sprite, FlxSprite).antialiasing = false;
		}

		sync(0);
	}

	function createDisruptor():Void
	{
		disruptor = new GoldenWavySprite(-600, -200);

		disruptor.loadGraphic(
			Paths.getPath(
				"images/golden/inspicable/disruptor.png",
				"IMAGE"
			)
		);

		if (disruptor.waveShader.uSpeed != null)
			disruptor.waveShader.uSpeed.value = [1.45];

		if (disruptor.waveShader.uFrequency != null)
			disruptor.waveShader.uFrequency.value = [1.2];

		if (disruptor.waveShader.uWaveAmplitude != null)
			disruptor.waveShader.uWaveAmplitude.value = [0.275];

		disruptor.alpha = 0.25;
		disruptor.scrollFactor.set(0.1, 0.1);
		disruptor.scale.set(1.153846, 1.153846);

		add(disruptor);
	}

	function createBackground():Void
	{
		back = new FlxSprite(-275, 35);

		back.loadGraphic(
			Paths.getPath(
				"images/golden/inspicable/backLayer.png",
				"IMAGE"
			)
		);

		backShader = new GoldenTubeShader();

		if (!(GoldenQuality.potatoMode || GoldenQuality.savedSuperLow))
			back.shader = backShader;

		back.scrollFactor.set(0.5, 0.75);
		back.scale.set(1.153846, 1.153846);

		add(back);
	}

	function createForeground():Void
	{
		front = new FlxSprite(-275, 35);

		front.loadGraphic(
			Paths.getPath(
				"images/golden/inspicable/frontLayer.png",
				"IMAGE"
			)
		);

		frontShader = new GoldenTubeShader();

		if (frontShader.speed != null)
			frontShader.speed.value = [0.125];

		if (frontShader.verticalAmount != null)
			frontShader.verticalAmount.value = [0.075];

		if (frontShader.verticalSpeed != null)
			frontShader.verticalSpeed.value = [0.15];

		if (frontShader.verticalOffset != null)
			frontShader.verticalOffset.value = [0.2];

		if (!(GoldenQuality.potatoMode || GoldenQuality.savedSuperLow))
			front.shader = frontShader;

		front.scrollFactor.set(0.5, 0.75);
		front.scale.set(1.153846, 1.153846);

		add(front);
	}

	function createOverlays():Void
	{
		shade = new FlxSprite().makeGraphic(
			1280,
			720,
			0xFF000000
		);

		shade.scrollFactor.set();
		add(shade);

		headroom = new FlxSprite().makeGraphic(
			1280,
			720,
			0xFFFFFFFF
		);

		headroomShader = new GoldenHeadroomShader();

		if (!(GoldenQuality.potatoMode || GoldenQuality.savedSuperLow))
			headroom.shader = headroomShader;

		headroom.alpha = 0;
		headroom.scrollFactor.set();

		add(headroom);

		sectionFlash = new FlxSprite().makeGraphic(
			1280,
			720,
			0xFFFFFFFF
		);

		sectionFlash.scrollFactor.set();
		add(sectionFlash);

		zoomBlackout = new FlxSprite().makeGraphic(
			1280,
			720,
			0xFF000000
		);

		zoomBlackout.scrollFactor.set();
		add(zoomBlackout);
	}

	inline static function clamp(v:Float):Float
	{
		return Math.max(0, Math.min(1, v));
	}

	inline static function mix(a:Float, b:Float, t:Float):Float
	{
		t = clamp(t);
		t = t * t * (3 - 2 * t);
		return a + ((b - a) * t);
	}

	static function headroomPose(seconds:Float):Array<Float>
	{
		var t = seconds % 7.9;

		var vertical = mix(0.32, 0.0, (t - 0.1) / 3.0);
		var zoom = mix(1.2, 2.3, t / 1.5);
		var yaw = mix(45.0, 0.0, t - 0.75);

		var roll =
			t < 1.75
				? 0.0
				: t < 2.75
				? mix(0.0, -115.0, t - 1.75)
				: t < 4.75
				? mix(-115.0, 75.0, (t - 2.75) / 2.0)
				: mix(75.0, 180.0, (t - 4.75) / 1.2);

		if (t >= 4.75)
			yaw = mix(0.0, 135.0, (t - 4.75) / 1.195);

		if (t >= 5.95)
		{
			vertical = mix(0.0, 0.32, (t - 5.95) / 1.95);
			zoom = mix(2.3, 1.2, (t - 5.95) / 1.95);
			yaw = mix(135.0, 45.0, (t - 5.95) / 1.95);
			roll = mix(180.0, 0.0, (t - 5.95) / 1.95);
		}

		return [vertical, yaw, roll, zoom];
	}

	public function sync(time:Float):Void
	{
		if (GoldenQuality.potatoMode)
		{
			shade.visible = false;
			headroom.visible = false;
			sectionFlash.visible = false;
			zoomBlackout.visible = false;
			return;
		}

		var seconds = Math.max(0, time) / 1000.0;

		if (backShader != null && backShader.iTime != null)
			backShader.iTime.value[0] = seconds + 1.0;

		if (frontShader != null && frontShader.iTime != null)
			frontShader.iTime.value[0] = seconds;

		if (
			disruptor != null &&
			disruptor.waveShader != null &&
			disruptor.waveShader.iTime != null
		)
		{
			disruptor.waveShader.iTime.value[0] = seconds;
		}

		var beat = Math.max(0, time) * 201 / 60000;
		var base = (beat >= 228 && beat < 356) ? 0.6 : 0.4;

		shade.alpha = clamp(base + Math.sin(seconds) / 2.5);

		var entry = seconds - 68.0597;
		var exit = seconds - 106.2686;

		headroom.alpha =
			(entry >= 0 && exit < 1)
				? 1
				: 0;

		var pose = headroomPose(
			Math.max(0, entry)
		);

		if (headroomShader != null)
		{
			if (headroomShader.fake_pitch != null)
				headroomShader.fake_pitch.value[0] = pose[0];

			if (headroomShader.pitch != null)
				headroomShader.pitch.value[0] =
					pose[1] * Math.PI / 180;

			if (headroomShader.roll != null)
				headroomShader.roll.value[0] =
					pose[2] * Math.PI / 180;

			if (headroomShader.zoom != null)
				headroomShader.zoom.value[0] =
					pose[3];

			if (headroomShader.colorR != null)
			{
				headroomShader.colorR.value[0] =
					exit >= 0
						? 0.3686 * (1 - clamp(exit))
						: 0;
			}

			if (headroomShader.colorG != null)
			{
				headroomShader.colorG.value[0] =
					exit >= 0
						? 0
						: 0.9411;
			}
		}

		sectionFlash.alpha =
			0.76 *
			(
				entry >= 0 && entry < 0.5
				? 1 - entry / 0.5
				: exit >= 0 && exit < 0.5
				? 1 - exit / 0.5
				: 0
			);

		var flash = seconds - 86.8656;
		var rise = 0.199;

		zoomBlackout.alpha =
			flash < 0
			? 0
			: flash < rise
			? flash / rise
			: 1 - clamp((flash - rise) / 0.2);

		for (overlay in [
			shade,
			headroom,
			sectionFlash,
			zoomBlackout
		])
		{
			overlay.scale.set(
				1 / FlxG.camera.zoom,
				1 / FlxG.camera.zoom
			);

			overlay.updateHitbox();

			overlay.x =
				(FlxG.width - overlay.width) * 0.5;

			overlay.y =
				(FlxG.height - overlay.height) * 0.5;
		}
	}
}
