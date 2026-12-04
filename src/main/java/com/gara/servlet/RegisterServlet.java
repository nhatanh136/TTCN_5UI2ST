
package com.gara.servlet;

import com.gara.util.DBConnection;
import org.mindrot.jbcrypt.BCrypt;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Types;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class RegisterServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        // 1. Lấy thông tin từ form
        String hoTen = request.getParameter("hoTen");
        String soDienThoai = request.getParameter("soDienThoai");
        String email = request.getParameter("email");
        String diaChi = request.getParameter("diaChi");
        String tenDangNhap = request.getParameter("tenDangNhap");
        String matKhau = request.getParameter("matKhau");
        String xacNhanMatKhau = request.getParameter("xacNhanMatKhau");

        // 2. Kiểm tra dữ liệu bắt buộc
        if (hoTen == null || soDienThoai == null
                || tenDangNhap == null || matKhau == null
                || xacNhanMatKhau == null) {

            baoLoi(request, response,
                    "Vui lòng nhập đầy đủ thông tin!");
            return;
        }

        hoTen = hoTen.trim();
        soDienThoai = soDienThoai.trim();
        tenDangNhap = tenDangNhap.trim();

        if (email != null) {
            email = email.trim();

            if (email.isEmpty()) {
                email = null;
            }
        }

        if (diaChi != null) {
            diaChi = diaChi.trim();
        }

        // 3. Kiểm tra thông tin
        if (hoTen.isEmpty() || soDienThoai.isEmpty()
                || tenDangNhap.isEmpty() || matKhau.isEmpty()) {

            baoLoi(request, response,
                    "Vui lòng nhập đầy đủ thông tin!");
            return;
        }

        // 4. Chỉ cho phép khách hàng tự đăng ký
        String loaiTaiKhoan = "KhachHang";

        if (matKhau.length() < 6) {
            baoLoi(request, response,
                    "Mật khẩu phải có ít nhất 6 ký tự!");
            return;
        }

        if (!matKhau.equals(xacNhanMatKhau)) {
            baoLoi(request, response,
                    "Mật khẩu xác nhận không khớp!");
            return;
        }

        if (!soDienThoai.matches("[0-9]{9,15}")) {
            baoLoi(request, response,
                    "Số điện thoại không hợp lệ!");
            return;
        }

        if (email != null && !email.matches(
                "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) {

            baoLoi(request, response,
                    "Email không hợp lệ!");
            return;
        }

        Connection conn = null;

        try {
            // 5. Kết nối database
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            // 6. Kiểm tra tên đăng nhập đã tồn tại
            String sqlKiemTra =
                    "SELECT MaTaiKhoan FROM TaiKhoan "
                  + "WHERE TenDangNhap = ?";

            try (PreparedStatement ps =
                    conn.prepareStatement(sqlKiemTra)) {

                ps.setString(1, tenDangNhap);

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        conn.rollback();

                        baoLoi(request, response,
                                "Tên đăng nhập đã tồn tại!");
                        return;
                    }
                }
            }

            // 7. Kiểm tra email đã tồn tại
            if (email != null) {

                String sqlEmail =
                        "SELECT MaTaiKhoan FROM TaiKhoan "
                      + "WHERE Email = ?";

                try (PreparedStatement ps =
                        conn.prepareStatement(sqlEmail)) {

                    ps.setString(1, email);

                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            conn.rollback();

                            baoLoi(request, response,
                                    "Email đã được sử dụng!");
                            return;
                        }
                    }
                }
            }

            // 8. Lấy mã vai trò KhachHang
            int maVaiTro;

            String sqlVaiTro =
                    "SELECT MaVaiTro FROM VaiTro "
                  + "WHERE TenVaiTro = ?";

            try (PreparedStatement ps =
                    conn.prepareStatement(sqlVaiTro)) {

                ps.setString(1, loaiTaiKhoan);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        throw new Exception(
                                "Không tìm thấy vai trò KhachHang!");
                    }

                    maVaiTro = rs.getInt("MaVaiTro");
                }
            }

            // 9. Mã hóa mật khẩu bằng BCrypt
            String matKhauMaHoa =
                    BCrypt.hashpw(matKhau, BCrypt.gensalt(10));

            // 10. Tạo tài khoản khách hàng
            String sqlTaiKhoan =
                    "INSERT INTO TaiKhoan "
                  + "(MaVaiTro, TenDangNhap, MatKhau, Email, TrangThai) "
                  + "VALUES (?, ?, ?, ?, ?)";

            int maTaiKhoan;

            try (PreparedStatement ps = conn.prepareStatement(
                    sqlTaiKhoan, Statement.RETURN_GENERATED_KEYS)) {

                ps.setInt(1, maVaiTro);
                ps.setString(2, tenDangNhap);
                ps.setString(3, matKhauMaHoa);

                if (email == null) {
                    ps.setNull(4, Types.VARCHAR);
                } else {
                    ps.setString(4, email);
                }

                ps.setString(5, "Hoat dong");

                ps.executeUpdate();

                // Lấy mã tài khoản vừa tạo
                try (ResultSet rs = ps.getGeneratedKeys()) {

                    if (!rs.next()) {
                        throw new Exception(
                                "Không lấy được mã tài khoản mới!");
                    }

                    maTaiKhoan = rs.getInt(1);
                }
            }

            // 11. Tạo hồ sơ khách hàng
            String sqlKhachHang =
                    "INSERT INTO KhachHang "
                  + "(MaTaiKhoan, HoTen, SoDienThoai, Email, DiaChi) "
                  + "VALUES (?, ?, ?, ?, ?)";

            try (PreparedStatement ps =
                    conn.prepareStatement(sqlKhachHang)) {

                ps.setInt(1, maTaiKhoan);
                ps.setString(2, hoTen);
                ps.setString(3, soDienThoai);

                if (email == null) {
                    ps.setNull(4, Types.VARCHAR);
                } else {
                    ps.setString(4, email);
                }

                if (diaChi == null || diaChi.isEmpty()) {
                    ps.setNull(5, Types.VARCHAR);
                } else {
                    ps.setString(5, diaChi);
                }

                ps.executeUpdate();
            }

            // 12. Xác nhận lưu dữ liệu
            conn.commit();

            System.out.println("===== DANG KY THANH CONG =====");
            System.out.println("Ma tai khoan: " + maTaiKhoan);
            System.out.println("Ten dang nhap: " + tenDangNhap);
            System.out.println("Vai tro: KhachHang");
            System.out.println("==============================");

            // 13. Chuyển đến trang đăng nhập
            response.sendRedirect(
                    request.getContextPath()
                    + "/login.jsp?dangKy=thanhcong"
            );

        } catch (Exception e) {

            // 14. Có lỗi thì hoàn tác giao dịch
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (Exception ex) {
                    e.addSuppressed(ex);
                }
            }

            e.printStackTrace();

            baoLoi(request, response,
                    "Đăng ký không thành công. "
                  + "Vui lòng kiểm tra lại thông tin!");

        } finally {

            // 15. Đóng kết nối
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        }
    }

    // Hàm hiển thị thông báo lỗi
    private void baoLoi(HttpServletRequest request,
                        HttpServletResponse response,
                        String thongBao)
            throws ServletException, IOException {

        request.setAttribute("error", thongBao);

        request.getRequestDispatcher("/login.jsp")
                .forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.sendRedirect(
                request.getContextPath() + "/login.jsp"
        );
    }
}
