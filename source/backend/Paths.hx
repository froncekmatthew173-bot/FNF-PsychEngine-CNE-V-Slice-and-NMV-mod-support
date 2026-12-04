package backend;

import flixel.graphics.frames.FlxFrame.FlxFrameAngle;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.graphics.FlxGraphic;
import flixel.math.FlxRect;
import flixel.system.FlxAssets;

import openfl.display.BitmapData;
import openfl.display3D.textures.RectangleTexture;
import openfl.utils.AssetType;
import openfl.utils.Assets as OpenFlAssets;
import openfl.system.System;
import openfl.geom.Rectangle;

import lime.utils.Assets;
import flash.media.Sound;

import haxe.Json;


#if MODS_ALLOWED
import backend.Mods;
#end

@:access(openfl.display.BitmapData)
class Paths
{
	inline public static var SOUND_EXT = #if web "mp3" #else "ogg" #end;
	inline public static var VIDEO_EXT = "mp4";

	public static function excludeAsset(key:String) {
		if (!dumpExclusions.contains(key))
			dumpExclusions.push(key);
	}

	public static var dumpExclusions:Array<String> = ['assets/shared/music/freakyMenu.$SOUND_EXT'];
	// haya I love you for the base cache dump I took to the max
	public static function clearUnusedMemory()
	{
		// clear non local assets in the tracked assets list
		for (key in currentTrackedAssets.keys())
		{
			// if it is not currently contained within the used local assets
			if (!localTrackedAssets.contains(key) && !dumpExclusions.contains(key))
			{
				destroyGraphic(currentTrackedAssets.get(key)); // get rid of the graphic
				currentTrackedAssets.remove(key); // and remove the key from local cache map
			}
		}

		// run the garbage collector for good measure lmfao
		System.gc();
	}

	// define the locally tracked assets
	public static var localTrackedAssets:Array<String> = [];

	@:access(flixel.system.frontEnds.BitmapFrontEnd._cache)
	public static function clearStoredMemory()
	{
		// clear anything not in the tracked assets list
		for (key in FlxG.bitmap._cache.keys())
		{
			if (!currentTrackedAssets.exists(key))
				destroyGraphic(FlxG.bitmap.get(key));
		}

		// clear all sounds that are cached
		for (key => asset in currentTrackedSounds)
		{
			if (!localTrackedAssets.contains(key) && !dumpExclusions.contains(key) && asset != null)
			{
				Assets.cache.clear(key);
				currentTrackedSounds.remove(key);
			}
		}
		// flags everything to be cleared out next unused memory clear
		localTrackedAssets = [];
		#if !html5 openfl.Assets.cache.clear("songs"); #end
	}

	public static function freeGraphicsFromMemory()
	{
		var protectedGfx:Array<FlxGraphic> = [];
		function checkForGraphics(spr:Dynamic)
		{
			try
			{
				var grp:Array<Dynamic> = Reflect.getProperty(spr, 'members');
				if(grp != null)
				{
					//trace('is actually a group');
					for (member in grp)
					{
						checkForGraphics(member);
					}
					return;
				}
			}

			//trace('check...');
			try
			{
				var gfx:FlxGraphic = Reflect.getProperty(spr, 'graphic');
				if(gfx != null)
				{
					protectedGfx.push(gfx);
					//trace('gfx added to the list successfully!');
				}
			}
			//catch(haxe.Exception) {}
		}

		for (member in FlxG.state.members)
			checkForGraphics(member);

		if(FlxG.state.subState != null)
			for (member in FlxG.state.subState.members)
				checkForGraphics(member);

		for (key in currentTrackedAssets.keys())
		{
			// if it is not currently contained within the used local assets
			if (!dumpExclusions.contains(key))
			{
				var graphic:FlxGraphic = currentTrackedAssets.get(key);
				if(!protectedGfx.contains(graphic))
				{
					destroyGraphic(graphic); // get rid of the graphic
					currentTrackedAssets.remove(key); // and remove the key from local cache map
					//trace('deleted $key');
				}
			}
		}
	}

