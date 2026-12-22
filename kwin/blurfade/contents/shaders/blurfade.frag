#version 140

// Weichzeichner fuer die Fenstertextur. blurAmount 0 = scharf, 1 = maximal unscharf.
// 13 Abtastpunkte (Mitte + zwei Ringe zu je 6), nutzt die lineare Filterung der Textur.
uniform sampler2D sampler;
uniform vec4 modulation;
uniform float blurAmount;
in vec2 texcoord0;
out vec4 fragColor;

const float MAX_RADIUS = 14.0; // Pixel

void main(void)
{
    if (blurAmount < 0.01) {
        fragColor = texture(sampler, texcoord0) * modulation;
        return;
    }
    vec2 r = blurAmount * MAX_RADIUS / vec2(textureSize(sampler, 0));
    vec4 sum = texture(sampler, texcoord0) * 0.2;
    for (int i = 0; i < 6; i++) {
        float a = float(i) * 1.0472;
        vec2 d = vec2(cos(a), sin(a));
        sum += texture(sampler, texcoord0 + d * r * 0.5) * 0.08;
        sum += texture(sampler, texcoord0 + (d.yx * vec2(1.0, -1.0) * 0.5 + d) * r) * 0.0533;
    }
    fragColor = (sum / 1.0) * modulation;
}
