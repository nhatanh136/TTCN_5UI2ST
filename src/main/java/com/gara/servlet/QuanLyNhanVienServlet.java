
package com.gara.servlet;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.gara.Dao.NhanVienDAO;
import com.gara.Model.NhanVien;

public class QuanLyNhanVienServlet extends HttpServlet {

    private NhanVienDAO nhanVienDAO;

    @Override
    public void init() throws ServletException {
        nhanVienDAO = new NhanVienDAO();
    }

    private boolean laAdmin(HttpServletRequest request,
                            HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        if (session == null
                || session.getAttribute("maTaiKhoan") == null
                || !"Admin".equalsIgnoreCase(
                    String.valueOf(session.getAttribute("vaiTro")))) {

            response.sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "Chi quan tri vien moi duoc truy cap chuc nang nay."
            );

            return false;
        }

        return true;
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        if (!laAdmin(request, response)) {
            return;
        }

        String tuKhoa = request.getParameter("tuKhoa");

        List<NhanVien> danhSachNhanVien;

        if (tuKhoa != null && !tuKhoa.trim().isEmpty()) {
            danhSachNhanVien =
                nhanVienDAO.timNhanVien(tuKhoa.trim());
        } else {
            danhSachNhanVien =
                nhanVienDAO.getAllNhanVien();
        }

        request.setAttribute(
            "danhSachNhanVien",
            danhSachNhanVien
        );

        request.setAttribute("tuKhoa", tuKhoa);

        request.setAttribute(
            "thongBao",
            request.getParameter("thongBao")
        );

        request.getRequestDispatcher(
            "/admin/nhanvien.jsp"
        ).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        if (!laAdmin(request, response)) {
            return;
        }

        response.sendError(
            HttpServletResponse.SC_METHOD_NOT_ALLOWED,
            "Chuc nang cap nhat nhan vien chua duoc hoan thien."
        );
    }
}
