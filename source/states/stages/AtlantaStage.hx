package states.stages;

import states.stages.objects.*;

class AtlantaStage extends BaseStage
{
	// If you're moving your stage from PlayState to a stage file,
	// you might have to rename some variables if they're missing, for example: camZooming -> game.camZooming

	override function create()
	{
				var bg:FlxSprite = new FlxSprite(-625, -200).loadGraphic(Paths.image('ghoti/bg'));
				bg.antialiasing = true;
				bg.active = false;
				add(bg);
	}
}