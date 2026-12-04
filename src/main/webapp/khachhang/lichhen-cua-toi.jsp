
<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="javax.servlet.http.HttpSession" %>

<%
    HttpSession sessionNguoiDung = request.getSession(false);

    if (sessionNguoiDung == null
            || sessionNguoiDung.getAttribute("maTaiKhoan") == null
            || sessionNguoiDung.getAttribute("vaiTro") == null
            || !"KhachHang".equalsIgnoreCase(
                    sessionNguoiDung.getAttribute("vaiTro").toString())) {

        response.sendRedirect(
                request.getContextPath() + "/login.jsp"
        );
        return;
    }

    List<Map<String, Object>> danhSach =
            (List<Map<String, Object>>) request.getAttribute(
                    "danhSachLichHen"
            );

    SimpleDateFormat dinhDangNgay =
            new SimpleDateFormat("dd/MM/yyyy");

    SimpleDateFormat dinhDangGio =
            new SimpleDateFormat("HH:mm");
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Lịch hẹn của tôi</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link rel="stylesheet"
          href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

    <style>
        body {
            background: #f5f7fb;
            font-family: Arial, sans-serif;
        }

        .container-main {
            max-width: 1100px;
            margin: 40px auto;
        }

        .card-lichhen {
            border: none;
            border-radius: 12px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.06);
        }

        .table th {
            background: #f1f4f9;
            white-space: nowrap;
        }

        .badge {
            padding: 8px 12px;
            font-size: 12px;
        }
    </style>
</head>

<body>

<div class="container container-main">

    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h3 class="fw-bold">
                <i class="fa-solid fa-calendar-check text-primary me-2"></i>
                Lịch hẹn của tôi
            </h3>

            <p class="text-muted mb-0">
                Theo dõi tình trạng các lịch hẹn tại gara.
            </p>
        </div>

        <a href="<%= request.getContextPath() %>/datlich"
           class="btn btn-primary">
            <i class="fa-solid fa-plus me-1"></i>
            Đặt lịch mới
        </a>
    </div>

    <div class="card card-lichhen">
        <div class="card-body">

            <% if (danhSach == null || danhSach.isEmpty()) { %>

                <div class="text-center py-5">
                    <i class="fa-regular fa-calendar-xmark fa-3x text-secondary mb-3"></i>

                    <h5>Chưa có lịch hẹn nào</h5>

                    <p class="text-muted">
                        Bạn chưa đặt lịch hẹn tại gara.
                    </p>

                    <a href="<%= request.getContextPath() %>/datlich"
                       class="btn btn-primary">
                        Đặt lịch ngay
                    </a>
                </div>

            <% } else { %>

                <div class="table-responsive">
                    <table class="table table-hover align-middle">

                        <thead>
                            <tr>
                                <th>Mã lịch</th>
                                <th>Xe</th>
                                <th>Ngày hẹn</th>
                                <th>Giờ hẹn</th>
                                <th>Nội dung</th>
                                <th>Trạng thái</th>
                            </tr>
                        </thead>

                        <tbody>

                        <% for (Map<String, Object> lh : danhSach) {

                            String trangThai =
                                    String.valueOf(lh.get("trangThai"));

                            String mauTrangThai = "bg-secondary";

                            if ("Cho xac nhan".equalsIgnoreCase(trangThai)) {
                                mauTrangThai = "bg-warning text-dark";
                            } else if ("Da xac nhan".equalsIgnoreCase(trangThai)) {
                                mauTrangThai = "bg-success";
                            } else if ("Da huy".equalsIgnoreCase(trangThai)) {
                                mauTrangThai = "bg-danger";
                            }

                            Object ngay = lh.get("ngayHen");
                            Object gio = lh.get("gioHen");
                        %>

                            <tr>
                                <td>
                                    LH<%= lh.get("maLichHen") %>
                                </td>

                                <td>
                                    <strong>
                                        <%= lh.get("bienSoXe") %>
                                    </strong>
                                    <br>
                                    <small class="text-muted">
                                        <%= lh.get("hangXe") %>
                                        <%= lh.get("dongXe") %>
                                    </small>
                                </td>

                                <td>
                                    <%= ngay == null ? "" :
                                        dinhDangNgay.format(ngay) %>
                                </td>

                                <td>
                                    <%= gio == null ? "" :
                                        dinhDangGio.format(gio) %>
                                </td>

                                <td>
                                    <%= lh.get("noiDung") == null ? "" :
                                        lh.get("noiDung") %>
                                </td>

                                <td>
                                    <span class="badge <%= mauTrangThai %>">
                                        <%= trangThai %>
                                    </span>
                                </td>
                            </tr>

                        <% } %>

                        </tbody>
                    </table>
                </div>

            <% } %>

            <a href="<%= request.getContextPath() %>/index.jsp"
               class="btn btn-outline-secondary mt-3">
                <i class="fa-solid fa-arrow-left me-1"></i>
                Quay lại trang chủ
            </a>

        </div>
    </div>

</div>

</body>
</html>
