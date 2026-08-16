package objects;

import away3d.animators.VertexAnimationSet;
import away3d.animators.nodes.VertexClipNode;
import away3d.entities.Mesh;
import away3d.core.base.Geometry;
import openfl.display.BitmapData;
import openfl.geom.Point;
import openfl.geom.Rectangle;
import flixel.FlxG;
import ModelThing;

/**
 * Bakes a loaded 3D model character (MD2) into a 2D animation sheet: PNG image,
 * a TexturePacker/Sparrow-compatible XML and a Psych character JSON.
 */
class SpriteSheetBaker
{
	public var sheet:BitmapData;

	/** The per-animation frame metadata (sheet placement + offsets). */
	public var anims:Array<BakedAnim>;

	public var sheetName:String = "spritesheet";

	/** The per-animation JSON/offset data ready to be serialized. */
	public var characterJson:Dynamic;

	public function new()
	{
		anims = [];
	}

	/**
	 * Renders every frame of every animation of the given model into `sheet`.
	 * NOTE: the owning Character's ModelView must already be constructed.
	 */
	public function bake(model:ModelThing):Void
	{
		anims = [];

		var animationSet:VertexAnimationSet = model.animationSet;
		if (animationSet == null || model.modelView == null)
		{
			FlxG.log.error("SpriteSheetBaker: model not fully loaded, cannot bake.");
			return;
		}

		var names = animationSet.animationNames;
		var liveMesh:Mesh = model.mesh;
		if (liveMesh == null)
		{
			FlxG.log.error("SpriteSheetBaker: mesh is null, cannot bake.");
			return;
		}

		var bakeMesh:Mesh = new Mesh(null, liveMesh.material);
		bakeMesh.transform = liveMesh.transform.clone();
		bakeMesh.scaleX = liveMesh.scaleX;
		bakeMesh.scaleY = liveMesh.scaleY;
		bakeMesh.scaleZ = liveMesh.scaleZ;
		bakeMesh.castsShadows = liveMesh.castsShadows;

		// remove animator so the frame geometry renders statically
		bakeMesh.animator = null;

		// hide the live animated mesh so the bake mesh is the only thing rendered
		liveMesh.visible = false;

		model.modelView.addModel(bakeMesh);

		for (name in names)
		{
			var clip:VertexClipNode = cast animationSet.getAnimation(name);
			if (clip == null)
				continue;

			var frameCount:Int = clip.frames.length;
			if (frameCount == 0)
				continue;

			var frameDur:Int = 166;
			if (clip.durations != null && clip.durations.length > 0)
				frameDur = clip.durations[0];

			var baked:BakedAnim = {
				name: name,
				fps: Math.round(1000 / Math.max(1, frameDur)),
				frameCount: frameCount,
				frames: []
			};

			for (i in 0...frameCount)
			{
				var geom:Geometry = clip.frames[i];

				// swap the exact frame geometry, then render + capture
				bakeMesh.geometry = geom;

				var bmp:BitmapData = model.modelView.captureFrame();
				if (bmp == null)
				{
					FlxG.log.error("SpriteSheetBaker: failed to capture frame " + name + " " + i);
					break;
				}

				var rect:FrameBounds = computeBounds(bmp);

				var frame:BakedFrame = {
					anim: name,
					index: i,
					bmp: cropBitmap(bmp, rect),
					centerX: Std.int((rect.maxX + rect.minX) / 2),
					centerY: Std.int((rect.maxY + rect.minY) / 2),
					offsetX: 0,
					offsetY: 0,
					sheetX: 0,
					sheetY: 0,
					cellW: 0,
					cellH: 0
				};
				baked.frames.push(frame);
				bmp.dispose();
			}

			anims.push(baked);
		}

		model.modelView.view.scene.removeChild(bakeMesh);
		bakeMesh.geometry = null;
		bakeMesh.dispose();

		// restore the live mesh
		liveMesh.visible = true;

		// Anchor all frames to the projected world origin (first frame's bounds center)
		// so every animation lines up to the same screen point when drawn.
		var anchorX:Int = 0;
		var anchorY:Int = 0;
		if (anims.length > 0 && anims[0].frames.length > 0)
		{
			anchorX = anims[0].frames[0].centerX;
			anchorY = anims[0].frames[0].centerY;
		}
		for (a in anims)
			for (f in a.frames)
			{
				f.offsetX = anchorX - f.centerX;
				f.offsetY = anchorY - f.centerY;
			}

		buildSheet();
		buildJson(model);
		trace("SpriteSheetBaker: baked " + totalFrameCount() + " frames across " + anims.length + " anims.");
	}

	function totalFrameCount():Int
	{
		var n:Int = 0;
		for (a in anims)
			n += a.frames.length;
		return n;
	}

