package mikolka.funkin;

import mikolka.compatibility.VsliceOptions;
import flixel.graphics.FlxGraphic;

class FunkinSprite extends FlxSprite
{
	public static function create(x:Float = 0.0, y:Float = 0.0, key:String):FunkinSprite
	{
		return new FunkinSprite(x, y, Paths.image(key));
	}

	public function makeSolidColor(width:Int, height:Int, color:FlxColor = FlxColor.WHITE):FunkinSprite
	{
		var graphic:FlxGraphic = FlxG.bitmap.create(2, 2, FlxColor.WHITE, false, 'solid#' + FlxColor.WHITE.toHexString(true, false));
		this.frames = graphic.imageFrame;
		this.scale.set(width / 2.0, height / 2.0);
		this.updateHitbox();
		this.color = color;
		return this;
	}

	public static function createSparrow(x:Float = 0.0, y:Float = 0.0, key:String):FunkinSprite
	{
		var sprite:FunkinSprite = new FunkinSprite(x, y);
		try {
			sprite.antialiasing = VsliceOptions.ANTIALIASING;
		} catch (e:Dynamic) {
			sprite.antialiasing = ClientPrefs.data.antialiasing;
		}
		sprite.frames = Paths.getSparrowAtlas(key);
		return sprite;
	}
}
