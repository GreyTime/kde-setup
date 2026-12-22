#version 140

// Weichzeichner fuer die Fenstertextur. blurAmount 0 = scharf, 1 = maximal unscharf.
// 19 Abtastpunkte (Mitte + Ringe zu 6 und 12), nutzt die lineare Filterung der Textur.
uniform sampler2D sampler;
uniform vec4 modulation;
uniform float blurAmount;
in vec2 texcoord0;
out vec4 fragColor;

const float MAX_RADIUS = 36.0; // Pixel

void main(void)
{
    if (blurAmount < 0.01) {
        fragColor = texture(sampler, texcoord0) * modulation;
        return;
    }
    vec2 r = blurAmount * MAX_RADIUS / vec2(textureSize(sampler, 0));
    vec4 sum = texture(sampler, texcoord0);
    float total = 1.0;
    for (int i = 0; i < 6; i++) {
        float a = float(i) * 1.0472 + 0.5236;
        sum += texture(sampler, texcoord0 + vec2(cos(a), sin(a)) * r * 0.45) * 0.8;
        total += 0.8;
    }
    for (int i = 0; i < 12; i++) {
        float a = float(i) * 0.5236;
        sum += texture(sampler, texcoord0 + vec2(cos(a), sin(a)) * r) * 0.45;
        total += 0.45;
    }
    fragColor = (sum / total) * modulation;
}
