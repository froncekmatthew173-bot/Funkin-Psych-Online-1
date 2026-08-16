package objects;

import flixel.graphics.frames.FlxTileFrames;
import flixel.graphics.FlxGraphic;
import openfl.display.BitmapData;
import openfl.geom.Point;

class HealthIcon extends FlxSprite
{
	public var sprTracker:FlxSprite;
	private var isOldIcon:Bool = false;
	public var isPlayer:Bool = false;
	private var char:String = '';
	public var ox:Int;

	public function new(char:String = 'bf', isPlayer:Bool = false, ?allowGPU:Bool = true)
	{
		super();
		isOldIcon = (char == 'bf-old');
		this.isPlayer = isPlayer;
		if (char != null)
			changeIcon(char, allowGPU);
		scrollFactor.set();
	}

	override function update(elapsed:Float) {
		snapToTracker();

		super.update(elapsed);
	}

	public function snapToTracker() {
		if (sprTracker != null)
			setPosition(sprTracker.x + sprTracker.width + 12, sprTracker.y - 30);
	}

	public static function findIconPath(char:String) {
		if (hasFPSPlusHealthIcon(char))
			return 'healthicons/$char';

		var name:String = 'icons/' + char;
		if(!Paths.fileExists('images/' + name + '.png', IMAGE)) name = 'icons/icon-' + char; //Older versions of psych engine's support
		if(!Paths.fileExists('images/' + name + '.png', IMAGE)) name = 'icons/icon-face'; //Prevents crash from missing icon
		return name;
	}

	private static function isFPSPlusLoaded():Bool {
		return Mods.getGlobalMods().contains("FPSPlus");
	}

	private static function hasFPSPlusHealthIcon(char:String):Bool {
		return isFPSPlusLoaded() && Paths.fileExists('images/healthicons/$char/normal.png', IMAGE);
	}

	private function loadFPSPlusHealthIcon(char:String):FlxGraphic {
		var normalGraphic = Paths.image('healthicons/$char/normal');
		var loseGraphic = Paths.image('healthicons/$char/lose');
		var winGraphic = Paths.image('healthicons/$char/win');

		if (normalGraphic == null || loseGraphic == null || winGraphic == null)
			return null;

		var normalBmp:BitmapData = normalGraphic.bitmap;
		var loseBmp:BitmapData = loseGraphic.bitmap;
		var winBmp:BitmapData = winGraphic.bitmap;

		if (normalBmp == null || loseBmp == null || winBmp == null)
			return null;

		var w:Int = normalBmp.width;
		var h:Int = normalBmp.height;

		var combined:BitmapData = new BitmapData(w * 3, h, true, 0x00000000);
		combined.copyPixels(normalBmp, normalBmp.rect, new Point(0, 0));
		combined.copyPixels(loseBmp, loseBmp.rect, new Point(w, 0));
		combined.copyPixels(winBmp, winBmp.rect, new Point(w * 2, 0));

		return FlxGraphic.fromBitmapData(combined, false, 'healthicons/$char');
	}

	private var iconOffsets:Array<Float> = [0, 0];
	public function changeIcon(char:String, ?allowGPU:Bool = true) {
		if(this.char != char) {
			if (hasFPSPlusHealthIcon(char)) {
				var graphic = loadFPSPlusHealthIcon(char);
				if (graphic != null) {
					this.char = char;
					loadIcon(graphic);
					return;
				}
			}

			var name:String = findIconPath(char);
			
			var graphic = Paths.image(name, allowGPU);
			if (graphic == null) {
				if (char != 'face')
					changeIcon('face');
				if (char != 'prisma')
					changeIcon('prisma');
				return;
			}

			this.char = char;
			loadIcon(graphic);
		}
	}

	public function loadIcon(asset:flixel.system.FlxAssets.FlxGraphicAsset) {
		loadGraphic(asset, true);

		final tileFrames:FlxTileFrames = cast frames;
		if (tileFrames?.tileSize == null)
			return;

		var iSize:Float = Math.round(tileFrames.parent.width / tileFrames.parent.height);
		tileFrames.tileSize.set(Math.floor(tileFrames.parent.width / iSize), Math.floor(tileFrames.parent.height));
		iconOffsets[0] = (width - 150) / iSize;
		iconOffsets[1] = (height - 150) / iSize;
		iconOffsets[2] = (width - 150) / iSize;
		updateHitbox();

		animation.add(char, [for(i in 0...frames.frames.length) i], 0, false, isPlayer);
		animation.play(char);

		if(char.endsWith('-pixel'))
			antialiasing = false;
		else
			antialiasing = ClientPrefs.data.antialiasing;
	}

	override function updateHitbox()
	{
		super.updateHitbox();
		offset.x = iconOffsets[0];
		offset.y = iconOffsets[1];
	}

	public function getCharacter():String {
		return char;
	}
}