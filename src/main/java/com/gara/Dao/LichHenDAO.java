
package com.gara.Dao;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Time;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import com.gara.Model.XeOTo;
import com.gara.util.DBConnection;

public class LichHenDAO {

    // ==========================================
    // 1. LAY DANH SACH XE CUA KHACH HANG
    // ==========================================

    public List<XeOTo> getDanhSachXe(int maKhachHang)
            throws SQLException {

        List<XeOTo> danhSach = new ArrayList<>();

        String sql = "SELECT MaXe, MaKhachHang, BienSoXe, "
                   + "HangXe, DongXe, NamSanXuat, SoKhung "
                   + "FROM xeoto WHERE MaKhachHang = ?";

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

                    xe.setSoKhung(rs.getString("SoKhung"));

                    danhSach.add(xe);
                }
            }
        }

        return danhSach;
    }

    // ==========================================
    // 2. KIEM TRA XE THUOC KHACH HANG
    // ==========================================

    public boolean kiemTraXeCuaKhachHang(
            int maXe, int maKhachHang) throws SQLException {

        String sql = "SELECT MaXe FROM xeoto "
                   + "WHERE MaXe = ? AND MaKhachHang = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maXe);
            ps.setInt(2, maKhachHang);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    // ==========================================
    // 3. KHACH HANG DAT LICH HEN
    // ==========================================

    public boolean datLich(
            int maKhachHang,
            int maXe,
            Date ngayHen,
            Time gioHen,
            String noiDung) throws SQLException {

        if (!kiemTraXeCuaKhachHang(maXe, maKhachHang)) {
            return false;
        }

        String sql = "INSERT INTO lichhen "
                   + "(MaKhachHang, MaXe, NgayHen, GioHen, "
                   + "NoiDung, TrangThai) "
                   + "VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maKhachHang);
            ps.setInt(2, maXe);
            ps.setDate(3, ngayHen);
            ps.setTime(4, gioHen);
            ps.setString(5, noiDung);
            ps.setString(6, "Cho xac nhan");

            return ps.executeUpdate() > 0;
        }
    }

    // ==========================================
    // 4. NHAN VIEN XEM TAT CA LICH HEN
    // ==========================================

    public List<Map<String, Object>> getDanhSachLichHen()
            throws SQLException {

        List<Map<String, Object>> danhSach = new ArrayList<>();

        String sql = "SELECT lh.MaLichHen, "
                   + "kh.HoTen, kh.SoDienThoai, "
                   + "xe.BienSoXe, xe.HangXe, xe.DongXe, "
                   + "lh.NgayHen, lh.GioHen, "
                   + "lh.NoiDung, lh.TrangThai "
                   + "FROM lichhen lh "
                   + "JOIN khachhang kh "
                   + "ON lh.MaKhachHang = kh.MaKhachHang "
                   + "JOIN xeoto xe "
                   + "ON lh.MaXe = xe.MaXe "
                   + "ORDER BY lh.MaLichHen DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Map<String, Object> lichHen = new LinkedHashMap<>();

                lichHen.put("maLichHen", rs.getInt("MaLichHen"));
                lichHen.put("hoTen", rs.getString("HoTen"));
                lichHen.put("soDienThoai", rs.getString("SoDienThoai"));
                lichHen.put("bienSoXe", rs.getString("BienSoXe"));
                lichHen.put("hangXe", rs.getString("HangXe"));
                lichHen.put("dongXe", rs.getString("DongXe"));
                lichHen.put("ngayHen", rs.getDate("NgayHen"));
                lichHen.put("gioHen", rs.getTime("GioHen"));
                lichHen.put("noiDung", rs.getString("NoiDung"));
                lichHen.put("trangThai", rs.getString("TrangThai"));

                danhSach.add(lichHen);
            }
        }

        return danhSach;
    }

    // ==========================================
    // 5. KHACH HANG XEM LICH HEN CUA MINH
    // ==========================================

    public List<Map<String, Object>> getDanhSachLichHenCuaKhachHang(
            int maKhachHang) throws SQLException {

        List<Map<String, Object>> danhSach = new ArrayList<>();

        String sql = "SELECT lh.MaLichHen, "
                   + "xe.BienSoXe, xe.HangXe, xe.DongXe, "
                   + "lh.NgayHen, lh.GioHen, "
                   + "lh.NoiDung, lh.TrangThai "
                   + "FROM lichhen lh "
                   + "JOIN xeoto xe ON lh.MaXe = xe.MaXe "
                   + "WHERE lh.MaKhachHang = ? "
                   + "ORDER BY lh.MaLichHen DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maKhachHang);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> lichHen = new LinkedHashMap<>();

                    lichHen.put("maLichHen", rs.getInt("MaLichHen"));
                    lichHen.put("bienSoXe", rs.getString("BienSoXe"));
                    lichHen.put("hangXe", rs.getString("HangXe"));
                    lichHen.put("dongXe", rs.getString("DongXe"));
                    lichHen.put("ngayHen", rs.getDate("NgayHen"));
                    lichHen.put("gioHen", rs.getTime("GioHen"));
                    lichHen.put("noiDung", rs.getString("NoiDung"));
                    lichHen.put("trangThai", rs.getString("TrangThai"));

                    danhSach.add(lichHen);
                }
            }
        }

        return danhSach;
    }

    // ==========================================
    // 6. NHAN VIEN XAC NHAN HOAC TU CHOI LICH HEN
    // ==========================================

    public boolean capNhatTrangThai(
            int maLichHen, String trangThai) throws SQLException {

        if (!"Da xac nhan".equals(trangThai)
                && !"Da huy".equals(trangThai)) {
            return false;
        }

        String sql = "UPDATE lichhen "
                   + "SET TrangThai = ? "
                   + "WHERE MaLichHen = ? "
                   + "AND TrangThai = 'Cho xac nhan'";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, trangThai);
            ps.setInt(2, maLichHen);

            return ps.executeUpdate() > 0;
        }
    }
}
