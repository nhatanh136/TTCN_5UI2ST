
<%@ page import="com.gara.Model.XeOTo" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.time.LocalDateTime" %>
<%@ page import="java.time.LocalDate" %>

<%
    // KIỂM TRA ĐĂNG NHẬP
    if (session.getAttribute("maTaiKhoan") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String vaiTro = (String) session.getAttribute("vaiTro");

    if (vaiTro == null || !vaiTro.equalsIgnoreCase("KhachHang")) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }

    // DỮ LIỆU XE VÀ DỊCH VỤ
    List<XeOTo> danhSachXe =
        (List<XeOTo>) request.getAttribute("danhSachXe");

    List<Map<String, Object>> danhSachDichVu =
        (List<Map<String, Object>>) request.getAttribute("danhSachDichVu");

    String loi = (String) request.getAttribute("error");
    String thongBao = request.getParameter("thongBao");

    // THỜI GIAN ĐẶT LỊCH TỐI THIỂU
    LocalDateTime thoiGianToiThieu = LocalDateTime.now().plusHours(24);
    LocalDate ngayToiThieu = thoiGianToiThieu.toLocalDate();

    String ngayMin = ngayToiThieu.toString();
    String thoiGianMin = thoiGianToiThieu.toString();
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Đặt lịch sửa chữa - FastAuto</title>

    <!-- BOOTSTRAP -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <!-- BOOTSTRAP ICONS -->
    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

    <style>
        :root {
            --navy: #101d35;
            --navy-light: #1b2d4d;
            --orange: #f28c28;
            --orange-dark: #dc7414;
            --background: #f3f5f9;
            --text: #263247;
            --muted: #788397;
        }

        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            background: var(--background);
            font-family: "Segoe UI", Arial, sans-serif;
            color: var(--text);
        }

        /* NAVBAR */
        .navbar {
            background: var(--navy);
            padding: 15px 0;
            box-shadow: 0 3px 15px rgba(0, 0, 0, 0.12);
        }

        .navbar-brand {
            color: white !important;
            font-size: 21px;
            font-weight: 800;
            letter-spacing: 1px;
        }

        .brand-icon {
            color: var(--orange);
            font-size: 25px;
            margin-right: 9px;
        }

        .btn-logout {
            border: 1px solid rgba(255,255,255,0.5);
            color: white;
            border-radius: 8px;
            padding: 8px 16px;
            transition: 0.25s;
        }

        .btn-logout:hover {
            background: var(--orange);
            border-color: var(--orange);
            color: white;
        }

        /* PAGE */
        .main-container {
            max-width: 1120px;
            margin: 45px auto;
        }

        .page-heading {
            margin-bottom: 25px;
        }

        .page-heading .small-title {
            color: var(--orange-dark);
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 2px;
            font-size: 12px;
        }

        .page-heading h1 {
            color: var(--navy);
            font-size: 30px;
            font-weight: 800;
            margin: 7px 0;
        }

        .page-heading p {
            color: var(--muted);
            margin: 0;
        }

        /* MAIN CARD */
        .booking-wrapper {
            display: grid;
            grid-template-columns: 0.85fr 1.5fr;
            background: white;
            border-radius: 18px;
            overflow: hidden;
            box-shadow: 0 10px 35px rgba(20, 35, 60, 0.09);
        }

        /* LEFT PANEL */
        .booking-sidebar {
            background: linear-gradient(155deg, var(--navy), var(--navy-light));
            color: white;
            padding: 38px 30px;
            position: relative;
            overflow: hidden;
        }

        .booking-sidebar::after {
            content: "";
            position: absolute;
            width: 230px;
            height: 230px;
            border: 35px solid rgba(255,255,255,0.035);
            border-radius: 50%;
            right: -100px;
            bottom: -75px;
        }

        .sidebar-icon {
            width: 62px;
            height: 62px;
            background: rgba(242, 140, 40, 0.15);
            color: var(--orange);
            border-radius: 15px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 30px;
            margin-bottom: 25px;
        }

        .booking-sidebar h3 {
            font-size: 24px;
            font-weight: 800;
            line-height: 1.4;
            margin-bottom: 13px;
        }

        .booking-sidebar > p {
            color: #c5cede;
            font-size: 14px;
            line-height: 1.7;
        }

        .feature-list {
            list-style: none;
            padding: 0;
            margin-top: 35px;
        }

        .feature-list li {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            margin-bottom: 22px;
            color: #e4e9f1;
            font-size: 14px;
        }

        .feature-list i {
            color: var(--orange);
            font-size: 18px;
        }

        .working-time {
            border-top: 1px solid rgba(255,255,255,0.15);
            margin-top: 32px;
            padding-top: 22px;
            color: #d7deea;
            font-size: 13px;
        }

        .working-time strong {
            color: white;
        }

        /* RIGHT FORM */
        .booking-form-area {
            padding: 38px 40px;
        }

        .form-heading {
            margin-bottom: 27px;
        }

        .form-heading h3 {
            color: var(--navy);
            font-weight: 800;
            font-size: 23px;
            margin-bottom: 7px;
        }

        .form-heading p {
            color: var(--muted);
            font-size: 14px;
            margin: 0;
        }

        .form-label {
            font-weight: 700;
            color: #344158;
            font-size: 14px;
            margin-bottom: 9px;
        }

        .form-control,
        .form-select {
            min-height: 48px;
            border: 1px solid #dce2eb;
            border-radius: 9px;
            padding: 11px 13px;
            font-size: 14px;
        }

        textarea.form-control {
            min-height: 115px;
            resize: vertical;
        }

        .form-control:focus,
        .form-select:focus {
            border-color: var(--orange);
            box-shadow: 0 0 0 0.2rem rgba(242, 140, 40, 0.13);
        }

        .field-icon {
            color: var(--orange-dark);
            margin-right: 6px;
        }

        .field-hint {
            color: var(--muted);
            font-size: 12px;
            margin-top: 7px;
        }

        /* NOTICE */
        .booking-notice {
            background: #fff7ed;
            border: 1px solid #ffe1bf;
            border-left: 4px solid var(--orange);
            border-radius: 9px;
            padding: 14px 16px;
            margin-bottom: 25px;
            color: #80501e;
            font-size: 13px;
        }

        .booking-notice strong {
            display: block;
            margin-bottom: 7px;
        }

        .booking-notice ul {
            padding-left: 20px;
            margin-bottom: 0;
        }

        .booking-notice li {
            margin-bottom: 4px;
        }

        /* BUTTON */
        .btn-booking {
            width: 100%;
            min-height: 51px;
            border: none;
            border-radius: 9px;
            background: var(--orange);
            color: white;
            font-weight: 800;
            letter-spacing: 0.5px;
            transition: 0.25s;
        }

        .btn-booking:hover {
            background: var(--orange-dark);
            color: white;
            transform: translateY(-2px);
            box-shadow: 0 6px 15px rgba(242, 140, 40, 0.25);
        }

        .back-link {
            display: inline-block;
            color: var(--navy-light);
            text-decoration: none;
            font-size: 14px;
            font-weight: 600;
            margin-top: 24px;
        }

        .back-link:hover {
            color: var(--orange-dark);
        }

        .alert {
            border-radius: 9px;
            font-size: 14px;
        }

        /* RESPONSIVE */
        @media (max-width: 768px) {
            .main-container {
                margin: 25px auto;
                padding: 0 14px;
            }

            .booking-wrapper {
                grid-template-columns: 1fr;
            }

            .booking-sidebar {
                padding: 28px 25px;
            }

            .feature-list {
                margin-top: 22px;
            }

            .booking-form-area {
                padding: 28px 22px;
            }

            .page-heading h1 {
                font-size: 24px;
            }
        }
    </style>
    <link rel="icon" type="image/svg+xml" href="<%= request.getContextPath() %>/images/fastauto-wheel.svg">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/fastauto.css">
