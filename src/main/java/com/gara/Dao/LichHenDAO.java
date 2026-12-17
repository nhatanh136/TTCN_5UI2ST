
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
    // 3. LAY DANH SACH DICH VU DANG AP DUNG
    // ==========================================

    public List<Map<String, Object>> getDanhSachDichVu()
            throws SQLException {

        List<Map<String, Object>> danhSach = new ArrayList<>();

        String sql = "SELECT MaDichVu, TenDichVu, MoTa, DonGia "
                   + "FROM dichvu "
                   + "WHERE TrangThai = 'Dang ap dung' "
                   + "ORDER BY MaDichVu ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Map<String, Object> dichVu = new LinkedHashMap<>();

                dichVu.put("maDichVu", rs.getInt("MaDichVu"));
                dichVu.put("tenDichVu", rs.getString("TenDichVu"));
                dichVu.put("moTa", rs.getString("MoTa"));
                dichVu.put("donGia", rs.getBigDecimal("DonGia"));

                danhSach.add(dichVu);
            }
        }

        return danhSach;
    }

    // ==========================================
    // 4. KIEM TRA DICH VU DANG AP DUNG
    // ==========================================

    public boolean kiemTraDichVu(int maDichVu)
            throws SQLException {

        String sql = "SELECT MaDichVu FROM dichvu "
                   + "WHERE MaDichVu = ? "
                   + "AND TrangThai = 'Dang ap dung'";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maDichVu);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    // ==========================================
    // 5. KHACH HANG DAT LICH HEN
    // ==========================================

    public boolean datLich(
            int maKhachHang,
            int maXe,
            int maDichVu,
            Date ngayHen,
            Time gioHen,
            String noiDung) throws SQLException {

        // Kiem tra xe co thuoc khach hang khong
        if (!kiemTraXeCuaKhachHang(maXe, maKhachHang)) {
            return false;
        }

        // Kiem tra dich vu co dang ap dung khong
        if (!kiemTraDichVu(maDichVu)) {
            return false;
        }

        String sql = "INSERT INTO lichhen "
                   + "(MaKhachHang, MaXe, MaDichVu, "
                   + "NgayHen, GioHen, NoiDung, TrangThai) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maKhachHang);
            ps.setInt(2, maXe);
            ps.setInt(3, maDichVu);
            ps.setDate(4, ngayHen);
            ps.setTime(5, gioHen);
            ps.setString(6, noiDung);
            ps.setString(7, "Cho xac nhan");

            return ps.executeUpdate() > 0;
        }
    }

    // ==========================================
    // 6. NHAN VIEN XEM TAT CA LICH HEN
    // ==========================================

    public List<Map<String, Object>> getDanhSachLichHen()
            throws SQLException {
        return getDanhSachLichHen(null);
    }

    // Loc danh sach theo the thong ke tren trang chu.
    // Ngay hom nay duoc tinh theo gio Viet Nam (UTC+07:00), khong phu thuoc timezone may chu MySQL.
    public List<Map<String, Object>> getDanhSachLichHen(String boLoc)
            throws SQLException {

        List<Map<String, Object>> danhSach = new ArrayList<>();

        String dieuKien = "";
        if ("cho-xac-nhan".equals(boLoc)) {
            dieuKien = "WHERE lh.TrangThai = 'Cho xac nhan' ";
        } else if ("hom-nay".equals(boLoc)) {
            dieuKien = "WHERE lh.NgayHen = DATE(CONVERT_TZ(UTC_TIMESTAMP(), '+00:00', '+07:00')) ";
        }

        String sql = "SELECT lh.MaLichHen, "
                   + "kh.HoTen, kh.SoDienThoai, "
                   + "xe.BienSoXe, xe.HangXe, xe.DongXe, "
                   + "dv.TenDichVu, "
                   + "lh.NgayHen, lh.GioHen, "
                   + "lh.NoiDung, lh.TrangThai "
                   + "FROM lichhen lh "
                   + "JOIN khachhang kh "
                   + "ON lh.MaKhachHang = kh.MaKhachHang "
                   + "JOIN xeoto xe "
                   + "ON lh.MaXe = xe.MaXe "
                   + "LEFT JOIN dichvu dv "
                   + "ON lh.MaDichVu = dv.MaDichVu "
                   + dieuKien
                   + "ORDER BY lh.NgayHen ASC, lh.GioHen ASC, lh.MaLichHen DESC";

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
                lichHen.put("tenDichVu", rs.getString("TenDichVu"));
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
    // 7. KHACH HANG XEM LICH HEN CUA MINH
    // ==========================================

    public List<Map<String, Object>> getDanhSachLichHenCuaKhachHang(
            int maKhachHang) throws SQLException {

        List<Map<String, Object>> danhSach = new ArrayList<>();

        String sql = "SELECT lh.MaLichHen, "
                   + "xe.BienSoXe, xe.HangXe, xe.DongXe, "
                   + "dv.TenDichVu, "
                   + "lh.NgayHen, lh.GioHen, "
                   + "lh.NoiDung, lh.TrangThai "
                   + "FROM lichhen lh "
                   + "JOIN xeoto xe ON lh.MaXe = xe.MaXe "
                   + "LEFT JOIN dichvu dv "
                   + "ON lh.MaDichVu = dv.MaDichVu "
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
                    lichHen.put("tenDichVu", rs.getString("TenDichVu"));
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
    // 8. CAP NHAT TRANG THAI LICH HEN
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
