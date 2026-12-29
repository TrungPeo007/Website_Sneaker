package com.polysneaker.polysneaker.service.mail;

import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Component;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;

/** Khung HTML dùng chung cho mọi email. CSS nằm ở resources/mail/email.css */
@Component
public class EmailTemplate {

    private final String css = loadCss();

    public String wrap(String content) {
        return "<!DOCTYPE html><html lang=\"vi\"><head>"
                + "<meta charset=\"UTF-8\">"
                + "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">"
                + "<link href=\"https://fonts.googleapis.com/css2?family=Nunito:wght@400;600;700;800&display=swap\" rel=\"stylesheet\">"
                + "<style>" + css + "</style>"
                + "</head><body>"
                + "<table role=\"presentation\" class=\"page\"><tr><td class=\"page-cell\">"
                + "<table role=\"presentation\" class=\"card\">"
                + "<tr><td class=\"head\"><table role=\"presentation\" class=\"full\"><tr>"
                + "<td><span class=\"logo-box\">"
                + "<img src=\"cid:logo\" alt=\"PolySneaker\" class=\"logo\" height=\"52\">"
                + "</span></td>"
                + "<td class=\"head-note\">Hotline<br><b>1900 8899</b></td>"
                + "</tr></table></td></tr>"
                + "<tr><td class=\"body\">" + content + "</td></tr>"
                + "<tr><td class=\"foot\">"
                + "<b>Công ty cổ phần giày Poly Sneaker</b><br>"
                + "Email được gửi tự động, vui lòng không trả lời."
                + "</td></tr>"
                + "</table></td></tr></table>"
                + "</body></html>";
    }

    /** Một dòng "nhãn - giá trị" */
    public String row(String label, String value) {
        return "<tr><td class=\"label\">" + label + "</td>"
                + "<td class=\"value\">" + value + "</td></tr>";
    }

    public String info(String rows) {
        return "<table class=\"info\">" + rows + "</table>";
    }

    public String button(String text, String url) {
        return "<div class=\"cta\"><a class=\"btn\" href=\"" + url + "\">"
                + text + " &#8594;</a></div>";
    }

    public String notice(String content) {
        return "<div class=\"notice\">" + content + "</div>";
    }

    private static String loadCss() {
        try (InputStream in = new ClassPathResource("mail/email.css").getInputStream()) {
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        } catch (IOException e) {
            throw new UncheckedIOException("Không đọc được mail/email.css", e);
        }
    }
}