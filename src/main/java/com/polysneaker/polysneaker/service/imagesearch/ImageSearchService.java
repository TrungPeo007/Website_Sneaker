package com.polysneaker.polysneaker.service.imagesearch;

import com.polysneaker.polysneaker.entity.Product;
import com.polysneaker.polysneaker.repository.ProductRepository;
import com.polysneaker.polysneaker.util.ColorPalette;
import com.polysneaker.polysneaker.util.ColorPalette.Swatch;
import jakarta.servlet.ServletContext;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Service;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.InputStream;
import java.net.URI;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

@Service
public class ImageSearchService {

    public record Result(List<Product> products, List<String> palette) {}

    private final ProductRepository productRepository;
    private final ServletContext servletContext;
    private final Map<String, List<Swatch>> cache = new ConcurrentHashMap<>();

    public ImageSearchService(ProductRepository productRepository, ServletContext servletContext) {
        this.productRepository = productRepository;
        this.servletContext = servletContext;
    }

    public Result findSimilar(BufferedImage query, int limit) {
        List<Swatch> q = ColorPalette.extract(query, 3);
        List<String> hex = q.stream().map(s -> String.format("#%06X", s.rgb() & 0xFFFFFF)).toList();
        if (q.isEmpty()) return new Result(List.of(), hex);

        record Scored(Product p, double d) {}
        List<Scored> scored = new ArrayList<>();
        for (Product p : productRepository.findAll()) {
            if (!p.isActive()) continue;                 // bỏ qua sản phẩm đã ẩn
            List<Swatch> ps = paletteOf(p);
            if (!ps.isEmpty()) scored.add(new Scored(p, ColorPalette.distance(q, ps)));
        }
        scored.sort(Comparator.comparingDouble(Scored::d));
        return new Result(scored.stream().limit(limit).map(Scored::p).toList(), hex);
    }

    private List<Swatch> paletteOf(Product p) {
        String url = p.getMainImageUrl();
        if (url == null || url.isBlank()) return List.of();
        return cache.computeIfAbsent(url, u -> {
            BufferedImage img = load(u);
            return img == null ? List.<Swatch>of() : ColorPalette.extract(img, 3);
        });
    }

    /** Đọc ảnh sản phẩm: http, hoặc file tĩnh trong webapp / classpath. */
    private BufferedImage load(String url) {
        try {
            if (url.startsWith("http")) {
                try (InputStream in = URI.create(url).toURL().openStream()) { return ImageIO.read(in); }
            }
            String path = url.startsWith("/") ? url : "/static/assets/images/" + url;
            try (InputStream in = servletContext.getResourceAsStream(path)) {
                if (in != null) return ImageIO.read(in);
            }
            String noStatic = path.replaceFirst("^/static", "");
            for (String cp : new String[]{"static" + path, "static" + noStatic, path.substring(1)}) {
                ClassPathResource r = new ClassPathResource(cp);
                if (r.exists()) try (InputStream in = r.getInputStream()) { return ImageIO.read(in); }
            }
        } catch (Exception ignored) { }
        return null;
    }
}