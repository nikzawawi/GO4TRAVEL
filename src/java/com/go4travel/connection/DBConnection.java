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

    public static String getProperty(String key, String def) { return PROPS.getProperty(key, def); }

    private static Connection open() throws SQLException {
        try {
            Class.forName(PROPS.getProperty("driver", "org.apache.derby.jdbc.ClientDriver"));
        } catch (ClassNotFoundException e) {
            throw new SQLException("JDBC driver not found: " + PROPS.getProperty("driver")
                + " - add the Java DB (Derby) or MySQL driver library to the project (see README).", e);
        }
        return DriverManager.getConnection(PROPS.getProperty("url"), PROPS.getProperty("user"), PROPS.getProperty("password", ""));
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
