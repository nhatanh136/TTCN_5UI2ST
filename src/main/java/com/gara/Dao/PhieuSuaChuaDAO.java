
package com.gara.Dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import com.gara.util.DBConnection;

public class PhieuSuaChuaDAO {

    // =========================================================
    // 1. LẤY THÔNG TIN LỊCH HẸN ĐÃ XÁC NHẬN
    // =========================================================

    public Map<String, Object> getThongTinLichHenDaXacNhan(int maLichHen)
            throws SQLException {

        String sql =
            "SELECT lh.MaLichHen, lh.MaKhachHang, lh.MaXe, " +
            "lh.MaDichVu, lh.NgayHen, lh.GioHen, lh.NoiDung, " +
            "lh.TrangThai, kh.HoTen, kh.SoDienThoai, " +
            "xe.BienSoXe, xe.HangXe, xe.DongXe, " +
            "dv.TenDichVu, dv.DonGia " +
            "FROM lichhen lh " +
            "JOIN khachhang kh ON lh.MaKhachHang = kh.MaKhachHang " +
            "JOIN xeoto xe ON lh.MaXe = xe.MaXe " +
            "LEFT JOIN dichvu dv ON lh.MaDichVu = dv.MaDichVu " +
            "WHERE lh.MaLichHen = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maLichHen);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Map<String, Object> data = new LinkedHashMap<>();

                    data.put("maLichHen", rs.getInt("MaLichHen"));
                    data.put("maKhachHang", rs.getInt("MaKhachHang"));
                    data.put("maXe", rs.getInt("MaXe"));
                    data.put("maDichVu", rs.getObject("MaDichVu"));

                    data.put("hoTen", rs.getString("HoTen"));
                    data.put("soDienThoai", rs.getString("SoDienThoai"));

                    data.put("bienSoXe", rs.getString("BienSoXe"));
                    data.put("hangXe", rs.getString("HangXe"));
                    data.put("dongXe", rs.getString("DongXe"));

                    data.put("tenDichVu", rs.getString("TenDichVu"));
                    data.put("donGia", rs.getBigDecimal("DonGia"));

                    data.put("ngayHen", rs.getDate("NgayHen"));
                    data.put("gioHen", rs.getTime("GioHen"));
                    data.put("noiDung", rs.getString("NoiDung"));
                    data.put("trangThai", rs.getString("TrangThai"));

                    return data;
                }
            }
        }

        return null;
    }

    // =========================================================
    // 2. KIỂM TRA LỊCH HẸN ĐÃ CÓ PHIẾU SỬA CHỮA CHƯA
    // =========================================================

    public Integer getMaPhieuTheoLichHen(int maLichHen)
            throws SQLException {

        String sql =
            "SELECT MaPhieuSC FROM phieusuachua WHERE MaLichHen = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maLichHen);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("MaPhieuSC");
                }
            }
        }

        return null;
    }

    // =========================================================
    // 3. TẠO PHIẾU SỬA CHỮA TỪ LỊCH HẸN
    // BỔ SUNG NGÀY HẸN TRẢ XE
    // =========================================================

    public int taoPhieuTuLichHen(
            int maLichHen,
            java.sql.Date ngayHenTraXe) throws SQLException {

        if (maLichHen <= 0) {
            throw new SQLException("Mã lịch hẹn không hợp lệ.");
        }

        if (ngayHenTraXe == null) {
            throw new SQLException("Vui lòng chọn ngày hẹn trả xe.");
        }

        if (ngayHenTraXe.toLocalDate().isBefore(
                java.time.LocalDate.now())) {
            throw new SQLException("Ngày hẹn trả xe không được ở quá khứ.");
        }

        String sqlLayLichHen =
            "SELECT MaKhachHang, MaXe, MaDichVu, NoiDung, TrangThai " +
            "FROM lichhen WHERE MaLichHen = ? FOR UPDATE";

        String sqlTaoPhieu =
            "INSERT INTO phieusuachua " +
            "(MaKhachHang, MaXe, MaLichHen, NgayHenTraXe, " +
            "TinhTrangBanDau, YeuCauSuaChua, TrangThai) " +
            "VALUES (?, ?, ?, ?, ?, ?, ?)";

        String sqlThemDichVu =
            "INSERT INTO chitietsuachua " +
            "(MaPhieuSC, MaDichVu, SoLuong, DonGia, ThanhTien) " +
            "VALUES (?, ?, 1, 0, 0)";

        try (Connection conn = DBConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {
                int maKhachHang;
                int maXe;
                Integer maDichVu = null;
                String noiDung;
                String trangThai;

                try (PreparedStatement ps =
                         conn.prepareStatement(sqlLayLichHen)) {

                    ps.setInt(1, maLichHen);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (!rs.next()) {
                            throw new SQLException(
                                "Không tìm thấy lịch hẹn."
                            );
                        }

                        maKhachHang = rs.getInt("MaKhachHang");
                        maXe = rs.getInt("MaXe");

                        Object dichVu = rs.getObject("MaDichVu");

                        if (dichVu != null) {
                            maDichVu = ((Number) dichVu).intValue();
                        }

                        noiDung = rs.getString("NoiDung");
                        trangThai = rs.getString("TrangThai");
                    }
                }

                if (!"Da xac nhan".equals(trangThai)) {
                    throw new SQLException(
                        "Chỉ được lập phiếu từ lịch hẹn đã xác nhận."
                    );
                }

                Integer maPhieuCu = null;

                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT MaPhieuSC FROM phieusuachua " +
                        "WHERE MaLichHen = ?")) {

                    ps.setInt(1, maLichHen);

                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            maPhieuCu = rs.getInt("MaPhieuSC");
                        }
                    }
                }

                if (maPhieuCu != null) {
                    conn.commit();
                    return maPhieuCu;
                }

                int maPhieuMoi;

                try (PreparedStatement ps = conn.prepareStatement(
                        sqlTaoPhieu,
                        Statement.RETURN_GENERATED_KEYS)) {

                    ps.setInt(1, maKhachHang);
                    ps.setInt(2, maXe);
                    ps.setInt(3, maLichHen);
                    ps.setDate(4, ngayHenTraXe);
                    ps.setString(5, "Chưa kiểm tra thực tế");
                    ps.setString(6, noiDung == null ? "" : noiDung);
                    ps.setString(7, "Moi tiep nhan");

                    ps.executeUpdate();

                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (!rs.next()) {
                            throw new SQLException(
                                "Không lấy được mã phiếu sửa chữa."
                            );
                        }

                        maPhieuMoi = rs.getInt(1);
                    }
                }

                // Ghi nhận dịch vụ khách hàng đã chọn khi đặt lịch.
                // Không đưa dịch vụ này vào báo giá lần nữa.
                if (maDichVu != null) {

                    try (PreparedStatement ps =
                             conn.prepareStatement(sqlThemDichVu)) {

                        ps.setInt(1, maPhieuMoi);
                        ps.setInt(2, maDichVu);

                        ps.executeUpdate();
                    }
                }

                conn.commit();
                return maPhieuMoi;

            } catch (SQLException | RuntimeException e) {

                conn.rollback();
                throw e;

            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    // =========================================================
    // 4. CẬP NHẬT TÌNH TRẠNG XE SAU KHI KIỂM TRA
    // =========================================================

    public boolean capNhatTinhTrangBanDau(
            int maPhieuSC,
            String tinhTrang) throws SQLException {

        if (tinhTrang == null || tinhTrang.trim().isEmpty()) {
            throw new SQLException(
                "Vui lòng nhập tình trạng xe sau kiểm tra."
            );
        }

        String sql =
            "UPDATE phieusuachua SET TinhTrangBanDau = ? " +
            "WHERE MaPhieuSC = ? AND TrangThai = 'Moi tiep nhan'";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, tinhTrang.trim());
            ps.setInt(2, maPhieuSC);

            return ps.executeUpdate() > 0;
        }
    }

    // =========================================================
    // 5. TẠO HOẶC CẬP NHẬT BÁO GIÁ
    // =========================================================

    public int taoHoacCapNhatBaoGia(
            int maPhieuSC,
            String ghiChu,
            List<Map<String, Object>> danhSachHang)
            throws SQLException {

        if (danhSachHang == null || danhSachHang.isEmpty()) {
            throw new SQLException(
                "Báo giá phải có ít nhất một công việc hoặc phụ tùng."
            );
        }

        try (Connection conn = DBConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {
                String trangThaiPhieu;

                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT TrangThai FROM phieusuachua " +
                        "WHERE MaPhieuSC = ? FOR UPDATE")) {

                    ps.setInt(1, maPhieuSC);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (!rs.next()) {
                            throw new SQLException(
                                "Không tìm thấy phiếu sửa chữa."
                            );
                        }

                        trangThaiPhieu = rs.getString("TrangThai");
                    }
                }

                if (!"Moi tiep nhan".equals(trangThaiPhieu)
                        && !"Cho duyet bao gia".equals(trangThaiPhieu)) {

                    throw new SQLException(
                        "Phiếu không ở trạng thái được phép lập hoặc sửa báo giá."
                    );
                }

                Integer maBaoGia = null;
                String trangThaiBaoGia = null;

                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT MaBaoGia, TrangThai FROM baogia " +
                        "WHERE MaPhieuSC = ? FOR UPDATE")) {

                    ps.setInt(1, maPhieuSC);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (rs.next()) {
                            maBaoGia = rs.getInt("MaBaoGia");
                            trangThaiBaoGia = rs.getString("TrangThai");
                        }
                    }
                }

                if ("Da dong y".equals(trangThaiBaoGia)) {
                    throw new SQLException(
                        "Báo giá đã được khách hàng đồng ý, không thể chỉnh sửa."
                    );
                }

                if (maBaoGia == null) {

                    String sql =
                        "INSERT INTO baogia " +
                        "(MaPhieuSC, NgayBaoGia, TongTien, TrangThai, GhiChu) " +
                        "VALUES (?, CURRENT_TIMESTAMP, 0, 'Cho duyet bao gia', ?)";

                    try (PreparedStatement ps = conn.prepareStatement(
                            sql, Statement.RETURN_GENERATED_KEYS)) {

                        ps.setInt(1, maPhieuSC);
                        ps.setString(2, ghiChu);

                        ps.executeUpdate();

                        try (ResultSet rs = ps.getGeneratedKeys()) {

                            if (!rs.next()) {
                                throw new SQLException(
                                    "Không tạo được báo giá."
                                );
                            }

                            maBaoGia = rs.getInt(1);
                        }
                    }

                } else {

                    try (PreparedStatement ps = conn.prepareStatement(
                            "DELETE FROM chitietbaogia WHERE MaBaoGia = ?")) {

                        ps.setInt(1, maBaoGia);
                        ps.executeUpdate();
                    }

                    try (PreparedStatement ps = conn.prepareStatement(
                            "UPDATE baogia SET NgayBaoGia = CURRENT_TIMESTAMP, " +
                            "NgayDuyet = NULL, TongTien = 0, " +
                            "TrangThai = 'Cho duyet bao gia', GhiChu = ? " +
                            "WHERE MaBaoGia = ?")) {

                        ps.setString(1, ghiChu);
                        ps.setInt(2, maBaoGia);

                        ps.executeUpdate();
                    }
                }

                BigDecimal tongTien = BigDecimal.ZERO;

                for (Map<String, Object> hang : danhSachHang) {

                    if (hang == null) {
                        throw new SQLException(
                            "Dữ liệu hàng trong báo giá không hợp lệ."
                        );
                    }

                    String loaiHang =
                        String.valueOf(hang.get("loaiHang"));

                    BigDecimal soLuong =
                        laySoLuong(hang.get("soLuong"));

                    if (soLuong.compareTo(BigDecimal.ZERO) <= 0) {
                        throw new SQLException(
                            "Số lượng phải lớn hơn 0."
                        );
                    }

                    String tenHang;
                    String donViTinh;
                    BigDecimal donGia;

                    Integer maCongViec = null;
                    Integer maPhuTung = null;

                    if ("Tien cong".equals(loaiHang)) {

                        maCongViec =
                            layMaHang(hang.get("maCongViec"));

                        String sql =
                            "SELECT TenCongViec, DonViTinh, DonGia, TrangThai " +
                            "FROM congviecsuachua WHERE MaCongViec = ?";

                        try (PreparedStatement ps =
                                 conn.prepareStatement(sql)) {

                            ps.setInt(1, maCongViec);

                            try (ResultSet rs = ps.executeQuery()) {

                                if (!rs.next()) {
                                    throw new SQLException(
                                        "Không tìm thấy công việc sửa chữa."
                                    );
                                }

                                if (!"Dang ap dung".equals(
                                        rs.getString("TrangThai"))) {

                                    throw new SQLException(
                                        "Công việc này đã ngừng áp dụng."
                                    );
                                }

                                tenHang = rs.getString("TenCongViec");
                                donViTinh = rs.getString("DonViTinh");
                                donGia = rs.getBigDecimal("DonGia");
                            }
                        }

                    } else if ("Phu tung".equals(loaiHang)) {

                        maPhuTung =
                            layMaHang(hang.get("maPhuTung"));

                        String sql =
                            "SELECT TenPhuTung, DonViTinh, DonGia " +
                            "FROM phutung WHERE MaPhuTung = ?";

                        try (PreparedStatement ps =
                                 conn.prepareStatement(sql)) {

                            ps.setInt(1, maPhuTung);

                            try (ResultSet rs = ps.executeQuery()) {

                                if (!rs.next()) {
                                    throw new SQLException(
                                        "Không tìm thấy phụ tùng."
                                    );
                                }

                                tenHang = rs.getString("TenPhuTung");
                                donViTinh = rs.getString("DonViTinh");
                                donGia = rs.getBigDecimal("DonGia");
                            }
                        }

                    } else {

                        throw new SQLException(
                            "Loại hàng không hợp lệ."
                        );
                    }

                    if (donGia == null
                            || donGia.compareTo(BigDecimal.ZERO) < 0) {

                        throw new SQLException(
                            "Đơn giá trong danh mục không hợp lệ."
                        );
                    }

                    BigDecimal thanhTien = donGia.multiply(soLuong);
                    tongTien = tongTien.add(thanhTien);

                    String sqlChiTiet =
                        "INSERT INTO chitietbaogia " +
                        "(MaBaoGia, LoaiHang, MaDichVu, MaPhuTung, MaCongViec, " +
                        "TenHang, DonViTinh, SoLuong, DonGia, ThanhTien) " +
                        "VALUES (?, ?, NULL, ?, ?, ?, ?, ?, ?, ?)";

                    try (PreparedStatement ps =
                             conn.prepareStatement(sqlChiTiet)) {

                        ps.setInt(1, maBaoGia);
                        ps.setString(2, loaiHang);

                        if (maPhuTung == null) {
                            ps.setNull(3, java.sql.Types.INTEGER);
                        } else {
                            ps.setInt(3, maPhuTung);
                        }

                        if (maCongViec == null) {
                            ps.setNull(4, java.sql.Types.INTEGER);
                        } else {
                            ps.setInt(4, maCongViec);
                        }

                        ps.setString(5, tenHang);
                        ps.setString(6, donViTinh);
                        ps.setBigDecimal(7, soLuong);
                        ps.setBigDecimal(8, donGia);
                        ps.setBigDecimal(9, thanhTien);

                        ps.executeUpdate();
                    }
                }

                try (PreparedStatement ps = conn.prepareStatement(
                        "UPDATE baogia SET TongTien = ? WHERE MaBaoGia = ?")) {

                    ps.setBigDecimal(1, tongTien);
                    ps.setInt(2, maBaoGia);

                    ps.executeUpdate();
                }

                try (PreparedStatement ps = conn.prepareStatement(
                        "UPDATE phieusuachua SET TrangThai = 'Cho duyet bao gia' " +
                        "WHERE MaPhieuSC = ?")) {

                    ps.setInt(1, maPhieuSC);
                    ps.executeUpdate();
                }

                conn.commit();
                return maBaoGia;

            } catch (SQLException | RuntimeException e) {

                conn.rollback();
                throw e;

            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    // =========================================================
    // 6. CHUYỂN ĐỔI SỐ LƯỢNG
    // =========================================================

    private BigDecimal laySoLuong(Object giaTri)
            throws SQLException {

        if (giaTri == null) {
            throw new SQLException("Vui lòng nhập số lượng.");
        }

        try {

            BigDecimal soLuong;

            if (giaTri instanceof BigDecimal) {
                soLuong = (BigDecimal) giaTri;
            } else {
                soLuong = new BigDecimal(String.valueOf(giaTri));
            }

            return soLuong;

        } catch (NumberFormatException e) {

            throw new SQLException("Số lượng không hợp lệ.");
        }
    }

    // =========================================================
    // 7. CHUYỂN ĐỔI MÃ CÔNG VIỆC / PHỤ TÙNG
    // =========================================================

    private int layMaHang(Object giaTri)
            throws SQLException {

        if (giaTri == null) {
            throw new SQLException(
                "Thiếu mã công việc hoặc mã phụ tùng."
            );
        }

        try {

            int ma = Integer.parseInt(String.valueOf(giaTri));

            if (ma <= 0) {
                throw new NumberFormatException();
            }

            return ma;

        } catch (NumberFormatException e) {

            throw new SQLException(
                "Mã công việc hoặc phụ tùng không hợp lệ."
            );
        }
    }

    // =========================================================
    // 8. LẤY THÔNG TIN BÁO GIÁ THEO PHIẾU
    // =========================================================

    public Map<String, Object> getThongTinBaoGiaTheoPhieu(
            int maPhieuSC) throws SQLException {

        String sql =
            "SELECT MaBaoGia, MaPhieuSC, NgayBaoGia, NgayDuyet, " +
            "TongTien, TrangThai, GhiChu " +
            "FROM baogia WHERE MaPhieuSC = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maPhieuSC);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    Map<String, Object> item = new LinkedHashMap<>();

                    item.put("maBaoGia", rs.getInt("MaBaoGia"));
                    item.put("maPhieuSC", rs.getInt("MaPhieuSC"));
                    item.put("ngayBaoGia", rs.getTimestamp("NgayBaoGia"));
                    item.put("ngayDuyet", rs.getTimestamp("NgayDuyet"));
                    item.put("tongTien", rs.getBigDecimal("TongTien"));
                    item.put("trangThai", rs.getString("TrangThai"));
                    item.put("ghiChu", rs.getString("GhiChu"));

                    return item;
                }
            }
        }

        return null;
    }

    // =========================================================
    // 9. LẤY CHI TIẾT BÁO GIÁ
    // =========================================================

    public List<Map<String, Object>> getChiTietBaoGia(
            int maBaoGia) throws SQLException {

        List<Map<String, Object>> danhSach = new ArrayList<>();

        String sql =
            "SELECT MaChiTietBaoGia, LoaiHang, TenHang, DonViTinh, " +
            "SoLuong, DonGia, ThanhTien " +
            "FROM chitietbaogia WHERE MaBaoGia = ? " +
            "ORDER BY MaChiTietBaoGia";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maBaoGia);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> item = new LinkedHashMap<>();

                    item.put("maChiTietBaoGia", rs.getInt("MaChiTietBaoGia"));
                    item.put("loaiHang", rs.getString("LoaiHang"));
                    item.put("tenHang", rs.getString("TenHang"));
                    item.put("donViTinh", rs.getString("DonViTinh"));
                    item.put("soLuong", rs.getBigDecimal("SoLuong"));
                    item.put("donGia", rs.getBigDecimal("DonGia"));
                    item.put("thanhTien", rs.getBigDecimal("ThanhTien"));

                    danhSach.add(item);
                }
            }
        }

        return danhSach;
    }

    // =========================================================
    // 10. DANH SÁCH PHIẾU SỬA CHỮA CHO NHÂN VIÊN
    // BỔ SUNG NGÀY HẸN TRẢ XE
    // =========================================================

    public List<Map<String, Object>> getDanhSachPhieuSuaChua()
            throws SQLException {

        List<Map<String, Object>> danhSach = new ArrayList<>();

        String sql =
            "SELECT p.MaPhieuSC, p.MaLichHen, p.NgayTiepNhan, " +
            "p.NgayHenTraXe, p.TinhTrangBanDau, p.YeuCauSuaChua, p.TrangThai, " +
            "kh.HoTen, kh.SoDienThoai, " +
            "xe.BienSoXe, xe.HangXe, xe.DongXe, " +
            "COALESCE(hd.MaHoaDon,0) AS MaHoaDon, " +
            "COALESCE(hd.TrangThai,'Chua thanh toan') AS TrangThaiThanhToan, " +
            "COALESCE((SELECT SUM(tt.SoTien) FROM thanhtoan tt WHERE tt.MaHoaDon=hd.MaHoaDon),0) AS DaThanhToan, " +
            "COALESCE(hd.TongTien, (SELECT bg.TongTien FROM baogia bg WHERE bg.MaPhieuSC=p.MaPhieuSC AND bg.TrangThai='Da dong y' ORDER BY bg.NgayDuyet DESC,bg.MaBaoGia DESC LIMIT 1),0) AS TongTienHoaDon " +
            "FROM phieusuachua p " +
            "LEFT JOIN hoadon hd ON hd.MaPhieuSC=p.MaPhieuSC " +
            "JOIN khachhang kh ON p.MaKhachHang = kh.MaKhachHang " +
            "JOIN xeoto xe ON p.MaXe = xe.MaXe " +
            "ORDER BY p.NgayTiepNhan DESC, p.MaPhieuSC DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Map<String, Object> item = new LinkedHashMap<>();

                item.put("maPhieuSC", rs.getInt("MaPhieuSC"));
                item.put("maLichHen", rs.getObject("MaLichHen"));
                item.put("ngayTiepNhan", rs.getTimestamp("NgayTiepNhan"));
                item.put("ngayHenTraXe", rs.getDate("NgayHenTraXe"));

                item.put("hoTen", rs.getString("HoTen"));
                item.put("soDienThoai", rs.getString("SoDienThoai"));

                item.put("bienSoXe", rs.getString("BienSoXe"));
                item.put("hangXe", rs.getString("HangXe"));
                item.put("dongXe", rs.getString("DongXe"));
                item.put("maHoaDon", rs.getInt("MaHoaDon"));
                item.put("trangThaiThanhToan", rs.getString("TrangThaiThanhToan"));
                item.put("daThanhToan", rs.getBigDecimal("DaThanhToan"));
                item.put("tongTienHoaDon", rs.getBigDecimal("TongTienHoaDon"));

                item.put("tinhTrangBanDau", rs.getString("TinhTrangBanDau"));
                item.put("yeuCauSuaChua", rs.getString("YeuCauSuaChua"));
                item.put("trangThai", rs.getString("TrangThai"));

                danhSach.add(item);
            }
        }

        return danhSach;
    }

    // =========================================================
    // 11. DANH SÁCH PHIẾU SỬA CHỮA CỦA KHÁCH HÀNG
    // KÈM THÔNG TIN BÁO GIÁ VÀ NGÀY HẸN TRẢ XE
    // =========================================================

    public List<Map<String, Object>>
            getDanhSachPhieuSuaChuaCuaKhachHang(
                    int maKhachHang) throws SQLException {

        List<Map<String, Object>> danhSach = new ArrayList<>();

        String sql =
            "SELECT p.MaPhieuSC, p.MaLichHen, p.NgayTiepNhan, " +
            "p.NgayHenTraXe, p.TinhTrangBanDau, p.YeuCauSuaChua, p.TrangThai, " +
            "xe.BienSoXe, xe.HangXe, xe.DongXe, " +
            "bg.MaBaoGia, bg.NgayBaoGia, bg.NgayDuyet, " +
            "bg.TongTien, bg.TrangThai AS TrangThaiBaoGia, " +
            "bg.GhiChu AS GhiChuBaoGia " +
            "FROM phieusuachua p " +
            "JOIN xeoto xe ON p.MaXe = xe.MaXe " +
            "LEFT JOIN baogia bg ON p.MaPhieuSC = bg.MaPhieuSC " +
            "WHERE p.MaKhachHang = ? " +
            "ORDER BY p.NgayTiepNhan DESC, p.MaPhieuSC DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maKhachHang);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> item = new LinkedHashMap<>();

                    item.put("maPhieuSC", rs.getInt("MaPhieuSC"));
                    item.put("maLichHen", rs.getObject("MaLichHen"));
                    item.put("ngayTiepNhan", rs.getTimestamp("NgayTiepNhan"));
                    item.put("ngayHenTraXe", rs.getDate("NgayHenTraXe"));

                    item.put("bienSoXe", rs.getString("BienSoXe"));
                    item.put("hangXe", rs.getString("HangXe"));
                    item.put("dongXe", rs.getString("DongXe"));

                    item.put("tinhTrangBanDau", rs.getString("TinhTrangBanDau"));
                    item.put("yeuCauSuaChua", rs.getString("YeuCauSuaChua"));
                    item.put("trangThai", rs.getString("TrangThai"));

                    Object maBaoGia = rs.getObject("MaBaoGia");

                    if (maBaoGia != null) {

                        item.put("maBaoGia", rs.getInt("MaBaoGia"));
                        item.put("ngayBaoGia", rs.getTimestamp("NgayBaoGia"));
                        item.put("ngayDuyet", rs.getTimestamp("NgayDuyet"));
                        item.put("tongTien", rs.getBigDecimal("TongTien"));
                        item.put("trangThaiBaoGia", rs.getString("TrangThaiBaoGia"));
                        item.put("ghiChuBaoGia", rs.getString("GhiChuBaoGia"));

                    } else {

                        item.put("maBaoGia", null);
                        item.put("ngayBaoGia", null);
                        item.put("ngayDuyet", null);
                        item.put("tongTien", null);
                        item.put("trangThaiBaoGia", null);
                        item.put("ghiChuBaoGia", null);
                    }

                    danhSach.add(item);
                }
            }
        }

        return danhSach;
    }

    // =========================================================
    // 12. KHÁCH HÀNG XEM THÔNG TIN BÁO GIÁ CỦA CHÍNH MÌNH
    // =========================================================

    public Map<String, Object> getThongTinBaoGiaCuaKhachHang(
            int maBaoGia,
            int maKhachHang) throws SQLException {

        String sql =
            "SELECT bg.MaBaoGia, bg.MaPhieuSC, bg.NgayBaoGia, " +
            "bg.NgayDuyet, bg.TongTien, bg.TrangThai, bg.GhiChu " +
            "FROM baogia bg " +
            "JOIN phieusuachua p ON bg.MaPhieuSC = p.MaPhieuSC " +
            "WHERE bg.MaBaoGia = ? AND p.MaKhachHang = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maBaoGia);
            ps.setInt(2, maKhachHang);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    Map<String, Object> item = new LinkedHashMap<>();

                    item.put("maBaoGia", rs.getInt("MaBaoGia"));
                    item.put("maPhieuSC", rs.getInt("MaPhieuSC"));
                    item.put("ngayBaoGia", rs.getTimestamp("NgayBaoGia"));
                    item.put("ngayDuyet", rs.getTimestamp("NgayDuyet"));
                    item.put("tongTien", rs.getBigDecimal("TongTien"));
                    item.put("trangThai", rs.getString("TrangThai"));
                    item.put("ghiChu", rs.getString("GhiChu"));

                    return item;
                }
            }
        }

        return null;
    }

    // =========================================================
    // 13. KHÁCH HÀNG XEM CHI TIẾT BÁO GIÁ CỦA CHÍNH MÌNH
    // =========================================================

    public List<Map<String, Object>>
            getChiTietBaoGiaCuaKhachHang(
                    int maBaoGia,
                    int maKhachHang) throws SQLException {

        List<Map<String, Object>> danhSach = new ArrayList<>();

        String sql =
            "SELECT ct.MaChiTietBaoGia, ct.LoaiHang, " +
            "ct.TenHang, ct.DonViTinh, ct.SoLuong, " +
            "ct.DonGia, ct.ThanhTien " +
            "FROM chitietbaogia ct " +
            "JOIN baogia bg ON ct.MaBaoGia = bg.MaBaoGia " +
            "JOIN phieusuachua p ON bg.MaPhieuSC = p.MaPhieuSC " +
            "WHERE bg.MaBaoGia = ? AND p.MaKhachHang = ? " +
            "ORDER BY ct.MaChiTietBaoGia";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maBaoGia);
            ps.setInt(2, maKhachHang);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> item = new LinkedHashMap<>();

                    item.put("maChiTietBaoGia", rs.getInt("MaChiTietBaoGia"));
                    item.put("loaiHang", rs.getString("LoaiHang"));
                    item.put("tenHang", rs.getString("TenHang"));
                    item.put("donViTinh", rs.getString("DonViTinh"));
                    item.put("soLuong", rs.getBigDecimal("SoLuong"));
                    item.put("donGia", rs.getBigDecimal("DonGia"));
                    item.put("thanhTien", rs.getBigDecimal("ThanhTien"));

                    danhSach.add(item);
                }
            }
        }

        return danhSach;
    }

    // =========================================================
    // 14. KHÁCH HÀNG ĐỒNG Ý BÁO GIÁ
    // =========================================================

    public boolean khachHangDuyetBaoGia(
            int maBaoGia,
            int maKhachHang) throws SQLException {

        if (maBaoGia <= 0 || maKhachHang <= 0) {
            throw new SQLException(
                "Thông tin báo giá hoặc khách hàng không hợp lệ."
            );
        }

        try (Connection conn = DBConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {

                int maPhieuSC;
                int maKhachHangTrongPhieu;
                String trangThaiBaoGia;
                String trangThaiPhieu;

                String sqlKiemTra =
                    "SELECT bg.MaPhieuSC, bg.TrangThai AS TrangThaiBaoGia, " +
                    "p.MaKhachHang, p.TrangThai AS TrangThaiPhieu " +
                    "FROM baogia bg " +
                    "JOIN phieusuachua p ON bg.MaPhieuSC = p.MaPhieuSC " +
                    "WHERE bg.MaBaoGia = ? FOR UPDATE";

                try (PreparedStatement ps =
                         conn.prepareStatement(sqlKiemTra)) {

                    ps.setInt(1, maBaoGia);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (!rs.next()) {
                            throw new SQLException("Không tìm thấy báo giá.");
                        }

                        maPhieuSC = rs.getInt("MaPhieuSC");
                        trangThaiBaoGia = rs.getString("TrangThaiBaoGia");
                        maKhachHangTrongPhieu = rs.getInt("MaKhachHang");
                        trangThaiPhieu = rs.getString("TrangThaiPhieu");
                    }
                }

                if (maKhachHangTrongPhieu != maKhachHang) {
                    throw new SQLException(
                        "Bạn không có quyền duyệt báo giá này."
                    );
                }

                if ("Da dong y".equals(trangThaiBaoGia)) {
                    throw new SQLException(
                        "Báo giá này đã được bạn đồng ý trước đó."
                    );
                }

                if (!"Cho duyet bao gia".equals(trangThaiBaoGia)) {
                    throw new SQLException(
                        "Báo giá hiện không ở trạng thái chờ duyệt."
                    );
                }

                if (!"Cho duyet bao gia".equals(trangThaiPhieu)) {
                    throw new SQLException(
                        "Phiếu sửa chữa không ở trạng thái chờ duyệt báo giá."
                    );
                }

                String sqlDuyetBaoGia =
                    "UPDATE baogia SET TrangThai = 'Da dong y', " +
                    "NgayDuyet = CURRENT_TIMESTAMP " +
                    "WHERE MaBaoGia = ? " +
                    "AND TrangThai = 'Cho duyet bao gia'";

                try (PreparedStatement ps =
                         conn.prepareStatement(sqlDuyetBaoGia)) {

                    ps.setInt(1, maBaoGia);

                    if (ps.executeUpdate() != 1) {
                        throw new SQLException(
                            "Không thể cập nhật trạng thái báo giá."
                        );
                    }
                }

                String sqlCapNhatPhieu =
                    "UPDATE phieusuachua SET TrangThai = 'Dang sua chua' " +
                    "WHERE MaPhieuSC = ? " +
                    "AND MaKhachHang = ? " +
                    "AND TrangThai = 'Cho duyet bao gia'";

                try (PreparedStatement ps =
                         conn.prepareStatement(sqlCapNhatPhieu)) {

                    ps.setInt(1, maPhieuSC);
                    ps.setInt(2, maKhachHang);

                    if (ps.executeUpdate() != 1) {
                        throw new SQLException(
                            "Không thể chuyển phiếu sang trạng thái đang sửa chữa."
                        );
                    }
                }

                conn.commit();
                return true;

            } catch (SQLException | RuntimeException e) {

                conn.rollback();
                throw e;

            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    // =========================================================
    // 15. KY THUAT VIEN XAC NHAN HOAN THANH SUA CHUA
    // Tao hoa don ngay khi phieu duoc hoan thanh.
    // =========================================================
    public boolean xacNhanHoanThanh(int maPhieuSC) throws SQLException {
        if (maPhieuSC <= 0) {
            throw new SQLException("Mã phiếu sửa chữa không hợp lệ.");
        }

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                String sqlKiemTra =
                    "SELECT ps.TrangThai, bg.TongTien " +
                    "FROM phieusuachua ps " +
                    "JOIN baogia bg ON bg.MaPhieuSC = ps.MaPhieuSC " +
                    "WHERE ps.MaPhieuSC = ? AND bg.TrangThai = 'Da dong y' " +
                    "ORDER BY bg.NgayDuyet DESC, bg.MaBaoGia DESC LIMIT 1 FOR UPDATE";

                BigDecimal tongTien;
                String trangThai;
                try (PreparedStatement ps = conn.prepareStatement(sqlKiemTra)) {
                    ps.setInt(1, maPhieuSC);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            throw new SQLException("Phiếu chưa có báo giá được khách hàng đồng ý.");
                        }
                        trangThai = rs.getString("TrangThai");
                        tongTien = rs.getBigDecimal("TongTien");
                    }
                }

                if (!"Dang sua chua".equals(trangThai)) {
                    throw new SQLException("Chỉ được xác nhận hoàn thành khi phiếu đang sửa chữa.");
                }

                try (PreparedStatement ps = conn.prepareStatement(
                        "UPDATE phieusuachua SET TrangThai = 'Hoan thanh' " +
                        "WHERE MaPhieuSC = ? AND TrangThai = 'Dang sua chua'")) {
                    ps.setInt(1, maPhieuSC);
                    if (ps.executeUpdate() != 1) {
                        throw new SQLException("Không thể cập nhật trạng thái phiếu.");
                    }
                }

                // Mỗi phiếu chỉ có một hóa đơn (UNIQUE MaPhieuSC).
                try (PreparedStatement ps = conn.prepareStatement(
                        "INSERT INTO hoadon (MaPhieuSC, TongTien, TrangThai) " +
                        "VALUES (?, ?, 'Chua thanh toan') " +
                        "ON DUPLICATE KEY UPDATE TongTien = VALUES(TongTien)")) {
                    ps.setInt(1, maPhieuSC);
                    ps.setBigDecimal(2, tongTien);
                    ps.executeUpdate();
                }

                conn.commit();
                return true;
            } catch (Exception e) {
                conn.rollback();
                if (e instanceof SQLException) throw (SQLException) e;
                throw new SQLException("Không thể xác nhận hoàn thành sửa chữa.", e);
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

}
