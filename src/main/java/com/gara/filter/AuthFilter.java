
package com.gara.filter;

import java.io.IOException;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class AuthFilter implements Filter {

    @Override
    public void init(FilterConfig config) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest request,
                         ServletResponse response,
                         FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);

        if (session == null || session.getAttribute("vaiTro") == null) {
            res.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String vaiTro = session.getAttribute("vaiTro").toString();
        String uri = req.getRequestURI();
        String context = req.getContextPath();

        boolean coQuyen = false;

        if (uri.startsWith(context + "/admin/")) {
            coQuyen = "Admin".equalsIgnoreCase(vaiTro);

            // Cho nhan vien quan ly khach hang
            if (uri.equals(context + "/admin/khachhang")) {
                coQuyen = "Admin".equalsIgnoreCase(vaiTro)
                       || "NhanVien".equalsIgnoreCase(vaiTro);
            }
        }
        else if (uri.startsWith(context + "/nhanvien/")) {
            coQuyen = "NhanVien".equalsIgnoreCase(vaiTro);
        }
        else if (uri.startsWith(context + "/khachhang/")) {
            coQuyen = "KhachHang".equalsIgnoreCase(vaiTro);
        }

        if (!coQuyen) {
            res.sendError(403, "Ban khong co quyen truy cap!");
            return;
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
    }
}
