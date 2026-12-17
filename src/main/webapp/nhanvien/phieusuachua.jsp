
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.text.Normalizer" %>
<%@ page import="java.math.BigDecimal" %>

<%!
    private String esc(Object value) {
        if (value == null) return "";
        return String.valueOf(value)
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
    }

    private String formatDate(Object value, String pattern) {
        if (value == null) return "—";
        try {
            if (value instanceof Date) {
                return new SimpleDateFormat(pattern).format((Date) value);
            }
            return esc(value);
        } catch (Exception e) {
            return esc(value);
        }
    }

    private String formatMoney(Object value) {
        if (value == null) return "0 ₫";
        try {
            BigDecimal amount = new BigDecimal(String.valueOf(value));
            NumberFormat nf = NumberFormat.getInstance(new Locale("vi", "VN"));
            nf.setMaximumFractionDigits(0);
            return nf.format(amount) + " ₫";
        } catch (Exception e) {
            return "0 ₫";
        }
    }

    private String statusText(Object value) {
        String s = value == null ? "" : String.valueOf(value);
        if ("Moi tiep nhan".equalsIgnoreCase(s)) return "Mới tiếp nhận";
        if ("Cho duyet bao gia".equalsIgnoreCase(s)) return "Chờ duyệt báo giá";
        if ("Dang sua chua".equalsIgnoreCase(s)) return "Khách đã duyệt báo giá - Đang sửa chữa";
        if ("Hoan thanh".equalsIgnoreCase(s)) return "Hoàn thành";
        if ("Da giao xe".equalsIgnoreCase(s)) return "Đã giao xe";
        if ("Da huy".equalsIgnoreCase(s)) return "Đã hủy";
        return s;
    }

    private String statusClass(Object value) {
        String s = value == null ? "" : String.valueOf(value);
        if ("Moi tiep nhan".equalsIgnoreCase(s)) return "status-orange";
        if ("Cho duyet bao gia".equalsIgnoreCase(s)) return "status-yellow";
        if ("Dang sua chua".equalsIgnoreCase(s)) return "status-blue";
        if ("Hoan thanh".equalsIgnoreCase(s)
                || "Da giao xe".equalsIgnoreCase(s)) return "status-green";
        return "status-gray";
    }
%>

