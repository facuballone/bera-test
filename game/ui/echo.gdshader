shader_type canvas_item;
render_mode unshaded;
uniform float phase;
uniform float opacity;

void fragment() {
	vec4 source = texture(TEXTURE, UV);
	vec2 texel = TEXTURE_PIXEL_SIZE * 3.0;
	float inner = min(texture(TEXTURE, UV + vec2(texel.x,0.0)).a,
	                   texture(TEXTURE, UV - vec2(texel.x,0.0)).a);
	inner = min(inner, min(texture(TEXTURE, UV + vec2(0.0,texel.y)).a,
	                       texture(TEXTURE, UV - vec2(0.0,texel.y)).a));
	float band = fract(UV.y * 67.0 - phase * 4.0);
	float luma = dot(source.rgb, vec3(0.3,0.59,0.11));
	vec3 red = mix(vec3(0.75,0.0,0.115),vec3(1.0,0.36,0.26),min(1.0,luma*2.5));
	red += 0.3 * step(0.76,band);
	vec3 rgb = mix(vec3(1.0,0.87,0.69),red,inner);
	COLOR = vec4(rgb, opacity * source.a * (0.48 + phase * 0.43) * (1.0-0.33*inner));
}
