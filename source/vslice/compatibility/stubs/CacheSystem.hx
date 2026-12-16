package vslice.compatibility.stubs;

import flixel.graphics.FlxGraphic;

/** Psych Paths adapter used by vslice compatibility code. */
class CacheSystem {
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

	public static inline function clearStoredMemory():Void Paths.clearStoredMemory();
	public static inline function clearUnusedMemory():Void Paths.clearUnusedMemory();
	public static inline function freeGraphicsFromMemory():Void {
		try Paths.freeGraphicsFromMemory() catch (e:Dynamic) {}
	}
	public static inline function excludeAsset(key:String):Void Paths.excludeAsset(key);
}
