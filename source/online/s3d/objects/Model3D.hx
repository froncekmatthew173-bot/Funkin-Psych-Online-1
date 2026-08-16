package online.s3d.objects;

import away3d.animators.IAnimator;
import away3d.animators.SkeletonAnimationSet;
import away3d.animators.SkeletonAnimator;
import away3d.containers.ObjectContainer3D;
import away3d.entities.Mesh;
import away3d.events.LoaderEvent;
import away3d.loaders.Loader3D;
import away3d.loaders.parsers.AC3DParser;
import away3d.loaders.parsers.AWD2Parser;
import away3d.loaders.parsers.DAEParser;
import away3d.loaders.parsers.DXFParser;
import away3d.loaders.parsers.MD2Parser;
import away3d.loaders.parsers.MD5AnimParser;
import away3d.loaders.parsers.MD5MeshParser;
import away3d.loaders.parsers.Max3DSParser;
import away3d.loaders.parsers.OBJParser;
import away3d.loaders.parsers.ParserBase;
import backend.Paths;
import openfl.utils.AssetType;
import lime.utils.AssetType as LimeAssetType;
import lime.utils.Assets;
#if sys
import sys.FileSystem;
import sys.io.File;
#end

/**
	Loads an actual 3D model into the scene using the Away3D parsers
	(3ds, obj, dae, ac, awd, md5mesh, md5anim, md2, dxf...).
	Also supports skeletal animation clips for animated characters.
**/
class Model3D extends ObjectContainer3D {
	public var modelData:SpriteProps;
	public var onLoaded:Void->Void = null;
	public var loaded(default, null):Bool = false;

	var loader:Loader3D;
	var animator:SkeletonAnimator;

	public function new(props:SpriteProps, ?modelPath:String) {
		super();

		props ??= {};
		modelData = props;

		var path:String = modelPath ?? props.image;
		if (path == null || path.length == 0)
			throw 'Model image/path not provided and is null!';

		loader = new Loader3D(false);
		addChild(loader);

		loader.addEventListener(LoaderEvent.RESOURCE_COMPLETE, onResourceComplete);
		loader.addEventListener(LoaderEvent.LOAD_ERROR, onLoadError);

		var absolute = resolveModelPath(path);
		if (absolute == null) {
			trace('Model "$path" not found!');
			return;
		}

		var ext = extensionOf(path);
		var parser = parserForExtension(ext);
		if (parser == null) {
			trace('No Away3D parser for model extension "$ext"!');
			return;
		}

		@:privateAccess parser._fileName = absolute;

		var data:Dynamic;
		if (isBinary(ext)) {
			#if sys
			if (FileSystem.exists(absolute))
				data = File.getBytes(absolute);
			else
			#end
				data = Assets.getBytes(absolute);
		} else {
			#if sys
			if (FileSystem.exists(absolute))
				data = File.getContent(absolute);
			else
			#end
				data = Assets.getText(absolute);
		}

		try {
			loader.loadData(data, null, null, parser);
		} catch (e:Dynamic) {
			trace('Failed to load model "$path": $e');
		}
	}

	function onResourceComplete(_:Dynamic):Void {
		loaded = true;

		var mesh:Mesh = findMesh(this);
		if (mesh != null) {
			var anim:IAnimator = mesh.animator;
			if (Std.isOfType(anim, SkeletonAnimator)) {
				animator = cast anim;
				extra = {onUpdate: (dt:Float) -> updateAnimator(dt)};
				updateAnimator(0);
			}
		}

		if (onLoaded != null)
			onLoaded();
	}

	function onLoadError(_:Dynamic):Void {
		trace('Error loading model "${id}"');
	}

	inline function updateAnimator(_:Float):Void {
		if (animator != null)
			animator.update(0);
	}

	function findMesh(container:ObjectContainer3D):Mesh {
		for (i in 0...container.numChildren) {
			var child = container.getChildAt(i);
			if (child is Mesh)
				return cast child;
			if (child is ObjectContainer3D) {
				var mesh = findMesh(cast child);
				if (mesh != null)
					return mesh;
			}
		}
		return null;
	}

	/**
		Plays a skeletal animation clip by name, if available.
		Returns true if it changed the animation.
	**/
	public function play(name:String):Bool {
		if (name == null || animator == null)
			return false;

		var animSet:SkeletonAnimationSet = cast animator.animationSet;
		if (animSet == null || !animSet.hasAnimation(name))
			return false;

		try {
			animator.play(name);
			return true;
		} catch (e:Dynamic) {
			return false;
		}
	}

	public function hasAnimation(name:String):Bool {
		if (name == null || animator == null)
			return false;
		var animSet:SkeletonAnimationSet = cast animator.animationSet;
		return animSet != null && animSet.hasAnimation(name);
	}

	override public function dispose():Void {
		super.dispose();
		if (loader != null) {
			while (loader.numChildren > 0)
				loader.getChildAt(0).dispose();
			loader = null;
		}
		while (numChildren > 0)
			getChildAt(0).dispose();
	}

	static function isBinary(ext:String):Bool {
		return switch (ext) {
			case '3ds' | 'md2' | 'awd':
				true;
			default:
				false;
		}
	}

	static function extensionOf(path:String):String {
		var i = path.lastIndexOf('.');
		if (i < 0)
			return '';
		return path.substring(i + 1).toLowerCase();
	}

	public static function parserForExtension(ext:String):ParserBase {
		return switch (ext) {
			case '3ds': new Max3DSParser();
			case 'obj': new OBJParser();
			case 'dae': new DAEParser();
			case 'ac': new AC3DParser();
			case 'awd': new AWD2Parser();
			case 'md5mesh': new MD5MeshParser();
			case 'md5anim': new MD5AnimParser();
			case 'md2': new MD2Parser();
			case 'dxf': new DXFParser();
			default: null;
		}
	}

	public static function supportsExtension(ext:String):Bool {
		return parserForExtension(ext) != null;
	}

	public static function isModelDataType(type:String):Bool {
		return switch (type) {
			case '3ds' | 'obj' | 'model' | 'dae' | 'ac' | 'awd' | 'md5mesh' | 'md5anim' | 'md2' | 'dxf':
				true;
			default:
				false;
		}
	}

	static function resolveModelPath(path:String):String {
		var ext = extensionOf(path);
		var type = isBinary(ext) ? AssetType.BINARY : AssetType.TEXT;
		var limeType = isBinary(ext) ? LimeAssetType.BINARY : LimeAssetType.TEXT;

		var candidates:Array<String> = [];
		#if MODS_ALLOWED
		candidates.push(Paths.getPath('models/' + path, type, null, true));
		#else
		candidates.push(Paths.getPath('models/' + path, type));
		#end
		#if MODS_ALLOWED
		candidates.push(Paths.getPath(path, type, null, true));
		#else
		candidates.push(Paths.getPath(path, type));
		#end
		candidates.push(path);
		for (candidate in candidates) {
			if (candidate == null) continue;
			#if sys
			if (FileSystem.exists(candidate))
				return candidate;
			#end
			if (Assets.exists(candidate, limeType))
				return candidate;
		}
		return null;
		}
}