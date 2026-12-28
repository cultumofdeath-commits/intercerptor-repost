
import("stdfaust.lib");

// INTERCEPTOR DUST

// GENERAL
power = checkbox("POWER");
input = hslider("INPUT", 1, 0, 2, 0.01);
output = hslider("OUTPUT", 1, 0, 2, 0.01);

// DISTORTION
dist_on = checkbox("DISTORTION");
dist_drive = hslider("DIST DRIVE", 3, 1, 10, 0.1);

// FUZZ
fuzz_on = checkbox("FUZZ");
fuzz_drive = hslider("FUZZ DRIVE", 5, 1, 20, 0.1);

// DELAY
delay_on = checkbox("DELAY");
delay_mix = hslider("DELAY MIX", 0.2, 0, 1, 0.01);

// EQUALIZER
bass = hslider("BASS", 0, -12, 12, 0.1);
mid = hslider("MID", 0, -12, 12, 0.1);
treble = hslider("TREBLE", 0, -12, 12, 0.1);

// PROCESSING
dist(x) = x * (1-dist_on)
    + ma.tanh(x*dist_drive) * dist_on;

fuzz(x) = x * (1-fuzz_on)
    + ma.tanh(x*fuzz_drive) * fuzz_on;

echo(x) = x * (1-delay_on*delay_mix)
    + de.delay(48000,12000,x) * delay_on*delay_mix;

eq(x) = fi.lowpass(2, 200, x) * ba.db2linear(bass)
    + fi.highpass(2, 5000, x) * ba.db2linear(treble)
    + fi.lowpass(2, 5000, fi.highpass(2, 200, x))
    * ba.db2linear(mid);

// MAIN
process = *(input)
    : dist
    : fuzz
    : echo
    : eq
    : *(output*power);
