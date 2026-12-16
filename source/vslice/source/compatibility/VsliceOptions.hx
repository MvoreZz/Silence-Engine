package vslice.compatibility;

import vslice.funkin.players.CharSave;

/**
 * P-Slice option bridge for Psych. Uses existing ClientPrefs where possible;
 * vslice-only flags use safe defaults so no extra save fields are required.
 */
class VsliceOptions {
	public static var ALLOW_COLORING(get, never):Bool;
	public static function get_ALLOW_COLORING():Bool return true;

	public static var FLASHBANG(get, never):Bool;
	public static function get_FLASHBANG():Bool return ClientPrefs.data.flashing;

	public static var ANTIALIASING(get, never):Bool;
	public static function get_ANTIALIASING():Bool return ClientPrefs.data.antialiasing;

	public static var LOW_QUALITY(get, never):Bool;
	public static function get_LOW_QUALITY():Bool return ClientPrefs.data.lowQuality;

	public static var CAM_ZOOMING(get, never):Bool;
	public static function get_CAM_ZOOMING():Bool return ClientPrefs.data.camZooms;

	public static var FP_CARDS(get, never):Bool;
	public static function get_FP_CARDS():Bool return true;

	public static var SHADERS(get, never):Bool;
	public static function get_SHADERS():Bool return ClientPrefs.data.shaders;

	public static var LEGACY_BAR(get, never):Bool;
	public static function get_LEGACY_BAR():Bool return false;

	public static var NAUGHTYNESS(get, never):Bool;
	public static function get_NAUGHTYNESS():Bool return false;

	public static var LOGGING(get, never):String;
	public static function get_LOGGING():String return 'None';

	public static var VIBRATION(get, never):Bool;
	public static function get_VIBRATION():Bool return false;

	static var _lastMod:CharSave = {mod_dir: "", char_name: "bf"};

	public static var LAST_MOD(get, set):CharSave;
	public static function get_LAST_MOD():CharSave return _lastMod;
	public static function set_LAST_MOD(value:CharSave):CharSave {
		_lastMod = value;
		return value;
	}
}
