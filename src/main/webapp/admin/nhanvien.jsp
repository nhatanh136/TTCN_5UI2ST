
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.gara.Model.NhanVien" %>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("maTaiKhoan") == null
            || !"Admin".equalsIgnoreCase(
                String.valueOf(session.getAttribute("vaiTro")))) {
        response.sendError(403, "Chỉ quản trị viên mới được truy cập trang này.");
        return;
    }

    List<NhanVien> danhSachNhanVien =
        (List<NhanVien>) request.getAttribute("danhSachNhanVien");

    String tuKhoa = request.getAttribute("tuKhoa") == null
        ? "" : String.valueOf(request.getAttribute("tuKhoa"));

    String thongBao = request.getAttribute("thongBao") == null
        ? "" : String.valueOf(request.getAttribute("thongBao"));

    if (danhSachNhanVien == null) {
        danhSachNhanVien = new java.util.ArrayList<NhanVien>();
    }

    String tuKhoaAnToan = tuKhoa.replace("&", "&amp;")
        .replace("\"", "&quot;")
        .replace("<", "&lt;")
        .replace(">", "&gt;");
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Quản lý kỹ thuật viên - FastAuto</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

    <link rel="icon" type="image/svg+xml" href="<%=ctx%>/images/fastauto-wheel.svg">
    <link rel="stylesheet" href="<%=ctx%>/css/fastauto.css">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            background: #f3f6fb;
            color: #172b4d;
            font-family: 'Be Vietnam Pro', sans-serif;
        }

        .sidebar {
            position: fixed;
            inset: 0 auto 0 0;
            width: 245px;
            background: #101d32;
            padding: 24px 15px;
            color: white;
            display: flex;
            flex-direction: column;
            z-index: 100;
        }

        .brand {
            text-align: center;
            padding: 8px 0 28px;
            font-weight: 800;
            font-size: 20px;
        }

        .brand i {
            color: #f58220;
        }

        .menu-link {
            display: flex;
            gap: 12px;
            align-items: center;
            text-decoration: none;
            color: #c6d0df;
            padding: 13px 14px;
            border-radius: 10px;
            margin: 4px 0;
            font-size: 12px;
            transition: .2s;
        }

        .menu-link i {
            width: 20px;
            text-align: center;
        }

        .menu-link:hover,
        .menu-link.active {
            background: linear-gradient(90deg, #ff922b, #ed710c);
            color: white;
        }

        .logout {
            margin-top: auto;
            border: 1px solid #a65c24;
            color: #ff9b48;
        }

        .main {
            margin-left: 245px;
            padding: 34px;
        }

        .topbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 15px;
            flex-wrap: wrap;
        }

        .home {
            background: white;
            padding: 11px 15px;
            border-radius: 10px;
            text-decoration: none;
            color: #101d32;
            font-size: 12px;
            font-weight: 600;
            box-shadow: 0 3px 12px #101d320d;
        }

        .panel {
            margin-top: 30px;
            background: white;
            border-radius: 16px;
            padding: 28px;
            box-shadow: 0 5px 20px #101d3210;
        }

        h1 {
            font-size: 24px;
            font-weight: 800;
            margin-bottom: 8px;
        }

        .muted {
            color: #7b8798;
            font-size: 13px;
        }

        .search-box {
            display: flex;
            gap: 10px;
            margin-top: 25px;
            margin-bottom: 22px;
        }

        .search-box input {
            min-width: 0;
            border: 1px solid #dce3ed;
            border-radius: 10px;
            padding: 11px 14px;
            font-size: 13px;
        }

        .search-box input:focus {
            border-color: #f58220;
            box-shadow: 0 0 0 3px #f5822020;
            outline: none;
        }

        .btn-search {
            background: #f58220;
            color: white;
            border: none;
            border-radius: 10px;
            padding: 10px 18px;
            font-size: 12px;
            font-weight: 700;
        }

        .btn-search:hover {
            background: #e66f0b;
            color: white;
        }

        .btn-reset {
            background: #edf1f7;
            color: #34445e;
            border-radius: 10px;
            padding: 10px 15px;
            text-decoration: none;
            font-size: 12px;
            font-weight: 600;
        }

        .table-wrap {
            width: 100%;
            overflow-x: auto;
        }

        .employee-table {
            width: 100%;
            min-width: 950px;
            border-collapse: separate;
            border-spacing: 0;
        }

        .employee-table thead th {
            background: #f3f6fb;
            color: #52627a;
            font-size: 11px;
            font-weight: 700;
            padding: 15px 12px;
            white-space: nowrap;
            border-bottom: 1px solid #e7ecf3;
        }

        .employee-table tbody td {
            padding: 15px 12px;
            font-size: 12px;
            border-bottom: 1px solid #edf0f5;
            vertical-align: middle;
        }

        .employee-table tbody tr:hover {
            background: #fafcff;
        }

        .employee-name {
            font-weight: 700;
            color: #172b4d;
        }

        .sub-text {
            color: #8995a7;
            font-size: 11px;
            margin-top: 4px;
        }

        .status {
            display: inline-block;
            padding: 6px 10px;
            border-radius: 20px;
            font-size: 10px;
            font-weight: 700;
            white-space: nowrap;
        }

        .status-working {
            background: #e5f7ed;
            color: #18834b;
        }

        .status-rest {
            background: #fff4dc;
            color: #a66a00;
        }

        .status-stop {
            background: #ffe8e8;
            color: #c33d3d;
        }

        .status-unknown {
            background: #edf1f7;
            color: #66758b;
        }

        .type-badge {
            display: inline-block;
            background: #fff0e1;
            color: #d66b13;
            padding: 7px 10px;
            border-radius: 8px;
            font-size: 11px;
            font-weight: 700;
            white-space: nowrap;
        }

        .empty-state {
            text-align: center;
            padding: 55px 15px;
            color: #8995a7;
        }

        .empty-state i {
            font-size: 38px;
            color: #c4cedc;
            margin-bottom: 15px;
        }

        .empty-state h5 {
            color: #34445e;
            font-size: 15px;
            font-weight: 700;
        }

        .result-count {
            font-size: 12px;
            color: #7b8798;
            margin-bottom: 12px;
        }

        @media(max-width: 800px) {
            .sidebar {
                width: 76px;
            }

            .brand {
                font-size: 0;
            }

            .brand i {
                font-size: 24px;
            }

            .menu-link span {
                display: none;
            }

            .menu-link {
                justify-content: center;
            }

            .main {
                margin-left: 76px;
                padding: 20px;
            }

            .panel {
                padding: 20px;
            }
        }

        @media(max-width: 500px) {
            .search-box {
                flex-direction: column;
            }

            .search-box button,
            .search-box a {
                text-align: center;
            }
        }
    </style>
