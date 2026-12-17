
package com.gara.Dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

import com.gara.Model.XeOTo;
import com.gara.util.DBConnection;

public class XeOToDAO {

    // Tim ma khach hang theo tai khoan dang dang nhap
    public int getMaKhachHang(int maTaiKhoan) {

        String sql = "SELECT MaKhachHang FROM KhachHang WHERE MaTaiKhoan = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maTaiKhoan);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return rs.getInt("MaKhachHang");
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return -1;
    }



    // Kiem tra khach hang da dang ky it nhat mot xe hay chua
    public boolean coXeDangKy(int maKhachHang) {
        String sql = "SELECT 1 FROM XeOTo WHERE MaKhachHang = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maKhachHang);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Them xe moi
    public boolean themXe(XeOTo xe) {

        String sql = "INSERT INTO XeOTo "
                   + "(MaKhachHang, BienSoXe, HangXe, DongXe, NamSanXuat, SoKhung) "
                   + "VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, xe.getMaKhachHang());
            ps.setString(2, xe.getBienSoXe());
            ps.setString(3, xe.getHangXe());
            ps.setString(4, xe.getDongXe());

            if (xe.getNamSanXuat() == null) {
                ps.setNull(5, Types.INTEGER);
            } else {
                ps.setInt(5, xe.getNamSanXuat());
            }

            // Khong yeu cau khach hang nhap so khung
            ps.setString(6, "");

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }


    // Lay danh sach xe cua mot khach hang
    public List<XeOTo> getDanhSachXe(int maKhachHang) {

        List<XeOTo> danhSachXe = new ArrayList<>();

        String sql = "SELECT MaXe, MaKhachHang, BienSoXe, HangXe, "
                   + "DongXe, NamSanXuat "
                   + "FROM XeOTo "
                   + "WHERE MaKhachHang = ? "
                   + "ORDER BY MaXe DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maKhachHang);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    XeOTo xe = new XeOTo();

                    xe.setMaXe(rs.getInt("MaXe"));
                    xe.setMaKhachHang(rs.getInt("MaKhachHang"));
                    xe.setBienSoXe(rs.getString("BienSoXe"));
                    xe.setHangXe(rs.getString("HangXe"));
                    xe.setDongXe(rs.getString("DongXe"));

                    int namSanXuat = rs.getInt("NamSanXuat");

                    if (rs.wasNull()) {
                        xe.setNamSanXuat(null);
                    } else {
                        xe.setNamSanXuat(namSanXuat);
                    }

                    danhSachXe.add(xe);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return danhSachXe;
    }

}
