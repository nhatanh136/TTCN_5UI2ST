
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.util.ArrayList, com.gara.Model.KhachHang" %>

<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    List<KhachHang> ds =
        (List<KhachHang>) request.getAttribute("danhSachKhachHang");

    if (ds == null) ds = new ArrayList<>();

    String context = request.getContextPath();
    String tuKhoa = (String) request.getAttribute("tuKhoa");
    String thongBao = request.getParameter("thongBao");
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Quản lý khách hàng</title>

<style>
* { box-sizing: border-box; }

body {
    margin: 0;
    padding: 25px;
    font-family: Arial, sans-serif;
    background: #f3f5f9;
    color: #263238;
}

.container {
    max-width: 1200px;
    margin: auto;
}

h1 { color: #173b63; }

.card {
    background: white;
    padding: 20px;
    margin-bottom: 20px;
    border-radius: 10px;
    box-shadow: 0 2px 8px #00000010;
}

input {
    padding: 10px;
    border: 1px solid #ccc;
    border-radius: 5px;
    margin: 5px 3px;
}

button, .btn {
    padding: 9px 13px;
    border: 0;
    border-radius: 5px;
    color: white;
    cursor: pointer;
    text-decoration: none;
    display: inline-block;
}

.add { background: #198754; }
.edit { background: #0d6efd; }
.delete { background: #dc3545; }
.search { background: #173b63; }

table {
    width: 100%;
    border-collapse: collapse;
    min-width: 850px;
}

th, td {
    padding: 12px 8px;
    border-bottom: 1px solid #eee;
    text-align: left;
}

th {
    background: #173b63;
    color: white;
}

td input { width: 100%; }

.table-wrap { overflow-x: auto; }

.message {
    padding: 12px;
    background: #d1e7dd;
    color: #0f5132;
    border-radius: 5px;
    margin-bottom: 15px;
}

.actions {
    display: flex;
    gap: 5px;
}

@media(max-width: 600px) {
    body { padding: 12px; }
}
</style>
    <link rel="icon" type="image/svg+xml" href="<%= request.getContextPath() %>/images/fastauto-wheel.svg">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/fastauto.css">
<%@ include file="/WEB-INF/includes/sidebar-head.jspf" %>
</head>

<body>
<%@ include file="/WEB-INF/includes/sidebar.jspf" %>
<div class="fa-page-content">

<div class="container">

    <h1>QUẢN LÝ KHÁCH HÀNG</h1>
    <p>Quản lý thông tin khách hàng của gara ô tô.</p>

    <% if ("themthanhcong".equals(thongBao)) { %>
        <div class="message">Thêm khách hàng thành công!</div>
    <% } else if ("suathanhcong".equals(thongBao)) { %>
        <div class="message">Cập nhật khách hàng thành công!</div>
    <% } else if ("xoathanhcong".equals(thongBao)) { %>
        <div class="message">Xóa khách hàng thành công!</div>
    <% } else if ("thatbai".equals(thongBao)) { %>
        <div class="message" style="background:#f8d7da;color:#842029">
            Thao tác thất bại. Vui lòng kiểm tra dữ liệu hoặc khóa ngoại.
        </div>
    <% } %>

    <!-- FORM THEM -->
    <div class="card">
        <h3>Thêm khách hàng</h3>

        <form action="<%= context %>/admin/khachhang" method="post">
            <input type="hidden" name="action" value="them">

            <input name="maTaiKhoan" placeholder="Mã tài khoản (có thể bỏ trống)">
            <input name="hoTen" placeholder="Họ tên" required>
            <input name="soDienThoai" placeholder="Số điện thoại" required>
            <input name="email" type="email" placeholder="Email">
            <input name="diaChi" placeholder="Địa chỉ">

            <button class="add" type="submit">Thêm khách hàng</button>
        </form>
    </div>

    <!-- TIM KIEM -->
    <div class="card">
        <h3>Tìm kiếm khách hàng</h3>

        <form action="<%= context %>/admin/khachhang" method="get">
            <input name="tuKhoa"
                   placeholder="Nhập tên, số điện thoại hoặc email"
                   value="<%= esc(tuKhoa) %>">

            <button class="search" type="submit">Tìm kiếm</button>
            <a class="btn search"
               href="<%= context %>/admin/khachhang">Làm mới</a>
        </form>
    </div>

    <!-- DANH SACH -->
    <div class="card">
        <h3>Danh sách khách hàng (<%= ds.size() %>)</h3>

        <div class="table-wrap">
        <table>
            <tr>
                <th>Mã KH</th>
                <th>Họ tên</th>
                <th>Số điện thoại</th>
                <th>Email</th>
                <th>Địa chỉ</th>
                <th>Thao tác</th>
            </tr>

            <% for (KhachHang kh : ds) { %>
            <tr>
                <form action="<%= context %>/admin/khachhang"
                      method="post">

                    <input type="hidden" name="action" value="sua">
                    <input type="hidden" name="maKhachHang"
                           value="<%= kh.getMaKhachHang() %>">

                    <td><%= kh.getMaKhachHang() %></td>

                    <td>
                        <input name="hoTen"
                               value="<%= esc(kh.getHoTen()) %>" required>
                    </td>

                    <td>
                        <input name="soDienThoai"
                               value="<%= esc(kh.getSoDienThoai()) %>"
                               required>
                    </td>

                    <td>
                        <input name="email"
                               type="email"
                               value="<%= esc(kh.getEmail()) %>">
                    </td>

                    <td>
                        <input name="diaChi"
                               value="<%= esc(kh.getDiaChi()) %>">
                    </td>

                    <td>
                        <div class="actions">
                            <button class="edit" type="submit">Lưu</button>
                </form>

                            <form action="<%= context %>/admin/khachhang"
                                  method="post"
                                  onsubmit="return confirm('Bạn có chắc muốn xóa khách hàng này?')">

                                <input type="hidden" name="action" value="xoa">
                                <input type="hidden" name="maKhachHang"
                                       value="<%= kh.getMaKhachHang() %>">

                                <button class="delete" type="submit">
                                    Xóa
                                </button>
                            </form>
                        </div>
                    </td>
            </tr>
            <% } %>

            <% if (ds.isEmpty()) { %>
            <tr>
                <td colspan="6" style="text-align:center">
                    Không tìm thấy khách hàng.
                </td>
            </tr>
            <% } %>

        </table>
        </div>
    </div>

    <a class="btn search" href="<%= context %>/index.jsp">
        Quay lại trang chủ
    </a>

    <a class="btn delete" href="<%= context %>/logout">
        Đăng xuất
    </a>

</div>

<a class="gp-home-float" href="<%= context %>/index.jsp" title="Quay lại trang chủ">
    <i class="fa-solid fa-house"></i><span>Quay lại trang chủ</span>
</a>
<style>
.gp-home-float{position:fixed;right:22px;bottom:20px;z-index:1200;display:inline-flex;align-items:center;gap:9px;
padding:12px 17px;border-radius:12px;background:#101d32;color:#fff;text-decoration:none;
font:600 12px 'Be Vietnam Pro',sans-serif;box-shadow:0 5px 18px rgba(16,29,50,.2);transition:.2s}
.gp-home-float:hover{background:#f58220;color:#fff;transform:translateY(-2px)}
@media(max-width:600px){.gp-home-float{right:12px;bottom:12px;padding:11px 13px}.gp-home-float span{display:none}}
</style>


</div>
</body>
</html>