	inline static function destroyGraphic(graphic:FlxGraphic)
	{
		// free some gpu memory
		if (graphic != null && graphic.bitmap != null && graphic.bitmap.__texture != null)
			graphic.bitmap.__texture.dispose();
		FlxG.bitmap.remove(graphic);
	}

	static public var currentLevel:String;
	static public function setCurrentLevel(name:String)
		currentLevel = name.toLowerCase();

	public static function getPath(file:String, ?type:AssetType = TEXT, ?parentfolder:String, ?modsAllowed:Bool = true):String
	{
		#if MODS_ALLOWED
		if(modsAllowed)
		{
			var customFile:String = file;
			if (parentfolder != null) customFile = '$parentfolder/$file';

			var modded:String = modFolders(customFile);
			if(FileSystem.exists(modded)) return modded;
		}
		#end

		if (parentfolder != null)
			return getFolderPath(file, parentfolder);

		if (currentLevel != null && currentLevel != 'shared')
		{
			var levelPath = getFolderPath(file, currentLevel);
			if (OpenFlAssets.exists(levelPath, type))
				return levelPath;
		}
		return getSharedPath(file);
	}

	inline static public function getFolderPath(file:String, folder = "shared")
		return 'assets/$folder/$file';

	inline public static function getSharedPath(file:String = '')
		return 'assets/shared/$file';

	inline static public function txt(key:String, ?folder:String)
		return getPath('data/$key.txt', TEXT, folder, true);

	inline static public function xml(key:String, ?folder:String)
		return getPath('data/$key.xml', TEXT, folder, true);

	inline static public function json(key:String, ?folder:String)
		return getPath('data/$key.json', TEXT, folder, true);

	inline static public function shaderFragment(key:String, ?folder:String)
		return getPath('shaders/$key.frag', TEXT, folder, true);

	inline static public function shaderVertex(key:String, ?folder:String)
		return getPath('shaders/$key.vert', TEXT, folder, true);

	inline static public function lua(key:String, ?folder:String)
		return getPath('$key.lua', TEXT, folder, true);

	static public function video(key:String)
	{
		#if MODS_ALLOWED
		var file:String = modsVideo(key);
		if(FileSystem.exists(file)) return file;
		#end
		return 'assets/videos/$key.$VIDEO_EXT';
	}

	inline static public function sound(key:String, ?modsAllowed:Bool = true):Sound
		return returnSound('sounds/$key', modsAllowed);

	inline static public function music(key:String, ?modsAllowed:Bool = true):Sound
		return returnSound('music/$key', modsAllowed);

	inline static public function inst(song:String, ?modsAllowed:Bool = true):Sound
		return returnSound('${formatToSongPath(song)}/Inst', 'songs', modsAllowed);

	inline static public function voices(song:String, postfix:String = null, ?modsAllowed:Bool = true):Sound
	{
		var songKey:String = '${formatToSongPath(song)}/Voices';
		if(postfix != null) songKey += '-' + postfix;
		//trace('songKey test: $songKey');
		return returnSound(songKey, 'songs', modsAllowed, false);
	}

	inline static public function soundRandom(key:String, min:Int, max:Int, ?modsAllowed:Bool = true)
		return sound(key + FlxG.random.int(min, max), modsAllowed);

	public static var currentTrackedAssets:Map<String, FlxGraphic> = [];
	static public function image(key:String, ?parentFolder:String = null, ?allowGPU:Bool = true):FlxGraphic
	{
		key = Language.getFileTranslation('images/$key') + '.png';
		var bitmap:BitmapData = null;
		if (currentTrackedAssets.exists(key))
		{
			localTrackedAssets.push(key);
			return currentTrackedAssets.get(key);
		}
		return cacheBitmap(key, parentFolder, bitmap, allowGPU);
	}

