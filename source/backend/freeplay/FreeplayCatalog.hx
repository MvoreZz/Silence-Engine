package backend.freeplay;

import backend.WeekData;
import backend.Difficulty;

typedef FreeplayRowSource = {
	var index:Int;
	var name:String;
	var folder:String;
};

typedef FreeplayRow = {
	var isHeader:Bool;
	var sourceIndex:Int;
	var categoryId:String;
	var categoryLabel:String;
	var collapsed:Bool;
};

class FreeplayCatalog
{
	static var _entries:Array<FreeplayEntry> = null;

	public static function isGrouped():Bool return false;
	public static function shouldHideFolder(folder:String):Bool return false;

	public static function formatHeaderLabel(label:String, collapsed:Bool):String
	{
		if (label == null) return '';
		return (collapsed ? '▶ ' : '▼ ') + label;
	}

	public static function ensureLoaded():Array<FreeplayEntry>
	{
		if (_entries != null) return _entries;
		_entries = [];
		try WeekData.reloadWeekFiles(false) catch (e:Dynamic) {}
		var weekList = WeekData.weeksList;
		if (weekList == null) return _entries;
		for (i in 0...weekList.length)
		{
			var weekFile = weekList[i];
			var week:WeekData = WeekData.weeksLoaded.get(weekFile);
			if (week == null || week.songs == null) continue;
			var folder = week.folder != null ? week.folder : '';
			var weekName = week.weekName != null ? week.weekName : weekFile;
			for (song in week.songs)
			{
				if (song == null) continue;
				var entry = new FreeplayEntry();
				entry.weekIndex = i;
				entry.songName = Std.string(song[0]);
				entry.songCharacter = song.length > 1 ? Std.string(song[1]) : 'bf';
				entry.color = song.length > 2 ? cast song[2] : 0xFF9271FD;
				entry.folder = folder;
				entry.weekName = weekName;
				entry.difficulties = Difficulty.defaultList != null ? Difficulty.defaultList.copy() : ['easy', 'normal', 'hard'];
				entry.songPlayer = '';
				entry.startingBpm = 100;
				_entries.push(entry);
			}
		}
		return _entries;
	}

	public static function buildRows(sources:Array<FreeplayRowSource>, search:String):Array<FreeplayRow>
	{
		var rows:Array<FreeplayRow> = [];
		var q = search != null ? search.toLowerCase().trim() : '';
		for (s in sources)
		{
			if (q.length > 0 && s.name != null && s.name.toLowerCase().indexOf(q) < 0) continue;
			rows.push({isHeader: false, sourceIndex: s.index, categoryId: '', categoryLabel: '', collapsed: false});
		}
		return rows;
	}

	public static function captureFromHydrated(entry:FreeplayEntry, difficulties:Array<String>, songPlayer:String, albumId:Null<String>, songRating:Int, allowErect:Bool, startingBpm:Float, levelName:String):Void
	{
		if (entry == null) return;
		if (difficulties != null && difficulties.length > 0) entry.difficulties = difficulties.copy();
		entry.songPlayer = songPlayer != null ? songPlayer : '';
		entry.albumId = albumId;
		entry.songRating = songRating;
		entry.allowErect = allowErect;
		entry.startingBpm = startingBpm;
		if (levelName != null && levelName.length > 0) entry.weekName = levelName;
	}

	public static function updateHydratedSong(songId:String, folder:String, difficulties:Array<String>, startingBpm:Float):Void
	{
		if (_entries == null) return;
		for (e in _entries)
		{
			if (e.songName == songId && (folder == null || e.folder == folder))
			{
				if (difficulties != null && difficulties.length > 0) e.difficulties = difficulties.copy();
				e.startingBpm = startingBpm;
				return;
			}
		}
	}

	public static function saveAfterHydrate():Void {}
	public static function toggleCollapsed(id:String):Void {}
	public static function consumePendingApply():Bool return false;
	public static function reload():Void { _entries = null; ensureLoaded(); }
}
