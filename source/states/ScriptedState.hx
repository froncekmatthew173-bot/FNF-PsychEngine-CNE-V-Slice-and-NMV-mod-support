package states;

import backend.MusicBeatState;
import backend.Paths;
import flixel.FlxState;

#if HSCRIPT_ALLOWED
import psychlua.HScript;
import crowplexus.iris.Iris;
import crowplexus.hscript.Expr.Error as IrisError;
import crowplexus.hscript.Printer;
#end

class ScriptedState extends MusicBeatState
{
	public var stateName(default, null):String;
	public var scriptPath(default, null):String;

	#if HSCRIPT_ALLOWED
	var script:HScript;
	#end

	public function new(name:String)
	{
		super();
		if(!isValidName(name))
			throw 'Invalid scripted state name "$name".';

		stateName = name;
		scriptPath = resolve(name);
		if(scriptPath == null)
			throw 'Could not find a script for state "$name".';

		#if HSCRIPT_ALLOWED
		script = new HScript(null, scriptPath, null, true, this);
		#else
		throw 'Scripted states require HSCRIPT_ALLOWED.';
		#end
	}

	public static function switchTo(name:String):Bool
	{
		if(!isValidName(name))
		{
			FlxG.log.error('Invalid scripted state name "$name".');
			return false;
		}

		var scriptPath:String = resolve(name);
		if(scriptPath == null)
		{
			FlxG.log.error('Could not find a script for state "$name".');
			return false;
		}

		#if HSCRIPT_ALLOWED
		MusicBeatState.switchState(new ScriptedState(name));
		return true;
		#else
		FlxG.log.error('Scripted states require HSCRIPT_ALLOWED.');
		return false;
		#end
	}

	static function isValidName(name:String):Bool
	{
		if(name == null || name.length == 0) return false;
		for(i in 0...name.length)
		{
			var code:Int = name.charCodeAt(i);
			if(!((code >= 48 && code <= 57) || (code >= 65 && code <= 90) ||
				(code >= 97 && code <= 122) || code == 95 || code == 45))
				return false;
		}
		return true;
	}

	static function resolve(name:String):String
	{
		#if (MODS_ALLOWED && sys)
		for(relativePath in [
			'states/$name.hx',
			'scripts/states/$name.hx',
			'data/states/$name.hx',
			'data/scripts/states/$name.hx'
		])
		{
			var path:String = Paths.getPath(relativePath, TEXT);
			if(FileSystem.exists(path)) return path;
		}
		#end
		return null;
	}

	#if HSCRIPT_ALLOWED
	override public function create():Void
	{
		super.create();

		script.set('state', this);
		script.set('stateName', stateName);
		script.set('add', function(object:FlxBasic) return add(object));
		script.set('insert', function(position:Int, object:FlxBasic) return insert(position, object));
		script.set('remove', function(object:FlxBasic, ?splice:Bool = false) return remove(object, splice));
		script.set('switchToScriptedState', ScriptedState.switchTo);

		try
		{
			script.execute();
			callHook(['create', 'onCreate']);
		}
		catch(e:IrisError)
		{
			var pos:HScriptInfos = cast {fileName: scriptPath, showLine: false};
			Iris.error(Printer.errorToString(e, false), pos);
		}
	}

	override public function update(elapsed:Float):Void
	{
		callHook(['update', 'onUpdate'], [elapsed]);
		super.update(elapsed);
		callHook(['updatePost', 'onUpdatePost'], [elapsed]);
	}

	override public function stepHit():Void
	{
		super.stepHit();
		callHook(['stepHit', 'onStepHit'], [curStep]);
	}

	override public function beatHit():Void
	{
		super.beatHit();
		callHook(['beatHit', 'onBeatHit'], [curBeat]);
	}

	override public function sectionHit():Void
	{
		super.sectionHit();
		callHook(['sectionHit', 'onSectionHit'], [curSection]);
	}

	function callHook(names:Array<String>, ?args:Array<Dynamic>):Void
	{
		if(script == null) return;
		for(name in names)
		{
			if(!script.exists(name)) continue;
			script.call(name, args);
			return;
		}
	}

	override public function destroy():Void
	{
		callHook(['destroy', 'onDestroy']);
		if(script != null)
		{
			script.destroy();
			script = null;
		}
		super.destroy();
	}
	#end
}
