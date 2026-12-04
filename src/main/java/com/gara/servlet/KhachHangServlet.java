
package com.gara.servlet;

import java.io.IOException;
import java.net.URLEncoder;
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
            "/khachhang/khachhang.jsp"
        ).forward(request, response);
    }

    // THEM, SUA, XOA
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");
        String thongBao = "thatbai";

        try {
            if ("them".equals(action)) {

                KhachHang kh = layThongTin(request);

                if (duLieuHopLe(kh)) {
                    if (khachHangDAO.themKhachHang(kh)) {
                        thongBao = "themthanhcong";
                    }
                }

            } else if ("sua".equals(action)) {

                KhachHang kh = layThongTin(request);
                kh.setMaKhachHang(
                    Integer.parseInt(request.getParameter("maKhachHang"))
                );

                if (duLieuHopLe(kh)) {
                    if (khachHangDAO.suaKhachHang(kh)) {
                        thongBao = "suathanhcong";
                    }
                }

            } else if ("xoa".equals(action)) {

                int maKH = Integer.parseInt(
                    request.getParameter("maKhachHang")
                );

                if (khachHangDAO.xoaKhachHang(maKH)) {
                    thongBao = "xoathanhcong";
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        String url = request.getContextPath()
                   + "/admin/khachhang?thongBao="
                   + URLEncoder.encode(thongBao, "UTF-8");

        response.sendRedirect(url);
    }

    // LAY DU LIEU TU FORM
    private KhachHang layThongTin(HttpServletRequest request) {

        KhachHang kh = new KhachHang();

        String maTK = request.getParameter("maTaiKhoan");

        if (maTK != null && !maTK.trim().isEmpty()) {
            kh.setMaTaiKhoan(Integer.parseInt(maTK.trim()));
        } else {
            kh.setMaTaiKhoan(null);
        }

        kh.setHoTen(request.getParameter("hoTen"));
        kh.setSoDienThoai(request.getParameter("soDienThoai"));
        kh.setEmail(request.getParameter("email"));
        kh.setDiaChi(request.getParameter("diaChi"));

        return kh;
    }

    // KIEM TRA DU LIEU
    private boolean duLieuHopLe(KhachHang kh) {

        return kh.getHoTen() != null
            && !kh.getHoTen().trim().isEmpty()
            && kh.getSoDienThoai() != null
            && kh.getSoDienThoai().matches("[0-9]{9,15}");
    }
}
