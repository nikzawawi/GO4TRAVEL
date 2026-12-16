package com.go4travel.da;

import com.go4travel.connection.DBConnection;
import com.go4travel.domain.*;
import java.sql.*;
import java.util.*;

/** SDD_PKG_309 TripDetailsDA - itinerary notes of a package. */
public class TripDetailsDA {
    public static TripDetails readByPackage(int packageID) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("SELECT * FROM TripDetails WHERE packageID = ?")) {
            ps.setInt(1, packageID);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;
                TripDetails d = new TripDetails();
                d.setDetailsID(rs.getInt("detailsID")); d.setPackageName(rs.getString("packageName")); d.setDestination(rs.getString("destination"));
                d.setNotes(rs.getString("notes")); d.setPackageID(rs.getInt("packageID"));
                return d;
            }
        } finally { DBConnection.release(con); }
    }
    /** Insert or update the notes of a package. */
    public static void saveNotes(int packageID, String packageName, String destination, String notes) throws SQLException {
        TripDetails d = readByPackage(packageID);
        Connection con = DBConnection.getConnection();
        try {
            if (d == null) {
                try (PreparedStatement ps = con.prepareStatement("INSERT INTO TripDetails (packageName, destination, notes, packageID) VALUES (?,?,?,?)")) {
                    Sql.str(ps, 1, packageName); Sql.str(ps, 2, destination); Sql.str(ps, 3, notes); ps.setInt(4, packageID); ps.executeUpdate();
                }
            } else {
                try (PreparedStatement ps = con.prepareStatement("UPDATE TripDetails SET notes = ? WHERE packageID = ?")) {
                    Sql.str(ps, 1, notes); ps.setInt(2, packageID); ps.executeUpdate();
                }
            }
        } finally { DBConnection.release(con); }
    }
}
