package backend;

import haxe.Json;
import lime.utils.Assets;

import backend.Codename.CodenamePackage;
import backend.VSlice;
import objects.Note;

typedef SwagSong =
{
	var song:String;
	var notes:Array<SwagSection>;
	var events:Array<Dynamic>;
	var bpm:Float;
	var needsVoices:Bool;
	var speed:Float;
	var offset:Float;

	var player1:String;
	var player2:String;
	var gfVersion:String;
	var stage:String;
	var format:String;

	@:optional var gameOverChar:String;
	@:optional var gameOverSound:String;
	@:optional var gameOverLoop:String;
	@:optional var gameOverEnd:String;
	
	@:optional var disableNoteRGB:Bool;

	@:optional var arrowSkin:String;
	@:optional var splashSkin:String;
}

typedef SwagSection =
{
	var sectionNotes:Array<Dynamic>;
	var sectionBeats:Float;
	var mustHitSection:Bool;
	@:optional var altAnim:Bool;
	@:optional var gfSection:Bool;
	@:optional var bpm:Float;
	@:optional var changeBPM:Bool;
}

class Song
{
	public var song:String;
	public var notes:Array<SwagSection>;
	public var events:Array<Dynamic>;
	public var bpm:Float;
	public var needsVoices:Bool = true;
	public var arrowSkin:String;
	public var splashSkin:String;
	public var gameOverChar:String;
	public var gameOverSound:String;
	public var gameOverLoop:String;
	public var gameOverEnd:String;
	public var disableNoteRGB:Bool = false;
	public var speed:Float = 1;
	public var stage:String;
	public var player1:String = 'bf';
	public var player2:String = 'dad';
	public var gfVersion:String = 'gf';
	public var format:String = 'psych_v1';

	public static function convert(songJson:Dynamic) // Convert old charts to psych_v1 format
	{
		if(songJson.gfVersion == null)
		{
			songJson.gfVersion = songJson.player3;
			if(Reflect.hasField(songJson, 'player3')) Reflect.deleteField(songJson, 'player3');
		}

		if(songJson.events == null)
		{
			songJson.events = [];
			for (secNum in 0...songJson.notes.length)
			{
				var sec:SwagSection = songJson.notes[secNum];

				var i:Int = 0;
				var notes:Array<Dynamic> = sec.sectionNotes;
				var len:Int = notes.length;
				while(i < len)
				{
					var note:Array<Dynamic> = notes[i];
					if(note[1] < 0)
					{
						songJson.events.push([note[0], [[note[2], note[3], note[4]]]]);
						notes.remove(note);
						len = notes.length;
					}
					else i++;
				}
			}
		}

		var sectionsData:Array<SwagSection> = songJson.notes;
		if(sectionsData == null) return;

		for (section in sectionsData)
		{
			var beats:Null<Float> = cast section.sectionBeats;
			if (beats == null || Math.isNaN(beats))
			{
				section.sectionBeats = 4;
				if(Reflect.hasField(section, 'lengthInSteps')) Reflect.deleteField(section, 'lengthInSteps');
			}

			for (note in section.sectionNotes)
			{
				var gottaHitNote:Bool = (note[1] < 4) ? section.mustHitSection : !section.mustHitSection;
				note[1] = (note[1] % 4) + (gottaHitNote ? 0 : 4);

				if(!Std.isOfType(note[3], String))
					note[3] = Note.defaultNoteTypes[note[3]]; //compatibility with Week 7 and 0.1-0.3 psych charts
			}
		}
	}

	public static var chartPath:String;
	public static var loadedSongName:String;
	public static var loadedVariation:String = '';
	public static function loadFromJson(jsonInput:String, ?folder:String, ?variation:String):SwagSong
	{
		if(folder == null) folder = jsonInput;
		loadedVariation = variation != null ? variation : '';
		PlayState.SONG = getChart(jsonInput, folder, loadedVariation);
		loadedSongName = folder;
		chartPath = _lastPath;
		#if windows
		// prevent any saving errors by fixing the path on Windows (being the only OS to ever use backslashes instead of forward slashes for paths)
		chartPath = chartPath.replace('/', '\\');
		#end
		StageData.loadDirectory(PlayState.SONG);
		return PlayState.SONG;
	}

