
package com.gara.Dao;

import java.math.BigDecimal;
import java.math.RoundingMode;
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

public class ThanhToanDAO {

    /**
     * Ghi nhận một lần thanh toán cho phiếu sửa chữa.
     * Tự động tạo hóa đơn ở lần thanh toán đầu tiên.
     */
    public String ghiNhanThanhToan(
            int maPhieuSC,
            BigDecimal soTien,
            String phuongThuc,
            String ghiChu) throws SQLException {

        if (maPhieuSC <= 0) {
            throw new IllegalArgumentException(
                "Mã phiếu sửa chữa không hợp lệ."
            );
        }

        if (soTien == null
                || soTien.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException(
                "Số tiền thanh toán phải lớn hơn 0."
            );
        }

        soTien = soTien.setScale(2, RoundingMode.HALF_UP);

        if (!"Tien mat".equals(phuongThuc)
                && !"Chuyen khoan".equals(phuongThuc)
                && !"The".equals(phuongThuc)) {
            throw new IllegalArgumentException(
                "Phương thức thanh toán không hợp lệ."
            );
        }

        try (Connection conn = DBConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {
                // 1. Khóa phiếu sửa chữa.
                String sqlPhieu =
                    "SELECT TrangThai FROM phieusuachua " +
                    "WHERE MaPhieuSC = ? FOR UPDATE";

                String trangThaiPhieu;

                try (PreparedStatement ps =
                        conn.prepareStatement(sqlPhieu)) {

                    ps.setInt(1, maPhieuSC);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (!rs.next()) {
                            throw new IllegalArgumentException(
                                "Không tìm thấy phiếu sửa chữa."
                            );
                        }

                        trangThaiPhieu = rs.getString("TrangThai");
                    }
                }

                if (!"Hoan thanh".equals(trangThaiPhieu)
                        && !"Da giao xe".equals(trangThaiPhieu)) {

                    throw new IllegalArgumentException(
                        "Chỉ được thanh toán khi phiếu sửa chữa "
                        + "đã hoàn thành hoặc đã giao xe."
                    );
                }

                // 2. Lấy báo giá đã được khách hàng đồng ý.
                String sqlBaoGia =
                    "SELECT MaBaoGia, TongTien " +
                    "FROM baogia " +
                    "WHERE MaPhieuSC = ? " +
                    "AND TrangThai = 'Da dong y' " +
                    "ORDER BY NgayDuyet DESC, MaBaoGia DESC " +
                    "LIMIT 1";

                BigDecimal tongTienBaoGia;

                try (PreparedStatement ps =
                        conn.prepareStatement(sqlBaoGia)) {

                    ps.setInt(1, maPhieuSC);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (!rs.next()) {
                            throw new IllegalArgumentException(
                                "Phiếu sửa chữa chưa có báo giá "
                                + "được khách hàng đồng ý."
                            );
                        }

                        tongTienBaoGia =
                            rs.getBigDecimal("TongTien");
                    }
                }

                if (tongTienBaoGia == null
                        || tongTienBaoGia.compareTo(
                            BigDecimal.ZERO) <= 0) {

                    throw new IllegalArgumentException(
                        "Tổng tiền báo giá không hợp lệ."
                    );
                }

                // 3. Kiểm tra hóa đơn hiện có.
                int maHoaDon = 0;
                BigDecimal tongTienHoaDon = null;

                String sqlHoaDon =
                    "SELECT MaHoaDon, TongTien " +
                    "FROM hoadon " +
                    "WHERE MaPhieuSC = ? FOR UPDATE";

                try (PreparedStatement ps =
                        conn.prepareStatement(sqlHoaDon)) {

                    ps.setInt(1, maPhieuSC);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (rs.next()) {
                            maHoaDon = rs.getInt("MaHoaDon");
                            tongTienHoaDon =
                                rs.getBigDecimal("TongTien");
                        }
                    }
                }

