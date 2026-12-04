
package com.gara.util;

import java.sql.Connection;
import java.sql.SQLException;

public class TestDB {

    public static void main(String[] args) {

        try {
            Connection conn = DBConnection.getConnection();

            System.out.println("Ket noi MySQL thanh cong!");
            System.out.println("Ten database: " + conn.getCatalog());

            conn.close();

        } catch (SQLException e) {
            System.out.println("Ket noi MySQL that bai!");
            e.printStackTrace();
        }
    }
}
