package com.gara.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.mindrot.jbcrypt.BCrypt;

import com.gara.util.DBConnection;

public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        // 1. Lay du lieu tu form dang nhap
        String tenDangNhap = request.getParameter("tenDangNhap");
        String matKhau = request.getParameter("matKhau");

        // 2. Kiem tra du lieu nhap vao
        if (tenDangNhap == null || tenDangNhap.trim().isEmpty()
                || matKhau == null || matKhau.isEmpty()) {

            request.setAttribute("error",
                    "Vui long nhap day du ten dang nhap va mat khau!");

            request.getRequestDispatcher("/login.jsp")
                    .forward(request, response);
            return;
        }

        tenDangNhap = tenDangNhap.trim();

        // 3. Truy van thong tin tai khoan va vai tro
        String sql = "SELECT tk.MaTaiKhoan, tk.TenDangNhap, "
                   + "tk.MatKhau, tk.TrangThai, vt.TenVaiTro "
                   + "FROM TaiKhoan tk "
                   + "INNER JOIN VaiTro vt "
                   + "ON tk.MaVaiTro = vt.MaVaiTro "
                   + "WHERE tk.TenDangNhap = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, tenDangNhap);

            try (ResultSet rs = ps.executeQuery()) {

                // 4. Kiem tra tai khoan co ton tai khong
                if (!rs.next()) {

                    request.setAttribute("error",
                            "Ten dang nhap hoac mat khau khong chinh xac!");

                    request.getRequestDispatcher("/login.jsp")
                            .forward(request, response);
                    return;
                }

                int maTaiKhoan = rs.getInt("MaTaiKhoan");
                String tenTaiKhoan = rs.getString("TenDangNhap");
                String matKhauDB = rs.getString("MatKhau");
                String trangThai = rs.getString("TrangThai");
                String vaiTro = rs.getString("TenVaiTro");

                // 5. Kiem tra trang thai tai khoan
                if (!"Hoat dong".equalsIgnoreCase(
                        trangThai == null ? "" : trangThai.trim())) {

                    request.setAttribute("error",
                            "Tai khoan da bi khoa hoac chua duoc kich hoat!");

                    request.getRequestDispatcher("/login.jsp")
                            .forward(request, response);
                    return;
                }

                // 6. Kiem tra mat khau bang BCrypt
                boolean matKhauDung = false;

                if (matKhauDB != null && !matKhauDB.trim().isEmpty()) {
                    try {
                        matKhauDung = BCrypt.checkpw(
                                matKhau,
                                matKhauDB.trim()
                        );
                    } catch (IllegalArgumentException e) {
                        matKhauDung = false;
                    }
                }

                if (!matKhauDung) {

                    request.setAttribute("error",
                            "Ten dang nhap hoac mat khau khong chinh xac!");

                    request.getRequestDispatcher("/login.jsp")
                            .forward(request, response);
                    return;
                }

                // 7. Kiem tra vai tro tai khoan
                if (!"Admin".equalsIgnoreCase(vaiTro)
                        && !"NhanVien".equalsIgnoreCase(vaiTro)
                        && !"KhachHang".equalsIgnoreCase(vaiTro)) {

                    request.setAttribute("error",
                            "Vai tro tai khoan khong hop le!");

                    request.getRequestDispatcher("/login.jsp")
                            .forward(request, response);
                    return;
                }

                // 8. Tao session va thay doi Session ID
                HttpSession session = request.getSession(true);
                request.changeSessionId();

                // 9. Luu thong tin tai khoan vao session
                session.setAttribute("maTaiKhoan", maTaiKhoan);
                session.setAttribute("tenDangNhap", tenTaiKhoan);
                session.setAttribute("vaiTro", vaiTro);

                // 10. Ghi thong tin dang nhap vao Console
                System.out.println("===== DANG NHAP THANH CONG =====");
                System.out.println("Tai khoan: " + tenTaiKhoan);
                System.out.println("Ma tai khoan: " + maTaiKhoan);
                System.out.println("Vai tro: " + vaiTro);
                System.out.println("================================");

                // 11. Chuyen tat ca tai khoan den trang chu chung
                response.sendRedirect(
                        request.getContextPath() + "/index.jsp"
                );
            }

        } catch (Exception e) {

            e.printStackTrace();

            throw new ServletException(
                    "Loi khi xu ly dang nhap!", e
            );
        }
    }
}
