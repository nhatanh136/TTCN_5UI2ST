```jsp
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Đăng nhập - Gara Ô tô</title>

    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <!-- Font Awesome -->
    <link rel="stylesheet"
          href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

    <!-- Animate.css -->
    <link rel="stylesheet"
          href="https://cdnjs.cloudflare.com/ajax/libs/animate.css/4.1.1/animate.min.css">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
    margin: 0;
    min-height: 100vh;

    background:
        radial-gradient(
            circle at 8% 15%,
            rgba(31, 139, 230, 0.30),
            transparent 38%
        ),
        radial-gradient(
            circle at 92% 82%,
            rgba(255, 140, 50, 0.20),
            transparent 36%
        ),
        radial-gradient(
            circle at 82% 8%,
            rgba(53, 112, 205, 0.22),
            transparent 30%
        ),
        linear-gradient(
            135deg,
            #061426 0%,
            #102b49 48%,
            #071629 100%
        );

    background-attachment: fixed;
    font-family: 'Segoe UI', Arial, sans-serif;
    display: flex;
    align-items: center;
    justify-content: center;
    padding: 30px 15px;
    position: relative;
    overflow-x: hidden;
}

       .main-container {
    width: 100%;
    max-width: 1100px;
    min-height: 650px;

    display: flex;
    background: white;

    border: 1px solid rgba(255, 255, 255, 0.72);
    border-radius: 22px;
    overflow: hidden;

    position: relative;
    z-index: 1;

    box-shadow:
        0 30px 85px rgba(0, 0, 0, 0.38),
        0 0 0 8px rgba(255, 255, 255, 0.035),
        0 0 45px rgba(35, 133, 220, 0.16);
}

        /* BÊN TRÁI */
        .brand-panel {
    width: 43%;

    background:
        linear-gradient(
            90deg,
            rgba(7, 18, 34, 0.82) 0%,
            rgba(9, 27, 48, 0.55) 52%,
            rgba(9, 27, 48, 0.25) 100%
        ),
        url("<%= request.getContextPath() %>/images/bmw-m4-competition.jpg");

    background-size: cover;
    background-position: center center;
    background-repeat: no-repeat;

    color: white;
    padding: 55px 40px;

    display: flex;
    flex-direction: column;
    justify-content: space-between;

    position: relative;
    overflow: hidden;
}

        /* Ảnh BMW là điểm nhấn chính, không dùng vòng trang trí chồng lên ảnh. */
        .brand-panel::before,
        .brand-panel::after {
            display: none;
        }

        .brand-content {
            position: relative;
            z-index: 1;
        }

        .brand-logo {
            display: flex;
            align-items: center;
            gap: 13px;
            margin-bottom: 65px;
        }

        .logo-icon {
            width: 55px;
            height: 55px;
            background: #ff8c32;
            color: white;
            border-radius: 15px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 26px;
        }

        .brand-logo h3 {
            font-size: 23px;
            font-weight: 800;
            margin: 0;
            letter-spacing: 1px;
        }

        .brand-logo span {
            font-size: 11px;
            color: #c5d5e8;
            letter-spacing: 2px;
        }

        .brand-title {
            font-size: 35px;
            line-height: 1.3;
            font-weight: 800;
            margin-bottom: 20px;
        }

        .brand-title span {
            color: #ff9b4a;
        }

        .brand-description {
            color: #cbd9e8;
            font-size: 15px;
            line-height: 1.8;
            margin-bottom: 35px;
        }

        .feature-item {
            display: flex;
            align-items: center;
            gap: 13px;
            margin-bottom: 20px;
            color: #e4edf7;
            font-size: 14px;
        }

        .feature-item i {
            color: #ff9b4a;
            font-size: 17px;
            width: 23px;
        }

        .brand-footer {
            position: relative;
            z-index: 1;
            color: #a9bfd6;
            font-size: 12px;
            margin-top: 40px;
        }

        /* BÊN PHẢI */
        .form-panel {
            width: 57%;
            padding: 45px 55px;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        .form-heading {
            margin-bottom: 25px;
        }

        .form-heading h2 {
            color: #172b4d;
            font-weight: 800;
            font-size: 29px;
            margin-bottom: 8px;
        }

        .form-heading p {
            color: #7a8798;
            font-size: 14px;
            margin: 0;
        }

        /* TAB */
        .nav-tabs {
            border: none;
            background: #f1f4f8;
            border-radius: 10px;
            padding: 5px;
            margin-bottom: 25px !important;
        }

        .nav-tabs .nav-item {
            flex: 1;
        }

        .nav-tabs .nav-link {
            width: 100%;
            border: none;
            border-radius: 8px;
            color: #65748a;
            font-weight: 700;
            padding: 11px;
            transition: 0.3s;
        }

        .nav-tabs .nav-link.active {
            background: white;
            color: #1769aa;
            box-shadow: 0 3px 10px rgba(0,0,0,0.07);
        }

        /* INPUT */
        .form-label {
            color: #34445b;
            font-size: 13px;
            font-weight: 700;
            margin-bottom: 8px;
        }

        .input-group-custom {
            position: relative;
            margin-bottom: 19px;
        }

        .input-group-custom > i {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: #8b9aad;
            z-index: 3;
        }

        .input-group-custom .form-control {
            height: 48px;
            border: 1px solid #dce3ec;
            border-radius: 9px !important;
            padding-left: 43px;
            padding-right: 45px;
            font-size: 14px;
            box-shadow: none;
        }

        .input-group-custom .form-control:focus {
            border-color: #2684c7;
            box-shadow: 0 0 0 3px rgba(38,132,199,0.10);
        }

        .toggle-password {
            position: absolute;
            right: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: #8290a2;
            cursor: pointer;
            z-index: 4;
        }

        /* BUTTON */
        .btn-main {
            width: 100%;
            height: 49px;
            border: none;
            border-radius: 9px;
            background: linear-gradient(135deg, #1769aa, #104b7e);
            color: white;
            font-weight: 700;
            font-size: 15px;
            transition: 0.3s;
            box-shadow: 0 5px 15px rgba(23,105,170,0.20);
        }

        .btn-main:hover {
            background: linear-gradient(135deg, #ff963f, #ed741b);
            transform: translateY(-2px);
            box-shadow: 0 7px 18px rgba(237,116,27,0.25);
            color: white;
        }

        .login-footer {
            font-size: 12px;
            color: #9aa5b4;
            margin-top: 30px;
        }

        .login-footer i {
            color: #ed812e;
        }

        .alert {
            font-size: 13px;
            border-radius: 9px;
        }

        /* RESPONSIVE */
        @media (max-width: 850px) {
            .brand-panel {
                width: 38%;
                padding: 40px 25px;
            }

            .form-panel {
                width: 62%;
                padding: 40px 30px;
            }

            .brand-title {
                font-size: 28px;
            }
        }

        @media (max-width: 650px) {
            body {
                padding: 15px;
                align-items: flex-start;
            }

            .main-container {
                max-width: 480px;
                min-height: auto;
                flex-direction: column;
            }

            /* Trên điện thoại, ảnh BMW hiển thị thành phần banner phía trên. */
            .brand-panel {
                display: flex;
                width: 100%;
                min-height: 225px;
                padding: 24px 25px;
                background-position: center 55%;
            }

            .brand-logo {
                margin-bottom: 18px;
            }

            .logo-icon {
                width: 45px;
                height: 45px;
                font-size: 21px;
            }

            .brand-logo h3 {
                font-size: 19px;
            }

            .brand-title {
                font-size: 25px;
                line-height: 1.2;
                margin-bottom: 8px;
            }

            .brand-description {
                font-size: 12px;
                line-height: 1.5;
                margin-bottom: 0;
            }

            .feature-item,
            .brand-footer {
                display: none;
            }

            .form-panel {
                width: 100%;
                padding: 30px 25px;
            }
        }
    </style>
</head>

<body>

<%
    String loi = (String) request.getAttribute("error");
    String thongBao = (String) request.getAttribute("thongBao");

    String dangKy = request.getParameter("dangKy");

    boolean dangKyThanhCong = "thanhcong".equals(dangKy);

    boolean hienTabDangKy = dangKyThanhCong
            || request.getAttribute("loiDangKy") != null;
%>

<div class="main-container animate__animated animate__fadeIn">

    <!-- BÊN TRÁI: GIỚI THIỆU -->
    <div class="brand-panel">

        <div class="brand-content">

            <div class="brand-logo">
                <div class="logo-icon">
                    <i class="fa-solid fa-car-side"></i>
                </div>

                <div>
                    <h3>GARA Ô TÔ</h3>
                    <span>GARAGE MANAGEMENT SYSTEM</span>
                </div>
            </div>

            <h1 class="brand-title">
                Chăm sóc xe của bạn
                <span>tận tâm hơn.</span>
            </h1>

            <p class="brand-description">
                Hệ thống quản lý sửa chữa và bảo dưỡng ô tô,
                giúp khách hàng dễ dàng đặt lịch và theo dõi
                quá trình chăm sóc xe.
            </p>

            <div class="feature-item">
                <i class="fa-solid fa-calendar-check"></i>
                <span>Đặt lịch sửa chữa trực tuyến</span>
            </div>

            <div class="feature-item">
                <i class="fa-solid fa-screwdriver-wrench"></i>
                <span>Quản lý dịch vụ và sửa chữa</span>
            </div>

            <div class="feature-item">
                <i class="fa-solid fa-shield-halved"></i>
                <span>Quản lý thông tin an toàn</span>
            </div>

        </div>

        <div class="brand-footer">
            © 2026 Gara Ô tô - Hệ thống quản lý gara
        </div>

    </div>


    <!-- BÊN PHẢI: ĐĂNG NHẬP / ĐĂNG KÝ -->
    <div class="form-panel">

        <div class="form-heading">
            <h2>Chào mừng bạn!</h2>
            <p>Vui lòng đăng nhập hoặc tạo tài khoản để tiếp tục.</p>
        </div>

        <% if (loi != null) { %>
            <div class="alert alert-danger text-center">
                <i class="fa-solid fa-circle-exclamation me-2"></i>
                <%= loi %>
            </div>
        <% } %>

        <% if (thongBao != null) { %>
            <div class="alert alert-success text-center">
                <i class="fa-solid fa-circle-check me-2"></i>
                <%= thongBao %>
            </div>
        <% } %>

        <% if (dangKyThanhCong) { %>
            <div class="alert alert-success text-center">
                <i class="fa-solid fa-circle-check me-2"></i>
                Đăng ký thành công! Bạn có thể đăng nhập.
            </div>
        <% } %>


        <!-- TAB -->
        <ul class="nav nav-tabs nav-fill" role="tablist">

            <li class="nav-item">
                <button class="nav-link <%= !hienTabDangKy ? "active" : "" %>"
                        data-bs-toggle="tab"
                        data-bs-target="#tabLogin"
                        type="button">
                    <i class="fa-solid fa-right-to-bracket me-2"></i>
                    Đăng nhập
                </button>
            </li>

            <li class="nav-item">
                <button class="nav-link <%= hienTabDangKy ? "active" : "" %>"
                        data-bs-toggle="tab"
                        data-bs-target="#tabRegister"
                        type="button">
                    <i class="fa-solid fa-user-plus me-2"></i>
                    Tạo tài khoản
                </button>
            </li>

        </ul>


        <div class="tab-content">

            <!-- ĐĂNG NHẬP -->
            <div class="tab-pane fade <%= !hienTabDangKy ? "show active" : "" %>"
                 id="tabLogin">

                <form action="${pageContext.request.contextPath}/login"
                      method="post">

                    <div class="mb-3">
                        <label class="form-label">Tên đăng nhập</label>

                        <div class="input-group-custom">
                            <i class="fa-solid fa-user"></i>

                            <input type="text"
                                   name="tenDangNhap"
                                   class="form-control"
                                   placeholder="Nhập tên đăng nhập"
                                   autocomplete="username"
                                   required>
                        </div>
                    </div>

                    <div class="mb-4">
                        <label class="form-label">Mật khẩu</label>

                        <div class="input-group-custom">
                            <i class="fa-solid fa-lock"></i>

                            <input type="password"
                                   name="matKhau"
                                   id="matKhauLogin"
                                   class="form-control"
                                   placeholder="Nhập mật khẩu"
                                   autocomplete="current-password"
                                   required>

                            <i class="fa-solid fa-eye toggle-password"
                               onclick="togglePassword('matKhauLogin', this)"></i>
                        </div>
                    </div>

                    <button type="submit" class="btn-main">
                        Đăng nhập
                        <i class="fa-solid fa-arrow-right ms-2"></i>
                    </button>

                </form>

            </div>


            <!-- ĐĂNG KÝ -->
            <div class="tab-pane fade <%= hienTabDangKy ? "show active" : "" %>"
                 id="tabRegister">

                <form action="${pageContext.request.contextPath}/register"
                      method="post"
                      onsubmit="return kiemTraMatKhau()">

                    <div class="mb-3">
                        <label class="form-label">Họ tên</label>

                        <div class="input-group-custom">
                            <i class="fa-solid fa-user"></i>

                            <input type="text"
                                   name="hoTen"
                                   class="form-control"
                                   maxlength="100"
                                   placeholder="Nhập họ và tên"
                                   required>
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Số điện thoại</label>

                        <div class="input-group-custom">
                            <i class="fa-solid fa-phone"></i>

                            <input type="tel"
                                   name="soDienThoai"
                                   class="form-control"
                                   maxlength="15"
                                   pattern="[0-9]{9,15}"
                                   placeholder="Nhập số điện thoại"
                                   required>
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Email</label>

                        <div class="input-group-custom">
                            <i class="fa-solid fa-envelope"></i>

                            <input type="email"
                                   name="email"
                                   class="form-control"
                                   maxlength="100"
                                   placeholder="Nhập email"
                                   required>
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Địa chỉ</label>

                        <div class="input-group-custom">
                            <i class="fa-solid fa-location-dot"></i>

                            <input type="text"
                                   name="diaChi"
                                   class="form-control"
                                   maxlength="255"
                                   placeholder="Nhập địa chỉ"
                                   required>
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Tên đăng nhập</label>

                        <div class="input-group-custom">
                            <i class="fa-solid fa-user"></i>

                            <input type="text"
                                   name="tenDangNhap"
                                   class="form-control"
                                   maxlength="50"
                                   placeholder="Tạo tên đăng nhập"
                                   autocomplete="username"
                                   required>
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Mật khẩu</label>

                        <div class="input-group-custom">
                            <i class="fa-solid fa-lock"></i>

                            <input type="password"
                                   name="matKhau"
                                   id="matKhau"
                                   class="form-control"
                                   minlength="6"
                                   placeholder="Tạo mật khẩu"
                                   autocomplete="new-password"
                                   required>

                            <i class="fa-solid fa-eye toggle-password"
                               onclick="togglePassword('matKhau', this)"></i>
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Xác nhận mật khẩu</label>

                        <div class="input-group-custom">
                            <i class="fa-solid fa-lock"></i>

                            <input type="password"
                                   name="xacNhanMatKhau"
                                   id="xacNhanMatKhau"
                                   class="form-control"
                                   minlength="6"
                                   placeholder="Nhập lại mật khẩu"
                                   autocomplete="new-password"
                                   required>

                            <i class="fa-solid fa-eye toggle-password"
                               onclick="togglePassword('xacNhanMatKhau', this)"></i>
                        </div>
                    </div>

                    <div id="loiMatKhau" class="text-danger small mb-3"></div>

                    <button type="submit" class="btn-main">
                        Tạo tài khoản
                        <i class="fa-solid fa-arrow-right ms-2"></i>
                    </button>

                </form>

            </div>

        </div>


        <div class="text-center login-footer">
            <i class="fa-solid fa-car-side me-1"></i>
            Hệ thống quản lý sửa chữa và bảo dưỡng ô tô
        </div>

    </div>

</div>


<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<script>

    // HIỆN / ẨN MẬT KHẨU
    function togglePassword(id, icon) {

        const input = document.getElementById(id);

        if (input.type === "password") {
            input.type = "text";
            icon.classList.remove("fa-eye");
            icon.classList.add("fa-eye-slash");
        } else {
            input.type = "password";
            icon.classList.remove("fa-eye-slash");
            icon.classList.add("fa-eye");
        }
    }


    // KIỂM TRA MẬT KHẨU ĐĂNG KÝ
    function kiemTraMatKhau() {

        const mk = document.getElementById("matKhau").value;
        const xacNhan = document.getElementById("xacNhanMatKhau").value;

        const loi = document.getElementById("loiMatKhau");

        if (mk.length < 6) {
            loi.innerText = "Mật khẩu phải có ít nhất 6 ký tự!";
            return false;
        }

        if (mk !== xacNhan) {
            loi.innerText = "Mật khẩu xác nhận không khớp!";
            return false;
        }

        loi.innerText = "";
        return true;
    }

</script>

</body>
</html>
```