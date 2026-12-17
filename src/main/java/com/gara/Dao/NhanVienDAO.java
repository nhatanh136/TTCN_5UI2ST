
package com.gara.Dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

import com.gara.Model.NhanVien;
import com.gara.util.DBConnection;

public class NhanVienDAO {

    // MaChucVu = 1 la Ky thuat vien.
    // Tam giu de tuong thich voi cau truc CSDL hien tai.
    private static final int MA_CHUC_VU_KY_THUAT_VIEN = 1;

    private static final String SQL_DANH_SACH =
        "SELECT nv.MaNhanVien, nv.MaTaiKhoan, " +
        "nv.HoTen, nv.SoDienThoai, nv.Email, nv.DiaChi, " +
        "nv.NgayVaoLam, nv.TrangThai AS TrangThaiNhanVien, " +
        "tk.TenDangNhap, tk.TrangThai AS TrangThaiTaiKhoan " +
        "FROM nhanvien nv " +
        "INNER JOIN taikhoan tk ON nv.MaTaiKhoan = tk.MaTaiKhoan ";

    private NhanVien docNhanVien(ResultSet rs) throws SQLException {
        NhanVien nv = new NhanVien();

        nv.setMaNhanVien(rs.getInt("MaNhanVien"));
        nv.setMaTaiKhoan(rs.getInt("MaTaiKhoan"));
        nv.setTenDangNhap(rs.getString("TenDangNhap"));
        nv.setHoTen(rs.getString("HoTen"));
        nv.setSoDienThoai(rs.getString("SoDienThoai"));
        nv.setEmail(rs.getString("Email"));
        nv.setDiaChi(rs.getString("DiaChi"));
        nv.setNgayVaoLam(rs.getDate("NgayVaoLam"));
        nv.setTrangThai(rs.getString("TrangThaiNhanVien"));
        nv.setTrangThaiTaiKhoan(rs.getString("TrangThaiTaiKhoan"));

        return nv;
    }

    private boolean trangThaiHopLe(String trangThai) {
        return "Dang lam".equals(trangThai)
            || "Tam nghi".equals(trangThai)
            || "Nghi viec".equals(trangThai);
    }

