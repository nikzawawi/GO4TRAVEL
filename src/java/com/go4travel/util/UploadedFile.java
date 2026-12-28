package com.go4travel.util;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

/** A file from a multipart form, kept in memory (size is checked before use). */
public class UploadedFile implements java.io.Serializable {
    private final String originalName;
    private final String contentType;
    private final byte[] data;
    public UploadedFile(String originalName, String contentType, byte[] data) {
        this.originalName = originalName == null ? "" : originalName;
        this.contentType = contentType == null ? "" : contentType;
        this.data = data == null ? new byte[0] : data;
    }
    public static byte[] readAll(InputStream in) throws IOException {
        java.io.ByteArrayOutputStream out = new java.io.ByteArrayOutputStream();
        byte[] buf = new byte[8192]; int n;
        while ((n = in.read(buf)) > 0) out.write(buf, 0, n);
        return out.toByteArray();
    }
    public String getOriginalName() { return originalName; }
    public String getContentType() { return contentType; }
    public long getSize() { return data.length; }
    public byte[] getBytes() { return data; }
    public String getExtension() { int i = originalName.lastIndexOf('.'); return i < 0 ? "" : originalName.substring(i + 1).toLowerCase(); }
    public String saveTo(String folder, String newName) throws IOException {
        Path dir = Paths.get(folder);
        Files.createDirectories(dir);
        Files.write(dir.resolve(newName), data);
        return newName;
    }
}
