package flixel.perspective;

import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.group.FlxSpriteGroup;
import flixel.group.FlxSpriteGroup;
import flixel.math.FlxAngle;
import flixel.math.FlxPoint;
import flixel.perspective.IPerspectiveObject;
import flixel.perspective.PerspectiveSprite.IPerspectiveSprite;
import flixel.util.FlxColor;

class PerspectiveGroup extends FlxTypedSpriteGroup<PerspectiveObject> implements IPerspectiveObject
{
	public var z(default, set):Float = 0;
	
	public var fov(default, set):Float = 90;
	public var angleX(default, set):Float = 0;
	public var angleY(default, set):Float = 0;
	public var originZ:flixel.math.FlxPoint3D = new flixel.math.FlxPoint3D();
	public var useDepthColor(default, set):Bool = false;
	public var depthColor(default, set):FlxColor = 0xFF000000;
	
	public var useGroupAngle(default, set):Bool = false;
	public var groupOrigin:FlxPoint = FlxPoint.get();
	public var groupAngles:FlxPoint = FlxPoint.get();
	public var groupZ(default, set):Float = 0;
	
	public function new(x:Float = 0, y:Float = 0, maxSize:Int = 0)
	{
		super(x, y, maxSize);
	}
	
	override public function update(elapsed:Float)
	{
		if (useGroupAngle)
		{
			final gx = groupOrigin.x;
			final gy = groupOrigin.y;
			for (i in 0...length)
			{
				final obj = members[i];
				if (obj != null)
					obj.groupOrigin.set(gx, gy);
			}
		}
		else
		{
			final gx = originZ.x + findMinX();
			final gy = originZ.y + findMinY();
			for (i in 0...length)
			{
				final obj = members[i];
				if (obj != null)
					obj.groupOrigin.set(gx, gy);
			}
		}
		super.update(elapsed);
	}
	
	override public function add(obj:PerspectiveObject):PerspectiveObject
	{
		var gobj:PerspectiveGroup = cast obj;
		// if (obj?.members == null)
		// 	obj.set_useGroupAngle(true);
		// else
		if (gobj?.members != null)
		{
			// Adding Groups to a Group is currently not fully supported
			gobj.set_useGroupAngle(true);
			super.add(gobj); // only wrote it twice because i'm still thinking of a way to handle groups properly
		}
		else
		{
			obj.set_useGroupAngle(true);
			super.add(obj);
		}
		return obj;
	}
	
	public function centerZOrigin()
	{
		originZ.setTo(width / 2, height / 2, 0);
	}
	
	public function set_z(value:Float):Float
	{
		for (i in 0...length)
		{
			final obj = members[i];
			if (obj != null)
				obj.set_groupZ(value);
		}
		
		return z = value;
	}
	
	public function set_groupZ(value:Float):Float
	{
		for (i in 0...length)
		{
			final obj = members[i];
			if (obj != null)
				obj.set_z(z + (useGroupAngle ? value : 0));
		}
		return groupZ = value;
	}
	
	public function set_fov(value:Float):Float
	{
		for (i in 0...length)
		{
			final obj = members[i];
			if (obj != null)
				obj.set_fov(value);
		}
		return fov = value;
	}
	
	private function set_angleX(value:Float):Float
	{
		for (i in 0...length)
		{
			final obj = members[i];
			if (obj == null) continue;
			var gobj:PerspectiveGroup = cast obj;
			if (gobj?.members != null)
				gobj.set_angleX(value);
			else
				obj.groupAngles.set_x((value * FlxAngle.TO_RAD));
		}
		return angleX = value;
	}
	
	private function set_angleY(value:Float):Float
	{
		for (i in 0...length)
		{
			final obj = members[i];
			if (obj == null) continue;
			var gobj:PerspectiveGroup = cast obj;
			if (gobj?.members != null)
				gobj.set_angleY(value);
			else
				obj.groupAngles.set_y((value * FlxAngle.TO_RAD));
		}
		return angleY = value;
	}
	
	public function set_depthColor(value:FlxColor):FlxColor
	{
		for (i in 0...length)
		{
			final obj = members[i];
			if (obj != null)
				obj.set_depthColor(value);
		}
		return depthColor = value;
	}
	
	public function set_useDepthColor(value:Bool):Bool
	{
		for (i in 0...length)
		{
			final obj = members[i];
			if (obj != null)
				obj.set_useDepthColor(value);
		}
		return useDepthColor = value;
	}
	
	public function set_useGroupAngle(value:Bool):Bool
		return useGroupAngle = value;
}