	public static function cacheBitmap(key:String, ?parentFolder:String = null, ?bitmap:BitmapData, ?allowGPU:Bool = true):FlxGraphic
	{
		if (bitmap == null)
		{
			var file:String = getPath(key, IMAGE, parentFolder, true);
			#if MODS_ALLOWED
			if (FileSystem.exists(file))
				bitmap = BitmapData.fromFile(file);
			else #end if (OpenFlAssets.exists(file, IMAGE))
				bitmap = OpenFlAssets.getBitmapData(file);

			if (bitmap == null)
			{
				trace('Bitmap not found: $file | key: $key');
				return null;
			}
		}

		if (allowGPU && ClientPrefs.data.cacheOnGPU && bitmap.image != null)
		{
			bitmap.lock();
			if (bitmap.__texture == null)
			{
				bitmap.image.premultiplied = true;
				bitmap.getTexture(FlxG.stage.context3D);
			}
			bitmap.getSurface();
			bitmap.disposeImage();
			bitmap.image.data = null;
			bitmap.image = null;
			bitmap.readable = true;
		}

		var graph:FlxGraphic = FlxGraphic.fromBitmapData(bitmap, false, key);
		graph.persist = true;
		graph.destroyOnNoUse = false;

		currentTrackedAssets.set(key, graph);
		localTrackedAssets.push(key);
		return graph;
	}

	inline static public function getTextFromFile(key:String, ?ignoreMods:Bool = false):String
	{
		var path:String = getPath(key, TEXT, !ignoreMods);
		#if sys
		return (FileSystem.exists(path)) ? File.getContent(path) : null;
		#else
		return (OpenFlAssets.exists(path, TEXT)) ? Assets.getText(path) : null;
		#end
	}

	inline static public function font(key:String)
	{
		var folderKey:String = Language.getFileTranslation('fonts/$key');
		#if MODS_ALLOWED
		var file:String = modFolders(folderKey);
		if(FileSystem.exists(file)) return file;
		#end
		return 'assets/$folderKey';
	}

	public static function fileExists(key:String, type:AssetType, ?ignoreMods:Bool = false, ?parentFolder:String = null)
	{
		#if MODS_ALLOWED
		if(!ignoreMods)
		{
			var modKey:String = key;
			if(parentFolder == 'songs') modKey = 'songs/$key';

			for(mod in Mods.getGlobalMods())
				for(path in modPathCandidates(mod, modKey))
					if(FileSystem.exists(path)) return true;

			for(path in modPathCandidates(Mods.currentModDirectory, modKey))
				if(FileSystem.exists(path)) return true;
			if(FileSystem.exists(mods(modKey))) return true;
		}
		#end
		return (OpenFlAssets.exists(getPath(key, type, parentFolder, false)));
	}

