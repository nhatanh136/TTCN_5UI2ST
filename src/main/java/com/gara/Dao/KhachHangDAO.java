
package com.gara.Dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

import com.gara.Model.KhachHang;
import com.gara.util.DBConnection;

public class KhachHangDAO {

    // 1. Lay danh sach
    public List<KhachHang> getAllKhachHang() {
        List<KhachHang> ds = new ArrayList<>();
        String sql = "SELECT * FROM KhachHang ORDER BY MaKhachHang DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                KhachHang kh = new KhachHang();
                kh.setMaKhachHang(rs.getInt("MaKhachHang"));

                int maTK = rs.getInt("MaTaiKhoan");
                kh.setMaTaiKhoan(rs.wasNull() ? null : maTK);

                kh.setHoTen(rs.getString("HoTen"));
                kh.setSoDienThoai(rs.getString("SoDienThoai"));
                kh.setEmail(rs.getString("Email"));
                kh.setDiaChi(rs.getString("DiaChi"));
                ds.add(kh);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ds;
    }

    // 2. Them khach hang
    public boolean themKhachHang(KhachHang kh) {
        String sql = "INSERT INTO KhachHang "
                   + "(MaTaiKhoan, HoTen, SoDienThoai, Email, DiaChi) "
                   + "VALUES (?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            if (kh.getMaTaiKhoan() == null)
                ps.setNull(1, Types.INTEGER);
            else
                ps.setInt(1, kh.getMaTaiKhoan());

            ps.setString(2, kh.getHoTen());
            ps.setString(3, kh.getSoDienThoai());
            ps.setString(4, kh.getEmail());
            ps.setString(5, kh.getDiaChi());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 3. Cap nhat khach hang
    public boolean suaKhachHang(KhachHang kh) {
        String sql = "UPDATE KhachHang SET HoTen=?, "
                   + "SoDienThoai=?, Email=?, DiaChi=? "
                   + "WHERE MaKhachHang=?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, kh.getHoTen());
            ps.setString(2, kh.getSoDienThoai());
            ps.setString(3, kh.getEmail());
            ps.setString(4, kh.getDiaChi());
            ps.setInt(5, kh.getMaKhachHang());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 4. Xoa khach hang
    public boolean xoaKhachHang(int maKhachHang) {
        String sql = "DELETE FROM KhachHang WHERE MaKhachHang=?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maKhachHang);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 5. Tim kiem khach hang
    public List<KhachHang> timKhachHang(String tuKhoa) {
        List<KhachHang> ds = new ArrayList<>();
        String sql = "SELECT * FROM KhachHang "
                   + "WHERE HoTen LIKE ? OR SoDienThoai LIKE ? "
                   + "OR Email LIKE ? ORDER BY MaKhachHang DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            String key = "%" + tuKhoa + "%";
            ps.setString(1, key);
            ps.setString(2, key);
            ps.setString(3, key);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    KhachHang kh = new KhachHang();
                    kh.setMaKhachHang(rs.getInt("MaKhachHang"));

                    int maTK = rs.getInt("MaTaiKhoan");
                    kh.setMaTaiKhoan(rs.wasNull() ? null : maTK);

                    kh.setHoTen(rs.getString("HoTen"));
                    kh.setSoDienThoai(rs.getString("SoDienThoai"));
                    kh.setEmail(rs.getString("Email"));
                    kh.setDiaChi(rs.getString("DiaChi"));
                    ds.add(kh);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ds;
    }
}
