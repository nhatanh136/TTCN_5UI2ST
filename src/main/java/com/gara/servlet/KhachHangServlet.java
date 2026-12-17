
package com.gara.servlet;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.gara.Dao.KhachHangDAO;
import com.gara.Model.KhachHang;

public class KhachHangServlet extends HttpServlet {

    private KhachHangDAO khachHangDAO;

    @Override
    public void init() throws ServletException {
        khachHangDAO = new KhachHangDAO();
    }

    // HIEN THI VA TIM KIEM
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String tuKhoa = request.getParameter("tuKhoa");
        List<KhachHang> danhSach;

        if (tuKhoa != null && !tuKhoa.trim().isEmpty()) {
            danhSach = khachHangDAO.timKhachHang(tuKhoa.trim());
        } else {
            danhSach = khachHangDAO.getAllKhachHang();
        }

        request.setAttribute("danhSachKhachHang", danhSach);
        request.setAttribute("tuKhoa", tuKhoa);
        request.setAttribute("thongBao",
            request.getParameter("thongBao"));
        request.getRequestDispatcher(
            "/admin/khachhang.jsp"
        ).forward(request, response);
    }

    // Trang quản trị chỉ được tra cứu và xem thông tin khách hàng.
    // Không tiếp nhận yêu cầu thêm, sửa hoặc xóa từ Admin.
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED,
                "Chức năng này chỉ hỗ trợ tra cứu khách hàng.");
    }
}