	static public function getAtlas(key:String, ?parentFolder:String = null, ?allowGPU:Bool = true):FlxAtlasFrames
	{
		var useMod = false;
		var imageLoaded:FlxGraphic = image(key, parentFolder, allowGPU);

		var myXml:Dynamic = getPath('images/$key.xml', TEXT, parentFolder, true);
		if(OpenFlAssets.exists(myXml) #if MODS_ALLOWED || (FileSystem.exists(myXml) && (useMod = true)) #end )
		{
			#if MODS_ALLOWED
			return FlxAtlasFrames.fromSparrow(imageLoaded, (useMod ? File.getContent(myXml) : myXml));
			#else
			return FlxAtlasFrames.fromSparrow(imageLoaded, myXml);
			#end
		}
		else
		{
			var myJson:Dynamic = getPath('images/$key.json', TEXT, parentFolder, true);
			if(OpenFlAssets.exists(myJson) #if MODS_ALLOWED || (FileSystem.exists(myJson) && (useMod = true)) #end )
			{
				#if MODS_ALLOWED
				return FlxAtlasFrames.fromTexturePackerJson(imageLoaded, (useMod ? File.getContent(myJson) : myJson));
				#else
				return FlxAtlasFrames.fromTexturePackerJson(imageLoaded, myJson);
				#end
			}
		}
		return getPackerAtlas(key, parentFolder);
	}
	
	static public function getMultiAtlas(keys:Array<String>, ?parentFolder:String = null, ?allowGPU:Bool = true):FlxAtlasFrames
	{
		
		var parentFrames:FlxAtlasFrames = Paths.getAtlas(keys[0].trim());
		if(keys.length > 1)
		{
			var original:FlxAtlasFrames = parentFrames;
			parentFrames = new FlxAtlasFrames(parentFrames.parent);
			parentFrames.addAtlas(original, true);
			for (i in 1...keys.length)
			{
				var extraFrames:FlxAtlasFrames = Paths.getAtlas(keys[i].trim(), parentFolder, allowGPU);
				if(extraFrames != null)
					parentFrames.addAtlas(extraFrames, true);
			}
		}
		return parentFrames;
	}

	inline static public function getSparrowAtlas(key:String, ?parentFolder:String = null, ?allowGPU:Bool = true):FlxAtlasFrames
	{
		if(key.contains('psychic')) trace(key, parentFolder, allowGPU);
		var imageLoaded:FlxGraphic = image(key, parentFolder, allowGPU);
		#if MODS_ALLOWED
		var xmlExists:Bool = false;

		var xml:String = modsXml(key);
		if(FileSystem.exists(xml)) xmlExists = true;

		return FlxAtlasFrames.fromSparrow(imageLoaded, (xmlExists ? File.getContent(xml) : getPath(Language.getFileTranslation('images/$key') + '.xml', TEXT, parentFolder)));
		#else
		return FlxAtlasFrames.fromSparrow(imageLoaded, getPath(Language.getFileTranslation('images/$key') + '.xml', TEXT, parentFolder));
		#end
	}

	inline static public function getPackerAtlas(key:String, ?parentFolder:String = null, ?allowGPU:Bool = true):FlxAtlasFrames
	{
		var imageLoaded:FlxGraphic = image(key, parentFolder, allowGPU);
		#if MODS_ALLOWED
		var txtExists:Bool = false;
		
		var txt:String = modsTxt(key);
		if(FileSystem.exists(txt)) txtExists = true;

		return FlxAtlasFrames.fromSpriteSheetPacker(imageLoaded, (txtExists ? File.getContent(txt) : getPath(Language.getFileTranslation('images/$key') + '.txt', TEXT, parentFolder)));
		#else
		return FlxAtlasFrames.fromSpriteSheetPacker(imageLoaded, getPath(Language.getFileTranslation('images/$key') + '.txt', TEXT, parentFolder));
		#end
	}

	inline static public function getAsepriteAtlas(key:String, ?parentFolder:String = null, ?allowGPU:Bool = true):FlxAtlasFrames
	{
		var imageLoaded:FlxGraphic = image(key, parentFolder, allowGPU);
		#if MODS_ALLOWED
		var jsonExists:Bool = false;

		var json:String = modsImagesJson(key);
		if(FileSystem.exists(json)) jsonExists = true;

		return FlxAtlasFrames.fromTexturePackerJson(imageLoaded, (jsonExists ? File.getContent(json) : getPath(Language.getFileTranslation('images/$key') + '.json', TEXT, parentFolder)));
		#else
		return FlxAtlasFrames.fromTexturePackerJson(imageLoaded, getPath(Language.getFileTranslation('images/$key') + '.json', TEXT, parentFolder));
		#end
	}

	inline static public function formatToSongPath(path:String) {
		final invalidChars = ~/[~&;:<>#\s]/g;
		final hideChars = ~/[.,'"%?!]/g;

		return hideChars.replace(invalidChars.replace(path, '-'), '').trim().toLowerCase();
	}

	public static var currentTrackedSounds:Map<String, Sound> = [];
	public static function returnSound(key:String, ?path:String, ?modsAllowed:Bool = true, ?beepOnNull:Bool = true)
	{
		var file:String = getPath(Language.getFileTranslation(key) + '.$SOUND_EXT', SOUND, path, modsAllowed);

		//trace('precaching sound: $file');
		if(!currentTrackedSounds.exists(file))
		{
			#if sys
			if(FileSystem.exists(file))
				currentTrackedSounds.set(file, Sound.fromFile(file));
			#else
			if(OpenFlAssets.exists(file, SOUND))
				currentTrackedSounds.set(file, OpenFlAssets.getSound(file));
			#end
			else if(beepOnNull)
			{
				trace('SOUND NOT FOUND: $key, PATH: $path');
				FlxG.log.error('SOUND NOT FOUND: $key, PATH: $path');
				return FlxAssets.getSound('flixel/sounds/beep');
			}
		}
		localTrackedAssets.push(file);
		return currentTrackedSounds.get(file);
	}

	#if MODS_ALLOWED
	inline static public function mods(key:String = '')
		return 'mods/' + key;

	static public function modRootCandidates(mod:String):Array<String>
	{
		var roots:Array<String> = [mods(mod + '/'), 'content/' + mod + '/'];
		return roots.filter((root:String) -> FileSystem.exists(root) && FileSystem.isDirectory(root));
	}

	static public function modPathFor(mod:String, key:String):String
	{
		var candidates:Array<String> = modPathCandidates(mod, key);
		for(path in candidates)
			if(FileSystem.exists(path)) return path;
		return candidates.length > 0 ? candidates[0] : mods(mod + '/' + key);
	}

	static public function modDirectoryFromPath(path:String):String
	{
		path = path.replace('\\', '/');
		for(root in ['mods/', 'content/'])
		{
			if(!path.startsWith(root)) continue;
			var directory:String = path.substr(root.length);
			while(directory.endsWith('/')) directory = directory.substr(0, directory.length - 1);
			return directory;
		}
		return '';
	}

	static public function modNameFromPath(path:String):String
	{
		var directory:String = modDirectoryFromPath(path);
		var parts:Array<String> = directory.split('/');
		return parts.length > 0 ? parts[0] : '';
	}

	static public function modType(mod:String):String
	{
		var types:Array<String> = [];
		if(FileSystem.exists('content/$mod') && FileSystem.isDirectory('content/$mod'))
			types.push('NightmareVision');

		for(root in modPathCandidates(mod, 'assets/songs'))
		{
			if(!FileSystem.exists(root) || !FileSystem.isDirectory(root)) continue;
			for(song in FileSystem.readDirectory(root))
			{
				var songPath:String = root + '/' + song;
				if(FileSystem.isDirectory(songPath) && FileSystem.exists(songPath + '/meta.json') &&
					FileSystem.isDirectory(songPath + '/charts'))
				{
					types.push('Codename Engine');
					break;
				}
			}
			if(types.contains('Codename Engine')) break;
		}

		for(relativePath in ['data/songs', 'assets/data/songs'])
		{
			var foundVSlice:Bool = false;
			for(root in modPathCandidates(mod, relativePath))
			{
				if(!FileSystem.exists(root) || !FileSystem.isDirectory(root)) continue;
				for(song in FileSystem.readDirectory(root))
				{
					var songPath:String = root + '/' + song;
					if(FileSystem.isDirectory(songPath) && FileSystem.exists(songPath + '/$song-metadata.json'))
					{
						foundVSlice = true;
						break;
					}
				}
				if(foundVSlice) break;
			}
			if(foundVSlice)
			{
				types.push('V-Slice');
				break;
			}
		}

		if(types.length == 0) types.push('Psych Engine');
		return types.join(' + ');
	}

	inline static public function modsJson(key:String)
		return modFolders('data/' + key + '.json');

	inline static public function modsVideo(key:String)
		return modFolders('videos/' + key + '.' + VIDEO_EXT);

	inline static public function modsSounds(path:String, key:String)
		return modFolders(path + '/' + key + '.' + SOUND_EXT);

	inline static public function modsImages(key:String)
		return modFolders('images/' + key + '.png');

	inline static public function modsXml(key:String)
		return modFolders('images/' + key + '.xml');

	inline static public function modsTxt(key:String)
		return modFolders('images/' + key + '.txt');

	inline static public function modsImagesJson(key:String)
		return modFolders('images/' + key + '.json');

	static public function modFolders(key:String)
	{
		if(Mods.currentModDirectory != null && Mods.currentModDirectory.length > 0)
		{
			for(fileToCheck in modPathCandidates(Mods.currentModDirectory, key))
				if(FileSystem.exists(fileToCheck))
					return fileToCheck;
		}

		for(mod in Mods.getGlobalMods())
		{
			for(fileToCheck in modPathCandidates(mod, key))
				if(FileSystem.exists(fileToCheck))
					return fileToCheck;
		}
		return 'mods/' + key;
	}

	static public function modPathCandidates(mod:String, key:String):Array<String>
	{
		var paths:Array<String> = [mods(mod + '/' + key)];
		var normalized:String = key;
		while(normalized.startsWith('/')) normalized = normalized.substr(1);

		var codenamePath:String = null;
		if(normalized.startsWith('images/') || normalized.startsWith('shaders/') ||
			normalized.startsWith('sounds/') || normalized.startsWith('music/') ||
			normalized.startsWith('videos/') || normalized.startsWith('fonts/'))
			codenamePath = 'assets/' + normalized;
		else if(normalized.startsWith('songs/'))
		{
			var songFile:String = normalized.substr('songs/'.length);
			var songAssetPath:String = codenameSongAssetPath(mod, songFile);
			if(songAssetPath != null && !paths.contains(songAssetPath)) paths.push(songAssetPath);
			var songPieces:Array<String> = songFile.split('/');
			if(songPieces.length > 1)
			{
				var musicPath:String = mods(mod + '/music/' + songPieces[0] + '/' + songPieces.slice(1).join('/'));
				if(!paths.contains(musicPath)) paths.push(musicPath);
				var assetMusicPath:String = mods(mod + '/assets/music/' + songPieces[0] + '/' + songPieces.slice(1).join('/'));
				if(!paths.contains(assetMusicPath)) paths.push(assetMusicPath);
			}
			codenamePath = 'assets/' + normalized;
		}
		else if(normalized.startsWith('stages/'))
		{
			var funkinStagePath:String = mods(mod + '/data/' + normalized);
			if(!paths.contains(funkinStagePath)) paths.push(funkinStagePath);
			codenamePath = 'assets/data/' + normalized;
		}
		else if(normalized.startsWith('characters/'))
		{
			var funkinCharacterPath:String = mods(mod + '/data/' + normalized);
			if(!paths.contains(funkinCharacterPath)) paths.push(funkinCharacterPath);
			codenamePath = 'assets/data/' + normalized;
		}
		else if(normalized.startsWith('scripts/'))
		{
			var funkinScriptPath:String = mods(mod + '/data/' + normalized);
			if(!paths.contains(funkinScriptPath)) paths.push(funkinScriptPath);
			var codenameScriptPath:String = mods(mod + '/assets/' + normalized);
			if(!paths.contains(codenameScriptPath)) paths.push(codenameScriptPath);
			codenamePath = 'assets/data/' + normalized;
		}
		else if(normalized.startsWith('weeks/'))
			codenamePath = 'assets/data/' + normalized;
		else if(normalized.startsWith('custom_events/'))
			codenamePath = 'assets/data/events/' + normalized.substr('custom_events/'.length);
		else if(normalized.startsWith('custom_notetypes/'))
			codenamePath = 'assets/data/notes/' + normalized.substr('custom_notetypes/'.length);
		else if(normalized.startsWith('data/'))
		{
			var songFolder:String = normalized.substr('data/'.length);
			if(normalized.startsWith('data/songs/') && songFolder.endsWith('/'))
			{
				var funkinScriptPath:String = mods(mod + '/assets/' + normalized);
				if(!paths.contains(funkinScriptPath)) paths.push(funkinScriptPath);
				var songScriptPath:String = codenameSongAssetPath(mod, songFolder.substr(0, songFolder.length - 1) + '/scripts/');
				if(songScriptPath != null && !paths.contains(songScriptPath)) paths.push(songScriptPath);
			}
			else if(normalized.startsWith('data/scripts/') || normalized.startsWith('data/stages/') ||
				normalized.startsWith('data/characters/'))
				codenamePath = 'assets/' + normalized;
			else if(songFolder.endsWith('/'))
			{
				var songScriptPath:String = codenameSongAssetPath(mod, songFolder.substr(0, songFolder.length - 1) + '/scripts/');
				if(songScriptPath != null && !paths.contains(songScriptPath)) paths.push(songScriptPath);
			}
			else
				codenamePath = 'assets/' + normalized;
		}

		if(codenamePath != null)
		{
			var path:String = mods(mod + '/' + codenamePath);
			if(!paths.contains(path)) paths.push(path);
		}

		var modPrefix:String = mods(mod + '/');
		for(path in paths.copy())
		{
			if(!path.startsWith(modPrefix)) continue;
			var contentPath:String = 'content/' + path.substr(modPrefix.length);
			if(!paths.contains(contentPath)) paths.push(contentPath);
		}
		return paths;
	}

	static function codenameSongAssetPath(mod:String, relative:String):String
	{
		var pieces:Array<String> = relative.split('/');
		if(pieces.length < 1) return null;
		for(root in modPathCandidates(mod, 'assets/songs'))
		{
			if(!FileSystem.exists(root) || !FileSystem.isDirectory(root)) continue;
			for(folder in FileSystem.readDirectory(root))
			{
				if(formatToSongPath(folder) != formatToSongPath(pieces[0])) continue;
				var matchedPieces:Array<String> = pieces.copy();
				matchedPieces[0] = folder;
				return root + '/' + matchedPieces.join('/');
			}
		}
		return null;
	}

	static public function isCodenameScript(path:String):Bool
	{
		if(path == null) return false;
		var normalized:String = path.replace('\\', '/');
		var assetsIndex:Int = normalized.indexOf('/assets/');
		if(assetsIndex >= 0)
		{
			var modRoot:String = normalized.substr(0, assetsIndex);
			if(FileSystem.exists(modRoot + '/assets/songs')) return true;
		}
		var dataIndex:Int = normalized.indexOf('/data/');
		if(dataIndex >= 0)
		{
			var modRoot:String = normalized.substr(0, dataIndex);
			return FileSystem.exists(modRoot + '/assets/songs');
		}
		return false;
	}

	static public function isFunkinScript(path:String):Bool
	{
		if(path == null) return false;
		var normalized:String = path.replace('\\', '/');
		var assetsIndex:Int = normalized.indexOf('/assets/');
		if(assetsIndex >= 0)
		{
			var modRoot:String = normalized.substr(0, assetsIndex);
			if(FileSystem.exists(modRoot + '/data/songs') || FileSystem.exists(modRoot + '/assets/data/songs'))
				return true;
		}
		var dataIndex:Int = normalized.indexOf('/data/');
		if(dataIndex >= 0)
		{
			var modRoot:String = normalized.substr(0, dataIndex);
			return FileSystem.exists(modRoot + '/data/songs') || FileSystem.exists(modRoot + '/assets/data/songs');
		}
		return false;
	}
	#end

	#if flxanimate
	public static function loadAnimateAtlas(spr:FlxAnimate, folderOrImg:Dynamic, spriteJson:Dynamic = null, animationJson:Dynamic = null)
	{
		var changedAnimJson = false;
		var changedAtlasJson = false;
		var changedImage = false;
		
		if(spriteJson != null)
		{
			changedAtlasJson = true;
			spriteJson = File.getContent(spriteJson);
		}

		if(animationJson != null) 
		{
			changedAnimJson = true;
			animationJson = File.getContent(animationJson);
		}

		// is folder or image path
		if(Std.isOfType(folderOrImg, String))
		{
			var originalPath:String = folderOrImg;
			for (i in 0...10)
			{
				var st:String = '$i';
				if(i == 0) st = '';

				if(!changedAtlasJson)
				{
					spriteJson = getTextFromFile('images/$originalPath/spritemap$st.json');
					if(spriteJson != null)
					{
						//trace('found Sprite Json');
						changedImage = true;
						changedAtlasJson = true;
						folderOrImg = image('$originalPath/spritemap$st');
						break;
					}
				}
				else if(fileExists('images/$originalPath/spritemap$st.png', IMAGE))
				{
					//trace('found Sprite PNG');
					changedImage = true;
					folderOrImg = image('$originalPath/spritemap$st');
					break;
				}
			}

			if(!changedImage)
			{
				//trace('Changing folderOrImg to FlxGraphic');
				changedImage = true;
				folderOrImg = image(originalPath);
			}

			if(!changedAnimJson)
			{
				//trace('found Animation Json');
				changedAnimJson = true;
				animationJson = getTextFromFile('images/$originalPath/Animation.json');
			}
		}

		//trace(folderOrImg);
		//trace(spriteJson);
		//trace(animationJson);
		spr.loadAtlasEx(folderOrImg, spriteJson, animationJson);
	}
	#end
}
