package backend;

import flixel.graphics.FlxGraphic;
import openfl.display.BitmapData;

/**
 * P-Slice CacheSystem adapter for Psych Engine 1.0.4.
 * Forwards everything to Paths so mikolka compiles without P-Slice's backend.
 */
class CacheSystem
{
	public static var currentTrackedAssets(get, set):Map<String, FlxGraphic>;
	public static var localTrackedAssets(get, set):Array<String>;

	static function get_currentTrackedAssets():Map<String, FlxGraphic>
		return Paths.currentTrackedAssets;
	static function set_currentTrackedAssets(v:Map<String, FlxGraphic>):Map<String, FlxGraphic>
		return Paths.currentTrackedAssets = v;

	static function get_localTrackedAssets():Array<String>
		return Paths.localTrackedAssets;
	static function set_localTrackedAssets(v:Array<String>):Array<String>
		return Paths.localTrackedAssets = v;

	public static inline function clearStoredMemory():Void
		Paths.clearStoredMemory();

	public static inline function clearUnusedMemory():Void
		Paths.clearUnusedMemory();

	public static inline function freeGraphicsFromMemory():Void
		Paths.freeGraphicsFromMemory();

	public static inline function excludeAsset(key:String):Void
		Paths.excludeAsset(key);

	public static function loadBitmap(key:String, ?parentFolder:String = null, ?bitmap:BitmapData, ?allowGPU:Bool = true):FlxGraphic
		return Paths.cacheBitmap(key, parentFolder, bitmap, allowGPU);

	/** Debug helper some P-Slice tools call. */
	public static function cacheStatus():String
	{
		var n = 0;
		if (Paths.currentTrackedAssets != null)
			for (_ in Paths.currentTrackedAssets.keys()) n++;
		return 'tracked=$n local=${Paths.localTrackedAssets != null ? Paths.localTrackedAssets.length : 0}';
	}
}
