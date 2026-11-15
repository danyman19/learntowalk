shader_type canvas_item;

uniform sampler2D tex1;
uniform sampler2D tex2;

void fragment() {
    vec4 c1 = texture(tex1, UV);
    vec4 c2 = texture(tex2, UV);

    float total_alpha = c1.a + c2.a;

    // Avoid division by zero
    if (total_alpha < 0.0001) {
        COLOR = vec4(0.0);
        return;
    }

    vec3 mean_rgb = (c1.rgb * c1.a + c2.rgb * c2.a) / total_alpha;
    float mean_alpha = total_alpha * 0.5; // or choose another rule

    COLOR = vec4(mean_rgb, mean_alpha);
}