package objects;

import flixel.FlxSprite;
import flixel.FlxG;
import flixel.util.FlxRect;

class CustomHealthBar extends FlxSprite {
	public var player:Int = 0;
	public var value:Float = 100;
	public var maxValue:Float = 100;
	public var color:FlxColor = FlxColor.WHITE;
	public var showPercent:Bool = true;
	public var barWidth:Int = 200;
	public var barHeight:Int = 20;

	public function new(x:Float, y:Float, player:Int = 0) {
		super(x, y);
		this.player = player;
		loadGraphic(Paths.image("healthbar"), true, 200, 20);
		updateHitbox();
	}

	public function setHealth(val:Float):Void {
		value = FlxMath.remapToRange(FlxMath.bound(val, 0, maxValue), 0, maxValue, 0, 100);
	}

	public function drawBar():Void {
		var barX = x;
		var barY = y + 5;
		var fillWidth = (value / maxValue) * barWidth;

		if (fillWidth > 0) {
			graphics.beginFill(color);
			graphics.drawRect(0, 0, barWidth, barHeight);
			graphics.fillRect(0, 0, Std.int(fillWidth), barHeight);
			graphics.endFill();
		}
	}

	override public function update(elapsed:Float):Void {
		super.update(elapsed);
	}
}