    private boolean laTaiKhoanNhanVien(
            Connection conn, int maTaiKhoan) throws SQLException {

        String sql =
            "SELECT COUNT(*) " +
            "FROM taikhoan tk " +
            "INNER JOIN vaitro vt ON tk.MaVaiTro = vt.MaVaiTro " +
            "WHERE tk.MaTaiKhoan = ? " +
            "AND vt.TenVaiTro = 'NhanVien'";

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maTaiKhoan);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    // Dong bo ho so nhan vien sang bang kythuatvien.
    // Neu da co MaTaiKhoan thi cap nhat, neu chua co thi them moi.
    private void dongBoKyThuatVien(
            Connection conn,
            int maTaiKhoan,
            String hoTen,
            String soDienThoai,
            String trangThai) throws SQLException {

        String sqlTim =
            "SELECT MaKTV FROM kythuatvien WHERE MaTaiKhoan = ?";

        Integer maKTV = null;

        try (PreparedStatement ps = conn.prepareStatement(sqlTim)) {
            ps.setInt(1, maTaiKhoan);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    maKTV = rs.getInt("MaKTV");
                }
            }
        }

        if (maKTV != null) {
            String sqlSua =
                "UPDATE kythuatvien SET " +
                "HoTen = ?, SoDienThoai = ?, TrangThai = ? " +
                "WHERE MaTaiKhoan = ?";

            try (PreparedStatement ps = conn.prepareStatement(sqlSua)) {
                ps.setString(1, hoTen);
                ps.setString(2, soDienThoai);
                ps.setString(3, trangThai);
                ps.setInt(4, maTaiKhoan);
                ps.executeUpdate();
            }

        } else {
            String sqlThem =
                "INSERT INTO kythuatvien " +
                "(HoTen, SoDienThoai, ChuyenMon, TrangThai, MaTaiKhoan) " +
                "VALUES (?, ?, NULL, ?, ?)";

            try (PreparedStatement ps = conn.prepareStatement(sqlThem)) {
                ps.setString(1, hoTen);
                ps.setString(2, soDienThoai);
                ps.setString(3, trangThai);
                ps.setInt(4, maTaiKhoan);
                ps.executeUpdate();
            }
        }
    }

    public List<NhanVien> getAllNhanVien() {
        List<NhanVien> ds = new ArrayList<>();

        String sql = SQL_DANH_SACH +
            "ORDER BY nv.MaNhanVien DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                ds.add(docNhanVien(rs));
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return ds;
    }

    public List<NhanVien> timNhanVien(String tuKhoa) {
        List<NhanVien> ds = new ArrayList<>();

        String sql = SQL_DANH_SACH +
            "WHERE nv.HoTen LIKE ? " +
            "OR nv.SoDienThoai LIKE ? " +
            "OR nv.Email LIKE ? " +
            "OR tk.TenDangNhap LIKE ? " +
            "ORDER BY nv.MaNhanVien DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            String key = "%" +
                (tuKhoa == null ? "" : tuKhoa.trim()) + "%";

            for (int i = 1; i <= 4; i++) {
                ps.setString(i, key);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ds.add(docNhanVien(rs));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return ds;
    }

    public NhanVien getNhanVienById(int maNhanVien) {
        String sql = SQL_DANH_SACH +
            "WHERE nv.MaNhanVien = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maNhanVien);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return docNhanVien(rs);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return null;
    }

    // THEM NHAN VIEN VA DONG BO KY THUAT VIEN
    public boolean themNhanVien(NhanVien nv) {

        if (nv == null
                || nv.getMaTaiKhoan() <= 0
                || nv.getHoTen() == null
                || nv.getHoTen().trim().isEmpty()
                || nv.getSoDienThoai() == null
                || nv.getSoDienThoai().trim().isEmpty()) {
            return false;
        }

        String trangThai = nv.getTrangThai();

        if (trangThai == null || trangThai.trim().isEmpty()) {
            trangThai = "Dang lam";
        }

        if (!trangThaiHopLe(trangThai)) {
            return false;
        }

        String sql =
            "INSERT INTO nhanvien " +
            "(MaTaiKhoan, MaChucVu, HoTen, SoDienThoai, " +
            "Email, DiaChi, NgayVaoLam, TrangThai) " +
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {
                if (!laTaiKhoanNhanVien(conn, nv.getMaTaiKhoan())) {
                    conn.rollback();
                    return false;
                }

                String sqlKiemTra =
                    "SELECT COUNT(*) FROM nhanvien WHERE MaTaiKhoan = ?";

                try (PreparedStatement ps = conn.prepareStatement(sqlKiemTra)) {
                    ps.setInt(1, nv.getMaTaiKhoan());

                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next() && rs.getInt(1) > 0) {
                            conn.rollback();
                            return false;
                        }
                    }
                }

                String sqlChucVu =
                    "SELECT COUNT(*) FROM chucvu " +
                    "WHERE MaChucVu = ? AND TrangThai = 'Hoat dong'";

                try (PreparedStatement ps = conn.prepareStatement(sqlChucVu)) {
                    ps.setInt(1, MA_CHUC_VU_KY_THUAT_VIEN);

                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next() || rs.getInt(1) == 0) {
                            conn.rollback();
                            return false;
                        }
                    }
                }

                try (PreparedStatement ps = conn.prepareStatement(sql)) {

                    ps.setInt(1, nv.getMaTaiKhoan());
                    ps.setInt(2, MA_CHUC_VU_KY_THUAT_VIEN);
                    ps.setString(3, nv.getHoTen().trim());
                    ps.setString(4, nv.getSoDienThoai().trim());

                    if (nv.getEmail() == null
                            || nv.getEmail().trim().isEmpty()) {
                        ps.setNull(5, Types.VARCHAR);
                    } else {
                        ps.setString(5, nv.getEmail().trim());
                    }

                    if (nv.getDiaChi() == null
                            || nv.getDiaChi().trim().isEmpty()) {
                        ps.setNull(6, Types.VARCHAR);
                    } else {
                        ps.setString(6, nv.getDiaChi().trim());
                    }

                    if (nv.getNgayVaoLam() == null) {
                        ps.setNull(7, Types.DATE);
                    } else {
                        ps.setDate(7, nv.getNgayVaoLam());
                    }

                    ps.setString(8, trangThai);

                    if (ps.executeUpdate() <= 0) {
                        conn.rollback();
                        return false;
                    }
                }

                // Tao ho so ky thuat vien cung tai khoan.
                dongBoKyThuatVien(
                    conn,
                    nv.getMaTaiKhoan(),
                    nv.getHoTen().trim(),
                    nv.getSoDienThoai().trim(),
                    trangThai
                );

                conn.commit();
                return true;

            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // SUA THONG TIN VA DONG BO SANG KYTHUATVIEN
    public boolean suaNhanVien(NhanVien nv) {

        if (nv == null
                || nv.getMaNhanVien() <= 0
                || nv.getHoTen() == null
                || nv.getHoTen().trim().isEmpty()
                || nv.getSoDienThoai() == null
                || nv.getSoDienThoai().trim().isEmpty()) {
            return false;
        }

        String sql =
            "UPDATE nhanvien SET " +
            "HoTen = ?, SoDienThoai = ?, " +
            "Email = ?, DiaChi = ?, NgayVaoLam = ? " +
            "WHERE MaNhanVien = ?";

        try (Connection conn = DBConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {
                int maTaiKhoan;
                String trangThai;

                String sqlLay =
                    "SELECT MaTaiKhoan, TrangThai " +
                    "FROM nhanvien WHERE MaNhanVien = ?";

                try (PreparedStatement ps = conn.prepareStatement(sqlLay)) {
                    ps.setInt(1, nv.getMaNhanVien());

                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }

                        maTaiKhoan = rs.getInt("MaTaiKhoan");
                        trangThai = rs.getString("TrangThai");
                    }
                }

                try (PreparedStatement ps = conn.prepareStatement(sql)) {

                    ps.setString(1, nv.getHoTen().trim());
                    ps.setString(2, nv.getSoDienThoai().trim());

                    if (nv.getEmail() == null
                            || nv.getEmail().trim().isEmpty()) {
                        ps.setNull(3, Types.VARCHAR);
                    } else {
                        ps.setString(3, nv.getEmail().trim());
                    }

                    if (nv.getDiaChi() == null
                            || nv.getDiaChi().trim().isEmpty()) {
                        ps.setNull(4, Types.VARCHAR);
                    } else {
                        ps.setString(4, nv.getDiaChi().trim());
                    }

                    if (nv.getNgayVaoLam() == null) {
                        ps.setNull(5, Types.DATE);
                    } else {
                        ps.setDate(5, nv.getNgayVaoLam());
                    }

                    ps.setInt(6, nv.getMaNhanVien());

                    if (ps.executeUpdate() <= 0) {
                        conn.rollback();
                        return false;
                    }
                }

                dongBoKyThuatVien(
                    conn,
                    maTaiKhoan,
                    nv.getHoTen().trim(),
                    nv.getSoDienThoai().trim(),
                    trangThai
                );

                conn.commit();
                return true;

            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // CAP NHAT TRANG THAI CA HAI BANG
    public boolean capNhatTrangThaiNhanVien(
            int maNhanVien, String trangThai) {

        if (!trangThaiHopLe(trangThai)) {
            return false;
        }

        String sql =
            "UPDATE nhanvien SET TrangThai = ? " +
            "WHERE MaNhanVien = ?";

        try (Connection conn = DBConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {
                int maTaiKhoan;
                String hoTen;
                String soDienThoai;

                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setString(1, trangThai);
                    ps.setInt(2, maNhanVien);

                    if (ps.executeUpdate() <= 0) {
                        conn.rollback();
                        return false;
                    }
                }

                String sqlLay =
                    "SELECT MaTaiKhoan, HoTen, SoDienThoai " +
                    "FROM nhanvien WHERE MaNhanVien = ?";

                try (PreparedStatement ps = conn.prepareStatement(sqlLay)) {
                    ps.setInt(1, maNhanVien);

                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }

                        maTaiKhoan = rs.getInt("MaTaiKhoan");
                        hoTen = rs.getString("HoTen");
                        soDienThoai = rs.getString("SoDienThoai");
                    }
                }

                dongBoKyThuatVien(
                    conn,
                    maTaiKhoan,
                    hoTen,
                    soDienThoai,
                    trangThai
                );

                conn.commit();
                return true;

            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // KHOA HOAC MO KHOA TAI KHOAN DANG NHAP
    public boolean capNhatTrangThaiTaiKhoan(
            int maTaiKhoan, String trangThai) {

        if (!"Hoat dong".equals(trangThai)
                && !"Khoa".equals(trangThai)) {
            return false;
        }

        String sql =
            "UPDATE taikhoan SET TrangThai = ? " +
            "WHERE MaTaiKhoan = ? " +
            "AND MaVaiTro = (" +
            "SELECT MaVaiTro FROM vaitro WHERE TenVaiTro = 'NhanVien'" +
            ")";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, trangThai);
            ps.setInt(2, maTaiKhoan);

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}
