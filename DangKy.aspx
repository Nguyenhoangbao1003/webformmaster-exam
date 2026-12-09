<%@ Page Language="C#" MasterPageFile="~/Site1.Master" AutoEventWireup="true" CodeBehind="DangKy.aspx.cs" Inherits="webformmaster_exam.DangKy" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="vx-page vx-narrow">
        <h1 class="vx-title">Đăng ký tài khoản</h1>
        <p class="vx-sub">
            Tạo tài khoản để đặt vé nhanh và theo dõi các chuyến đi của bạn.
        </p>

        <div class="vx-card">
            <asp:Panel ID="pnlLoi" runat="server"
                Visible="false"
                CssClass="vx-alert error">
                <asp:Label ID="lblLoi" runat="server" />
            </asp:Panel>

            <div class="vx-two">
                <div class="vx-field">
                    <asp:Label
                        runat="server"
                        AssociatedControlID="tbHoTen"
                        Text="Họ và tên" />

                    <asp:TextBox
                        ID="tbHoTen"
                        runat="server"
                        MaxLength="100" />

                    <asp:RequiredFieldValidator
                        runat="server"
                        ControlToValidate="tbHoTen"
                        Display="Dynamic"
                        CssClass="vx-error"
                        ErrorMessage="Vui lòng nhập họ tên."
                        ValidationGroup="dangky" />
                </div>

                <div class="vx-field">
                    <asp:Label
                        runat="server"
                        AssociatedControlID="tbSdt"
                        Text="Số điện thoại" />

                    <asp:TextBox
                        ID="tbSdt"
                        runat="server"
                        TextMode="Phone"
                        MaxLength="10" />

                    <asp:RequiredFieldValidator
                        runat="server"
                        ControlToValidate="tbSdt"
                        Display="Dynamic"
                        CssClass="vx-error"
                        ErrorMessage="Vui lòng nhập số điện thoại."
                        ValidationGroup="dangky" />

                    <asp:RegularExpressionValidator
                        runat="server"
                        ControlToValidate="tbSdt"
                        Display="Dynamic"
                        CssClass="vx-error"
                        ValidationExpression="^0[35789]\d{8}$"
                        ErrorMessage="Số điện thoại phải gồm 10 số, bắt đầu bằng 03, 05, 07, 08 hoặc 09."
                        ValidationGroup="dangky" />
                </div>
            </div>

            <div class="vx-field">
                <asp:Label
                    runat="server"
                    AssociatedControlID="tbEmail"
                    Text="Email (dùng để đăng nhập)" />

                <asp:TextBox
                    ID="tbEmail"
                    runat="server"
                    TextMode="Email"
                    MaxLength="150" />

                <asp:RequiredFieldValidator
                    runat="server"
                    ControlToValidate="tbEmail"
                    Display="Dynamic"
                    CssClass="vx-error"
                    ErrorMessage="Vui lòng nhập email."
                    ValidationGroup="dangky" />

                <asp:RegularExpressionValidator
                    runat="server"
                    ControlToValidate="tbEmail"
                    Display="Dynamic"
                    CssClass="vx-error"
                    ValidationExpression="\w+([-+.']\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*"
                    ErrorMessage="Email không đúng định dạng."
                    ValidationGroup="dangky" />
            </div>

            <div class="vx-two">
                <div class="vx-field">
                    <asp:Label
                        runat="server"
                        AssociatedControlID="tbMatKhau"
                        Text="Mật khẩu" />

                    <asp:TextBox
                        ID="tbMatKhau"
                        runat="server"
                        TextMode="Password"
                        MaxLength="50" />

                    <asp:RequiredFieldValidator
                        runat="server"
                        ControlToValidate="tbMatKhau"
                        Display="Dynamic"
                        CssClass="vx-error"
                        ErrorMessage="Vui lòng nhập mật khẩu."
                        ValidationGroup="dangky" />

                    <asp:RegularExpressionValidator
                        runat="server"
                        ControlToValidate="tbMatKhau"
                        Display="Dynamic"
                        CssClass="vx-error"
                        ValidationExpression="^(?=.*[A-Za-z])(?=.*\d).{6,50}$"
                        ErrorMessage="Mật khẩu từ 6 ký tự, gồm cả chữ và số."
                        ValidationGroup="dangky" />
                </div>

                <div class="vx-field">
                    <asp:Label
                        runat="server"
                        AssociatedControlID="tbXacNhan"
                        Text="Xác nhận mật khẩu" />

                    <asp:TextBox
                        ID="tbXacNhan"
                        runat="server"
                        TextMode="Password"
                        MaxLength="50" />

                    <asp:RequiredFieldValidator
                        runat="server"
                        ControlToValidate="tbXacNhan"
                        Display="Dynamic"
                        CssClass="vx-error"
                        ErrorMessage="Vui lòng nhập lại mật khẩu."
                        ValidationGroup="dangky" />

                    <asp:CompareValidator
                        runat="server"
                        ControlToValidate="tbXacNhan"
                        ControlToCompare="tbMatKhau"
                        Operator="Equal"
                        Display="Dynamic"
                        CssClass="vx-error"
                        ErrorMessage="Mật khẩu xác nhận không khớp."
                        ValidationGroup="dangky" />
                </div>
            </div>

            <label class="vx-showpw">
                <input type="checkbox" id="chkHienMatKhau" />
                Hiện mật khẩu
            </label>

            <asp:Button
                ID="btnDangKy"
                runat="server"
                Text="Đăng ký"
                CssClass="vx-btn vx-btn-block"
                ValidationGroup="dangky"
                CausesValidation="true"
                OnClick="BtnDangKy_Click" />

            <p class="vx-auth-link">
                Đã có tài khoản?
                <asp:HyperLink
                    ID="lnkDangNhap"
                    runat="server"
                    NavigateUrl="~/DangNhap.aspx">
                    Đăng nhập
                </asp:HyperLink>
            </p>
        </div>
    </div>

    <script type="text/javascript">
        (function () {
            var checkbox = document.getElementById('chkHienMatKhau');

            if (!checkbox) {
                return;
            }

            checkbox.addEventListener('change', function () {
                var type = this.checked ? 'text' : 'password';
                var password = document.getElementById('<%= tbMatKhau.ClientID %>');
                var confirmPassword = document.getElementById('<%= tbXacNhan.ClientID %>');

                if (password) {
                    password.type = type;
                }

                if (confirmPassword) {
                    confirmPassword.type = type;
                }
            });
        })();
    </script>
</asp:Content>