<%
    request.setCharacterEncoding("UTF-8");

    javax.servlet.http.HttpSession phien = request.getSession(false);

    if (phien == null
            || phien.getAttribute("maTaiKhoan") == null
            || phien.getAttribute("vaiTro") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String vaiTroGoc = String.valueOf(phien.getAttribute("vaiTro"));
    String vaiTroChuan = Normalizer.normalize(
        vaiTroGoc, Normalizer.Form.NFD
    ).replaceAll("\\p{M}", "")
     .replaceAll("[\\s_-]", "")
     .toLowerCase(Locale.ROOT);

    if (!"nhanvien".equals(vaiTroChuan)
            && !"employee".equals(vaiTroChuan)) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }

    String ctx = request.getContextPath();

    String tenDangNhap = phien.getAttribute("tenDangNhap") != null
        ? String.valueOf(phien.getAttribute("tenDangNhap"))
        : "Nhân viên";

    List<Map<String, Object>> danhSach =
        (List<Map<String, Object>>) request.getAttribute("danhSachPhieuSuaChua");

    if (danhSach == null) danhSach = new ArrayList<Map<String, Object>>();

    List<Map<String, Object>> danhSachCongViec =
        (List<Map<String, Object>>) request.getAttribute("danhSachCongViec");

    if (danhSachCongViec == null) danhSachCongViec = new ArrayList<Map<String, Object>>();

    List<Map<String, Object>> danhSachPhuTung =
        (List<Map<String, Object>>) request.getAttribute("danhSachPhuTung");

    if (danhSachPhuTung == null) danhSachPhuTung = new ArrayList<Map<String, Object>>();

    List<Map<String, Object>> chiTietBaoGia =
        (List<Map<String, Object>>) request.getAttribute("chiTietBaoGia");

    if (chiTietBaoGia == null) chiTietBaoGia = new ArrayList<Map<String, Object>>();

    Map<String, Object> lichHen =
        (Map<String, Object>) request.getAttribute("thongTinLichHen");

    Map<String, Object> phieu =
        (Map<String, Object>) request.getAttribute("phieuDuocChon");

    Map<String, Object> baoGia =
        (Map<String, Object>) request.getAttribute("thongTinBaoGia");

    Integer maPhieuDaCo =
        (Integer) request.getAttribute("maPhieuDaCo");

    String loi = (String) request.getAttribute("loi");
    String thongBao = (String) request.getAttribute("thongBao");

    int tongPhieu = danhSach.size();
    int moiTiepNhan = 0;
    int choDuyetBaoGia = 0;
    int dangSuaChua = 0;
    int hoanThanh = 0;

    for (Map<String, Object> p : danhSach) {
        String tt = String.valueOf(p.get("trangThai"));
        if ("Moi tiep nhan".equalsIgnoreCase(tt)) moiTiepNhan++;
        else if ("Cho duyet bao gia".equalsIgnoreCase(tt)) choDuyetBaoGia++;
        else if ("Dang sua chua".equalsIgnoreCase(tt)) dangSuaChua++;
        else if ("Hoan thanh".equalsIgnoreCase(tt)
                || "Da giao xe".equalsIgnoreCase(tt)) hoanThanh++;
    }

    boolean coPhieu = phieu != null;

    String trangThaiPhieu = coPhieu
        ? String.valueOf(phieu.get("trangThai")) : "";

    boolean duocCapNhatTinhTrang =
        "Moi tiep nhan".equalsIgnoreCase(trangThaiPhieu);

    boolean duocLapBaoGia =
        "Moi tiep nhan".equalsIgnoreCase(trangThaiPhieu)
        || "Cho duyet bao gia".equalsIgnoreCase(trangThaiPhieu);

    boolean baoGiaDaDuyet = baoGia != null
        && "Da dong y".equalsIgnoreCase(String.valueOf(baoGia.get("trangThai")));

    if (baoGiaDaDuyet) duocLapBaoGia = false;

    boolean duocXacNhanHoanThanh =
        "Dang sua chua".equalsIgnoreCase(trangThaiPhieu)
        && baoGiaDaDuyet;
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý phiếu sửa chữa - FastAuto</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

    <style>
        :root {
            --navy: #101d32;
            --navy-light: #1d3150;
            --orange: #f58220;
            --orange-dark: #df6d0c;
            --background: #f3f6fb;
            --text: #172b4d;
            --muted: #7b8798;
            --border: #e8edf4;
        }

        * { box-sizing: border-box; }

        body {
            margin: 0;
            font-family: 'Be Vietnam Pro', sans-serif;
            background: var(--background);
            color: var(--text);
        }

        a { text-decoration: none; }

        .sidebar {
            position: fixed;
            inset: 0 auto 0 0;
            width: 245px;
            height: 100vh;
            background: var(--navy);
            color: white;
            padding: 22px 15px;
            display: flex;
            flex-direction: column;
            z-index: 1000;
            overflow-y: auto;
        }

        .brand {
            text-align: center;
            padding: 10px 5px 26px;
            border-bottom: 1px solid rgba(255,255,255,.13);
            margin-bottom: 22px;
        }

        .brand-icon {
            font-size: 38px;
            color: var(--orange);
            margin-bottom: 8px;
        }

        .brand h2 {
            font-size: 21px;
            font-weight: 800;
            letter-spacing: 1px;
            margin-bottom: 4px;
        }

        .brand p {
            font-size: 11px;
            color: #aebbd0;
            letter-spacing: 2px;
            margin: 0;
        }

        .menu-label {
            color: #8292aa;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: 1.5px;
            margin: 18px 10px 9px;
        }

        .menu-link {
            display: flex;
            align-items: center;
            gap: 13px;
            padding: 13px 14px;
            margin-bottom: 5px;
            border-radius: 10px;
            color: #dce5f2;
            font-size: 13px;
            transition: .2s;
        }

        .menu-link i {
            width: 20px;
            text-align: center;
            font-size: 16px;
        }

        .menu-link:hover, .menu-link.active {
            color: white;
            background: linear-gradient(90deg, #ff922b, #ed710c);
            box-shadow: 0 5px 15px rgba(245,130,32,.25);
        }

        .menu-divider {
            border-color: rgba(255,255,255,.15);
            margin: 15px 5px;
        }

        .logout-link {
            margin-top: auto;
            color: #ff9b48;
            border: 1px solid rgba(245,130,32,.5);
        }

        .logout-link:hover {
            background: var(--orange);
            color: white;
        }

        .main-content {
            margin-left: 245px;
            padding: 25px 30px;
            min-height: 100vh;
        }

        .top-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 15px;
            margin-bottom: 25px;
        }

        .top-header h3 {
            font-size: 22px;
            font-weight: 800;
            margin: 0;
        }

        .top-header p {
            color: var(--muted);
            font-size: 12px;
            margin: 6px 0 0;
        }

        .user-box {
            display: flex;
            align-items: center;
            gap: 11px;
            background: white;
            padding: 9px 15px;
            border-radius: 30px;
            box-shadow: 0 3px 15px rgba(16,29,50,.06);
        }

        .user-avatar {
            width: 36px;
            height: 36px;
            display: flex;
            justify-content: center;
            align-items: center;
            background: #fff0e3;
            color: var(--orange);
            border-radius: 50%;
        }

        .user-info strong {
            display: block;
            font-size: 12px;
        }

        .user-info span {
            color: var(--muted);
            font-size: 10px;
        }

        .role-badge {
            background: #fff0e3;
            color: #d9680c;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 10px;
            font-weight: 700;
        }

        .page-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
            margin-bottom: 22px;
        }

        .page-title {
            font-size: 25px;
            font-weight: 800;
            color: var(--navy);
            margin-bottom: 7px;
        }

        .page-subtitle {
            color: var(--muted);
            font-size: 12px;
            margin: 0;
        }

        .btn-outline-custom, .btn-primary-custom, .btn-small {
            display: inline-flex;
            justify-content: center;
            align-items: center;
            gap: 8px;
            border-radius: 9px;
            font-size: 12px;
            font-weight: 700;
            padding: 10px 15px;
            transition: .2s;
            cursor: pointer;
        }

        .btn-outline-custom {
            border: 1px solid #dce3ed;
            background: white;
            color: var(--navy);
        }

        .btn-outline-custom:hover {
            background: var(--navy);
            color: white;
        }

        .btn-primary-custom {
            border: none;
            background: var(--orange);
            color: white;
        }

        .btn-primary-custom:hover {
            background: var(--orange-dark);
            color: white;
            transform: translateY(-1px);
        }

        .btn-primary-custom:disabled {
            background: #aab3c0;
            cursor: not-allowed;
        }

        .btn-small {
            padding: 8px 11px;
            font-size: 10px;
            border: 1px solid var(--border);
            color: var(--navy);
            background: white;
        }

        .btn-small:hover {
            background: #f1f4f9;
            color: var(--navy);
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 16px;
            margin-bottom: 23px;
        }

        .stat-card {
            display: flex;
            align-items: center;
            gap: 13px;
            background: white;
            padding: 18px;
            border-radius: 14px;
            box-shadow: 0 5px 18px rgba(16,29,50,.05);
            min-width: 0;
        }

        .stat-icon {
            width: 48px;
            height: 48px;
            flex-shrink: 0;
            display: flex;
            justify-content: center;
            align-items: center;
            border-radius: 13px;
            font-size: 19px;
        }

        .stat-orange { background: #fff0e3; color: var(--orange); }
        .stat-yellow { background: #fff6df; color: #d99a13; }
        .stat-blue { background: #e6f1ff; color: #3478cb; }
        .stat-green { background: #e3f7ed; color: #19945c; }

        .stat-info p {
            color: var(--muted);
            font-size: 11px;
            margin: 0 0 4px;
        }

        .stat-info h3 {
            font-size: 23px;
            font-weight: 800;
            margin: 0;
            color: var(--navy);
        }

        .content-card {
            background: white;
            border: none;
            border-radius: 15px;
            box-shadow: 0 5px 20px rgba(16,29,50,.06);
            overflow: hidden;
            margin-bottom: 22px;
        }

        .card-body-custom { padding: 24px; }

        .section-title {
            font-size: 16px;
            font-weight: 800;
            color: var(--navy);
            margin-bottom: 5px;
        }

        .section-subtitle {
            color: var(--muted);
            font-size: 11px;
            margin: 0;
        }

        .section-heading {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            flex-wrap: wrap;
            gap: 12px;
            margin-bottom: 20px;
        }

        .total-badge {
            background: #fff0e3;
            color: #d9680c;
            padding: 8px 13px;
            border-radius: 20px;
            font-size: 11px;
            font-weight: 700;
        }

        .info-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 13px;
            margin: 18px 0;
        }

        .info-item {
            padding: 14px;
            border: 1px solid var(--border);
            background: #f9fbfe;
            border-radius: 11px;
            min-width: 0;
        }

        .info-item span {
            display: block;
            color: var(--muted);
            font-size: 10px;
            margin-bottom: 6px;
        }

        .info-item strong {
            color: var(--navy);
            font-size: 12px;
            overflow-wrap: anywhere;
        }

        .license-plate {
            display: inline-block;
            background: #f1f4f9;
            color: var(--navy);
            padding: 5px 8px;
            border-radius: 6px;
            font-weight: 700;
            white-space: nowrap;
        }

        .status-badge {
            display: inline-block;
            padding: 7px 11px;
            border-radius: 20px;
            font-size: 10px;
            font-weight: 700;
            white-space: nowrap;
        }

        .status-orange { background: #fff0e3; color: #c9680e; }
        .status-yellow { background: #fff3d5; color: #a87500; }
        .status-blue { background: #e2efff; color: #2868ae; }
        .status-green { background: #def5e8; color: #16804c; }
        .status-gray { background: #edf0f4; color: #687586; }

        .alert {
            border: none;
            border-radius: 12px;
            font-size: 12px;
        }

        .table-responsive {
            border: 1px solid var(--border);
            border-radius: 10px;
        }

        .table {
            margin: 0;
            min-width: 1250px;
            border-color: var(--border);
        }

        .table thead th {
            background: #f1f4f9;
            color: var(--navy);
            white-space: nowrap;
            font-size: 11px;
            font-weight: 700;
            padding: 14px 11px;
            vertical-align: middle;
        }

        .table tbody td {
            vertical-align: middle;
            font-size: 11px;
            padding: 13px 11px;
            color: #45546a;
        }

        .table tbody tr:hover { background: #f8fbff; }

        .customer-name { color: var(--navy); font-weight: 700; }

        .form-label-custom {
            color: var(--navy);
            font-size: 11px;
            font-weight: 700;
            margin-bottom: 7px;
        }

        .form-control, .form-select {
            font-family: inherit;
            font-size: 12px;
            border: 1px solid #dfe6ef;
            border-radius: 9px;
            padding: 11px 12px;
            color: var(--text);
        }

        .form-control:focus, .form-select:focus {
            border-color: var(--orange);
            box-shadow: 0 0 0 3px rgba(245,130,32,.12);
        }

        textarea.form-control { min-height: 100px; resize: vertical; }

        .detail-banner {
            background: linear-gradient(120deg, #101d32, #203958);
            color: white;
            border-radius: 13px;
            padding: 20px;
            margin-bottom: 20px;
        }

        .detail-banner h4 {
            font-size: 18px;
            font-weight: 800;
            margin-bottom: 7px;
        }

        .detail-banner p {
            color: #c4d1e2;
            font-size: 11px;
            margin: 0;
        }

        .detail-banner .detail-id {
            color: #ffb16e;
            font-weight: 800;
        }

        .form-section {
            background: #fbfcfe;
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 18px;
            margin-bottom: 18px;
        }

        .form-section h6 {
            font-size: 13px;
            font-weight: 800;
            color: var(--navy);
            margin-bottom: 5px;
        }

        .form-section .hint {
            font-size: 10px;
            color: var(--muted);
            margin-bottom: 15px;
        }

        .quote-row {
            display: grid;
            grid-template-columns: 145px minmax(200px, 1fr) 115px 45px;
            gap: 9px;
            align-items: end;
            padding: 12px;
            background: white;
            border: 1px solid var(--border);
            border-radius: 10px;
            margin-bottom: 9px;
        }

        .quote-row .remove-row {
            width: 40px;
            height: 40px;
            border: none;
            border-radius: 8px;
            color: #d94a4a;
            background: #fff0f0;
        }

        .quote-row .remove-row:hover {
            background: #ffe0e0;
        }

        .quote-total {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 15px;
            padding: 16px;
            border-radius: 10px;
            background: #fff5eb;
            margin-top: 15px;
        }

        .quote-total span {
            color: #8b5a2b;
            font-size: 12px;
            font-weight: 700;
        }

        .quote-total strong {
            color: #d9680c;
            font-size: 21px;
            font-weight: 800;
        }

        .quote-table {
            min-width: 650px;
        }

        .empty-state {
            padding: 45px 15px;
            text-align: center;
        }

        .empty-icon {
            width: 70px;
            height: 70px;
            display: flex;
            justify-content: center;
            align-items: center;
            margin: 0 auto 16px;
            border-radius: 50%;
            background: #f1f4f9;
            color: #9aa8b7;
            font-size: 28px;
        }

        .empty-state h5 {
            color: var(--navy);
            font-size: 15px;
            font-weight: 700;
        }

        .empty-state p {
            color: var(--muted);
            font-size: 11px;
        }

        .footer {
            display: flex;
            justify-content: space-between;
            gap: 10px;
            border-top: 1px solid #e1e7ef;
            margin-top: 25px;
            padding-top: 18px;
            color: #8994a5;
            font-size: 10px;
        }

        .footer strong { color: var(--orange); }

        @media(max-width: 1200px) {
            .stats-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
            .main-content { padding: 22px 20px; }
        }

        @media(max-width: 768px) {
            .sidebar {
                position: relative;
                width: 100%;
                height: auto;
                min-height: auto;
            }

            .brand { padding-bottom: 15px; }

            .main-content {
                margin-left: 0;
                padding: 20px 14px;
            }

            .top-header { flex-wrap: wrap; }
            .page-title { font-size: 21px; }
            .card-body-custom { padding: 15px; }
            .info-grid { grid-template-columns: 1fr; }
            .quote-row { grid-template-columns: 1fr 1fr; }
            .quote-row .remove-row { width: 100%; }
            .footer { flex-direction: column; text-align: center; }
        }

        @media(max-width: 420px) {
            .stats-grid { grid-template-columns: 1fr; }
            .user-box { width: 100%; }
        }
    </style>
    <link rel="icon" type="image/svg+xml" href="<%= request.getContextPath() %>/images/fastauto-wheel.svg">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/fastauto.css">
<%@ include file="/WEB-INF/includes/sidebar-head.jspf" %>
</head>

<body>

<%@ include file="/WEB-INF/includes/sidebar.jspf" %>

<main class="main-content fa-page-content">

    <div class="top-header">
        <div>
            <h3>Quản lý gara</h3>
            <p>Tiếp nhận xe, kiểm tra tình trạng và lập báo giá sửa chữa.</p>
        </div>

        <div class="user-box">
            <div class="user-avatar"><i class="fas fa-user"></i></div>
            <div class="user-info">
                <strong><%= esc(tenDangNhap) %></strong>
                <span>Đang đăng nhập</span>
            </div>
            <span class="role-badge">Nhân viên</span>
        </div>
    </div>

    <div class="page-heading">
        <div>
            <h2 class="page-title">
                <i class="fas fa-file-invoice me-2" style="color:var(--orange)"></i>
                Phiếu sửa chữa
            </h2>
            <p class="page-subtitle">
                Quản lý tiếp nhận xe, kiểm tra thực tế và báo giá sửa chữa.
            </p>
        </div>

        <a href="<%= ctx %>/datlich" class="btn-outline-custom">
            <i class="fas fa-calendar-check"></i> Quản lý lịch hẹn
        </a>
    </div>

    <% if (thongBao != null && !thongBao.trim().isEmpty()) { %>
        <div class="alert alert-success">
            <i class="fas fa-circle-check me-2"></i>
            <%= esc(thongBao) %>
        </div>
    <% } %>

    <% if (loi != null && !loi.trim().isEmpty()) { %>
        <div class="alert alert-danger">
            <i class="fas fa-triangle-exclamation me-2"></i>
            <%= esc(loi) %>
        </div>
    <% } %>

    <section class="stats-grid">
        <div class="stat-card">
            <div class="stat-icon stat-orange"><i class="fas fa-file-lines"></i></div>
            <div class="stat-info">
                <p>Tổng phiếu sửa chữa</p>
                <h3><%= tongPhieu %></h3>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon stat-yellow"><i class="fas fa-inbox"></i></div>
            <div class="stat-info">
                <p>Mới tiếp nhận</p>
                <h3><%= moiTiepNhan %></h3>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon stat-blue"><i class="fas fa-file-signature"></i></div>
            <div class="stat-info">
                <p>Chờ duyệt báo giá</p>
                <h3><%= choDuyetBaoGia %></h3>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon stat-green"><i class="fas fa-check-circle"></i></div>
            <div class="stat-info">
                <p>Hoàn thành / Đã giao xe</p>
                <h3><%= hoanThanh %></h3>
            </div>
        </div>
    </section>

    <% if (lichHen != null) { %>
        <section class="content-card">
            <div class="card-body-custom">
                <div class="section-heading">
                    <div>
                        <h5 class="section-title">
                            <i class="fas fa-clipboard-check me-2" style="color:var(--orange)"></i>
                            Lịch hẹn đã xác nhận
                        </h5>
                        <p class="section-subtitle">Kiểm tra thông tin trước khi tiếp nhận xe.</p>
                    </div>
                    <span class="total-badge">
                        Lịch hẹn #<%= esc(lichHen.get("maLichHen")) %>
                    </span>
                </div>

                <div class="info-grid">
                    <div class="info-item">
                        <span>Khách hàng</span>
                        <strong><%= esc(lichHen.get("hoTen")) %></strong>
                    </div>
                    <div class="info-item">
                        <span>Số điện thoại</span>
                        <strong><%= esc(lichHen.get("soDienThoai")) %></strong>
                    </div>
                    <div class="info-item">
                        <span>Xe ô tô</span>
                        <strong>
                            <%= esc(lichHen.get("hangXe")) %>
                            <%= esc(lichHen.get("dongXe")) %>
                            — <span class="license-plate"><%= esc(lichHen.get("bienSoXe")) %></span>
                        </strong>
                    </div>
                    <div class="info-item">
                        <span>Dịch vụ khách đã chọn</span>
                        <strong><%= esc(lichHen.get("tenDichVu")) %></strong>
                    </div>
                    <div class="info-item">
                        <span>Ngày hẹn</span>
                        <strong><%= formatDate(lichHen.get("ngayHen"), "dd/MM/yyyy") %></strong>
                    </div>
                    <div class="info-item">
                        <span>Giờ hẹn</span>
                        <strong><%= formatDate(lichHen.get("gioHen"), "HH:mm") %></strong>
                    </div>
                    <div class="info-item" style="grid-column:1/-1">
                        <span>Nội dung khách yêu cầu</span>
                        <strong><%= esc(lichHen.get("noiDung") == null ? "Không có nội dung bổ sung" : lichHen.get("noiDung")) %></strong>
                    </div>
                </div>

                <% if (maPhieuDaCo != null) { %>
                    <div class="alert alert-info mb-0">
                        Lịch hẹn này đã có phiếu sửa chữa
                        <strong>#<%= maPhieuDaCo %></strong>.
                        <a href="<%= ctx %>/nhanvien/phieusuachua?maPhieu=<%= maPhieuDaCo %>">
                            Xem phiếu sửa chữa
                        </a>
                    </div>
                <% } else { %>
                    <form method="post" action="<%= ctx %>/nhanvien/phieusuachua"
                          onsubmit="return confirm('Xác nhận tiếp nhận xe và tạo phiếu sửa chữa?');">

                        <input type="hidden" name="hanhDong" value="taoPhieu">
                        <input type="hidden" name="maLichHen" value="<%= esc(lichHen.get("maLichHen")) %>">

                        <!-- Ngày hẹn trả xe -->
                        <div class="form-section mt-3">
                            <h6>
                                <i class="fas fa-calendar-day me-2"
                                   style="color:var(--orange)"></i>
                                Thời gian dự kiến trả xe
                            </h6>

                            <p class="hint">
                                Nhân viên chọn ngày dự kiến hoàn tất sửa chữa và bàn giao xe cho khách hàng.
                            </p>

                            <div class="row">
                                <div class="col-md-6">
                                    <label class="form-label-custom">
                                        Ngày hẹn trả xe <span class="text-danger">*</span>
                                    </label>

                                    <input type="date"
                                           class="form-control"
                                           name="ngayHenTraXe"
                                           min="<%= java.time.LocalDate.now() %>"
                                           required>

                                    <small class="text-muted">
                                        Không được chọn ngày trong quá khứ.
                                    </small>
                                </div>
                            </div>
                        </div>

                        <button type="submit" class="btn-primary-custom">
                            <i class="fas fa-file-circle-plus"></i> Lập phiếu sửa chữa
                        </button>
                    </form>
                <% } %>
            </div>
        </section>
    <% } %>

    <% if (coPhieu) { %>

        <section class="content-card">
            <div class="card-body-custom">

                <div class="detail-banner">
                    <div class="d-flex justify-content-between align-items-start flex-wrap gap-3">
                        <div>
                            <h4>Hồ sơ sửa chữa <span class="detail-id">#<%= esc(phieu.get("maPhieuSC")) %></span></h4>
                            <p>Thông tin tiếp nhận và quá trình xử lý phương tiện.</p>
                        </div>
                        <span class="status-badge <%= statusClass(phieu.get("trangThai")) %>">
                            <%= esc(statusText(phieu.get("trangThai"))) %>
                        </span>
                    </div>
                </div>

                <div class="section-heading">
                    <div>
                        <h5 class="section-title">
                            <i class="fas fa-car me-2" style="color:var(--orange)"></i>
                            Thông tin phiếu sửa chữa
                        </h5>
                        <p class="section-subtitle">Thông tin khách hàng và phương tiện được tiếp nhận.</p>
                    </div>
                    <a href="<%= ctx %>/nhanvien/phieusuachua" class="btn-outline-custom">
                        <i class="fas fa-arrow-left"></i> Quay lại danh sách
                    </a>
                </div>

                <div class="info-grid">
                    <div class="info-item">
                        <span>Khách hàng</span>
                        <strong><%= esc(phieu.get("hoTen")) %></strong>
                    </div>
                    <div class="info-item">
                        <span>Số điện thoại</span>
                        <strong><%= esc(phieu.get("soDienThoai")) %></strong>
                    </div>
                    <div class="info-item">
                        <span>Phương tiện</span>
                        <strong><%= esc(phieu.get("hangXe")) %> <%= esc(phieu.get("dongXe")) %></strong>
                    </div>
                    <div class="info-item">
                        <span>Biển số xe</span>
                        <strong><span class="license-plate"><%= esc(phieu.get("bienSoXe")) %></span></strong>
                    </div>
                    <div class="info-item">
                        <span>Ngày tiếp nhận</span>
                        <strong><%= formatDate(phieu.get("ngayTiepNhan"), "dd/MM/yyyy HH:mm") %></strong>
                    </div>
                    <div class="info-item">
                        <span>Ngày hẹn trả xe</span>
                        <strong style="color:var(--orange)">
                            <%= phieu.get("ngayHenTraXe") == null
                                ? "Chưa xác định"
                                : formatDate(phieu.get("ngayHenTraXe"), "dd/MM/yyyy") %>
                        </strong>
                    </div>
                    <div class="info-item">
                        <span>Mã lịch hẹn</span>
                        <strong><%= phieu.get("maLichHen") == null ? "Không có" : "#" + esc(phieu.get("maLichHen")) %></strong>
                    </div>
                    <div class="info-item" style="grid-column:1/-1">
                        <span>Yêu cầu sửa chữa ban đầu của khách</span>
                        <strong><%= esc(phieu.get("yeuCauSuaChua")) %></strong>
                    </div>
                    <div class="info-item" style="grid-column:1/-1">
                        <span>Tình trạng xe đã ghi nhận</span>
                        <strong><%= esc(phieu.get("tinhTrangBanDau") == null ? "Chưa ghi nhận kết quả kiểm tra" : phieu.get("tinhTrangBanDau")) %></strong>
                    </div>
                </div>

                <% if (duocCapNhatTinhTrang) { %>
                    <div class="form-section">
                        <h6><i class="fas fa-clipboard-list me-2" style="color:var(--orange)"></i>Ghi nhận tình trạng xe sau kiểm tra</h6>
                        <p class="hint">Nhân viên ghi nhận các hư hỏng, dấu hiệu bất thường và kết quả kiểm tra thực tế.</p>

                        <form method="post" action="<%= ctx %>/nhanvien/phieusuachua">
                            <input type="hidden" name="hanhDong" value="capNhatTinhTrang">
                            <input type="hidden" name="maPhieuSC" value="<%= esc(phieu.get("maPhieuSC")) %>">

                            <div class="mb-3">
                                <label class="form-label-custom">Tình trạng thực tế của xe *</label>
                                <textarea class="form-control" name="tinhTrangBanDau"
                                          required maxlength="5000"
                                          placeholder="Ví dụ: Động cơ rung khi chạy không tải, dầu động cơ đã xuống cấp, hệ thống phanh phát ra tiếng kêu..."><%= esc(phieu.get("tinhTrangBanDau")) %></textarea>
                            </div>

                            <button type="submit" class="btn-primary-custom">
                                <i class="fas fa-save"></i> Lưu kết quả kiểm tra
                            </button>
                        </form>
                    </div>
                <% } %>


                <% if (duocXacNhanHoanThanh) { %>
                    <div class="form-section" style="border:1px solid #b7e4c7;background:#f2fff6;">
                        <h6><i class="fas fa-check-circle me-2" style="color:#198754"></i>Xác nhận hoàn thành sửa chữa</h6>
                        <p class="hint">Chỉ xác nhận khi kỹ thuật viên đã hoàn tất công việc theo báo giá được khách hàng đồng ý. Sau thao tác này, hệ thống sẽ tạo hóa đơn và thông báo khách hàng thanh toán.</p>
                        <form method="post" action="<%= ctx %>/nhanvien/phieusuachua"
                              onsubmit="return confirm('Xác nhận phiếu sửa chữa này đã hoàn thành? Hệ thống sẽ thông báo khách hàng thanh toán.');">
                            <input type="hidden" name="hanhDong" value="xacNhanHoanThanh">
                            <input type="hidden" name="maPhieuSC" value="<%= esc(phieu.get("maPhieuSC")) %>">
                            <button type="submit" class="btn-primary-custom">
                                <i class="fas fa-check"></i> Xác nhận hoàn thành
                            </button>
                        </form>
                    </div>
                <% } %>

                <% if (baoGia != null) { %>
                    <div class="form-section">
                        <div class="section-heading">
                            <div>
                                <h6><i class="fas fa-file-invoice-dollar me-2" style="color:var(--orange)"></i>Báo giá sửa chữa #<%= esc(baoGia.get("maBaoGia")) %></h6>
                                <p class="hint mb-0">
                                    Ngày lập: <%= formatDate(baoGia.get("ngayBaoGia"), "dd/MM/yyyy HH:mm") %>
                                    <% if (baoGia.get("ngayDuyet") != null) { %>
                                        · Ngày khách đồng ý: <%= formatDate(baoGia.get("ngayDuyet"), "dd/MM/yyyy HH:mm") %>
                                    <% } %>
                                </p>
                            </div>
                            <span class="status-badge <%= "Da dong y".equals(String.valueOf(baoGia.get("trangThai"))) ? "status-green" : "status-yellow" %>">
                                <%= "Da dong y".equals(String.valueOf(baoGia.get("trangThai"))) ? "Khách đã đồng ý" : "Chờ khách duyệt" %>
                            </span>
                        </div>

                        <div class="table-responsive">
                            <table class="table quote-table">
                                <thead>
                                    <tr>
                                        <th>STT</th>
                                        <th>Loại</th>
                                        <th>Tên hạng mục</th>
                                        <th>Đơn vị</th>
                                        <th>Số lượng</th>
                                        <th>Đơn giá</th>
                                        <th>Thành tiền</th>
                                    </tr>
                                </thead>
                                <tbody>
                                <% if (chiTietBaoGia.isEmpty()) { %>
                                    <tr><td colspan="7" class="text-center py-4">Chưa có chi tiết báo giá.</td></tr>
                                <% } else {
                                    int stt = 0;
                                    for (Map<String, Object> ct : chiTietBaoGia) {
                                        stt++;
                                        String loai = String.valueOf(ct.get("loaiHang"));
                                        String loaiHienThi = "Tien cong".equals(loai) ? "Tiền công" : "Phụ tùng";
                                %>
                                    <tr>
                                        <td><%= stt %></td>
                                        <td><%= esc(loaiHienThi) %></td>
                                        <td><strong><%= esc(ct.get("tenHang")) %></strong></td>
                                        <td><%= esc(ct.get("donViTinh")) %></td>
                                        <td><%= esc(ct.get("soLuong")) %></td>
                                        <td><%= formatMoney(ct.get("donGia")) %></td>
                                        <td><strong><%= formatMoney(ct.get("thanhTien")) %></strong></td>
                                    </tr>
                                <%  }
                                   } %>
                                </tbody>
                            </table>
                        </div>

                        <div class="quote-total">
                            <span>TỔNG GIÁ TRỊ BÁO GIÁ</span>
                            <strong><%= formatMoney(baoGia.get("tongTien")) %></strong>
                        </div>

                        <% if (baoGia.get("ghiChu") != null && !String.valueOf(baoGia.get("ghiChu")).trim().isEmpty()) { %>
                            <div class="info-item mt-3">
                                <span>Ghi chú báo giá</span>
                                <strong><%= esc(baoGia.get("ghiChu")) %></strong>
                            </div>
                        <% } %>
                    </div>
                <% } %>

                <% if (duocLapBaoGia) { %>
                    <div class="form-section">
                        <h6>
                            <i class="fas fa-file-signature me-2" style="color:var(--orange)"></i>
                            <%= baoGia == null ? "Lập báo giá sửa chữa" : "Cập nhật báo giá sửa chữa" %>
                        </h6>
                        <p class="hint">
                            Chọn công việc thực tế và phụ tùng cần sử dụng. Đơn giá được lấy từ danh mục hệ thống.
                            Việc lập báo giá không làm giảm số lượng tồn kho.
                        </p>

                        <form method="post" action="<%= ctx %>/nhanvien/phieusuachua"
                              id="quoteForm"
                              onsubmit="return validateQuoteForm();">

                            <input type="hidden" name="hanhDong" value="lapBaoGia">
                            <input type="hidden" name="maPhieuSC" value="<%= esc(phieu.get("maPhieuSC")) %>">

                            <div id="quoteRows"></div>

                            <button type="button" class="btn-outline-custom mt-2" onclick="addQuoteRow()">
                                <i class="fas fa-plus"></i> Thêm hạng mục
                            </button>

                            <div class="quote-total">
                                <span>TỔNG TIỀN DỰ KIẾN</span>
                                <strong id="totalPreview">0 ₫</strong>
                            </div>

                            <div class="mt-3">
                                <label class="form-label-custom">Ghi chú báo giá</label>
                                <textarea class="form-control" name="ghiChu" maxlength="2000"
                                          placeholder="Ghi chú thêm cho khách hàng..."><%= baoGia == null ? "" : esc(baoGia.get("ghiChu")) %></textarea>
                            </div>

                            <div class="d-flex flex-wrap gap-2 mt-3">
                                <button type="submit" class="btn-primary-custom">
                                    <i class="fas fa-save"></i>
                                    <%= baoGia == null ? "Lưu và gửi báo giá cho khách" : "Cập nhật báo giá" %>
                                </button>
                            </div>
                        </form>
                    </div>
                <% } else if (baoGiaDaDuyet) { %>
                    <div class="alert alert-success mb-0">
                        <i class="fas fa-lock me-2"></i>
                        Khách hàng đã đồng ý báo giá. Nhân viên không thể chỉnh sửa báo giá này.
                    </div>
                <% } else { %>
                    <div class="alert alert-info mb-0">
                        Phiếu hiện không ở trạng thái cho phép lập hoặc cập nhật báo giá.
                    </div>
                <% } %>

            </div>
        </section>

    <% } %>

    <section class="content-card">
        <div class="card-body-custom">
            <div class="section-heading">
                <div>
                    <h5 class="section-title">
                        <i class="fas fa-folder-open me-2" style="color:var(--orange)"></i>
                        Danh sách phiếu sửa chữa
                    </h5>
                    <p class="section-subtitle">Chọn một phiếu để xem hồ sơ, ghi nhận kiểm tra và lập báo giá.</p>
                </div>
                <span class="total-badge">Tổng cộng: <%= tongPhieu %> phiếu</span>
            </div>

            <% if (danhSach.isEmpty()) { %>
                <div class="empty-state">
                    <div class="empty-icon"><i class="fas fa-folder-open"></i></div>
                    <h5>Chưa có phiếu sửa chữa</h5>
                    <p>Phiếu sửa chữa sẽ xuất hiện sau khi nhân viên tiếp nhận lịch hẹn đã xác nhận.</p>
                    <a href="<%= ctx %>/datlich" class="btn-primary-custom mt-2">
                        <i class="fas fa-calendar-check"></i> Xem lịch hẹn
                    </a>
                </div>
            <% } else { %>
                <div class="table-responsive">
                    <table class="table">
                        <thead>
                            <tr>
                                <th>Mã phiếu</th>
                                <th>Khách hàng</th>
                                <th>Điện thoại</th>
                                <th>Xe ô tô</th>
                                <th>Ngày tiếp nhận</th>
                                <th>Ngày hẹn trả xe</th>
                                <th>Tình trạng sửa chữa</th>
                                <th>Thanh toán</th>
                                <th>Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% for (Map<String, Object> p : danhSach) { %>
                            <tr>
                                <td><strong>#<%= esc(p.get("maPhieuSC")) %></strong></td>
                                <td><span class="customer-name"><%= esc(p.get("hoTen")) %></span></td>
                                <td><%= esc(p.get("soDienThoai")) %></td>
                                <td>
                                    <%= esc(p.get("hangXe")) %> <%= esc(p.get("dongXe")) %><br>
                                    <span class="license-plate"><%= esc(p.get("bienSoXe")) %></span>
                                </td>
                                <td><%= formatDate(p.get("ngayTiepNhan"), "dd/MM/yyyy HH:mm") %></td>
                                <td>
                                    <% if (p.get("ngayHenTraXe") != null) { %>
                                        <strong style="color:var(--orange)">
                                            <%= formatDate(p.get("ngayHenTraXe"), "dd/MM/yyyy") %>
                                        </strong>
                                    <% } else { %>
                                        <span class="text-muted">Chưa xác định</span>
                                    <% } %>
                                </td>
                                <td>
                                    <span class="status-badge <%= statusClass(p.get("trangThai")) %>">
                                        <%= esc(statusText(p.get("trangThai"))) %>
                                    </span>
                                </td>
                                <td>
                                    <% String tt = String.valueOf(p.get("trangThaiThanhToan"));
                                       java.math.BigDecimal daThu = (java.math.BigDecimal)p.get("daThanhToan");
                                       java.math.BigDecimal tongHD = (java.math.BigDecimal)p.get("tongTienHoaDon");
                                       boolean daDu = tongHD != null && tongHD.compareTo(java.math.BigDecimal.ZERO)>0 && daThu != null && daThu.compareTo(tongHD)>=0;
                                       String nhanTT = daDu ? "Đã thanh toán" : (daThu != null && daThu.compareTo(java.math.BigDecimal.ZERO)>0 ? "Thanh toán một phần" : "Chưa thanh toán"); %>
                                    <span class="badge <%= daDu ? "bg-success" : (daThu != null && daThu.compareTo(java.math.BigDecimal.ZERO)>0 ? "bg-info text-dark" : "bg-warning text-dark") %>"><%= nhanTT %></span>
                                </td>
                                <td>
                                    <a class="btn-small"
                                       href="<%= ctx %>/nhanvien/phieusuachua?maPhieu=<%= esc(p.get("maPhieuSC")) %>">
                                        <i class="fas fa-eye"></i> Xem chi tiết
                                    </a>
                                    <% if (p.get("maHoaDon") != null && ((Number)p.get("maHoaDon")).intValue() > 0) { %>
                                    <a class="btn-small" style="margin-left:5px" href="<%= ctx %>/thanhtoan?maHoaDon=<%= esc(p.get("maHoaDon")) %>">Xem hóa đơn</a>
                                    <% } %>
                                </td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        </div>
    </section>

    <footer class="footer">
        <span>© 2026 <strong>FastAuto</strong>. Hệ thống quản lý gara ô tô.</span>
        <span>Phiếu sửa chữa · Khu vực nhân viên</span>
    </footer>

</main>

<% if (coPhieu && duocLapBaoGia) { %>
<script>
    const quoteRows = document.getElementById("quoteRows");

    const laborOptions = [
        <% for (Map<String, Object> cv : danhSachCongViec) { %>
        {
            id: "<%= esc(cv.get("maCongViec")) %>",
            name: "<%= esc(cv.get("tenCongViec")).replace("\\", "\\\\").replace("\"", "\\\"").replace("\r", " ").replace("\n", " ") %>",
            unit: "<%= esc(cv.get("donViTinh")) %>",
            price: "<%= cv.get("donGia") == null ? "0" : cv.get("donGia").toString() %>",
            type: "Tien cong"
        },
        <% } %>
    ];

    const partOptions = [
        <% for (Map<String, Object> pt : danhSachPhuTung) { %>
        {
            id: "<%= esc(pt.get("maPhuTung")) %>",
            name: "<%= esc(pt.get("tenPhuTung")).replace("\\", "\\\\").replace("\"", "\\\"").replace("\r", " ").replace("\n", " ") %>",
            unit: "<%= esc(pt.get("donViTinh")) %>",
            price: "<%= pt.get("donGia") == null ? "0" : pt.get("donGia").toString() %>",
            stock: "<%= pt.get("soLuongTon") == null ? "0" : pt.get("soLuongTon").toString() %>",
            type: "Phu tung"
        },
        <% } %>
    ];

    function formatVND(value) {
        return new Intl.NumberFormat("vi-VN", {
            maximumFractionDigits: 0
        }).format(value) + " ₫";
    }

    function addQuoteRow() {
        const row = document.createElement("div");
        row.className = "quote-row";

        row.innerHTML = `
            <div>
                <label class="form-label-custom">Loại hạng mục</label>
                <select class="form-select item-type" name="loaiHang" required>
                    <option value="Tien cong">Tiền công</option>
                    <option value="Phu tung">Phụ tùng</option>
                </select>
            </div>

            <div>
                <label class="form-label-custom">Hạng mục</label>
                <select class="form-select item-select" name="maHang" required>
                    <option value="">-- Chọn hạng mục --</option>
                </select>
                <small class="item-stock text-muted"></small>
            </div>

            <div>
                <label class="form-label-custom">Số lượng</label>
                <input type="number" class="form-control item-quantity"
                       name="soLuong" min="0.01" step="0.01"
                       value="1" required>
            </div>

            <button type="button" class="remove-row" title="Xóa hạng mục">
                <i class="fas fa-trash"></i>
            </button>
        `;

        quoteRows.appendChild(row);

        const typeSelect = row.querySelector(".item-type");
        const itemSelect = row.querySelector(".item-select");
        const quantity = row.querySelector(".item-quantity");
        const removeButton = row.querySelector(".remove-row");

        function loadOptions() {
            const type = typeSelect.value;
            const source = type === "Tien cong" ? laborOptions : partOptions;

            itemSelect.innerHTML = '<option value="">-- Chọn hạng mục --</option>';

            source.forEach(item => {
                const option = document.createElement("option");
                option.value = item.id;
                option.textContent = item.name + " — " + formatVND(Number(item.price));
                option.dataset.price = item.price;
                option.dataset.stock = item.stock || "";
                itemSelect.appendChild(option);
            });

            row.querySelector(".item-stock").textContent = "";
            updateTotal();
        }

        typeSelect.addEventListener("change", loadOptions);
        itemSelect.addEventListener("change", function() {
            const option = itemSelect.options[itemSelect.selectedIndex];
            const stock = option ? option.dataset.stock : "";

            if (typeSelect.value === "Phu tung" && stock !== "") {
                row.querySelector(".item-stock").textContent =
                    "Tồn kho hiện tại: " + stock +
                    " (chỉ tham khảo, chưa trừ kho khi báo giá)";
            } else {
                row.querySelector(".item-stock").textContent = "";
            }

            updateTotal();
        });

        quantity.addEventListener("input", updateTotal);

        removeButton.addEventListener("click", function() {
            row.remove();
            updateTotal();
        });

        loadOptions();
    }

    function updateTotal() {
        let total = 0;

        document.querySelectorAll(".quote-row").forEach(row => {
            const select = row.querySelector(".item-select");
            const quantity = row.querySelector(".item-quantity");

            if (!select || !quantity) return;

            const option = select.options[select.selectedIndex];
            const price = option && option.dataset.price
                ? Number(option.dataset.price) : 0;

            const qty = Number(quantity.value);
            if (Number.isFinite(qty) && qty > 0) {
                total += price * qty;
            }
        });

        document.getElementById("totalPreview").textContent = formatVND(total);
    }

    function validateQuoteForm() {
        const rows = document.querySelectorAll(".quote-row");

        if (rows.length === 0) {
            alert("Vui lòng thêm ít nhất một công việc hoặc phụ tùng.");
            return false;
        }

        for (const row of rows) {
            const item = row.querySelector(".item-select").value;
            const quantity = Number(row.querySelector(".item-quantity").value);

            if (!item) {
                alert("Vui lòng chọn đầy đủ hạng mục báo giá.");
                return false;
            }

            if (!Number.isFinite(quantity) || quantity <= 0) {
                alert("Số lượng phải lớn hơn 0.");
                return false;
            }
        }

        return confirm("Xác nhận lưu báo giá sửa chữa này?");
    }

    addQuoteRow();
</script>
<% } %>


<a class="gp-home-float" href="<%= request.getContextPath() %>/index.jsp" title="Quay lại trang chủ">
    <span aria-hidden="true">⌂</span><span>Quay lại trang chủ</span>
</a>
<style>
.gp-home-float{position:fixed;right:22px;bottom:20px;z-index:1200;display:inline-flex;align-items:center;gap:9px;
padding:12px 17px;border-radius:12px;background:#101d32;color:#fff;text-decoration:none;
font:600 12px 'Be Vietnam Pro',sans-serif;box-shadow:0 5px 18px rgba(16,29,50,.2);transition:.2s}
.gp-home-float:hover{background:#f58220;color:#fff;transform:translateY(-2px)}
@media(max-width:600px){.gp-home-float{right:12px;bottom:12px;padding:11px 13px}.gp-home-float span{display:none}}
</style>

</body>
</html>

