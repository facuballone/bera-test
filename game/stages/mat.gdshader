shader_type canvas_item;
uniform bool bright = false;
void fragment(){
	vec2 uv=(UV-.5)*1.333333+.5;
	float band=exp(-pow(abs(uv.y-0.52)*3.1,2.0));
	float center=max(0.18,1.0-0.63*pow(abs(uv.x-0.5)*2.,2.));
	vec3 wall=mix(vec3(.045,.078,.142),vec3(.37,.505,.588),band*center);
	vec3 floor_col=mix(vec3(.075,.092,.15),vec3(.32,.40,.49),center*(1.-smoothstep(.68,1.,uv.y)));
	vec3 c=uv.y<.6685?wall:floor_col;
	float n=fract(sin(dot(floor(uv*vec2(1920.,1080.)),vec2(12.9898,78.233)))*43758.5453);
	COLOR=vec4(c+(n-.5)*.026+(bright?.21:0.),1.);
}