	static var _lastPath:String;
	public static function getChart(jsonInput:String, ?folder:String, ?variation:String):SwagSong
	{
		if(folder == null) folder = jsonInput;
		if(variation == null) variation = loadedVariation;
		var rawData:String = null;
		
		var formattedFolder:String = Paths.formatToSongPath(folder);
		var formattedSong:String = Paths.formatToSongPath(jsonInput);
		_lastPath = Paths.json('$formattedFolder/$formattedSong');

		#if MODS_ALLOWED
		if(FileSystem.exists(_lastPath))
			rawData = File.getContent(_lastPath);
		else if(Assets.exists(_lastPath))
			rawData = Assets.getText(_lastPath);
		#else
			rawData = Assets.getText(_lastPath);
		#end

		#if MODS_ALLOWED
		if(rawData == null)
		{
			var codenamePack:CodenamePackage = getCodenameSong(formattedSong, formattedFolder);
			if(codenamePack != null)
			{
				if(formattedSong == 'events')
					return codenamePack.events != null ? cast codenamePack.events : null;
				return codenamePack.song;
			}

			var funkinPack:VSlice.PsychPackage = getFunkinSong(formattedSong, formattedFolder, variation);
			if(funkinPack != null)
			{
				if(formattedSong == 'events')
					return funkinPack.events != null ? cast funkinPack.events : null;

				var requestedDifficulty:String = formattedSong == formattedFolder ? Paths.formatToSongPath(Difficulty.getDefault()) :
					formattedSong.substr(formattedFolder.length + 1);
				var fallbackDifficulty:String = null;
				for(difficulty in funkinPack.difficulties.keys())
				{
					if(Paths.formatToSongPath(difficulty) == requestedDifficulty)
					{
						var song:SwagSong = funkinPack.difficulties.get(difficulty);
						song.song = formattedFolder;
						return song;
					}
					if(Paths.formatToSongPath(difficulty) == Paths.formatToSongPath(Difficulty.getDefault()))
						fallbackDifficulty = difficulty;
					else if(fallbackDifficulty == null)
						fallbackDifficulty = difficulty;
				}
				if(fallbackDifficulty != null)
				{
					var song:SwagSong = funkinPack.difficulties.get(fallbackDifficulty);
					song.song = formattedFolder;
					return song;
				}
			}
		}
		#end

		return rawData != null ? parseJSON(rawData, jsonInput) : null;
	}

	#if MODS_ALLOWED
	static function getCodenameSong(formattedSong:String, formattedFolder:String):CodenamePackage
	{
		var modNames:Array<String> = [];
		if(Mods.currentModDirectory != null && Mods.currentModDirectory.length > 0)
			modNames.push(Mods.currentModDirectory);
		for(mod in Mods.parseList().enabled)
			if(!modNames.contains(mod)) modNames.push(mod);

		for(mod in modNames)
		{
			for(songsPath in Paths.modPathCandidates(mod, 'assets/songs'))
			{
				if(!FileSystem.exists(songsPath) || !FileSystem.isDirectory(songsPath)) continue;
				var songFolders:Array<String> = FileSystem.readDirectory(songsPath);
				for(songFolder in songFolders)
				{
					var songPath:String = haxe.io.Path.join([songsPath, songFolder]);
					if(!FileSystem.isDirectory(songPath)) continue;

					var metadataPath:String = haxe.io.Path.join([songPath, 'meta.json']);
					if(!FileSystem.exists(metadataPath)) continue;
					var metadata:Dynamic = Json.parse(File.getContent(metadataPath));
					if(metadata == null || metadata.bpm == null) continue;
					var displayName:String = Reflect.field(metadata, 'displayName');
					if(Paths.formatToSongPath(songFolder) != formattedFolder &&
						(displayName == null || Paths.formatToSongPath(displayName) != formattedFolder))
						continue;

					var difficultySuffix:String = '';
					if(formattedSong != 'events' && formattedSong != formattedFolder &&
						formattedSong.startsWith(formattedFolder + '-'))
						difficultySuffix = formattedSong.substr(formattedFolder.length + 1);

					var difficulties:Array<Dynamic> = cast Reflect.field(metadata, 'difficulties');
					var difficulty:String = difficultySuffix.length > 0 ? difficultySuffix : Paths.formatToSongPath(Difficulty.getDefault());
					if(difficulties != null && difficulties.length > 0)
					{
						var selectedDifficulty:String = null;
						for(value in difficulties)
							if(Paths.formatToSongPath(Std.string(value)) == difficulty)
								selectedDifficulty = Std.string(value);

						if(selectedDifficulty == null)
						{
							selectedDifficulty = Std.string(difficulties[0]);
							for(value in difficulties)
								if(Paths.formatToSongPath(Std.string(value)) == Paths.formatToSongPath(Difficulty.getDefault()))
									selectedDifficulty = Std.string(value);
						}
						difficulty = selectedDifficulty;
					}

					var chartPath:String = haxe.io.Path.join([songPath, 'charts', '${Paths.formatToSongPath(difficulty)}.json']);
					if(!FileSystem.exists(chartPath)) continue;

					var chart:Dynamic = Json.parse(File.getContent(chartPath));
					var eventsPath:String = haxe.io.Path.join([songPath, 'events.json']);
					if(FileSystem.exists(eventsPath))
					{
						var globalEvents:Dynamic = Json.parse(File.getContent(eventsPath));
						if(globalEvents != null && globalEvents.events != null)
						{
							var chartEvents:Array<Dynamic> = cast Reflect.field(chart, 'events');
							if(chartEvents == null) chartEvents = [];
							chart.events = chartEvents.concat(cast globalEvents.events);
						}
					}

					var songName:String = displayName;
					if(songName == null || songName.length < 1) songName = songFolder;
					var pack:CodenamePackage = Codename.convert(chart, metadata, songName);
					pack.song.song = songFolder;
					_lastPath = formattedSong == 'events' ? eventsPath : chartPath;
					return pack;
				}
			}
		}
		return null;
	}

