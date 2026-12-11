// The trailer's score, made from the cut's own cue list (tools/steam/trailer.ps1 compiles this with Add-Type).
// A dread bed (sub drone, a dissonant pad, wind) under rats skittering and a heartbeat, both quickening with the
// intensity curve; impacts, stings and ticks on cuts; a riser into a dead silence; a bell and a boom on the title.
using System;
using System.Collections.Generic;
using System.IO;

public static class TrailerScore
{
    const int Rate = 48000;

    public static void Render(string path, double total, double[] cueTimes, string[] cueKinds,
        double[] keyTimes, double[] keyValues, double riserFrom, double riserTo, int seed)
    {
        int n = (int)Math.Ceiling(total * Rate);
        var dryL = new double[n]; var dryR = new double[n];
        var sendL = new double[n]; var sendR = new double[n];
        var rng = new Random(seed);
        double dropAt = -1, titleAt = -1;
        for (int i = 0; i < cueKinds.Length; i++)
        {
            if (cueKinds[i] == "drop") dropAt = cueTimes[i];
            if (cueKinds[i] == "title") titleAt = cueTimes[i];
        }

        // Heartbeat times, quickening with the intensity until the drop.
        var beats = new List<double>();
        double end = dropAt > 0 ? dropAt : total;
        for (double t = 0.4; t < end - 0.2;)
        {
            beats.Add(t);
            double bpm = 46 + 92 * Curve(keyTimes, keyValues, t);
            t += 60.0 / bpm;
        }

        // The bed, sample by sample.
        double svfLow = 0, svfBand = 0, rLow = 0, rBand = 0;
        double[] pad = { 146.83, 155.56, 207.65, 220.66, 311.13 };
        double[] padPhase = new double[pad.Length];
        double clickLeft = 0, clickAmp = 0, clickPan = 0.5, clickHp = 0, clickPrev = 0;
        for (int s = 0; s < n; s++)
        {
            double t = (double)s / Rate;
            double I = Curve(keyTimes, keyValues, t);
            double bed = 1.0;
            if (dropAt >= 0 && t >= dropAt) bed = Math.Max(0.0, 1.0 - (t - dropAt) / 0.025);
            if (titleAt >= 0 && t >= titleAt) bed = 0.0;
            double tail = (titleAt >= 0 && t >= titleAt) ? 0.35 * Math.Min(1.0, (t - titleAt) / 0.8) * Math.Max(0.0, 1.0 - (t - titleAt) / (total - titleAt)) : 0.0;

            // Sub drone with a slow beat between two near unisons.
            double drone = 0.15 * Math.Sin(2 * Math.PI * 36.71 * t) + 0.11 * Math.Sin(2 * Math.PI * 55.0 * t) + 0.09 * Math.Sin(2 * Math.PI * 55.37 * t);
            drone *= (0.35 + 0.65 * I) * bed + tail;
            dryL[s] += drone; dryR[s] += drone;

            // Dissonant pad: a cluster with a tritone, slow vibrato and swells.
            for (int v = 0; v < pad.Length; v++)
            {
                double vib = 1.0 + 0.0035 * Math.Sin(2 * Math.PI * (0.17 + 0.05 * v) * t + v);
                padPhase[v] += 2 * Math.PI * pad[v] * vib / Rate;
                double swell = 0.55 + 0.45 * Math.Sin(2 * Math.PI * (0.06 + 0.013 * v) * t + 1.7 * v);
                double voice = (Math.Sin(padPhase[v]) + 0.28 * Math.Sin(2 * padPhase[v]) + 0.12 * Math.Sin(3 * padPhase[v])) * swell;
                double amp = 0.03 * (0.15 + 0.85 * I) * bed;
                double pan = (v % 2 == 0) ? 0.3 : 0.7;
                dryL[s] += voice * amp * (1 - pan); dryR[s] += voice * amp * pan;
                sendL[s] += voice * amp * (1 - pan) * 1.4; sendR[s] += voice * amp * pan * 1.4;
            }

            // A thin ringing in the quiet (small speakers drop the sub): two close tones beating, gone as the dread grows.
            double quiet = (1.0 - I) * (1.0 - I) * bed;
            double ring = 0.018 * quiet * (0.6 + 0.4 * Math.Sin(2 * Math.PI * 0.21 * t));
            dryL[s] += ring * Math.Sin(2 * Math.PI * 1318.5 * t); dryR[s] += ring * Math.Sin(2 * Math.PI * 1324.9 * t);
            sendL[s] += ring * 0.8 * Math.Sin(2 * Math.PI * 1318.5 * t); sendR[s] += ring * 0.8 * Math.Sin(2 * Math.PI * 1324.9 * t);

            // Wind: noise through a drifting band-pass, one per side.
            double fc = 420 + 260 * Math.Sin(2 * Math.PI * 0.09 * t);
            double f = 2 * Math.Sin(Math.PI * fc / Rate);
            double noise = rng.NextDouble() * 2 - 1;
            double high = noise - svfLow - 0.35 * svfBand; svfBand += f * high; svfLow += f * svfBand;
            double noise2 = rng.NextDouble() * 2 - 1;
            double high2 = noise2 - rLow - 0.35 * rBand; rBand += f * 1.07 * high2; rLow += f * 1.07 * rBand;
            double wind = 0.012 * (0.4 + 0.6 * I) * bed;
            dryL[s] += svfBand * wind; dryR[s] += rBand * wind;

            // Rats: clicks and scratches, sparse at first, a carpet when the Colony is huge.
            double rate = 1.5 + 190 * I * I;
            if (clickLeft <= 0 && rng.NextDouble() < rate / Rate)
            {
                clickLeft = Rate * (0.002 + 0.012 * rng.NextDouble());
                clickAmp = (0.07 + 0.2 * rng.NextDouble()) * bed;
                clickPan = rng.NextDouble();
            }
            if (clickLeft > 0)
            {
                double x = rng.NextDouble() * 2 - 1;
                clickHp = 0.6 * (clickHp + x - clickPrev); clickPrev = x;
                double c = clickHp * clickAmp;
                dryL[s] += c * (1 - clickPan); dryR[s] += c * clickPan;
                clickLeft--;
            }
        }

        // Heartbeat: lub then dub, a low thump with a falling pitch.
        foreach (double b in beats)
        {
            double I = Curve(keyTimes, keyValues, b);
            double a = 0.5 * (0.3 + 0.7 * I);
            Thump(dryL, dryR, b, 56, 0.11, a);
            Thump(dryL, dryR, b + 0.3 * 60.0 / (46 + 92 * I), 47, 0.09, a * 0.7);
        }

        // Riser into the drop: a band of noise climbing and a tone gliding up, cut dead at the end.
        if (riserTo > riserFrom)
        {
            double lo = 0, band = 0;
            for (int s = (int)(riserFrom * Rate); s < Math.Min(n, (int)(riserTo * Rate)); s++)
            {
                double x = ((double)s / Rate - riserFrom) / (riserTo - riserFrom);
                double fc = 150 * Math.Pow(26.0, x);
                double f = 2 * Math.Sin(Math.PI * Math.Min(fc, 9000) / Rate);
                double nz = rng.NextDouble() * 2 - 1;
                double hi = nz - lo - 0.5 * band; band += f * hi; lo += f * band;
                double glide = Math.Sin(2 * Math.PI * 55 * Math.Pow(8.0, x) * ((double)s / Rate - riserFrom));
                double v = 0.32 * x * x * band + 0.06 * x * x * glide;
                dryL[s] += v; dryR[s] += v;
                sendL[s] += v * 0.4; sendR[s] += v * 0.4;
            }
        }

        // Cues.
        for (int i = 0; i < cueKinds.Length; i++)
        {
            double t0 = cueTimes[i];
            switch (cueKinds[i])
            {
                case "hit": Hit(dryL, dryR, sendL, sendR, t0, 0.9, rng); break;
                case "tick": Hit(dryL, dryR, sendL, sendR, t0, 0.42, rng); break;
                case "sting": Sting(dryL, dryR, sendL, sendR, t0); break;
                case "title":
                    Hit(dryL, dryR, sendL, sendR, t0, 1.0, rng);
                    Bell(dryL, dryR, sendL, sendR, t0, 0.55);
                    break;
            }
        }

        // A plain room: four combs and two all-passes per side.
        var wetL = Reverb(sendL, 0); var wetR = Reverb(sendR, 23);
        double peak = 1e-9;
        var outL = new double[n]; var outR = new double[n];
        for (int s = 0; s < n; s++)
        {
            outL[s] = Math.Tanh(1.15 * (dryL[s] + 0.42 * wetL[s]));
            outR[s] = Math.Tanh(1.15 * (dryR[s] + 0.42 * wetR[s]));
            peak = Math.Max(peak, Math.Max(Math.Abs(outL[s]), Math.Abs(outR[s])));
        }
        double gain = 0.89 / peak;
        using (var w = new BinaryWriter(File.Create(path)))
        {
            int bytes = n * 4;
            w.Write(new[] { 'R', 'I', 'F', 'F' }); w.Write(36 + bytes); w.Write(new[] { 'W', 'A', 'V', 'E' });
            w.Write(new[] { 'f', 'm', 't', ' ' }); w.Write(16); w.Write((short)1); w.Write((short)2);
            w.Write(Rate); w.Write(Rate * 4); w.Write((short)4); w.Write((short)16);
            w.Write(new[] { 'd', 'a', 't', 'a' }); w.Write(bytes);
            for (int s = 0; s < n; s++)
            {
                w.Write((short)Math.Round(Math.Max(-1, Math.Min(1, outL[s] * gain)) * 32767));
                w.Write((short)Math.Round(Math.Max(-1, Math.Min(1, outR[s] * gain)) * 32767));
            }
        }
    }

