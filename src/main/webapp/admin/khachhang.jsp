<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.gara.Model.KhachHang" %>
<%
    String ctx = request.getContextPath();
    List<KhachHang> danhSach = (List<KhachHang>) request.getAttribute("danhSachKhachHang");
    String tuKhoa = request.getAttribute("tuKhoa") == null ? "" : String.valueOf(request.getAttribute("tuKhoa"));
    if (danhSach == null) danhSach = new java.util.ArrayList<KhachHang>();
%>
<%!
    private String esc(Object value) {
        if (value == null) return "";
        return String.valueOf(value).replace("&","&amp;").replace("<","&lt;")
            .replace(">","&gt;").replace("\"","&quot;").replace("'","&#39;");
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Quản lý khách hàng - FastAuto</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{--navy:#101d32;--orange:#f58220;--bg:#f3f6fb;--muted:#7b8798}
*{box-sizing:border-box}body{margin:0;background:var(--bg);font-family:'Be Vietnam Pro',sans-serif;color:#172b4d}
.main{margin-left:245px;padding:30px;min-height:100vh}.heading{display:flex;justify-content:space-between;align-items:center;gap:15px;margin-bottom:24px}
h1{font-size:24px;font-weight:800;margin:0}.sub{font-size:12px;color:var(--muted);margin-top:7px}
.home-btn{display:inline-flex;gap:8px;align-items:center;text-decoration:none;background:#fff;border:1px solid #dce3ed;border-radius:10px;padding:11px 15px;color:var(--navy);font-size:12px;font-weight:600}
.panel{background:#fff;border-radius:16px;padding:24px;box-shadow:0 5px 20px rgba(16,29,50,.05)}
.search{display:flex;gap:10px;max-width:620px}.search input{font-size:13px;border-radius:9px;padding:11px 13px;border:1px solid #e1e7ef}
.btn-orange{background:var(--orange);color:white;border:0;border-radius:9px;padding:11px 18px;font-size:12px;font-weight:700}
.table{margin-top:20px}.table th{font-size:10px;color:#718096;background:#f6f8fb;padding:14px;border:0}.table td{font-size:12px;padding:14px;vertical-align:middle}
@media(max-width:768px){.main{margin-left:0;padding:20px 15px}.heading{align-items:flex-start;flex-direction:column}}
</style>
    <link rel="icon" type="image/svg+xml" href="<%= request.getContextPath() %>/images/fastauto-wheel.svg">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/fastauto.css">
<%@ include file="/WEB-INF/includes/sidebar-head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/includes/sidebar.jspf" %>
<main class="main">
 <div class="heading">
  <div><h1>Quản lý khách hàng</h1><p class="sub">Tra cứu và xem thông tin khách hàng đã đăng ký tài khoản.</p></div>
  <a class="home-btn" href="<%=ctx%>/index.jsp"><i class="fa-solid fa-house"></i> Quay lại trang chủ</a>
 </div>
 <section class="panel">
  <h5 class="fw-bold mb-1">Danh sách khách hàng</h5>
  <p class="sub mb-3">Nhập mã khách hàng, họ tên, số điện thoại hoặc email để tìm kiếm.</p>
  <form class="search" method="get" action="<%=ctx%>/admin/khachhang">
   <input class="form-control" type="text" name="tuKhoa" value="<%=esc(tuKhoa)%>" placeholder="Nhập thông tin cần tìm...">
   <button class="btn-orange" type="submit"><i class="fa-solid fa-magnifying-glass me-1"></i> Tìm kiếm</button>
   <a class="home-btn" href="<%=ctx%>/admin/khachhang">Làm mới</a>
  </form>
  <div class="table-responsive">
   <table class="table table-hover align-middle">
    <thead><tr><th>MÃ KH</th><th>HỌ TÊN</th><th>SỐ ĐIỆN THOẠI</th><th>EMAIL</th><th>ĐỊA CHỈ</th></tr></thead>
    <tbody>
    <% if (!danhSach.isEmpty()) { for (KhachHang kh : danhSach) { %>
     <tr><td><%=kh.getMaKhachHang()%></td><td class="fw-semibold"><%=esc(kh.getHoTen())%></td><td><%=esc(kh.getSoDienThoai())%></td><td><%=esc(kh.getEmail())%></td><td><%=esc(kh.getDiaChi())%></td></tr>
    <% } } else { %>
     <tr><td colspan="5" class="text-center text-muted py-4">Không tìm thấy khách hàng phù hợp.</td></tr>
    <% } %>
    </tbody>
   </table>
  </div>
 </section>
</main>
</body>
</html>


