
package com.gara.servlet;

import java.io.IOException;
import java.time.Year;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.gara.Dao.XeOToDAO;
import com.gara.Model.XeOTo;

@WebServlet("/dangkyxe")
public class DangKyXeServlet extends HttpServlet {

    private XeOToDAO xeOToDAO;

    @Override
    public void init() throws ServletException {
        xeOToDAO = new XeOToDAO();
    }

    // Kiem tra tai khoan dang dang nhap
    private boolean kiemTraDangNhap(HttpSession session) {
        return session != null
                && session.getAttribute("maTaiKhoan") != null;
    }

    // Kiem tra quyen khach hang
    private boolean laKhachHang(HttpSession session) {
        if (!kiemTraDangNhap(session)) {
            return false;
        }

        String vaiTro = (String) session.getAttribute("vaiTro");

        return vaiTro != null
                && vaiTro.equalsIgnoreCase("KhachHang");
    }

    // Hien thi trang dang ky xe
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (!kiemTraDangNhap(session)) {
            response.sendRedirect(
                request.getContextPath() + "/login.jsp"
            );
            return;
        }

        if (!laKhachHang(session)) {
            response.sendRedirect(
                request.getContextPath() + "/index.jsp"
            );
            return;
        }

        request.getRequestDispatcher("/khachhang/dangkyxe.jsp")
               .forward(request, response);
    }

    // Xu ly dang ky xe
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        // Kiem tra session
        if (!kiemTraDangNhap(session)) {
            response.sendRedirect(
                request.getContextPath() + "/login.jsp"
            );
            return;
        }

        // Kiem tra quyen
        if (!laKhachHang(session)) {
            response.sendRedirect(
                request.getContextPath() + "/index.jsp"
            );
            return;
        }

        // Kiem tra session tren Tomcat
        System.out.println("===== KIEM TRA DANG KY XE =====");
        System.out.println("Session ID: " + session.getId());
        System.out.println("MaTaiKhoan: "
                + session.getAttribute("maTaiKhoan"));
        System.out.println("VaiTro: "
                + session.getAttribute("vaiTro"));

        try {

            // Lay ma tai khoan
            int maTaiKhoan = Integer.parseInt(
                session.getAttribute("maTaiKhoan").toString()
            );

            // Tim ma khach hang
            int maKhachHang = xeOToDAO.getMaKhachHang(maTaiKhoan);

            if (maKhachHang == -1) {
                hienThiLoi(
                    request,
                    response,
                    "Không tìm thấy thông tin khách hàng của tài khoản này."
                );
                return;
            }

            // Lay du lieu tu form
            String bienSoXe = request.getParameter("bienSoXe");
            String hangXe = request.getParameter("hangXe");
            String dongXe = request.getParameter("dongXe");
            String nam = request.getParameter("namSanXuat");

            // Kiem tra bien so va hang xe
            if (bienSoXe == null || bienSoXe.trim().isEmpty()
                    || hangXe == null || hangXe.trim().isEmpty()) {

                hienThiLoi(
                    request,
                    response,
                    "Vui lòng nhập biển số xe và hãng xe."
                );
                return;
            }

            // Kiem tra nam san xuat
            Integer namSanXuat = null;

            if (nam != null && !nam.trim().isEmpty()) {

                namSanXuat = Integer.parseInt(nam.trim());

                if (namSanXuat < 1900
                        || namSanXuat > Year.now().getValue()) {

                    hienThiLoi(
                        request,
                        response,
                        "Năm sản xuất không hợp lệ."
                    );
                    return;
                }
            }

            // Tao doi tuong xe
            XeOTo xe = new XeOTo();

            xe.setMaKhachHang(maKhachHang);
            xe.setBienSoXe(bienSoXe.trim());
            xe.setHangXe(hangXe.trim());
            xe.setDongXe(
                dongXe == null ? "" : dongXe.trim()
            );
            xe.setNamSanXuat(namSanXuat);

            // Luu xe vao database
            boolean ketQua = xeOToDAO.themXe(xe);

            if (ketQua) {

                System.out.println("Dang ky xe thanh cong!");

                response.sendRedirect(
                    request.getContextPath() + "/datlich"
                );

            } else {

                System.out.println("Dang ky xe that bai!");

                hienThiLoi(
                    request,
                    response,
                    "Đăng ký xe thất bại. Vui lòng kiểm tra lại thông tin."
                );
            }

        } catch (NumberFormatException e) {

            hienThiLoi(
                request,
                response,
                "Năm sản xuất không hợp lệ."
            );

        } catch (Exception e) {

            e.printStackTrace();

            throw new ServletException(
                "Lỗi khi đăng ký xe.",
                e
            );
        }
    }

    // Hien thi loi tren trang dang ky xe
    private void hienThiLoi(HttpServletRequest request,
                            HttpServletResponse response,
                            String thongBao)
            throws ServletException, IOException {

        request.setAttribute("error", thongBao);

        request.getRequestDispatcher("/khachhang/dangkyxe.jsp")
               .forward(request, response);
    }
}
