package backend;

import openfl.utils.Assets;
import haxe.Json;
import backend.Song;
import psychlua.ModchartSprite;

typedef StageFile = {
	var directory:String;
	var defaultZoom:Float;
	@:optional var isPixelStage:Null<Bool>;
	var stageUI:String;

	var boyfriend:Array<Dynamic>;
	var girlfriend:Array<Dynamic>;
	var opponent:Array<Dynamic>;
	var hide_girlfriend:Bool;

	var camera_boyfriend:Array<Float>;
	var camera_opponent:Array<Float>;
	var camera_girlfriend:Array<Float>;
	var camera_speed:Null<Float>;
	@:optional var boyfriend_scale:Null<Float>;
	@:optional var opponent_scale:Null<Float>;
	@:optional var girlfriend_scale:Null<Float>;
	@:optional var nativeStage:Null<Bool>;

	@:optional var preload:Dynamic;
	@:optional var objects:Array<Dynamic>;
	@:optional var _editorMeta:Dynamic;
}

enum abstract LoadFilters(Int) from Int from UInt to Int to UInt
{
	var LOW_QUALITY:Int = (1 << 0);
	var HIGH_QUALITY:Int = (1 << 1);

	var STORY_MODE:Int = (1 << 2);
	var FREEPLAY:Int = (1 << 3);
}

class StageData {
	public static function dummy():StageFile
	{
		return {
			directory: "",
			defaultZoom: 0.9,
			stageUI: "normal",

			boyfriend: [770, 100],
			girlfriend: [400, 130],
			opponent: [100, 100],
			hide_girlfriend: false,

			camera_boyfriend: [0, 0],
			camera_opponent: [0, 0],
			camera_girlfriend: [0, 0],
			camera_speed: 1,

			_editorMeta: {
				gf: "gf",
				dad: "dad",
				boyfriend: "bf"
			}
		};
	}

	public static var forceNextDirectory:String = null;
	public static function loadDirectory(SONG:SwagSong) {
		var stage:String = '';
		if(SONG.stage != null)
			stage = SONG.stage;
		else if(Song.loadedSongName != null)
			stage = vanillaSongStage(Paths.formatToSongPath(Song.loadedSongName));
		else
			stage = 'stage';

		var stageFile:StageFile = getStageFile(stage);
		forceNextDirectory = (stageFile != null) ? stageFile.directory : ''; //preventing crashes
	}

	public static function getStageFile(stage:String):StageFile {
		var psychPath:String = Paths.getPath('stages/$stage.json', TEXT, null, true);
		var raw:String = readText(psychPath);
		if(raw != null)
		{
			try
			{
				var parsed:Dynamic = Json.parse(raw);
				if(Reflect.field(parsed, 'defaultZoom') != null && Reflect.field(parsed, 'boyfriend') != null &&
					Reflect.field(parsed, 'girlfriend') != null && Reflect.field(parsed, 'opponent') != null)
					return cast tjson.TJSON.parse(raw);
			}
			catch(e:Dynamic)
			{
				trace('Failed to parse Psych stage "$psychPath": $e');
			}
		}

		var funkinPath:String = Paths.getPath('data/stages/$stage.json', TEXT);
		raw = readText(funkinPath);
		if(raw != null)
		{
			try
			{
				return fromFunkinStage(Json.parse(raw));
			}
			catch(e:Dynamic)
			{
				trace('Failed to parse Funkin stage "$funkinPath": $e');
			}
		}

		var codenamePath:String = Paths.getPath('data/stages/$stage.xml', TEXT);
		raw = readText(codenamePath);
		if(raw != null)
		{
			try
			{
				return fromCodenameStage(Xml.parse(raw).firstElement());
			}
			catch(e:Dynamic)
			{
				trace('Failed to parse Codename stage "$codenamePath": $e');
			}
		}
		return dummy();
	}

	static function readText(path:String):String
	{
		#if MODS_ALLOWED
		if(FileSystem.exists(path)) return File.getContent(path);
		#end
		return Assets.exists(path, TEXT) ? Assets.getText(path) : null;
	}

