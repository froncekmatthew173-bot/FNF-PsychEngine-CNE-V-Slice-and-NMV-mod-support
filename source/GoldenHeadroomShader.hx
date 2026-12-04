package;

import flixel.graphics.tile.FlxGraphicsShader;

@:glFragmentSource("
    varying float openfl_Alphav;
		varying vec4 openfl_ColorMultiplierv;
		varying vec4 openfl_ColorOffsetv;
		varying vec2 openfl_TextureCoordv;

		uniform bool openfl_HasColorTransform;
		uniform vec2 openfl_TextureSize;
		uniform sampler2D bitmap;

		uniform bool hasTransform;
		uniform bool hasColorTransform;

		vec4 flixel_texture2D(sampler2D bitmap, vec2 coord)
		{
			vec4 color = texture2D(bitmap, coord);
			if (!hasTransform)
			{
				return color;
			}

			if (color.a == 0.0)
			{
				return vec4(0.0, 0.0, 0.0, 0.0);
			}

			if (!hasColorTransform)
			{
				return color * openfl_Alphav;
			}

			color = vec4(color.rgb / color.a, color.a);

			mat4 colorMultiplier = mat4(0);
			colorMultiplier[0][0] = openfl_ColorMultiplierv.x;
			colorMultiplier[1][1] = openfl_ColorMultiplierv.y;
			colorMultiplier[2][2] = openfl_ColorMultiplierv.z;
			colorMultiplier[3][3] = openfl_ColorMultiplierv.w;

			color = clamp(openfl_ColorOffsetv + (color * colorMultiplier), 0.0, 1.0);

			if (color.a > 0.0)
			{
				return vec4(color.rgb * color.a * openfl_Alphav, color.a * openfl_Alphav);
			}
			return vec4(0.0, 0.0, 0.0, 0.0);
		}
	


    float PI     = 3.141592653589793;
    float halfpi = 1.570796326794897;

    uniform float roll;
    uniform float pitch;
    uniform float fake_pitch;
    uniform float zoom;
    uniform float colorR;
    uniform float colorG;
    uniform float colorB;
    uniform float colourMult;

    vec2 localise_vector( in vec2 vec, in float theta )
    {
        return vec2(
            (vec.x * cos(theta)) + (vec.y * sin(theta)), 
            (vec.x * sin(theta)) + (vec.y * cos(theta))
        );
    }

    float lines( in vec2 uv, in float bruh )
    {
        float angle_uv = 0.0;
        uv -= vec2(0.5, 0.5);
        
        float lines = 0.0;
        lines = sin((uv.y - 0.01) * 160.0) + bruh;
        lines = min(1.0, max(lines * 1.5, 0.0));
        
        return lines;
    }

    void main()
    {
        vec2 uv_unrotated = openfl_TextureCoordv;
        uv_unrotated.x -= 0.5;
        uv_unrotated.y -= 0.5;
        uv_unrotated *= zoom;
        vec2 uv = vec2(
            (uv_unrotated.x * cos(roll)) - (uv_unrotated.y * sin(roll)),
            (uv_unrotated.x * sin(roll)) + (uv_unrotated.y * cos(roll))
        );
        float localtheta = atan(0.5 * PI * uv.x);
        float theta_offset = pitch;
        float theta = localtheta + theta_offset;
        theta = mod(theta, PI * 2.0);
        
        float r = sqrt((tan(theta) * tan(theta)) + 1.0);
        r = min(r, sqrt((tan(theta + halfpi) * tan(theta + halfpi)) + 1.0));
        
        float x = r * cos(localtheta);
        vec2 space_uv = vec2(0.0, 0.0);
        
        float persp_mult = 0.5;
        float x_persp = persp_mult/x;
        if (abs(uv.y + fake_pitch) < x_persp) {
            float percentage = (uv.y + fake_pitch + x_persp) / (2.0 * x_persp);
            space_uv.x = theta / (2.0 * PI);
            space_uv.x = (fract((space_uv.x * 4.0) + 0.5));
            space_uv.y = percentage * 0.995;
        } else {
            float floor_distance = tan(halfpi - atan(abs(uv.y + fake_pitch)));
            vec2 floor_position_local = vec2(floor_distance * tan(localtheta), floor_distance);
            vec2 floor_position_global = localise_vector(floor_position_local, theta_offset);
            space_uv.y = ((floor_position_global * 0.15 / persp_mult) + 0.5).x;
            space_uv.x = ((floor_position_global * 0.15 / persp_mult) + 0.5).y;
        }
        gl_FragColor.a = openfl_Alphav;
        gl_FragColor.rgb = (lines(space_uv, -0.8) * vec3(colorR, colorG, colorB)) + (lines(space_uv, -0.965) * vec3(colorR * colourMult, colorG * colourMult, colorB * colourMult));
    }
    ")
@:glVertexSource("
		attribute float openfl_Alpha;
		attribute vec4 openfl_ColorMultiplier;
		attribute vec4 openfl_ColorOffset;
		attribute vec4 openfl_Position;
		attribute vec2 openfl_TextureCoord;

		varying float openfl_Alphav;
		varying vec4 openfl_ColorMultiplierv;
		varying vec4 openfl_ColorOffsetv;
		varying vec2 openfl_TextureCoordv;

		uniform mat4 openfl_Matrix;
		uniform bool openfl_HasColorTransform;
		uniform vec2 openfl_TextureSize;

		
		attribute float alpha;
		attribute vec4 colorMultiplier;
		attribute vec4 colorOffset;
		uniform bool hasColorTransform;
		
		void main(void)
		{
			openfl_Alphav = openfl_Alpha;
		openfl_TextureCoordv = openfl_TextureCoord;

		if (openfl_HasColorTransform) {

			openfl_ColorMultiplierv = openfl_ColorMultiplier;
			openfl_ColorOffsetv = openfl_ColorOffset / 255.0;

		}

		gl_Position = openfl_Matrix * openfl_Position;

			
			openfl_Alphav = openfl_Alpha * alpha;
			
			if (hasColorTransform)
			{
				openfl_ColorOffsetv = colorOffset / 255.0;
				openfl_ColorMultiplierv = colorMultiplier;
			}
		}")
class GoldenHeadroomShader extends FlxGraphicsShader {
	public var roll:Dynamic;
	public var pitch:Dynamic;
	public var fake_pitch:Dynamic;
	public var zoom:Dynamic;
	public var colorR:Dynamic;
	public var colorG:Dynamic;
	public var colorB:Dynamic;
	public var colourMult:Dynamic;

	public function new() {
		super();
		roll.value = [0];
		pitch.value = [0.32];
		fake_pitch.value = [0];
		zoom.value = [1.2];
		colorR.value = [0];
		colorG.value = [0.9411764705882353];
		colorB.value = [0];
		colourMult.value = [10];
		__isGenerated = true;
		__initGL();
	}
}
