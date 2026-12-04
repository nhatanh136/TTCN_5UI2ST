
package com.gara.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    private static final String URL =
        "jdbc:mysql://localhost:3306/QuanLyGara?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Ho_Chi_Minh&characterEncoding=UTF-8";

    private static final String USER = "gara_app";

    // Lay mat khau tu bien moi truong Windows
    private static final String PASSWORD =
        System.getenv("GARA_DB_PASSWORD");

    public static Connection getConnection() throws SQLException {

        if (PASSWORD == null || PASSWORD.isEmpty()) {
            throw new SQLException("Chua cau hinh GARA_DB_PASSWORD!");
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("Khong tim thay MySQL JDBC Driver!", e);
        }

        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
