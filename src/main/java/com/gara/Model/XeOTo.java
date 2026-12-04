package com.gara.Model;

public class XeOTo {

    private int maXe;
    private int maKhachHang;
    private String bienSoXe;
    private String hangXe;
    private String dongXe;
    private Integer namSanXuat;
    private String soKhung;

    public XeOTo() {
    }

    public XeOTo(int maXe, int maKhachHang,
                 String bienSoXe, String hangXe,
                 String dongXe, Integer namSanXuat,
                 String soKhung) {

        this.maXe = maXe;
        this.maKhachHang = maKhachHang;
        this.bienSoXe = bienSoXe;
        this.hangXe = hangXe;
        this.dongXe = dongXe;
        this.namSanXuat = namSanXuat;
        this.soKhung = soKhung;
    }

    public int getMaXe() {
        return maXe;
    }

    public void setMaXe(int maXe) {
        this.maXe = maXe;
    }

    public int getMaKhachHang() {
        return maKhachHang;
    }

    public void setMaKhachHang(int maKhachHang) {
        this.maKhachHang = maKhachHang;
    }

    public String getBienSoXe() {
        return bienSoXe;
    }

    public void setBienSoXe(String bienSoXe) {
        this.bienSoXe = bienSoXe;
    }

    public String getHangXe() {
        return hangXe;
    }

    public void setHangXe(String hangXe) {
        this.hangXe = hangXe;
    }

    public String getDongXe() {
        return dongXe;
    }

    public void setDongXe(String dongXe) {
        this.dongXe = dongXe;
    }

    public Integer getNamSanXuat() {
        return namSanXuat;
    }

    public void setNamSanXuat(Integer namSanXuat) {
        this.namSanXuat = namSanXuat;
    }

    public String getSoKhung() {
        return soKhung;
    }

    public void setSoKhung(String soKhung) {
        this.soKhung = soKhung;
    }
}
