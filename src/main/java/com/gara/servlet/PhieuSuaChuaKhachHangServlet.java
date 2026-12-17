
package com.gara.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.Normalizer;
import java.util.List;
import java.util.Locale;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.gara.Dao.PhieuSuaChuaDAO;
import com.gara.util.DBConnection;

@WebServlet("/khachhang/phieusuachua")
public class PhieuSuaChuaKhachHangServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private PhieuSuaChuaDAO phieuSuaChuaDAO;

    @Override
    public void init() throws ServletException {
        phieuSuaChuaDAO = new PhieuSuaChuaDAO();
    }

    // ==========================================
    // 1. CHUAN HOA VA KIEM TRA VAI TRO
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

    private boolean kiemTraQuyen(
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

        if (!laKhachHang(
                String.valueOf(session.getAttribute("vaiTro")))) {

            response.sendRedirect(
                request.getContextPath() + "/index.jsp"
            );

            return false;
        }

        return true;
    }

    // ==========================================
    // 2. LAY MA TAI KHOAN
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
    // 3. LAY MA KHACH HANG TU DATABASE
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
    // 4. HIEN THI PHIEU SUA CHUA CUA KHACH HANG
    // ==========================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (!kiemTraQuyen(session, response, request)) {
            return;
        }

        try {

            int maTaiKhoan = layMaTaiKhoan(session);

            int maKhachHang =
                layMaKhachHang(maTaiKhoan);

            if (maKhachHang <= 0) {

                response.sendRedirect(
                    request.getContextPath() + "/index.jsp"
                );

                return;
            }

            // Lấy danh sách phiếu của khách hàng hiện tại.
            List<Map<String, Object>> danhSach =
                phieuSuaChuaDAO.getDanhSachPhieuSuaChuaCuaKhachHang(
                    maKhachHang
                );

            // Lấy thông tin và chi tiết báo giá.
            for (Map<String, Object> phieu : danhSach) {

                Object giaTriMaBaoGia =
                    phieu.get("maBaoGia");

                if (giaTriMaBaoGia == null) {
                    phieu.put("thongTinBaoGia", null);
                    phieu.put("chiTietBaoGia", null);
                    continue;
                }

                int maBaoGia =
                    ((Number) giaTriMaBaoGia).intValue();

                Map<String, Object> baoGia =
                    phieuSuaChuaDAO.getThongTinBaoGiaCuaKhachHang(
                        maBaoGia,
                        maKhachHang
                    );

                List<Map<String, Object>> chiTiet =
                    phieuSuaChuaDAO.getChiTietBaoGiaCuaKhachHang(
                        maBaoGia,
                        maKhachHang
                    );

                phieu.put("thongTinBaoGia", baoGia);
                phieu.put("chiTietBaoGia", chiTiet);
            }

            request.setAttribute(
                "danhSachPhieuSuaChua",
                danhSach
            );

            request.setAttribute(
                "tongSoPhieu",
                danhSach.size()
            );

            // Thống kê trạng thái phiếu.
            int choXuLy = 0;
            int dangSuaChua = 0;
            int hoanThanh = 0;

            for (Map<String, Object> phieu : danhSach) {

                String trangThai =
                    String.valueOf(phieu.get("trangThai"));

                if ("Moi tiep nhan".equals(trangThai)
                        || "Cho duyet bao gia".equals(trangThai)) {

                    choXuLy++;

                } else if ("Dang sua chua".equals(trangThai)) {

                    dangSuaChua++;

                } else if ("Hoan thanh".equals(trangThai)
                        || "Da giao xe".equals(trangThai)) {

                    hoanThanh++;
                }
            }

            request.setAttribute("choXuLy", choXuLy);
            request.setAttribute("dangSuaChua", dangSuaChua);
            request.setAttribute("hoanThanh", hoanThanh);

            // Thông báo sau khi khách hàng đồng ý báo giá.
            Object thongBao =
                session.getAttribute("thongBaoBaoGia");

            Object loi =
                session.getAttribute("loiBaoGia");

            if (thongBao != null) {

                request.setAttribute(
                    "thongBaoBaoGia",
                    thongBao
                );

                session.removeAttribute("thongBaoBaoGia");
            }

            if (loi != null) {

                request.setAttribute(
                    "loiBaoGia",
                    loi
                );

                session.removeAttribute("loiBaoGia");
            }

            request.getRequestDispatcher(
                "/khachhang/phieusuachua.jsp"
            ).forward(request, response);

        } catch (Exception e) {

            e.printStackTrace();

            throw new ServletException(
                "Lỗi khi hiển thị phiếu sửa chữa của khách hàng.",
                e
            );
        }
    }

    // ==========================================
    // 5. KHACH HANG DONG Y BAO GIA
    // ==========================================

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (!kiemTraQuyen(session, response, request)) {
            return;
        }

        try {

            String hanhDong =
                request.getParameter("hanhDong");

            if (!"xacNhanBaoGia".equals(hanhDong)) {

                throw new SQLException(
                    "Hành động không hợp lệ."
                );
            }

            String maBaoGiaStr =
                request.getParameter("maBaoGia");

            if (maBaoGiaStr == null
                    || maBaoGiaStr.trim().isEmpty()) {

                throw new SQLException(
                    "Không tìm thấy mã báo giá."
                );
            }

            int maBaoGia =
                Integer.parseInt(maBaoGiaStr.trim());

            if (maBaoGia <= 0) {

                throw new SQLException(
                    "Mã báo giá không hợp lệ."
                );
            }

            // Không lấy MaKhachHang từ form.
            // Luôn xác định từ tài khoản đăng nhập.
            int maTaiKhoan =
                layMaTaiKhoan(session);

            int maKhachHang =
                layMaKhachHang(maTaiKhoan);

            if (maKhachHang <= 0) {

                throw new SQLException(
                    "Không tìm thấy thông tin khách hàng."
                );
            }

            // Kiểm tra báo giá có thuộc khách hàng hiện tại.
            Map<String, Object> baoGia =
                phieuSuaChuaDAO.getThongTinBaoGiaCuaKhachHang(
                    maBaoGia,
                    maKhachHang
                );

            if (baoGia == null) {

                throw new SQLException(
                    "Báo giá không tồn tại hoặc không thuộc tài khoản của bạn."
                );
            }

            // Kiểm tra báo giá còn chờ duyệt.
            String trangThai =
                String.valueOf(baoGia.get("trangThai"));

            if (!"Cho duyet bao gia".equals(trangThai)) {

                throw new SQLException(
                    "Báo giá này không còn ở trạng thái chờ duyệt."
                );
            }

            // DAO xử lý cập nhật trong cùng transaction.
            boolean thanhCong =
                phieuSuaChuaDAO.khachHangDuyetBaoGia(
                    maBaoGia,
                    maKhachHang
                );

            if (!thanhCong) {

                throw new SQLException(
                    "Không thể xác nhận báo giá."
                );
            }

            session.setAttribute(
                "thongBaoBaoGia",
                "Bạn đã đồng ý báo giá. Gara có thể tiến hành sửa chữa."
            );

        } catch (NumberFormatException e) {

            session.setAttribute(
                "loiBaoGia",
                "Mã báo giá không hợp lệ."
            );

        } catch (Exception e) {

            e.printStackTrace();

            session.setAttribute(
                "loiBaoGia",
                e.getMessage() == null
                    ? "Không thể xác nhận báo giá."
                    : e.getMessage()
            );
        }

        // PRG: POST -> Redirect -> GET.
        response.sendRedirect(
            request.getContextPath()
            + "/khachhang/phieusuachua"
        );
    }
}
