
package com.gara.servlet;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.gara.Dao.XeOToDAO;
import com.gara.Model.XeOTo;

@WebServlet("/xecuatoi")
public class XeCuaToiServlet extends HttpServlet {

    private XeOToDAO xeOToDAO;

    @Override
    public void init() {
        xeOToDAO = new XeOToDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        // Lay session hien tai
        HttpSession session = request.getSession(false);

        // Kiem tra dang nhap
        if (session == null
                || session.getAttribute("maTaiKhoan") == null) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp"
            );
            return;
        }

        // Kiem tra vai tro khach hang
        String vaiTro = String.valueOf(
            session.getAttribute("vaiTro")
        );

        if (!"KhachHang".equalsIgnoreCase(vaiTro)) {

            response.sendRedirect(
                request.getContextPath() + "/index.jsp"
            );
            return;
        }

        try {

            // Lay ma tai khoan tu session
            int maTaiKhoan = Integer.parseInt(
                String.valueOf(session.getAttribute("maTaiKhoan"))
            );

            // Tim ma khach hang
            int maKhachHang =
                xeOToDAO.getMaKhachHang(maTaiKhoan);

            // Kiem tra thong tin khach hang
            if (maKhachHang == -1) {

                request.setAttribute(
                    "error",
                    "Khong tim thay thong tin khach hang!"
                );

                request.getRequestDispatcher(
                    "/khachhang/xecuatoi.jsp"
                ).forward(request, response);

                return;
            }

            // Lay danh sach xe cua khach hang
            List<XeOTo> danhSachXe =
                xeOToDAO.getDanhSachXe(maKhachHang);

            // Gui danh sach xe sang JSP
            request.setAttribute("danhSachXe", danhSachXe);

            // Hien thi giao dien
            request.getRequestDispatcher(
                "/khachhang/xecuatoi.jsp"
            ).forward(request, response);

        } catch (NumberFormatException e) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp"
            );
        }
    }
}
