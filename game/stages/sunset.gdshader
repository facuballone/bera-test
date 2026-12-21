shader_type canvas_item;
uniform bool lift=false;
void fragment(){
	vec3 c=texture(TEXTURE,UV).rgb;
	float lum=dot(c,vec3(.2126,.7152,.0722));
	float shade=smoothstep(.27,.64,UV.y)*(1.-smoothstep(.77,.94,UV.y));
	c=mix(c,vec3(lum),.13+.13*shade);
	c=mix(c,vec3(.19,.205,.29),.055+.14*shade);
	c*=1.-.28*smoothstep(.36,.73,distance(UV,vec2(.5,.52)));
	if(lift) c=mix(c,vec3(.74,.79,.88),.26);
	COLOR=vec4(c,1.);
}