package com.go4travel.util;

import com.go4travel.connection.DBConnection;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * Where uploaded receipts, traveler documents and package photos are stored.
 * storage = file (default): files in the upload folder (upload.dir in db.properties, or <user home>/go4travel_uploads).
 * storage = db  (STORAGE=db, used on Render where the disk is erased on every restart): files kept in table StoredFile.
 * kind is one of "proofs", "documents", "packages".
 */
public final class FileStore {
    private FileStore() { }

    public static boolean useDb() { return "db".equalsIgnoreCase(DBConnection.getProperty("storage", "file")); }

    public static String root() {
        String d = DBConnection.getProperty("upload.dir", "").trim();
        return d.isEmpty() ? System.getProperty("user.home") + File.separator + "go4travel_uploads" : d;
    }
    public static String proofsDir() { return root() + File.separator + "proofs"; }
    public static String packagesDir() { return root() + File.separator + "packages"; }
    public static String docsDir() { return root() + File.separator + "documents"; }
    public static String safe(String n) { return n == null ? "" : n.replaceAll("[^A-Za-z0-9._-]", "_"); }

    private static String dir(String kind) {
        if ("documents".equals(kind)) return docsDir();
        if ("packages".equals(kind)) return packagesDir();
        return proofsDir();
    }

    /** Saves a file (new name each time, never overwritten). */
    public static void write(String kind, String name, byte[] data) throws IOException {
        if (useDb()) {
            Connection con = null;
            try {
                con = DBConnection.getConnection();
                try (PreparedStatement ps = con.prepareStatement("INSERT INTO StoredFile (fileName, kind, data) VALUES (?, ?, ?)")) {
                    ps.setString(1, name); ps.setString(2, kind); ps.setBytes(3, data); ps.executeUpdate();
                }
            } catch (SQLException e) { throw new IOException("Could not save the file in the database: " + e.getMessage(), e); }
            finally { DBConnection.release(con); }
            return;
        }
        File d = new File(dir(kind));
        if (!d.isDirectory() && !d.mkdirs()) throw new IOException("Cannot create " + d);
        Files.write(new File(d, name).toPath(), data);
    }

    /** The file content, or null when there is no such file. */
    public static byte[] read(String kind, String name) throws IOException {
        if (useDb()) {
            Connection con = null;
            try {
                con = DBConnection.getConnection();
                try (PreparedStatement ps = con.prepareStatement("SELECT data FROM StoredFile WHERE fileName = ?")) {
                    ps.setString(1, name);
                    try (ResultSet rs = ps.executeQuery()) { return rs.next() ? rs.getBytes(1) : null; }
                }
            } catch (SQLException e) { throw new IOException("Could not read the file from the database: " + e.getMessage(), e); }
            finally { DBConnection.release(con); }
        }
        File f = new File(dir(kind), name);
        return f.isFile() ? Files.readAllBytes(f.toPath()) : null;
    }

    public static void delete(String kind, String name) {
        if (name == null || name.isEmpty()) return;
        if (useDb()) {
            Connection con = null;
            try {
                con = DBConnection.getConnection();
                try (PreparedStatement ps = con.prepareStatement("DELETE FROM StoredFile WHERE fileName = ?")) { ps.setString(1, name); ps.executeUpdate(); }
            } catch (SQLException ignore) { }
            finally { DBConnection.release(con); }
            return;
        }
        new File(dir(kind), safe(name)).delete();
    }
}
