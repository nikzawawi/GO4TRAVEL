package com.go4travel.connection;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Database connection (Singleton-style helper, CSC584 Chp5/Chp7).
 * Settings are read from db.properties (same folder as this package root: src/java/db.properties).
 * Default = Java DB (Derby) as in travel_booking_schema.sql; a MySQL (HeidiSQL) example is inside db.properties.
 * Supports one transaction per thread: begin() ... commit() / rollback().
 */
public final class DBConnection {
    private static final Properties PROPS = new Properties();
    private static final ThreadLocal<Connection> TX = new ThreadLocal<Connection>();

    static {
        try (InputStream in = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (in != null) PROPS.load(in);
        } catch (Exception e) {
            throw new ExceptionInInitializerError(e);
        }
    }

    private DBConnection() { }

    /** Setting name in db.properties -> environment variable that overrides it (used on Render, where there is no db.properties). */
    private static String envName(String key) {
        switch (key) {
            case "driver": return "DB_DRIVER";
            case "url": return "DB_URL";
            case "user": return "DB_USER";
            case "password": return "DB_PASSWORD";
            case "upload.dir": return "UPLOAD_DIR";
            case "storage": return "STORAGE";
            default: return null;
        }
    }

    /** Environment variable first, then db.properties, then the default. */
    public static String getProperty(String key, String def) {
        String env = envName(key);
        if (env != null) { String v = System.getenv(env); if (v != null && !v.trim().isEmpty()) return v.trim(); }
        return PROPS.getProperty(key, def);
    }

    private static Connection open() throws SQLException {
        String defaultDriver = System.getenv("DB_URL") != null ? "com.mysql.cj.jdbc.Driver" : "org.apache.derby.jdbc.ClientDriver";
        String driver = getProperty("driver", defaultDriver);
        try {
            Class.forName(driver);
        } catch (ClassNotFoundException e) {
            throw new SQLException("JDBC driver not found: " + driver
                + " - add the Java DB (Derby) or MySQL driver library to the project (see README).", e);
        }
        String url = getProperty("url", null);
        if (url == null) throw new SQLException("Database is not configured: set DB_URL, DB_USER and DB_PASSWORD (or fill db.properties).");
        return DriverManager.getConnection(url, getProperty("user", null), getProperty("password", ""));
    }

    /** Connection of the running transaction, or a fresh one. Always pair with release(). */
    public static Connection getConnection() throws SQLException {
        Connection c = TX.get();
        return c != null ? c : open();
    }

    public static void release(Connection c) {
        if (c != null && c != TX.get()) { try { c.close(); } catch (SQLException ignore) { } }
    }

    public static void begin() throws SQLException { Connection c = open(); c.setAutoCommit(false); TX.set(c); }

    public static void commit() throws SQLException {
        Connection c = TX.get();
        if (c == null) return;
        try { c.commit(); } finally { end(c); }
    }

    public static void rollback() {
        Connection c = TX.get();
        if (c == null) return;
        try { c.rollback(); } catch (SQLException ignore) { } finally { end(c); }
    }

    private static void end(Connection c) {
        TX.remove();
        try { c.setAutoCommit(true); c.close(); } catch (SQLException ignore) { }
    }
}
