package flixel.perspective;

import flixel.system.FlxAssets.FlxShader;

class PerspectiveShader extends FlxShader
{
	@:glVertexHeader('
		#pragma header

		uniform vec2 groupAngle;
		uniform vec2 groupOffset;
		uniform bool groupedAngle;

		uniform float angleX;
		uniform float angleY;
		uniform float zCoord;
		uniform float fov;
		uniform float zn;
		uniform mat4 rotation;
		uniform mat4 groupRotation;

		uniform vec3 centerOffset; // important for centering the origin!!
		varying vec2 vTexCoord;
		varying float vDepth;

		uniform bool invertY;
	')
	@:glVertexBody('
		#pragma body
		mat4 projection = mat4(
		  zn, 0.0, 0.0, 0.0,
		  0.0, zn, 0.0, 0.0,
		  0.0, 0.0, 1.0, 0.0,
		  0.0, 0.0, 0.0, 1.0
		);

		vec4 normalizedOffset = openfl_Matrix * vec4(centerOffset, 0.0);
		vec4 pos = openfl_Position;
		pos.xy += centerOffset.xy;
		gl_Position = openfl_Matrix * pos;

		mat4 translateZ = mat4(
		  1.0, 0.0, 0.0, 0.0,
		  0.0, 1.0, 0.0, 0.0,
		  0.0, 0.0, 1.0, 0.0,
		  0.0, 0.0, -zCoord, 1.0
		);
		mat4 translateNegZ = mat4(
		  1.0, 0.0, 0.0, 0.0,
		  0.0, 1.0, 0.0, 0.0,
		  0.0, 0.0, 1.0, 0.0,
		  0.0, 0.0, zCoord, 1.0
		); // thanks to checkmate50 on discord for helping me on this!!

		gl_Position.z = zCoord + centerOffset.z;
		gl_Position = projection * (translateNegZ * (rotation * (translateZ * gl_Position)));
		gl_Position.z -= centerOffset.z;
		gl_Position.w = gl_Position.z;
		gl_Position.xy -= normalizedOffset.xy * gl_Position.w;

		if (groupedAngle) {
			vec4 normalizedGrpOffset = openfl_Matrix * vec4(groupOffset, 0.0, 0.0);
			gl_Position.xy += normalizedGrpOffset.xy;
			gl_Position = translateNegZ * (groupRotation * (translateZ * gl_Position));
			gl_Position.w = gl_Position.z;
			gl_Position.xy -= normalizedGrpOffset.xy * gl_Position.w;
		}

		vTexCoord = openfl_TextureCoordv;
		vDepth = gl_Position.w;
	')
	@:glVertexSource('
		#pragma header

		void main() {
			#pragma body
		}
	')
	@:glFragmentHeader('
		#pragma header

		varying vec2 vTexCoord;
		varying float vDepth;

		uniform vec3 depthColor;
		uniform bool useDepthColor;
	')
	@:glFragmentBody('
		#pragma body
		gl_FragColor = flixel_texture2D(bitmap, vTexCoord);
		if (useDepthColor)
			gl_FragColor.rgb = mix(gl_FragColor.rgb, gl_FragColor.rgb * depthColor, vDepth - 1.0);
	')
	@:glFragmentSource('
		#pragma header

		void main() {
			#pragma body
		}
	')
	public function new()
	{
		super();
		data.zCoord.value = [1];
		data.fov.value = [Math.PI / 2];
		data.zn.value = [1.0];
		data.angleY.value = [0];
		data.angleX.value = [0];
		data.groupAngle.value = [0, 0];
		data.centerOffset.value = [0, 0, 0];
		data.groupOffset.value = [0, 0];
		data.depthColor.value = [0, 0, 0];
		data.useDepthColor.value = [false];
		data.groupedAngle.value = [false];
		data.invertY.value = [false];
		data.rotation.value = [1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0];
		data.groupRotation.value = [1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0];
	}
	
	/**
	 * Computes the rotation matrix equivalent to the old per-vertex `rotate3D(x, y)`
	 * in column-major order and writes it into `out`.
	 */
	public static function computeRotation(out:Array<Float>, angleX:Float, angleY:Float, invertY:Bool):Array<Float>
	{
		final yShift = invertY ? -1.0 : 1.0;
		final cx = Math.cos(angleX);
		final sx = Math.sin(angleX);
		final cxShift = Math.cos(angleX * yShift);
		final sxShift = Math.sin(angleX * yShift);
		final cy = Math.cos(angleY);
		final sy = Math.sin(angleY);
		out[0] = cy; out[1] = sx * sy; out[2] = cx * sy; out[3] = 0.0;
		out[4] = 0.0; out[5] = cxShift; out[6] = -sxShift; out[7] = 0.0;
		out[8] = -sy; out[9] = sx * cy; out[10] = cx * cy; out[11] = 0.0;
		out[12] = 0.0; out[13] = 0.0; out[14] = 0.0; out[15] = 1.0;
		return out;
	}
}

