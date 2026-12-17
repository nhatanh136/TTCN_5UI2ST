
package com.gara.Dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

import com.gara.util.DBConnection;

public class PhuTungDAO {

    /**
     * Chuẩn hóa tên phụ tùng để kiểm tra trùng.
     * Không phân biệt chữ hoa, chữ thường và khoảng trắng hai đầu.
     */
    private String chuanHoaTen(String ten) {
        if (ten == null) {
            return "";
        }

        return ten.trim().toLowerCase(Locale.ROOT);
    }

    /**
     * Lấy danh sách phụ tùng.
     * Có thể tìm theo mã hoặc tên phụ tùng.
     */
    public List<Map<String, Object>> getDanhSachPhuTung(String tuKhoa)
            throws SQLException {

        List<Map<String, Object>> danhSach = new ArrayList<>();

        String sql =
            "SELECT MaPhuTung, TenPhuTung, DonViTinh, DonGia, SoLuongTon " +
            "FROM phutung " +
            "WHERE (? = '' " +
            "OR CAST(MaPhuTung AS CHAR) LIKE ? " +
            "OR TenPhuTung LIKE ?) " +
            "ORDER BY TenPhuTung ASC";

        String tuKhoaTim = tuKhoa == null ? "" : tuKhoa.trim();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, tuKhoaTim);
            ps.setString(2, "%" + tuKhoaTim + "%");
            ps.setString(3, "%" + tuKhoaTim + "%");

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> item = new LinkedHashMap<>();

                    int soLuongTon = rs.getInt("SoLuongTon");

                    item.put("maPhuTung", rs.getInt("MaPhuTung"));
                    item.put("tenPhuTung", rs.getString("TenPhuTung"));
                    item.put("donViTinh", rs.getString("DonViTinh"));
                    item.put("donGia", rs.getBigDecimal("DonGia"));
                    item.put("soLuongTon", soLuongTon);

                    if (soLuongTon == 0) {
                        item.put("trangThaiKho", "Hết hàng");
                    } else if (soLuongTon <= 5) {
                        item.put("trangThaiKho", "Sắp hết");
                    } else {
                        item.put("trangThaiKho", "Còn hàng");
                    }

