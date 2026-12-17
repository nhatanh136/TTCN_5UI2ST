
package com.gara.servlet;

import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.net.URLEncoder;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

import com.gara.Dao.PhuTungDAO;

@WebServlet(urlPatterns = {
    "/nhanvien/kho-phutung",
    "/admin/kho-phutung"
})
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 5 * 1024 * 1024,
    maxRequestSize = 6 * 1024 * 1024
)
public class PhuTungServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private static final int MAX_DONG_EXCEL = 500;
    private static final String SESSION_PREVIEW =
            "phuTungExcelPreview";

    private final PhuTungDAO phuTungDAO = new PhuTungDAO();

    // =========================================
    // KIỂM TRA QUYỀN
    // =========================================

    private boolean laAdmin(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        return session != null
                && "Admin".equalsIgnoreCase(
                    String.valueOf(session.getAttribute("vaiTro"))
                );
    }

    private boolean dungVaiTro(
            HttpServletRequest request,
            HttpServletResponse response,
            boolean yeuCauAdmin
    ) throws IOException {

        HttpSession session = request.getSession(false);

        if (session == null
                || session.getAttribute("maTaiKhoan") == null) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp"
            );

            return false;
        }

        String vaiTro = String.valueOf(
            session.getAttribute("vaiTro")
        );

        boolean admin = "Admin".equalsIgnoreCase(vaiTro);
        boolean nhanVien = "NhanVien".equalsIgnoreCase(vaiTro);

        if (yeuCauAdmin && !admin) {

            response.sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "Chỉ quản trị viên mới được thực hiện chức năng này."
            );

            return false;
        }

        if (!yeuCauAdmin && !admin && !nhanVien) {

            response.sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "Bạn không có quyền truy cập chức năng này."
            );

            return false;
        }

        return true;
    }

    private String getDuongDan(HttpServletRequest request) {

        if (laAdmin(request)) {
            return request.getContextPath() + "/admin/kho-phutung";
        }

        return request.getContextPath() + "/nhanvien/kho-phutung";
    }

    private String maHoa(String noiDung) throws IOException {
        return URLEncoder.encode(noiDung, "UTF-8");
    }

    private void chuyenHuongThanhCong(
            HttpServletRequest request,
            HttpServletResponse response,
            String thongBao
    ) throws IOException {

        response.sendRedirect(
            getDuongDan(request)
            + "?thanhCong=" + maHoa(thongBao)
        );
    }

    private void chuyenHuongLoi(
            HttpServletRequest request,
            HttpServletResponse response,
            String thongBao
    ) throws IOException {

        response.sendRedirect(
            getDuongDan(request)
            + "?loi=" + maHoa(thongBao)
        );
    }

    // =========================================
    // GET
    // =========================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        boolean adminRoute = request.getServletPath()
                .startsWith("/admin/");

        if (!dungVaiTro(request, response, adminRoute)) {
            return;
        }

        // Admin tải file Excel mẫu.
        if ("1".equals(request.getParameter("taiMauExcel"))) {

            if (!laAdmin(request)) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }

            taiMauExcel(response);
            return;
        }

        try {

            String tuKhoa = request.getParameter("tuKhoa");

            List<Map<String, Object>> danhSach =
                    phuTungDAO.getDanhSachPhuTung(tuKhoa);

            int tongSo = danhSach.size();
            int conHang = 0;
            int sapHet = 0;
            int hetHang = 0;

            for (Map<String, Object> item : danhSach) {

                int soLuong = ((Number) item.get("soLuongTon"))
                        .intValue();

                if (soLuong == 0) {
                    hetHang++;
                } else if (soLuong <= 5) {
                    sapHet++;
                } else {
                    conHang++;
                }
            }

            request.setAttribute("danhSachPhuTung", danhSach);
            request.setAttribute(
                "tuKhoa",
                tuKhoa == null ? "" : tuKhoa
            );

            request.setAttribute("tongSo", tongSo);
            request.setAttribute("conHang", conHang);
            request.setAttribute("sapHet", sapHet);
            request.setAttribute("hetHang", hetHang);
            request.setAttribute("laAdmin", laAdmin(request));

            // Đưa dữ liệu xem trước Excel từ Session sang JSP.
            HttpSession session = request.getSession(false);

            if (session != null) {

                Object preview = session.getAttribute(SESSION_PREVIEW);

                if (preview instanceof Map) {

                    Map<String, Object> duLieu =
                            (Map<String, Object>) preview;

                    request.setAttribute(
                        "xemTruocExcel",
                        true
                    );

                    request.setAttribute(
                        "danhSachXemTruocExcel",
                        duLieu.get("danhSachXemTruoc")
                    );

                    request.setAttribute(
                        "tokenExcel",
                        duLieu.get("token")
                    );

                    request.setAttribute(
                        "soDongHopLeExcel",
                        duLieu.get("soDongHopLe")
                    );

                    request.setAttribute(
                        "soDongLoiExcel",
                        duLieu.get("soDongLoi")
                    );
                }
            }

            request.getRequestDispatcher(
                "/WEB-INF/views/kho_phutung.jsp"
            ).forward(request, response);

        } catch (SQLException e) {

            throw new ServletException(
                "Không thể tải danh sách phụ tùng.",
                e
            );
        }
    }

    // =========================================
    // TẠO FILE EXCEL MẪU
    // =========================================

    private void taiMauExcel(HttpServletResponse response)
            throws IOException {

        response.reset();

        response.setContentType(
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
        );

        response.setHeader(
            "Content-Disposition",
            "attachment; filename=\"Mau_Nhap_Phu_Tung.xlsx\""
        );

        try (Workbook workbook = new XSSFWorkbook()) {

            Sheet sheet = workbook.createSheet("Danh sach phu tung");

            Row header = sheet.createRow(0);

            header.createCell(0).setCellValue("Tên phụ tùng");
            header.createCell(1).setCellValue("Đơn vị tính");
            header.createCell(2).setCellValue("Đơn giá");
            header.createCell(3).setCellValue("Số lượng tồn");

            Row example = sheet.createRow(1);

            example.createCell(0).setCellValue("Lọc dầu động cơ");
            example.createCell(1).setCellValue("Cái");
            example.createCell(2).setCellValue(150000);
            example.createCell(3).setCellValue(20);

            for (int i = 0; i < 4; i++) {
                sheet.autoSizeColumn(i);
            }

            workbook.write(response.getOutputStream());
        }
    }

    // =========================================
    // POST
    // =========================================

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // Tất cả thao tác thay đổi kho đều cần quyền Admin.
        if (!dungVaiTro(request, response, true)) {
            return;
        }

        String hanhDong = request.getParameter("hanhDong");

        try {

            if (hanhDong == null || hanhDong.trim().isEmpty()) {
                throw new IllegalArgumentException(
                    "Không xác định được thao tác."
                );
            }

            switch (hanhDong) {

                case "them": {

                    String ten = layChuoi(request, "tenPhuTung");
                    String donVi = layChuoi(request, "donViTinh");
                    BigDecimal donGia = layDonGia(request);
                    int soLuong = laySoLuong(request, "soLuongTon");

                    phuTungDAO.themPhuTung(
                        ten, donVi, donGia, soLuong
                    );

                    chuyenHuongThanhCong(
                        request, response,
                        "Thêm phụ tùng mới thành công!"
                    );

                    break;
                }

                case "capNhat": {

                    int ma = layMa(request);
                    String ten = layChuoi(request, "tenPhuTung");
                    String donVi = layChuoi(request, "donViTinh");
                    BigDecimal donGia = layDonGia(request);

                    boolean thanhCong =
                        phuTungDAO.capNhatPhuTung(
                            ma, ten, donVi, donGia
                        );

                    if (!thanhCong) {
                        throw new IllegalArgumentException(
                            "Không tìm thấy phụ tùng cần cập nhật."
                        );
                    }

                    chuyenHuongThanhCong(
                        request, response,
                        "Cập nhật thông tin phụ tùng thành công!"
                    );

                    break;
                }

                case "nhapKho": {

                    int ma = layMa(request);
                    int soLuong = laySoLuongDuong(
                        request, "soLuongNhap"
                    );

                    boolean thanhCong =
                        phuTungDAO.nhapThemSoLuong(ma, soLuong);

                    if (!thanhCong) {
                        throw new IllegalArgumentException(
                            "Không tìm thấy phụ tùng cần nhập kho."
                        );
                    }

                    chuyenHuongThanhCong(
                        request, response,
                        "Nhập thêm phụ tùng vào kho thành công!"
                    );

                    break;
                }

                case "dieuChinh": {

                    int ma = layMa(request);
                    int soLuong = laySoLuong(
                        request, "soLuongMoi"
                    );

                    boolean thanhCong =
                        phuTungDAO.dieuChinhSoLuongTon(ma, soLuong);

                    if (!thanhCong) {
                        throw new IllegalArgumentException(
                            "Không tìm thấy phụ tùng cần điều chỉnh."
                        );
                    }

                    chuyenHuongThanhCong(
                        request, response,
                        "Điều chỉnh tồn kho thành công!"
                    );

                    break;
                }

                case "xemTruocExcel":

                    xemTruocExcel(request, response);
                    break;

                case "xacNhanExcel":

                    xacNhanExcel(request, response);
                    break;

                case "huyExcel":

                    request.getSession().removeAttribute(
                        SESSION_PREVIEW
                    );

                    chuyenHuongThanhCong(
                        request, response,
                        "Đã hủy thao tác nhập Excel."
                    );

                    break;

                default:

                    throw new IllegalArgumentException(
                        "Thao tác không hợp lệ."
                    );
            }

        } catch (IllegalArgumentException e) {

            chuyenHuongLoi(
                request, response, e.getMessage()
            );

        } catch (SQLException e) {

            throw new ServletException(
                "Lỗi khi cập nhật kho phụ tùng.",
                e
            );

        } catch (Exception e) {

            throw new ServletException(
                "Không thể xử lý dữ liệu Excel.",
                e
            );
        }
    }

    // =========================================
    // XEM TRƯỚC EXCEL
    // =========================================

    private void xemTruocExcel(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws Exception {

        Part file = request.getPart("fileExcel");

        if (file == null || file.getSize() == 0) {
            throw new IllegalArgumentException(
                "Vui lòng chọn file Excel."
            );
        }

        if (file.getSize() > 5L * 1024 * 1024) {
            throw new IllegalArgumentException(
                "File Excel không được vượt quá 5 MB."
            );
        }

        String tenFile = file.getSubmittedFileName();

        if (tenFile == null
                || !tenFile.toLowerCase(Locale.ROOT).endsWith(".xlsx")) {

            throw new IllegalArgumentException(
                "Chỉ chấp nhận file Excel định dạng .xlsx."
            );
        }

        List<Map<String, Object>> danhSachXemTruoc =
                new ArrayList<>();

        List<Map<String, Object>> danhSachHopLe =
                new ArrayList<>();

        Set<String> tenTrongFile = new HashSet<>();

        int soDongHopLe = 0;
        int soDongLoi = 0;

        try (InputStream input = file.getInputStream();
             Workbook workbook = new XSSFWorkbook(input)) {

            if (workbook.getNumberOfSheets() == 0) {
                throw new IllegalArgumentException(
                    "File Excel không có trang tính."
                );
            }

            Sheet sheet = workbook.getSheetAt(0);

            if (sheet.getPhysicalNumberOfRows() == 0) {
                throw new IllegalArgumentException(
                    "File Excel không có dữ liệu."
                );
            }

            DataFormatter formatter = new DataFormatter(
                Locale.US
            );

            Row header = sheet.getRow(0);

            kiemTraTieuDe(header, formatter);

            int soDongDaDoc = 0;

            for (int i = 1; i <= sheet.getLastRowNum(); i++) {

                Row row = sheet.getRow(i);

                if (row == null || dongTrong(row, formatter)) {
                    continue;
                }

                soDongDaDoc++;

                if (soDongDaDoc > MAX_DONG_EXCEL) {
                    throw new IllegalArgumentException(
                        "File Excel vượt quá giới hạn 500 dòng dữ liệu."
                    );
                }

                Map<String, Object> item = new LinkedHashMap<>();

                item.put("soDong", i + 1);

                try {

                    String ten = layGiaTri(row, 0, formatter);
                    String donVi = layGiaTri(row, 1, formatter);

                    BigDecimal donGia = layTienExcel(
                        row.getCell(2), formatter
                    );

                    int soLuong = laySoLuongExcel(
                        row.getCell(3), formatter
                    );

                    if (ten.isEmpty() || ten.length() > 150) {
                        throw new IllegalArgumentException(
                            "Tên phụ tùng không được trống hoặc vượt 150 ký tự."
                        );
                    }

                    if (donVi.isEmpty() || donVi.length() > 30) {
                        throw new IllegalArgumentException(
                            "Đơn vị tính không được trống hoặc vượt 30 ký tự."
                        );
                    }

                    if (donGia.compareTo(BigDecimal.ZERO) < 0
                            || donGia.precision() - donGia.scale() > 10
                            || donGia.scale() > 2) {

                        throw new IllegalArgumentException(
                            "Đơn giá không hợp lệ (tối đa 2 chữ số thập phân)."
                        );
                    }

                    if (soLuong < 0) {
                        throw new IllegalArgumentException(
                            "Số lượng tồn không được âm."
                        );
                    }

                    String tenChuanHoa =
                        ten.trim().toLowerCase(Locale.ROOT);

                    if (!tenTrongFile.add(tenChuanHoa)) {
                        throw new IllegalArgumentException(
                            "Tên phụ tùng bị trùng trong file Excel."
                        );
                    }

                    if (phuTungDAO.tenPhuTungDaTonTai(ten)) {
                        throw new IllegalArgumentException(
                            "Tên phụ tùng đã tồn tại trong kho."
                        );
                    }

                    item.put("tenPhuTung", ten.trim());
                    item.put("donViTinh", donVi.trim());
                    item.put("donGia", donGia);
                    item.put("soLuongTon", soLuong);
                    item.put("trangThai", "Hợp lệ");
                    item.put("lyDo", "");

                    Map<String, Object> duLieuLuu =
                        new LinkedHashMap<>();

                    duLieuLuu.put("tenPhuTung", ten.trim());
                    duLieuLuu.put("donViTinh", donVi.trim());
                    duLieuLuu.put("donGia", donGia);
                    duLieuLuu.put("soLuongTon", soLuong);

                    danhSachHopLe.add(duLieuLuu);

                    soDongHopLe++;

                } catch (IllegalArgumentException e) {

                    item.put("trangThai", "Bỏ qua");
                    item.put("lyDo", e.getMessage());

                    soDongLoi++;
                }

                danhSachXemTruoc.add(item);
            }

            if (danhSachXemTruoc.isEmpty()) {
                throw new IllegalArgumentException(
                    "Không tìm thấy dòng dữ liệu nào trong file."
                );
            }
        }

        Map<String, Object> duLieuPreview =
                new LinkedHashMap<>();

        duLieuPreview.put(
            "danhSachXemTruoc",
            danhSachXemTruoc
        );

        duLieuPreview.put(
            "danhSachHopLe",
            danhSachHopLe
        );

        duLieuPreview.put(
            "soDongHopLe",
            soDongHopLe
        );

        duLieuPreview.put(
            "soDongLoi",
            soDongLoi
        );

        duLieuPreview.put(
            "token",
            UUID.randomUUID().toString()
        );

        request.getSession().setAttribute(
            SESSION_PREVIEW,
            duLieuPreview
        );

        response.sendRedirect(getDuongDan(request));
    }

    // =========================================
    // XÁC NHẬN NHẬP EXCEL
    // =========================================

    @SuppressWarnings("unchecked")
    private void xacNhanExcel(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws Exception {

        HttpSession session = request.getSession(false);

        if (session == null) {
            throw new IllegalArgumentException(
                "Phiên xem trước đã hết hạn. Vui lòng tải lại file."
            );
        }

        Object object = session.getAttribute(SESSION_PREVIEW);

        if (!(object instanceof Map)) {
            throw new IllegalArgumentException(
                "Không tìm thấy dữ liệu xem trước Excel."
            );
        }

        Map<String, Object> preview =
                (Map<String, Object>) object;

        String tokenGui = request.getParameter("tokenExcel");
        String tokenLuu = String.valueOf(preview.get("token"));

        if (tokenGui == null || !tokenLuu.equals(tokenGui)) {
            throw new IllegalArgumentException(
                "Mã xác nhận không hợp lệ. Vui lòng xem trước lại file."
            );
        }

        List<Map<String, Object>> danhSachHopLe =
            (List<Map<String, Object>>) preview.get("danhSachHopLe");

        if (danhSachHopLe == null || danhSachHopLe.isEmpty()) {
            throw new IllegalArgumentException(
                "Không có dòng dữ liệu hợp lệ để nhập kho."
            );
        }

        // Xóa dữ liệu xem trước trước khi ghi để tránh gửi lặp.
        session.removeAttribute(SESSION_PREVIEW);

        Map<String, Integer> ketQua =
            phuTungDAO.nhapHangLoat(danhSachHopLe);

        int thanhCong = ketQua.get("thanhCong");
        int boQua = ketQua.get("boQua");

        chuyenHuongThanhCong(
            request,
            response,
            "Nhập Excel hoàn tất: "
            + thanhCong + " phụ tùng được thêm, "
            + boQua + " dòng bị bỏ qua."
        );
    }

    // =========================================
    // ĐỌC VÀ KIỂM TRA Ô EXCEL
    // =========================================

    private void kiemTraTieuDe(
            Row header,
            DataFormatter formatter
    ) {

        String[] tieuDe = {
            "Tên phụ tùng",
            "Đơn vị tính",
            "Đơn giá",
            "Số lượng tồn"
        };

        if (header == null) {
            throw new IllegalArgumentException(
                "File Excel thiếu dòng tiêu đề."
            );
        }

        for (int i = 0; i < tieuDe.length; i++) {

            String giaTri = layGiaTri(
                header, i, formatter
            );

            if (!tieuDe[i].equalsIgnoreCase(giaTri.trim())) {
                throw new IllegalArgumentException(
                    "Tiêu đề Excel không đúng mẫu. "
                    + "Vui lòng tải file mẫu của hệ thống."
                );
            }
        }
    }

    private String layGiaTri(
            Row row,
            int cot,
            DataFormatter formatter
    ) {

        Cell cell = row.getCell(cot);

        if (cell == null) {
            return "";
        }

        return formatter.formatCellValue(cell).trim();
    }

    private boolean dongTrong(
            Row row,
            DataFormatter formatter
    ) {

        for (int i = 0; i < 4; i++) {
            if (!layGiaTri(row, i, formatter).isEmpty()) {
                return false;
            }
        }

        return true;
    }

    private BigDecimal layTienExcel(
            Cell cell,
            DataFormatter formatter
    ) {

        if (cell == null) {
            throw new IllegalArgumentException(
                "Thiếu đơn giá."
            );
        }

        try {

            BigDecimal gia;

            if (cell.getCellType()
                    == org.apache.poi.ss.usermodel.CellType.NUMERIC) {

                gia = BigDecimal.valueOf(
                    cell.getNumericCellValue()
                );

            } else {

                String text = formatter.formatCellValue(cell).trim();

                if (text.isEmpty()) {
                    throw new NumberFormatException();
                }

                // Với ô dạng văn bản: cho phép dấu phẩy thập phân.
                if (text.contains(",") && text.contains(".")) {
                    text = text.replace(".", "").replace(",", ".");
                } else {
                    text = text.replace(",", ".");
                }

                gia = new BigDecimal(text);
            }

            return gia.setScale(2, RoundingMode.HALF_UP);

        } catch (Exception e) {

            throw new IllegalArgumentException(
                "Đơn giá phải là số hợp lệ."
            );
        }
    }

    private int laySoLuongExcel(
            Cell cell,
            DataFormatter formatter
    ) {

        if (cell == null) {
            throw new IllegalArgumentException(
                "Thiếu số lượng tồn."
            );
        }

        try {

            BigDecimal so;

            if (cell.getCellType()
                    == org.apache.poi.ss.usermodel.CellType.NUMERIC) {

                so = BigDecimal.valueOf(
                    cell.getNumericCellValue()
                );

            } else {

                String text = formatter.formatCellValue(cell).trim();

                if (text.isEmpty()) {
                    throw new NumberFormatException();
                }

                so = new BigDecimal(text);
            }

            return so.intValueExact();

        } catch (Exception e) {

            throw new IllegalArgumentException(
                "Số lượng tồn phải là số nguyên hợp lệ."
            );
        }
    }

    // =========================================
    // KIỂM TRA DỮ LIỆU FORM CŨ
    // =========================================

    private String layChuoi(
            HttpServletRequest request,
            String tenTruong
    ) {

        String giaTri = request.getParameter(tenTruong);

        if (giaTri == null || giaTri.trim().isEmpty()) {
            throw new IllegalArgumentException(
                "Vui lòng nhập đầy đủ thông tin."
            );
        }

        return giaTri.trim();
    }

    private int layMa(HttpServletRequest request) {

        try {

            int ma = Integer.parseInt(
                request.getParameter("maPhuTung")
            );

            if (ma <= 0) {
                throw new NumberFormatException();
            }

            return ma;

        } catch (Exception e) {

            throw new IllegalArgumentException(
                "Mã phụ tùng không hợp lệ."
            );
        }
    }

    private int laySoLuong(
            HttpServletRequest request,
            String tenTruong
    ) {

        try {

            int soLuong = Integer.parseInt(
                request.getParameter(tenTruong)
            );

            if (soLuong < 0) {
                throw new NumberFormatException();
            }

            return soLuong;

        } catch (Exception e) {

            throw new IllegalArgumentException(
                "Số lượng không hợp lệ."
            );
        }
    }

    private int laySoLuongDuong(
            HttpServletRequest request,
            String tenTruong
    ) {

        int soLuong = laySoLuong(request, tenTruong);

        if (soLuong <= 0) {
            throw new IllegalArgumentException(
                "Số lượng nhập thêm phải lớn hơn 0."
            );
        }

        return soLuong;
    }

    private BigDecimal layDonGia(
            HttpServletRequest request
    ) {

        try {

            String giaTri = request.getParameter("donGia");

            if (giaTri == null || giaTri.trim().isEmpty()) {
                throw new NumberFormatException();
            }

            BigDecimal donGia = new BigDecimal(giaTri.trim());

            if (donGia.compareTo(BigDecimal.ZERO) < 0) {
                throw new NumberFormatException();
            }

            return donGia;

        } catch (Exception e) {

            throw new IllegalArgumentException(
                "Đơn giá không hợp lệ."
            );
        }
    }
}
