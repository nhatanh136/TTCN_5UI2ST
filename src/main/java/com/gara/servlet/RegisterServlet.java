package com.gara.servlet;

import com.gara.util.DBConnection;
import org.mindrot.jbcrypt.BCrypt;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Types;
import java.util.regex.Pattern;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class RegisterServlet extends HttpServlet {
    private static final Pattern EMAIL = Pattern.compile(
            "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String lienHe = request.getParameter("thongTinLienHe");
        String tenDangNhap = request.getParameter("tenDangNhap");
        String matKhau = request.getParameter("matKhau");
        String xacNhan = request.getParameter("xacNhanMatKhau");

        lienHe = lienHe == null ? "" : lienHe.trim();
        tenDangNhap = tenDangNhap == null ? "" : tenDangNhap.trim();
        matKhau = matKhau == null ? "" : matKhau;
        xacNhan = xacNhan == null ? "" : xacNhan;

        if (lienHe.isEmpty() || tenDangNhap.isEmpty() || matKhau.isEmpty() || xacNhan.isEmpty()) {
            baoLoi(request, response, "Vui lòng nhập đầy đủ 4 thông tin!");
            return;
        }
        if (matKhau.length() < 6) {
            baoLoi(request, response, "Mật khẩu phải có ít nhất 6 ký tự!");
            return;
        }
        if (!matKhau.equals(xacNhan)) {
            baoLoi(request, response, "Mật khẩu xác nhận không khớp!");
            return;
        }

        String soDienThoai = null;
        String email = null;
        if (lienHe.matches("[0-9]{9,15}")) {
            soDienThoai = lienHe;
        } else if (EMAIL.matcher(lienHe).matches()) {
            email = lienHe;
        } else {
            baoLoi(request, response, "Vui lòng nhập số điện thoại hoặc địa chỉ Gmail hợp lệ!");
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT MaTaiKhoan FROM TaiKhoan WHERE TenDangNhap = ?")) {
                    ps.setString(1, tenDangNhap);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) throw new IllegalArgumentException("Tên đăng nhập đã tồn tại!");
                    }
                }

                if (email != null) {
                    try (PreparedStatement ps = conn.prepareStatement(
                            "SELECT MaTaiKhoan FROM TaiKhoan WHERE Email = ?")) {
                        ps.setString(1, email);
                        try (ResultSet rs = ps.executeQuery()) {
                            if (rs.next()) throw new IllegalArgumentException("Gmail đã được sử dụng!");
                        }
                    }
                }
                if (soDienThoai != null) {
                    try (PreparedStatement ps = conn.prepareStatement(
                            "SELECT MaKhachHang FROM KhachHang WHERE SoDienThoai = ?")) {
                        ps.setString(1, soDienThoai);
                        try (ResultSet rs = ps.executeQuery()) {
                            if (rs.next()) throw new IllegalArgumentException("Số điện thoại đã được sử dụng!");
                        }
                    }
                }

                int maVaiTro;
                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT MaVaiTro FROM VaiTro WHERE TenVaiTro = ?")) {
                    ps.setString(1, "KhachHang");
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) throw new Exception("Không tìm thấy vai trò KhachHang!");
                        maVaiTro = rs.getInt("MaVaiTro");
                    }
                }

                int maTaiKhoan;
                String sqlTaiKhoan = "INSERT INTO TaiKhoan (MaVaiTro, TenDangNhap, MatKhau, Email, TrangThai) VALUES (?, ?, ?, ?, ?)";
                try (PreparedStatement ps = conn.prepareStatement(sqlTaiKhoan, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setInt(1, maVaiTro);
                    ps.setString(2, tenDangNhap);
                    ps.setString(3, BCrypt.hashpw(matKhau, BCrypt.gensalt(10)));
                    if (email == null) ps.setNull(4, Types.VARCHAR); else ps.setString(4, email);
                    ps.setString(5, "Hoat dong");
                    ps.executeUpdate();
                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (!rs.next()) throw new Exception("Không lấy được mã tài khoản mới!");
                        maTaiKhoan = rs.getInt(1);
                    }
                }

                // HoTen dùng tên đăng nhập làm tên hiển thị mặc định; khách có thể cập nhật hồ sơ sau.
                String sqlKhachHang = "INSERT INTO KhachHang (MaTaiKhoan, HoTen, SoDienThoai, Email, DiaChi) VALUES (?, ?, ?, ?, NULL)";
                try (PreparedStatement ps = conn.prepareStatement(sqlKhachHang)) {
                    ps.setInt(1, maTaiKhoan);
                    ps.setString(2, tenDangNhap);
                    if (soDienThoai == null) ps.setNull(3, Types.VARCHAR); else ps.setString(3, soDienThoai);
                    if (email == null) ps.setNull(4, Types.VARCHAR); else ps.setString(4, email);
                    ps.executeUpdate();
                }
                conn.commit();
                response.sendRedirect(request.getContextPath() + "/login.jsp?dangKy=thanhcong");
            } catch (IllegalArgumentException ex) {
                conn.rollback();
                baoLoi(request, response, ex.getMessage());
            } catch (Exception ex) {
                conn.rollback();
                ex.printStackTrace();
                baoLoi(request, response, "Đăng ký không thành công. Vui lòng thử lại!");
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (Exception ex) {
            ex.printStackTrace();
            baoLoi(request, response, "Không thể kết nối cơ sở dữ liệu!");
        }
    }

    private void baoLoi(HttpServletRequest request, HttpServletResponse response, String thongBao)
            throws ServletException, IOException {
        request.setAttribute("error", thongBao);
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
    }
}
