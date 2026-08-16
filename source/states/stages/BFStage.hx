package states.stages;

import states.stages.objects.*;

class BFStage extends BaseStage
{
	// If you're moving your stage from PlayState to a stage file,
	// you might have to rename some variables if they're missing, for example: camZooming -> game.camZooming

	override function create()
	{
				var bg:FlxSprite = new FlxSprite(-500, -200).loadGraphic(Paths.image('bfStage/bg2'));
				bg.antialiasing = true;
				bg.active = false;
				bg.scrollFactor.set(0.3, 0.3);
				add(bg);

				var fore:FlxSprite = new FlxSprite(-500, -200).loadGraphic(Paths.image('bfStage/fg'));
				fore.antialiasing = true;
				fore.active = false;
				add(fore);
	}
}