
package com.gara.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Time;
import java.text.Normalizer;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeParseException;
import java.util.List;
import java.util.Locale;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.gara.Dao.LichHenDAO;
import com.gara.Model.XeOTo;
import com.gara.util.DBConnection;

public class DatLichServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private LichHenDAO lichHenDAO;

    @Override
    public void init() throws ServletException {
        lichHenDAO = new LichHenDAO();
        System.out.println("Da khoi tao DatLichServlet!");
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

    private boolean laNhanVien(String vaiTro) {
        String role = chuanHoaVaiTro(vaiTro);

        return role.equals("nhanvien")
                || role.equals("employee");
    }

    private boolean laAdmin(String vaiTro) {
        String role = chuanHoaVaiTro(vaiTro);

        return role.equals("admin")
                || role.equals("quantri");
    }

    private boolean laKhachHang(String vaiTro) {
        String role = chuanHoaVaiTro(vaiTro);

        return role.equals("khachhang")
                || role.equals("customer");
    }

    // ==========================================
    // 2. KIEM TRA DANG NHAP
    // ==========================================

    private boolean kiemTraDangNhap(HttpSession session) {

        return session != null
                && session.getAttribute("maTaiKhoan") != null
                && session.getAttribute("vaiTro") != null;
    }

    private String layVaiTro(HttpSession session) {

        Object giaTri = session.getAttribute("vaiTro");

        return giaTri == null
                ? ""
                : giaTri.toString().trim();
    }

    private int layMaTaiKhoan(HttpSession session) {

        Object giaTri = session.getAttribute("maTaiKhoan");

        if (giaTri instanceof Number) {
            return ((Number) giaTri).intValue();
        }

        if (giaTri instanceof String) {
            return Integer.parseInt(((String) giaTri).trim());
        }

        throw new IllegalArgumentException(
                "Ma tai khoan trong Session khong hop le!"
        );
    }

    // ==========================================
    // 3. DO GET
    // ==========================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        System.out.println("========== DATLICH DOGET ==========");

        HttpSession session = request.getSession(false);

        if (!kiemTraDangNhap(session)) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp"
            );
            return;
        }

        String vaiTro = layVaiTro(session);

        System.out.println("Ma tai khoan: "
                + session.getAttribute("maTaiKhoan"));

        System.out.println("Vai tro: " + vaiTro);

        try {

            // NHAN VIEN VA ADMIN
            if (laNhanVien(vaiTro) || laAdmin(vaiTro)) {

                System.out.println(
                        "Nhan vien/Admin truy cap quan ly lich hen."
                );

                hienThiQuanLyLichHen(request, response);
                return;
            }

            // KHACH HANG
            if (laKhachHang(vaiTro)) {

                int maTaiKhoan = layMaTaiKhoan(session);
                int maKhachHang = layMaKhachHang(maTaiKhoan);

                if (maKhachHang == -1) {

                    response.sendRedirect(
                            request.getContextPath() + "/index.jsp"
                    );
                    return;
                }

                String chucNang =
                        request.getParameter("chucNang");

                // KHACH HANG XEM LICH HEN CUA MINH
                if ("lichcuatoi".equals(chucNang)) {

                    hienThiLichHenCuaKhachHang(
                            request,
                            response,
                            maKhachHang
                    );
                    return;
                }

                // MAC DINH: TRANG DAT LICH
                hienThiTrangDatLich(
                        request,
                        response,
                        maKhachHang
                );
                return;
            }

            response.sendRedirect(
                    request.getContextPath() + "/index.jsp"
            );

        } catch (Exception e) {

            e.printStackTrace();

            throw new ServletException(
                    "Loi khi hien thi trang lich hen!",
                    e
            );
        }
    }

    // ==========================================
    // 4. DO POST
    // ==========================================

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (!kiemTraDangNhap(session)) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp"
            );
            return;
        }

        String vaiTro = layVaiTro(session);

        System.out.println("========== DATLICH DOPOST ==========");
        System.out.println("Tai khoan: "
                + session.getAttribute("maTaiKhoan"));
        System.out.println("Vai tro: " + vaiTro);

        // NHAN VIEN HOAC ADMIN CAP NHAT LICH HEN
        if (laNhanVien(vaiTro) || laAdmin(vaiTro)) {

            xuLyCapNhatLichHen(
                    request,
                    response,
                    laNhanVien(vaiTro)
            );
            return;
        }

        // CHI KHACH HANG DUOC DAT LICH
        if (!laKhachHang(vaiTro)) {

            response.sendRedirect(
                    request.getContextPath() + "/index.jsp"
            );
            return;
        }

        try {

            int maTaiKhoan = layMaTaiKhoan(session);
            int maKhachHang = layMaKhachHang(maTaiKhoan);

            if (maKhachHang == -1) {

                response.sendRedirect(
                        request.getContextPath() + "/index.jsp"
                );
                return;
            }

            // LAY DU LIEU TU FORM
            String maXeStr = request.getParameter("maXe");
            String maDichVuStr = request.getParameter("maDichVu");
            String ngayHenStr = request.getParameter("ngayHen");
            String gioHenStr = request.getParameter("gioHen");
            String noiDung = request.getParameter("noiDung");

            // KIEM TRA THONG TIN BAT BUOC
            if (maXeStr == null
                    || maDichVuStr == null
                    || ngayHenStr == null
                    || gioHenStr == null
                    || maXeStr.trim().isEmpty()
                    || maDichVuStr.trim().isEmpty()
                    || ngayHenStr.trim().isEmpty()
                    || gioHenStr.trim().isEmpty()) {

                hienThiLoi(
                        request,
                        response,
                        maKhachHang,
                        "Vui long chon xe, dich vu, ngay va gio hen!"
                );
                return;
            }

            int maXe;
            int maDichVu;
            LocalDate ngayHen;
            LocalTime gioHen;

            try {

                maXe = Integer.parseInt(maXeStr.trim());
                maDichVu = Integer.parseInt(maDichVuStr.trim());
                ngayHen = LocalDate.parse(ngayHenStr.trim());
                gioHen = LocalTime.parse(gioHenStr.trim());

            } catch (NumberFormatException
                    | DateTimeParseException e) {

                hienThiLoi(
                        request,
                        response,
                        maKhachHang,
                        "Thong tin xe, dich vu, ngay hen hoac gio hen khong hop le!"
                );
                return;
            }

            // KIEM TRA MA XE
            if (maXe <= 0) {

                hienThiLoi(
                        request,
                        response,
                        maKhachHang,
                        "Vui long chon xe hop le!"
                );
                return;
            }

            // KIEM TRA MA DICH VU
            if (maDichVu <= 0
                    || !lichHenDAO.kiemTraDichVu(maDichVu)) {

                hienThiLoi(
                        request,
                        response,
                        maKhachHang,
                        "Dich vu khong hop le hoac da ngung ap dung!"
                );
                return;
            }

            // KIEM TRA GIO LAM VIEC: 07:00 - 17:00
            if (gioHen.isBefore(LocalTime.of(7, 0))
                    || gioHen.isAfter(LocalTime.of(17, 0))) {

                hienThiLoi(
                        request,
                        response,
                        maKhachHang,
                        "Gio hen phai trong khoang 07:00 - 17:00!"
                );
                return;
            }

            // KIEM TRA DAT TRUOC IT NHAT 24 GIO
            LocalDateTime thoiGianHienTai =
                    LocalDateTime.now();

            LocalDateTime thoiGianHen =
                    ngayHen.atTime(gioHen);

            System.out.println("===== KIEM TRA DAT LICH =====");
            System.out.println("Thoi gian hien tai: "
                    + thoiGianHienTai);
            System.out.println("Thoi gian hen: "
                    + thoiGianHen);

            if (thoiGianHen.isBefore(
                    thoiGianHienTai.plusHours(24))) {

                hienThiLoi(
                        request,
                        response,
                        maKhachHang,
                        "Lich hen phai duoc dat truoc it nhat 24 gio!"
                );
                return;
            }

            // KIEM TRA XE CO THUOC KHACH HANG KHONG
            if (!lichHenDAO.kiemTraXeCuaKhachHang(
                    maXe,
                    maKhachHang)) {

                hienThiLoi(
                        request,
                        response,
                        maKhachHang,
                        "Xe khong hop le hoac khong thuoc khach hang!"
                );
                return;
            }

            // LUU LICH HEN KEM MA DICH VU
            boolean ketQua = lichHenDAO.datLich(
                    maKhachHang,
                    maXe,
                    maDichVu,
                    Date.valueOf(ngayHen),
                    Time.valueOf(gioHen),
                    noiDung
            );

            if (ketQua) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/datlich?thongBao=thanhcong"
                );

            } else {

                hienThiLoi(
                        request,
                        response,
                        maKhachHang,
                        "Dat lich that bai, vui long thu lai!"
                );
            }

        } catch (Exception e) {

            e.printStackTrace();

            throw new ServletException(
                    "Loi khi xu ly dat lich!",
                    e
            );
        }
    }

    // ==========================================
    // 5. NHAN VIEN XAC NHAN LICH HEN
    // ==========================================

    private void xuLyCapNhatLichHen(
            HttpServletRequest request,
            HttpServletResponse response,
            boolean laNhanVien)
            throws ServletException, IOException {

        String maLichHenStr =
                request.getParameter("maLichHen");

        String hanhDong =
                request.getParameter("hanhDong");

        try {

            if (maLichHenStr == null || hanhDong == null) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/datlich?thongBao=thatbai"
                );
                return;
            }

            int maLichHen = Integer.parseInt(
                    maLichHenStr.trim()
            );

            if (maLichHen <= 0) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/datlich?thongBao=thatbai"
                );
                return;
            }

            String trangThai;

            if ("xacNhan".equals(hanhDong)) {

                trangThai = "Da xac nhan";

            } else if ("tuChoi".equals(hanhDong)
                    && !laNhanVien) {

                // ADMIN VAN GIU QUYEN TU CHOI
                trangThai = "Da huy";

            } else {

                // NHAN VIEN KHONG DUOC HUY HOAC TU CHOI
                response.sendRedirect(
                        request.getContextPath()
                        + "/datlich?thongBao=thatbai"
                );
                return;
            }

            boolean ketQua = lichHenDAO.capNhatTrangThai(
                    maLichHen,
                    trangThai
            );

            String thongBao = ketQua
                    ? "thanhcong"
                    : "thatbai";

            response.sendRedirect(
                    request.getContextPath()
                    + "/datlich?thongBao=" + thongBao
            );

        } catch (NumberFormatException e) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/datlich?thongBao=thatbai"
            );

        } catch (Exception e) {

            e.printStackTrace();

            throw new ServletException(
                    "Loi cap nhat trang thai lich hen!",
                    e
            );
        }
    }

    // ==========================================
    // 6. LAY MA KHACH HANG TU MA TAI KHOAN
    // ==========================================

    private int layMaKhachHang(int maTaiKhoan)
            throws Exception {

        String sql =
                "SELECT MaKhachHang "
                + "FROM khachhang "
                + "WHERE MaTaiKhoan = ?";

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
    // 7. HIEN THI TRANG DAT LICH KHACH HANG
    // ==========================================

    private void hienThiTrangDatLich(
            HttpServletRequest request,
            HttpServletResponse response,
            int maKhachHang)
            throws Exception {

        List<XeOTo> danhSachXe =
                lichHenDAO.getDanhSachXe(maKhachHang);

        List<Map<String, Object>> danhSachDichVu =
                lichHenDAO.getDanhSachDichVu();

        request.setAttribute(
                "danhSachXe",
                danhSachXe
        );

        request.setAttribute(
                "danhSachDichVu",
                danhSachDichVu
        );

        request.getRequestDispatcher(
                "/khachhang/datlich.jsp"
        ).forward(request, response);
    }

    // ==========================================
    // 8. HIEN THI TRANG QUAN LY LICH HEN
    // ==========================================

    private void hienThiQuanLyLichHen(
            HttpServletRequest request,
            HttpServletResponse response)
            throws Exception {

        System.out.println(
                "DA VAO HAM QUAN LY LICH HEN!"
        );

        String boLoc = request.getParameter("boLoc");
        if (!"cho-xac-nhan".equals(boLoc)
                && !"hom-nay".equals(boLoc)) {
            boLoc = null;
        }

        List<Map<String, Object>> danhSach =
                lichHenDAO.getDanhSachLichHen(boLoc);

        System.out.println(
                "So luong lich hen: "
                + (danhSach == null ? 0 : danhSach.size())
                + " | Bo loc: " + (boLoc == null ? "tat-ca" : boLoc)
        );

        request.setAttribute("boLocLichHen", boLoc);
        request.setAttribute("danhSachLichHen", danhSach);

        request.getRequestDispatcher(
                "/nhanvien/quanlylichhen.jsp"
        ).forward(request, response);
    }

    // ==========================================
    // 9. HIEN THI LICH HEN CUA KHACH HANG
    // ==========================================

    private void hienThiLichHenCuaKhachHang(
            HttpServletRequest request,
            HttpServletResponse response,
            int maKhachHang)
            throws Exception {

        System.out.println(
                "DA VAO HAM XEM LICH HEN CUA KHACH HANG!"
        );

        List<Map<String, Object>> danhSach =
                lichHenDAO.getDanhSachLichHenCuaKhachHang(
                        maKhachHang
                );

        System.out.println(
                "So lich hen cua khach hang: "
                + (danhSach == null ? 0 : danhSach.size())
        );

        request.setAttribute(
                "danhSachLichHen",
                danhSach
        );

        request.getRequestDispatcher(
                "/khachhang/lichhen-cua-toi.jsp"
        ).forward(request, response);
    }

    // ==========================================
    // 10. HIEN THI LOI DAT LICH
    // ==========================================

    private void hienThiLoi(
            HttpServletRequest request,
            HttpServletResponse response,
            int maKhachHang,
            String thongBao)
            throws ServletException, IOException {

        request.setAttribute("error", thongBao);

        try {

            List<XeOTo> danhSachXe =
                    lichHenDAO.getDanhSachXe(maKhachHang);

            List<Map<String, Object>> danhSachDichVu =
                    lichHenDAO.getDanhSachDichVu();

            request.setAttribute(
                    "danhSachXe",
                    danhSachXe
            );

            request.setAttribute(
                    "danhSachDichVu",
                    danhSachDichVu
            );

            request.getRequestDispatcher(
                    "/khachhang/datlich.jsp"
            ).forward(request, response);

        } catch (Exception e) {

            e.printStackTrace();

            throw new ServletException(
                    "Khong the tai lai trang dat lich!",
                    e
            );
        }
    }
}