                // 4. Tạo hóa đơn nếu chưa tồn tại.
                if (maHoaDon == 0) {

                    String sqlTaoHoaDon =
                        "INSERT INTO hoadon " +
                        "(MaPhieuSC, TongTien, TrangThai) " +
                        "VALUES (?, ?, 'Chua thanh toan')";

                    try (PreparedStatement ps =
                            conn.prepareStatement(
                                sqlTaoHoaDon,
                                Statement.RETURN_GENERATED_KEYS)) {

                        ps.setInt(1, maPhieuSC);
                        ps.setBigDecimal(2, tongTienBaoGia);

                        ps.executeUpdate();

                        try (ResultSet keys =
                                ps.getGeneratedKeys()) {

                            if (!keys.next()) {
                                throw new SQLException(
                                    "Không tạo được hóa đơn."
                                );
                            }

                            maHoaDon = keys.getInt(1);
                        }
                    }

                    tongTienHoaDon = tongTienBaoGia;
                }

                if (tongTienHoaDon == null
                        || tongTienHoaDon.compareTo(
                            tongTienBaoGia) != 0) {

                    throw new IllegalArgumentException(
                        "Tổng tiền hóa đơn không khớp với "
                        + "báo giá đã được duyệt."
                    );
                }

                // 5. Tính tổng số tiền đã thanh toán.
                String sqlDaThanhToan =
                    "SELECT COALESCE(SUM(SoTien), 0) AS DaThanhToan " +
                    "FROM thanhtoan WHERE MaHoaDon = ?";

                BigDecimal daThanhToan;

                try (PreparedStatement ps =
                        conn.prepareStatement(sqlDaThanhToan)) {

                    ps.setInt(1, maHoaDon);

                    try (ResultSet rs = ps.executeQuery()) {
                        rs.next();
                        daThanhToan =
                            rs.getBigDecimal("DaThanhToan");
                    }
                }

                BigDecimal conNo =
                    tongTienHoaDon.subtract(daThanhToan);

                if (conNo.compareTo(BigDecimal.ZERO) <= 0) {
                    throw new IllegalArgumentException(
                        "Hóa đơn này đã được thanh toán đầy đủ."
                    );
                }

                if (soTien.compareTo(conNo) > 0) {
                    throw new IllegalArgumentException(
                        "Số tiền thanh toán vượt quá số tiền còn nợ. "
                        + "Số tiền còn phải trả: "
                        + conNo.toPlainString() + " VNĐ."
                    );
                }

                // 6. Ghi nhận lần thanh toán.
                String sqlThanhToan =
                    "INSERT INTO thanhtoan " +
                    "(MaHoaDon, SoTien, PhuongThuc, GhiChu) " +
                    "VALUES (?, ?, ?, ?)";

                try (PreparedStatement ps =
                        conn.prepareStatement(sqlThanhToan)) {

                    ps.setInt(1, maHoaDon);
                    ps.setBigDecimal(2, soTien);
                    ps.setString(3, phuongThuc);

                    ps.setString(
                        4,
                        ghiChu == null || ghiChu.trim().isEmpty()
                            ? null : ghiChu.trim()
                    );

                    ps.executeUpdate();
                }

                // 7. Cập nhật trạng thái hóa đơn.
                BigDecimal tongDaThanhToan =
                    daThanhToan.add(soTien);

                String trangThaiHoaDon;
                if (tongDaThanhToan.compareTo(tongTienHoaDon) >= 0) {
                    trangThaiHoaDon = "Da thanh toan";
                } else if (tongDaThanhToan.compareTo(BigDecimal.ZERO) > 0) {
                    trangThaiHoaDon = "Thanh toan mot phan";
                } else {
                    trangThaiHoaDon = "Chua thanh toan";
                }

                String sqlCapNhat =
                    "UPDATE hoadon SET TrangThai = ? " +
                    "WHERE MaHoaDon = ?";

                try (PreparedStatement ps =
                        conn.prepareStatement(sqlCapNhat)) {

                    ps.setString(1, trangThaiHoaDon);
                    ps.setInt(2, maHoaDon);

                    ps.executeUpdate();
                }

                conn.commit();

                if ("Da thanh toan".equals(trangThaiHoaDon)) {
                    return "Đã ghi nhận thanh toán đầy đủ. "
                        + "Hóa đơn đã được thanh toán.";
                }

                BigDecimal conLai =
                    tongTienHoaDon.subtract(tongDaThanhToan);

