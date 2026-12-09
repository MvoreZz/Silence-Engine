package mobile.backend;

import flixel.FlxG;

/** Minimal swipe helper for V-Slice freeplay letter sort. */
class SwipeUtil
{
	public static var swipeLeft(get, never):Bool;
	public static var swipeRight(get, never):Bool;
	public static var swipeUp(get, never):Bool;
	public static var swipeDown(get, never):Bool;

	static function get_swipeLeft():Bool
	{
		#if FLX_TOUCH
		for (t in FlxG.touches.list)
		{
			if (t != null && t.justReleased && (t.x - t.startPosition.x) < -40)
				return true;
		}
		#end
		return false;
	}

	static function get_swipeRight():Bool
	{
		#if FLX_TOUCH
		for (t in FlxG.touches.list)
		{
			if (t != null && t.justReleased && (t.x - t.startPosition.x) > 40)
				return true;
		}
		#end
		return false;
	}

	static function get_swipeUp():Bool return false;
	static function get_swipeDown():Bool return false;
}
