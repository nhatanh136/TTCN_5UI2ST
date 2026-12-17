package com.gara.filter;

import java.io.IOException;
import java.text.Normalizer;
import java.util.Locale;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.gara.Dao.XeOToDAO;

public class AuthFilter implements Filter {

    private final XeOToDAO xeOToDAO = new XeOToDAO();

    @Override
    public void init(FilterConfig config) throws ServletException { }

    private String chuanHoa(String value) {
        if (value == null) return "";
        return Normalizer.normalize(value.trim(), Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "")
                .replaceAll("[\\s_-]+", "")
                .toLowerCase(Locale.ROOT);
    }

    private boolean laKhachHang(String role) {
        String r = chuanHoa(role);
        return r.equals("khachhang") || r.equals("customer");
    }

    private boolean laNhanVien(String role) {
        String r = chuanHoa(role);
        return r.equals("nhanvien") || r.equals("employee");
    }

    private boolean laAdmin(String role) {
        String r = chuanHoa(role);
        return r.equals("admin") || r.equals("quantri") || r.equals("quantrivien");
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response,
                         FilterChain chain) throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);

        if (session == null || session.getAttribute("vaiTro") == null
                || session.getAttribute("maTaiKhoan") == null) {
            res.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String role = String.valueOf(session.getAttribute("vaiTro"));
        String uri = req.getRequestURI();
        String context = req.getContextPath();
        String path = uri.substring(context.length());

        boolean coQuyen;
        if (path.startsWith("/admin/")) {
            coQuyen = laAdmin(role);
        } else if (path.startsWith("/nhanvien/")) {
            coQuyen = laNhanVien(role);
        } else if (path.startsWith("/khachhang/")) {
            coQuyen = laKhachHang(role);
        } else if (path.equals("/datlich") || path.equals("/thanhtoan")) {
            coQuyen = laAdmin(role) || laNhanVien(role) || laKhachHang(role);
        } else {
            coQuyen = false;
        }

        if (!coQuyen) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN, "Ban khong co quyen truy cap!");
            return;
        }

        // Khach hang phai co it nhat mot xe moi duoc dung cac nghiep vu lien quan den xe.
        // Luon cho phep dang ky xe va xem danh sach xe cua minh.
        if (laKhachHang(role) && canKiemTraXe(path)) {
            int maTaiKhoan;
            try {
                maTaiKhoan = Integer.parseInt(String.valueOf(session.getAttribute("maTaiKhoan")));
            } catch (NumberFormatException ex) {
                res.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }

            int maKhachHang = xeOToDAO.getMaKhachHang(maTaiKhoan);
            boolean coXe = maKhachHang > 0 && xeOToDAO.coXeDangKy(maKhachHang);
            if (!coXe) {
                res.sendRedirect(context + "/yeu-cau-dang-ky-xe.jsp");
                return;
            }
        }

        chain.doFilter(request, response);
    }

    private boolean canKiemTraXe(String path) {
        return path.equals("/datlich")
                || path.equals("/thanhtoan")
                || path.startsWith("/khachhang/phieusuachua")
                || path.startsWith("/khachhang/hoadon")
                || path.startsWith("/khachhang/datlich")
                || path.startsWith("/khachhang/lichhen-cua-toi");
    }

    @Override
    public void destroy() { }
}