<%@ include file="/WEB-INF/includes/sidebar-head.jspf" %>
</head>

<body>
<%@ include file="/WEB-INF/includes/sidebar.jspf" %>
<div class="fa-page-content">


<!-- NAVBAR -->
<nav class="navbar navbar-expand-lg">
    <div class="container">
        <a class="navbar-brand"
           href="<%= request.getContextPath() %>/index.jsp">
            <i class="bi bi-car-front-fill brand-icon"></i>
            FASTAUTO
        </a>

        <a href="<%= request.getContextPath() %>/logout"
           class="btn btn-logout btn-sm">
            <i class="bi bi-box-arrow-right me-1"></i>
            Đăng xuất
        </a>
    </div>
</nav>

<!-- MAIN -->
<div class="container main-container">

    <div class="page-heading">
        <div class="small-title">Dịch vụ chăm sóc xe chuyên nghiệp</div>
        <h1>Đặt lịch sửa chữa và bảo dưỡng</h1>
        <p>Đặt lịch trực tuyến nhanh chóng, thuận tiện và dễ dàng.</p>
    </div>

    <div class="booking-wrapper">

        <!-- LEFT INFORMATION -->
        <div class="booking-sidebar">

            <div class="sidebar-icon">
                <i class="bi bi-tools"></i>
            </div>

            <h3>Chăm sóc xe của bạn một cách tốt nhất</h3>

            <p>
                Gửi yêu cầu đặt lịch để gara tiếp nhận và xác nhận
                thời gian sửa chữa, bảo dưỡng cho xe của bạn.
            </p>

            <ul class="feature-list">
                <li>
                    <i class="bi bi-check-circle-fill"></i>
                    <span>Đặt lịch trực tuyến nhanh chóng</span>
                </li>

                <li>
                    <i class="bi bi-check-circle-fill"></i>
                    <span>Quản lý lịch hẹn thuận tiện</span>
                </li>

                <li>
                    <i class="bi bi-check-circle-fill"></i>
                    <span>Thông tin xe được quản lý rõ ràng</span>
                </li>

                <li>
                    <i class="bi bi-check-circle-fill"></i>
                    <span>Nhân viên gara tiếp nhận yêu cầu</span>
                </li>
            </ul>

            <div class="working-time">
                <div class="mb-2">
                    <i class="bi bi-clock me-2"></i>
                    <strong>Giờ làm việc</strong>
                </div>
                <div>Thứ 2 - Chủ nhật</div>
                <strong>07:00 - 17:00</strong>
            </div>

        </div>

        <!-- RIGHT FORM -->
        <div class="booking-form-area">

            <div class="form-heading">
                <h3>Thông tin đặt lịch</h3>
                <p>Vui lòng nhập đầy đủ thông tin bên dưới.</p>
            </div>

            <!-- ERROR -->
            <% if (loi != null) { %>
                <div class="alert alert-danger">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i>
                    <%= loi %>
                </div>
            <% } %>

            <!-- SUCCESS -->
            <% if ("thanhcong".equals(thongBao)) { %>
                <div class="alert alert-success">
                    <i class="bi bi-check-circle-fill me-2"></i>
                    Đặt lịch thành công! Yêu cầu của bạn đang chờ gara xác nhận.
                </div>
            <% } %>

            <!-- NO VEHICLE -->
            <% if (danhSachXe == null || danhSachXe.isEmpty()) { %>

                <div class="alert alert-warning">
                    <i class="bi bi-info-circle-fill me-2"></i>
                    Bạn chưa có xe trong hệ thống.
                    Vui lòng đăng ký thông tin xe trước khi đặt lịch.
                </div>

                <a href="<%= request.getContextPath() %>/dangkyxe"
                   class="btn btn-booking d-flex align-items-center justify-content-center text-decoration-none">
                    <i class="bi bi-plus-circle me-2"></i>
                    ĐĂNG KÝ XE NGAY
                </a>

            <% } else if (danhSachDichVu == null || danhSachDichVu.isEmpty()) { %>

                <div class="alert alert-warning">
                    <i class="bi bi-info-circle-fill me-2"></i>
                    Hiện chưa có dịch vụ nào đang áp dụng.
                    Vui lòng liên hệ gara để được hỗ trợ.
                </div>

            <% } else { %>

                <div class="booking-notice">
                    <strong>
                        <i class="bi bi-exclamation-circle-fill me-1"></i>
                        Lưu ý khi đặt lịch
                    </strong>

                    <ul>
                        <li>Lịch hẹn phải được đặt trước ít nhất 24 giờ.</li>
                        <li>Thời gian làm việc: 07:00 - 17:00.</li>
                        <li>Vui lòng kiểm tra thông tin trước khi gửi.</li>
                    </ul>
                </div>

                <form action="<%= request.getContextPath() %>/datlich"
                      method="post"
                      id="formDatLich">

                    <!-- CHỌN XE -->
                    <div class="mb-4">
                        <label class="form-label">
                            <i class="bi bi-car-front field-icon"></i>
                            Chọn xe cần sửa chữa
                        </label>

                        <select name="maXe" class="form-select" required>
                            <option value="">-- Chọn xe của bạn --</option>

                            <% for (XeOTo xe : danhSachXe) { %>
                                <option value="<%= xe.getMaXe() %>">
                                    <%= xe.getBienSoXe() %>
                                    - <%= xe.getHangXe() %>
                                    <%= xe.getDongXe() == null
                                        ? "" : xe.getDongXe() %>
                                </option>
                            <% } %>
                        </select>
                    </div>

                    <!-- CHỌN DỊCH VỤ -->
                    <div class="mb-4">
                        <label class="form-label">
                            <i class="bi bi-wrench-adjustable field-icon"></i>
                            Chọn dịch vụ
                        </label>

                        <select name="maDichVu" class="form-select" required>
                            <option value="">-- Chọn dịch vụ cần thực hiện --</option>

                            <% for (Map<String, Object> dichVu : danhSachDichVu) { %>
                                <option value="<%= dichVu.get("maDichVu") %>">
                                    <%= dichVu.get("tenDichVu") %>
                                </option>
                            <% } %>
                        </select>

                        <div class="field-hint">
                            Vui lòng chọn dịch vụ phù hợp với nhu cầu của bạn.
                        </div>
                    </div>

                    <!-- NGÀY HẸN -->
                    <div class="mb-4">
                        <label class="form-label">
                            <i class="bi bi-calendar-event field-icon"></i>
                            Ngày hẹn
                        </label>

                        <input type="date"
                               name="ngayHen"
                               id="ngayHen"
                               class="form-control"
                               min="<%= ngayMin %>"
                               required>

                        <div class="field-hint">
                            Ngày sớm nhất có thể đặt:
                            <strong><%= ngayMin %></strong>
                        </div>
                    </div>

                    <!-- GIỜ HẸN -->
                    <div class="mb-4">
                        <label class="form-label">
                            <i class="bi bi-clock field-icon"></i>
                            Giờ hẹn
                        </label>

                        <input type="time"
                               name="gioHen"
                               id="gioHen"
                               class="form-control"
                               min="07:00"
                               max="17:00"
                               required>

                        <div id="thongBaoGio" class="field-hint">
                            Vui lòng chọn giờ từ 07:00 đến 17:00.
                        </div>
                    </div>

                    <!-- NỘI DUNG -->
                    <div class="mb-4">
                        <label class="form-label">
                            <i class="bi bi-chat-left-text field-icon"></i>
                            Nội dung yêu cầu sửa chữa / bảo dưỡng
                        </label>

                        <textarea name="noiDung"
                                  class="form-control"
                                  rows="4"
                                  placeholder="Ví dụ: Xe có tiếng kêu khi phanh, cần thay dầu..."
                                  required></textarea>
                    </div>

                    <!-- SUBMIT -->
                    <button type="submit" class="btn btn-booking">
                        <i class="bi bi-calendar-check me-2"></i>
                        GỬI YÊU CẦU ĐẶT LỊCH
                    </button>

                </form>

            <% } %>

            <div class="text-center">
                <a href="<%= request.getContextPath() %>/index.jsp"
                   class="back-link">
                    <i class="bi bi-arrow-left me-1"></i>
                    Quay lại trang chủ
                </a>
            </div>

        </div>
    </div>
