<%@ Page Title="Quản trị" Language="C#" MasterPageFile="~/Site1.Master" AutoEventWireup="true" CodeBehind="AdminPage.aspx.cs" Inherits="webformmaster_exam.Admin" %>

<asp:Content ID="Content1"
    ContentPlaceHolderID="head"
    runat="server">
    <style>
        .admin-page {
            max-width: 1200px;
            margin: 30px auto;
            padding: 20px;
        }

        .admin-card {
            margin-bottom: 24px;
            padding: 20px;
            overflow-x: auto;
            background: #fff;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, .1);
        }

        .admin-card h2 {
            margin-top: 0;
            color: #0d47a1;
        }

        .admin-grid {
            width: 100%;
            border-collapse: collapse;
        }

        .admin-grid th,
        .admin-grid td {
            padding: 8px;
            border: 1px solid #ddd;
            text-align: left;
        }

        .admin-field {
            margin-bottom: 12px;
        }

        .admin-field label {
            display: block;
            margin-bottom: 5px;
            font-weight: 600;
        }

        .admin-field input,
        .admin-field select {
            box-sizing: border-box;
            width: 100%;
            max-width: 500px;
            padding: 8px;
        }

        .admin-message {
            display: block;
            margin-bottom: 14px;
        }

        .admin-error {
            color: #b71c1c;
        }

        .admin-success {
            color: #2e7d32;
        }

        .admin-reply {
            box-sizing: border-box;
            width: 100%;
            min-width: 250px;
        }

        .admin-trips-scroll {
            max-height: 460px;
            overflow: auto;
            position: relative;
        }

        .admin-trips-scroll .admin-grid th {
            position: sticky;
            top: 0;
            z-index: 2;
            color: #fff;
            background: #0d47a1;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2"
    ContentPlaceHolderID="ContentPlaceHolder1"
    runat="server">
    <div class="admin-page">
        <h1>Trang quản trị</h1>

        <asp:Label
            ID="lblThongBao"
            runat="server"
            CssClass="admin-message"
            Visible="false" />

        <section class="admin-card">
            <h2>Thêm khách hàng</h2>

            <div class="admin-field">
                <label for="<%= txtNguoiDungHoTen.ClientID %>">Họ tên</label>
                <asp:TextBox ID="txtNguoiDungHoTen" runat="server" MaxLength="100" />
            </div>

            <div class="admin-field">
                <label for="<%= txtNguoiDungEmail.ClientID %>">Email</label>
                <asp:TextBox
                    ID="txtNguoiDungEmail"
                    runat="server"
                    MaxLength="150"
                    TextMode="Email" />
            </div>

            <div class="admin-field">
                <label for="<%= txtNguoiDungSdt.ClientID %>">Số điện thoại</label>
                <asp:TextBox ID="txtNguoiDungSdt" runat="server" MaxLength="15" />
            </div>

            <div class="admin-field">
                <label for="<%= txtNguoiDungMatKhau.ClientID %>">Mật khẩu</label>
                <asp:TextBox
                    ID="txtNguoiDungMatKhau"
                    runat="server"
                    TextMode="Password"
                    MaxLength="255" />
            </div>

            <asp:Button
                ID="btnThemNguoiDung"
                runat="server"
                Text="Thêm khách hàng"
                CausesValidation="false"
                OnClick="BtnThemNguoiDung_Click" />
        </section>

        <section class="admin-card">
            <h2>Quản lý khách hàng</h2>

            <asp:GridView
                ID="gvKhachHang"
                runat="server"
                AutoGenerateColumns="false"
                DataKeyNames="ma_nguoi_dung"
                CssClass="admin-grid"
                OnRowEditing="GvKhachHang_RowEditing"
                OnRowCancelingEdit="GvKhachHang_RowCancelingEdit"
                OnRowUpdating="GvKhachHang_RowUpdating">
                <Columns>
                    <asp:BoundField
                        DataField="ma_nguoi_dung"
                        HeaderText="Mã"
                        ReadOnly="true" />
                    <asp:BoundField DataField="ho_ten" HeaderText="Họ tên" />
                    <asp:BoundField DataField="email" HeaderText="Email" />
                    <asp:BoundField DataField="so_dien_thoai" HeaderText="Điện thoại" />
                    <asp:BoundField
                        DataField="vai_tro"
                        HeaderText="Vai trò"
                        ReadOnly="true" />
                    <asp:BoundField DataField="trang_thai" HeaderText="Trạng thái" />
                    <asp:CommandField
                        ShowEditButton="true"
                        EditText="Sửa"
                        UpdateText="Lưu"
                        CancelText="Hủy" />
                </Columns>
            </asp:GridView>
        </section>

        <section class="admin-card">
            <h2>Thêm chuyến xe</h2>

            <div class="admin-field">
                <label for="<%= ddlTuyenMoi.ClientID %>">Tuyến</label>
                <asp:DropDownList ID="ddlTuyenMoi" runat="server" />
            </div>

            <div class="admin-field">
                <label for="<%= ddlXeMoi.ClientID %>">Xe sẵn sàng</label>
                <asp:DropDownList ID="ddlXeMoi" runat="server" />
            </div>

            <div class="admin-field">
                <label for="<%= txtGioKhoiHanhMoi.ClientID %>">Giờ khởi hành</label>
                <asp:TextBox
                    ID="txtGioKhoiHanhMoi"
                    runat="server"
                    TextMode="DateTimeLocal" />
            </div>

            <div class="admin-field">
                <label for="<%= txtGioDenMoi.ClientID %>">Giờ đến dự kiến</label>
                <asp:TextBox
                    ID="txtGioDenMoi"
                    runat="server"
                    TextMode="DateTimeLocal" />
            </div>

            <div class="admin-field">
                <label for="<%= txtGiaVeMoi.ClientID %>">Giá vé</label>
                <asp:TextBox ID="txtGiaVeMoi" runat="server" MaxLength="12" />
            </div>

            <asp:Button
                ID="btnThemChuyen"
                runat="server"
                Text="Thêm chuyến xe"
                CausesValidation="false"
                OnClick="BtnThemChuyen_Click" />
        </section>

        <section class="admin-card">
            <h2>Quản lý chuyến xe</h2>

            <div class="admin-trips-scroll">
                <asp:GridView
                    ID="gvChuyenXe"
                    runat="server"
                    AutoGenerateColumns="false"
                    DataKeyNames="ma_chuyen"
                    CssClass="admin-grid"
                    OnRowEditing="GvChuyenXe_RowEditing"
                    OnRowCancelingEdit="GvChuyenXe_RowCancelingEdit"
                    OnRowUpdating="GvChuyenXe_RowUpdating"
                    OnSelectedIndexChanged="GvChuyenXe_SelectedIndexChanged">
                    <Columns>
                        <asp:BoundField
                            DataField="ma_chuyen"
                            HeaderText="Mã chuyến"
                            ReadOnly="true" />
                        <asp:BoundField
                            DataField="Tuyen"
                            HeaderText="Tuyến"
                            ReadOnly="true" />
                        <asp:BoundField
                            DataField="bien_so"
                            HeaderText="Biển số"
                            ReadOnly="true" />
                        <asp:BoundField
                            DataField="gio_khoi_hanh"
                            HeaderText="Khởi hành"
                            DataFormatString="{0:yyyy-MM-dd HH:mm}" />
                        <asp:BoundField
                            DataField="gio_den_du_kien"
                            HeaderText="Giờ đến"
                            DataFormatString="{0:yyyy-MM-dd HH:mm}" />
                        <asp:BoundField
                            DataField="gia_ve"
                            HeaderText="Giá vé"
                            DataFormatString="{0:0}" />
                        <asp:BoundField DataField="trang_thai" HeaderText="Trạng thái" />
                        <asp:BoundField
                            DataField="SoKhach"
                            HeaderText="Số khách"
                            ReadOnly="true" />
                        <asp:CommandField
                            ShowEditButton="true"
                            ShowSelectButton="true"
                            EditText="Sửa"
                            SelectText="Xem khách"
                            UpdateText="Lưu"
                            CancelText="Hủy" />
                    </Columns>
                </asp:GridView>
            </div>
        </section>

        <section class="admin-card">
            <h2>Xóa chuyến chưa có vé</h2>

            <div class="admin-field">
                <label for="<%= ddlChuyenXoa.ClientID %>">Chuyến xe</label>
                <asp:DropDownList ID="ddlChuyenXoa" runat="server" />
            </div>

            <asp:Button
                ID="btnXoaChuyen"
                runat="server"
                Text="Xóa chuyến"
                CausesValidation="false"
                OnClick="BtnXoaChuyen_Click"
                OnClientClick="return confirm('Bạn có chắc muốn xóa chuyến này không?');" />
        </section>

        <asp:Panel
            ID="pnlKhachTrenChuyen"
            runat="server"
            Visible="false"
            CssClass="admin-card">
            <h2>Khách trên chuyến</h2>

            <asp:Label
                ID="lblChuyenDangChon"
                runat="server"
                CssClass="admin-message" />

            <asp:GridView
                ID="gvKhachTrenChuyen"
                runat="server"
                AutoGenerateColumns="true"
                CssClass="admin-grid"
                EmptyDataText="Chuyến xe chưa có khách đặt vé." />
        </asp:Panel>

        <section class="admin-card">
            <h2>Tin nhắn liên hệ</h2>

            <asp:GridView
                ID="gvLienHe"
                runat="server"
                AutoGenerateColumns="false"
                DataKeyNames="ma_lien_he"
                CssClass="admin-grid"
                ShowHeaderWhenEmpty="true"
                EmptyDataText="Không có tin nhắn trong database ứng dụng đang kết nối."
                OnRowCommand="GvLienHe_RowCommand">
                <Columns>
                    <asp:BoundField
                        DataField="ngay_gui"
                        HeaderText="Ngày gửi"
                        DataFormatString="{0:dd/MM/yyyy HH:mm}" />
                    <asp:BoundField DataField="ho_ten" HeaderText="Họ tên" />
                    <asp:BoundField DataField="email" HeaderText="Email" />
                    <asp:BoundField DataField="so_dien_thoai" HeaderText="Điện thoại" />
                    <asp:BoundField DataField="tieu_de" HeaderText="Tiêu đề" />
                    <asp:BoundField DataField="noi_dung" HeaderText="Nội dung" />
                    <asp:BoundField DataField="TrangThaiHienThi" HeaderText="Trạng thái" />
                    <asp:BoundField
                        DataField="ngay_phan_hoi"
                        HeaderText="Ngày phản hồi"
                        DataFormatString="{0:dd/MM/yyyy HH:mm}" />
                    <asp:TemplateField HeaderText="Phản hồi">
                        <ItemTemplate>
                            <asp:TextBox
                                ID="txtPhanHoi"
                                runat="server"
                                Text='<%# Bind("phan_hoi") %>'
                                TextMode="MultiLine"
                                Rows="4"
                                MaxLength="4000"
                                CssClass="admin-reply" />
                            <asp:Button
                                ID="btnLuuPhanHoi"
                                runat="server"
                                Text="Lưu phản hồi"
                                CausesValidation="false"
                                CommandName="PhanHoi"
                                CommandArgument='<%# ((GridViewRow)Container).RowIndex %>' />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </section>
    </div>
</asp:Content>
