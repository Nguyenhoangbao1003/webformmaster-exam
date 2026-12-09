<%@ Page Title="Tra cứu vé" Language="C#" MasterPageFile="~/Site1.Master" AutoEventWireup="true" CodeBehind="TraCuuVe.aspx.cs" Inherits="webformmaster_exam.TraCuuVe" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .vx-page { max-width: 800px; margin: 30px auto; padding: 20px; }
        .vx-narrow { max-width: 600px; }
        .vx-title { color: #0d47a1; margin-top: 0; }
        .vx-sub { color: #666; }
        .vx-card { background: #fff; border-radius: 8px; padding: 20px; box-shadow: 0 2px 8px rgba(0,0,0,0.1); margin-bottom: 20px; }
        .vx-field { margin-bottom: 15px; }
        .vx-field label { display: block; margin-bottom: 5px; font-weight: 600; }
        .vx-field input, .vx-field textarea { width: 100%; box-sizing: border-box; padding: 10px; border: 1px solid #ddd; border-radius: 4px; }
        .vx-btn { padding: 10px 20px; background: #0d47a1; color: white; border: none; border-radius: 4px; cursor: pointer; }
        .vx-btn-block { width: 100%; }
        .vx-error { color: #d32f2f; display: block; margin-top: 5px; }
        .vx-alert { padding: 15px; border-radius: 4px; margin-bottom: 20px; }
        .vx-alert.error { background: #ffebee; color: #c62828; }
        .vx-ticket { border: 1px solid #ddd; padding: 20px; border-radius: 4px; }
        .vx-ticket-head { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
        .vx-ticket-code { font-weight: bold; font-size: 18px; color: #0d47a1; }
        .vx-badge { padding: 5px 10px; border-radius: 4px; font-size: 12px; font-weight: bold; }
        .vx-badge.ok { background: #c8e6c9; color: #2e7d32; }
        .vx-badge.warn { background: #fff9c4; color: #f57f17; }
        .vx-badge.bad { background: #ffcdd2; color: #c62828; }
        .vx-row { display: flex; justify-content: space-between; padding: 10px 0; border-bottom: 1px solid #eee; }
        .vx-row span { font-weight: 600; color: #666; }
        .vx-price { color: #2e7d32; font-weight: bold; }
        .vx-grid { width: 100%; border-collapse: collapse; }
        .vx-grid th, .vx-grid td { padding: 10px; border: 1px solid #ddd; text-align: left; }
        .vx-grid th { background: #f5f5f5; font-weight: bold; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
  
<div class="vx-page vx-narrow">
    <h1 class="vx-title">Tra cứu vé</h1>
    <p class="vx-sub">Nhập mã vé và số điện thoại đã dùng khi đặt vé.</p>

    <!-- Form tra cứu -->
    <div class="vx-card">
        <div class="vx-field">
            <asp:Label runat="server" AssociatedControlID="txtMaVe" Text="Mã vé" />
            <asp:TextBox ID="txtMaVe" runat="server" placeholder="Ví dụ: VX2026A1B2" MaxLength="12" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtMaVe" Display="Dynamic"
                CssClass="vx-error" ErrorMessage="Vui lòng nhập mã vé." ValidationGroup="tracuu" />
        </div>
        <div class="vx-field">
            <asp:Label runat="server" AssociatedControlID="txtSdt" Text="Số điện thoại" />
            <asp:TextBox ID="txtSdt" runat="server" placeholder="Ví dụ: 0900000002" MaxLength="15" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtSdt" Display="Dynamic"
                CssClass="vx-error" ErrorMessage="Vui lòng nhập số điện thoại." ValidationGroup="tracuu" />
            <asp:RegularExpressionValidator runat="server" ControlToValidate="txtSdt" Display="Dynamic"
                CssClass="vx-error" ValidationExpression="^0\d{9,10}$"
                ErrorMessage="Số điện thoại không hợp lệ." ValidationGroup="tracuu" />
        </div>
        <asp:Button ID="btnTraCuu" runat="server" Text="Tra cứu" CssClass="vx-btn vx-btn-block"
            ValidationGroup="tracuu" OnClick="btnTraCuu_Click" />
    </div>

    <!-- Không tìm thấy -->
    <asp:Panel ID="pnlKhongThay" runat="server" Visible="false">
        <div class="vx-alert error">Không tìm thấy vé. Vui lòng kiểm tra lại mã vé và số điện thoại.</div>
    </asp:Panel>

    <!-- Kết quả -->
    <asp:Panel ID="pnlKetQua" runat="server" Visible="false">
        <div class="vx-card">
            <div class="vx-ticket">
                <div class="vx-ticket-head">
                    <asp:Label ID="lblMaVe" runat="server" CssClass="vx-ticket-code" />
                     <asp:Label ID="lblSdt" runat="server" CssClass="vx-ticket-code" />
                    <asp:Label ID="lblTrangThai" runat="server" CssClass="vx-badge" />
                </div>
                <div class="vx-row"><span>Hành khách</span><asp:Label ID="lblKhach" runat="server" /></div>
                <div class="vx-row"><span>Tuyến</span><asp:Label ID="lblTuyen" runat="server" /></div>
                <div class="vx-row"><span>Giờ khởi hành</span><asp:Label ID="lblGio" runat="server" /></div>
                <div class="vx-row"><span>Biển số xe</span><asp:Label ID="lblBienSo" runat="server" /></div>
                <div class="vx-row"><span>Số ghế</span><asp:Label ID="lblGhe" runat="server" /></div>
                <div class="vx-row"><span>Tổng tiền</span><asp:Label ID="lblTien" runat="server" CssClass="vx-price" /></div>
            </div>
        </div>
    </asp:Panel>

    <!-- Vé của khách đã đăng nhập -->
    <div class="vx-card" style="margin-top: 20px;">
        <h3>Vé của tôi</h3>
        <asp:Button
            ID="btnVeCuaToi"
            runat="server"
            Text="Xem tất cả vé của tôi"
            CssClass="vx-btn vx-btn-block"
            OnClick="BtnVeCuaToi_Click"
            Visible="false" />
        
        <asp:GridView
            ID="gvVeCuaToi"
            runat="server"
            AutoGenerateColumns="false"
            CssClass="vx-grid"
            EmptyDataText="Bạn chưa đặt vé nào."
            Visible="false">
            <Columns>
                <asp:BoundField DataField="ma_ve" HeaderText="Mã vé" />
                <asp:BoundField DataField="tuyen" HeaderText="Tuyến" />
                <asp:BoundField DataField="gio_khoi_hanh" HeaderText="Khởi hành"
                    DataFormatString="{0:dd/MM/yyyy HH:mm}" />
                <asp:BoundField DataField="trang_thai" HeaderText="Trạng thái" />
                <asp:BoundField DataField="tong_tien" HeaderText="Tổng tiền"
                    DataFormatString="{0:N0} đ" />
            </Columns>
        </asp:GridView>
    </div>
</div>
</asp:Content>
