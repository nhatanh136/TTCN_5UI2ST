package com.gara.servlet;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.gara.Dao.PhieuSuaChuaDAO;
import com.gara.util.DBConnection;

@WebServlet("/nhanvien/phieusuachua")
public class PhieuSuaChuaServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private PhieuSuaChuaDAO phieuSuaChuaDAO;

    @Override
    public void init() throws ServletException {
        phieuSuaChuaDAO = new PhieuSuaChuaDAO();
        System.out.println("Da khoi tao PhieuSuaChuaServlet!");
    }

    // =========================================================
    // 1. KIỂM TRA QUYỀN NHÂN VIÊN
    // =========================================================

    private boolean kiemTraNhanVien(HttpSession session) {
        return session != null
                && session.getAttribute("maTaiKhoan") != null
                && session.getAttribute("vaiTro") != null
                && "NhanVien".equalsIgnoreCase(
                        session.getAttribute("vaiTro").toString().trim()
                );
    }

    // =========================================================
    // 2. HIỂN THỊ TRANG PHIẾU SỬA CHỮA
    // =========================================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (!kiemTraNhanVien(session)) {
            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Bạn không có quyền truy cập chức năng này!"
            );
            return;
        }

        try {
            request.setAttribute(
                    "danhSachPhieuSuaChua",
                    phieuSuaChuaDAO.getDanhSachPhieuSuaChua()
            );

            // Thông tin lịch hẹn đã xác nhận.
            String maLichHenStr = request.getParameter("maLichHen");

            if (maLichHenStr != null && !maLichHenStr.trim().isEmpty()) {
                try {
                    int maLichHen = Integer.parseInt(maLichHenStr.trim());

                    if (maLichHen <= 0) {
                        throw new NumberFormatException();
                    }

                    Map<String, Object> thongTin =
                            phieuSuaChuaDAO.getThongTinLichHenDaXacNhan(maLichHen);

                    if (thongTin == null
                            || !"Da xac nhan".equals(thongTin.get("trangThai"))) {

                        request.setAttribute(
                                "loi",
                                "Không tìm thấy lịch hẹn đã xác nhận hợp lệ."
                        );

                    } else {
                        Integer maPhieu =
                                phieuSuaChuaDAO.getMaPhieuTheoLichHen(maLichHen);

                        request.setAttribute("thongTinLichHen", thongTin);
                        request.setAttribute("maPhieuDaCo", maPhieu);
                    }

                } catch (NumberFormatException e) {
                    request.setAttribute("loi", "Mã lịch hẹn không hợp lệ.");
                }
            }

            // Chi tiết phiếu sửa chữa được chọn.
            String maPhieuStr = request.getParameter("maPhieu");

            if (maPhieuStr != null && !maPhieuStr.trim().isEmpty()) {
                try {
                    int maPhieu = Integer.parseInt(maPhieuStr.trim());

                    if (maPhieu <= 0) {
                        throw new NumberFormatException();
                    }

                    Map<String, Object> phieuDuocChon =
                            layThongTinPhieu(maPhieu);

                    if (phieuDuocChon == null) {
                        request.setAttribute(
                                "loi",
                                "Không tìm thấy phiếu sửa chữa."
                        );

                    } else {
                        request.setAttribute("phieuDuocChon", phieuDuocChon);

                        Map<String, Object> baoGia =
                                phieuSuaChuaDAO.getThongTinBaoGiaTheoPhieu(maPhieu);

                        request.setAttribute("thongTinBaoGia", baoGia);

                        if (baoGia != null) {
                            int maBaoGia =
                                    ((Number) baoGia.get("maBaoGia")).intValue();

                            request.setAttribute(
                                    "chiTietBaoGia",
                                    phieuSuaChuaDAO.getChiTietBaoGia(maBaoGia)
                            );
                        }

                        request.setAttribute(
                                "danhSachCongViec",
                                layDanhSachCongViec()
                        );

                        request.setAttribute(
                                "danhSachPhuTung",
                                layDanhSachPhuTung()
                        );
                    }

                } catch (NumberFormatException e) {
                    request.setAttribute("loi", "Mã phiếu sửa chữa không hợp lệ.");
                }
            }

            // Thông báo thao tác.
            String thongBao = request.getParameter("thongBao");

            if ("thanhcong".equals(thongBao)) {
                request.setAttribute("thongBao", "Thao tác thành công!");

            } else if ("taophieu".equals(thongBao)) {
                request.setAttribute("thongBao", "Tạo phiếu sửa chữa thành công!");

            } else if ("capnhat".equals(thongBao)) {
                request.setAttribute("thongBao", "Cập nhật tình trạng xe thành công!");

            } else if ("baogia".equals(thongBao)) {
                request.setAttribute("thongBao", "Lập báo giá thành công!");

            } else if ("hoanthanh".equals(thongBao)) {
                request.setAttribute("thongBao", "Đã xác nhận hoàn thành sửa chữa và tạo hóa đơn cho khách hàng.");

            } else if ("thatbai".equals(thongBao)) {
                request.setAttribute(
                        "loi",
                        "Thao tác thất bại. Vui lòng kiểm tra lại thông tin."
                );
            }

            request.getRequestDispatcher(
                    "/nhanvien/phieusuachua.jsp"
            ).forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();

            throw new ServletException(
                    "Lỗi khi hiển thị danh sách phiếu sửa chữa!",
                    e
            );
        }
    }

    // =========================================================
    // 3. LẤY THÔNG TIN MỘT PHIẾU
    // =========================================================

    private Map<String, Object> layThongTinPhieu(int maPhieuSC)
            throws SQLException {

        String sql =
                "SELECT p.MaPhieuSC, p.MaKhachHang, p.MaXe, p.MaLichHen, "
                + "p.NgayTiepNhan, p.NgayHenTraXe, "
                + "p.TinhTrangBanDau, p.YeuCauSuaChua, "
                + "p.TrangThai, kh.HoTen, kh.SoDienThoai, "
                + "xe.BienSoXe, xe.HangXe, xe.DongXe "
                + "FROM phieusuachua p "
                + "JOIN khachhang kh ON p.MaKhachHang = kh.MaKhachHang "
                + "JOIN xeoto xe ON p.MaXe = xe.MaXe "
                + "WHERE p.MaPhieuSC = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maPhieuSC);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Map<String, Object> item = new LinkedHashMap<>();

                    item.put("maPhieuSC", rs.getInt("MaPhieuSC"));
                    item.put("maKhachHang", rs.getInt("MaKhachHang"));
                    item.put("maXe", rs.getInt("MaXe"));
                    item.put("maLichHen", rs.getObject("MaLichHen"));

                    item.put("ngayTiepNhan", rs.getTimestamp("NgayTiepNhan"));
                    item.put("ngayHenTraXe", rs.getDate("NgayHenTraXe"));

                    item.put("tinhTrangBanDau", rs.getString("TinhTrangBanDau"));
                    item.put("yeuCauSuaChua", rs.getString("YeuCauSuaChua"));
                    item.put("trangThai", rs.getString("TrangThai"));

                    item.put("hoTen", rs.getString("HoTen"));
                    item.put("soDienThoai", rs.getString("SoDienThoai"));

                    item.put("bienSoXe", rs.getString("BienSoXe"));
                    item.put("hangXe", rs.getString("HangXe"));
                    item.put("dongXe", rs.getString("DongXe"));

                    return item;
                }
            }
        }

        return null;
    }

    // =========================================================
    // 4. LẤY DANH SÁCH CÔNG VIỆC
    // =========================================================

    private List<Map<String, Object>> layDanhSachCongViec()
            throws SQLException {

        List<Map<String, Object>> danhSach = new ArrayList<>();

        String sql =
                "SELECT MaCongViec, TenCongViec, MoTa, DonViTinh, DonGia "
                + "FROM congviecsuachua "
                + "WHERE TrangThai = 'Dang ap dung' "
                + "ORDER BY TenCongViec";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String, Object> item = new LinkedHashMap<>();

                item.put("maCongViec", rs.getInt("MaCongViec"));
                item.put("tenCongViec", rs.getString("TenCongViec"));
                item.put("moTa", rs.getString("MoTa"));
                item.put("donViTinh", rs.getString("DonViTinh"));
                item.put("donGia", rs.getBigDecimal("DonGia"));

                danhSach.add(item);
            }
        }

        return danhSach;
    }

    // =========================================================
    // 5. LẤY DANH SÁCH PHỤ TÙNG
    // =========================================================

    private List<Map<String, Object>> layDanhSachPhuTung()
            throws SQLException {

        List<Map<String, Object>> danhSach = new ArrayList<>();

        String sql =
                "SELECT MaPhuTung, TenPhuTung, DonViTinh, DonGia, SoLuongTon "
                + "FROM phutung "
                + "ORDER BY TenPhuTung";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String, Object> item = new LinkedHashMap<>();

                item.put("maPhuTung", rs.getInt("MaPhuTung"));
                item.put("tenPhuTung", rs.getString("TenPhuTung"));
                item.put("donViTinh", rs.getString("DonViTinh"));
                item.put("donGia", rs.getBigDecimal("DonGia"));
                item.put("soLuongTon", rs.getBigDecimal("SoLuongTon"));

                danhSach.add(item);
            }
        }

        return danhSach;
    }

    // =========================================================
    // 6. XỬ LÝ CÁC THAO TÁC POST
    // =========================================================

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (!kiemTraNhanVien(session)) {
            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Bạn không có quyền thực hiện thao tác này!"
            );
            return;
        }

        String hanhDong = request.getParameter("hanhDong");

        try {
            if ("taoPhieu".equals(hanhDong)) {
                xuLyTaoPhieu(request, response);

            } else if ("capNhatTinhTrang".equals(hanhDong)) {
                xuLyCapNhatTinhTrang(request, response);

            } else if ("lapBaoGia".equals(hanhDong)) {
                xuLyLapBaoGia(request, response);

            } else if ("xacNhanHoanThanh".equals(hanhDong)) {
                xuLyXacNhanHoanThanh(request, response);

            } else {
                response.sendRedirect(
                        request.getContextPath()
                        + "/nhanvien/phieusuachua?thongBao=thatbai"
                );
            }

        } catch (SQLException | NumberFormatException e) {
            e.printStackTrace();

            String maPhieu = request.getParameter("maPhieuSC");

            String url = request.getContextPath()
                    + "/nhanvien/phieusuachua?thongBao=thatbai";

            if (maPhieu != null && maPhieu.matches("\\d+")) {
                url += "&maPhieu=" + maPhieu;
            }

            response.sendRedirect(url);

        } catch (Exception e) {
            e.printStackTrace();

            throw new ServletException(
                    "Lỗi khi xử lý thao tác phiếu sửa chữa!",
                    e
            );
        }
    }

    // =========================================================
    // 7. TẠO PHIẾU TỪ LỊCH HẸN
    // =========================================================

    private void xuLyTaoPhieu(
            HttpServletRequest request,
            HttpServletResponse response)
            throws Exception {

        String maLichHenStr = request.getParameter("maLichHen");

        if (maLichHenStr == null || maLichHenStr.trim().isEmpty()) {
            throw new SQLException("Thiếu mã lịch hẹn.");
        }

        int maLichHen = Integer.parseInt(maLichHenStr.trim());

        if (maLichHen <= 0) {
            throw new SQLException("Mã lịch hẹn không hợp lệ.");
        }

        // Lấy ngày hẹn trả xe từ biểu mẫu.
        String ngayHenTraXeStr = request.getParameter("ngayHenTraXe");

        if (ngayHenTraXeStr == null || ngayHenTraXeStr.trim().isEmpty()) {
            throw new SQLException("Vui lòng chọn ngày hẹn trả xe.");
        }

        LocalDate ngayHenTraXe;

        try {
            ngayHenTraXe = LocalDate.parse(ngayHenTraXeStr.trim());
        } catch (DateTimeParseException e) {
            throw new SQLException("Ngày hẹn trả xe không hợp lệ.");
        }

        // Không cho chọn ngày trong quá khứ.
        if (ngayHenTraXe.isBefore(LocalDate.now())) {
            throw new SQLException("Ngày hẹn trả xe không được trước ngày hiện tại.");
        }

        Map<String, Object> thongTin =
                phieuSuaChuaDAO.getThongTinLichHenDaXacNhan(maLichHen);

        if (thongTin == null
                || !"Da xac nhan".equals(thongTin.get("trangThai"))) {
            throw new SQLException("Lịch hẹn chưa được xác nhận.");
        }

        int maPhieu = phieuSuaChuaDAO.taoPhieuTuLichHen(
                maLichHen,
                java.sql.Date.valueOf(ngayHenTraXe)
        );

        response.sendRedirect(
                request.getContextPath()
                + "/nhanvien/phieusuachua"
                + "?maLichHen=" + maLichHen
                + "&maPhieu=" + maPhieu
                + "&thongBao=taophieu"
        );
    }

    // =========================================================
    // 8. CẬP NHẬT TÌNH TRẠNG XE
    // =========================================================

    private void xuLyCapNhatTinhTrang(
            HttpServletRequest request,
            HttpServletResponse response)
            throws Exception {

        int maPhieu = layMaPhieuTuRequest(request);

        String tinhTrang = request.getParameter("tinhTrangBanDau");

        if (tinhTrang == null || tinhTrang.trim().isEmpty()) {
            throw new SQLException("Vui lòng nhập tình trạng xe.");
        }

        boolean capNhat =
                phieuSuaChuaDAO.capNhatTinhTrangBanDau(
                        maPhieu,
                        tinhTrang.trim()
                );

        if (!capNhat) {
            throw new SQLException(
                    "Không thể cập nhật. Phiếu có thể đã chuyển trạng thái."
            );
        }

        response.sendRedirect(
                request.getContextPath()
                + "/nhanvien/phieusuachua"
                + "?maPhieu=" + maPhieu
                + "&thongBao=capnhat"
        );
    }

    // =========================================================
    // 9. LẬP BÁO GIÁ
    // =========================================================

    private void xuLyLapBaoGia(
            HttpServletRequest request,
            HttpServletResponse response)
            throws Exception {

        int maPhieu = layMaPhieuTuRequest(request);

        String[] loaiHang = request.getParameterValues("loaiHang");
        String[] maHang = request.getParameterValues("maHang");
        String[] soLuong = request.getParameterValues("soLuong");

        if (loaiHang == null
                || maHang == null
                || soLuong == null
                || loaiHang.length == 0
                || loaiHang.length != maHang.length
                || loaiHang.length != soLuong.length) {

            throw new SQLException("Danh sách hàng báo giá không hợp lệ.");
        }

        List<Map<String, Object>> danhSachHang = new ArrayList<>();

        for (int i = 0; i < loaiHang.length; i++) {
            Map<String, Object> hang = new LinkedHashMap<>();

            String loai = loaiHang[i];
            int ma = Integer.parseInt(maHang[i]);
            BigDecimal sl = new BigDecimal(soLuong[i]);

            if (ma <= 0 || sl.compareTo(BigDecimal.ZERO) <= 0) {
                throw new SQLException("Mã hàng hoặc số lượng không hợp lệ.");
            }

            hang.put("loaiHang", loai);
            hang.put("soLuong", sl);

            if ("Tien cong".equals(loai)) {
                hang.put("maCongViec", ma);

            } else if ("Phu tung".equals(loai)) {
                hang.put("maPhuTung", ma);

            } else {
                throw new SQLException("Loại hàng không hợp lệ.");
            }

            danhSachHang.add(hang);
        }

        String ghiChu = request.getParameter("ghiChu");

        phieuSuaChuaDAO.taoHoacCapNhatBaoGia(
                maPhieu,
                ghiChu,
                danhSachHang
        );

        response.sendRedirect(
                request.getContextPath()
                + "/nhanvien/phieusuachua"
                + "?maPhieu=" + maPhieu
                + "&thongBao=baogia"
        );
    }

    // =========================================================
    // 10. KỸ THUẬT VIÊN XÁC NHẬN HOÀN THÀNH SỬA CHỮA
    // =========================================================

    private void xuLyXacNhanHoanThanh(
            HttpServletRequest request,
            HttpServletResponse response) throws Exception {

        int maPhieu = layMaPhieuTuRequest(request);
        boolean capNhat = phieuSuaChuaDAO.xacNhanHoanThanh(maPhieu);

        if (!capNhat) {
            throw new SQLException("Không thể xác nhận hoàn thành phiếu sửa chữa.");
        }

        response.sendRedirect(
            request.getContextPath()
            + "/nhanvien/phieusuachua?maPhieu=" + maPhieu
            + "&thongBao=hoanthanh"
        );
    }

    // =========================================================
    // 10. KIỂM TRA MÃ PHIẾU
    // =========================================================

    private int layMaPhieuTuRequest(HttpServletRequest request)
            throws SQLException {

        String maPhieuStr = request.getParameter("maPhieuSC");

        if (maPhieuStr == null || maPhieuStr.trim().isEmpty()) {
            throw new SQLException("Thiếu mã phiếu sửa chữa.");
        }

        try {
            int maPhieu = Integer.parseInt(maPhieuStr.trim());

            if (maPhieu <= 0) {
                throw new NumberFormatException();
            }

            return maPhieu;

        } catch (NumberFormatException e) {
            throw new SQLException("Mã phiếu sửa chữa không hợp lệ.");
        }
    }
}