	static function fromFunkinStage(data:Dynamic):StageFile
	{
		if(data == null || data.props == null)
			throw 'Funkin stage data must contain a props array.';

		var file:StageFile = dummy();
		file.nativeStage = true;
		file.directory = data.directory != null ? Std.string(data.directory) : '';
		file.defaultZoom = numberValue(Reflect.field(data, 'cameraZoom'), file.defaultZoom);
		var stageCharacters:Dynamic = Reflect.field(data, 'characters');
		if(stageCharacters != null)
		{
			setFunkinCharacter(file, 'boyfriend', Reflect.field(stageCharacters, 'bf'));
			setFunkinCharacter(file, 'opponent', Reflect.field(stageCharacters, 'dad'));
			setFunkinCharacter(file, 'girlfriend', Reflect.field(stageCharacters, 'gf'));
		}

		var orderedObjects:Array<Dynamic> = [];
		for(prop in (cast data.props:Array<Dynamic>))
		{
			if(prop == null || Reflect.field(prop, 'assetPath') == null || Reflect.field(prop, 'position') == null)
				continue;

			var asset:String = Std.string(prop.assetPath);
			var scale:Dynamic = Reflect.field(prop, 'scale');
			var scaleArray:Array<Float> = [1, 1];
			if(Std.isOfType(scale, Array))
			{
				var values:Array<Dynamic> = cast scale;
				if(values.length > 0) scaleArray[0] = numberValue(values[0], 1);
				if(values.length > 1) scaleArray[1] = numberValue(values[1], scaleArray[0]);
			}
			else
			{
				var uniformScale:Float = numberValue(scale, 1);
				scaleArray = [uniformScale, uniformScale];
			}

			var position:Array<Dynamic> = cast prop.position;
			var animations:Array<Dynamic> = [];
			var images:Array<String> = [asset.startsWith('images/') ? asset.substr('images/'.length) : asset];
			if(Reflect.field(prop, 'animations') != null)
				for(anim in (cast prop.animations:Array<Dynamic>))
				{
					if(anim == null || Reflect.field(anim, 'name') == null) continue;
					var animationAsset:String = Reflect.field(anim, 'assetPath');
					if(animationAsset != null)
					{
						if(animationAsset.startsWith('images/')) animationAsset = animationAsset.substr('images/'.length);
						if(!images.contains(animationAsset)) images.push(animationAsset);
					}
					animations.push({
						anim: anim.name,
						name: Reflect.field(anim, 'prefix') != null ? anim.prefix : anim.name,
						fps: numberValue(Reflect.field(anim, 'frameRate'), 24),
						loop: Reflect.field(anim, 'looped') == true,
						indices: Reflect.field(anim, 'frameIndices'),
						offsets: Reflect.field(anim, 'offsets') != null ? anim.offsets : [0, 0]
					});
				}

			orderedObjects.push({
				zIndex: numberValue(Reflect.field(prop, 'zIndex'), 0),
				name: Reflect.field(prop, 'name') != null ? prop.name : 'funkinProp${orderedObjects.length}',
				type: asset.startsWith('#') ? 'square' : (animations.length > 0 ? 'animatedSprite' : 'sprite'),
				image: asset.startsWith('#') ? '' : images.join(','),
				x: position.length > 0 ? numberValue(position[0], 0) : 0,
				y: position.length > 1 ? numberValue(position[1], 0) : 0,
				color: asset.startsWith('#') ? asset : (Reflect.field(prop, 'color') != null ? prop.color : '#FFFFFF'),
				scale: scaleArray,
				scroll: Reflect.field(prop, 'scroll') != null ? prop.scroll : [1, 1],
				alpha: numberValue(Reflect.field(prop, 'alpha'), 1),
				angle: numberValue(Reflect.field(prop, 'angle'), 0),
				antialiasing: Reflect.field(prop, 'isPixel') != true,
				flipX: Reflect.field(prop, 'flipX') == true,
				flipY: Reflect.field(prop, 'flipY') == true,
				animations: animations,
				firstAnimation: Reflect.field(prop, 'startingAnimation'),
				filters: -1
			});
		}

		for(name in ['boyfriend', 'opponent', 'girlfriend'])
		{
			var dataName:String = name == 'boyfriend' ? 'bf' : (name == 'opponent' ? 'dad' : 'gf');
			var character:Dynamic = stageCharacters != null ? Reflect.field(stageCharacters, dataName) : null;
			orderedObjects.push({
				zIndex: character != null ? numberValue(Reflect.field(character, 'zIndex'), 0) : 0,
				name: name,
				type: name
			});
		}
		orderedObjects.sort((a:Dynamic, b:Dynamic) -> Reflect.compare(a.zIndex, b.zIndex));
		file.objects = orderedObjects;
		return file;
	}

	static function setFunkinCharacter(file:StageFile, psychName:String, data:Dynamic):Void
	{
		if(data == null) return;
		var position:Array<Dynamic> = cast Reflect.field(data, 'position');
		var camera:Array<Dynamic> = cast Reflect.field(data, 'cameraOffsets');
		var coordinates:Array<Float> = [
			position != null && position.length > 0 ? numberValue(position[0], 0) : 0,
			position != null && position.length > 1 ? numberValue(position[1], 0) : 0
		];
		var cameraOffsets:Array<Float> = [
			camera != null && camera.length > 0 ? numberValue(camera[0], 0) : 0,
			camera != null && camera.length > 1 ? numberValue(camera[1], 0) : 0
		];
		var characterScale:Float = numberValue(Reflect.field(data, 'scale'), 1);
		switch(psychName)
		{
			case 'boyfriend':
				file.boyfriend = coordinates;
				file.camera_boyfriend = cameraOffsets;
				file.boyfriend_scale = characterScale;
			case 'opponent':
				file.opponent = coordinates;
				file.camera_opponent = cameraOffsets;
				file.opponent_scale = characterScale;
			case 'girlfriend':
				file.girlfriend = coordinates;
				file.camera_girlfriend = cameraOffsets;
				file.girlfriend_scale = characterScale;
		}
	}

