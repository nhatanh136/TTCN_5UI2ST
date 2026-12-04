<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.sql.Date" %>
<%@ page import="java.sql.Time" %>
<%@ page import="javax.servlet.http.HttpSession" %>

<%
    // Kiểm tra đăng nhập và quyền truy cập
    HttpSession sessionNguoiDung = request.getSession(false);

    if (sessionNguoiDung == null
            || sessionNguoiDung.getAttribute("maTaiKhoan") == null
            || sessionNguoiDung.getAttribute("vaiTro") == null) {

        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String vaiTro = String.valueOf(
            sessionNguoiDung.getAttribute("vaiTro"));

    if (!"NhanVien".equalsIgnoreCase(vaiTro)
            && !"Admin".equalsIgnoreCase(vaiTro)) {

        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }

    List<Map<String, Object>> danhSachLichHen =
            (List<Map<String, Object>>) request.getAttribute("danhSachLichHen");

    String thongBao = request.getParameter("thongBao");
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý lịch hẹn - Gara ô tô</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <style>
        body {
            background: #f4f6f9;
            font-family: Arial, sans-serif;
        }

        .header {
            background: #1e3a5f;
            color: white;
            padding: 22px 30px;
        }

        .container-main {
            padding: 30px;
        }

        .content-box {
            background: white;
            border-radius: 12px;
            padding: 25px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.07);
        }

        .table th {
            background: #eaf0f6;
            white-space: nowrap;
        }

        .table td {
            vertical-align: middle;
        }

        .btn-action {
            min-width: 95px;
            margin: 2px;
        }

        .page-title {
            font-weight: bold;
            color: #1e3a5f;
        }
    </style>
</head>

<body>

<div class="header">
    <div class="container-fluid d-flex justify-content-between align-items-center">
        <div>
            <h3 class="mb-1">GARA Ô TÔ</h3>
            <span>Hệ thống quản lý sửa chữa và bảo dưỡng ô tô</span>
        </div>

        <div>
            Xin chào,
            <strong><%= "Admin".equalsIgnoreCase(vaiTro)
                    ? "Quản trị viên" : "Nhân viên" %></strong>
        </div>
    </div>
</div>