	function computeBounds(bmp:BitmapData):FrameBounds
	{
		var minX:Int = bmp.width;
		var minY:Int = bmp.height;
		var maxX:Int = 0;
		var maxY:Int = 0;
		var found = false;
		var px:Int;
		for (y in 0...bmp.height)
		{
			for (x in 0...bmp.width)
			{
				px = bmp.getPixel32(x, y);
				if ((px >>> 24) != 0)
				{
					if (x < minX) minX = x;
					if (x > maxX) maxX = x;
					if (y < minY) minY = y;
					if (y > maxY) maxY = y;
					found = true;
				}
			}
		}
		if (!found)
			return {minX: 0, minY: 0, maxX: 0, maxY: 0};
		return {minX: minX, minY: minY, maxX: maxX, maxY: maxY};
	}

	// Crops a BitmapData to the given bounds, returning a new image.
	function cropBitmap(src:BitmapData, rect:FrameBounds):BitmapData
	{
		var w = rect.maxX - rect.minX + 1;
		var h = rect.maxY - rect.minY + 1;
		var out:BitmapData = new BitmapData(w, h, true, 0x00000000);
		out.copyPixels(src, new Rectangle(rect.minX, rect.minY, w, h), new Point(0, 0));
		return out;
	}

	function buildSheet():Void
	{
		var frames = totalFrameCount();
		if (frames == 0)
			return;

		// power-of-two sheet grid
		var cols = Std.int(Math.ceil(Math.sqrt(frames)));
		var rows = Std.int(Math.ceil(frames / cols));

		var cellW:Int = 0;
		var cellH:Int = 0;
		for (a in anims)
			for (f in a.frames)
			{
				if (f.bmp.width > cellW) cellW = f.bmp.width;
				if (f.bmp.height > cellH) cellH = f.bmp.height;
			}

		var sheetW = nextPow2(cols * cellW);
		var sheetH = nextPow2(rows * cellH);

		sheet = new BitmapData(sheetW, sheetH, true, 0x00000000);

		var i:Int = 0;
		var fx:Int, fy:Int;
		for (a in anims)
			for (f in a.frames)
			{
				var col = i % cols;
				var row = Std.int(i / cols);
				fx = col * cellW;
				fy = row * cellH;
				sheet.copyPixels(f.bmp, f.bmp.rect, new Point(fx, fy));
				f.sheetX = fx;
				f.sheetY = fy;
				f.cellW = cellW;
				f.cellH = cellH;
				f.bmp.dispose();
				f.bmp = null;
				i++;
			}
	}

	static function nextPow2(n:Int):Int
	{
		var p:Int = 1;
		while (p < n)
			p <<= 1;
		return p;
	}

	function buildJson(model:ModelThing):Void
	{
		var animArr:Array<Dynamic> = [];
		for (a in anims)
		{
			var offX:Int = 0;
			var offY:Int = 0;
			if (a.frames.length > 0)
			{
				offX = a.frames[0].offsetX;
				offY = a.frames[0].offsetY;
			}
			animArr.push({
				anim: a.name,
				name: a.name,
				fps: a.fps,
				loop: true,
				indices: [for (i in 0...a.frames.length) i],
				offsets: [offX, offY]
			});
		}

		characterJson = {
			animations: animArr,
			image: sheetName,
			scale: 1,
			sing_duration: 4,
			healthicon: "",
			position: [0, 0],
			camera_position: [0, 0],
			flip_x: false,
			no_antialiasing: false,
			healthbar_colors: [255, 255, 255]
		};
	}

	public function toXml():String
	{
		var s:String = '<TextureAtlas imagePath="' + sheetName + '.png" width="' + sheet.width + '" height="' + sheet.height + '">\n';
		for (a in anims)
		{
			for (f in a.frames)
			{
				s += '\t<SubTexture name="' + a.name + ' ' + f.index + '" x="' + f.sheetX + '" y="' + f.sheetY + '" width="' + f.cellW
					+ '" height="' + f.cellH + '" frameX="' + f.offsetX + '" frameY="' + f.offsetY + '" frameWidth="' + f.cellW + '" frameHeight="'
					+ f.cellH + '"/>\n';
			}
		}
		s += '</TextureAtlas>';
		return s;
	}
}

typedef BakedFrame = {
	var anim:String;
	var index:Int;
	var bmp:BitmapData;
	var centerX:Int;
	var centerY:Int;
	var offsetX:Int;
	var offsetY:Int;
	var sheetX:Int;
	var sheetY:Int;
	var cellW:Int;
	var cellH:Int;
}

typedef BakedAnim = {
	var name:String;
	var fps:Int;
	var frameCount:Int;
	var frames:Array<BakedFrame>;
}

typedef FrameBounds = {
	var minX:Int;
	var minY:Int;
	var maxX:Int;
	var maxY:Int;
}