	static function fromCodenameStage(xml:Xml):StageFile
	{
		if(xml == null || xml.nodeName != 'stage')
			throw 'Codename stage XML must have a <stage> root.';

		var file:StageFile = dummy();
		file.nativeStage = true;
		file.defaultZoom = numberValue(xml.get('zoom'), file.defaultZoom);
		var folder:String = xml.exists('folder') ? xml.get('folder') : '';
		var orderedObjects:Array<Dynamic> = [];
		for(node in xml.elements())
		{
			switch(node.nodeName)
			{
				case 'boyfriend' | 'dad' | 'gf':
					var name:String = node.nodeName == 'dad' ? 'opponent' : (node.nodeName == 'gf' ? 'girlfriend' : 'boyfriend');
					var x:Float = numberValue(node.get('x'), Math.NaN);
					var y:Float = numberValue(node.get('y'), Math.NaN);
					switch(name)
					{
						case 'boyfriend':
							if(Math.isFinite(x) && Math.isFinite(y)) file.boyfriend = [x, y];
							if(node.exists('scale')) file.boyfriend_scale = numberValue(node.get('scale'), 1);
						case 'opponent':
							if(Math.isFinite(x) && Math.isFinite(y)) file.opponent = [x, y];
							if(node.exists('scale')) file.opponent_scale = numberValue(node.get('scale'), 1);
						case 'girlfriend':
							if(Math.isFinite(x) && Math.isFinite(y)) file.girlfriend = [x, y];
							if(node.exists('scale')) file.girlfriend_scale = numberValue(node.get('scale'), 1);
					}
					orderedObjects.push({name: name, type: name, zIndex: orderedObjects.length});
				case 'sprite' | 'animatedSprite':
					var sprite:String = node.get('sprite');
					if(sprite == null || sprite.length < 1) continue;
					var animations:Array<Dynamic> = [];
					for(anim in node.elementsNamed('anim'))
					{
						var animName:String = anim.get('name');
						if(animName == null) continue;
						animations.push({
							anim: animName,
							name: anim.get('anim') != null ? anim.get('anim') : animName,
							fps: numberValue(anim.get('fps'), 24),
							loop: anim.get('loop') == 'true',
							indices: [],
							offsets: [numberValue(anim.get('x'), 0), numberValue(anim.get('y'), 0)]
						});
					}
					var scroll:Float = numberValue(node.get('scroll'), 1);
					var scale:Float = numberValue(node.get('scale'), 1);
					orderedObjects.push({
						name: node.get('name') != null ? node.get('name') : 'codenameProp${orderedObjects.length}',
						type: animations.length > 0 ? 'animatedSprite' : 'sprite',
						image: folder + sprite,
						x: numberValue(node.get('x'), 0),
						y: numberValue(node.get('y'), 0),
						color: node.get('color') != null ? node.get('color') : '#FFFFFF',
						scale: [scale, scale],
						scroll: [scroll, scroll],
						alpha: numberValue(node.get('alpha'), 1),
						angle: numberValue(node.get('angle'), 0),
						flipX: node.get('flipX') == 'true',
						flipY: node.get('flipY') == 'true',
						antialiasing: node.get('antialiasing') != 'false',
						animations: animations,
						firstAnimation: animations.length > 0 ? animations[0].anim : null,
						filters: -1,
						zIndex: orderedObjects.length
					});
				default:
			}
		}
		for(name in ['boyfriend', 'opponent', 'girlfriend'])
		{
			var hasCharacter:Bool = false;
			for(obj in orderedObjects)
				if(obj.name == name && obj.type == name)
				{
					hasCharacter = true;
					break;
				}
			if(!hasCharacter)
				orderedObjects.push({name: name, type: name, zIndex: orderedObjects.length});
		}
		file.objects = orderedObjects;
		return file;
	}

	static function numberValue(value:Dynamic, fallback:Float):Float
	{
		if(value == null) return fallback;
		var parsed:Float = Std.parseFloat(Std.string(value));
		return Math.isFinite(parsed) ? parsed : fallback;
	}

