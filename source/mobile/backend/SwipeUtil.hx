package mobile.backend;

/** Safe stub: no startPosition field on this Flixel build. Keyboard still works in LetterSort. */
class SwipeUtil
{
	public static var swipeLeft(get, never):Bool;
	public static var swipeRight(get, never):Bool;
	public static var swipeUp(get, never):Bool;
	public static var swipeDown(get, never):Bool;
	static function get_swipeLeft():Bool return false;
	static function get_swipeRight():Bool return false;
	static function get_swipeUp():Bool return false;
	static function get_swipeDown():Bool return false;
}
