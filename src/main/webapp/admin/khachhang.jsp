
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.gara.Model.KhachHang" %>

<%
    List<KhachHang> danhSach =
        (List<KhachHang>) request.getAttribute("danhSachKhachHang");
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý khách hàng - Gara ô tô</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <style>
        body {
            background: #f4f6f9;
            font-family: Arial, sans-serif;
        }

        .main-content {
            padding: 35px;
        }

        .page-title {
            color: #172b4d;
            font-weight: bold;
        }

        .content-box {
            background: white;
            padding: 25px;
            border-radius: 12px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.08);
        }

        .table thead {
            background: #172b4d;
            color: white;
        }

        .btn-back {
            background: #172b4d;
            color: white;
        }

        .btn-back:hover {
            background: #2874a6;
            color: white;
        }
    </style>
</head>

<body>

<div class="container-fluid main-content">

    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h2 class="page-title">Quản lý khách hàng</h2>
            <p class="text-muted">
                Danh sách khách hàng của gara ô tô
            </p>
        </div>

        <a href="<%= request.getContextPath() %>/admin/admin.jsp"
           class="btn btn-back">
            Quay lại trang quản trị
        </a>
    </div>

    <div class="content-box">

        <div class="d-flex justify-content-between mb-3">
            <h5>Danh sách khách hàng</h5>

            <button class="btn btn-primary" disabled>
                + Thêm khách hàng
            </button>
        </div>

        <div class="table-responsive">

            <table class="table table-bordered table-hover align-middle">

                <thead>
                    <tr>
                        <th>Mã KH</th>
                        <th>Họ tên</th>
                        <th>Số điện thoại</th>
                        <th>Email</th>
                        <th>Địa chỉ</th>
                    </tr>
                </thead>

                <tbody>

                <%
                    if (danhSach != null && !danhSach.isEmpty()) {
                        for (KhachHang kh : danhSach) {
                %>

                    <tr>
                        <td><%= kh.getMaKhachHang() %></td>
                        <td><%= kh.getHoTen() %></td>
                        <td><%= kh.getSoDienThoai() %></td>
                        <td><%= kh.getEmail() != null ? kh.getEmail() : "" %></td>
                        <td><%= kh.getDiaChi() != null ? kh.getDiaChi() : "" %></td>
                    </tr>

                <%
                        }
                    } else {
                %>

                    <tr>
                        <td colspan="5" class="text-center text-muted">
                            Chưa có dữ liệu khách hàng.
                        </td>
                    </tr>

                <%
                    }
                %>

                </tbody>

            </table>

        </div>

    </div>

</div>

</body>
</html>
