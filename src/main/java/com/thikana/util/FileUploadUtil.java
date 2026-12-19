package com.thikana.util;

import jakarta.servlet.ServletContext;
import jakarta.servlet.http.Part;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Arrays;
import java.util.List;
import java.util.UUID;

public class FileUploadUtil {

    private static final List<String> ALLOWED_EXTENSIONS = Arrays.asList(".jpg", ".jpeg", ".png", ".webp");
    private static final long MAX_FILE_SIZE = 5 * 1024 * 1024; // 5 MB

    public static String savePropertyImage(Part filePart, ServletContext context) throws IOException {
        return saveFile(filePart, context, "properties");
    }

    public static String savePaymentReceipt(Part filePart, ServletContext context) throws IOException {
        return saveFile(filePart, context, "payments");
    }

    private static String saveFile(Part filePart, ServletContext context, String subFolder) throws IOException {
        if (filePart == null || filePart.getSize() == 0) {
            return null;
        }

        if (filePart.getSize() > MAX_FILE_SIZE) {
            throw new IOException("File size exceeds 5MB limit.");
        }

        String contentType = filePart.getContentType();
        if (contentType == null || !contentType.toLowerCase().startsWith("image/")) {
            throw new IOException("Only valid image files (JPG, PNG, WEBP) are allowed.");
        }

        String submittedFileName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
        String extension = "";
        int dotIndex = submittedFileName.lastIndexOf('.');
        if (dotIndex > 0) {
            extension = submittedFileName.substring(dotIndex).toLowerCase();
        }

        if (!ALLOWED_EXTENSIONS.contains(extension)) {
            throw new IOException("Invalid file extension: " + extension + ". Allowed: .jpg, .jpeg, .png, .webp");
        }

        String uniqueFileName = UUID.randomUUID().toString() + extension;
        String uploadDirPath = context.getRealPath("") + File.separator + "uploads" + File.separator + subFolder;

        File uploadDir = new File(uploadDirPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        Path filePath = Paths.get(uploadDirPath, uniqueFileName);
        try (InputStream input = filePart.getInputStream()) {
            Files.copy(input, filePath, StandardCopyOption.REPLACE_EXISTING);
        }

        return "uploads/" + subFolder + "/" + uniqueFileName;
    }
}
