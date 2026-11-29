package states;

import backend.ModZipExtractor;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxColor;

/**
 * Shown when mods/*.zip still need extracting. Draws a clear English message
 * instead of a blank/grey freeze, extracts on the next frame, then opens the main menu.
 */
class ZipExtractState extends MusicBeatState
{
	var started:Bool = false;
	var statusTxt:FlxText;
	var detailTxt:FlxText;

	override function create()
	{
		super.create();

		var bg = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		bg.scrollFactor.set();
		add(bg);

		statusTxt = new FlxText(0, FlxG.height * 0.42, FlxG.width, 'Extracting mods, please wait...', 28);
		statusTxt.setFormat(Paths.font('vcr.ttf'), 28, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		statusTxt.borderSize = 2;
		statusTxt.scrollFactor.set();
		add(statusTxt);

		var pending = ModZipExtractor.listPendingZips();
		var detail = (pending != null && pending.length > 0)
			? ('Found ' + pending.length + ' zip file(s). Do not close the game.')
			: 'Do not close the game.';

		detailTxt = new FlxText(0, statusTxt.y + 40, FlxG.width, detail, 18);
		detailTxt.setFormat(Paths.font('vcr.ttf'), 18, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		detailTxt.borderSize = 1;
		detailTxt.scrollFactor.set();
		detailTxt.alpha = 0.85;
		add(detailTxt);
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		// Let the text render for one frame, then extract (avoids grey freeze).
		if (!started)
		{
			started = true;
			return;
		}

		if (started)
		{
			statusTxt.text = 'Extracting mods, please wait...';
			try
			{
				ModZipExtractor.run();
			}
			catch (e:Dynamic)
			{
				trace('[ZipExtractState] ' + e);
			}
			statusTxt.text = 'Done!';
			MusicBeatState.switchState(new MainMenuState());
		}
	}
}
