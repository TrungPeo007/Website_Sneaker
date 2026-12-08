package com.polysneaker.polysneaker.util;

import java.awt.image.BufferedImage;
import java.util.*;

public final class ColorPalette {

    public record Swatch(double L, double a, double b, double weight, int rgb) {}

    private ColorPalette() {}

    /** Lấy tối đa k màu chủ đạo, bỏ qua nền trắng/trong suốt (ảnh giày thường nền trắng). */
    public static List<Swatch> extract(BufferedImage src, int k) {
        int w = src.getWidth(), h = src.getHeight();
        double scale = Math.min(1.0, 64.0 / Math.max(w, h));
        int sw = Math.max(1, (int) (w * scale)), sh = Math.max(1, (int) (h * scale));

        long[] cnt = new long[512], sr = new long[512], sg = new long[512], sb = new long[512];
        for (int y = 0; y < sh; y++) {
            for (int x = 0; x < sw; x++) {
                int argb = src.getRGB(Math.min(w - 1, (int) (x / scale)), Math.min(h - 1, (int) (y / scale)));
                int al = (argb >>> 24) & 0xFF, r = (argb >> 16) & 0xFF, g = (argb >> 8) & 0xFF, b = argb & 0xFF;
                if (al < 128) continue;                                  // trong suốt
                if (r > 235 && g > 235 && b > 235) continue;             // nền trắng
                int key = ((r >> 5) << 6) | ((g >> 5) << 3) | (b >> 5);
                cnt[key]++; sr[key] += r; sg[key] += g; sb[key] += b;
            }
        }

        Integer[] idx = new Integer[512];
        for (int i = 0; i < 512; i++) idx[i] = i;
        Arrays.sort(idx, (p, q) -> Long.compare(cnt[q], cnt[p]));

        List<Swatch> out = new ArrayList<>();
        long total = 0;
        for (int i = 0; i < k && cnt[idx[i]] > 0; i++) total += cnt[idx[i]];
        for (int i = 0; i < k && cnt[idx[i]] > 0; i++) {
            int key = idx[i];
            int r = (int) (sr[key] / cnt[key]), g = (int) (sg[key] / cnt[key]), b = (int) (sb[key] / cnt[key]);
            double[] lab = toLab(r, g, b);
            out.add(new Swatch(lab[0], lab[1], lab[2], (double) cnt[key] / total, (r << 16) | (g << 8) | b));
        }
        return out;
    }

    /** Khoảng cách giữa 2 bảng màu: càng nhỏ càng giống. */
    public static double distance(List<Swatch> x, List<Swatch> y) {
        return half(x, y) + half(y, x);
    }

    private static double half(List<Swatch> from, List<Swatch> to) {
        double s = 0;
        for (Swatch f : from) {
            double best = Double.MAX_VALUE;
            for (Swatch t : to) {
                double dl = f.L() - t.L(), da = f.a() - t.a(), db = f.b() - t.b();
                best = Math.min(best, Math.sqrt(dl * dl + da * da + db * db));
            }
            s += f.weight() * best;
        }
        return s;
    }

    private static double[] toLab(int r, int g, int b) {
        double R = lin(r / 255.0), G = lin(g / 255.0), B = lin(b / 255.0);
        double X = (0.4124 * R + 0.3576 * G + 0.1805 * B) / 0.95047;
        double Y = (0.2126 * R + 0.7152 * G + 0.0722 * B);
        double Z = (0.0193 * R + 0.1192 * G + 0.9505 * B) / 1.08883;
        double fx = f(X), fy = f(Y), fz = f(Z);
        return new double[]{116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)};
    }

    private static double lin(double c) { return c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4); }
    private static double f(double t) { return t > 0.008856 ? Math.cbrt(t) : 7.787 * t + 16.0 / 116; }
}