<div class="container-fluid container-main">

    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h3 class="page-title">QUẢN LÝ LỊCH HẸN</h3>
            <p class="text-muted mb-0">
                Xem và xử lý yêu cầu đặt lịch từ khách hàng
            </p>
        </div>

        <a href="<%= request.getContextPath() %>/index.jsp"
           class="btn btn-outline-primary">
            Về trang chủ
        </a>
    </div>

    <% if ("thanhcong".equals(thongBao)) { %>
        <div class="alert alert-success">
            Cập nhật trạng thái lịch hẹn thành công!
        </div>
    <% } else if ("thatbai".equals(thongBao)) { %>
        <div class="alert alert-danger">
            Không thể cập nhật lịch hẹn. Lịch có thể đã được xử lý trước đó.
        </div>
    <% } %>

    <div class="content-box">

        <div class="d-flex justify-content-between mb-3">
            <h5 class="fw-bold">Danh sách yêu cầu đặt lịch</h5>

            <span class="badge bg-primary fs-6">
                Tổng:
                <%= danhSachLichHen == null ? 0 : danhSachLichHen.size() %>
                lịch hẹn
            </span>
        </div>

        <% if (danhSachLichHen == null || danhSachLichHen.isEmpty()) { %>

            <div class="alert alert-info text-center">
                Hiện chưa có lịch hẹn nào.
            </div>

        <% } else { %>

        <div class="table-responsive">
            <table class="table table-bordered table-hover text-center">

                <thead>
                    <tr>
                        <th>Mã lịch</th>
                        <th>Khách hàng</th>
                        <th>Số điện thoại</th>
                        <th>Biển số xe</th>
                        <th>Hãng / Dòng xe</th>
                        <th>Ngày hẹn</th>
                        <th>Giờ hẹn</th>
                        <th>Nội dung yêu cầu</th>
                        <th>Trạng thái</th>
                        <th>Thao tác</th>
                    </tr>
                </thead>

                <tbody>

                <% for (Map<String, Object> lichHen : danhSachLichHen) {

                    int maLichHen = (Integer) lichHen.get("maLichHen");

                    String hoTen = String.valueOf(lichHen.get("hoTen"));
                    String soDienThoai = String.valueOf(lichHen.get("soDienThoai"));
                    String bienSoXe = String.valueOf(lichHen.get("bienSoXe"));
                    String hangXe = String.valueOf(lichHen.get("hangXe"));
                    String dongXe = String.valueOf(lichHen.get("dongXe"));
                    String noiDung = String.valueOf(lichHen.get("noiDung"));
                    String trangThai = String.valueOf(lichHen.get("trangThai"));

                    Date ngayHen = (Date) lichHen.get("ngayHen");
                    Time gioHen = (Time) lichHen.get("gioHen");

                    String ngayHienThi = ngayHen == null
                            ? "" : new SimpleDateFormat("dd/MM/yyyy").format(ngayHen);

                    String gioHienThi = gioHen == null
                            ? "" : new SimpleDateFormat("HH:mm").format(gioHen);

                    String tenTrangThai = trangThai;
                    String mauTrangThai = "secondary";

                    if ("Cho xac nhan".equals(trangThai)) {
                        tenTrangThai = "Chờ xác nhận";
                        mauTrangThai = "warning";
                    } else if ("Da xac nhan".equals(trangThai)) {
                        tenTrangThai = "Đã xác nhận";
                        mauTrangThai = "success";
                    } else if ("Da tiep nhan".equals(trangThai)) {
                        tenTrangThai = "Đã tiếp nhận";
                        mauTrangThai = "info";
                    } else if ("Da huy".equals(trangThai)) {
                        tenTrangThai = "Đã hủy";
                        mauTrangThai = "danger";
                    }
                %>

                    <tr>
                        <td><%= maLichHen %></td>
                        <td><%= hoTen %></td>
                        <td><%= soDienThoai %></td>
                        <td><strong><%= bienSoXe %></strong></td>
                        <td><%= hangXe %> <%= dongXe %></td>
                        <td><%= ngayHienThi %></td>
                        <td><%= gioHienThi %></td>
                        <td class="text-start"><%= noiDung %></td>

                        <td>
                            <span class="badge bg-<%= mauTrangThai %>">
                                <%= tenTrangThai %>
                            </span>
                        </td>

                        <td>
                            <% if ("Cho xac nhan".equals(trangThai)) { %>

                                <form action="<%= request.getContextPath() %>/datlich"
                                      method="post"
                                      class="d-inline">

                                    <input type="hidden"
                                           name="maLichHen"
                                           value="<%= maLichHen %>">

                                    <input type="hidden"
                                           name="hanhDong"
                                           value="xacNhan">

                                    <button type="submit"
                                            class="btn btn-success btn-sm btn-action"
                                            onclick="return confirm('Bạn có chắc muốn xác nhận lịch hẹn này?')">
                                        Xác nhận
                                    </button>
                                </form>

                                <form action="<%= request.getContextPath() %>/datlich"
                                      method="post"
                                      class="d-inline">

                                    <input type="hidden"
                                           name="maLichHen"
                                           value="<%= maLichHen %>">

                                    <input type="hidden"
                                           name="hanhDong"
                                           value="tuChoi">

                                    <button type="submit"
                                            class="btn btn-danger btn-sm btn-action"
                                            onclick="return confirm('Bạn có chắc muốn từ chối lịch hẹn này?')">
                                        Từ chối
                                    </button>
                                </form>

                            <% } else { %>

                                <span class="text-muted">Đã xử lý</span>

                            <% } %>
                        </td>
                    </tr>

                <% } %>

                </tbody>
            </table>
        </div>

        <% } %>

    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>
```