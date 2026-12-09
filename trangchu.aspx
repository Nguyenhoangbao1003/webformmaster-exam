<%@ Page Title="Trang chủ" Language="C#" MasterPageFile="~/Site1.Master" AutoEventWireup="true" CodeBehind="trangchu.aspx.cs" Inherits="webformmaster_exam.WebForm1" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link rel="stylesheet" href="style-bosung.css" />
    <style>
        
        .tc-container {
            max-width: 1200px; margin: 20px auto; background: #fff; overflow: hidden;
            border-radius: 12px; box-shadow: 0 2px 10px rgba(0, 0, 0, .1);
        }

        /* Banner */
        .tc-banner { position: relative; height: 380px; background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%); }
        .tc-banner img { width: 100%; height: 100%; object-fit: cover; display: block; }
        .tc-banner-text {
            position: absolute; inset: 0; display: flex; flex-direction: column; align-items: center;
            justify-content: center; text-align: center; color: #fff; padding: 0 16px 40px;
            background: rgba(13, 71, 161, .35);
        }
        .tc-banner-text h1 { font-size: 36px; margin: 0 0 8px; text-shadow: 0 2px 6px rgba(0, 0, 0, .3); }
        .tc-banner-text p { font-size: 18px; margin: 0; }

        /* Thanh tìm nhanh (đè lên đáy banner) */
        .tc-search {
            position: relative; z-index: 2; margin: -40px 24px 0; padding: 18px; background: #fff;
            border-radius: 12px; box-shadow: 0 4px 18px rgba(0, 0, 0, .15);
            display: grid; grid-template-columns: repeat(4, 1fr); gap: 14px; align-items: end;
        }
        .tc-search .vx-field { margin-bottom: 0; }

        /* Bố cục chính: sidebar + nội dung */
        .tc-main { display: flex; gap: 20px; padding: 24px; align-items: flex-start; }
        .tc-side { flex: 0 0 240px; display: flex; flex-direction: column; gap: 18px; }
        .tc-content { flex: 1; min-width: 0; }

        .tc-box { background: #fafafa; border: 1px solid #e0e0e0; border-radius: 10px; padding: 14px; }
        .tc-box h3 {
            font-size: 16px; color: #0d47a1; margin: 0 0 10px; padding-bottom: 8px;
            border-bottom: 2px solid #1a73e8;
        }
        .tc-box ul { list-style: none; margin: 0; padding: 0; }
        .tc-box li a {
            display: block; padding: 9px 10px; border-radius: 6px; color: #333;
            text-decoration: none; font-size: 15px;
        }
        .tc-box li a:hover { background: #e8f0fe; color: #1a73e8; }
        .tc-hotline { font-size: 22px; font-weight: 700; color: #e8710a; margin: 4px 0; }
        .tc-box small { color: #666; }

        /* Danh sách chuyến */
        .tc-title { font-size: 22px; font-weight: 700; color: #0d47a1; margin: 0 0 14px; }
        .tc-trip {
            display: flex; align-items: center; gap: 16px; padding: 14px 16px; margin-bottom: 12px;
            border: 1px solid #e0e0e0; border-radius: 10px; transition: box-shadow .2s;
        }
        .tc-trip:hover { box-shadow: 0 3px 12px rgba(0, 0, 0, .1); }
        .tc-trip-time { flex: 0 0 90px; }
        .tc-trip-time strong { display: block; font-size: 22px; }
        .tc-trip-time small, .tc-trip-route small { color: #777; }
        .tc-trip-route { flex: 1; }
        .tc-trip-route strong { display: block; margin-bottom: 2px; }
        .tc-more { text-align: right; margin-bottom: 28px; }
        .tc-more a { color: #1a73e8; font-weight: 600; text-decoration: none; }

        /* Lý do chọn */
        .tc-features { display: grid; grid-template-columns: repeat(3, 1fr); gap: 14px; }
        .tc-feature { background: #f3f8ff; border-radius: 10px; padding: 16px; text-align: center; }
        .tc-feature .ic { font-size: 30px; }
        .tc-feature strong { display: block; margin: 6px 0 4px; color: #0d47a1; }
        .tc-feature span { font-size: 14px; color: #555; }

        @media (max-width: 900px) {
            .tc-search { grid-template-columns: 1fr 1fr; }
            .tc-features { grid-template-columns: 1fr; }
        }
        @media (max-width: 768px) {
            .tc-main { flex-direction: column; }
            .tc-side { flex: none; width: 100%; }
            .tc-banner { height: 280px; }
            .tc-banner-text h1 { font-size: 26px; }
            .tc-trip { flex-wrap: wrap; }
        }
        @media (max-width: 520px) {
            .tc-search { grid-template-columns: 1fr; margin: -40px 12px 0; }
        }
    </style>
</asp:Content>

<asp:Content ID="ContentTrangChu" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="tc-container">

        <!-- Banner -->
        <div class="tc-banner">
            <asp:Image ID="imgBanner" runat="server" ImageUrl="~/imgs/banner.jpg" AlternateText="Banner VéXeKhách" />
            <div class="tc-banner-text">
                <h1>Đặt vé xe khách nhanh chóng, an toàn</h1>
                <p>Hàng trăm chuyến mỗi ngày – giá minh bạch – hỗ trợ tận tình</p>
            </div>
        </div>

        <!-- Tìm nhanh chuyến xe -->
        <div class="tc-search">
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

        <div class="tc-main">

            <!-- Sidebar -->
            <aside class="tc-side">
                <div class="tc-box">
                    <h3>Danh mục</h3>
                    <ul>
                        <li><a href="trangchu.aspx">🏠 Trang chủ</a></li>
                        <li><a href="LichTrinh.aspx">📅 Lịch trình</a></li>
                        <li><a href="TraCuuVe.aspx">🔎 Tra cứu vé</a></li>
                        <li><a href="LienHe.aspx">☎️ Liên hệ</a></li>
                        <li><a href="DangNhap.aspx">🔑 Đăng nhập</a></li>
                        <li><a href="DangKy.aspx">📝 Đăng ký</a></li>
                    </ul>
                </div>

                <div class="tc-box">
                    <h3>Tuyến phổ biến</h3>
                    <ul>
                        <li><a href='LichTrinh.aspx?di=<%= Server.UrlEncode("TP. Hồ Chí Minh") %>&den=<%= Server.UrlEncode("Buôn Ma Thuột") %>'>TP.HCM → Buôn Ma Thuột</a></li>
                        <li><a href='LichTrinh.aspx?di=<%= Server.UrlEncode("Buôn Ma Thuột") %>&den=<%= Server.UrlEncode("Đà Nẵng") %>'>Buôn Ma Thuột → Đà Nẵng</a></li>
                        <li><a href='LichTrinh.aspx?di=<%= Server.UrlEncode("Đà Nẵng") %>&den=<%= Server.UrlEncode("TP. Hồ Chí Minh") %>'>Đà Nẵng → TP.HCM</a></li>
                    </ul>
                </div>

                <div class="tc-box">
                    <h3>Hỗ trợ</h3>
                    <div class="tc-hotline">1900 0000</div>
                    <small>Mỗi ngày 06:00 – 22:00</small>
                </div>
            </aside>

            <!-- Nội dung: lịch trình -->
            <section class="tc-content">
                <h2 class="tc-title">Chuyến xe sắp khởi hành</h2>

                <asp:Repeater ID="rptChuyen" runat="server">
                    <ItemTemplate>
                        <div class="tc-trip">
                            <div class="tc-trip-time">
                                <strong><%# Eval("GioKhoiHanh", "{0:HH:mm}") %></strong>
                                <small><%# Eval("GioKhoiHanh", "{0:dd/MM/yyyy}") %></small>
                            </div>
                            <div class="tc-trip-route">
                                <strong><%# Eval("DiemDi") %> &rarr; <%# Eval("DiemDen") %></strong>
                                <small><%# Eval("LoaiXe") %> · còn <%# Eval("ChoTrong") %> chỗ</small>
                            </div>
                            <div class="vx-price"><%# Eval("GiaVe", "{0:N0}") %> đ</div>
                            <a class="vx-btn vx-btn-sm" href='DatVe.aspx?id=<%# Eval("MaChuyen") %>'>Đặt vé</a>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <div class="tc-more"><a href="LichTrinh.aspx">Xem toàn bộ lịch trình &rarr;</a></div>

                <asp:Label
                    ID="lblKhongCoChuyen"
                    runat="server"
                    CssClass="vx-empty"
                    Text="Hiện chưa có chuyến xe phù hợp."
                    Visible="false" />

                <h2 class="tc-title">Vì sao chọn VéXeKhách?</h2>
                <div class="tc-features">
                    <div class="tc-feature">
                        <div class="ic">⚡</div>
                        <strong>Đặt vé nhanh</strong>
                        <span>Chọn chuyến, chọn ghế và hoàn tất chỉ trong vài bước.</span>
                    </div>
                    <div class="tc-feature">
                        <div class="ic">💰</div>
                        <strong>Giá minh bạch</strong>
                        <span>Giá vé hiển thị rõ ràng, không phụ phí ẩn.</span>
                    </div>
                    <div class="tc-feature">
                        <div class="ic">🎫</div>
                        <strong>Tra cứu dễ dàng</strong>
                        <span>Kiểm tra vé bất cứ lúc nào bằng mã vé và số điện thoại.</span>
                    </div>
                </div>
            </section>
        </div>
    </div>
</asp:Content>
