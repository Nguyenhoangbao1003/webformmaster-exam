<%@ Page Title="" Language="C#" MasterPageFile="~/Site1.Master" AutoEventWireup="true" CodeBehind="LichTrinh.aspx.cs" Inherits="webformmaster_exam.LichTrinh" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="vx-page">
     <h1 class="vx-title">Lịch trình chuyến xe</h1>
     <p class="vx-sub">Chọn tuyến và ngày khởi hành để xem các chuyến còn chỗ.</p>

 
     <div class="vx-card">
         <div class="vx-filter">
             <div class="vx-field">
                 <asp:Label runat="server" AssociatedControlID="ddlDiemDi" Text="Điểm đi" />
                 <asp:DropDownList ID="ddlDiemDi" runat="server" />
             </div>
             <div class="vx-field">
                 <asp:Label runat="server" AssociatedControlID="ddlDiemDen" Text="Điểm đến" />
                 <asp:DropDownList ID="ddlDiemDen" runat="server" />
             </div>
             <div class="vx-field">
                 <asp:Label runat="server" AssociatedControlID="txtNgay" Text="Ngày đi" />
                 <asp:TextBox ID="txtNgay" runat="server" TextMode="Date" />
             </div>
             <div class="vx-field">
                 <asp:Button
    ID="btnTim"
    runat="server"
    Text="Tìm chuyến"
    CssClass="vx-btn"
    CausesValidation="false"
    OnClick="BtnTim_Click" />
             </div>
         </div>
     </div>

     <!-- Danh sách chuyến -->
     <div class="vx-card">
         <asp:Repeater ID="rptChuyen" runat="server">
             <HeaderTemplate>
                 <div class="vx-table-wrap">
                     <table class="vx-table">
                         <thead>
                             <tr>
                                 <th>Giờ đi</th>
                                 <th>Tuyến</th>
                                 <th>Giờ đến</th>
                                 <th>Loại xe</th>
                                 <th>Giá vé</th>
                                 <th>Chỗ trống</th>
                                 <th></th>
                             </tr>
                         </thead>
                         <tbody>
             </HeaderTemplate>
             <ItemTemplate>
                 <tr>
                     <td>
                         <strong><%# Eval("GioKhoiHanh", "{0:HH:mm}") %></strong><br />
                         <small><%# Eval("GioKhoiHanh", "{0:dd/MM/yyyy}") %></small>
                     </td>
                     <td><%# Eval("DiemDi") %> &rarr; <%# Eval("DiemDen") %></td>
                     <td><%# Eval("GioDen", "{0:HH:mm dd/MM}") %></td>
                     <td><%# Eval("LoaiXe") %></td>
                     <td class="vx-price"><%# Eval("GiaVe", "{0:N0}") %> đ</td>
                     <td>
                         <span class='vx-badge <%# Convert.ToInt32(Eval("ChoTrong")) > 5 ? "ok" : (Convert.ToInt32(Eval("ChoTrong")) > 0 ? "warn" : "bad") %>'>
                             <%# Convert.ToInt32(Eval("ChoTrong")) > 0 ? Eval("ChoTrong") + " chỗ" : "Hết chỗ" %>
                         </span>
                     </td>
                     <td>
                         <a class="vx-btn vx-btn-sm" href='DatVe.aspx?id=<%# Eval("MaChuyen") %>'>Đặt vé</a>
                     </td>
                 </tr>
             </ItemTemplate>
             <FooterTemplate>
                         </tbody>
                     </table>
                 </div>
             </FooterTemplate>
         </asp:Repeater>

         <asp:Label ID="lblTrong" runat="server" Visible="false" CssClass="vx-empty" Text="Không tìm thấy chuyến phù hợp. Hãy thử đổi ngày hoặc tuyến khác." />
     </div>
 </div>
</asp:Content>
