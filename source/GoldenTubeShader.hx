// Dependencies: flixel.graphics.tile.FlxGraphicsShader (must be provided or ported).
// The uniform fields (speed, iTime, horizSize, verticalAmount, verticalSpeed,
package;

import flixel.graphics.tile.FlxGraphicsShader;

class GoldenTubeShader extends FlxGraphicsShader {
	public var speed:Dynamic = null;
	public var iTime:Dynamic = null;
	public var horizSize:Dynamic = null;
	public var verticalAmount:Dynamic = null;
	public var verticalSpeed:Dynamic = null;
	public var verticalOffset:Dynamic = null;

	public function new() {
		super();
		if (this.__glFragmentSource == null) {
			this.__glFragmentSource = "\n    varying float openfl_Alphav;\n\t\tvarying vec4 openfl_ColorMultiplierv;\n\t\tvarying vec4 openfl_ColorOffsetv;\n\t\tvarying vec2 openfl_TextureCoordv;\n\n\t\tuniform bool openfl_HasColorTransform;\n\t\tuniform vec2 openfl_TextureSize;\n\t\tuniform sampler2D bitmap;\n\n\t\tuniform bool hasTransform;\n\t\tuniform bool hasColorTransform;\n\n\t\tvec4 flixel_texture2D(sampler2D bitmap, vec2 coord)\n\t\t{\n\t\t\tvec4 color = texture2D(bitmap, coord);\n\t\t\tif (!hasTransform)\n\t\t\t{\n\t\t\t\treturn color;\n\t\t\t}\n\n\t\t\tif (color.a == 0.0)\n\t\t\t{\n\t\t\t\treturn vec4(0.0, 0.0, 0.0, 0.0);\n\t\t\t}\n\n\t\t\tif (!hasColorTransform)\n\t\t\t{\n\t\t\t\treturn color * openfl_Alphav;\n\t\t\t}\n\n\t\t\tcolor = vec4(color.rgb / color.a, color.a);\n\n\t\t\tmat4 colorMultiplier = mat4(0);\n\t\t\tcolorMultiplier[0][0] = openfl_ColorMultiplierv.x;\n\t\t\tcolorMultiplier[1][1] = openfl_ColorMultiplierv.y;\n\t\t\tcolorMultiplier[2][2] = openfl_ColorMultiplierv.z;\n\t\t\tcolorMultiplier[3][3] = openfl_ColorMultiplierv.w;\n\n\t\t\tcolor = clamp(openfl_ColorOffsetv + (color * colorMultiplier), 0.0, 1.0);\n\n\t\t\tif (color.a > 0.0)\n\t\t\t{\n\t\t\t\treturn vec4(color.rgb * color.a * openfl_Alphav, color.a * openfl_Alphav);\n\t\t\t}\n\t\t\treturn vec4(0.0, 0.0, 0.0, 0.0);\n\t\t}\n\t\n\n    \n\n    float depth = 5.0;\n    uniform float speed;\n    uniform float iTime;\n    uniform float horizSize;\n    uniform float verticalAmount;\n    uniform float verticalSpeed;\n    uniform float verticalOffset;\n\n    void main()\n    {\n        vec2 uv = openfl_TextureCoordv;\n\n        float dx = distance(uv.x, .5) * 1.5;\n        float dy = distance(uv.y, .5);\n        \n        float offset = (dx*.2) * dy;\n        \n        float dir = 0.;\n        if (uv.y <= .5) \n            dir = 1.0;\n        else\n            dir = -1.;\n            \n        uv.y += sin(iTime * verticalSpeed * 10.) * verticalAmount;\n        uv.y += verticalOffset;\n        uv.y = mod(uv.y, 1.);\n        \n        vec2 coords = vec2(uv.x, uv.y + dx*(offset*depth*dir));\n        \n        float xuv = mod((coords.x * horizSize) - iTime * speed, 1.);\n        \n        gl_FragColor = texture2D(bitmap, vec2(xuv, coords.y));\n    }";
		}
		if (this.__glVertexSource == null) {
			this.__glVertexSource = "\n\t\tattribute float openfl_Alpha;\n\t\tattribute vec4 openfl_ColorMultiplier;\n\t\tattribute vec4 openfl_ColorOffset;\n\t\tattribute vec4 openfl_Position;\n\t\tattribute vec2 openfl_TextureCoord;\n\n\t\tvarying float openfl_Alphav;\n\t\tvarying vec4 openfl_ColorMultiplierv;\n\t\tvarying vec4 openfl_ColorOffsetv;\n\t\tvarying vec2 openfl_TextureCoordv;\n\n\t\tuniform mat4 openfl_Matrix;\n\t\tuniform bool openfl_HasColorTransform;\n\t\tuniform vec2 openfl_TextureSize;\n\n\t\t\n\t\tattribute float alpha;\n\t\tattribute vec4 colorMultiplier;\n\t\tattribute vec4 colorOffset;\n\t\tuniform bool hasColorTransform;\n\t\t\n\t\tvoid main(void)\n\t\t{\n\t\t\topenfl_Alphav = openfl_Alpha;\n\t\topenfl_TextureCoordv = openfl_TextureCoord;\n\n\t\tif (openfl_HasColorTransform) {\n\n\t\t\topenfl_ColorMultiplierv = openfl_ColorMultiplier;\n\t\t\topenfl_ColorOffsetv = openfl_ColorOffset / 255.0;\n\n\t\t}\n\n\t\tgl_Position = openfl_Matrix * openfl_Position;\n\n\t\t\t\n\t\t\topenfl_Alphav = openfl_Alpha * alpha;\n\t\t\t\n\t\t\tif (hasColorTransform)\n\t\t\t{\n\t\t\t\topenfl_ColorOffsetv = colorOffset / 255.0;\n\t\t\t\topenfl_ColorMultiplierv = colorMultiplier;\n\t\t\t}\n\t\t}";
		}
		this.__isGenerated = true;
		this.__initGL();
		if (this.speed != null) this.speed.value = [0.075];
		if (this.iTime != null) this.iTime.value = [0];
		if (this.horizSize != null) this.horizSize.value = [0.75];
		if (this.verticalAmount != null) this.verticalAmount.value = [0];
		if (this.verticalSpeed != null) this.verticalSpeed.value = [0];
		if (this.verticalOffset != null) this.verticalOffset.value = [0];
	}
}
