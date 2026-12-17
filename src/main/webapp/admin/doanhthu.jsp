<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.math.BigDecimal,java.text.NumberFormat,java.text.SimpleDateFormat,java.util.List,java.util.Map,java.util.Locale" %>
<%
    javax.servlet.http.HttpSession revenueSession = request.getSession(false);
    if (revenueSession == null || revenueSession.getAttribute("maTaiKhoan") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    String revenueRole = String.valueOf(revenueSession.getAttribute("vaiTro"));
    String normalizedRole = java.text.Normalizer.normalize(revenueRole, java.text.Normalizer.Form.NFD)
            .replaceAll("\\p{M}", "").replaceAll("[\\s_-]", "").toLowerCase(Locale.ROOT);
    if (!("admin".equals(normalizedRole) || "quantri".equals(normalizedRole) || "quantrivien".equals(normalizedRole))) {
        response.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ quản trị viên được xem báo cáo doanh thu.");
        return;
    }
    NumberFormat currency = NumberFormat.getNumberInstance(new Locale("vi", "VN"));
    currency.setMaximumFractionDigits(0);
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy");
    SimpleDateFormat dateTimeFormat = new SimpleDateFormat("dd/MM/yyyy HH:mm");
    BigDecimal total = (BigDecimal) request.getAttribute("tongThu");
    BigDecimal today = (BigDecimal) request.getAttribute("thuHomNay");
    BigDecimal month = (BigDecimal) request.getAttribute("thuThangNay");
    if (total == null) total = BigDecimal.ZERO;
    if (today == null) today = BigDecimal.ZERO;
    if (month == null) month = BigDecimal.ZERO;
    List<Map<String,Object>> daily = (List<Map<String,Object>>) request.getAttribute("danhSachDoanhThu");
    List<Map<String,Object>> transactions = (List<Map<String,Object>>) request.getAttribute("danhSachGiaoDich");
    BigDecimal maxDaily = BigDecimal.ZERO;
    if (daily != null) {
        for (Map<String,Object> item : daily) {
            BigDecimal amount = (BigDecimal) item.get("doanhThu");
            if (amount != null && amount.compareTo(maxDaily) > 0) maxDaily = amount;
        }
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Báo cáo doanh thu | FastAuto</title>
    <link rel="icon" type="image/svg+xml" href="<%= request.getContextPath() %>/images/fastauto-wheel.svg">
    <%@ include file="/WEB-INF/includes/sidebar-head.jspf" %>
    <style>
        body { margin:0; background:#f4f3ef; color:#252a30; font-family:'Be Vietnam Pro',sans-serif; }
        .revenue-wrap { max-width:1500px; margin:0 auto; padding:34px clamp(18px,3vw,42px) 48px; }
        .revenue-heading { display:flex; justify-content:space-between; align-items:flex-end; gap:18px; flex-wrap:wrap; margin-bottom:26px; }
        .eyebrow { color:#9b8054; font-size:11px; font-weight:800; letter-spacing:2px; text-transform:uppercase; }
        h1 { margin:7px 0 5px; font-size:clamp(25px,3vw,34px); font-weight:800; color:#202832; }
        .subtitle { margin:0; color:#7a7c7e; font-size:13px; }
        .back-link { display:inline-flex; align-items:center; gap:9px; padding:11px 16px; border:1px solid #d8d0c1; border-radius:10px; color:#665638; text-decoration:none; font-size:12px; font-weight:700; background:#fff; }
        .metric-grid { display:grid; grid-template-columns:repeat(3,minmax(0,1fr)); gap:18px; margin-bottom:22px; }
        .metric { background:#fff; border:1px solid #e9e4da; border-radius:16px; padding:22px 23px; box-shadow:0 8px 25px rgba(35,39,43,.045); position:relative; overflow:hidden; }
        .metric:after { content:''; position:absolute; width:4px; top:0; bottom:0; left:0; background:#b89a67; }
        .metric-label { color:#818080; font-size:12px; font-weight:600; }
        .metric-value { color:#202832; font-size:clamp(21px,2.5vw,29px); font-weight:800; margin-top:12px; line-height:1.25; overflow-wrap:anywhere; }
        .metric-note { color:#aaa39a; font-size:11px; margin-top:8px; }
        .panel { background:#fff; border:1px solid #e9e4da; border-radius:16px; padding:22px; margin-bottom:22px; box-shadow:0 8px 25px rgba(35,39,43,.04); }
        .panel-title { display:flex; justify-content:space-between; align-items:center; gap:12px; flex-wrap:wrap; margin:0 0 18px; color:#252c34; font-size:16px; font-weight:800; }
        .panel-hint { color:#9a948b; font-size:11px; font-weight:500; }
        .chart-list { display:flex; flex-direction:column; gap:12px; }
        .chart-row { display:grid; grid-template-columns:94px minmax(80px,1fr) minmax(105px,auto); align-items:center; gap:13px; }
        .chart-date { color:#777b80; font-size:11px; }
        .bar-track { height:12px; background:#f0eee9; border-radius:20px; overflow:hidden; }
        .bar-fill { height:100%; min-width:0; border-radius:20px; background:linear-gradient(90deg,#9c8052,#d2bb91); }
        .chart-amount { color:#55514a; font-size:11px; text-align:right; font-weight:700; }
        .table-scroll { overflow-x:auto; }
        table { width:100%; border-collapse:collapse; min-width:760px; }
        th { background:#f7f5f0; color:#77736c; text-align:left; padding:12px 13px; font-size:10px; letter-spacing:.5px; text-transform:uppercase; white-space:nowrap; }
        td { padding:14px 13px; border-bottom:1px solid #efede8; color:#45494d; font-size:12px; vertical-align:middle; }
        tbody tr:last-child td { border-bottom:0; }
        .money { font-weight:800; color:#80683f; white-space:nowrap; }
        .tag { display:inline-block; padding:5px 9px; border-radius:20px; background:#f1eee7; color:#776343; font-size:10px; font-weight:700; }
        .empty { padding:28px 12px; text-align:center; color:#96918a; font-size:13px; }
        .footer-note { color:#a09a91; font-size:11px; text-align:right; margin-top:10px; }
        @media(max-width:850px) { .metric-grid { grid-template-columns:1fr; gap:12px; } .metric { padding:18px 20px; } }
        @media(max-width:560px) { .revenue-wrap { padding:24px 14px 34px; } .panel { padding:16px 12px; } .chart-row { grid-template-columns:76px minmax(50px,1fr); gap:8px; } .chart-amount { grid-column:2; text-align:left; } }
    </style>
</head>
<body>
<%@ include file="/WEB-INF/includes/sidebar.jspf" %>
<main class="fa-page-content">
    <div class="revenue-wrap">
        <header class="revenue-heading">
            <div>
                <div class="eyebrow">FastAuto · Administration</div>
                <h1>Báo cáo doanh thu</h1>
                <p class="subtitle">Theo dõi số tiền thực tế đã ghi nhận từ các giao dịch thanh toán.</p>
            </div>
            <a class="back-link" href="<%= request.getContextPath() %>/index.jsp"><i class="fa-solid fa-arrow-left"></i> Trang chủ</a>
        </header>

        <section class="metric-grid">
            <article class="metric">
                <div class="metric-label">TỔNG DOANH THU ĐÃ THU</div>
                <div class="metric-value"><%= currency.format(total) %> <small style="font-size:13px;color:#8e887f">₫</small></div>
                <div class="metric-note">Tổng số tiền của tất cả giao dịch thanh toán</div>
            </article>
            <article class="metric">
                <div class="metric-label">DOANH THU HÔM NAY</div>
                <div class="metric-value"><%= currency.format(today) %> <small style="font-size:13px;color:#8e887f">₫</small></div>
                <div class="metric-note">Các giao dịch được ghi nhận trong ngày hiện tại</div>
            </article>
            <article class="metric">
                <div class="metric-label">DOANH THU THÁNG NÀY</div>
                <div class="metric-value"><%= currency.format(month) %> <small style="font-size:13px;color:#8e887f">₫</small></div>
                <div class="metric-note">Các giao dịch được ghi nhận trong tháng hiện tại</div>
            </article>
        </section>

        <section class="panel">
            <h2 class="panel-title">Doanh thu theo ngày <span class="panel-hint">Tối đa 30 ngày gần nhất có phát sinh giao dịch</span></h2>
            <% if (daily == null || daily.isEmpty()) { %>
                <div class="empty">Chưa có dữ liệu doanh thu.</div>
            <% } else { %>
                <div class="chart-list">
                    <% for (Map<String,Object> item : daily) {
                        java.sql.Date day = (java.sql.Date) item.get("ngay");
                        BigDecimal amount = (BigDecimal) item.get("doanhThu");
                        if (amount == null) amount = BigDecimal.ZERO;
                        double width = maxDaily.signum() == 0 ? 0 : amount.doubleValue() * 100.0 / maxDaily.doubleValue();
                    %>
                    <div class="chart-row">
                        <div class="chart-date"><%= day == null ? "—" : dateFormat.format(day) %></div>
                        <div class="bar-track"><div class="bar-fill" style="width:<%= Math.max(0, Math.min(100, width)) %>%"></div></div>
                        <div class="chart-amount"><%= currency.format(amount) %> ₫ · <%= item.get("soGiaoDich") %> GD</div>
                    </div>
                    <% } %>
                </div>
            <% } %>
        </section>

        <section class="panel">
            <h2 class="panel-title">Lịch sử giao dịch <span class="panel-hint"><%= transactions == null ? 0 : transactions.size() %> giao dịch</span></h2>
            <% if (transactions == null || transactions.isEmpty()) { %>
                <div class="empty">Chưa có giao dịch thanh toán nào được ghi nhận.</div>
            <% } else { %>
                <div class="table-scroll">
                    <table>
                        <thead><tr>
                            <th>Mã thanh toán</th><th>Thời gian</th><th>Khách hàng</th><th>Biển số xe</th><th>Hóa đơn</th><th>Phiếu sửa chữa</th><th>Phương thức</th><th>Số tiền</th>
                        </tr></thead>
                        <tbody>
                        <% for (Map<String,Object> item : transactions) {
                            java.util.Date paidAt = (java.util.Date) item.get("ngayThanhToan");
                            BigDecimal amount = (BigDecimal) item.get("soTien");
                        %>
                            <tr>
                                <td>#<%= item.get("maThanhToan") %></td>
                                <td><%= paidAt == null ? "—" : dateTimeFormat.format(paidAt) %></td>
                                <td><%= item.get("hoTen") %></td>
                                <td><%= item.get("bienSoXe") %></td>
                                <td>#<%= item.get("maHoaDon") == null ? "—" : item.get("maHoaDon") %></td>
                                <td>#<%= item.get("maPhieuSC") == null ? "—" : item.get("maPhieuSC") %></td>
                                <td><span class="tag"><%= item.get("phuongThuc") == null ? "Khác" : item.get("phuongThuc") %></span></td>
                                <td class="money"><%= amount == null ? "0" : currency.format(amount) %> ₫</td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
            <div class="footer-note">Báo cáo được cập nhật theo dữ liệu thanh toán trong hệ thống.</div>
        </section>
    </div>
</main>
</body>
</html>
