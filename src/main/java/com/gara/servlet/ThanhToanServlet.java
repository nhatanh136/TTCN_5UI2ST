
package com.gara.servlet;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.Normalizer;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.gara.Dao.ThanhToanDAO;
import com.gara.util.DBConnection;

@WebServlet("/thanhtoan")
public class ThanhToanServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private ThanhToanDAO thanhToanDAO;

    @Override
    public void init() throws ServletException {
        thanhToanDAO = new ThanhToanDAO();
    }

    // ==========================================
    // 1. CHUAN HOA VAI TRO
    // ==========================================

    private String chuanHoaVaiTro(String vaiTro) {

        if (vaiTro == null) {
            return "";
        }

        String ketQua = Normalizer.normalize(
            vaiTro.trim(),
            Normalizer.Form.NFD
        );

        ketQua = ketQua.replaceAll("\\p{M}", "");
        ketQua = ketQua.replaceAll("[\\s_-]+", "");

        return ketQua.toLowerCase(Locale.ROOT);
    }

    private boolean laKhachHang(String vaiTro) {

        String role = chuanHoaVaiTro(vaiTro);

        return role.equals("khachhang")
                || role.equals("customer");
    }

    private boolean laNhanVien(String vaiTro) {

        String role = chuanHoaVaiTro(vaiTro);

        return role.equals("nhanvien")
                || role.equals("employee");
    }

    private boolean laQuanTriVien(String vaiTro) {

        String role = chuanHoaVaiTro(vaiTro);

        return role.equals("admin")
                || role.equals("quantri")
                || role.equals("quantrivien");
    }

    private boolean laNguoiQuanLy(String vaiTro) {

        return laNhanVien(vaiTro)
                || laQuanTriVien(vaiTro);
    }

    // ==========================================
    // 2. KIEM TRA DANG NHAP
    // ==========================================

    private boolean kiemTraDangNhap(
            HttpSession session,
            HttpServletResponse response,
            HttpServletRequest request) throws IOException {

        if (session == null
                || session.getAttribute("maTaiKhoan") == null
                || session.getAttribute("vaiTro") == null) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp"
            );

            return false;
        }

        return true;
    }

    // ==========================================
    // 3. LAY MA TAI KHOAN
    // ==========================================

    private int layMaTaiKhoan(HttpSession session) {

        Object giaTri = session.getAttribute("maTaiKhoan");

        if (giaTri instanceof Number) {
            return ((Number) giaTri).intValue();
        }

        if (giaTri instanceof String) {

            try {
                return Integer.parseInt(
                    ((String) giaTri).trim()
                );

            } catch (NumberFormatException e) {

                throw new IllegalArgumentException(
                    "Mã tài khoản không hợp lệ."
                );
            }
        }

        throw new IllegalArgumentException(
            "Không tìm thấy mã tài khoản."
        );
    }

    // ==========================================
    // 4. LAY MA KHACH HANG
    // ==========================================

    private int layMaKhachHang(int maTaiKhoan)
            throws SQLException {

        String sql =
            "SELECT MaKhachHang FROM khachhang " +
            "WHERE MaTaiKhoan = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maTaiKhoan);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return rs.getInt("MaKhachHang");
                }
            }
        }

        return -1;
    }

    // ==========================================
    // 5. LAY THONG BAO
    // ==========================================

    private void layThongBao(
            HttpServletRequest request,
            HttpSession session) {

        Object thongBao =
            session.getAttribute("thongBaoThanhToan");

        Object loi =
            session.getAttribute("loiThanhToan");

        if (thongBao != null) {

            request.setAttribute(
                "thongBao",
                thongBao
            );

            session.removeAttribute("thongBaoThanhToan");
        }

        if (loi != null) {

            request.setAttribute(
                "loi",
                loi
            );

            session.removeAttribute("loiThanhToan");
        }
    }

    // ==========================================
    // 6. CHUYEN HUONG SAU KHI XU LY
    // ==========================================

    private void dieuHuong(
            HttpServletRequest request,
            HttpServletResponse response) throws IOException {

        response.sendRedirect(
            request.getContextPath() + "/thanhtoan"
        );
    }

    // ==========================================
    // 7. HIEN THI DANH SACH HOA DON
    // ==========================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (!kiemTraDangNhap(session, response, request)) {
            return;
        }

        String vaiTro =
            String.valueOf(session.getAttribute("vaiTro"));

        boolean khachHang = laKhachHang(vaiTro);
        boolean nguoiQuanLy = laNguoiQuanLy(vaiTro);

        // Chỉ khách hàng, nhân viên và quản trị viên được truy cập.
        if (!khachHang && !nguoiQuanLy) {

            response.sendRedirect(
                request.getContextPath() + "/index.jsp"
            );

            return;
        }

        try {

            // ==================================
            // 7.1. LAY DANH SACH HOA DON
            // ==================================

            List<Map<String, Object>> danhSachHoaDon;

            if (khachHang) {

                int maTaiKhoan = layMaTaiKhoan(session);

                int maKhachHang =
                    layMaKhachHang(maTaiKhoan);

                if (maKhachHang <= 0) {

                    response.sendRedirect(
                        request.getContextPath() + "/index.jsp"
                    );

                    return;
                }

                danhSachHoaDon =
                    thanhToanDAO.getDanhSachHoaDonCuaKhachHang(
                        maKhachHang
                    );

            } else {

                danhSachHoaDon =
                    thanhToanDAO.getDanhSachHoaDon();
            }

            request.setAttribute(
                "danhSachHoaDon",
                danhSachHoaDon
            );

            request.setAttribute(
                "tongSoHoaDon",
                danhSachHoaDon.size()
            );

            request.setAttribute(
                "laKhachHang",
                khachHang
            );

            request.setAttribute(
                "laQuanTriVien",
                laQuanTriVien(vaiTro)
            );

            request.setAttribute(
                "laNhanVien",
                laNhanVien(vaiTro)
            );

            // ==================================
            // 7.2. DANH SACH PHIEU CHO THANH TOAN
            // ==================================

            if (nguoiQuanLy) {

                List<Map<String, Object>> danhSachPhieu =
                    thanhToanDAO.getDanhSachPhieuChoThanhToan();

                request.setAttribute(
                    "danhSachPhieuChoThanhToan",
                    danhSachPhieu
                );

                request.setAttribute(
                    "tongSoPhieuChoThanhToan",
                    danhSachPhieu.size()
                );

            } else {

                request.setAttribute(
                    "danhSachPhieuChoThanhToan",
                    Collections.emptyList()
                );

                request.setAttribute(
                    "tongSoPhieuChoThanhToan",
                    0
                );
            }

            // ==================================
            // 7.3. LICH SU THANH TOAN
            // ==================================

            String maHoaDonStr =
                request.getParameter("maHoaDon");

            if (maHoaDonStr != null
                    && !maHoaDonStr.trim().isEmpty()) {

                int maHoaDon;

                try {

                    maHoaDon = Integer.parseInt(
                        maHoaDonStr.trim()
                    );

                } catch (NumberFormatException e) {

                    throw new IllegalArgumentException(
                        "Mã hóa đơn không hợp lệ."
                    );
                }

                if (maHoaDon <= 0) {

                    throw new IllegalArgumentException(
                        "Mã hóa đơn không hợp lệ."
                    );
                }

                // Kiểm tra hóa đơn có thuộc danh sách được phép xem.
                boolean duocXem = false;

                for (Map<String, Object> hoaDon : danhSachHoaDon) {

                    Object ma = hoaDon.get("maHoaDon");

                    if (ma instanceof Number
                            && ((Number) ma).intValue() == maHoaDon) {

                        duocXem = true;
                        break;
                    }
                }

                if (!duocXem) {

                    throw new IllegalArgumentException(
                        "Hóa đơn không tồn tại hoặc bạn "
                        + "không có quyền xem."
                    );
                }

                request.setAttribute(
                    "maHoaDonDangXem",
                    maHoaDon
                );

                request.setAttribute(
                    "lichSuThanhToan",
                    thanhToanDAO.getLichSuThanhToan(maHoaDon)
                );

            } else {

                request.setAttribute(
                    "lichSuThanhToan",
                    Collections.emptyList()
                );
            }

            // ==================================
            // 7.4. THONG BAO
            // ==================================

            layThongBao(request, session);

            // ==================================
            // 7.5. CHUYEN DEN GIAO DIEN
            // ==================================

            if (khachHang) {

                request.getRequestDispatcher(
                    "/khachhang/hoadon.jsp"
                ).forward(request, response);

            } else {

                request.getRequestDispatcher(
                    "/nhanvien/thanhtoan.jsp"
                ).forward(request, response);
            }

        } catch (Exception e) {

            e.printStackTrace();

            if (e instanceof IllegalArgumentException) {

                request.setAttribute(
                    "loi",
                    e.getMessage()
                );

            } else {

                request.setAttribute(
                    "loi",
                    "Không thể tải dữ liệu thanh toán. "
                    + "Vui lòng thử lại."
                );
            }

            // Dữ liệu mặc định khi có lỗi.
            request.setAttribute(
                "danhSachHoaDon",
                Collections.emptyList()
            );

            request.setAttribute(
                "danhSachPhieuChoThanhToan",
                Collections.emptyList()
            );

            request.setAttribute(
                "lichSuThanhToan",
                Collections.emptyList()
            );

            request.setAttribute(
                "tongSoHoaDon",
                0
            );

            request.setAttribute(
                "tongSoPhieuChoThanhToan",
                0
            );

            request.setAttribute(
                "laKhachHang",
                khachHang
            );

            request.setAttribute(
                "laQuanTriVien",
                laQuanTriVien(vaiTro)
            );

            request.setAttribute(
                "laNhanVien",
                laNhanVien(vaiTro)
            );

            if (khachHang) {

                request.getRequestDispatcher(
                    "/khachhang/hoadon.jsp"
                ).forward(request, response);

            } else {

                request.getRequestDispatcher(
                    "/nhanvien/thanhtoan.jsp"
                ).forward(request, response);
            }
        }
    }

    // ==========================================
    // 8. GHI NHAN THANH TOAN
    // ==========================================

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (!kiemTraDangNhap(session, response, request)) {
            return;
        }

        String vaiTro =
            String.valueOf(session.getAttribute("vaiTro"));

        boolean khachHang = laKhachHang(vaiTro);
        boolean nguoiQuanLy = laNguoiQuanLy(vaiTro);
        String hanhDong = request.getParameter("hanhDong");

        if (khachHang && "moPhongThanhToan".equals(hanhDong)) {
            try {
                int maPhieuSC = Integer.parseInt(request.getParameter("maPhieuSC"));
                String phuongThuc = request.getParameter("phuongThuc");
                String giaTriPhuongThuc;
                if ("QR_MO_PHONG".equals(phuongThuc)) {
                    giaTriPhuongThuc = "Chuyen khoan";
                } else if ("TAI_GARA_MO_PHONG".equals(phuongThuc)) {
                    giaTriPhuongThuc = "Tien mat";
                } else {
                    throw new IllegalArgumentException("Phương thức thanh toán không hợp lệ.");
                }

                int maKhachHang = layMaKhachHang(layMaTaiKhoan(session));
                List<Map<String, Object>> hoaDonKhach =
                    thanhToanDAO.getDanhSachHoaDonCuaKhachHang(maKhachHang);
                Map<String, Object> hoaDonCanTra = null;
                for (Map<String, Object> hd : hoaDonKhach) {
                    if (((Number) hd.get("maPhieuSC")).intValue() == maPhieuSC) {
                        hoaDonCanTra = hd;
                        break;
                    }
                }
                if (hoaDonCanTra == null) {
                    throw new IllegalArgumentException("Không tìm thấy hóa đơn của phiếu sửa chữa này.");
                }
                BigDecimal conNo = (BigDecimal) hoaDonCanTra.get("conNo");
                if (conNo == null || conNo.compareTo(BigDecimal.ZERO) <= 0) {
                    throw new IllegalArgumentException("Hóa đơn này đã được thanh toán đầy đủ.");
                }

                String ketQua = thanhToanDAO.ghiNhanThanhToanCuaKhachHang(
                    maPhieuSC, maKhachHang, conNo, giaTriPhuongThuc);
                session.setAttribute("thongBaoThanhToan",
                    ketQua + " (Đây là giao dịch mô phỏng, không phát sinh tiền thật.)");
            } catch (Exception e) {
                e.printStackTrace();
                session.setAttribute("loiThanhToan", e.getMessage() == null
                    ? "Không thể thực hiện thanh toán mô phỏng." : e.getMessage());
            }
            response.sendRedirect(request.getContextPath() + "/thanhtoan");
            return;
        }

        // Nhân viên/quản trị viên ghi nhận khoản tiền thực tế đã thu tại gara.
        if (!nguoiQuanLy) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                "Bạn không có quyền thực hiện thao tác này.");
            return;
        }

        try {
            // ==================================
            // 8.1. KIEM TRA HANH DONG
            // ==================================

            if (!"ghiNhanThanhToan".equals(hanhDong)) {

                throw new IllegalArgumentException(
                    "Hành động không hợp lệ."
                );
            }

            // ==================================
            // 8.2. LAY MA PHIEU SUA CHUA
            // ==================================

            String maPhieuStr =
                request.getParameter("maPhieuSC");

            if (maPhieuStr == null
                    || maPhieuStr.trim().isEmpty()) {

                throw new IllegalArgumentException(
                    "Vui lòng chọn phiếu sửa chữa."
                );
            }

            int maPhieuSC;

            try {

                maPhieuSC = Integer.parseInt(
                    maPhieuStr.trim()
                );

            } catch (NumberFormatException e) {

                throw new IllegalArgumentException(
                    "Mã phiếu sửa chữa không hợp lệ."
                );
            }

            if (maPhieuSC <= 0) {

                throw new IllegalArgumentException(
                    "Mã phiếu sửa chữa không hợp lệ."
                );
            }

            // ==================================
            // 8.3. LAY SO TIEN
            // ==================================

            String soTienStr =
                request.getParameter("soTien");

            if (soTienStr == null
                    || soTienStr.trim().isEmpty()) {

                throw new IllegalArgumentException(
                    "Vui lòng nhập số tiền thanh toán."
                );
            }

            BigDecimal soTien;

            try {

                soTien = new BigDecimal(
                    soTienStr.trim()
                );

            } catch (NumberFormatException e) {

                throw new IllegalArgumentException(
                    "Số tiền thanh toán không hợp lệ."
                );
            }

            if (soTien.compareTo(BigDecimal.ZERO) <= 0) {

                throw new IllegalArgumentException(
                    "Số tiền thanh toán phải lớn hơn 0."
                );
            }

            // ==================================
            // 8.4. LAY PHUONG THUC VA GHI CHU
            // ==================================

            String phuongThuc =
                request.getParameter("phuongThuc");

            String ghiChu =
                request.getParameter("ghiChu");

            // ==================================
            // 8.5. GOI DAO GHI NHAN THANH TOAN
            // ==================================

            String ketQua =
                thanhToanDAO.ghiNhanThanhToan(
                    maPhieuSC,
                    soTien,
                    phuongThuc,
                    ghiChu
                );

            session.setAttribute(
                "thongBaoThanhToan",
                ketQua
            );

        } catch (Exception e) {

            e.printStackTrace();

            session.setAttribute(
                "loiThanhToan",
                e.getMessage() == null
                    ? "Không thể ghi nhận thanh toán."
                    : e.getMessage()
            );
        }

        // Sau khi xử lý quay về trang thanh toán.
        dieuHuong(request, response);
    }
}