	static function getFunkinSong(formattedSong:String, formattedFolder:String, variation:String):VSlice.PsychPackage
	{
		var modNames:Array<String> = [];
		if(Mods.currentModDirectory != null && Mods.currentModDirectory.length > 0)
			modNames.push(Mods.currentModDirectory);
		for(mod in Mods.parseList().enabled)
			if(!modNames.contains(mod)) modNames.push(mod);

		for(mod in modNames)
		{
			var variationSuffix:String = variation != null && variation.length > 0 ? '-$variation' : '';
			var songRoots:Array<String> = [];
			for(relativePath in ['data/songs', 'assets/data/songs'])
				for(root in Paths.modPathCandidates(mod, relativePath))
					if(!songRoots.contains(root)) songRoots.push(root);
			for(root in songRoots)
			{
				if(!FileSystem.exists(root) || !FileSystem.isDirectory(root)) continue;
				for(songFolder in FileSystem.readDirectory(root))
				{
					var songId:String = Paths.formatToSongPath(songFolder);
					if(songId != formattedFolder) continue;

					var songPath:String = haxe.io.Path.join([root, songFolder]);
					var metadataPath:String = haxe.io.Path.join([songPath, '$songFolder-metadata$variationSuffix.json']);
					var chartPath:String = haxe.io.Path.join([songPath, '$songFolder-chart$variationSuffix.json']);
					if(!FileSystem.exists(metadataPath) || !FileSystem.exists(chartPath)) continue;

					var metadata:VSlice.VSliceMetadata = cast Json.parse(File.getContent(metadataPath));
					var chart:VSlice.VSliceChart = cast Json.parse(File.getContent(chartPath));
					if(metadata == null || metadata.playData == null || metadata.timeChanges == null ||
						metadata.playData.difficulties == null || metadata.playData.difficulties.length < 1 ||
						metadata.timeChanges.length < 1 || chart == null || chart.notes == null || chart.scrollSpeed == null)
						continue;

					if(chart.events == null) chart.events = [];
					if(metadata.playData.characters == null)
						metadata.playData.characters = {player: 'bf', girlfriend: 'gf', opponent: 'dad'};
					if(metadata.playData.stage == null) metadata.playData.stage = 'mainStage';
					_lastPath = chartPath;
					var pack:VSlice.PsychPackage = VSlice.convertToPsych(chart, metadata);
					for(difficulty in pack.difficulties.keys())
					{
						var converted:SwagSong = pack.difficulties.get(difficulty);
						Reflect.setField(converted, 'artist', metadata.artist);
						Reflect.setField(converted, 'charter', metadata.charter);
					}
					return pack;
				}
			}
		}
		return null;
	}
	#end

	public static function parseJSON(rawData:String, ?nameForError:String = null, ?convertTo:String = 'psych_v1'):SwagSong
	{
		var songJson:SwagSong = cast Json.parse(rawData);
		if(Reflect.hasField(songJson, 'song'))
		{
			var subSong:SwagSong = Reflect.field(songJson, 'song');
			if(subSong != null && Type.typeof(subSong) == TObject)
				songJson = subSong;
		}

		if(convertTo != null && convertTo.length > 0)
		{
			var fmt:String = songJson.format;
			if(fmt == null) fmt = songJson.format = 'unknown';

			switch(convertTo)
			{
				case 'psych_v1':
					if(!fmt.startsWith('psych_v1')) //Convert to Psych 1.0 format
					{
						trace('converting chart $nameForError with format $fmt to psych_v1 format...');
						songJson.format = 'psych_v1_convert';
						convert(songJson);
					}
			}
		}
		return songJson;
	}
}
