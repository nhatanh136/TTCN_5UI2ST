package com.gara.servlet;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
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

import com.gara.util.DBConnection;

@WebServlet("/admin/doanhthu")
public class DoanhThuServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private boolean laAdmin(HttpSession session) {
        if (session == null || session.getAttribute("maTaiKhoan") == null) return false;
        String role = String.valueOf(session.getAttribute("vaiTro"));
        return "Admin".equalsIgnoreCase(role)
            || "QuanTri".equalsIgnoreCase(role)
            || "QuanTriVien".equalsIgnoreCase(role);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("maTaiKhoan") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        if (!laAdmin(session)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ quản trị viên được xem doanh thu.");
            return;
        }

        String sqlTong =
            "SELECT COALESCE(SUM(SoTien),0) AS TongThu, " +
            "COALESCE(SUM(CASE WHEN DATE(NgayThanhToan)=CURDATE() THEN SoTien ELSE 0 END),0) AS ThuHomNay, " +
            "COALESCE(SUM(CASE WHEN YEAR(NgayThanhToan)=YEAR(CURDATE()) AND MONTH(NgayThanhToan)=MONTH(CURDATE()) THEN SoTien ELSE 0 END),0) AS ThuThangNay " +
            "FROM thanhtoan";
        String sqlNgay =
            "SELECT DATE(tt.NgayThanhToan) AS Ngay, COUNT(*) AS SoGiaoDich, " +
            "SUM(tt.SoTien) AS DoanhThu " +
            "FROM thanhtoan tt GROUP BY DATE(tt.NgayThanhToan) " +
            "ORDER BY Ngay DESC LIMIT 30";

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(sqlTong);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    request.setAttribute("tongThu", rs.getBigDecimal("TongThu"));
                    request.setAttribute("thuHomNay", rs.getBigDecimal("ThuHomNay"));
                    request.setAttribute("thuThangNay", rs.getBigDecimal("ThuThangNay"));
                }
            }

            List<Map<String,Object>> ds = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement(sqlNgay);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String,Object> row = new LinkedHashMap<>();
                    row.put("ngay", rs.getDate("Ngay"));
                    row.put("soGiaoDich", rs.getInt("SoGiaoDich"));
                    row.put("doanhThu", rs.getBigDecimal("DoanhThu"));
                    ds.add(row);
                }
            }
            request.setAttribute("danhSachDoanhThu", ds);

            String sqlGiaoDich =
                "SELECT tt.MaThanhToan, tt.MaHoaDon, hd.MaPhieuSC, tt.NgayThanhToan, " +
                "tt.SoTien, tt.PhuongThuc, tt.GhiChu, kh.HoTen, xe.BienSoXe " +
                "FROM thanhtoan tt " +
                "LEFT JOIN hoadon hd ON hd.MaHoaDon=tt.MaHoaDon " +
                "LEFT JOIN phieusuachua ps ON ps.MaPhieuSC=hd.MaPhieuSC " +
                "LEFT JOIN khachhang kh ON kh.MaKhachHang=ps.MaKhachHang " +
                "LEFT JOIN xeoto xe ON xe.MaXe=ps.MaXe " +
                "ORDER BY tt.NgayThanhToan DESC, tt.MaThanhToan DESC";
            List<Map<String,Object>> giaoDich = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement(sqlGiaoDich);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String,Object> row = new LinkedHashMap<>();
                    row.put("maThanhToan", rs.getInt("MaThanhToan"));
                    row.put("maHoaDon", rs.getObject("MaHoaDon"));
                    row.put("maPhieuSC", rs.getObject("MaPhieuSC"));
                    row.put("ngayThanhToan", rs.getTimestamp("NgayThanhToan"));
                    row.put("soTien", rs.getBigDecimal("SoTien"));
                    row.put("phuongThuc", rs.getString("PhuongThuc"));
                    row.put("ghiChu", rs.getString("GhiChu"));
                    row.put("hoTen", rs.getString("HoTen") != null ? rs.getString("HoTen") : "Không có thông tin");
                    row.put("bienSoXe", rs.getString("BienSoXe") != null ? rs.getString("BienSoXe") : "—");
                    giaoDich.add(row);
                }
            }
            request.setAttribute("danhSachGiaoDich", giaoDich);
            request.getRequestDispatcher("/admin/doanhthu.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Không thể tải báo cáo doanh thu.", e);
        }
    }
}
