<%@ Page Title="Đặt vé" Language="C#" MasterPageFile="~/Site1.Master" AutoEventWireup="true" CodeBehind="DatVe.aspx.cs" Inherits="webformmaster_exam.DatVe" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link rel="stylesheet" href="style-bosung.css" />
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="vx-page">
        <h1 class="vx-title">Đặt vé</h1>
        <p class="vx-sub">Chọn ghế và kiểm tra thông tin hành khách.</p>

        <!-- Thông báo lỗi -->
        <asp:Panel ID="pnlLoi" runat="server" Visible="false" CssClass="vx-alert error">
            <asp:Label ID="lblLoi" runat="server" />
        </asp:Panel>

        <!-- Đặt vé thành công -->
        <asp:Panel ID="pnlThanhCong" runat="server" Visible="false">
            <div class="vx-card vx-narrow">
                <div class="vx-alert success">Đặt vé thành công! Vui lòng thanh toán trước giờ khởi hành để giữ chỗ.</div>
                <div class="vx-ticket">
                    <div class="vx-ticket-head">
                        <asp:Label ID="lblMaVe" runat="server" CssClass="vx-ticket-code" />
                        <span class="vx-badge warn">Chờ thanh toán</span>
                    </div>
                    <div class="vx-row"><span>Hành khách</span><asp:Label ID="lblTenTC" runat="server" /></div>
                    <div class="vx-row"><span>Số điện thoại tra cứu</span><asp:Label ID="lblSdtTC" runat="server" /></div>
                    <div class="vx-row"><span>Số ghế</span><asp:Label ID="lblSoGheTC" runat="server" /></div>
                    <div class="vx-row"><span>Tổng tiền</span><asp:Label ID="lblTienTC" runat="server" CssClass="vx-price" /></div>
                </div>
                <p style="margin-top:16px">
                    <a class="vx-btn" href="TraCuuVe.aspx">Tra cứu vé</a>
                    <a class="vx-btn" href="LichTrinh.aspx" style="margin-left:8px">Xem lịch trình khác</a>
                </p>
            </div>
        </asp:Panel>

        <!-- Form đặt vé -->
        <asp:Panel ID="pnlForm" runat="server">
            <asp:HiddenField ID="hfGia" runat="server" />

            <div class="vx-booking">

                <!-- Cột trái: chuyến + sơ đồ ghế -->
                <div>
                    <div class="vx-card">
                        <h3>Thông tin chuyến</h3>
                        <div class="vx-row"><span>Tuyến</span><asp:Label ID="lblTuyen" runat="server" /></div>
                        <div class="vx-row"><span>Khởi hành</span><asp:Label ID="lblGio" runat="server" /></div>
                        <div class="vx-row"><span>Loại xe</span><asp:Label ID="lblLoaiXe" runat="server" /></div>
                        <div class="vx-row"><span>Biển số</span><asp:Label ID="lblBienSo" runat="server" /></div>
                        <div class="vx-row"><span>Giá mỗi ghế</span><asp:Label ID="lblGia" runat="server" CssClass="vx-price" /></div>
                    </div>

                    <div class="vx-card">
                        <h3>Chọn ghế (tối đa 6)</h3>
                        <div class="vx-legend">
                            <span><i class="free"></i>Trống</span>
                            <span><i class="pick"></i>Đang chọn</span>
                            <span><i class="sold"></i>Đã đặt</span>
                        </div>

                        <div class="vx-seats">
                            <asp:Repeater ID="rptGhe" runat="server">
                                <ItemTemplate>
                                    <label class='vx-seat <%# Convert.ToBoolean(Eval("DaDat")) ? "taken" : "" %>'>
                                        <input type="checkbox" name="ghe" value='<%# Eval("MaGhe") %>'
                                            <%# Convert.ToBoolean(Eval("DaDat")) ? "disabled" : "" %>
                                            <%# Convert.ToBoolean(Eval("DuocChon")) ? "checked" : "" %> />
                                        <span><%# Eval("SoGhe") %></span>
                                    </label>
                                </ItemTemplate>
                            </asp:Repeater>
                        </div>
                    </div>
                </div>

                <!-- Cột phải: hành khách + tổng tiền -->
                <div>
                    <div class="vx-card">
                        <h3>Thông tin hành khách</h3>

                        <div class="vx-field">
                            <asp:Label runat="server" AssociatedControlID="txtHoTen" Text="Họ và tên" />
                            <asp:TextBox ID="txtHoTen" runat="server" MaxLength="100" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtHoTen" Display="Dynamic"
                                CssClass="vx-error" ErrorMessage="Vui lòng nhập họ tên." ValidationGroup="datve" />
                        </div>

                        <div class="vx-field">
                            <asp:Label runat="server" AssociatedControlID="txtSdt" Text="Số điện thoại" />
                            <asp:TextBox ID="txtSdt" runat="server" MaxLength="15" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtSdt" Display="Dynamic"
                                CssClass="vx-error" ErrorMessage="Vui lòng nhập số điện thoại." ValidationGroup="datve" />
                            <asp:RegularExpressionValidator runat="server" ControlToValidate="txtSdt" Display="Dynamic"
                                CssClass="vx-error" ValidationExpression="^0\d{9,10}$"
                                ErrorMessage="Số điện thoại không hợp lệ." ValidationGroup="datve" />
                        </div>

                        <div class="vx-field">
                            <asp:Label runat="server" AssociatedControlID="txtEmail" Text="Email (không bắt buộc)" />
                            <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" MaxLength="150" />
                            <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail" Display="Dynamic"
                                CssClass="vx-error" ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                                ErrorMessage="Email không hợp lệ." ValidationGroup="datve" />
                        </div>
                    </div>

                    <div class="vx-card">
                        <h3>Tạm tính</h3>
                        <div class="vx-row"><span>Số ghế đã chọn</span><span id="vxSoGhe">0</span></div>
                        <div class="vx-row"><span>Tổng tiền</span><span id="vxTongTien" class="vx-price">0 đ</span></div>
                        <br />
                        <asp:Button
    ID="btnDat"
    runat="server"
    Text="Đặt vé"
    OnClick="BtnDat_Click" />
                    </div>
                </div>
            </div>

            <script>
                (function () {
                    var gia = parseFloat(document.getElementById('<%= hfGia.ClientID %>').value) || 0;
                    var boxes = document.querySelectorAll('.vx-seats input[type=checkbox]');
                    var lblSo = document.getElementById('vxSoGhe');
                    var lblTien = document.getElementById('vxTongTien');
                    var TOI_DA = 6;

                    function capNhat() {
                        var n = 0, i;
                        for (i = 0; i < boxes.length; i++) { if (boxes[i].checked) n++; }
                        for (i = 0; i < boxes.length; i++) {
                            var daDat = boxes[i].parentNode.className.indexOf('taken') >= 0;
                            if (!daDat) { boxes[i].disabled = (n >= TOI_DA && !boxes[i].checked); }
                        }
                        lblSo.textContent = n;
                        lblTien.textContent = (n * gia).toLocaleString('vi-VN') + ' đ';
                    }
                    for (var i = 0; i < boxes.length; i++) { boxes[i].addEventListener('change', capNhat); }
                    capNhat();
                })();
            </script>
        </asp:Panel>
    </div>
</asp:Content>
