package backend.freeplay;

/**
 * Catalog entry for one freeplay song (modpack-free Psych adapter).
 */
class FreeplayEntry
{
	public var weekIndex:Int = 0;
	public var songName:String = '';
	public var songCharacter:String = 'bf';
	public var color:Int = 0xFF9271FD;
	public var folder:String = '';
	public var weekName:String = '';
	public var difficulties:Array<String> = null;
	public var songPlayer:String = '';
	public var albumId:Null<String> = null;
	public var songRating:Int = 0;
	public var allowErect:Bool = false;
	public var startingBpm:Float = 100;

	public function new() {}
}
