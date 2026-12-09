<%@ Page
    Title="Thông tin cá nhân"
    Language="C#"
    MasterPageFile="~/Site1.Master"
    AutoEventWireup="true"
    CodeBehind="TaiKhoan.aspx.cs"
    Inherits="webformmaster_exam.TaiKhoan" %>

<asp:Content ID="Content1"
    ContentPlaceHolderID="head"
    runat="server">
    <style>
        .account-card {
            max-width: 560px;
            margin: 35px auto;
            padding: 28px;
            background: #fff;
            border-radius: 12px;
            box-shadow: 0 2px 12px rgba(0, 0, 0, .12);
        }

            .account-card h1 {
                margin-top: 0;
                color: #0d47a1;
            }

        .account-field {
            margin-bottom: 16px;
        }

            .account-field label {
                display: block;
                margin-bottom: 6px;
                font-weight: 600;
            }

            .account-field input {
                width: 100%;
                box-sizing: border-box;
                padding: 10px;
                border: 1px solid #ccc;
                border-radius: 6px;
            }

        .account-error {
            display: block;
            margin-bottom: 14px;
            color: #c62828;
        }

        .account-success {
            display: block;
            margin-bottom: 14px;
            color: #2e7d32;
        }

        .account-role {
            padding: 10px;
            color: #666;
            background: #f3f3f3;
            border-radius: 6px;
        }

        .account-actions {
            display: flex;
            gap: 10px;
            margin-top: 20px;
        }

        .vx-btn {
            padding: 10px 20px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
        }

        .vx-btn-primary {
            background-color: #0d47a1;
            color: white;
        }

        .vx-btn-secondary {
            background-color: #ccc;
            color: #333;
        }

        .vx-btn:hover {
            opacity: 0.9;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2"
    ContentPlaceHolderID="ContentPlaceHolder1"
    runat="server">
    <div class="account-card">
        <h1>Thông tin cá nhân</h1>

        <asp:Label
            ID="lblLoi"
            runat="server"
            CssClass="account-error"
            Visible="false" />

        <asp:Label
            ID="lblThanhCong"
            runat="server"
            CssClass="account-success"
            Visible="false" />

        <div class="account-field">
            <asp:Label
                AssociatedControlID="txtHoTen"
                runat="server"
                Text="Họ tên" />

            <asp:TextBox
                ID="txtHoTen"
                runat="server"
                MaxLength="100" />

            <asp:RequiredFieldValidator
                ID="valHoTen"
                runat="server"
                ControlToValidate="txtHoTen"
                ErrorMessage="Vui lòng nhập họ tên."
                ForeColor="Red"
                Display="Dynamic"
                ValidationGroup="thongTin" />
        </div>

        <div class="account-field">
            <asp:Label
                AssociatedControlID="txtEmail"
                runat="server"
                Text="Email" />

            <asp:TextBox
                ID="txtEmail"
                runat="server"
                MaxLength="150"
                TextMode="Email" />

            <asp:RequiredFieldValidator
                ID="valEmail"
                runat="server"
                ControlToValidate="txtEmail"
                ErrorMessage="Vui lòng nhập email."
                ForeColor="Red"
                Display="Dynamic" />

            <asp:RegularExpressionValidator
                ID="valDinhDangEmail"
                runat="server"
                ControlToValidate="txtEmail"
                ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                ErrorMessage="Email không đúng định dạng."
                ForeColor="Red"
                Display="Dynamic" />
        </div>

        <div class="account-field">
            <asp:Label
                AssociatedControlID="txtSoDienThoai"
                runat="server"
                Text="Số điện thoại" />

            <asp:TextBox
                ID="txtSoDienThoai"
                runat="server"
                MaxLength="15" />

            <asp:RequiredFieldValidator
                ID="valSoDienThoai"
                runat="server"
                ControlToValidate="txtSoDienThoai"
                ErrorMessage="Vui lòng nhập số điện thoại."
                ForeColor="Red"
                Display="Dynamic" />
        </div>

        <div class="account-field">
            <label>Vai trò</label>
            <div class="account-role">
                <asp:Label
                    ID="lblVaiTro"
                    runat="server" />
            </div>
        </div>

        <div class="account-actions">
            <asp:Button
                ID="btnChinhSua"
                runat="server"
                Text="Chỉnh sửa thông tin"
                CssClass="vx-btn vx-btn-primary"
                CausesValidation="false"
                OnClick="BtnChinhSua_Click" />

            <asp:Button
                ID="btnLuu"
                runat="server"
                Text="Lưu thay đổi"
                CssClass="vx-btn vx-btn-primary"
                CausesValidation="true"
                ValidationGroup="thongTin"
                Visible="false"
                OnClick="BtnLuu_Click" />

            <asp:Button
                ID="btnHuy"
                runat="server"
                Text="Hủy"
                CssClass="vx-btn vx-btn-secondary"
                CausesValidation="false"
                Visible="false"
                OnClick="BtnHuy_Click" />

            <asp:Button
                ID="btnDangXuat"
                runat="server"
                Text="Đăng xuất"
                CssClass="vx-btn vx-btn-secondary"
                CausesValidation="false"
                OnClick="BtnDangXuat_Click"
                OnClientClick="return confirm('Bạn có chắc muốn đăng xuất không?');" />

            <asp:HyperLink
                ID="lnkQuanTri"
                runat="server"
                Text="Trang quản trị"
                NavigateUrl="~/AdminPage.aspx"
                CssClass="vx-btn vx-btn-primary"
                Visible="false" />
        </div>

        <hr />

        <h2>Đổi mật khẩu</h2>

        <div class="account-field">
            <asp:Label
                AssociatedControlID="txtMatKhauHienTai"
                runat="server"
                Text="Mật khẩu hiện tại" />
            <asp:TextBox
                ID="txtMatKhauHienTai"
                runat="server"
                TextMode="Password"
                MaxLength="255" />
            <asp:RequiredFieldValidator
                ID="valMatKhauHienTai"
                runat="server"
                ControlToValidate="txtMatKhauHienTai"
                ErrorMessage="Vui lòng nhập mật khẩu hiện tại."
                ForeColor="Red"
                Display="Dynamic"
                ValidationGroup="doiMatKhau" />
        </div>

        <div class="account-field">
            <asp:Label
                AssociatedControlID="txtMatKhauMoi"
                runat="server"
                Text="Mật khẩu mới" />
            <asp:TextBox
                ID="txtMatKhauMoi"
                runat="server"
                TextMode="Password"
                MaxLength="255" />
            <asp:RequiredFieldValidator
                ID="valMatKhauMoi"
                runat="server"
                ControlToValidate="txtMatKhauMoi"
                ErrorMessage="Vui lòng nhập mật khẩu mới."
                ForeColor="Red"
                Display="Dynamic"
                ValidationGroup="doiMatKhau" />
        </div>

        <div class="account-field">
            <asp:Label
                AssociatedControlID="txtXacNhanMatKhau"
                runat="server"
                Text="Xác nhận mật khẩu mới" />
            <asp:TextBox
                ID="txtXacNhanMatKhau"
                runat="server"
                TextMode="Password"
                MaxLength="255" />
            <asp:RequiredFieldValidator
                ID="valXacNhanMatKhau"
                runat="server"
                ControlToValidate="txtXacNhanMatKhau"
                ErrorMessage="Vui lòng xác nhận mật khẩu mới."
                ForeColor="Red"
                Display="Dynamic"
                ValidationGroup="doiMatKhau" />
            <asp:CompareValidator
                ID="valMatKhauKhongKhop"
                runat="server"
                ControlToValidate="txtXacNhanMatKhau"
                ControlToCompare="txtMatKhauMoi"
                Operator="Equal"
                Type="String"
                ErrorMessage="Mật khẩu xác nhận không khớp."
                ForeColor="Red"
                Display="Dynamic"
                ValidationGroup="doiMatKhau" />
        </div>

        <asp:Button
            ID="btnDoiMatKhau"
            runat="server"
            Text="Đổi mật khẩu"
            CssClass="vx-btn vx-btn-primary"
            CausesValidation="true"
            ValidationGroup="doiMatKhau"
            OnClick="BtnDoiMatKhau_Click" />
    </div>


</asp:Content>
