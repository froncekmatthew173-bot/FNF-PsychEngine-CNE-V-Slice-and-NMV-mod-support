package backend;

import backend.Song.SwagSection;
import backend.Song.SwagSong;
import haxe.Exception;
import flixel.util.FlxSort;

typedef CodenamePackage =
{
	var song:SwagSong;
	var events:Dynamic;
}

class Codename
{
	public static function convert(chart:Dynamic, metadata:Dynamic, songName:String):CodenamePackage
	{
		if(chart == null || chart.strumLines == null || chart.strumLines.length < 1)
			throw new Exception('Codename chart does not contain any strum lines.');
		if(metadata == null)
			throw new Exception('Codename song metadata is missing.');

		var chartMeta:Dynamic = Reflect.field(chart, 'meta');
		var bpm:Float = numberValue(Reflect.field(metadata, 'bpm'), numberValue(Reflect.field(chartMeta, 'bpm'), 100));
		if(!Math.isFinite(bpm) || bpm <= 0)
			throw new Exception('Codename song metadata must contain a valid BPM.');
		var beatsPerMeasure:Float = numberValue(Reflect.field(metadata, 'beatsPerMeasure'), 4);
		if(!Math.isFinite(beatsPerMeasure) || beatsPerMeasure <= 0)
			throw new Exception('Codename song metadata must contain a valid beats-per-measure value.');

		var noteTypes:Array<Dynamic> = cast Reflect.field(chart, 'noteTypes');
		var notes:Array<Dynamic> = [];
		var lastNoteTime:Float = 0;
		var player:String = 'bf';
		var opponent:String = 'dad';
		var girlfriend:String = 'gf';

		for(line in (cast chart.strumLines:Array<Dynamic>))
		{
			if(line == null || line.notes == null) continue;

			var lineType:Int = Std.int(numberValue(Reflect.field(line, 'type'), 0));
			if(lineType < 0 || lineType > 2)
				throw new Exception('Codename chart contains an unsupported strum line type: $lineType.');

			var sideOffset:Int = lineType == 1 ? 0 : 4;
			var position:String = Std.string(Reflect.field(line, 'position')).toLowerCase();
			var characters:Array<Dynamic> = cast Reflect.field(line, 'characters');
			if(characters != null && characters.length > 0 && characters[0] != null)
			{
				switch(position)
				{
					case 'boyfriend' | 'player':
						player = Std.string(characters[0]);
					case 'girlfriend' | 'gf':
						girlfriend = Std.string(characters[0]);
					case 'opponent' | 'dad':
						opponent = Std.string(characters[0]);
					default:
						if(lineType == 1) player = Std.string(characters[0]);
						else opponent = Std.string(characters[0]);
				}
			}

			for(note in (cast line.notes:Array<Dynamic>))
			{
				var time:Float = numberValue(Reflect.field(note, 'time'), Math.NaN);
				var lane:Int = Std.int(numberValue(Reflect.field(note, 'id'), -1));
				if(!Math.isFinite(time) || time < 0 || lane < 0 || lane > 3)
					throw new Exception('Codename chart contains a note with an invalid time or lane.');

				var sustain:Float = numberValue(Reflect.field(note, 'sLen'), 0);
				if(!Math.isFinite(sustain) || sustain < 0)
					throw new Exception('Codename chart contains a note with an invalid sustain length.');
				var psychNote:Array<Dynamic> = [time, lane + sideOffset, sustain];

				var noteType:Int = Std.int(numberValue(Reflect.field(note, 'type'), 0));
				if(noteType < 0 || (noteType > 0 && (noteTypes == null || noteType > noteTypes.length)))
					throw new Exception('Codename chart contains a note with an unknown note type.');
				if(noteType > 0)
				{
					var typeName:String = Std.string(noteTypes[noteType - 1]);
					if(typeName.length > 0) psychNote.push(typeName);
				}
				notes.push({time: time, note: psychNote});
				if(time + sustain > lastNoteTime) lastNoteTime = time + sustain;
			}
		}
		notes.sort((a:Dynamic, b:Dynamic) -> FlxSort.byValues(FlxSort.ASCENDING, a.time, b.time));

		var chartEvents:Array<Dynamic> = cast Reflect.field(chart, 'events');
		if(chartEvents == null) chartEvents = [];
		chartEvents.sort(sortByTime);

		var bpmChanges:Array<Dynamic> = [];
		var cameraEvents:Array<Dynamic> = [];
		var psychEvents:Array<Dynamic> = [];
		for(event in chartEvents)
		{
			if(event == null) continue;
			var eventName:String = event.name;
			if(eventName == null && Reflect.hasField(event, 'type'))
			{
				eventName = switch(Std.int(numberValue(Reflect.field(event, 'type'), -999)))
				{
					case 1: 'Camera Movement';
					case 2: 'BPM Change';
					case 3: 'Alt Animation Toggle';
					case -1: 'HScript Call';
					default: 'Unknown';
				};
			}
			if(eventName == null) continue;

			var eventTime:Float = numberValue(Reflect.field(event, 'time'), Math.NaN);
			if(!Math.isFinite(eventTime) || eventTime < 0)
				throw new Exception('Codename chart contains an event with an invalid time.');
			var params:Array<Dynamic> = cast Reflect.field(event, 'params');
			if(params == null) params = [];

			switch(eventName.toLowerCase())
			{
				case 'bpm change':
					var newBpm:Float = params.length > 0 ? numberValue(params[0], Math.NaN) : Math.NaN;
					if(!Math.isFinite(newBpm) || newBpm <= 0)
						throw new Exception('Codename chart contains a BPM change with an invalid BPM.');
					bpmChanges.push({time: eventTime, bpm: newBpm});
				case 'camera movement':
					cameraEvents.push({time: eventTime, player: params.length > 0 &&
						(Std.string(params[0]) == '1' || Std.string(params[0]).toLowerCase() == 'player' ||
						Std.string(params[0]).toLowerCase() == 'boyfriend')});
				default:
					var values:Array<String> = [];
					for(i in 0...2)
						values.push(i < params.length && params[i] != null ? Std.string(params[i]) : '');
					psychEvents.push([eventTime, [[eventName, values[0], values[1]]]]);
			}
		}
		bpmChanges.sort(sortByTime);
		cameraEvents.sort(sortByTime);

		var sections:Array<SwagSection> = [];
		var sectionTimes:Array<Float> = [];
		var sectionStart:Float = 0;
		var currentBpm:Float = bpm;
		var lastBpm:Float = bpm;
		var bpmIndex:Int = 0;
		var cameraIndex:Int = 0;
		var mustHit:Bool = true;
		while(sectionStart <= lastNoteTime || sections.length == 0)
		{
			while(bpmIndex < bpmChanges.length && bpmChanges[bpmIndex].time <= sectionStart)
			{
				currentBpm = bpmChanges[bpmIndex].bpm;
				bpmIndex++;
			}
			while(cameraIndex < cameraEvents.length && cameraEvents[cameraIndex].time <= sectionStart)
			{
				mustHit = cameraEvents[cameraIndex].player;
				cameraIndex++;
			}

			var section:SwagSection = {
				sectionNotes: [],
				sectionBeats: beatsPerMeasure,
				mustHitSection: mustHit
			};
			if(currentBpm != lastBpm)
			{
				section.changeBPM = true;
				section.bpm = currentBpm;
				lastBpm = currentBpm;
			}
			sections.push(section);
			sectionTimes.push(sectionStart);
			sectionStart += Conductor.calculateCrochet(currentBpm) * beatsPerMeasure;
		}

		var sectionIndex:Int = 0;
		for(noteEntry in notes)
		{
			var noteTime:Float = noteEntry.time;
			while(sectionIndex + 1 < sectionTimes.length && sectionTimes[sectionIndex + 1] <= noteTime)
				sectionIndex++;
			sections[sectionIndex].sectionNotes.push(noteEntry.note);
		}
		psychEvents.sort((a:Dynamic, b:Dynamic) -> FlxSort.byValues(FlxSort.ASCENDING, a[0], b[0]));

		var stage:String = Reflect.field(chart, 'stage') != null ? Std.string(chart.stage) : 'stage';
		switch(stage)
		{
			case 'mainStage': stage = 'stage';
			case 'spookyMansion': stage = 'spooky';
			case 'phillyTrain': stage = 'philly';
			case 'limoRide': stage = 'limo';
			case 'mallXmas': stage = 'mall';
			case 'tankmanBattlefield': stage = 'tank';
		}

		var song:SwagSong = {
			song: songName,
			notes: sections,
			events: [],
			bpm: bpm,
			needsVoices: Reflect.field(metadata, 'needsVoices') != false,
			speed: numberValue(Reflect.field(chart, 'scrollSpeed'), 1),
			offset: 0,
			player1: player,
			player2: opponent,
			gfVersion: girlfriend,
			stage: stage,
			format: 'psych_v1_convert'
		};

		var packageEvents:Dynamic = null;
		if(psychEvents.length > 0)
			packageEvents = {events: psychEvents, format: 'psych_v1_convert'};
		return {song: song, events: packageEvents};
	}

	static function numberValue(value:Dynamic, fallback:Float):Float
	{
		if(value == null) return fallback;
		var parsed:Float = Std.parseFloat(Std.string(value));
		return Math.isNaN(parsed) ? fallback : parsed;
	}

	static function sortByTime(first:Dynamic, second:Dynamic):Int
		return FlxSort.byValues(FlxSort.ASCENDING, first.time, second.time);
}
