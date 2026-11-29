package backend;

#if sys
import sys.FileSystem;
import sys.io.File;
import haxe.io.Path;
import haxe.zip.Reader;
import haxe.io.BytesInput;
#end

/**
 * Auto-extracts .zip archives in the mods folder.
 * If the zip has a single root folder, its contents go directly into mods/ZipName/
 * (no mods/ZipName/ZipName/ nesting).
 */
class ModZipExtractor
{
	/** True if at least one .zip in mods/ still needs extracting. */
	public static function hasPending():Bool
	{
		#if (sys && MODS_ALLOWED)
		try
		{
			var list = listPendingZips();
			return list != null && list.length > 0;
		}
		catch (e:Dynamic) {}
		#end
		return false;
	}

	/** Pending zip file names (not full paths). */
	public static function listPendingZips():Array<String>
	{
		var out:Array<String> = [];
		#if (sys && MODS_ALLOWED)
		try
		{
			var modsDir:String = getModsDir();
			if (modsDir == null) return out;
			if (!FileSystem.exists(modsDir) || !FileSystem.isDirectory(modsDir))
				return out;

			for (file in FileSystem.readDirectory(modsDir))
			{
				if (file == null) continue;
				var lower = file.toLowerCase();
				if (!StringTools.endsWith(lower, '.zip'))
					continue;

				var baseName = file.substr(0, file.length - 4);
				var outDir = Path.join([modsDir, baseName]);

				if (FileSystem.exists(outDir) && FileSystem.isDirectory(outDir))
				{
					try
					{
						if (FileSystem.readDirectory(outDir).length > 0)
							continue;
					}
					catch (e:Dynamic) {}
				}
				out.push(file);
			}
		}
		catch (e:Dynamic) {}
		#end
		return out;
	}

	/** Extract a single zip by file name (inside mods/). */
	public static function extractOne(file:String):Bool
	{
		#if (sys && MODS_ALLOWED)
		try
		{
			if (file == null || file.length < 1) return false;
			var modsDir:String = getModsDir();
			if (modsDir == null) return false;

			var zipPath = Path.join([modsDir, file]);
			var baseName = StringTools.endsWith(file.toLowerCase(), '.zip')
				? file.substr(0, file.length - 4)
				: file;
			var outDir = Path.join([modsDir, baseName]);

			extractZip(zipPath, outDir);
			trace('[ModZipExtractor] Extracted: ' + file + ' -> ' + baseName);
			return true;
		}
		catch (e:Dynamic)
		{
			trace('[ModZipExtractor] Failed ' + file + ': ' + e);
			return false;
		}
		#else
		return false;
		#end
	}

	public static function run():Void
	{
		#if (sys && MODS_ALLOWED)
		try
		{
			for (file in listPendingZips())
				extractOne(file);
		}
		catch (e:Dynamic)
		{
			trace('[ModZipExtractor] ' + e);
		}
		#end
	}

	#if sys
	static function getModsDir():String
	{
		var modsDir:String = null;
		try { modsDir = Paths.mods(); } catch (e:Dynamic) {}
		if (modsDir == null || modsDir.length < 1)
			modsDir = 'mods/';
		return modsDir;
	}

	static function extractZip(zipPath:String, outDir:String):Void
	{
		var bytes = File.getBytes(zipPath);
		var entries = Reader.readZip(new BytesInput(bytes));

		var rootPrefix:String = null;
		var rootName:String = null;
		for (entry in entries)
		{
			if (entry == null || entry.fileName == null) continue;
			var name:String = entry.fileName.split('\\').join('/');
			if (name.length < 1 || name == './') continue;
			if (StringTools.startsWith(name, '/') ) name = name.substr(1);
			if (name.indexOf('..') >= 0) continue;

			var slash = name.indexOf('/');
			var top:String = (slash >= 0) ? name.substr(0, slash) : name;
			if (top.length < 1) continue;
			if (top == '__MACOSX') continue;

			if (rootName == null)
				rootName = top;
			else if (rootName != top)
			{
				rootName = null;
				break;
			}
		}

		if (rootName != null)
			rootPrefix = rootName + '/';

		if (!FileSystem.exists(outDir))
			FileSystem.createDirectory(outDir);

		for (entry in entries)
		{
			if (entry == null || entry.fileName == null) continue;
			var name:String = entry.fileName.split('\\').join('/');
			if (name.length < 1) continue;
			if (StringTools.startsWith(name, '/')) name = name.substr(1);
			if (name.indexOf('..') >= 0) continue;
			if (StringTools.startsWith(name, '__MACOSX')) continue;

			if (rootPrefix != null)
			{
				if (name == rootName || name == rootPrefix)
					continue;
				if (StringTools.startsWith(name, rootPrefix))
					name = name.substr(rootPrefix.length);
				else
					continue;
			}
			if (name.length < 1) continue;

			var dest = Path.join([outDir, name]);
			var isDir = StringTools.endsWith(entry.fileName, '/') || StringTools.endsWith(entry.fileName, '\\');
			if (isDir)
			{
				if (!FileSystem.exists(dest))
					FileSystem.createDirectory(dest);
				continue;
			}

			var parent = Path.directory(dest);
			if (parent != null && parent.length > 0 && !FileSystem.exists(parent))
				FileSystem.createDirectory(parent);

			var data = Reader.unzip(entry);
			if (data != null)
				File.saveBytes(dest, data);
		}
	}
	#end
}