    static double Curve(double[] at, double[] value, double t)
    {
        if (at.Length == 0) return 0;
        if (t <= at[0]) return value[0];
        for (int i = 1; i < at.Length; i++)
            if (t <= at[i]) return value[i - 1] + (value[i] - value[i - 1]) * (t - at[i - 1]) / Math.Max(1e-9, at[i] - at[i - 1]);
        return value[value.Length - 1];
    }

    static void Thump(double[] L, double[] R, double t0, double freq, double decay, double amp)
    {
        int start = (int)(t0 * Rate);
        double phase = 0;
        for (int k = 0; k < Rate * decay * 6 && start + k < L.Length; k++)
        {
            double tau = (double)k / Rate;
            phase += 2 * Math.PI * freq * (1 + 0.6 * Math.Exp(-tau / 0.018)) / Rate;
            double v = Math.Sin(phase) * Math.Exp(-tau / decay) * (1 - Math.Exp(-tau / 0.003)) * amp;
            L[start + k] += v; R[start + k] += v;
        }
    }

    static void Hit(double[] L, double[] R, double[] sL, double[] sR, double t0, double amp, Random rng)
    {
        int start = (int)(t0 * Rate);
        double phase = 0, lp = 0;
        double[] metal = { 311.1, 415.3, 622.3, 739.9 };
        for (int k = 0; k < Rate * 3.5 && start + k < L.Length; k++)
        {
            double tau = (double)k / Rate;
            phase += 2 * Math.PI * (27 + 75 * Math.Exp(-tau / 0.11)) / Rate;
            double boom = Math.Sin(phase) * Math.Exp(-tau / 1.0) * (1 - Math.Exp(-tau / 0.002));
            lp += 0.12 * ((rng.NextDouble() * 2 - 1) - lp);
            double crack = lp * 2.2 * Math.Exp(-tau / 0.07);
            double ring = 0;
            for (int m = 0; m < metal.Length; m++) ring += Math.Sin(2 * Math.PI * metal[m] * tau) * Math.Exp(-tau / (0.9 - 0.15 * m));
            double v = amp * (0.8 * boom + 0.5 * crack + 0.035 * ring);
            L[start + k] += v; R[start + k] += v;
            sL[start + k] += v * 0.55; sR[start + k] += v * 0.55;
        }
    }

