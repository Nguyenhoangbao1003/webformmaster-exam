<%@ Page Title="" Language="C#" MasterPageFile="~/Site1.Master" AutoEventWireup="true" CodeBehind="LienHe.aspx.cs" Inherits="webformmaster_exam.LienHe" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

     <div class="vx-page">
     <h1 class="vx-title">Liên hệ</h1>
     <p class="vx-sub">Chúng tôi luôn sẵn sàng hỗ trợ bạn về vé, lịch trình và các vấn đề khác.</p>

     <div class="vx-contact">
         

         <!-- Thông tin nhà xe ( lấy từ bảng thong_tin_nha_xe) -->
         <div class="vx-card">
             <h3>Thông tin liên hệ</h3>

             <div class="vx-info-item">
                 <div class="vx-info-icon">📞</div>
                 <div><strong>Hotline</strong>1900 0000</div>
             </div>
             <div class="vx-info-item">
                 <div class="vx-info-icon">✉️</div>
                 <div><strong>Email</strong>hotro@vexekhach.vn</div>
             </div>
             <div class="vx-info-item">
                 <div class="vx-info-icon">📍</div>
                 <div><strong>Địa chỉ</strong>123 Đường Không biết, TP .Đà Nẵng</div>
             </div>
             <div class="vx-info-item">
                 <div class="vx-info-icon">🕒</div>
                 <div><strong>Giờ làm việc</strong>06:00 – 22:00 mỗi ngày</div>
             </div>

             <div class="vx-map">Bản đồ hết cứu </div>
         </div>

         <!-- Form gửi liên hệ -->
         <div class="vx-card">
             <h3>Gửi tin nhắn cho chúng tôi</h3>

             <asp:Panel ID="pnlThongBao" runat="server" Visible="false" CssClass="vx-alert success">
                 <asp:Label ID="lblThongBao" runat="server" />
             </asp:Panel>

             <div class="vx-field">
                 <asp:Label runat="server" AssociatedControlID="txtHoTen" Text="Họ và tên" />
                 <asp:TextBox ID="txtHoTen" runat="server" MaxLength="100" />
                 <asp:RequiredFieldValidator runat="server" ControlToValidate="txtHoTen" Display="Dynamic"
                     CssClass="vx-error" ErrorMessage="Vui lòng nhập họ tên." ValidationGroup="lienhe" />
             </div>

             <div class="vx-field">
                 <asp:Label runat="server" AssociatedControlID="txtEmail" Text="Email" />
                 <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" MaxLength="150" />
                 <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail" Display="Dynamic"
                     CssClass="vx-error" ErrorMessage="Vui lòng nhập email." ValidationGroup="lienhe" />
                 <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail" Display="Dynamic"
                     CssClass="vx-error" ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                     ErrorMessage="Email không hợp lệ." ValidationGroup="lienhe" />
             </div>

             <div class="vx-field">
                 <asp:Label runat="server" AssociatedControlID="txtSdt" Text="Số điện thoại (không bắt buộc)" />
                 <asp:TextBox ID="txtSdt" runat="server" MaxLength="15" />
                 <asp:RegularExpressionValidator runat="server" ControlToValidate="txtSdt" Display="Dynamic"
                     CssClass="vx-error" ValidationExpression="^0\d{9,10}$"
                     ErrorMessage="Số điện thoại không hợp lệ." ValidationGroup="lienhe" />
             </div>

             <div class="vx-field">
                 <asp:Label runat="server" AssociatedControlID="txtTieuDe" Text="Tiêu đề" />
                 <asp:TextBox ID="txtTieuDe" runat="server" MaxLength="200" />
                 <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTieuDe" Display="Dynamic"
                     CssClass="vx-error" ErrorMessage="Vui lòng nhập tiêu đề." ValidationGroup="lienhe" />
             </div>

             <div class="vx-field">
                 <asp:Label runat="server" AssociatedControlID="txtNoiDung" Text="Nội dung" />
                 <asp:TextBox ID="txtNoiDung" runat="server" TextMode="MultiLine" Rows="5" />
                 <asp:RequiredFieldValidator runat="server" ControlToValidate="txtNoiDung" Display="Dynamic"
                     CssClass="vx-error" ErrorMessage="Vui lòng nhập nội dung." ValidationGroup="lienhe" />
             </div>

             <asp:Button ID="btnGui" runat="server" Text="Gửi liên hệ" CssClass="vx-btn vx-btn-block"
                 ValidationGroup="lienhe" OnClick="btnGui_Click" />
         </div>
     </div>
 </div>
</asp:Content>
