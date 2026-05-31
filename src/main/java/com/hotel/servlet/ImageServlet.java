package com.hotel.servlet;

import com.hotel.util.ImageUploadUtil;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.*;
import java.nio.file.*;

@WebServlet("/images/*")
public class ImageServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        String filename = req.getPathInfo();
        if (filename == null || filename.equals("/")) {
            resp.sendError(404);
            return;
        }
        filename = filename.substring(1); // убираем ведущий /

        Path file = Paths.get(ImageUploadUtil.UPLOAD_DIR, filename);
        if (!Files.exists(file)) {
            resp.sendError(404);
            return;
        }

        String ext = filename.substring(filename.lastIndexOf('.') + 1).toLowerCase();
        String contentType = switch (ext) {
            case "png"  -> "image/png";
            case "gif"  -> "image/gif";
            case "webp" -> "image/webp";
            default     -> "image/jpeg";
        };

        resp.setContentType(contentType);
        resp.setContentLengthLong(Files.size(file));
        // Кэшируем на 1 день
        resp.setHeader("Cache-Control", "public, max-age=86400");

        try (InputStream in = Files.newInputStream(file)) {
            byte[] buf = new byte[8192];
            int read;
            while ((read = in.read(buf)) != -1) {
                resp.getOutputStream().write(buf, 0, read);
            }
        }
    }
}