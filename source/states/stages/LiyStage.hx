package states.stages;

import states.stages.objects.*;

class LiyStage extends BaseStage
{
	var bopSprites:Array<Void->Void> = [];

	override function create()
	{
				var bg:FlxSprite = new FlxSprite(-600, -300);
				bg.frames = Paths.getSparrowAtlas("lily/stuff");
				bg.animation.addByPrefix("idle", "stage", 24, false);
				bg.scrollFactor.set(0.7, 0.7);
				bg.antialiasing = true;
				bg.active = false;
				bg.animation.play("idle", true);
				add(bg);

				var roadinner = new FlxSprite();
				roadinner.frames = Paths.getSparrowAtlas("lily/stuff");
				roadinner.animation.addByPrefix("idle", "roadinner", 24, false);
				roadinner.scrollFactor.set(0.8, 0.8);
				roadinner.antialiasing = true;
				roadinner.animation.play("idle", true);
				roadinner.scale.x = 10;
				roadinner.updateHitbox();
				roadinner.setPosition(-600, 274);
				roadinner.active = false;
				add(roadinner);

				var light = new FlxSprite(80, 0);
				light.frames = Paths.getSparrowAtlas("lily/morestuff");
				light.animation.addByPrefix("idle", "light", 24, false);
				light.antialiasing = true;
				light.scrollFactor.set(0.9, 0.9);
				add(light);
				bopSprites.push(function()
				{
					light.animation.play("idle", true);
				});
				light.animation.play("idle", true);

				var light2 = light.clone();
				light2.x += 1053;
				add(light2);
				bopSprites.push(function()
				{
					light2.animation.play("idle", true);
				});
				light2.animation.play("idle", true);

				var lilySoil = new FlxSprite(-200, 400);
				lilySoil.frames = Paths.getSparrowAtlas("lily/morestuff");
				lilySoil.animation.addByPrefix("idle", "soil", 24, false);
				lilySoil.antialiasing = true;
				lilySoil.scrollFactor.set(0.9, 0.9);
				add(lilySoil);
				bopSprites.push(function()
				{
					lilySoil.animation.play("idle", true);
				});
				lilySoil.animation.play("idle", true);

				var roadfront = new FlxSprite(-600, 581);
				roadfront.frames = Paths.getSparrowAtlas("lily/stuff");
				roadfront.animation.addByPrefix("idle", "roadfront", 24, false);
				roadfront.scrollFactor.set(0.9, 0.9);
				roadfront.antialiasing = true;
				roadfront.active = false;
				roadfront.animation.play("idle", true);
				add(roadfront);

				var glasses = new FlxTypedGroup<FlxSprite>();

				var glass = new FlxSprite(0, 0);
				glass.frames = Paths.getSparrowAtlas("lily/morestuff");
				glass.antialiasing = true;
				glass.animation.addByPrefix("1", "glassOne", 24, false);
				glass.animation.addByPrefix("2", "glassTwo", 24, false);
				glass.animation.addByPrefix("3", "glassThree", 24, false);
				glass.animation.addByPrefix("4", "glassFour", 24, false);
				glass.animation.addByPrefix("5", "glassFive", 24, false);
				glass.scrollFactor.set(1, 1);
				glass.animation.play("1");
				glass.setPosition(-670, 850);
				glass.active = false;
				glasses.add(glass);
				for (i in [[2, 608], [3, 1239], [4, 1948], [5, 2521]])
				{
					var moreGlass = glass.clone();
					moreGlass.animation.play(Std.string(i[0]));
					moreGlass.setPosition(-670 + i[1], 850);
					moreGlass.active = false;
					glasses.add(moreGlass);
				}
				// var theTweens:Map<FlxSprite, FlxTween> = [];
				// bopSprites.push(function()
				// {
				// 	glasses.forEachAlive(function(sprite)
				// 	{
				// 		sprite.offset.y = 0;
				// 		if (theTweens[sprite] != null)
				// 		{
				// 			theTweens[sprite].start();
				// 		}
				// 		else
				// 		{
				// 			theTweens[sprite] = FlxTween.tween(sprite, {"offset.y": -25}, Conductor.crochet / 1000 / 2, {type: PINGPONG});
				// 		}
				// 	});
				// });
				// onDestroy.push(function()
				// {
				// 	for (twn in theTweens)
				// 	{
				// 		if (twn != null && twn.active)
				// 		{
				// 			twn.cancel();
				// 			twn.camFollow);
				// 		}
				// 		twn = null;
				// 	}
				// 	theTweens.clear();
				// });

				add(glasses);
	}
}