</div>

<!-- JAVASCRIPT -->
<script>
    const ngayHen = document.getElementById("ngayHen");
    const gioHen = document.getElementById("gioHen");
    const formDatLich = document.getElementById("formDatLich");
    const thongBaoGio = document.getElementById("thongBaoGio");

    // THỜI ĐIỂM TỐI THIỂU DO MÁY CHỦ CUNG CẤP
    const mocThoiGian = "<%= thoiGianMin %>";
    const [phanNgay, phanGio] = mocThoiGian.split("T");
    const [nam, thang, ngay] = phanNgay.split("-").map(Number);
    const [gio, phut, giay] = phanGio.split(":").map(Number);

    const thoiGianToiThieu = new Date(
        nam, thang - 1, ngay, gio, phut, giay
    );

    function capNhatGioToiThieu() {
        if (!ngayHen || !gioHen || !thongBaoGio) {
            return;
        }

        const ngayDuocChon = ngayHen.value;

        gioHen.min = "07:00";
        gioHen.max = "17:00";

        if (!ngayDuocChon) {
            thongBaoGio.textContent =
                "Vui lòng chọn ngày hẹn trước.";
            return;
        }

        if (ngayDuocChon === phanNgay) {
            let tongPhut = gio * 60 + phut;

            if (giay > 0) {
                tongPhut++;
            }

            let gioMin = Math.floor(tongPhut / 60);
            let phutMin = tongPhut % 60;

            const gioToiThieu =
                String(gioMin).padStart(2, "0") + ":" +
                String(phutMin).padStart(2, "0");

            if (gioToiThieu > "07:00") {
                gioHen.min = gioToiThieu;
            }

            if (gioHen.min > "17:00") {
                thongBaoGio.textContent =
                    "Ngày này không còn khung giờ phù hợp. Vui lòng chọn ngày tiếp theo.";
            } else {
                thongBaoGio.textContent =
                    "Ngày này chỉ được đặt từ " + gioHen.min +
                    " đến 17:00 (đồng thời phải đủ 24 giờ).";
            }

        } else {
            thongBaoGio.textContent =
                "Bạn có thể chọn giờ từ 07:00 đến 17:00.";
        }

        if (gioHen.value &&
            (gioHen.value < gioHen.min || gioHen.value > gioHen.max)) {
            gioHen.value = "";
        }
    }

    if (ngayHen && gioHen && formDatLich) {

        ngayHen.addEventListener("change", capNhatGioToiThieu);

        formDatLich.addEventListener("submit", function(event) {

            if (!ngayHen.value || !gioHen.value) {
                return;
            }

            const [namChon, thangChon, ngayChon] =
                ngayHen.value.split("-").map(Number);

            const [gioChon, phutChon] =
                gioHen.value.split(":").map(Number);

            const thoiGianChon = new Date(
                namChon,
                thangChon - 1,
                ngayChon,
                gioChon,
                phutChon,
                0
            );

            if (thoiGianChon.getTime() <
                thoiGianToiThieu.getTime()) {

                event.preventDefault();
                alert("Lịch hẹn phải được đặt trước ít nhất 24 giờ!");
                return;
            }

            if (gioHen.value < "07:00" ||
                gioHen.value > "17:00") {

                event.preventDefault();
                alert("Giờ hẹn phải nằm trong khoảng 07:00 - 17:00!");
            }
        });

        capNhatGioToiThieu();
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


</div>
</body>
</html>

