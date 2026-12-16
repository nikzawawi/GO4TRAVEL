package com.go4travel.util;

import com.go4travel.connection.DBConnection;
import java.io.File;

/** Where uploaded receipts are stored (upload.dir in db.properties). */
public final class FileStore {
    private FileStore() { }
    public static String root() {
        String d = DBConnection.getProperty("upload.dir", "").trim();
        return d.isEmpty() ? System.getProperty("user.home") + File.separator + "go4travel_uploads" : d;
    }
    public static String proofsDir() { return root() + File.separator + "proofs"; }
    public static String packagesDir() { return root() + File.separator + "packages"; }
    public static String docsDir() { return root() + File.separator + "documents"; }
    public static String safe(String n) { return n == null ? "" : n.replaceAll("[^A-Za-z0-9._-]", "_"); }
}
