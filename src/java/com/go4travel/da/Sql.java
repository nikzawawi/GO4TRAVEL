package com.go4travel.da;

import java.sql.*;

/** Small null-safe JDBC helpers shared by the DA classes (works on Derby and MySQL). */
final class Sql {
    private Sql() { }
    static void str(PreparedStatement ps, int i, String v) throws SQLException { if (v == null) ps.setNull(i, Types.VARCHAR); else ps.setString(i, v); }
    static void date(PreparedStatement ps, int i, java.sql.Date v) throws SQLException { if (v == null) ps.setNull(i, Types.DATE); else ps.setDate(i, v); }
    static void ts(PreparedStatement ps, int i, Timestamp v) throws SQLException { if (v == null) ps.setNull(i, Types.TIMESTAMP); else ps.setTimestamp(i, v); }
    static int key(PreparedStatement ps) throws SQLException { try (ResultSet k = ps.getGeneratedKeys()) { return k.next() ? k.getInt(1) : 0; } }
}
