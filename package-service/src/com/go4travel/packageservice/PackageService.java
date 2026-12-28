package com.go4travel.packageservice;

import com.sun.net.httpserver.Headers;
import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.Executors;

/**
 * GO4TRAVEL - Package Service (microservice, trial version).
 *
 * A small, separate Java program that does ONE job: give out travel package data as JSON.
 * It runs on its own (own process, own Render service, own link) and the main GO4TRAVEL web
 * application calls it over HTTP. It only READS the TravelPackage table.
 *
 *   GET /health          -> {"status":"UP", ...}
 *   GET /packages        -> all packages   (optional: ?status=Available)
 *   GET /packages/{id}   -> one package
 *
 * Settings come from environment variables: DB_URL, DB_USER, DB_PASSWORD, PORT (default 10000).
 */
public final class PackageService {

    /** Where the data comes from (the real one is JDBC; tests can plug in a fake one). */
    public interface Repo {
        List<Map<String, Object>> list(String status) throws Exception;
        Map<String, Object> find(int id) throws Exception;
    }

    private PackageService() { }

    // ------------------------------------------------------------------ server

    public static void main(String[] args) throws Exception {
        int port = intEnv("PORT", 10000);
        HttpServer server = start(port, new JdbcRepo());
        System.out.println("Package Service listening on port " + server.getAddress().getPort());
    }

    public static HttpServer start(int port, Repo repo) throws IOException {
        HttpServer server = HttpServer.create(new InetSocketAddress(port), 0);
        server.createContext("/", ex -> handle(ex, repo));
        server.setExecutor(Executors.newFixedThreadPool(4));
        server.start();
        return server;
    }

    private static void handle(HttpExchange ex, Repo repo) throws IOException {
        try {
            String method = ex.getRequestMethod();
            String path = ex.getRequestURI().getPath();
            if (path.length() > 1 && path.endsWith("/")) path = path.substring(0, path.length() - 1);

            if ("OPTIONS".equals(method)) { send(ex, 204, ""); return; }     // CORS pre-flight
            if (!"GET".equals(method) && !"HEAD".equals(method)) {
                send(ex, 405, error("Method not allowed")); return;
            }

            if (path.equals("/") || path.isEmpty()) {
                Map<String, Object> info = new LinkedHashMap<String, Object>();
                info.put("service", "GO4TRAVEL Package Service");
                info.put("version", "1.0-trial");
                List<String> endpoints = new ArrayList<String>();
                endpoints.add("GET /health");
                endpoints.add("GET /packages");
                endpoints.add("GET /packages/{id}");
                info.put("endpoints", endpoints);
                send(ex, 200, Json.write(info));
            } else if (path.equals("/health")) {
                Map<String, Object> m = new LinkedHashMap<String, Object>();
                m.put("status", "UP");
                m.put("service", "package-service");
                send(ex, 200, Json.write(m));
            } else if (path.equals("/packages")) {
                String status = query(ex.getRequestURI().getRawQuery(), "status");
                List<Map<String, Object>> rows = repo.list(status);
                Map<String, Object> m = new LinkedHashMap<String, Object>();
                m.put("count", rows.size());
                m.put("packages", rows);
                send(ex, 200, Json.write(m));
            } else if (path.startsWith("/packages/")) {
                int id;
                try { id = Integer.parseInt(path.substring("/packages/".length())); }
                catch (NumberFormatException e) { send(ex, 400, error("Package id must be a number")); return; }
                Map<String, Object> row = repo.find(id);
                if (row == null) send(ex, 404, error("Package " + id + " not found"));
                else send(ex, 200, Json.write(row));
            } else {
                send(ex, 404, error("Not found"));
            }
        } catch (Exception e) {
            e.printStackTrace();
            send(ex, 500, error("Service error: " + e.getClass().getSimpleName()
                + (e.getMessage() == null ? "" : " - " + shorten(e.getMessage()))));
        } finally {
            ex.close();
        }
    }

    private static void send(HttpExchange ex, int code, String body) throws IOException {
        byte[] bytes = body.getBytes(StandardCharsets.UTF_8);
        Headers h = ex.getResponseHeaders();
        h.set("Content-Type", "application/json; charset=utf-8");
        h.set("Access-Control-Allow-Origin", "*");                 // the main web app (another address) may call us
        h.set("Access-Control-Allow-Methods", "GET, OPTIONS");
        h.set("Access-Control-Allow-Headers", "Content-Type");
        h.set("Cache-Control", "no-store");
        if (code == 204 || "HEAD".equals(ex.getRequestMethod())) {
            ex.sendResponseHeaders(code, -1);
            return;
        }
        ex.sendResponseHeaders(code, bytes.length);
        try (OutputStream os = ex.getResponseBody()) { os.write(bytes); }
    }

    private static String error(String message) {
        Map<String, Object> m = new LinkedHashMap<String, Object>();
        m.put("error", message);
        return Json.write(m);
    }

    private static String shorten(String s) { return s.length() > 160 ? s.substring(0, 160) + "..." : s; }

