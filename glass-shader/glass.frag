#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;        // whole item: the pane plus room for the shadow
    vec2 pane;        // the glass itself
    vec4 radii;       // top-left, top-right, bottom-right, bottom-left
    vec4 tint;
    vec2 mouse;       // in pane pixels
    float power;      // 2 = circular corners, higher = squircle
    float hover;      // 0..1
    float press;      // 0..1
    float backed;     // 1 when the wallpaper is available behind the pane
};
layout(binding = 1) uniform sampler2D source;

float shape(vec2 p) {
    float r = p.x < 0.0 ? (p.y < 0.0 ? radii.x : radii.w) : (p.y < 0.0 ? radii.y : radii.z);
    vec2 q = abs(p) - pane * 0.5 + r;
    vec2 c = max(q, 0.0);
    float len = pow(pow(c.x, power) + pow(c.y, power), 1.0 / power);
    return len + min(max(q.x, q.y), 0.0) - r;
}

// soft, low-radius blur over a small spiral
vec3 frost(vec2 uv) {
    vec3 sum = vec3(0.0);
    float total = 0.0;
    for (int i = 0; i < 16; i++) {
        float f = (float(i) + 0.5) / 16.0;
        float a = float(i) * 2.39996;
        float w = 1.0 - 0.5 * f;
        sum += texture(source, uv + vec2(cos(a), sin(a)) * sqrt(f) * 1.6 / size).rgb * w;
        total += w;
    }
    return sum / total;
}

void main() {
    vec2 p = qt_TexCoord0 * size - size * 0.5;
    float d = shape(p);
    float inside = clamp(0.5 - d, 0.0, 1.0);

    float shadow = 0.28 * (1.0 - smoothstep(-16.0, 20.0, shape(p - vec2(0.0, 12.0))));
    vec4 outer = vec4(0.0, 0.0, 0.0, shadow);
    if (inside <= 0.0) { fragColor = outer * qt_Opacity; return; }

    vec2 n = normalize(vec2(shape(p + vec2(1.0, 0.0)) - shape(p - vec2(1.0, 0.0)),
                            shape(p + vec2(0.0, 1.0)) - shape(p - vec2(0.0, 1.0))) + 1e-6);

    // lens: the outer 15% bends what is behind, splitting colour slightly at the rim
    float zone = clamp(min(pane.x, pane.y) * 0.15, 12.0, 36.0);
    float t = clamp(1.0 + d / zone, 0.0, 1.0);
    vec2 bend = -n * t * t * zone * 0.6 / size;

    vec3 col;
    float alpha = 1.0;
    if (backed > 0.5) {
        vec2 uv = qt_TexCoord0 + bend;
        col = frost(uv);
        if (t > 0.01) {
            col.r = mix(col.r, frost(qt_TexCoord0 + bend * 1.08).r, t);
            col.b = mix(col.b, frost(qt_TexCoord0 + bend * 0.92).b, t);
        }
        float lum = dot(col, vec3(0.2126, 0.7152, 0.0722));
        col = mix(vec3(lum), col, 1.55);                     // saturation
        col = (col - 0.5) * 1.06 + 0.52;                     // contrast and brightness
        col = mix(clamp(col, 0.0, 1.0), tint.rgb, tint.a);
    } else {
        col = tint.rgb;
        alpha = max(tint.a, 0.55);
    }

    // glow that spreads from the cursor, inside the glass
    vec2 m = mouse - pane * 0.5;
    float reach = max(pane.x, pane.y) * (0.45 + 0.35 * press);
    float bloom = exp(-dot(p - m, p - m) / (reach * reach * 0.5));
    float light = bloom * (0.16 * hover + 0.18 * press);

    // rim: bright top-left lip, soft inner ring, dark bottom-right edge
    float facing = dot(n, normalize(vec2(-1.0, -1.0)));
    float lip = smoothstep(-2.0, -0.6, d);
    light += lip * (0.10 + 0.55 * pow(max(facing, 0.0), 1.5) + 0.22 * pow(max(-facing, 0.0), 3.0)) * (1.0 + 0.6 * hover);
    light += exp(d / 7.0) * (0.11 + 0.07 * hover);
    float dark = smoothstep(-4.0, -0.8, d) * (1.0 - lip * 0.6) * max(-facing, 0.0) * 0.35;

    col = col * (1.0 - dark);
    col += (1.0 - col) * clamp(light, 0.0, 1.0);
    alpha = clamp(alpha + light, 0.0, 1.0);

    vec4 glass = vec4(col * alpha, alpha);
    fragColor = (glass * inside + outer * (1.0 - inside)) * qt_Opacity;
}
