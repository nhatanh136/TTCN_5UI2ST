
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.sql.Timestamp" %>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("maTaiKhoan") == null
            || session.getAttribute("vaiTro") == null) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    String vaiTro = String.valueOf(session.getAttribute("vaiTro"));

    if (!"NhanVien".equalsIgnoreCase(vaiTro)
            && !"Admin".equalsIgnoreCase(vaiTro)
            && !"employee".equalsIgnoreCase(vaiTro)
            && !"quantri".equalsIgnoreCase(vaiTro)
            && !"quantrivien".equalsIgnoreCase(vaiTro)) {
        response.sendRedirect(ctx + "/index.jsp");
        return;
    }

    List<Map<String, Object>> danhSachHoaDon =
        (List<Map<String, Object>>) request.getAttribute("danhSachHoaDon");

    List<Map<String, Object>> lichSu =
        (List<Map<String, Object>>) request.getAttribute("lichSuThanhToan");

    if (danhSachHoaDon == null) {
        danhSachHoaDon = new java.util.ArrayList<>();
    }

    if (lichSu == null) {
        lichSu = new java.util.ArrayList<>();
    }

    NumberFormat tienTe = NumberFormat.getNumberInstance(new Locale("vi", "VN"));

    BigDecimal tongDaThu = BigDecimal.ZERO;
    BigDecimal tongConNo = BigDecimal.ZERO;

    for (Map<String, Object> hd : danhSachHoaDon) {
        BigDecimal daThu = (BigDecimal) hd.get("daThanhToan");
        BigDecimal conNo = (BigDecimal) hd.get("conNo");

        if (daThu != null) tongDaThu = tongDaThu.add(daThu);
        if (conNo != null) tongConNo = tongConNo.add(conNo);
    }

    Object thongBao = request.getAttribute("thongBao");
    Object loi = request.getAttribute("loi");
    Object maHoaDonDangXem = request.getAttribute("maHoaDonDangXem");

    String maHoaDonLichSu = maHoaDonDangXem == null
        ? "" : String.valueOf(maHoaDonDangXem);

    String tenTaiKhoan = String.valueOf(session.getAttribute("tenDangNhap"));
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Thanh toán & hóa đơn - Garage Premium</title>

    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">

    <style>
        * { box-sizing: border-box; }

        body {
            margin: 0;
            font-family: 'Be Vietnam Pro', sans-serif;
            background: #f3f6fa;
            color: #17243b;
        }

        .sidebar {
            position: fixed;
            left: 0;
            top: 0;
            width: 255px;
            height: 100vh;
            background: #14243d;
            padding: 25px 17px;
            color: white;
            z-index: 1000;
            overflow-y: auto;
            display: flex;
            flex-direction: column;
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 0 10px 28px;
            border-bottom: 1px solid rgba(255,255,255,.1);
            margin-bottom: 25px;
        }

        .brand-icon {
            width: 43px;
            height: 43px;
            min-width: 43px;
            border-radius: 13px;
            background: #f28b27;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 22px;
        }

        .brand-name {
            font-size: 17px;
            font-weight: 800;
            letter-spacing: .3px;
        }

        .brand-sub {
            font-size: 10px;
            color: #aab7ca;
            margin-top: 3px;
            letter-spacing: 1.3px;
        }

        .menu-label {
            font-size: 10px;
            color: #8292aa;
            font-weight: 700;
            letter-spacing: 1.3px;
            padding: 0 12px;
            margin: 24px 0 10px;
        }

        .menu-link {
            display: flex;
            align-items: center;
            gap: 12px;
            width: 100%;
            padding: 12px 13px;
            border-radius: 10px;
            color: #bdc9d9;
            text-decoration: none;
            font-size: 12px;
            font-weight: 500;
            margin-bottom: 5px;
            transition: .2s;
        }

        .menu-link i {
            width: 20px;
            min-width: 20px;
            text-align: center;
            font-size: 17px;
        }

        .menu-link:hover,
        .menu-link.active {
            background: rgba(242,139,39,.16);
            color: #ffad5c;
        }

        .sidebar-bottom {
            margin-top: auto;
            padding: 18px 5px 5px;
            border-top: 1px solid rgba(255,255,255,.1);
            font-size: 11px;
            color: #9eacc0;
        }

        .sidebar .logout-link {
            color: #ffad5c;
            margin-bottom: 10px;
        }

        .sidebar .logout-link:hover {
            background: rgba(242,139,39,.16);
            color: #ffad5c;
        }

        .main {
            margin-left: 255px;
            padding: 30px 34px;
            min-height: 100vh;
        }

        .topbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            margin-bottom: 30px;
        }

        .breadcrumb-text {
            font-size: 11px;
            color: #8793a5;
            margin-bottom: 7px;
        }

        .page-title {
            font-size: 25px;
            font-weight: 800;
            margin: 0;
            color: #182943;
        }

        .user-info {
            display: flex;
            align-items: center;
            gap: 10px;
            background: white;
            padding: 9px 14px;
            border-radius: 12px;
            box-shadow: 0 3px 14px rgba(20,36,61,.05);
            font-size: 12px;
            font-weight: 600;
            white-space: nowrap;
        }

        .avatar {
            width: 34px;
            height: 34px;
            border-radius: 10px;
            background: #fff0df;
            color: #ed8422;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 16px;
        }

        .stats {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 18px;
            margin-bottom: 25px;
        }

        .stat-card {
            background: white;
            border-radius: 15px;
            padding: 21px;
            box-shadow: 0 4px 18px rgba(20,36,61,.045);
            display: flex;
            justify-content: space-between;
            align-items: center;
            min-width: 0;
        }

        .stat-label {
            color: #8290a3;
            font-size: 11px;
            font-weight: 600;
            margin-bottom: 9px;
        }

        .stat-value {
            color: #192b45;
            font-size: 22px;
            font-weight: 800;
            overflow-wrap: anywhere;
        }

        .stat-icon {
            width: 46px;
            height: 46px;
            min-width: 46px;
            border-radius: 13px;
            display: flex;
            justify-content: center;
            align-items: center;
            font-size: 21px;
        }

        .orange { background: #fff0df; color: #ed8b2c; }
        .blue { background: #e8f1ff; color: #4284dc; }
        .green { background: #e5f8ef; color: #27a56d; }

        .panel {
            background: white;
            border-radius: 15px;
            padding: 23px;
            box-shadow: 0 4px 18px rgba(20,36,61,.045);
            margin-bottom: 23px;
        }

        .panel-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            margin-bottom: 20px;
        }

        .panel-title {
            font-size: 15px;
            font-weight: 800;
            color: #1a2b44;
            margin: 0;
        }

        .panel-subtitle {
            font-size: 10px;
            color: #8b98aa;
            margin-top: 5px;
        }

        .section-icon {
            color: #ed8b2c;
            margin-right: 7px;
        }

        .table {
            font-size: 11px;
            vertical-align: middle;
            margin-bottom: 0;
        }

        .table thead th {
            background: #f6f8fb;
            color: #8290a3;
            font-size: 10px;
            font-weight: 700;
            border: 0;
            padding: 13px 12px;
            white-space: nowrap;
        }

        .table tbody td {
            padding: 14px 12px;
            border-color: #edf0f4;
            color: #43516a;
        }

        .table tbody tr:hover {
            background: #fafbfd;
        }

        .money {
            font-weight: 700;
            color: #1c2e49;
            white-space: nowrap;
        }

        .badge-status {
            display: inline-block;
            border-radius: 20px;
            padding: 6px 10px;
            font-size: 9px;
            font-weight: 700;
            white-space: nowrap;
        }

        .status-paid {
            background: #e5f8ef;
            color: #229b67;
        }

        .status-unpaid {
            background: #fff1df;
            color: #d98222;
        }

        .btn-outline {
            border: 1px solid #e2e7ee;
            background: white;
            color: #4c5b70;
            border-radius: 8px;
            padding: 9px 13px;
            font-size: 10px;
            text-decoration: none;
            font-weight: 600;
            display: inline-block;
            cursor: pointer;
            white-space: nowrap;
        }

        .btn-outline:hover {
            background: #f5f7fa;
            color: #ed8b2c;
        }

        .btn-search {
            border: 1px solid #ed8422;
            background: #ed8422;
            color: white;
            border-radius: 8px;
            padding: 9px 16px;
            font-size: 11px;
            font-weight: 700;
            white-space: nowrap;
            cursor: pointer;
            transition: .2s;
        }

        .btn-search:hover {
            background: #d87517;
            border-color: #d87517;
            color: white;
        }

        .form-label {
            color: #526178;
            font-size: 11px;
            font-weight: 700;
            margin-bottom: 8px;
        }

        .form-control {
            border: 1px solid #e2e7ee;
            border-radius: 9px;
            padding: 11px 12px;
            font-size: 11px;
            color: #293a53;
        }

        .form-control:focus {
            border-color: #f2a04e;
            box-shadow: 0 0 0 3px rgba(242,139,39,.1);
        }

        .form-hint {
            color: #8995a6;
            font-size: 10px;
            margin-top: 7px;
        }

        .lookup-box {
            background: #f7f9fc;
            border: 1px solid #edf0f4;
            border-radius: 12px;
            padding: 18px;
        }

        .lookup-result {
            background: white;
            border: 1px solid #edf0f4;
            border-radius: 11px;
            padding: 17px;
            margin-top: 15px;
        }

        .lookup-value {
            font-size: 12px;
            font-weight: 700;
            color: #1c2e49;
            overflow-wrap: anywhere;
        }

        .lookup-money {
            font-size: 13px;
            font-weight: 800;
            overflow-wrap: anywhere;
        }

        .lookup-label {
            color: #8995a6;
            font-size: 10px;
            margin-bottom: 5px;
        }

        .lookup-empty {
            text-align: center;
            padding: 18px;
            color: #8995a6;
            font-size: 11px;
        }

        .empty {
            text-align: center;
            padding: 35px 15px !important;
            color: #8b98aa !important;
        }

        .empty i {
            font-size: 28px;
            display: block;
            margin-bottom: 10px;
            color: #bdc8d5;
        }

        .alert {
            font-size: 12px;
            border-radius: 10px;
        }

        .history-box {
            border-left: 3px solid #f28b27;
            padding-left: 15px;
            margin-top: 10px;
        }

        .history-item {
            padding: 12px 0;
            border-bottom: 1px solid #edf0f4;
            font-size: 11px;
        }

        .history-item:last-child {
            border-bottom: 0;
        }

        .footer {
            text-align: center;
            color: #9aa5b4;
            font-size: 10px;
            padding: 10px;
        }

        @media(max-width: 1100px) {
            .sidebar { width: 220px; }
            .main { margin-left: 220px; padding: 24px; }
            .stats { grid-template-columns: 1fr 1fr; }
        }

        @media(max-width: 768px) {
            .sidebar {
                position: relative;
                width: 100%;
                height: auto;
                min-height: auto;
            }

            .sidebar-bottom { margin-top: 25px; }
            .main { margin-left: 0; padding: 18px; }
            .stats { grid-template-columns: 1fr; }

            .topbar {
                align-items: flex-start;
                gap: 12px;
                flex-direction: column;
            }

            .panel { overflow-x: auto; }
            .page-title { font-size: 21px; }
        }

        @media(max-width: 576px) {
            .lookup-box .input-group {
                flex-wrap: wrap;
            }

            .lookup-box .input-group .form-control {
                min-width: 0;
                flex: 1 1 60%;
            }

            .lookup-box .input-group .btn-search,
            .lookup-box .input-group .btn-outline {
                flex: 1;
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
            <div class="breadcrumb-text">
                Garage Premium / Tài chính / Thanh toán
            </div>

            <h1 class="page-title">Thanh toán & hóa đơn</h1>

            <div class="panel-subtitle">
                Tra cứu hóa đơn và theo dõi công nợ khách hàng
            </div>
        </div>

        <div class="user-info">
            <div class="avatar">
                <i class="bi bi-person-fill"></i>
            </div>

            <div>
                <div><%= tenTaiKhoan %></div>
                <small class="text-secondary">Nhân viên quản lý</small>
            </div>
        </div>

    </div>

    <% if (thongBao != null) { %>
        <div class="alert alert-success">
            <i class="bi bi-check-circle-fill me-2"></i>
            <%= thongBao %>
        </div>
    <% } %>

    <% if (loi != null) { %>
        <div class="alert alert-danger">
            <i class="bi bi-exclamation-circle-fill me-2"></i>
            <%= loi %>
        </div>
    <% } %>

    <!-- THONG KE -->

    <section class="stats">

        <div class="stat-card">
            <div>
                <div class="stat-label">TỔNG SỐ HÓA ĐƠN</div>
                <div class="stat-value"><%= danhSachHoaDon.size() %></div>
            </div>

            <div class="stat-icon blue">
                <i class="bi bi-receipt"></i>
            </div>
        </div>

        <div class="stat-card">
            <div>
                <div class="stat-label">TỔNG TIỀN ĐÃ THU</div>
                <div class="stat-value" style="font-size:18px;">
                    <%= tienTe.format(tongDaThu) %> đ
                </div>
            </div>

            <div class="stat-icon green">
                <i class="bi bi-cash-stack"></i>
            </div>
        </div>

        <div class="stat-card">
            <div>
                <div class="stat-label">TỔNG CÔNG NỢ</div>
                <div class="stat-value" style="font-size:18px;">
                    <%= tienTe.format(tongConNo) %> đ
                </div>
            </div>

            <div class="stat-icon orange">
                <i class="bi bi-wallet2"></i>
            </div>
        </div>

    </section>

    <!-- TRA CUU PHIEU SUA CHUA -->

    <section class="panel">

        <div class="panel-heading">
            <div>
                <h2 class="panel-title">
                    <i class="bi bi-search section-icon"></i>
                    Tra cứu phiếu sửa chữa
                </h2>

                <div class="panel-subtitle">
                    Tìm kiếm thông tin hóa đơn và tình trạng thanh toán của khách hàng
                </div>
            </div>

            <span class="badge-status status-paid">
                Chế độ tra cứu
            </span>
        </div>

        <div class="lookup-box">

            <label class="form-label" for="tuKhoaTraCuu">
                Nhập thông tin cần tra cứu
            </label>

            <div class="input-group">

                <span class="input-group-text"
                      style="background:white;border-color:#e2e7ee;">
                    <i class="bi bi-search" style="color:#ed8422;"></i>
                </span>

                <input type="text"
                       id="tuKhoaTraCuu"
                       class="form-control"
                       placeholder="Mã phiếu, mã hóa đơn, tên khách hàng, số điện thoại hoặc biển số xe...">

                <button type="button"
                        class="btn-search"
                        id="btnTimTraCuu">
                    <i class="bi bi-search me-1"></i>
                    Tìm kiếm
                </button>

                <button type="button"
                        class="btn-outline"
                        id="btnXoaTraCuu">
                    <i class="bi bi-x-circle me-1"></i>
                    Xóa tìm kiếm
                </button>

            </div>

            <div class="form-hint" id="ketQuaTraCuu" aria-live="polite">
                Nhập thông tin để tra cứu tình trạng thanh toán.
            </div>

            <div id="chiTietTraCuu"
                 class="lookup-result"
                 style="display:none;">

                <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
                    <strong style="font-size:12px;color:#1a2b44;">
                        <i class="bi bi-receipt me-1" style="color:#ed8422;"></i>
                        Thông tin thanh toán
                    </strong>

                    <span id="trangThaiTraCuu"
                          class="badge-status status-unpaid">
                    </span>
                </div>

                <div class="row g-3">

                    <div class="col-md-6">
                        <div class="lookup-label">Mã phiếu sửa chữa</div>
                        <div class="lookup-value" id="ctMaPhieu">--</div>
                    </div>

                    <div class="col-md-6">
                        <div class="lookup-label">Mã hóa đơn</div>
                        <div class="lookup-value" id="ctMaHoaDon">--</div>
                    </div>

                    <div class="col-md-6">
                        <div class="lookup-label">Khách hàng</div>
                        <div class="lookup-value" id="ctKhachHang">--</div>
                    </div>

                    <div class="col-md-6">
                        <div class="lookup-label">Biển số xe</div>
                        <div class="lookup-value" id="ctBienSo">--</div>
                    </div>

                    <div class="col-md-4">
                        <div class="lookup-label">Tổng tiền</div>
                        <div class="lookup-money" id="ctTongTien">--</div>
                    </div>

                    <div class="col-md-4">
                        <div class="lookup-label">Đã thanh toán</div>
                        <div class="lookup-money" id="ctDaThu" style="color:#219b68;">--</div>
                    </div>

                    <div class="col-md-4">
                        <div class="lookup-label">Còn nợ</div>
                        <div class="lookup-money" id="ctConNo" style="color:#e38b28;">--</div>
                    </div>

                </div>
            </div>

            <div id="khongCoKetQua"
                 class="lookup-result lookup-empty"
                 style="display:none;">
                <i class="bi bi-search d-block mb-2" style="font-size:22px;"></i>
                Không tìm thấy hóa đơn phù hợp với thông tin tra cứu.
            </div>

        </div>

    </section>

    <!-- DANH SACH HOA DON -->

    <section class="panel">

        <div class="panel-heading">
            <div>
                <h2 class="panel-title">
                    <i class="bi bi-receipt section-icon"></i>
                    Danh sách hóa đơn
                </h2>

                <div class="panel-subtitle">
                    Theo dõi tình trạng thanh toán của khách hàng và phiếu sửa chữa
                </div>
            </div>
        </div>

        <div class="table-responsive">

            <table class="table">

                <thead>
                    <tr>
                        <th>MÃ HÓA ĐƠN</th>
                        <th>KHÁCH HÀNG</th>
                        <th>BIỂN SỐ XE</th>
                        <th>MÃ PHIẾU SỬA CHỮA</th>
                        <th>TỔNG TIỀN</th>
                        <th>ĐÃ THANH TOÁN</th>
                        <th>CÒN NỢ</th>
                        <th>TRẠNG THÁI</th>
                        <th>THAO TÁC</th>
                    </tr>
                </thead>

                <tbody>

                <% if (danhSachHoaDon.isEmpty()) { %>

                    <tr>
                        <td colspan="9" class="empty">
                            <i class="bi bi-receipt"></i>
                            Chưa có hóa đơn nào được tạo.
                        </td>
                    </tr>

                <% } else {

                    for (Map<String, Object> hd : danhSachHoaDon) {

                        int maHD = ((Number) hd.get("maHoaDon")).intValue();

                        Object maPhieuObj = hd.get("maPhieuSC");
                        String maPhieuHienThi = maPhieuObj == null
                                ? "--" : String.valueOf(maPhieuObj);

                        BigDecimal tong = (BigDecimal) hd.get("tongTien");
                        BigDecimal daThu = (BigDecimal) hd.get("daThanhToan");
                        BigDecimal conNo = (BigDecimal) hd.get("conNo");

                        if (tong == null) tong = BigDecimal.ZERO;
                        if (daThu == null) daThu = BigDecimal.ZERO;
                        if (conNo == null) conNo = BigDecimal.ZERO;

                        String trangThai = String.valueOf(hd.get("trangThai"));

                        boolean daThanhToan =
                                "Da thanh toan".equalsIgnoreCase(trangThai)
                                || conNo.compareTo(BigDecimal.ZERO) <= 0;

                        String hoTen = hd.get("hoTen") == null
                                ? "" : String.valueOf(hd.get("hoTen"));

                        String soDienThoai = hd.get("soDienThoai") == null
                                ? "" : String.valueOf(hd.get("soDienThoai"));

                        String bienSoXe = hd.get("bienSoXe") == null
                                ? "" : String.valueOf(hd.get("bienSoXe"));
                %>

                    <tr class="hoa-don-row"
                        data-mahd="<%= maHD %>"
                        data-maphieu="<%= maPhieuHienThi %>"
                        data-tong="<%= tong.toPlainString() %>"
                        data-dathu="<%= daThu.toPlainString() %>"
                        data-conno="<%= conNo.toPlainString() %>">

                        <td>
                            <strong>#HD<%= maHD %></strong>
                        </td>

                        <td>
                            <strong><%= hoTen %></strong>
                            <div class="text-secondary mt-1">
                                <%= soDienThoai %>
                            </div>
                        </td>

                        <td><%= bienSoXe %></td>

                        <td>
                            <span style="font-weight:700;color:#ed8422;">
                                #<%= maPhieuHienThi %>
                            </span>
                        </td>

                        <td class="money">
                            <%= tienTe.format(tong) %> đ
                        </td>

                        <td class="money" style="color:#219b68;">
                            <%= tienTe.format(daThu) %> đ
                        </td>

                        <td class="money" style="color:#e38b28;">
                            <%= tienTe.format(conNo) %> đ
                        </td>

                        <td>
                            <% if (daThanhToan) { %>
                                <span class="badge-status status-paid">
                                    Đã thanh toán
                                </span>
                            <% } else if (daThu.compareTo(BigDecimal.ZERO) > 0) { %>
                                <span class="badge-status status-unpaid">
                                    Thanh toán một phần
                                </span>
                            <% } else { %>
                                <span class="badge-status status-unpaid">
                                    Chưa thanh toán
                                </span>
                            <% } %>
                        </td>

                        <td>
                            <a class="btn-outline"
                               href="<%= ctx %>/thanhtoan?maHoaDon=<%= maHD %>">
                                <i class="bi bi-clock-history me-1"></i>
                                Lịch sử
                            </a>
                        </td>

                    </tr>

                <%  }
                   } %>

                </tbody>

            </table>

        </div>

        <div class="form-hint mt-3" id="thongKeLocHoaDon">
            Hiển thị <%= danhSachHoaDon.size() %> hóa đơn.
        </div>

    </section>

    <!-- LICH SU THANH TOAN -->

    <% if (maHoaDonDangXem != null) { %>

    <section class="panel">

        <div class="panel-heading">

            <div>
                <h2 class="panel-title">
                    <i class="bi bi-clock-history section-icon"></i>
                    Lịch sử thanh toán hóa đơn #HD<%= maHoaDonLichSu %>
                </h2>

                <div class="panel-subtitle">
                    Chi tiết các lần thanh toán đã được ghi nhận trước đây
                </div>
            </div>

            <a href="<%= ctx %>/thanhtoan" class="btn-outline">
                <i class="bi bi-x-lg me-1"></i>
                Đóng
            </a>

        </div>

        <div class="history-box">

            <% if (lichSu.isEmpty()) { %>

                <div class="empty">
                    Chưa có giao dịch thanh toán.
                </div>

            <% } else {

                for (Map<String, Object> gd : lichSu) {

                    Timestamp ngay =
                        (Timestamp) gd.get("ngayThanhToan");

                    BigDecimal soTienGD =
                        (BigDecimal) gd.get("soTien");

                    String phuongThuc =
                        String.valueOf(gd.get("phuongThuc"));

                    String ghiChuGD =
                        (String) gd.get("ghiChu");
            %>

                <div class="history-item">

                    <div class="d-flex justify-content-between flex-wrap gap-2">

                        <div>
                            <strong style="color:#263852;">
                                <i class="bi bi-check-circle-fill text-success me-1"></i>
                                <%= soTienGD == null ? "0" : tienTe.format(soTienGD) %> VNĐ
                            </strong>

                            <div class="text-secondary mt-2">
                                Phương thức:

                                <%= "Tien mat".equals(phuongThuc)
                                    ? "Tiền mặt"
                                    : "Chuyen khoan".equals(phuongThuc)
                                        ? "Chuyển khoản" : "Thẻ" %>
                            </div>

                            <% if (ghiChuGD != null && !ghiChuGD.trim().isEmpty()) { %>
                                <div class="text-secondary mt-1">
                                    Ghi chú: <%= ghiChuGD %>
                                </div>
                            <% } %>
                        </div>

                        <div class="text-secondary">
                            <%= ngay == null ? "" : ngay.toString() %>
                        </div>

                    </div>

                </div>

            <%  }
               } %>

        </div>

    </section>

    <% } %>

    <div class="footer">
        GARAGE PREMIUM · HỆ THỐNG QUẢN LÝ GARA Ô TÔ
    </div>

</main>

<script>
document.addEventListener("DOMContentLoaded", function() {

    const oTraCuu = document.getElementById("tuKhoaTraCuu");
    const ketQua = document.getElementById("ketQuaTraCuu");
    const chiTiet = document.getElementById("chiTietTraCuu");
    const khongCoKetQua = document.getElementById("khongCoKetQua");

    const btnTim = document.getElementById("btnTimTraCuu");
    const btnXoa = document.getElementById("btnXoaTraCuu");

    const cacDongHoaDon = Array.from(
        document.querySelectorAll(".hoa-don-row")
    );

    const thongKeLoc = document.getElementById("thongKeLocHoaDon");

    function layNoiDungO(row, viTri) {
        const cell = row.cells[viTri];
        return cell ? cell.textContent.trim() : "";
    }

    function hienThiThongTin(id, giaTri) {
        document.getElementById(id).textContent = giaTri;
    }

    function dinhDangSoTien(soTien) {
        return Number(soTien).toLocaleString("vi-VN") + " đ";
    }

    function hienThiChiTiet(row) {

        if (!row) {
            chiTiet.style.display = "none";
            return;
        }

        const maHD = row.dataset.mahd || "--";
        const maPhieu = row.dataset.maphieu || "--";

        const khachHang = layNoiDungO(row, 1);
        const bienSo = layNoiDungO(row, 2);

        const tong = Number(row.dataset.tong || 0);
        const daThu = Number(row.dataset.dathu || 0);
        const conNo = Number(row.dataset.conno || 0);

        hienThiThongTin("ctMaHoaDon", "#HD" + maHD);
        hienThiThongTin("ctMaPhieu", "#" + maPhieu);
        hienThiThongTin("ctKhachHang", khachHang);
        hienThiThongTin("ctBienSo", bienSo);

        hienThiThongTin("ctTongTien", dinhDangSoTien(tong));
        hienThiThongTin("ctDaThu", dinhDangSoTien(daThu));
        hienThiThongTin("ctConNo", dinhDangSoTien(conNo));

        const nhanTrangThai =
            document.getElementById("trangThaiTraCuu");

        if (conNo <= 0) {
            nhanTrangThai.textContent = "Đã thanh toán";
            nhanTrangThai.className = "badge-status status-paid";
        } else if (daThu > 0) {
            nhanTrangThai.textContent = "Thanh toán một phần";
            nhanTrangThai.className = "badge-status status-unpaid";
        } else {
            nhanTrangThai.textContent = "Chưa thanh toán";
            nhanTrangThai.className = "badge-status status-unpaid";
        }

        chiTiet.style.display = "block";
    }

    function capNhatTraCuu() {

        const tuKhoa = oTraCuu.value.trim().toLocaleLowerCase("vi");

        if (tuKhoa === "") {

            ketQua.textContent = "Vui lòng nhập thông tin cần tra cứu.";

            chiTiet.style.display = "none";
            khongCoKetQua.style.display = "none";

            oTraCuu.focus();
            return;
        }

        let soKetQua = 0;
        let dongDauTien = null;

        cacDongHoaDon.forEach(function(row) {

            const noiDung = row.textContent.toLocaleLowerCase("vi");
            const phuHop = noiDung.includes(tuKhoa);

            row.style.display = phuHop ? "" : "none";

            if (phuHop) {
                soKetQua++;

                if (dongDauTien === null) {
                    dongDauTien = row;
                }
            }
        });

        thongKeLoc.textContent =
            "Đang hiển thị " + soKetQua
            + " / " + cacDongHoaDon.length + " hóa đơn.";

        if (soKetQua === 0) {

            ketQua.textContent = "Không tìm thấy kết quả phù hợp.";

            chiTiet.style.display = "none";
            khongCoKetQua.style.display = "block";

            return;
        }

        ketQua.textContent =
            "Tìm thấy " + soKetQua + " hóa đơn phù hợp.";

        khongCoKetQua.style.display = "none";

        hienThiChiTiet(dongDauTien);
    }

    function xoaTraCuu() {

        oTraCuu.value = "";

        cacDongHoaDon.forEach(function(row) {
            row.style.display = "";
        });

        thongKeLoc.textContent =
            "Hiển thị " + cacDongHoaDon.length + " hóa đơn.";

        ketQua.textContent =
            "Nhập thông tin để tra cứu tình trạng thanh toán.";

        chiTiet.style.display = "none";
        khongCoKetQua.style.display = "none";

        oTraCuu.focus();
    }

    // Tìm kiếm bằng nút
    btnTim.addEventListener("click", capNhatTraCuu);

    // Nhấn Enter để tìm kiếm
    oTraCuu.addEventListener("keydown", function(event) {
        if (event.key === "Enter") {
            event.preventDefault();
            capNhatTraCuu();
        }
    });

    // Xóa tìm kiếm
    btnXoa.addEventListener("click", xoaTraCuu);

});
</script>

</body>
</html>

