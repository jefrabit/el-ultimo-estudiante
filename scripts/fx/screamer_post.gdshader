shader_type canvas_item;
// Postproceso del screamer (T1, S3): contraste alto, aberración cromática, grano, tinte rojo, viñeta negra y
// distorsión de ojo de pez. Los parámetros los mueve scripts/fx/screamer.gd cada cuadro.
uniform float zoom = 1.25;      // 1.25 -> 1.0 al entrar: acercamiento rápido
uniform float shake = 0.0;      // sacudida en UV (0 con reducir parpadeos)
uniform float flicker = 0.0;    // oscurecimiento de destello (0 con reducir parpadeos)
uniform float aberration = 0.012;
uniform float grain = 0.18;
uniform float seed_t = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233)) + seed_t) * 43758.5453);
}

void fragment() {
	vec2 uv = UV - 0.5;
	uv /= zoom;
	uv += shake * 0.04 * vec2(sin(seed_t * 91.0), cos(seed_t * 67.0));
	uv *= 1.0 + 0.45 * dot(uv, uv); // ojo de pez: la cara se acerca al espectador
	uv += 0.5;
	vec3 c;
	c.r = texture(TEXTURE, uv + vec2(aberration, 0.0)).r;
	c.g = texture(TEXTURE, uv).g;
	c.b = texture(TEXTURE, uv - vec2(aberration, 0.0)).b;
	c = (c - 0.5) * 1.8 + 0.5;                      // contraste duro
	float l = dot(c, vec3(0.3, 0.59, 0.11));
	c = mix(vec3(l), c, 0.35);                      // desaturado
	c *= vec3(1.3, 0.5, 0.5);                       // tinte rojo
	c += (hash(UV * 900.0) - 0.5) * grain;          // grano
	float v = smoothstep(0.85, 0.2, length(UV - 0.5) * 1.4);
	c *= v;                                         // viñeta negra
	c *= 1.0 - flicker;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
