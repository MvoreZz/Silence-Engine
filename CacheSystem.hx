package backend;

import flixel.graphics.FlxGraphic;

/**
 * P-Slice compatibility shim. Psych 1.0.4 tracks assets on Paths;
 * this class forwards CacheSystem calls to Paths so mikolka ModsHelper compiles.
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

	public static function clearStoredMemory():Void
		Paths.clearStoredMemory();

	public static function clearUnusedMemory():Void
		Paths.clearUnusedMemory();
}