    static void Sting(double[] L, double[] R, double[] sL, double[] sR, double t0)
    {
        int start = (int)(t0 * Rate);
        double[] cluster = { 1108.7, 1174.7, 1244.5, 1661.2 };
        for (int k = 0; k < Rate * 1.6 && start + k < L.Length; k++)
        {
            double tau = (double)k / Rate;
            double v = 0;
            for (int m = 0; m < cluster.Length; m++) v += Math.Sin(2 * Math.PI * cluster[m] * tau * (1 - 0.02 * tau));
            v *= (0.6 + 0.4 * Math.Sin(2 * Math.PI * 17 * tau)) * Math.Exp(-tau / 0.45) * (1 - Math.Exp(-tau / 0.004)) * 0.05;
            L[start + k] += v; R[start + k] += v * 0.8;
            sL[start + k] += v * 1.2; sR[start + k] += v * 1.2;
        }
    }

    static void Bell(double[] L, double[] R, double[] sL, double[] sR, double t0, double amp)
    {
        int start = (int)(t0 * Rate);
        double[] ratio = { 0.5, 1.0, 1.2, 1.5, 2.0, 2.56, 3.29, 4.2 };
        double[] decay = { 7.0, 5.0, 3.8, 3.0, 2.4, 1.5, 1.0, 0.6 };
        double[] level = { 0.30, 0.42, 0.30, 0.20, 0.28, 0.13, 0.09, 0.06 };
        for (int k = 0; k < Rate * 8 && start + k < L.Length; k++)
        {
            double tau = (double)k / Rate;
            double v = 0;
            for (int m = 0; m < ratio.Length; m++) v += level[m] * Math.Sin(2 * Math.PI * 98 * ratio[m] * tau) * Math.Exp(-tau / decay[m]);
            v *= amp * (1 - Math.Exp(-tau / 0.002));
            L[start + k] += v; R[start + k] += v;
            sL[start + k] += v * 0.6; sR[start + k] += v * 0.6;
        }
    }

    static double[] Reverb(double[] input, int spread)
    {
        int[] combs = { 1214 + spread, 1293 + spread, 1390 + spread, 1476 + spread };
        int[] alls = { 605 + spread, 480 + spread };
        var outp = new double[input.Length];
        foreach (int len in combs)
        {
            var buf = new double[len]; int idx = 0; double store = 0;
            for (int s = 0; s < input.Length; s++)
            {
                double y = buf[idx];
                store = y * 0.72 + store * 0.28;
                buf[idx] = input[s] + store * 0.86;
                idx = (idx + 1) % len;
                outp[s] += y * 0.25;
            }
        }
        foreach (int len in alls)
        {
            var buf = new double[len]; int idx = 0;
            for (int s = 0; s < input.Length; s++)
            {
                double b = buf[idx];
                double y = -outp[s] + b;
                buf[idx] = outp[s] + b * 0.5;
                idx = (idx + 1) % len;
                outp[s] = y;
            }
        }
        return outp;
    }
}
