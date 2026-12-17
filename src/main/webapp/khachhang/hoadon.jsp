
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List,java.util.Map,java.util.Date,java.text.NumberFormat,java.util.Locale,java.text.SimpleDateFormat,java.math.BigDecimal,javax.servlet.http.HttpSession" %>
<%
    HttpSession phien = request.getSession(false);

    if (phien == null || phien.getAttribute("maTaiKhoan") == null
            || !"KhachHang".equalsIgnoreCase(String.valueOf(phien.getAttribute("vaiTro")))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String ctx = request.getContextPath();

    List<Map<String,Object>> ds =
            (List<Map<String,Object>>) request.getAttribute("danhSachHoaDon");

    List<Map<String,Object>> lichSu =
            (List<Map<String,Object>>) request.getAttribute("lichSuThanhToan");

    if (ds == null) ds = new java.util.ArrayList<Map<String,Object>>();
    if (lichSu == null) lichSu = new java.util.ArrayList<Map<String,Object>>();

    Integer maDangXem = (Integer) request.getAttribute("maHoaDonDangXem");

    String loi = (String) request.getAttribute("loi");
    String thongBao = (String) request.getAttribute("thongBao");

    String tenKhachHang = String.valueOf(phien.getAttribute("tenDangNhap"));

    NumberFormat tien = NumberFormat.getNumberInstance(new Locale("vi", "VN"));
    tien.setMaximumFractionDigits(0);

    SimpleDateFormat ngay = new SimpleDateFormat("dd/MM/yyyy HH:mm");

    Map<String,Object> hoaDonChon = null;

    for (Map<String,Object> hd : ds) {
        Object ma = hd.get("maHoaDon");

        if (maDangXem != null && ma instanceof Number
                && ((Number) ma).intValue() == maDangXem.intValue()) {
            hoaDonChon = hd;
            break;
        }
    }

    int soHoaDon = ds.size();
    BigDecimal tongCongNo = BigDecimal.ZERO;
    BigDecimal tongDaThanhToan = BigDecimal.ZERO;

    for (Map<String,Object> hd : ds) {
        BigDecimal no = hd.get("conNo") instanceof BigDecimal
                ? (BigDecimal) hd.get("conNo") : BigDecimal.ZERO;

        BigDecimal daTT = hd.get("daThanhToan") instanceof BigDecimal
                ? (BigDecimal) hd.get("daThanhToan") : BigDecimal.ZERO;

        tongCongNo = tongCongNo.add(no);
        tongDaThanhToan = tongDaThanhToan.add(daTT);
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Thanh toán & hóa đơn - FastAuto</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap" rel="stylesheet">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            background: #f2f5fa;
            color: #17243b;
            font-family: 'Be Vietnam Pro', sans-serif;
        }

        /* ================= SIDEBAR ================= */

        .sidebar {
            position: fixed;
            top: 0;
            left: 0;
            bottom: 0;
            width: 273px;
            background: #111f36;
            color: #fff;
            padding: 28px 20px 20px;
            display: flex;
            flex-direction: column;
            z-index: 1000;
            overflow-y: auto;
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 0 10px 28px;
            margin-bottom: 28px;
            border-bottom: 1px solid rgba(255,255,255,.12);
        }

        .brand-icon {
            width: 48px;
            height: 48px;
            flex-shrink: 0;
            border-radius: 14px;
            background: #f58220;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 25px;
        }

        .brand-name {
            font-size: 19px;
            font-weight: 800;
            letter-spacing: .5px;
        }

        .brand-name small {
            display: block;
            color: #a7b5c9;
            font-size: 9px;
            letter-spacing: 1.5px;
            margin-top: 4px;
        }

        .menu-heading {
            color: #899bb5;
            font-size: 11px;
            font-weight: 800;
            letter-spacing: 1.2px;
            padding: 0 13px;
            margin-bottom: 12px;
        }

        .menu-link {
            display: flex;
            align-items: center;
            gap: 13px;
            color: #dce5f2;
            text-decoration: none;
            padding: 14px 15px;
            border-radius: 11px;
            margin: 4px 0;
            font-size: 13px;
            font-weight: 600;
            transition: all .2s ease;
        }

        .menu-link:hover {
            background: rgba(255,255,255,.09);
            color: #fff;
        }

        .menu-link.active {
            background: #344052;
            color: #fff;
            border-left: 3px solid #f58220;
            padding-left: 12px;
        }

        .menu-icon {
            width: 22px;
            min-width: 22px;
            text-align: center;
            font-size: 17px;
        }

        .sidebar-bottom {
            margin-top: auto;
            padding-top: 18px;
            border-top: 1px solid rgba(255,255,255,.12);
        }

        .sidebar-footer {
            color: #91a1b7;
            font-size: 10px;
            line-height: 1.8;
            padding: 0 10px;
        }

        /* ================= MAIN CONTENT ================= */

        .main {
            margin-left: 273px;
            padding: 38px 40px;
            max-width: 1700px;
            min-height: 100vh;
        }

        .page-title {
            font-size: 30px;
            font-weight: 800;
            color: #17243b;
        }

        .page-description {
            color: #8290a4;
            font-size: 14px;
        }

        .panel {
            background: #fff;
            border-radius: 17px;
            padding: 25px;
            margin-bottom: 22px;
            box-shadow: 0 5px 22px rgba(23,36,59,.05);
        }

        .panel-title {
            font-size: 19px;
            font-weight: 800;
            margin-bottom: 20px;
        }

        .muted {
            color: #718096;
        }

        .amount {
            font-size: 23px;
            font-weight: 800;
            color: #e87524;
        }

        .btn-orange {
            display: inline-block;
            background: #ed7b28;
            color: #fff;
            border: 0;
            border-radius: 10px;
            padding: 11px 18px;
            text-decoration: none;
            font-weight: 700;
            transition: .2s;
        }

        .btn-orange:hover {
            background: #d9681b;
            color: #fff;
        }

        .btn-outline-orange {
            display: inline-block;
            background: #fff;
            color: #ed7b28;
            border: 1px solid #ed7b28;
            border-radius: 10px;
            padding: 10px 16px;
            text-decoration: none;
            font-weight: 700;
        }

        .btn-outline-orange:hover {
            background: #fff5ec;
            color: #d9681b;
        }

        /* ================= SUMMARY CARDS ================= */

        .summary-card {
            background: #fff;
            border-radius: 16px;
            padding: 22px;
            box-shadow: 0 5px 22px rgba(23,36,59,.05);
            height: 100%;
        }

        .summary-label {
            font-size: 12px;
            color: #8290a4;
            font-weight: 700;
            text-transform: uppercase;
        }

        .summary-value {
            font-size: 26px;
            font-weight: 800;
            color: #17243b;
            margin-top: 8px;
        }

        .summary-icon {
            width: 46px;
            height: 46px;
            border-radius: 13px;
            background: #fff0e3;
            color: #ed7b28;
            display: flex;
            justify-content: center;
            align-items: center;
            font-size: 21px;
        }

        /* ================= TABLE ================= */

        .table {
            margin-bottom: 0;
            white-space: nowrap;
        }

        .table thead th {
            color: #526176;
            font-size: 13px;
            font-weight: 800;
            padding: 15px 12px;
            background: #f8fafc;
            border-bottom: 1px solid #e8edf3;
        }

        .table tbody td {
            padding: 16px 12px;
            color: #17243b;
            font-size: 13px;
            vertical-align: middle;
        }

        .table tbody tr:hover {
            background: #fafbfd;
        }

        .status-badge {
            display: inline-block;
            padding: 6px 10px;
            border-radius: 20px;
            font-size: 11px;
            font-weight: 800;
        }

        .status-paid {
            background: #e5f7ee;
            color: #168653;
        }

        .status-unpaid {
            background: #fff1dc;
            color: #bd7614;
        }

        /* ================= PAYMENT ================= */

        .notice {
            padding: 16px;
            border-radius: 12px;
            background: #fff5e9;
            border: 1px solid #ffdfbd;
        }

        .qrbox {
            border: 2px dashed #cbd5e1;
            border-radius: 14px;
            padding: 28px;
            text-align: center;
            background: #f8fafc;
            height: 100%;
        }

        .qr-illustration {
            font-size: 42px;
            line-height: 1.5;
            letter-spacing: 5px;
            color: #14243d;
        }

        .empty-state {
            padding: 45px 20px;
            text-align: center;
        }

        .empty-icon {
            font-size: 45px;
            margin-bottom: 15px;
        }

        /* ================= RESPONSIVE ================= */

        @media(max-width: 1000px) {
            .sidebar {
                width: 235px;
            }

            .main {
                margin-left: 235px;
                padding: 25px;
            }
        }

        @media(max-width: 800px) {
            .sidebar {
                position: relative;
                width: 100%;
                min-height: auto;
                padding: 20px;
            }

            .sidebar-bottom {
                margin-top: 20px;
            }

            .main {
                margin-left: 0;
                padding: 20px;
            }

            .page-title {
                font-size: 23px;
            }
        }
    </style>
<%@ include file="/WEB-INF/includes/sidebar-head.jspf" %>
</head>

<body>

<!-- ================= SIDEBAR ================= -->

<%@ include file="/WEB-INF/includes/sidebar.jspf" %>

<!-- ================= MAIN CONTENT ================= -->

<main class="main fa-page-content">

    <!-- PAGE HEADER -->

    <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-2">

        <div>
            <div class="page-title">Thanh toán & hóa đơn</div>

            <div class="page-description mt-2">
                Theo dõi hóa đơn, lịch sử giao dịch và số tiền cần thanh toán tại FastAuto.
            </div>
        </div>

        <a class="btn-orange" href="<%=ctx%>/index.jsp">
            ← Quay về trang chủ
        </a>

    </div>

    <!-- NOTIFICATIONS -->

    <% if (loi != null) { %>
        <div class="alert alert-danger mt-4">
            <%=loi%>
        </div>
    <% } %>

    <% if (thongBao != null) { %>
        <div class="alert alert-success mt-4">
            <%=thongBao%>
        </div>
    <% } %>

    <!-- SUMMARY -->

    <div class="row g-3 mt-3 mb-4">

        <div class="col-md-4">
            <div class="summary-card">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <div class="summary-label">Tổng hóa đơn</div>
                        <div class="summary-value"><%=soHoaDon%></div>
                    </div>
                    <div class="summary-icon">▤</div>
                </div>
            </div>
        </div>

        <div class="col-md-4">
            <div class="summary-card">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <div class="summary-label">Đã thanh toán</div>
                        <div class="summary-value">
                            <%=tien.format(tongDaThanhToan)%> ₫
                        </div>
                    </div>
                    <div class="summary-icon">✓</div>
                </div>
            </div>
        </div>

        <div class="col-md-4">
            <div class="summary-card">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <div class="summary-label">Tổng số tiền còn nợ</div>
                        <div class="summary-value" style="color:#e87524">
                            <%=tien.format(tongCongNo)%> ₫
                        </div>
                    </div>
                    <div class="summary-icon">₫</div>
                </div>
            </div>
        </div>

    </div>

    <!-- INVOICE LIST -->

    <% if (ds.isEmpty()) { %>

        <div class="panel empty-state">

            <div class="empty-icon">📄</div>

            <h5 class="fw-bold">Chưa có hóa đơn cần thanh toán</h5>

            <p class="muted mb-0">
                Khi phiếu sửa chữa hoàn thành và có hóa đơn,
                thông tin sẽ được hiển thị tại đây.
            </p>

        </div>

    <% } else { %>

        <div class="panel">

            <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">

                <h5 class="panel-title mb-0">
                    Danh sách hóa đơn của tôi
                </h5>

                <span class="text-secondary small">
                    Tổng cộng <strong><%=soHoaDon%></strong> hóa đơn
                </span>

            </div>

            <div class="table-responsive">

                <table class="table align-middle">

                    <thead>
                        <tr>
                            <th>Hóa đơn</th>
                            <th>Xe</th>
                            <th>Tổng tiền</th>
                            <th>Đã thanh toán</th>
                            <th>Còn nợ</th>
                            <th>Trạng thái</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>

                    <tbody>

                    <% for (Map<String,Object> hd : ds) {

                        BigDecimal no = hd.get("conNo") instanceof BigDecimal
                                ? (BigDecimal) hd.get("conNo") : BigDecimal.ZERO;

                        BigDecimal daTT = hd.get("daThanhToan") instanceof BigDecimal
                                ? (BigDecimal) hd.get("daThanhToan") : BigDecimal.ZERO;

                        boolean conNo = no.compareTo(BigDecimal.ZERO) > 0;

                        boolean thanhToanMotPhan = conNo
                                && daTT.compareTo(BigDecimal.ZERO) > 0;
                    %>

                        <tr>

                            <td>
                                <strong>#<%=hd.get("maHoaDon")%></strong>
                                <div class="small muted">
                                    Phiếu #<%=hd.get("maPhieuSC")%>
                                </div>
                            </td>

                            <td>
                                <strong><%=hd.get("bienSoXe")%></strong>
                                <div class="small muted">
                                    <%=hd.get("hangXe")%>
                                    <%=hd.get("dongXe") == null ? "" : hd.get("dongXe")%>
                                </div>
                            </td>

                            <td>
                                <strong><%=tien.format(hd.get("tongTien"))%> ₫</strong>
                            </td>

                            <td>
                                <%=tien.format(daTT)%> ₫
                            </td>

                            <td class="<%=conNo ? "amount" : "text-success fw-bold"%>">
                                <%=tien.format(no)%> ₫
                            </td>

                            <td>

                                <% if (!conNo) { %>

                                    <span class="status-badge status-paid">
                                        Đã thanh toán
                                    </span>

                                <% } else if (thanhToanMotPhan) { %>

                                    <span class="status-badge status-unpaid">
                                        Thanh toán một phần
                                    </span>

                                <% } else { %>

                                    <span class="status-badge status-unpaid">
                                        Chưa thanh toán
                                    </span>

                                <% } %>

                            </td>

                            <td>
                                <a class="btn-orange"
                                   href="<%=ctx%>/thanhtoan?maHoaDon=<%=hd.get("maHoaDon")%>">

                                    <%=conNo ? "Thanh toán" : "Chi tiết"%>

                                </a>
                            </td>

                        </tr>

                    <% } %>

                    </tbody>

                </table>

            </div>

        </div>

    <% } %>

    <!-- SELECTED INVOICE DETAILS -->

    <% if (hoaDonChon != null) {

        BigDecimal no = hoaDonChon.get("conNo") instanceof BigDecimal
                ? (BigDecimal) hoaDonChon.get("conNo") : BigDecimal.ZERO;

        BigDecimal daTT = hoaDonChon.get("daThanhToan") instanceof BigDecimal
                ? (BigDecimal) hoaDonChon.get("daThanhToan") : BigDecimal.ZERO;

        boolean conNo = no.compareTo(BigDecimal.ZERO) > 0;
    %>

        <div class="panel">

            <h5 class="panel-title">
                Chi tiết hóa đơn #<%=hoaDonChon.get("maHoaDon")%>
            </h5>

            <div class="notice my-3">

                <strong>Thông tin phiếu sửa chữa</strong>

                <div class="small mt-1">
                    Phiếu sửa chữa #<%=hoaDonChon.get("maPhieuSC")%>.
                    Vui lòng kiểm tra thông tin và số tiền trước khi thanh toán.
                </div>

            </div>

            <!-- AMOUNT INFORMATION -->

            <div class="row g-4 mb-4">

                <div class="col-md-4">

                    <div class="muted small mb-1">Tổng hóa đơn</div>

                    <div class="amount">
                        <%=tien.format(hoaDonChon.get("tongTien"))%> ₫
                    </div>

                </div>

                <div class="col-md-4">

                    <div class="muted small mb-1">Đã thanh toán</div>

                    <div class="fw-bold fs-5 text-success">
                        <%=tien.format(daTT)%> ₫
                    </div>

                </div>

                <div class="col-md-4">

                    <div class="muted small mb-1">Còn phải thanh toán</div>

                    <div class="amount">
                        <%=tien.format(no)%> ₫
                    </div>

                </div>

            </div>

            <!-- PAYMENT METHODS -->

            <% if (conNo) { %>

                <h6 class="fw-bold mb-3">
                    Lựa chọn phương thức thanh toán
                </h6>

                <div class="row g-3">

                    <!-- MOCK QR PAYMENT -->

                    <div class="col-lg-6">

                        <div class="qrbox">

                            <div class="display-5 mb-2">▦</div>

                            <h6 class="fw-bold">
                                Chuyển khoản bằng QR (mô phỏng)
                            </h6>

                            <div class="bg-white border rounded-3 p-3 my-3 mx-auto"
                                 style="max-width:190px">

                                <div class="qr-illustration">
                                    ▦▩▦<br>
                                    ▩▦▩<br>
                                    ▦▩▦
                                </div>

                                <div class="small fw-bold mt-2">
                                    FAST AUTO
                                </div>

                            </div>

                            <p class="muted small">
                                Mã QR minh họa, không kết nối ngân hàng
                                và không phát sinh giao dịch thật.
                            </p>

                            <form method="post" action="<%=ctx%>/thanhtoan">

                                <input type="hidden"
                                       name="hanhDong"
                                       value="moPhongThanhToan">

                                <input type="hidden"
                                       name="maPhieuSC"
                                       value="<%=hoaDonChon.get("maPhieuSC")%>">

                                <input type="hidden"
                                       name="phuongThuc"
                                       value="QR_MO_PHONG">

                                <button class="btn-orange w-100"
                                        type="submit"
                                        onclick="return confirm('Xác nhận mô phỏng chuyển khoản thành công?');">

                                    Xác nhận đã chuyển khoản

                                </button>

                            </form>

                        </div>

                    </div>

                    <!-- MOCK CASH PAYMENT -->

                    <div class="col-lg-6">

                        <div class="qrbox">

                            <div class="display-5 mb-2">🏁</div>

                            <h6 class="fw-bold">
                                Thanh toán trực tiếp tại gara
                            </h6>

                            <p class="muted mt-3">
                                Sử dụng lựa chọn này để mô phỏng khách hàng
                                thanh toán tiền mặt khi nhận xe tại gara.
                            </p>

                            <div class="my-4">
                                <div class="muted small">
                                    Số tiền thanh toán
                                </div>

                                <div class="amount">
                                    <%=tien.format(no)%> ₫
                                </div>
                            </div>

                            <form method="post" action="<%=ctx%>/thanhtoan">

                                <input type="hidden"
                                       name="hanhDong"
                                       value="moPhongThanhToan">

                                <input type="hidden"
                                       name="maPhieuSC"
                                       value="<%=hoaDonChon.get("maPhieuSC")%>">

                                <input type="hidden"
                                       name="phuongThuc"
                                       value="TAI_GARA_MO_PHONG">

                                <button class="btn btn-outline-dark w-100 fw-bold"
                                        type="submit"
                                        onclick="return confirm('Xác nhận mô phỏng đã thanh toán tại gara?');">

                                    Xác nhận thanh toán tại gara

                                </button>

                            </form>

                        </div>

                    </div>

                </div>

                <div class="alert alert-info mt-3 mb-0">

                    <strong>Lưu ý:</strong>
                    Đây là chức năng mô phỏng phục vụ đồ án.
                    Khi xác nhận, hệ thống sẽ ghi nhận số tiền còn nợ
                    và cập nhật trạng thái hóa đơn.

                </div>

            <% } else { %>

                <div class="alert alert-success mb-0">

                    <strong>✓ Hóa đơn đã được thanh toán đầy đủ.</strong>

                    <div class="small mt-1">
                        Khách hàng không còn khoản nợ nào đối với hóa đơn này.
                    </div>

                </div>

            <% } %>

        </div>

        <!-- PAYMENT HISTORY -->

        <div class="panel">

            <h5 class="panel-title">
                Lịch sử thanh toán
            </h5>

            <% if (lichSu.isEmpty()) { %>

                <div class="empty-state">

                    <div class="empty-icon">🧾</div>

                    <p class="muted mb-0">
                        Chưa có giao dịch thanh toán.
                    </p>

                </div>

            <% } else { %>

                <div class="table-responsive">

                    <table class="table align-middle">

                        <thead>
                            <tr>
                                <th>Ngày thanh toán</th>
                                <th>Số tiền</th>
                                <th>Phương thức</th>
                                <th>Ghi chú</th>
                            </tr>
                        </thead>

                        <tbody>

                        <% for (Map<String,Object> tt : lichSu) { %>

                            <tr>

                                <td>
                                    <%=tt.get("ngayThanhToan") instanceof Date
                                            ? ngay.format((Date)tt.get("ngayThanhToan"))
                                            : tt.get("ngayThanhToan")%>
                                </td>

                                <td class="fw-bold text-success">
                                    <%=tien.format(tt.get("soTien"))%> ₫
                                </td>

                                <td>
                                    <%=tt.get("phuongThuc")%>
                                </td>

                                <td>
                                    <%=tt.get("ghiChu") == null
                                            ? "—" : tt.get("ghiChu")%>
                                </td>

                            </tr>

                        <% } %>

                        </tbody>

                    </table>

                </div>

            <% } %>

        </div>

    <% } %>

</main>

</body>
</html>

