<%@ Page Title="" Language="C#" MasterPageFile="~/Site1.Master" AutoEventWireup="true" CodeBehind="DangNhap.aspx.cs" Inherits="webformmaster_exam.DangNhap1" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <style>
        .container {
            width: 400px;
            margin: 50px auto;
            padding: 30px;
            background-color: #f9f9f9;
            border: 1px solid #ccc;
            border-radius: 8px;
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
            display: flex;
            flex-direction: column;
            align-items: center;
        }

        #lb_login {
            margin-top: 0;
            margin-bottom: 20px;
            color: #333;
        }

        .userName, .password {
            width: 100%;
            margin-bottom: 15px;
            box-sizing: border-box;
            position: relative;
        }

        .user {
            width: 100%;
            padding: 10px 12px;
            border: 1px solid #ccc;
            border-radius: 4px;
            box-sizing: border-box;
            font-size: 14px;
        }

            .user:focus {
                border-color: #007bff;
                outline: none;
            }

        .password {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            gap: 5px;
        }

            .password input[type="password"],
            .password input[type="text"] {
                flex: 1 1 100%;
                margin-bottom: 8px;
            }

            .password input[type="checkbox"] {
                cursor: pointer;
                margin: 0;
            }

        .txt_hienThi {
            font-size: 14px;
            color: #555;
            cursor: pointer;
            user-select: none;
        }

        .btn_container {
            width: 100%;
            margin-top: 10px;
        }

        .btn_login {
            width: 100%;
            padding: 12px;
            background-color: #007bff;
            color: white;
            border: none;
            border-radius: 4px;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
            transition: background-color 0.2s;
        }

            .btn_login:hover {
                background-color: #0056b3;
            }

        .linkDN {
            display: flex !important;
            flex-direction: row !important;
            align-items: center;
            justify-content: center;
            gap: 5px;
            margin-top: 20px;
            width: 100%;
            font-size: 14px;
        }

            .linkDN span,
            .linkDN a {
                display: inline-block;
                white-space: nowrap;
            }

            .linkDN a {
                color: #007bff;
                font-weight: 600;
                text-decoration: none;
            }

                .linkDN a:hover {
                    text-decoration: underline;
                }
    </style>
    <div class="container">

        <h2 id="lb_login">Login</h2>

        <div class="userName">
            <asp:TextBox runat="server" type="text" name="username" class="user"
                ID="userName" placeholder="Tên đăng nhập hoặc email "></asp:TextBox>
            <asp:RequiredFieldValidator
    ID="RequiredFieldValidator1"
    runat="server"
    ControlToValidate="userName"
    ForeColor="Red"
    Display="Dynamic"
    ErrorMessage="Không để trống"
    ValidationGroup="dangnhap" />
        </div>

        <div class="password">
            <asp:TextBox runat="server" type="password" name="password" class="user" ID="pass" placeholder="Nhập mật khẩu "></asp:TextBox>
            <asp:RequiredFieldValidator
    ID="RequiredFieldValidator2"
    runat="server"
    ControlToValidate="pass"
    ForeColor="Red"
    Display="Dynamic"
    ErrorMessage="Không để trống"
    ValidationGroup="dangnhap" />
            <asp:CheckBox runat="server" type="checkbox" ID="cb_hienMK" onclick="hien_MK()" />
            <label class="txt_hienThi">Hiển thị mật khẩu</label>

        </div>

        <div class="btn_container">
            <asp:Button
    runat="server"
    CssClass="btn_login"
    ID="btn_login"
    Text="Đăng nhập"
    ValidationGroup="dangnhap"
    CausesValidation="true"
    OnClick="BtnLogin_Click" />
        </div>

        <div class="linkDN">
            <asp:Label runat="server" Text="Nếu bạn chưa có tài khoản hãy"></asp:Label>
            <asp:HyperLink ID="lnkDangNhap" runat="server" NavigateUrl="~/DangKy.aspx">
         đăng ký
            </asp:HyperLink>
            <script>
                //dùng js để tối ưu hơn với các tác vụ nhỏ thay vì gọi ra codeBehind dùng c# (thật ra một phần là quen dùng js hơn)
                function hien_MK() {
                    var txtPass = document.getElementById("<%= pass.ClientID %>");
                    var checkbox = document.getElementById("<%= cb_hienMK.ClientID %>");

                    if (checkbox.checked) {
                        txtPass.type = "text";
                    } else {
                        txtPass.type = "password";
                    }
                }
            </script>
        </div>
        <asp:Label
    ID="lblLoi"
    runat="server"
    ForeColor="Red"
    Visible="false" />
    </div>
</asp:Content>
