// Gemeinsamer Teil von figur.gdshader und figur_feld.gdshader.

instance uniform float flash = 0.0;
instance uniform float power = 0.0;

varying vec3 tint;

void vertex() {
	tint = mix(COLOR.rgb / 12.92, pow((COLOR.rgb + vec3(0.055)) / 1.055, vec3(2.4)), step(vec3(0.04045), COLOR.rgb));
}

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
	ALBEDO = tint;
	ROUGHNESS = mix(0.82, 0.22, UV.y);
	SPECULAR = 0.35;
	float pulse = 1.0 + 0.22 * sin(TIME * 3.2);
	// Etwas Eigenfarbe, damit die Figur auch im Porträt ohne Umgebungslicht satt bleibt.
	EMISSION = tint * (0.07 + UV.x * 1.5 * pulse)
			+ vec3(1.0, 0.74, 0.46) * rim * 0.16
			+ tint * rim * power * 1.6
			+ vec3(flash * 0.85);
#ifdef FELD
	// Auf dem Spielfeld zusätzlich ein kräftigerer, heller Saum und etwas mehr Eigenfarbe.
	EMISSION += vec3(1.0, 0.92, 0.72) * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0) * 0.32
			+ tint * 0.08;
#endif
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float wrap = clamp((ndl + 0.4) / 1.4, 0.0, 1.0);
	DIFFUSE_LIGHT += wrap * wrap * 1.15 * ATTENUATION * LIGHT_COLOR / PI;
	vec3 h = normalize(VIEW + LIGHT);
	float spec = pow(clamp(dot(NORMAL, h), 0.0, 1.0), mix(8.0, 90.0, 1.0 - ROUGHNESS));
	SPECULAR_LIGHT += spec * (1.0 - ROUGHNESS) * 0.35 * ATTENUATION * LIGHT_COLOR;
}
