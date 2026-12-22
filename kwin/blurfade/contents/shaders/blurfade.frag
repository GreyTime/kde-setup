#version 140

// Weichzeichner fuer die Fenstertextur. blurAmount 0 = scharf, 1 = maximal unscharf.
uniform sampler2D sampler;
uniform vec4 modulation;
uniform float blurAmount;
in vec2 texcoord0;
out vec4 fragColor;

const float MAX_RADIUS = 18.0; // Pixel

void main(void)
{
    vec2 texel = 1.0 / vec2(textureSize(sampler, 0));
    float r = blurAmount * MAX_RADIUS;
    vec4 sum = vec4(0.0);
    float total = 0.0;
    // 7x7-Raster mit Gauss-Gewichten, Schrittweite waechst mit dem Radius
    for (int x = -3; x <= 3; x++) {
        for (int y = -3; y <= 3; y++) {
            vec2 o = vec2(float(x), float(y)) / 3.0;
            float w = exp(-dot(o, o) * 2.0);
            sum += texture(sampler, texcoord0 + o * r * texel) * w;
            total += w;
        }
    }
    fragColor = (sum / total) * modulation;
}
