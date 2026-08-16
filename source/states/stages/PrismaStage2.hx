package states.stages;

import states.stages.objects.*;
import flixel.addons.effects.FlxSkewedSprite;

class PrismaStage2 extends BaseStage
{
	// If you're moving your stage from PlayState to a stage file,
	// you might have to rename some variables if they're missing, for example: camZooming -> game.camZooming

	override function create()
	{
				var bg = new FlxSprite().loadGraphic(Paths.image("prismaStage/space"));
				bg.antialiasing = true;
				bg.scrollFactor.set();
				bg.screenCenter(XY);
				add(bg);

				var sun = new FlxSprite().loadGraphic(Paths.image("prismaStage/moon"));
				sun.setPosition(FlxG.width / 2 - sun.width / 2, -175);
				sun.antialiasing = true;
				sun.scrollFactor.set(0.2, 0.2);
				add(sun);

				var mtn:FlxSprite = new FlxSprite().loadGraphic(Paths.image("prismaStage/city"));
				mtn.setPosition(FlxG.width / 2 - mtn.width / 2, -100);
				mtn.antialiasing = true;
				mtn.scrollFactor.set(0.33, 0.33);
				add(mtn);

				var skewScale:Float = -0.07;
				var skewGrid:FlxSkewedSprite = new FlxSkewedSprite();
				skewGrid.loadGraphic(Paths.image("prismaStage/tile2"));
				skewGrid.antialiasing = true;
				skewGrid.setPosition(FlxG.width / 2 - skewGrid.width / 2, 600);
				add(skewGrid);
	}
}