	public static function vanillaSongStage(songName):String
	{
		switch (songName)
		{
			case 'spookeez' | 'south' | 'monster':
				return 'spooky';
			case 'pico' | 'blammed' | 'philly' | 'philly-nice':
				return 'philly';
			case 'milf' | 'satin-panties' | 'high':
				return 'limo';
			case 'cocoa' | 'eggnog':
				return 'mall';
			case 'winter-horrorland':
				return 'mallEvil';
			case 'senpai' | 'roses':
				return 'school';
			case 'thorns':
				return 'schoolEvil';
			case 'ugh' | 'guns' | 'stress':
				return 'tank';
		}
		return 'stage';
	}

	public static var reservedNames:Array<String> = ['gf', 'gfGroup', 'dad', 'dadGroup', 'boyfriend', 'boyfriendGroup']; //blocks these names from being used on stage editor's name input text
	public static function addObjectsToState(objectList:Array<Dynamic>, gf:FlxSprite, dad:FlxSprite, boyfriend:FlxSprite, ?group:Dynamic = null, ?ignoreFilters:Bool = false)
	{
		var addedObjects:Map<String, FlxSprite> = [];
		for (num => data in objectList)
		{
			if (addedObjects.exists(data)) continue;

			switch(data.type)
			{
				case 'gf', 'gfGroup':
					if(gf != null)
					{
						gf.ID = num; 
						if (group != null) group.add(gf);
						addedObjects.set('gf', gf);
					}
				case 'dad', 'dadGroup':
					if(dad != null)
					{
						dad.ID = num;
						if (group != null) group.add(dad);
						addedObjects.set('dad', dad);
					}
				case 'boyfriend', 'boyfriendGroup':
					if(boyfriend != null)
					{
						boyfriend.ID = num;
						if (group != null) group.add(boyfriend);
						addedObjects.set('boyfriend', boyfriend);
					}

				case 'square', 'sprite', 'animatedSprite':
					if(!ignoreFilters && !validateVisibility(data.filters)) continue;

					var spr:ModchartSprite = new ModchartSprite(data.x, data.y);
					spr.ID = num;
					if(data.type != 'square')
					{
						if(data.type == 'sprite')
							spr.loadGraphic(Paths.image(data.image));
						else
							spr.frames = Paths.getMultiAtlas(data.image.split(','));
						
						if(data.type == 'animatedSprite' && data.animations != null)
						{
							var anims:Array<objects.Character.AnimArray> = cast data.animations;
							for (key => anim in anims)
							{
								if(anim.indices == null || anim.indices.length < 1)
									spr.animation.addByPrefix(anim.anim, anim.name, anim.fps, anim.loop);
								else
									spr.animation.addByIndices(anim.anim, anim.name, anim.indices, '', anim.fps, anim.loop);
	
								if(anim.offsets != null)
									spr.addOffset(anim.anim, anim.offsets[0], anim.offsets[1]);
	
								if(spr.animation.curAnim == null || data.firstAnimation == anim.anim)
									spr.playAnim(anim.anim, true);
							}
						}
						for (varName in ['antialiasing', 'flipX', 'flipY'])
						{
							var dat:Dynamic = Reflect.getProperty(data, varName);
							if(dat != null) Reflect.setProperty(spr, varName, dat);
						}
						if(!ClientPrefs.data.antialiasing) spr.antialiasing = false;
					}
					else
					{
						spr.makeGraphic(1, 1, FlxColor.WHITE);
						spr.antialiasing = false;
					}

					if(data.scale != null && (data.scale[0] != 1.0 || data.scale[1] != 1.0))
					{
						spr.scale.set(data.scale[0], data.scale[1]);
						spr.updateHitbox();
					}
					spr.scrollFactor.set(data.scroll[0], data.scroll[1]);
					spr.color = CoolUtil.colorFromString(data.color);
					
					for (varName in ['alpha', 'angle'])
					{
						var dat:Dynamic = Reflect.getProperty(data, varName);
						if(dat != null) Reflect.setProperty(spr, varName, dat);
					}

					if (group != null) group.add(spr);
					addedObjects.set(data.name, spr);

				default:
					var err = '[Stage .JSON file] Unknown sprite type detected: ${data.type}';
					trace(err);
					FlxG.log.error(err);
			}
		}
		return addedObjects;
	}

	public static function validateVisibility(filters:LoadFilters)
	{
		if((filters & STORY_MODE) == STORY_MODE)
			if(!PlayState.isStoryMode) return false;
		else if((filters & FREEPLAY) == FREEPLAY)
			if(PlayState.isStoryMode) return false;

		return ((ClientPrefs.data.lowQuality && (filters & LOW_QUALITY) == LOW_QUALITY) ||
			(!ClientPrefs.data.lowQuality && (filters & HIGH_QUALITY) == HIGH_QUALITY));
	}
}
