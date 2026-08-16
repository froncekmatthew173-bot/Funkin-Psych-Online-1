package objects;

import flash.display.Sprite;
import flash.events.Event;
import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxText;
import flixel.system.FlxAssets.FlxShader;
import shaders.RGBPalette;

class Dialogue {
	public static var active:Bool = false;
	public static var lines:Array<DialogueLine> = [];
	public static var currentLine:Int = 0;
	public static var currentText:String = '';
	public static var dialogueTimer:Float = 0;
	public static var dialogueSpeed:Float = 0.05;
	public static var isPlaying:Bool = false;
	public static var onClose:Void->Void = null;

	public static function addLine(text:String, ?callback:Void->Void = null):Void {
		lines.push({
			text: text,
			callback: callback,
			played: false
		});
		if (!active) start();
	}

	public static function addLines(...texts:Array<String>):Void {
		for (t in texts) addLine(t);
	}

	public static function start():Void {
		active = true;
		currentLine = 0;
		currentText = lines.length > 0 ? lines[0].text : '';
		dialogueTimer = 0;
		isPlaying = true;
	}

	public static function stop():Void {
		active = false;
		isPlaying = false;
	}

	public static function clear():Void {
		lines = [];
		currentLine = 0;
		currentText = '';
		active = false;
		isPlaying = false;
	}

	public static function update(elapsed:Float):Void {
		if (!active) return;
		dialogueTimer += elapsed;
	}

	public static function draw():Void {
		if (!active) return;
		var text = lines[currentLine].text;
		var y = 100 + (currentLine * 30);

		var font = ClientPrefs.data.font;
		var fontSize = ClientPrefs.data.fontSize;
		var color = ClientPrefs.data.dialogueColor;

		var textRenderer = new FlxText(200, y, FlxG.width - 400, text, fontSize);
		textRenderer.setFormat(Paths.font(font), fontSize, color, RIGHT);
		textRenderer.border = true;
		textRenderer.borderColor = FlxColor.BLACK;
		textRenderer.scroll = true;
		textRenderer.alpha = 0.8;
		addChild(textRenderer);

		if (dialogueTimer > dialogueSpeed) {
			currentLine++;
			if (currentLine >= lines.length) {
				currentLine = 0;
				currentText = '';
			} else {
				currentText = lines[currentLine].text;
			}
			dialogueTimer = 0;
		}
	}
}