                    danhSach.add(item);
                }
            }
        }

        return danhSach;
    }

    /**
     * Lấy thông tin một phụ tùng theo mã.
     */
    public Map<String, Object> getPhuTungTheoMa(int maPhuTung)
            throws SQLException {

        String sql =
            "SELECT MaPhuTung, TenPhuTung, DonViTinh, DonGia, SoLuongTon " +
            "FROM phutung WHERE MaPhuTung = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maPhuTung);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    Map<String, Object> item = new LinkedHashMap<>();

                    item.put("maPhuTung", rs.getInt("MaPhuTung"));
                    item.put("tenPhuTung", rs.getString("TenPhuTung"));
                    item.put("donViTinh", rs.getString("DonViTinh"));
                    item.put("donGia", rs.getBigDecimal("DonGia"));
                    item.put("soLuongTon", rs.getInt("SoLuongTon"));

                    return item;
                }
            }
        }

        return null;
    }

    /**
     * Kiểm tra tên phụ tùng đã tồn tại trong kho hay chưa.
     */
    public boolean tenPhuTungDaTonTai(String tenPhuTung)
            throws SQLException {

        if (tenPhuTung == null || tenPhuTung.trim().isEmpty()) {
            return false;
        }

        String sql =
            "SELECT COUNT(*) FROM phutung " +
            "WHERE LOWER(TRIM(TenPhuTung)) = LOWER(TRIM(?))";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, tenPhuTung.trim());

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    /**
     * Thêm phụ tùng mới.
     */
    public boolean themPhuTung(
            String tenPhuTung,
            String donViTinh,
            BigDecimal donGia,
            int soLuongTon) throws SQLException {

        if (tenPhuTung == null || tenPhuTung.trim().isEmpty()) {
            throw new IllegalArgumentException("Tên phụ tùng không được để trống.");
        }

        if (donViTinh == null || donViTinh.trim().isEmpty()) {
            throw new IllegalArgumentException("Đơn vị tính không được để trống.");
        }

        if (donGia == null || donGia.compareTo(BigDecimal.ZERO) < 0) {
            throw new IllegalArgumentException("Đơn giá không được âm.");
        }

        if (soLuongTon < 0) {
            throw new IllegalArgumentException("Số lượng tồn không được âm.");
        }

        if (tenPhuTungDaTonTai(tenPhuTung)) {
            throw new IllegalArgumentException("Tên phụ tùng đã tồn tại trong kho.");
        }

        String sql =
            "INSERT INTO phutung " +
            "(TenPhuTung, DonViTinh, DonGia, SoLuongTon) " +
            "VALUES (?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, tenPhuTung.trim());
            ps.setString(2, donViTinh.trim());
            ps.setBigDecimal(3, donGia);
            ps.setInt(4, soLuongTon);

            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Cập nhật tên, đơn vị tính và đơn giá.
     * Không thay đổi số lượng tồn kho.
     */
    public boolean capNhatPhuTung(
            int maPhuTung,
            String tenPhuTung,
            String donViTinh,
            BigDecimal donGia) throws SQLException {

        if (tenPhuTung == null || tenPhuTung.trim().isEmpty()) {
            throw new IllegalArgumentException("Tên phụ tùng không được để trống.");
        }

        if (donViTinh == null || donViTinh.trim().isEmpty()) {
            throw new IllegalArgumentException("Đơn vị tính không được để trống.");
        }

        if (donGia == null || donGia.compareTo(BigDecimal.ZERO) < 0) {
            throw new IllegalArgumentException("Đơn giá không được âm.");
        }

        String sql =
            "UPDATE phutung " +
            "SET TenPhuTung = ?, DonViTinh = ?, DonGia = ? " +
            "WHERE MaPhuTung = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, tenPhuTung.trim());
            ps.setString(2, donViTinh.trim());
            ps.setBigDecimal(3, donGia);
            ps.setInt(4, maPhuTung);

            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Nhập thêm số lượng vào kho.
     */
    public boolean nhapThemSoLuong(int maPhuTung, int soLuongNhap)
            throws SQLException {

        if (soLuongNhap <= 0) {
            throw new IllegalArgumentException(
                "Số lượng nhập phải lớn hơn 0."
            );
        }

        String sql =
            "UPDATE phutung " +
            "SET SoLuongTon = SoLuongTon + ? " +
            "WHERE MaPhuTung = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, soLuongNhap);
            ps.setInt(2, maPhuTung);

            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Điều chỉnh số lượng tồn kho về số lượng thực tế.
     */
    public boolean dieuChinhSoLuongTon(int maPhuTung, int soLuongMoi)
            throws SQLException {

        if (soLuongMoi < 0) {
            throw new IllegalArgumentException(
                "Số lượng tồn không được âm."
            );
        }

        String sql =
            "UPDATE phutung " +
            "SET SoLuongTon = ? " +
            "WHERE MaPhuTung = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, soLuongMoi);
            ps.setInt(2, maPhuTung);

            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Nhập hàng loạt phụ tùng từ danh sách đã được kiểm tra.
     *
     * Mỗi phần tử trong danh sách là Map gồm:
     * tenPhuTung, donViTinh, donGia, soLuongTon.
     *
     * Tên trùng trong database hoặc trong file sẽ được bỏ qua.
     * Toàn bộ thao tác sử dụng transaction.
     */
    public Map<String, Integer> nhapHangLoat(
            List<Map<String, Object>> danhSach
    ) throws SQLException {

        if (danhSach == null) {
            throw new IllegalArgumentException("Danh sách nhập không hợp lệ.");
        }

        Map<String, Integer> ketQua = new LinkedHashMap<>();

        int thanhCong = 0;
        int boQua = 0;

        String sqlLayTen =
            "SELECT TenPhuTung FROM phutung";

        String sqlThem =
            "INSERT INTO phutung " +
            "(TenPhuTung, DonViTinh, DonGia, SoLuongTon) " +
            "VALUES (?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection()) {

            boolean autoCommitCu = conn.getAutoCommit();

            try {
                conn.setAutoCommit(false);

                // Lấy tên phụ tùng hiện có trong database.
                Set<String> tenDaTonTai = new HashSet<>();

                try (PreparedStatement ps =
                            conn.prepareStatement(sqlLayTen);
                     ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {
                        tenDaTonTai.add(
                            chuanHoaTen(rs.getString("TenPhuTung"))
                        );
                    }
                }

                try (PreparedStatement ps =
                            conn.prepareStatement(sqlThem)) {

                    for (Map<String, Object> item : danhSach) {

                        if (item == null) {
                            boQua++;
                            continue;
                        }

                        String ten = String.valueOf(
                            item.get("tenPhuTung")
                        ).trim();

                        String donVi = String.valueOf(
                            item.get("donViTinh")
                        ).trim();

                        Object giaObj = item.get("donGia");
                        Object soLuongObj = item.get("soLuongTon");

                        if (ten.isEmpty()
                                || donVi.isEmpty()
                                || !(giaObj instanceof BigDecimal)
                                || !(soLuongObj instanceof Number)) {

                            throw new IllegalArgumentException(
                                "Dữ liệu phụ tùng không hợp lệ."
                            );
                        }

                        BigDecimal donGia = (BigDecimal) giaObj;
                        int soLuong = ((Number) soLuongObj).intValue();

                        if (donGia.compareTo(BigDecimal.ZERO) < 0
                                || soLuong < 0) {

                            throw new IllegalArgumentException(
                                "Đơn giá và số lượng tồn không được âm."
                            );
                        }

                        String tenChuanHoa = chuanHoaTen(ten);

                        // Bỏ qua nếu tên đã có hoặc trùng trong file.
                        if (!tenDaTonTai.add(tenChuanHoa)) {
                            boQua++;
                            continue;
                        }

                        ps.setString(1, ten);
                        ps.setString(2, donVi);
                        ps.setBigDecimal(3, donGia);
                        ps.setInt(4, soLuong);

                        ps.executeUpdate();
                        thanhCong++;
                    }
                }

                conn.commit();

            } catch (SQLException | RuntimeException e) {

                conn.rollback();
                throw e;

            } finally {

                conn.setAutoCommit(autoCommitCu);
            }
        }

        ketQua.put("thanhCong", thanhCong);
        ketQua.put("boQua", boQua);

        return ketQua;
    }
}
