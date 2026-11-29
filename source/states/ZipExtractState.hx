package states;

import backend.ModZipExtractor;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.math.FlxMath;
import flixel.tweens.FlxTween;

/**
 * Extract screen with progress bar. Processes one zip per frame so the UI can update.
 */
class ZipExtractState extends MusicBeatState
{
	var queue:Array<String> = [];
	var index:Int = 0;
	var total:Int = 0;
	var framesWaited:Int = 0;
	var finishing:Bool = false;

	var titleTxt:FlxText;
	var statusTxt:FlxText;
	var fileTxt:FlxText;
	var percentTxt:FlxText;
	var countTxt:FlxText;

	var barBg:FlxSprite;
	var barFill:FlxSprite;
	var barWidth:Float = 0;
	var displayProgress:Float = 0;
	var targetProgress:Float = 0;

	override function create()
	{
		super.create();

		queue = ModZipExtractor.listPendingZips();
		if (queue == null) queue = [];
		total = queue.length;

		var bg = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF0A0A12);
		bg.scrollFactor.set();
		add(bg);

		var panel = new FlxSprite(0, FlxG.height * 0.28).makeGraphic(FlxG.width, Std.int(FlxG.height * 0.40), 0xFF141428);
		panel.scrollFactor.set();
		panel.alpha = 0.95;
		add(panel);

		var lineTop = new FlxSprite(FlxG.width * 0.2, panel.y).makeGraphic(Std.int(FlxG.width * 0.6), 3, 0xFF5B8CFF);
		lineTop.scrollFactor.set();
		add(lineTop);

		var lineBot = new FlxSprite(FlxG.width * 0.2, panel.y + panel.height - 3).makeGraphic(Std.int(FlxG.width * 0.6), 3, 0xFF5B8CFF);
		lineBot.scrollFactor.set();
		add(lineBot);

		titleTxt = new FlxText(0, panel.y + 28, FlxG.width, 'MOD INSTALLER', 32);
		titleTxt.setFormat(Paths.font('vcr.ttf'), 32, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		titleTxt.borderSize = 2;
		titleTxt.scrollFactor.set();
		add(titleTxt);

		statusTxt = new FlxText(0, titleTxt.y + 42, FlxG.width, 'Extracting mods, please wait...', 20);
		statusTxt.setFormat(Paths.font('vcr.ttf'), 20, 0xFFB8C4FF, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		statusTxt.borderSize = 1;
		statusTxt.scrollFactor.set();
		add(statusTxt);

		fileTxt = new FlxText(0, statusTxt.y + 36, FlxG.width, (total > 0) ? queue[0] : '', 16);
		fileTxt.setFormat(Paths.font('vcr.ttf'), 16, 0xFFAAAAAA, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		fileTxt.borderSize = 1;
		fileTxt.scrollFactor.set();
		add(fileTxt);

		barWidth = FlxG.width * 0.55;
		var barX = (FlxG.width - barWidth) / 2;
		var barY = fileTxt.y + 42;
		var barH = 22;

		var barBorder = new FlxSprite(barX - 2, barY - 2).makeGraphic(Std.int(barWidth) + 4, barH + 4, 0xFF3A4A7A);
		barBorder.scrollFactor.set();
		add(barBorder);

		barBg = new FlxSprite(barX, barY).makeGraphic(Std.int(barWidth), barH, 0xFF1A1A2E);
		barBg.scrollFactor.set();
		add(barBg);

		barFill = new FlxSprite(barX, barY).makeGraphic(1, barH, 0xFF5B8CFF);
		barFill.scrollFactor.set();
		add(barFill);

		percentTxt = new FlxText(0, barY + barH + 14, FlxG.width, '0%', 22);
		percentTxt.setFormat(Paths.font('vcr.ttf'), 22, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		percentTxt.borderSize = 2;
		percentTxt.scrollFactor.set();
		add(percentTxt);

		countTxt = new FlxText(0, percentTxt.y + 28, FlxG.width, '0 / ' + total, 16);
		countTxt.setFormat(Paths.font('vcr.ttf'), 16, 0xFF8888AA, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		countTxt.borderSize = 1;
		countTxt.scrollFactor.set();
		add(countTxt);

		var tip = new FlxText(0, FlxG.height * 0.88, FlxG.width, 'Do not close the game while extracting.', 14);
		tip.setFormat(Paths.font('vcr.ttf'), 14, 0xFF666688, CENTER);
		tip.scrollFactor.set();
		add(tip);

		targetProgress = 0;
		applyBarVisual(0);
	}

	function applyBarVisual(p:Float):Void
	{
		p = FlxMath.bound(p, 0, 1);
		var w = Std.int(Math.max(1, Math.floor(barWidth * p)));
		barFill.makeGraphic(w, Std.int(barBg.height), 0xFF5B8CFF);
		barFill.x = barBg.x;
		barFill.y = barBg.y;
		percentTxt.text = Std.int(Math.floor(p * 100)) + '%';
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		displayProgress = FlxMath.lerp(displayProgress, targetProgress, FlxMath.bound(elapsed * 12, 0, 1));
		applyBarVisual(displayProgress);

		if (finishing)
			return;

		// Let the UI paint for a couple of frames before heavy work
		framesWaited++;
		if (framesWaited < 2)
			return;

		if (index >= total)
		{
			finishing = true;
			statusTxt.text = 'Done!';
			fileTxt.text = '';
			targetProgress = 1;
			countTxt.text = total + ' / ' + total;
			FlxTween.num(0, 1, 0.4, {
				onComplete: function(_) {
					MusicBeatState.switchState(new MainMenuState());
				}
			});
			return;
		}

		var file = queue[index];
		statusTxt.text = 'Extracting mods, please wait...';
		fileTxt.text = file;
		countTxt.text = index + ' / ' + total;
		targetProgress = (total <= 0) ? 1 : (index / total);

		try
		{
			ModZipExtractor.extractOne(file);
		}
		catch (e:Dynamic)
		{
			trace('[ZipExtractState] ' + e);
		}

		index++;
		countTxt.text = index + ' / ' + total;
		targetProgress = (total <= 0) ? 1 : (index / total);
		if (index < total)
			fileTxt.text = queue[index];
	}
}