<%@ include file="/WEB-INF/includes/sidebar-head.jspf" %>
</head>

<body>

<%@ include file="/WEB-INF/includes/sidebar.jspf" %>

<main class="main fa-page-content">

    <div class="topbar">
        <div>
            <h1>Quản lý kỹ thuật viên</h1>
            <p class="muted mb-0">
                Theo dõi thông tin và tình trạng làm việc của kỹ thuật viên FastAuto.
            </p>
        </div>

        <a class="home" href="<%=ctx%>/index.jsp">
            <i class="fa-solid fa-house me-2"></i>
            Quay lại trang chủ
        </a>
    </div>

    <section class="panel">

        <h1>
            <i class="fa-solid fa-user-gear me-2" style="color:#f58220"></i>
            Danh sách kỹ thuật viên
        </h1>

        <p class="muted">
            Danh sách nhân viên kỹ thuật được liên kết với tài khoản hệ thống.
        </p>

        <% if (!thongBao.trim().isEmpty()) { %>
            <div class="alert alert-info mt-3">
                <%=thongBao%>
            </div>
        <% } %>

        <form class="search-box" method="get" action="<%=ctx%>/admin/nhanvien">
            <input
                type="text"
                class="form-control"
                name="tuKhoa"
                value="<%=tuKhoaAnToan%>"
                placeholder="Tìm theo họ tên, số điện thoại, email hoặc tài khoản...">

            <button type="submit" class="btn-search">
                <i class="fa-solid fa-magnifying-glass me-1"></i>
                Tìm kiếm
            </button>

            <a href="<%=ctx%>/admin/nhanvien" class="btn-reset">
                <i class="fa-solid fa-rotate-left me-1"></i>
                Làm mới
            </a>
        </form>

        <div class="result-count">
            <i class="fa-solid fa-users me-1"></i>
            Tìm thấy <strong><%=danhSachNhanVien.size()%></strong> kỹ thuật viên
        </div>

        <div class="table-wrap">
            <table class="employee-table">

                <thead>
                    <tr>
                        <th>MÃ NV</th>
                        <th>THÔNG TIN KỸ THUẬT VIÊN</th>
                        <th>TÀI KHOẢN</th>
                        <th>LOẠI NHÂN VIÊN</th>
                        <th>NGÀY VÀO LÀM</th>
                        <th>TRẠNG THÁI LÀM VIỆC</th>
                        <th>TRẠNG THÁI TÀI KHOẢN</th>
                    </tr>
                </thead>

                <tbody>

                <% if (danhSachNhanVien.isEmpty()) { %>

                    <tr>
                        <td colspan="7">
                            <div class="empty-state">
                                <i class="fa-solid fa-user-slash d-block"></i>
                                <h5>Chưa có hồ sơ kỹ thuật viên</h5>
                                <p class="mb-0">
                                    <% if (!tuKhoa.trim().isEmpty()) { %>
                                        Không tìm thấy kỹ thuật viên phù hợp với từ khóa.
                                    <% } else { %>
                                        Hiện tại chưa có hồ sơ kỹ thuật viên trong hệ thống.
                                    <% } %>
                                </p>
                            </div>
                        </td>
                    </tr>

                <% } else {
                    for (NhanVien nv : danhSachNhanVien) {

                        String trangThai = nv.getTrangThai() == null
                            ? "" : nv.getTrangThai();

                        String cssTrangThai = "status-unknown";

                        if ("Dang lam".equalsIgnoreCase(trangThai)) {
                            cssTrangThai = "status-working";
                        } else if ("Tam nghi".equalsIgnoreCase(trangThai)) {
                            cssTrangThai = "status-rest";
                        } else if ("Nghi viec".equalsIgnoreCase(trangThai)) {
                            cssTrangThai = "status-stop";
                        }

                        String trangThaiTK = nv.getTrangThaiTaiKhoan() == null
                            ? "" : nv.getTrangThaiTaiKhoan();
                %>

                    <tr>
                        <td>
                            <strong>#<%=nv.getMaNhanVien()%></strong>
                        </td>

                        <td>
                            <div class="employee-name">
                                <%=nv.getHoTen() == null ? "" : nv.getHoTen()%>
                            </div>

                            <div class="sub-text">
                                <i class="fa-solid fa-phone me-1"></i>
                                <%=nv.getSoDienThoai() == null
                                    ? "Chưa cập nhật" : nv.getSoDienThoai()%>
                            </div>

                            <div class="sub-text">
                                <i class="fa-solid fa-envelope me-1"></i>
                                <%=nv.getEmail() == null || nv.getEmail().trim().isEmpty()
                                    ? "Chưa cập nhật" : nv.getEmail()%>
                            </div>
                        </td>

                        <td>
                            <strong>
                                <%=nv.getTenDangNhap() == null
                                    ? "" : nv.getTenDangNhap()%>
                            </strong>

                            <div class="sub-text">
                                Mã tài khoản: <%=nv.getMaTaiKhoan()%>
                            </div>
                        </td>

                        <td>
                            <span class="type-badge">
                                <i class="fa-solid fa-wrench me-1"></i>
                                Kỹ thuật viên
                            </span>
                        </td>

                        <td>
                            <%=nv.getNgayVaoLam() == null
                                ? "Chưa cập nhật" : nv.getNgayVaoLam()%>
                        </td>

                        <td>
                            <span class="status <%=cssTrangThai%>">
                                <%=trangThai.isEmpty()
                                    ? "Chưa xác định" : trangThai%>
                            </span>
                        </td>

                        <td>
                            <% if ("Hoat dong".equalsIgnoreCase(trangThaiTK)) { %>
                                <span class="status status-working">
                                    Hoạt động
                                </span>
                            <% } else if ("Khoa".equalsIgnoreCase(trangThaiTK)) { %>
                                <span class="status status-stop">
                                    Đã khóa
                                </span>
                            <% } else { %>
                                <span class="status status-unknown">
                                    <%=trangThaiTK.isEmpty()
                                        ? "Chưa xác định" : trangThaiTK%>
                                </span>
                            <% } %>
                        </td>
                    </tr>

                <%  }
                   } %>

                </tbody>
            </table>
        </div>

    </section>

</main>

</body>
</html>

