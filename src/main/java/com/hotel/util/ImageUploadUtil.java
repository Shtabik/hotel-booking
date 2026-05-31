package com.hotel.util;

import jakarta.servlet.http.Part;
import java.io.*;
import java.nio.file.*;
import java.util.UUID;

public class ImageUploadUtil {

    // Папка для хранения — в домашней директории пользователя
    public static final String UPLOAD_DIR =
            System.getProperty("user.home") + File.separator + "hotel-uploads";

    static {
        // Создаём папку при старте если не существует
        new File(UPLOAD_DIR).mkdirs();
    }

    // Сохраняет файл и возвращает уникальное имя
    public static String save(Part part) throws IOException {
        String original = getFileName(part);
        String ext      = getExtension(original);
        String filename = UUID.randomUUID().toString() + "." + ext;
        Path target     = Paths.get(UPLOAD_DIR, filename);
        try (InputStream in = part.getInputStream()) {
            Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
        }
        return filename;
    }

    // Удаляет файл с диска
    public static void delete(String filename) {
        if (filename == null || filename.isBlank()) return;
        try { Files.deleteIfExists(Paths.get(UPLOAD_DIR, filename)); }
        catch (IOException ignored) {}
    }

    // Проверка что файл — изображение
    public static boolean isImage(Part part) {
        String ct = part.getContentType();
        return ct != null && ct.startsWith("image/");
    }

    private static String getFileName(Part part) {
        String cd = part.getHeader("content-disposition");
        for (String token : cd.split(";")) {
            if (token.trim().startsWith("filename")) {
                return token.substring(token.indexOf("=") + 2, token.length() - 1);
            }
        }
        return "file";
    }

    private static String getExtension(String filename) {
        int dot = filename.lastIndexOf('.');
        return (dot >= 0) ? filename.substring(dot + 1).toLowerCase() : "jpg";
    }
}