                return "Đã ghi nhận thanh toán. "
                    + "Số tiền còn phải trả: "
                    + conLai.toPlainString() + " VNĐ.";

            } catch (Exception e) {

                try {
                    conn.rollback();
                } catch (SQLException rollbackError) {
                    e.addSuppressed(rollbackError);
                }

                if (e instanceof SQLException) {
                    throw (SQLException) e;
                }

                if (e instanceof IllegalArgumentException) {
                    throw (IllegalArgumentException) e;
                }

                throw new SQLException(
                    "Không thể ghi nhận thanh toán.", e
                );

            } finally {

                try {
                    conn.setAutoCommit(true);
                } catch (SQLException ignored) {
                    // Kết nối sẽ được đóng sau khi hoàn tất.
                }
            }
        }
    }

    /**
     * Ghi nhận thanh toán mô phỏng do khách hàng xác nhận.
     * Bắt buộc kiểm tra phiếu thuộc đúng khách hàng đang đăng nhập.
     */
    public String ghiNhanThanhToanCuaKhachHang(
            int maPhieuSC, int maKhachHang, BigDecimal soTien,
            String phuongThuc) throws SQLException {

        if (maKhachHang <= 0) {
            throw new IllegalArgumentException("Không xác định được khách hàng.");
        }

        String sql = "SELECT COUNT(*) FROM phieusuachua " +
                     "WHERE MaPhieuSC = ? AND MaKhachHang = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maPhieuSC);
            ps.setInt(2, maKhachHang);
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                if (rs.getInt(1) == 0) {
                    throw new IllegalArgumentException(
                        "Phiếu sửa chữa không tồn tại hoặc không thuộc tài khoản của bạn.");
                }
            }
        }

        return ghiNhanThanhToan(maPhieuSC, soTien, phuongThuc,
            "Giao dịch mô phỏng do khách hàng xác nhận.");
    }

    /** Tự tạo hóa đơn cho các phiếu đã hoàn thành và có báo giá được duyệt. */
    private void taoHoaDonChoPhieuDuDieuKien() throws SQLException {
        String sql =
            "INSERT INTO hoadon (MaPhieuSC, TongTien, TrangThai) " +
            "SELECT ps.MaPhieuSC, bg.TongTien, 'Chua thanh toan' " +
            "FROM phieusuachua ps " +
            "JOIN baogia bg ON bg.MaBaoGia = (" +
            " SELECT bg2.MaBaoGia FROM baogia bg2 " +
            " WHERE bg2.MaPhieuSC = ps.MaPhieuSC " +
            " AND bg2.TrangThai = 'Da dong y' " +
            " ORDER BY bg2.NgayDuyet DESC, bg2.MaBaoGia DESC LIMIT 1) " +
            "WHERE ps.TrangThai IN ('Hoan thanh', 'Da giao xe') " +
            "AND NOT EXISTS (SELECT 1 FROM hoadon hd WHERE hd.MaPhieuSC = ps.MaPhieuSC)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.executeUpdate();
        }
    }

    /**
     * Danh sách phiếu sửa chữa đủ điều kiện thanh toán.
     * Bao gồm phiếu chưa có hóa đơn và phiếu còn nợ.
     */
    public List<Map<String, Object>> getDanhSachPhieuChoThanhToan()
            throws SQLException {

        List<Map<String, Object>> danhSach = new ArrayList<>();

        String sql =
            "SELECT ps.MaPhieuSC, " +
            "kh.HoTen, kh.SoDienThoai, " +
            "xe.BienSoXe, xe.HangXe, xe.DongXe, " +
            "bg.TongTien, " +
            "COALESCE(hd.MaHoaDon, 0) AS MaHoaDon, " +
            "COALESCE(hd.TrangThai, 'Chua thanh toan') AS TrangThai, " +
            "COALESCE(( " +
            "   SELECT SUM(tt.SoTien) " +
            "   FROM thanhtoan tt " +
            "   WHERE tt.MaHoaDon = hd.MaHoaDon " +
            "), 0) AS DaThanhToan " +
            "FROM phieusuachua ps " +
            "JOIN khachhang kh " +
            "ON ps.MaKhachHang = kh.MaKhachHang " +
            "JOIN xeoto xe ON ps.MaXe = xe.MaXe " +
            "JOIN baogia bg ON bg.MaBaoGia = ( " +
            "   SELECT bg2.MaBaoGia " +
            "   FROM baogia bg2 " +
            "   WHERE bg2.MaPhieuSC = ps.MaPhieuSC " +
            "   AND bg2.TrangThai = 'Da dong y' " +
            "   ORDER BY bg2.NgayDuyet DESC, bg2.MaBaoGia DESC " +
            "   LIMIT 1 " +
            ") " +
            "LEFT JOIN hoadon hd " +
            "ON hd.MaPhieuSC = ps.MaPhieuSC " +
            "WHERE ps.TrangThai IN ('Hoan thanh', 'Da giao xe') " +
            "ORDER BY ps.MaPhieuSC DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Map<String, Object> item = new LinkedHashMap<>();

                BigDecimal tongTien =
                    rs.getBigDecimal("TongTien");

                BigDecimal daThanhToan =
                    rs.getBigDecimal("DaThanhToan");

                item.put("maPhieuSC",
                    rs.getInt("MaPhieuSC"));

                item.put("maHoaDon",
                    rs.getInt("MaHoaDon"));

                item.put("hoTen",
                    rs.getString("HoTen"));

                item.put("soDienThoai",
                    rs.getString("SoDienThoai"));

                item.put("bienSoXe",
                    rs.getString("BienSoXe"));

                item.put("hangXe",
                    rs.getString("HangXe"));

                item.put("dongXe",
                    rs.getString("DongXe"));

                item.put("tongTien", tongTien);
                item.put("daThanhToan", daThanhToan);

                item.put("conNo",
                    tongTien.subtract(daThanhToan));

                item.put("trangThai",
                    rs.getString("TrangThai"));

                danhSach.add(item);
            }
        }

        return danhSach;
    }

    /**
     * Danh sách hóa đơn dành cho nhân viên và quản trị viên.
     */
    public List<Map<String, Object>> getDanhSachHoaDon()
            throws SQLException {

        taoHoaDonChoPhieuDuDieuKien();
        List<Map<String, Object>> danhSach = new ArrayList<>();

        String sql =
            "SELECT hd.MaHoaDon, hd.MaPhieuSC, hd.NgayLap, " +
            "hd.TongTien, hd.TrangThai, " +
            "ps.MaKhachHang, kh.HoTen, kh.SoDienThoai, " +
            "xe.BienSoXe, xe.HangXe, xe.DongXe, " +
            "COALESCE(SUM(tt.SoTien), 0) AS DaThanhToan " +
            "FROM hoadon hd " +
            "JOIN phieusuachua ps " +
            "ON hd.MaPhieuSC = ps.MaPhieuSC " +
            "JOIN khachhang kh " +
            "ON ps.MaKhachHang = kh.MaKhachHang " +
            "JOIN xeoto xe ON ps.MaXe = xe.MaXe " +
            "LEFT JOIN thanhtoan tt " +
            "ON hd.MaHoaDon = tt.MaHoaDon " +
            "GROUP BY hd.MaHoaDon, hd.MaPhieuSC, hd.NgayLap, " +
            "hd.TongTien, hd.TrangThai, ps.MaKhachHang, " +
            "kh.HoTen, kh.SoDienThoai, xe.BienSoXe, " +
            "xe.HangXe, xe.DongXe " +
            "ORDER BY hd.NgayLap DESC, hd.MaHoaDon DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Map<String, Object> item = new LinkedHashMap<>();

                BigDecimal tongTien =
                    rs.getBigDecimal("TongTien");

                BigDecimal daThanhToan =
                    rs.getBigDecimal("DaThanhToan");

                item.put("maHoaDon",
                    rs.getInt("MaHoaDon"));

                item.put("maPhieuSC",
                    rs.getInt("MaPhieuSC"));

                item.put("maKhachHang",
                    rs.getInt("MaKhachHang"));

                item.put("ngayLap",
                    rs.getTimestamp("NgayLap"));

                item.put("tongTien", tongTien);
                item.put("daThanhToan", daThanhToan);

                item.put("conNo",
                    tongTien.subtract(daThanhToan));

                item.put("trangThai",
                    rs.getString("TrangThai"));

                item.put("hoTen",
                    rs.getString("HoTen"));

                item.put("soDienThoai",
                    rs.getString("SoDienThoai"));

                item.put("bienSoXe",
                    rs.getString("BienSoXe"));

                item.put("hangXe",
                    rs.getString("HangXe"));

                item.put("dongXe",
                    rs.getString("DongXe"));

                danhSach.add(item);
            }
        }

        return danhSach;
    }

    /**
     * Danh sách hóa đơn của một khách hàng.
     */
    public List<Map<String, Object>> getDanhSachHoaDonCuaKhachHang(
            int maKhachHang) throws SQLException {

        taoHoaDonChoPhieuDuDieuKien();
        List<Map<String, Object>> danhSach = new ArrayList<>();

        String sql =
            "SELECT hd.MaHoaDon, hd.MaPhieuSC, hd.NgayLap, " +
            "hd.TongTien, hd.TrangThai, " +
            "xe.BienSoXe, xe.HangXe, xe.DongXe, " +
            "COALESCE(SUM(tt.SoTien), 0) AS DaThanhToan " +
            "FROM hoadon hd " +
            "JOIN phieusuachua ps " +
            "ON hd.MaPhieuSC = ps.MaPhieuSC " +
            "JOIN xeoto xe ON ps.MaXe = xe.MaXe " +
            "LEFT JOIN thanhtoan tt " +
            "ON hd.MaHoaDon = tt.MaHoaDon " +
            "WHERE ps.MaKhachHang = ? " +
            "GROUP BY hd.MaHoaDon, hd.MaPhieuSC, hd.NgayLap, " +
            "hd.TongTien, hd.TrangThai, " +
            "xe.BienSoXe, xe.HangXe, xe.DongXe " +
            "ORDER BY hd.NgayLap DESC, hd.MaHoaDon DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maKhachHang);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> item = new LinkedHashMap<>();

                    BigDecimal tongTien =
                        rs.getBigDecimal("TongTien");

                    BigDecimal daThanhToan =
                        rs.getBigDecimal("DaThanhToan");

                    item.put("maHoaDon",
                        rs.getInt("MaHoaDon"));

                    item.put("maPhieuSC",
                        rs.getInt("MaPhieuSC"));

                    item.put("ngayLap",
                        rs.getTimestamp("NgayLap"));

                    item.put("tongTien", tongTien);
                    item.put("daThanhToan", daThanhToan);

                    item.put("conNo",
                        tongTien.subtract(daThanhToan));

                    item.put("trangThai",
                        rs.getString("TrangThai"));

                    item.put("bienSoXe",
                        rs.getString("BienSoXe"));

                    item.put("hangXe",
                        rs.getString("HangXe"));

                    item.put("dongXe",
                        rs.getString("DongXe"));

                    danhSach.add(item);
                }
            }
        }

        return danhSach;
    }

    /**
     * Lịch sử các lần thanh toán của một hóa đơn.
     */
    public List<Map<String, Object>> getLichSuThanhToan(
            int maHoaDon) throws SQLException {

        List<Map<String, Object>> danhSach = new ArrayList<>();

        String sql =
            "SELECT MaThanhToan, NgayThanhToan, " +
            "SoTien, PhuongThuc, GhiChu " +
            "FROM thanhtoan " +
            "WHERE MaHoaDon = ? " +
            "ORDER BY NgayThanhToan DESC, MaThanhToan DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maHoaDon);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> item = new LinkedHashMap<>();

                    item.put("maThanhToan",
                        rs.getInt("MaThanhToan"));

                    item.put("ngayThanhToan",
                        rs.getTimestamp("NgayThanhToan"));

                    item.put("soTien",
                        rs.getBigDecimal("SoTien"));

                    item.put("phuongThuc",
                        rs.getString("PhuongThuc"));

                    item.put("ghiChu",
                        rs.getString("GhiChu"));

                    danhSach.add(item);
                }
            }
        }

        return danhSach;
    }
}
