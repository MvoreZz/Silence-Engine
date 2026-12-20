package backend.fs;

#if sys
import sys.FileSystem;
#end

/**
 * Lightweight directory listing cache for V-Slice freeplay on Psych.
 * No modpack dependency.
 */
class DirCache
{
	static var _dirList:Map<String, Array<String>> = [];
	static var _isDir:Map<String, Bool> = [];
	static var _exists:Map<String, Bool> = [];

	public static function clear():Void
	{
		_dirList = [];
		_isDir = [];
		_exists = [];
	}

	public static function hasPath(path:String):Bool
	{
		if (path == null || path.length == 0)
			return false;
		if (_exists.exists(path))
			return _exists.get(path);
		#if sys
		var ok = FileSystem.exists(path);
		#else
		var ok = false;
		#end
		_exists.set(path, ok);
		return ok;
	}

	public static function isDir(path:String):Bool
	{
		if (path == null || path.length == 0)
			return false;
		if (_isDir.exists(path))
			return _isDir.get(path);
		#if sys
		var ok = FileSystem.exists(path) && FileSystem.isDirectory(path);
		#else
		var ok = false;
		#end
		_isDir.set(path, ok);
		return ok;
	}

	public static function list(path:String):Array<String>
	{
		if (path == null)
			return [];
		if (_dirList.exists(path))
			return _dirList.get(path);
		var out:Array<String> = [];
		#if sys
		if (FileSystem.exists(path) && FileSystem.isDirectory(path))
		{
			try
				out = FileSystem.readDirectory(path)
			catch (e:Dynamic)
				out = [];
		}
		#end
		_dirList.set(path, out);
		return out;
	}

	public static function filesWithExt(path:String, ext:String):Array<String>
	{
		var files = list(path);
		if (files == null || files.length == 0)
			return [];
		var lower = ext != null ? ext.toLowerCase() : '';
		return files.filter(function(f:String)
		{
			return f != null && StringTools.endsWith(f.toLowerCase(), lower);
		});
	}
}