    private static String query(String rawQuery, String name) {
        if (rawQuery == null) return null;
        for (String part : rawQuery.split("&")) {
            int i = part.indexOf('=');
            String k = i < 0 ? part : part.substring(0, i);
            if (k.equals(name)) {
                try { return java.net.URLDecoder.decode(i < 0 ? "" : part.substring(i + 1), "UTF-8"); }
                catch (Exception e) { return null; }
            }
        }
        return null;
    }

    private static int intEnv(String name, int def) {
        try { return Integer.parseInt(System.getenv(name).trim()); } catch (Exception e) { return def; }
    }

    // ------------------------------------------------------------------ database (read only)

    /** Reads the TravelPackage table of the same go4travel_2 database the main application uses. */
    static final class JdbcRepo implements Repo {
        private static final String COLUMNS =
            "packageID, packageName, destination, duration, price, depositAmount, availableSlots, status, "
          + "accommodation, transportation, itinerary, imageFile";

        JdbcRepo() throws Exception {
            Class.forName("com.mysql.cj.jdbc.Driver");
        }

        private Connection open() throws Exception {
            String url = System.getenv("DB_URL");
            if (url == null || url.trim().isEmpty())
                throw new IllegalStateException("DB_URL is not set");
            String user = System.getenv("DB_USER");
            String pass = System.getenv("DB_PASSWORD");
            return DriverManager.getConnection(url.trim(), user == null ? null : user.trim(), pass == null ? "" : pass);
        }

        @Override
        public List<Map<String, Object>> list(String status) throws Exception {
            String sql = "SELECT " + COLUMNS + " FROM TravelPackage"
                + (status != null && !status.isEmpty() ? " WHERE status = ?" : "")
                + " ORDER BY packageID";
            List<Map<String, Object>> out = new ArrayList<Map<String, Object>>();
            try (Connection c = open(); PreparedStatement ps = c.prepareStatement(sql)) {
                if (status != null && !status.isEmpty()) ps.setString(1, status);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) out.add(row(rs));
                }
            }
            return out;
        }

        @Override
        public Map<String, Object> find(int id) throws Exception {
            try (Connection c = open();
                 PreparedStatement ps = c.prepareStatement("SELECT " + COLUMNS + " FROM TravelPackage WHERE packageID = ?")) {
                ps.setInt(1, id);
                try (ResultSet rs = ps.executeQuery()) {
                    return rs.next() ? row(rs) : null;
                }
            }
        }

        private static Map<String, Object> row(ResultSet rs) throws Exception {
            Map<String, Object> m = new LinkedHashMap<String, Object>();
            m.put("packageId", rs.getInt("packageID"));
            m.put("name", rs.getString("packageName"));
            m.put("destination", rs.getString("destination"));
            m.put("duration", rs.getString("duration"));
            m.put("price", rs.getBigDecimal("price"));
            m.put("depositAmount", rs.getBigDecimal("depositAmount"));
            m.put("availableSlots", rs.getInt("availableSlots"));
            m.put("status", rs.getString("status"));
            m.put("accommodation", rs.getString("accommodation"));
            m.put("transportation", rs.getString("transportation"));
            m.put("itinerary", rs.getString("itinerary"));
            // imageFile holds up to 5 file names separated by commas; the first one is the cover photo
            List<String> images = new ArrayList<String>();
            String f = rs.getString("imageFile");
            if (f != null) for (String s : f.split(",")) { s = s.trim(); if (!s.isEmpty()) images.add(s); }
            m.put("images", images);
            return m;
        }
    }

    // ------------------------------------------------------------------ tiny JSON writer

    static final class Json {
        private Json() { }

        static String write(Object o) { StringBuilder sb = new StringBuilder(); put(sb, o); return sb.toString(); }

        @SuppressWarnings("unchecked")
        private static void put(StringBuilder sb, Object o) {
            if (o == null) { sb.append("null"); }
            else if (o instanceof Number || o instanceof Boolean) { sb.append(o.toString()); }
            else if (o instanceof Map) {
                sb.append('{');
                boolean first = true;
                for (Map.Entry<String, Object> e : ((Map<String, Object>) o).entrySet()) {
                    if (!first) sb.append(',');
                    first = false;
                    str(sb, e.getKey()); sb.append(':'); put(sb, e.getValue());
                }
                sb.append('}');
            }
            else if (o instanceof Iterable) {
                sb.append('[');
                boolean first = true;
                for (Object x : (Iterable<Object>) o) { if (!first) sb.append(','); first = false; put(sb, x); }
                sb.append(']');
            }
            else { str(sb, o.toString()); }
        }

        private static void str(StringBuilder sb, String s) {
            sb.append('"');
            for (int i = 0; i < s.length(); i++) {
                char c = s.charAt(i);
                switch (c) {
                    case '"': sb.append("\\\""); break;
                    case '\\': sb.append("\\\\"); break;
                    case '\n': sb.append("\\n"); break;
                    case '\r': sb.append("\\r"); break;
                    case '\t': sb.append("\\t"); break;
                    default:
                        if (c < 0x20) sb.append(String.format("\\u%04x", (int) c));
                        else sb.append(c);
                }
            }
            sb.append('"');
        }
    }
}
