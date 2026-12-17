
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List,java.util.Map,java.math.BigDecimal,java.text.NumberFormat,java.util.Locale" %>

<%!
    // Mã hóa dữ liệu trước khi hiển thị HTML.
    private String esc(Object value) {
        if (value == null) return "";

        return String.valueOf(value)
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    // Chuyển về số nguyên an toàn.
    private int laySo(Object value) {
        if (value == null) return 0;

        if (value instanceof Number) {
            return ((Number) value).intValue();
        }

        try {
            return Integer.parseInt(String.valueOf(value));
        } catch (Exception e) {
            return 0;
        }
    }

    // Chuyển về BigDecimal an toàn.
    private BigDecimal layTien(Object value) {
        if (value == null) return BigDecimal.ZERO;

        if (value instanceof BigDecimal) {
            return (BigDecimal) value;
        }

        try {
            return new BigDecimal(String.valueOf(value));
        } catch (Exception e) {
            return BigDecimal.ZERO;
        }
    }
%>

<%
    String ctx = request.getContextPath();

    Boolean adminAttr = (Boolean) request.getAttribute("laAdmin");
    boolean laAdmin = adminAttr != null && adminAttr;

    // Danh sách phụ tùng hiện tại.
    List<Map<String, Object>> danhSach =
        (List<Map<String, Object>>) request.getAttribute("danhSachPhuTung");

    if (danhSach == null) {
        danhSach = new java.util.ArrayList<>();
    }

    // Thống kê kho.
    int tongSo = laySo(request.getAttribute("tongSo"));
    int conHang = laySo(request.getAttribute("conHang"));
    int sapHet = laySo(request.getAttribute("sapHet"));
    int hetHang = laySo(request.getAttribute("hetHang"));

    String tuKhoa = request.getAttribute("tuKhoa") == null
        ? ""
        : String.valueOf(request.getAttribute("tuKhoa"));

    String thongBaoThanhCong = request.getParameter("thanhCong");
    String thongBaoLoi = request.getParameter("loi");

    String duongDan = ctx + (laAdmin
        ? "/admin/kho-phutung"
        : "/nhanvien/kho-phutung");

    NumberFormat tienTe =
        NumberFormat.getNumberInstance(new Locale("vi", "VN"));

    tienTe.setGroupingUsed(true);
    tienTe.setMinimumFractionDigits(0);
    tienTe.setMaximumFractionDigits(0);

    // =====================================
    // DỮ LIỆU XEM TRƯỚC EXCEL
    // =====================================

    boolean xemTruocExcel =
        Boolean.TRUE.equals(request.getAttribute("xemTruocExcel"));

    List<Map<String, Object>> danhSachXemTruocExcel =
        (List<Map<String, Object>>) request.getAttribute(
            "danhSachXemTruocExcel"
        );

    if (danhSachXemTruocExcel == null) {
        danhSachXemTruocExcel = new java.util.ArrayList<>();
    }

    String tokenExcel = request.getAttribute("tokenExcel") == null
        ? ""
        : String.valueOf(request.getAttribute("tokenExcel"));

    int soDongHopLeExcel =
        laySo(request.getAttribute("soDongHopLeExcel"));

    int soDongLoiExcel =
        laySo(request.getAttribute("soDongLoiExcel"));
%>

<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Kho phụ tùng - FastAuto</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link rel="stylesheet"
          href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700;800&display=swap"
          rel="stylesheet">

    <style>
        :root {
            --navy: #101d32;
            --orange: #f58220;
            --orange-dark: #df6d0c;
            --background: #f3f6fb;
            --text: #172b4d;
            --muted: #7b8798;
        }

        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: 'Be Vietnam Pro', sans-serif;
            background: var(--background);
            color: var(--text);
        }

        /* SIDEBAR */

        .sidebar {
            position: fixed;
            top: 0;
            left: 0;
            width: 245px;
            height: 100vh;
            background: var(--navy);
            color: white;
            padding: 25px 15px;
            z-index: 1000;
        }

        .brand {
            text-align: center;
            padding: 8px 0 28px;
            font-size: 21px;
            font-weight: 800;
            letter-spacing: .5px;
        }

        .brand i {
            color: var(--orange);
            margin-right: 7px;
        }

        .sidebar-label {
            color: #8492a8;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: 1.4px;
            padding: 12px 13px;
        }

        .menu-link {
            display: flex;
            align-items: center;
            gap: 12px;
            color: #c6d0df;
            padding: 13px 14px;
            margin: 5px 0;
            border-radius: 10px;
            font-size: 13px;
            text-decoration: none;
            transition: .2s;
        }

        .menu-link:hover {
            color: white;
            background: rgba(255,255,255,.08);
        }

        .menu-link.active {
            color: white;
            font-weight: 600;
            background: linear-gradient(135deg, var(--orange), var(--orange-dark));
            box-shadow: 0 5px 15px rgba(245,130,32,.25);
        }

        .menu-link i {
            width: 19px;
            text-align: center;
        }

        .sidebar-bottom {
            position: absolute;
            bottom: 22px;
            left: 15px;
            right: 15px;
        }

        /* MAIN */

        .main-content {
            margin-left: 245px;
            padding: 30px 34px;
            min-height: 100vh;
        }

        .topbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 28px;
        }

        .page-title {
            font-size: 25px;
            font-weight: 800;
            margin: 0;
        }

        .page-subtitle {
            color: var(--muted);
            font-size: 12px;
            margin-top: 7px;
        }

        .role-label {
            background: #fff2e6;
            color: #d96c12;
            padding: 9px 15px;
            border-radius: 30px;
            font-size: 12px;
            font-weight: 700;
        }

        /* STATISTICS */

        .stat-card {
            background: white;
            border-radius: 15px;
            padding: 21px;
            height: 100%;
            box-shadow: 0 4px 18px rgba(16,29,50,.045);
            border: 1px solid #edf0f5;
        }

        .stat-top {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .stat-name {
            color: var(--muted);
            font-size: 12px;
            font-weight: 600;
        }

        .stat-icon {
            width: 42px;
            height: 42px;
            border-radius: 12px;
            display: grid;
            place-items: center;
            font-size: 17px;
        }

        .stat-number {
            font-size: 27px;
            font-weight: 800;
            margin-top: 13px;
        }

        .stat-note {
            color: var(--muted);
            font-size: 11px;
            margin-top: 3px;
        }

        /* PANEL */

        .panel {
            background: white;
            border-radius: 16px;
            padding: 23px;
            margin-top: 25px;
            box-shadow: 0 4px 18px rgba(16,29,50,.045);
            border: 1px solid #edf0f5;
        }

        .panel-title {
            font-size: 16px;
            font-weight: 800;
            margin-bottom: 4px;
        }

        .panel-desc {
            color: var(--muted);
            font-size: 11px;
        }

        /* SEARCH */

        .search-box {
            max-width: 350px;
            position: relative;
        }

        .search-box input {
            border: 1px solid #e3e8f0;
            border-radius: 9px;
            padding: 11px 14px 11px 38px;
            font-size: 12px;
        }

        .search-box i {
            position: absolute;
            left: 13px;
            top: 13px;
            color: #8995a7;
        }

        /* BUTTON */

        .btn-orange {
            background: var(--orange);
            color: white;
            border: none;
            border-radius: 9px;
            padding: 11px 16px;
            font-size: 12px;
            font-weight: 700;
        }

        .btn-orange:hover {
            background: var(--orange-dark);
            color: white;
        }

        .btn-orange:disabled {
            opacity: .5;
            cursor: not-allowed;
        }

        /* TABLE */

        .table {
            margin-top: 20px;
            vertical-align: middle;
        }

        .table thead th {
            background: #f6f8fb;
            color: #7b8798;
            font-size: 10px;
            text-transform: uppercase;
            letter-spacing: .5px;
            padding: 14px 12px;
            border: none;
            white-space: nowrap;
        }

        .table tbody td {
            padding: 15px 12px;
            font-size: 12px;
            border-color: #f0f2f6;
        }

        .part-name {
            font-weight: 700;
            color: var(--text);
        }

        .part-code {
            color: var(--muted);
            font-size: 10px;
            margin-top: 4px;
        }

        /* STOCK */

        .stock-badge {
            display: inline-block;
            padding: 6px 10px;
            border-radius: 30px;
            font-size: 10px;
            font-weight: 700;
        }

        .stock-good {
            background: #e7f8ef;
            color: #16834c;
        }

        .stock-low {
            background: #fff4df;
            color: #bd7900;
        }

        .stock-out {
            background: #ffe9e9;
            color: #d33b3b;
        }

        .action-btn {
            border: 1px solid #e5e9f0;
            background: white;
            border-radius: 7px;
            padding: 7px 9px;
            color: #52627a;
            font-size: 11px;
        }

        .action-btn:hover {
            color: var(--orange-dark);
            border-color: var(--orange);
        }

        /* EXCEL */

        .excel-panel {
            border-left: 4px solid #198754;
        }

        .excel-summary {
            padding: 17px;
            border-radius: 12px;
            height: 100%;
        }

        .excel-summary.success {
            background: #e7f8ef;
        }

        .excel-summary.danger {
            background: #fff0f0;
        }

        .excel-number {
            font-size: 26px;
            font-weight: 800;
            margin-top: 5px;
        }

        .excel-table {
            min-width: 850px;
        }

        .excel-table td {
            vertical-align: middle;
        }

        .excel-reason {
            color: #d33b3b;
            font-size: 11px;
            min-width: 180px;
        }

        /* MODAL */

        .modal-content {
            border: none;
            border-radius: 16px;
        }

        .modal-header {
            border-bottom: 1px solid #edf0f5;
        }

        .modal-title {
            font-weight: 800;
            font-size: 16px;
        }

        .form-label {
            font-size: 12px;
            font-weight: 700;
        }

        .form-control {
            font-size: 13px;
            padding: 11px;
            border-radius: 9px;
        }

        .empty-state {
            text-align: center;
            padding: 45px 10px;
            color: var(--muted);
        }

        .empty-state i {
            font-size: 35px;
            margin-bottom: 15px;
            color: #bdc7d5;
        }

        @media (max-width: 900px) {
    .main-content {
        padding: 22px 15px;
    }
}

@media (max-width: 768px) {
    .main-content {
        width: 100%;
        margin-left: 0;
    }
}
@media (max-width: 600px) {
            .topbar {
                align-items: flex-start;
                gap: 12px;
                flex-direction: column;
            }

            .panel {
                padding: 15px;
            }
        }
    </style>
    <link rel="icon" type="image/svg+xml" href="<%= request.getContextPath() %>/images/fastauto-wheel.svg">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/fastauto.css">
<%@ include file="/WEB-INF/includes/sidebar-head.jspf" %>
</head>

<body>

<!-- =====================================
     SIDEBAR
===================================== -->

<%@ include file="/WEB-INF/includes/sidebar.jspf" %>

<!-- =====================================
     MAIN CONTENT
===================================== -->

<main class="main-content">

    <div class="topbar">

        <div>
            <h1 class="page-title">Kho phụ tùng</h1>

            <div class="page-subtitle">
                Quản lý và theo dõi tình trạng phụ tùng trong gara
            </div>
        </div>

        <div class="role-label">
            <i class="fas fa-user-shield me-1"></i>
            <%= laAdmin ? "Quản trị viên" : "Nhân viên" %>
        </div>

    </div>

    <!-- THÔNG BÁO -->

    <% if (thongBaoThanhCong != null
            && !thongBaoThanhCong.trim().isEmpty()) { %>

        <div class="alert alert-success alert-dismissible fade show"
             role="alert">

            <i class="fas fa-circle-check me-2"></i>
            <%= esc(thongBaoThanhCong) %>

            <button type="button"
                    class="btn-close"
                    data-bs-dismiss="alert"
                    aria-label="Đóng"></button>
        </div>

    <% } %>

    <% if (thongBaoLoi != null
            && !thongBaoLoi.trim().isEmpty()) { %>

        <div class="alert alert-danger alert-dismissible fade show"
             role="alert">

            <i class="fas fa-circle-exclamation me-2"></i>
            <%= esc(thongBaoLoi) %>

            <button type="button"
                    class="btn-close"
                    data-bs-dismiss="alert"
                    aria-label="Đóng"></button>
        </div>

    <% } %>

    <!-- =====================================
         NHẬP EXCEL
    ====================================== -->

    <% if (laAdmin) { %>

        <section class="panel excel-panel" style="margin-top:0">

            <div class="d-flex justify-content-between align-items-center flex-wrap gap-3">

                <div>
                    <div class="panel-title">
                        <i class="fas fa-file-excel text-success me-2"></i>
                        Nhập phụ tùng từ Excel
                    </div>

                    <div class="panel-desc">
                        Tải danh sách phụ tùng từ Excel vào hệ thống.
                    </div>
                </div>

                <a href="<%= duongDan %>?taiMauExcel=1"
                   class="btn btn-outline-success"
                   style="font-size:12px;border-radius:9px;padding:10px 14px">

                    <i class="fas fa-download me-1"></i>
                    Tải file Excel mẫu
                </a>

            </div>

            <form action="<%= duongDan %>"
                  method="post"
                  enctype="multipart/form-data"
                  class="mt-4">

                <input type="hidden"
                       name="hanhDong"
                       value="xemTruocExcel">

                <div class="row g-3 align-items-end">

                    <div class="col-lg-8">

                        <label class="form-label">
                            Chọn tệp dữ liệu
                        </label>

                        <input type="file"
                               name="fileExcel"
                               class="form-control"
                               accept=".xlsx"
                               required>



                    </div>

                    <div class="col-lg-4">

                        <button type="submit"
                                class="btn-orange w-100">

                            <i class="fas fa-eye me-1"></i>
                            Xem trước dữ liệu
                        </button>

                    </div>

                </div>

            </form>

        </section>

        <!-- =====================================
             XEM TRƯỚC EXCEL
        ====================================== -->

        <% if (xemTruocExcel) { %>

            <section class="panel">

                <div class="d-flex justify-content-between align-items-center flex-wrap gap-3">

                    <div>
                        <div class="panel-title">
                            <i class="fas fa-clipboard-check me-2"
                               style="color:var(--orange)"></i>
                            Kiểm tra dữ liệu Excel
                        </div>

                        <div class="panel-desc">
                            Kiểm tra thông tin trước khi xác nhận nhập kho.
                        </div>
                    </div>

                    <span class="badge bg-light text-dark p-2">
                        <%= danhSachXemTruocExcel.size() %> dòng dữ liệu
                    </span>

                </div>

                <!-- THỐNG KÊ EXCEL -->

                <div class="row g-3 mt-2 mb-3">

                    <div class="col-md-6">

                        <div class="excel-summary success">

                            <div class="small text-success fw-semibold">
                                DÒNG HỢP LỆ
                            </div>

                            <div class="excel-number text-success">
                                <%= soDongHopLeExcel %>
                            </div>

                            <div class="small text-muted">
                                Có thể nhập vào kho
                            </div>

                        </div>

                    </div>

                    <div class="col-md-6">

                        <div class="excel-summary danger">

                            <div class="small text-danger fw-semibold">
                                DÒNG BỊ BỎ QUA
                            </div>

                            <div class="excel-number text-danger">
                                <%= soDongLoiExcel %>
                            </div>

                            <div class="small text-muted">
                                Không được nhập vào kho
                            </div>

                        </div>

                    </div>

                </div>

                <div class="alert alert-info small">

                    <i class="fas fa-circle-info me-2"></i>

                    Hệ thống chỉ nhập các dòng hợp lệ.
                    Những dòng trùng tên hoặc sai dữ liệu sẽ được bỏ qua.

                </div>

                <!-- BẢNG DỮ LIỆU EXCEL -->

                <div class="table-responsive">

                    <table class="table table-hover excel-table">

                        <thead>
                            <tr>
                                <th>Dòng Excel</th>
                                <th>Tên phụ tùng</th>
                                <th>Đơn vị</th>
                                <th>Đơn giá</th>
                                <th>Số lượng</th>
                                <th>Trạng thái</th>
                                <th>Lý do</th>
                            </tr>
                        </thead>

                        <tbody>

                            <% if (danhSachXemTruocExcel.isEmpty()) { %>

                                <tr>
                                    <td colspan="7" class="text-center text-muted">
                                        Không có dữ liệu xem trước.
                                    </td>
                                </tr>

                            <% } else { %>

                                <% for (Map<String, Object> dong
                                        : danhSachXemTruocExcel) {

                                    int soDong = laySo(dong.get("soDong"));

                                    String tenExcel =
                                        dong.get("tenPhuTung") == null
                                        ? ""
                                        : String.valueOf(dong.get("tenPhuTung"));

                                    String donViExcel =
                                        dong.get("donViTinh") == null
                                        ? ""
                                        : String.valueOf(dong.get("donViTinh"));

                                    BigDecimal giaExcel =
                                        layTien(dong.get("donGia"));

                                    int soLuongExcel =
                                        laySo(dong.get("soLuongTon"));

                                    String trangThaiExcel =
                                        dong.get("trangThai") == null
                                        ? "Bỏ qua"
                                        : String.valueOf(dong.get("trangThai"));

                                    String lyDoExcel =
                                        dong.get("lyDo") == null
                                        ? ""
                                        : String.valueOf(dong.get("lyDo"));

                                    boolean hopLe =
                                        "Hợp lệ".equals(trangThaiExcel);
                                %>

                                    <tr>

                                        <td class="fw-bold">
                                            <%= soDong %>
                                        </td>

                                        <td>
                                            <%= esc(tenExcel) %>
                                        </td>

                                        <td>
                                            <%= esc(donViExcel) %>
                                        </td>

                                        <td>
                                            <%= tenExcel.isEmpty()
                                                ? "—"
                                                : tienTe.format(giaExcel) + " đ" %>
                                        </td>

                                        <td>
                                            <%= tenExcel.isEmpty()
                                                ? "—"
                                                : soLuongExcel %>
                                        </td>

                                        <td>

                                            <% if (hopLe) { %>

                                                <span class="badge bg-success">
                                                    <i class="fas fa-check me-1"></i>
                                                    Hợp lệ
                                                </span>

                                            <% } else { %>

                                                <span class="badge bg-danger">
                                                    <i class="fas fa-xmark me-1"></i>
                                                    Bỏ qua
                                                </span>

                                            <% } %>

                                        </td>

                                        <td>

                                            <% if (!hopLe) { %>

                                                <div class="excel-reason">
                                                    <%= esc(lyDoExcel) %>
                                                </div>

                                            <% } else { %>

                                                <span class="small text-success">
                                                    Sẵn sàng nhập kho
                                                </span>

                                            <% } %>

                                        </td>

                                    </tr>

                                <% } %>

                            <% } %>

                        </tbody>

                    </table>

                </div>

                <!-- NÚT XÁC NHẬN -->

                <div class="d-flex justify-content-end gap-2 flex-wrap mt-3">

                    <form action="<%= duongDan %>"
                          method="post">

                        <input type="hidden"
                               name="hanhDong"
                               value="huyExcel">

                        <button type="submit"
                                class="btn btn-light"
                                style="font-size:12px;border-radius:9px;padding:11px 16px">

                            <i class="fas fa-xmark me-1"></i>
                            Hủy nhập Excel
                        </button>

                    </form>

                    <form action="<%= duongDan %>"
                          method="post"
                          onsubmit="return confirm('Bạn có chắc chắn muốn nhập các phụ tùng hợp lệ vào kho không?');">

                        <input type="hidden"
                               name="hanhDong"
                               value="xacNhanExcel">

                        <input type="hidden"
                               name="tokenExcel"
                               value="<%= esc(tokenExcel) %>">

                        <button type="submit"
                                class="btn-orange"
                                <%= soDongHopLeExcel <= 0 ? "disabled" : "" %>>

                            <i class="fas fa-file-import me-1"></i>

                            Xác nhận nhập
                            <%= soDongHopLeExcel %> phụ tùng

                        </button>

                    </form>

                </div>

            </section>

        <% } %>

    <% } %>

    <!-- =====================================
         THỐNG KÊ KHO
    ====================================== -->

    <div class="row g-3">

        <div class="col-xl-3 col-md-6">

            <div class="stat-card">

                <div class="stat-top">

                    <span class="stat-name">
                        Tổng phụ tùng
                    </span>

                    <span class="stat-icon"
                          style="background:#eaf1ff;color:#3973d6">

                        <i class="fas fa-boxes-stacked"></i>

                    </span>

                </div>

                <div class="stat-number">
                    <%= tongSo %>
                </div>

                <div class="stat-note">
                    Mặt hàng trong danh mục
                </div>

            </div>

        </div>

        <div class="col-xl-3 col-md-6">

            <div class="stat-card">

                <div class="stat-top">

                    <span class="stat-name">
                        Còn hàng
                    </span>

                    <span class="stat-icon"
                          style="background:#e7f8ef;color:#16834c">

                        <i class="fas fa-circle-check"></i>

                    </span>

                </div>

                <div class="stat-number">
                    <%= conHang %>
                </div>

                <div class="stat-note">
                    Số lượng tồn trên 5
                </div>

            </div>

        </div>

        <div class="col-xl-3 col-md-6">

            <div class="stat-card">

                <div class="stat-top">

                    <span class="stat-name">
                        Sắp hết hàng
                    </span>

                    <span class="stat-icon"
                          style="background:#fff4df;color:#bd7900">

                        <i class="fas fa-triangle-exclamation"></i>

                    </span>

                </div>

                <div class="stat-number">
                    <%= sapHet %>
                </div>

                <div class="stat-note">
                    Tồn kho từ 1 đến 5
                </div>

            </div>

        </div>

        <div class="col-xl-3 col-md-6">

            <div class="stat-card">

                <div class="stat-top">

                    <span class="stat-name">
                        Hết hàng
                    </span>

                    <span class="stat-icon"
                          style="background:#ffe9e9;color:#d33b3b">

                        <i class="fas fa-circle-xmark"></i>

                    </span>

                </div>

                <div class="stat-number">
                    <%= hetHang %>
                </div>

                <div class="stat-note">
                    Số lượng tồn bằng 0
                </div>

            </div>

        </div>

    </div>

    <!-- =====================================
         DANH SÁCH PHỤ TÙNG
    ====================================== -->

    <section class="panel">

        <div class="d-flex justify-content-between align-items-center flex-wrap gap-3">

            <div>

                <div class="panel-title">
                    Danh sách phụ tùng
                </div>

                <div class="panel-desc">
                    Tra cứu thông tin và số lượng tồn kho hiện tại
                </div>

            </div>

            <% if (laAdmin) { %>

                <button type="button"
                        class="btn-orange"
                        data-bs-toggle="modal"
                        data-bs-target="#modalThem">

                    <i class="fas fa-plus me-1"></i>
                    Thêm phụ tùng

                </button>

            <% } %>

        </div>

        <!-- TÌM KIẾM -->

        <form action="<%= duongDan %>"
              method="get"
              class="mt-4">

            <div class="d-flex gap-2 flex-wrap">

                <div class="search-box flex-grow-1">

                    <i class="fas fa-search"></i>

                    <input type="text"
                           name="tuKhoa"
                           class="form-control"
                           value="<%= esc(tuKhoa) %>"
                           placeholder="Tìm theo mã hoặc tên phụ tùng...">

                </div>

                <button type="submit"
                        class="btn-orange">

                    <i class="fas fa-search me-1"></i>
                    Tìm kiếm

                </button>

                <a href="<%= duongDan %>"
                   class="btn btn-light"
                   style="font-size:12px;border-radius:9px;padding:11px 15px">

                    Làm mới

                </a>

            </div>

        </form>

        <!-- BẢNG KHO -->

        <div class="table-responsive">

            <table class="table">

                <thead>

                    <tr>

                        <th>Mã phụ tùng</th>
                        <th>Tên phụ tùng</th>
                        <th>Đơn vị</th>
                        <th>Đơn giá</th>
                        <th>Tồn kho</th>
                        <th>Trạng thái</th>

                        <% if (laAdmin) { %>
                            <th class="text-center">Thao tác</th>
                        <% } %>

                    </tr>

                </thead>

                <tbody>

                    <% if (danhSach.isEmpty()) { %>

                        <tr>

                            <td colspan="<%= laAdmin ? 7 : 6 %>">

                                <div class="empty-state">

                                    <i class="fas fa-box-open d-block"></i>

                                    <div class="fw-bold">
                                        Không tìm thấy phụ tùng
                                    </div>

                                    <div class="small mt-2">
                                        Thử tìm kiếm bằng từ khóa khác.
                                    </div>

                                </div>

                            </td>

                        </tr>

                    <% } else { %>

                        <% for (Map<String, Object> item : danhSach) {

                            int ma = laySo(item.get("maPhuTung"));

                            String ten = item.get("tenPhuTung") == null
                                ? ""
                                : String.valueOf(item.get("tenPhuTung"));

                            String donVi = item.get("donViTinh") == null
                                ? ""
                                : String.valueOf(item.get("donViTinh"));

                            BigDecimal donGia =
                                layTien(item.get("donGia"));

                            int ton = laySo(item.get("soLuongTon"));

                            String trangThai =
                                item.get("trangThaiKho") == null
                                ? ""
                                : String.valueOf(item.get("trangThaiKho"));

                            String badgeClass = ton == 0
                                ? "stock-out"
                                : ton <= 5 ? "stock-low" : "stock-good";
                        %>

                            <tr>

                                <td>
                                    <span class="fw-bold">
                                        #PT<%= ma %>
                                    </span>
                                </td>

                                <td>

                                    <div class="part-name">
                                        <%= esc(ten) %>
                                    </div>

                                    <div class="part-code">
                                        Phụ tùng gara
                                    </div>

                                </td>

                                <td>
                                    <%= esc(donVi) %>
                                </td>

                                <td class="fw-bold">
                                    <%= tienTe.format(donGia) %> đ
                                </td>

                                <td>
                                    <span class="fw-bold">
                                        <%= ton %>
                                    </span>
                                </td>

                                <td>

                                    <span class="stock-badge <%= badgeClass %>">
                                        <%= esc(trangThai) %>
                                    </span>

                                </td>

                                <% if (laAdmin) { %>

                                    <td class="text-center">

                                        <!-- SỬA -->

                                        <button type="button"
                                                class="action-btn"
                                                title="Sửa thông tin"
                                                data-bs-toggle="modal"
                                                data-bs-target="#modalSua"
                                                data-ma="<%= ma %>"
                                                data-ten="<%= esc(ten) %>"
                                                data-donvi="<%= esc(donVi) %>"
                                                data-dongia="<%= donGia.toPlainString() %>">

                                            <i class="fas fa-pen"></i>

                                        </button>

                                        <!-- NHẬP KHO -->

                                        <button type="button"
                                                class="action-btn"
                                                title="Nhập thêm hàng"
                                                data-bs-toggle="modal"
                                                data-bs-target="#modalNhap"
                                                data-ma="<%= ma %>"
                                                data-ten="<%= esc(ten) %>"
                                                data-ton="<%= ton %>">

                                            <i class="fas fa-boxes-packing"></i>

                                        </button>

                                        <!-- ĐIỀU CHỈNH -->

                                        <button type="button"
                                                class="action-btn"
                                                title="Điều chỉnh tồn kho"
                                                data-bs-toggle="modal"
                                                data-bs-target="#modalDieuChinh"
                                                data-ma="<%= ma %>"
                                                data-ten="<%= esc(ten) %>"
                                                data-ton="<%= ton %>">

                                            <i class="fas fa-sliders"></i>

                                        </button>

                                    </td>

                                <% } %>

                            </tr>

                        <% } %>

                    <% } %>

                </tbody>

            </table>

        </div>

    </section>

</main>

<!-- =====================================
     CÁC MODAL ADMIN
===================================== -->

<% if (laAdmin) { %>

    <!-- MODAL THÊM -->

    <div class="modal fade"
         id="modalThem"
         tabindex="-1"
         aria-hidden="true">

        <div class="modal-dialog modal-dialog-centered">

            <form action="<%= duongDan %>"
                  method="post"
                  class="modal-content">

                <div class="modal-header">

                    <h5 class="modal-title">
                        <i class="fas fa-plus-circle me-2"
                           style="color:var(--orange)"></i>
                        Thêm phụ tùng mới
                    </h5>

                    <button type="button"
                            class="btn-close"
                            data-bs-dismiss="modal"></button>

                </div>

                <div class="modal-body">

                    <input type="hidden"
                           name="hanhDong"
                           value="them">

                    <div class="mb-3">

                        <label class="form-label">
                            Tên phụ tùng *
                        </label>

                        <input type="text"
                               name="tenPhuTung"
                               class="form-control"
                               maxlength="150"
                               required>

                    </div>

                    <div class="mb-3">

                        <label class="form-label">
                            Đơn vị tính *
                        </label>

                        <input type="text"
                               name="donViTinh"
                               class="form-control"
                               maxlength="30"
                               placeholder="Cái, bộ, chai..."
                               required>

                    </div>

                    <div class="mb-3">

                        <label class="form-label">
                            Đơn giá (VNĐ) *
                        </label>

                        <input type="number"
                               name="donGia"
                               class="form-control"
                               min="0"
                               step="0.01"
                               required>

                    </div>

                    <div class="mb-3">

                        <label class="form-label">
                            Số lượng ban đầu *
                        </label>

                        <input type="number"
                               name="soLuongTon"
                               class="form-control"
                               min="0"
                               step="1"
                               required>

                    </div>

                </div>

                <div class="modal-footer">

                    <button type="button"
                            class="btn btn-light"
                            data-bs-dismiss="modal">
                        Hủy
                    </button>

                    <button type="submit"
                            class="btn-orange">
                        Lưu phụ tùng
                    </button>

                </div>

            </form>

        </div>

    </div>

    <!-- MODAL SỬA -->

    <div class="modal fade"
         id="modalSua"
         tabindex="-1"
         aria-hidden="true">

        <div class="modal-dialog modal-dialog-centered">

            <form action="<%= duongDan %>"
                  method="post"
                  class="modal-content">

                <div class="modal-header">

                    <h5 class="modal-title">
                        Cập nhật phụ tùng
                    </h5>

                    <button type="button"
                            class="btn-close"
                            data-bs-dismiss="modal"></button>

                </div>

                <div class="modal-body">

                    <input type="hidden"
                           name="hanhDong"
                           value="capNhat">

                    <input type="hidden"
                           name="maPhuTung"
                           id="suaMa">

                    <div class="mb-3">

                        <label class="form-label">
                            Tên phụ tùng *
                        </label>

                        <input type="text"
                               name="tenPhuTung"
                               id="suaTen"
                               class="form-control"
                               maxlength="150"
                               required>

                    </div>

                    <div class="mb-3">

                        <label class="form-label">
                            Đơn vị tính *
                        </label>

                        <input type="text"
                               name="donViTinh"
                               id="suaDonVi"
                               class="form-control"
                               maxlength="30"
                               required>

                    </div>

                    <div class="mb-3">

                        <label class="form-label">
                            Đơn giá (VNĐ) *
                        </label>

                        <input type="number"
                               name="donGia"
                               id="suaDonGia"
                               class="form-control"
                               min="0"
                               step="0.01"
                               required>

                    </div>

                </div>

                <div class="modal-footer">

                    <button type="button"
                            class="btn btn-light"
                            data-bs-dismiss="modal">
                        Hủy
                    </button>

                    <button type="submit"
                            class="btn-orange">
                        Lưu thay đổi
                    </button>

                </div>

            </form>

        </div>

    </div>

    <!-- MODAL NHẬP KHO -->

    <div class="modal fade"
         id="modalNhap"
         tabindex="-1"
         aria-hidden="true">

        <div class="modal-dialog modal-dialog-centered">

            <form action="<%= duongDan %>"
                  method="post"
                  class="modal-content">

                <div class="modal-header">

                    <h5 class="modal-title">
                        Nhập thêm phụ tùng
                    </h5>

                    <button type="button"
                            class="btn-close"
                            data-bs-dismiss="modal"></button>

                </div>

                <div class="modal-body">

                    <input type="hidden"
                           name="hanhDong"
                           value="nhapKho">

                    <input type="hidden"
                           name="maPhuTung"
                           id="nhapMa">

                    <p class="small text-muted"
                       id="nhapTen"></p>

                    <div class="mb-3">

                        <label class="form-label">
                            Số lượng tồn hiện tại
                        </label>

                        <input type="text"
                               id="nhapTon"
                               class="form-control"
                               readonly>

                    </div>

                    <div class="mb-3">

                        <label class="form-label">
                            Số lượng nhập thêm *
                        </label>

                        <input type="number"
                               name="soLuongNhap"
                               class="form-control"
                               min="1"
                               step="1"
                               required>

                    </div>

                </div>

                <div class="modal-footer">

                    <button type="button"
                            class="btn btn-light"
                            data-bs-dismiss="modal">
                        Hủy
                    </button>

                    <button type="submit"
                            class="btn-orange">
                        Xác nhận nhập kho
                    </button>

                </div>

            </form>

        </div>

    </div>

    <!-- MODAL ĐIỀU CHỈNH -->

    <div class="modal fade"
         id="modalDieuChinh"
         tabindex="-1"
         aria-hidden="true">

        <div class="modal-dialog modal-dialog-centered">

            <form action="<%= duongDan %>"
                  method="post"
                  class="modal-content">

                <div class="modal-header">

                    <h5 class="modal-title">
                        Điều chỉnh tồn kho
                    </h5>

                    <button type="button"
                            class="btn-close"
                            data-bs-dismiss="modal"></button>

                </div>

                <div class="modal-body">

                    <input type="hidden"
                           name="hanhDong"
                           value="dieuChinh">

                    <input type="hidden"
                           name="maPhuTung"
                           id="dieuChinhMa">

                    <p class="small text-muted"
                       id="dieuChinhTen"></p>

                    <div class="mb-3">

                        <label class="form-label">
                            Số lượng hiện tại
                        </label>

                        <input type="text"
                               id="dieuChinhTon"
                               class="form-control"
                               readonly>

                    </div>

                    <div class="mb-3">

                        <label class="form-label">
                            Số lượng thực tế sau kiểm kê *
                        </label>

                        <input type="number"
                               name="soLuongMoi"
                               id="dieuChinhMoi"
                               class="form-control"
                               min="0"
                               step="1"
                               required>

                    </div>

                    <div class="alert alert-warning small mb-0">

                        Chức năng này thay thế số lượng tồn hiện tại
                        bằng số lượng thực tế sau kiểm kê.

                    </div>

                </div>

                <div class="modal-footer">

                    <button type="button"
                            class="btn btn-light"
                            data-bs-dismiss="modal">
                        Hủy
                    </button>

                    <button type="submit"
                            class="btn-orange">
                        Lưu điều chỉnh
                    </button>

                </div>

            </form>

        </div>

    </div>

<% } %>

<!-- =====================================
     JAVASCRIPT
===================================== -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<script>

    // =================================
    // MODAL SỬA PHỤ TÙNG
    // =================================

    const modalSua = document.getElementById('modalSua');

    if (modalSua) {

        modalSua.addEventListener('show.bs.modal', function (event) {

            const button = event.relatedTarget;

            if (!button) return;

            document.getElementById('suaMa').value =
                button.dataset.ma || '';

            document.getElementById('suaTen').value =
                button.dataset.ten || '';

            document.getElementById('suaDonVi').value =
                button.dataset.donvi || '';

            document.getElementById('suaDonGia').value =
                button.dataset.dongia || '0';

        });

    }

    // =================================
    // MODAL NHẬP KHO
    // =================================

    const modalNhap = document.getElementById('modalNhap');

    if (modalNhap) {

        modalNhap.addEventListener('show.bs.modal', function (event) {

            const button = event.relatedTarget;

            if (!button) return;

            document.getElementById('nhapMa').value =
                button.dataset.ma || '';

            document.getElementById('nhapTen').textContent =
                button.dataset.ten || '';

            document.getElementById('nhapTon').value =
                button.dataset.ton || '0';

        });

    }

    // =================================
    // MODAL ĐIỀU CHỈNH TỒN KHO
    // =================================

    const modalDieuChinh =
        document.getElementById('modalDieuChinh');

    if (modalDieuChinh) {

        modalDieuChinh.addEventListener('show.bs.modal', function (event) {

            const button = event.relatedTarget;

            if (!button) return;

            const soLuongTon = button.dataset.ton || '0';

            document.getElementById('dieuChinhMa').value =
                button.dataset.ma || '';

            document.getElementById('dieuChinhTen').textContent =
                button.dataset.ten || '';

            document.getElementById('dieuChinhTon').value =
                soLuongTon;

            document.getElementById('dieuChinhMoi').value =
                soLuongTon;

        });

    }

</script>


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


