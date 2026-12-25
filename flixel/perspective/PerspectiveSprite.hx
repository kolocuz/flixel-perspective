package flixel.perspective;

import flixel.math.FlxPoint;
import flixel.FlxG;
import flixel.util.FlxColor;
import flixel.system.FlxAssets.FlxGraphicAsset;
import flixel.perspective.PerspectiveShader;
import flixel.FlxSprite;
import flixel.perspective.IPerspectiveObject;

class PerspectiveSprite extends FlxSprite implements IPerspectiveSprite
{
	public static var gameDepth:Float = 720; // game dimensions: width * height * depth
	
	public var z(default, set):Float = 0;
	public var fov(default, set):Float = 90;
	public var angleX(default, set):Float = 0;
	public var angleY(default, set):Float = 0;
	public var originZ:flixel.math.FlxPoint3D = new flixel.math.FlxPoint3D();
	
	public var useGroupAngle(default, set):Bool = false;
	public var groupOrigin:FlxPoint = FlxPoint.get();
	public var groupAngles:FlxPoint = FlxPoint.get();
	public var groupZ(default, set):Float = 0;
	
	public var useDepthColor(default, set):Bool = false;
	public var depthColor(default, set):FlxColor = 0xFF000000;
	
	var _centerOffset:Array<Float> = [0, 0, 0];
	var _groupOffset:Array<Float> = [0, 0];
	var _groupAngle:Array<Float> = [0, 0];
	
	public function new(X:Float = 0, Y:Float = 0, Z:Float = 0, ?SimpleGraphic:FlxGraphicAsset)
	{
		super(X, Y, SimpleGraphic);
		shader = new PerspectiveShader();
		shader.data.centerOffset.value = _centerOffset;
		shader.data.groupOffset.value = _groupOffset;
		shader.data.groupAngle.value = _groupAngle;
		z = Z;
		fov = 90;
		angleX = 0;
		angleY = 0;
		useGroupAngle = false;
		centerZOrigin();
	}
	
	override public function makeGraphic(width:Int, height:Int, color:FlxColor = FlxColor.WHITE, unique:Bool = false, ?key:Null<String>):FlxSprite
	{
		super.makeGraphic(width, height, color, unique, key);
		centerZOrigin();
		return this;
	}
	
	override public function loadGraphic(graphic:FlxGraphicAsset, animated:Bool = false, frameWidth:Int = 0, frameHeight:Int = 0, unique:Bool = false,
			?key:Null<String>):FlxSprite
	{
		super.loadGraphic(graphic, animated, frameWidth, frameHeight, unique, key);
		centerZOrigin();
		return this;
	}
	
	override public function drawComplex(camera:FlxCamera)
	{
		_centerOffset[0] = FlxG.width / 2 - originZ.x - x;
		_centerOffset[1] = FlxG.height / 2 - originZ.y - y;
		_centerOffset[2] = originZ.z / gameDepth;
		_groupOffset[0] = FlxG.width / 2 - groupOrigin.x;
		_groupOffset[1] = FlxG.height / 2 - groupOrigin.y;
		_groupAngle[0] = groupAngles.x;
		_groupAngle[1] = groupAngles.y;
		if (useGroupAngle)
			PerspectiveShader.computeRotation(shader.data.groupRotation.value, groupAngles.x, groupAngles.y, shader.data.invertY.value[0]);
		super.drawComplex(camera);
	}
	
	// must update hitbox first when using makeGraphic, 0 means that the spr will rotate around itself
	public inline function centerZOrigin():Void
		originZ.setTo(frameWidth * scale.x / 2, frameHeight * scale.y / 2, 0);
		
	override public function updateHitbox():Void
	{
		super.updateHitbox();
		centerZOrigin();
	}
	
	public function set_z(z:Float):Float
	{
		this.shader.data.zCoord.value = [(z + groupZ) / gameDepth + 1];
		return this.z = z;
	}
	
	public function set_groupZ(z:Float):Float
	{
		this.shader.data.zCoord.value = [(this.z + z) / gameDepth + 1];
		return this.groupZ = z;
	}
	
	public function set_fov(fov:Float):Float
	{
		final fovRad = fov * Math.PI / 180;
		this.shader.data.fov.value = [fovRad];
		this.shader.data.zn.value = [1 / Math.tan(fovRad / 2)];
		return this.fov = fov;
	}
	
	public function set_angleX(angleX:Float):Float
	{
		this.shader.data.angleX.value = [angleX * Math.PI / 180];
		this.angleX = angleX;
		updateRotation();
		return angleX;
	}
	
	public function set_angleY(angleY:Float):Float
	{
		this.shader.data.angleY.value = [angleY * Math.PI / 180];
		this.angleY = angleY;
		updateRotation();
		return angleY;
	}
	
	function updateRotation():Void
	{
		PerspectiveShader.computeRotation(shader.data.rotation.value, angleX * Math.PI / 180, angleY * Math.PI / 180, shader.data.invertY.value[0]);
	}
	
	public function set_useGroupAngle(v:Bool):Bool
	{
		shader.data.groupedAngle.value = [v];
		return this.useGroupAngle = v;
	}
	
	public function set_useDepthColor(useDepthColor:Bool):Bool
	{
		this.shader.data.useDepthColor.value = [useDepthColor];
		return this.useDepthColor = useDepthColor;
	}
	
	public function set_depthColor(depthColor:FlxColor):FlxColor
	{
		this.shader.data.depthColor.value = [depthColor.redFloat, depthColor.greenFloat, depthColor.blueFloat];
		return this.depthColor = depthColor;
	}
}

interface IPerspectiveSprite extends flixel.FlxSprite.IFlxSprite extends flixel.perspective.IPerspectiveObject {}
