using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace webformmaster_exam
{
    public partial class Admin : Page
    {
        // Được gán ở Page_Load. Các sự kiện bấm nút chạy sau Page_Load dùng cờ này để chặn người không phải admin.
        private bool daXacThucAdmin;

        private string ConnStr
        {
            get
            {
                return ConfigurationManager
                    .ConnectionStrings["BanVeXeKhach"]
                    .ConnectionString;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!LaAdmin())
            {
                Response.Redirect("~/trangchu.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            daXacThucAdmin = true;

            if (!IsPostBack)
            {
                NapDuLieu();
                NapDanhSachTuyenVaXe();
            }
        }

        // Nạp lại danh sách chuyến trong hộp thoại Xóa mỗi lần trang hiển thị,
        // nên luôn khớp sau khi thêm, sửa hoặc xóa chuyến.
        protected override void OnPreRender(EventArgs e)
        {
            base.OnPreRender(e);

            if (daXacThucAdmin)
            {
                NapDanhSachChuyenXoa();
            }
        }

        private bool LaAdmin()
        {
            if (Session["MaNguoiDung"] == null)
            {
                return false;
            }

            int maNguoiDung;

            if (!int.TryParse(
                Convert.ToString(Session["MaNguoiDung"]),
                out maNguoiDung))
            {
                return false;
            }

            const string sql = @"
                SELECT COUNT(1)
                FROM dbo.nguoi_dung
                WHERE ma_nguoi_dung = @MaNguoiDung
                  AND vai_tro = 'admin'
                  AND trang_thai = 'hoat_dong';";

            using (SqlConnection connection = new SqlConnection(ConnStr))
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                command.Parameters.Add(
                    "@MaNguoiDung",
                    SqlDbType.Int).Value = maNguoiDung;

                connection.Open();

                return Convert.ToInt32(command.ExecuteScalar()) == 1;
            }
        }

        private void NapDuLieu()
        {
            NapKhachHang();
            NapChuyenXe();
            NapLienHe();
        }

        private void NapKhachHang()
        {
            const string sql = @"
                SELECT ma_nguoi_dung,
                       ho_ten,
                       email,
                       so_dien_thoai,
                       vai_tro,
                       trang_thai
                FROM dbo.nguoi_dung
                ORDER BY ma_nguoi_dung DESC;";

            gvKhachHang.DataSource = LayBangDuLieu(sql);
            gvKhachHang.DataBind();
        }

        private void NapChuyenXe()
        {
            const string sql = @"
                SELECT cx.ma_chuyen,
                       b1.tinh_thanh + N' → ' + b2.tinh_thanh AS Tuyen,
                       x.bien_so,
                       cx.gio_khoi_hanh,
                       cx.gio_den_du_kien,
                       cx.gia_ve,
                       cx.trang_thai,
                       (
                           SELECT COUNT(*)
                           FROM dbo.chi_tiet_ve AS ct
                           INNER JOIN dbo.dat_ve AS dv
                               ON dv.ma_dat_ve = ct.ma_dat_ve
                           WHERE ct.ma_chuyen = cx.ma_chuyen
                             AND dv.trang_thai <> 'da_huy'
                       ) AS SoKhach
                FROM dbo.chuyen_xe AS cx
                INNER JOIN dbo.tuyen_xe AS tx
                    ON tx.ma_tuyen = cx.ma_tuyen
                INNER JOIN dbo.ben_xe AS b1
                    ON b1.ma_ben_xe = tx.ben_di
                INNER JOIN dbo.ben_xe AS b2
                    ON b2.ma_ben_xe = tx.ben_den
                INNER JOIN dbo.xe AS x
                    ON x.ma_xe = cx.ma_xe
                ORDER BY cx.gio_khoi_hanh DESC;";

            gvChuyenXe.DataSource = LayBangDuLieu(sql);
            gvChuyenXe.DataBind();
        }

        private void NapDanhSachTuyenVaXe()
        {
            const string sqlTuyen = @"
                SELECT tx.ma_tuyen,
                       b1.tinh_thanh + N' → ' + b2.tinh_thanh AS Tuyen
                FROM dbo.tuyen_xe AS tx
                INNER JOIN dbo.ben_xe AS b1
                    ON b1.ma_ben_xe = tx.ben_di
                INNER JOIN dbo.ben_xe AS b2
                    ON b2.ma_ben_xe = tx.ben_den
                WHERE tx.trang_thai = 1
                ORDER BY Tuyen;";

            const string sqlXe = @"
                SELECT x.ma_xe,
                       x.bien_so + ' - ' + lx.ten_loai AS Xe
                FROM dbo.xe AS x
                INNER JOIN dbo.loai_xe AS lx
                    ON lx.ma_loai_xe = x.ma_loai_xe
                WHERE x.trang_thai = 'san_sang'
                ORDER BY x.bien_so;";

            NapDropDown(
                ddlTuyenMoi,
                sqlTuyen,
                "Tuyen",
                "ma_tuyen",
                "-- Chọn tuyến --");

            NapDropDown(
                ddlXeMoi,
                sqlXe,
                "Xe",
                "ma_xe",
                "-- Chọn xe --");
        }

        // Danh sách chuyến trong hộp thoại "Xóa chuyến xe"
        private void NapDanhSachChuyenXoa()
        {
            const string sql = @"
                SELECT cx.ma_chuyen,
                       N'#' + CAST(cx.ma_chuyen AS NVARCHAR(10))
                       + N' | ' + b1.tinh_thanh + N' → ' + b2.tinh_thanh
                       + N' | ' + CONVERT(NVARCHAR(16), cx.gio_khoi_hanh, 120)
                       + N' | ' + x.bien_so
                       + CASE WHEN EXISTS (SELECT 1 FROM dbo.dat_ve AS dv
                                           WHERE dv.ma_chuyen = cx.ma_chuyen)
                              THEN N' (đã có vé)' ELSE N'' END AS MoTa
                FROM dbo.chuyen_xe AS cx
                INNER JOIN dbo.tuyen_xe AS tx ON tx.ma_tuyen = cx.ma_tuyen
                INNER JOIN dbo.ben_xe AS b1 ON b1.ma_ben_xe = tx.ben_di
                INNER JOIN dbo.ben_xe AS b2 ON b2.ma_ben_xe = tx.ben_den
                INNER JOIN dbo.xe AS x ON x.ma_xe = cx.ma_xe
                ORDER BY cx.gio_khoi_hanh DESC;";

            string dangChon = ddlChuyenXoa.SelectedValue;

            NapDropDown(
                ddlChuyenXoa,
                sql,
                "MoTa",
                "ma_chuyen",
                "-- Chọn chuyến cần xóa --");

            if (ddlChuyenXoa.Items.FindByValue(dangChon) != null)
            {
                ddlChuyenXoa.SelectedValue = dangChon;
            }
        }

        private void NapDropDown(
            DropDownList danhSach,
            string sql,
            string cotHienThi,
            string cotGiaTri,
            string mucMacDinh)
        {
            danhSach.DataSource = LayBangDuLieu(sql);
            danhSach.DataTextField = cotHienThi;
            danhSach.DataValueField = cotGiaTri;
            danhSach.DataBind();
            danhSach.Items.Insert(0, new ListItem(mucMacDinh, string.Empty));
        }

        private DataTable LayBangDuLieu(string sql)
        {
            DataTable data = new DataTable();

            using (SqlConnection connection = new SqlConnection(ConnStr))
            using (SqlDataAdapter adapter =
                new SqlDataAdapter(sql, connection))
            {
                adapter.Fill(data);
            }

            return data;
        }

        // KHÁCH HÀNG 

        protected void GvKhachHang_RowEditing(
            object sender,
            GridViewEditEventArgs e)
        {
            if (!daXacThucAdmin) { e.Cancel = true; return; }

            gvKhachHang.EditIndex = e.NewEditIndex;
            NapKhachHang();
        }

        protected void GvKhachHang_RowCancelingEdit(
            object sender,
            GridViewCancelEditEventArgs e)
        {
            if (!daXacThucAdmin) { e.Cancel = true; return; }

            gvKhachHang.EditIndex = -1;
            NapKhachHang();
        }

        protected void GvKhachHang_RowUpdating(
            object sender,
            GridViewUpdateEventArgs e)
        {
            if (!daXacThucAdmin) { e.Cancel = true; return; }

            string hoTen = GiaTriMoi(e.NewValues, "ho_ten");
            string email = GiaTriMoi(e.NewValues, "email");
            string soDienThoai =
                GiaTriMoi(e.NewValues, "so_dien_thoai");
            string trangThai =
                GiaTriMoi(e.NewValues, "trang_thai");

            if (string.IsNullOrWhiteSpace(hoTen)
                || hoTen.Length > 100
                || string.IsNullOrWhiteSpace(email)
                || email.Length > 150
                || string.IsNullOrWhiteSpace(soDienThoai)
                || soDienThoai.Length > 15)
            {
                HienThongBao(
                    "Vui lòng kiểm tra họ tên, email và số điện thoại.",
                    true);
                e.Cancel = true;
                return;
            }

            if (trangThai != "hoat_dong" && trangThai != "khoa")
            {
                HienThongBao(
                    "Trạng thái tài khoản chỉ được là hoat_dong hoặc khoa.",
                    true);
                e.Cancel = true;
                return;
            }

            int maNguoiDung = Convert.ToInt32(
                gvKhachHang.DataKeys[e.RowIndex].Value);

            const string sql = @"
                UPDATE dbo.nguoi_dung
                SET ho_ten = @HoTen,
                    email = @Email,
                    so_dien_thoai = @SoDienThoai,
                    trang_thai = @TrangThai
                WHERE ma_nguoi_dung = @MaNguoiDung
                  AND vai_tro = 'khach_hang';";

            try
            {
                using (SqlConnection connection =
                    new SqlConnection(ConnStr))
                using (SqlCommand command =
                    new SqlCommand(sql, connection))
                {
                    command.Parameters.Add(
                        "@HoTen",
                        SqlDbType.NVarChar,
                        100).Value = hoTen.Trim();

                    command.Parameters.Add(
                        "@Email",
                        SqlDbType.VarChar,
                        150).Value = email.Trim();

                    command.Parameters.Add(
                        "@SoDienThoai",
                        SqlDbType.VarChar,
                        15).Value = soDienThoai.Trim();

                    command.Parameters.Add(
                        "@TrangThai",
                        SqlDbType.VarChar,
                        20).Value = trangThai;

                    command.Parameters.Add(
                        "@MaNguoiDung",
                        SqlDbType.Int).Value = maNguoiDung;

                    connection.Open();

                    if (command.ExecuteNonQuery() != 1)
                    {
                        HienThongBao(
                            "Không tìm thấy khách hàng cần cập nhật.",
                            true);
                        e.Cancel = true;
                        return;
                    }
                }

                gvKhachHang.EditIndex = -1;
                HienThongBao("Đã cập nhật khách hàng.", false);
                NapKhachHang();
            }
            catch (SqlException exception)
            {
                if (exception.Number == 2601
                    || exception.Number == 2627)
                {
                    HienThongBao(
                        "Email hoặc số điện thoại đã được sử dụng.",
                        true);
                }
                else
                {
                    HienThongBao(
                        "Không thể cập nhật khách hàng.",
                        true);
                }

                e.Cancel = true;
            }
        }

        protected void BtnThemNguoiDung_Click(
            object sender,
            EventArgs e)
        {
            if (!daXacThucAdmin) { return; }

            string hoTen = txtNguoiDungHoTen.Text.Trim();
            string email = txtNguoiDungEmail.Text.Trim().ToLowerInvariant();
            string sdt = txtNguoiDungSdt.Text.Trim();
            string matKhau = txtNguoiDungMatKhau.Text;

            if (string.IsNullOrWhiteSpace(hoTen)
                || hoTen.Length > 100
                || string.IsNullOrWhiteSpace(email)
                || email.Length > 150
                || string.IsNullOrWhiteSpace(sdt)
                || sdt.Length > 15
                || string.IsNullOrWhiteSpace(matKhau)
                || matKhau.Length < 8
                || matKhau.Length > 255)
            {
                HienThongBao(
                    "Kiểm tra lại thông tin. Mật khẩu phải có ít nhất 8 ký tự.",
                    true);
                return;
            }

            const string sql = @"
                INSERT INTO dbo.nguoi_dung
                    (ho_ten, email, so_dien_thoai, mat_khau, vai_tro, trang_thai)
                VALUES
                    (@HoTen, @Email, @Sdt, @MatKhau, 'khach_hang', 'hoat_dong');";

            try
            {
                using (SqlConnection connection = new SqlConnection(ConnStr))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add(
                        "@HoTen",
                        SqlDbType.NVarChar,
                        100).Value = hoTen;

                    command.Parameters.Add(
                        "@Email",
                        SqlDbType.VarChar,
                        150).Value = email;

                    command.Parameters.Add(
                        "@Sdt",
                        SqlDbType.VarChar,
                        15).Value = sdt;

                    command.Parameters.Add(
                        "@MatKhau",
                        SqlDbType.VarChar,
                        255).Value = matKhau;

                    connection.Open();
                    command.ExecuteNonQuery();
                }

                txtNguoiDungHoTen.Text = string.Empty;
                txtNguoiDungEmail.Text = string.Empty;
                txtNguoiDungSdt.Text = string.Empty;
                txtNguoiDungMatKhau.Text = string.Empty;

                NapKhachHang();
                HienThongBao("Đã thêm tài khoản khách hàng.", false);
            }
            catch (SqlException exception)
            {
                HienThongBao(
                    exception.Number == 2601 || exception.Number == 2627
                        ? "Email hoặc số điện thoại đã được đăng ký."
                        : "Không thể tạo tài khoản khách hàng.",
                    true);
            }
        }

        // CHUYẾN XE 

        protected void GvChuyenXe_RowEditing(
            object sender,
            GridViewEditEventArgs e)
        {
            if (!daXacThucAdmin) { e.Cancel = true; return; }

            gvChuyenXe.EditIndex = e.NewEditIndex;
            NapChuyenXe();
        }

        protected void GvChuyenXe_RowCancelingEdit(
            object sender,
            GridViewCancelEditEventArgs e)
        {
            if (!daXacThucAdmin) { e.Cancel = true; return; }

            gvChuyenXe.EditIndex = -1;
            NapChuyenXe();
        }

        protected void GvChuyenXe_RowUpdating(
            object sender,
            GridViewUpdateEventArgs e)
        {
            if (!daXacThucAdmin) { e.Cancel = true; return; }

            DateTime gioKhoiHanh;
            DateTime gioDen;
            decimal giaVe;

            string chuoiKhoiHanh =
                GiaTriMoi(e.NewValues, "gio_khoi_hanh");

            string chuoiGioDen =
                GiaTriMoi(e.NewValues, "gio_den_du_kien");

            string chuoiGiaVe =
                GiaTriMoi(e.NewValues, "gia_ve");

            string trangThai =
                GiaTriMoi(e.NewValues, "trang_thai");

            if (!DateTime.TryParse(
                    chuoiKhoiHanh,
                    CultureInfo.CurrentCulture,
                    DateTimeStyles.None,
                    out gioKhoiHanh)
                || !DateTime.TryParse(
                    chuoiGioDen,
                    CultureInfo.CurrentCulture,
                    DateTimeStyles.None,
                    out gioDen)
                || !decimal.TryParse(
                    chuoiGiaVe,
                    NumberStyles.Number,
                    CultureInfo.InvariantCulture,
                    out giaVe)
                || giaVe < 0)
            {
                HienThongBao(
                    "Ngày giờ hoặc giá vé không hợp lệ.",
                    true);
                e.Cancel = true;
                return;
            }

            if (trangThai != "mo_ban"
                && trangThai != "het_cho"
                && trangThai != "da_chay"
                && trangThai != "huy")
            {
                HienThongBao(
                    "Trạng thái chuyến xe không hợp lệ.",
                    true);
                e.Cancel = true;
                return;
            }

            int maChuyen = Convert.ToInt32(
                gvChuyenXe.DataKeys[e.RowIndex].Value);

            const string sql = @"
                UPDATE dbo.chuyen_xe
                SET gio_khoi_hanh = @GioKhoiHanh,
                    gio_den_du_kien = @GioDen,
                    gia_ve = @GiaVe,
                    trang_thai = @TrangThai
                WHERE ma_chuyen = @MaChuyen;";

            try
            {
                using (SqlConnection connection =
                    new SqlConnection(ConnStr))
                using (SqlCommand command =
                    new SqlCommand(sql, connection))
                {
                    command.Parameters.Add(
                        "@GioKhoiHanh",
                        SqlDbType.DateTime).Value = gioKhoiHanh;

                    command.Parameters.Add(
                        "@GioDen",
                        SqlDbType.DateTime).Value = gioDen;

                    command.Parameters.Add(
                        "@GiaVe",
                        SqlDbType.Decimal).Value = giaVe;

                    command.Parameters["@GiaVe"].Precision = 12;
                    command.Parameters["@GiaVe"].Scale = 0;

                    command.Parameters.Add(
                        "@TrangThai",
                        SqlDbType.VarChar,
                        20).Value = trangThai;

                    command.Parameters.Add(
                        "@MaChuyen",
                        SqlDbType.Int).Value = maChuyen;

                    connection.Open();
                    command.ExecuteNonQuery();
                }

                gvChuyenXe.EditIndex = -1;
                HienThongBao("Đã cập nhật chuyến xe.", false);
                NapChuyenXe();
            }
            catch (SqlException)
            {
                HienThongBao(
                    "Không thể cập nhật chuyến xe.",
                    true);
                e.Cancel = true;
            }
        }

        protected void BtnThemChuyen_Click(
            object sender,
            EventArgs e)
        {
            if (!daXacThucAdmin) { return; }

            int maTuyen;
            int maXe;
            DateTime gioKhoiHanh;
            DateTime? gioDen = null;
            decimal giaVe;

            if (!int.TryParse(ddlTuyenMoi.SelectedValue, out maTuyen)
                || !int.TryParse(ddlXeMoi.SelectedValue, out maXe)
                || !DateTime.TryParseExact(
                    txtGioKhoiHanhMoi.Text,
                    "yyyy-MM-ddTHH:mm",
                    CultureInfo.InvariantCulture,
                    DateTimeStyles.None,
                    out gioKhoiHanh)
                || !decimal.TryParse(
                    txtGiaVeMoi.Text.Trim(),
                    NumberStyles.Number,
                    CultureInfo.InvariantCulture,
                    out giaVe)
                || giaVe < 0)
            {
                HienThongBao(
                    "Chọn tuyến, xe và nhập giờ khởi hành cùng giá vé hợp lệ.",
                    true);
                return;
            }

            bool coGioDen = !string.IsNullOrWhiteSpace(txtGioDenMoi.Text);

            if (coGioDen)
            {
                DateTime gioDenNhap;

                if (!DateTime.TryParseExact(
                        txtGioDenMoi.Text,
                        "yyyy-MM-ddTHH:mm",
                        CultureInfo.InvariantCulture,
                        DateTimeStyles.None,
                        out gioDenNhap)
                    || gioDenNhap <= gioKhoiHanh)
                {
                    HienThongBao(
                        "Giờ đến dự kiến phải sau giờ khởi hành.",
                        true);
                    return;
                }

                gioDen = gioDenNhap;
            }

            const string sql = @"
                INSERT INTO dbo.chuyen_xe
                    (ma_tuyen, ma_xe, gio_khoi_hanh, gio_den_du_kien, gia_ve)
                SELECT
                    @MaTuyen, @MaXe, @GioKhoiHanh, @GioDen, @GiaVe
                WHERE EXISTS
                    (SELECT 1 FROM dbo.tuyen_xe
                     WHERE ma_tuyen = @MaTuyen AND trang_thai = 1)
                  AND EXISTS
                    (SELECT 1 FROM dbo.xe
                     WHERE ma_xe = @MaXe AND trang_thai = 'san_sang');";

            try
            {
                using (SqlConnection connection = new SqlConnection(ConnStr))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add(
                        "@MaTuyen",
                        SqlDbType.Int).Value = maTuyen;

                    command.Parameters.Add(
                        "@MaXe",
                        SqlDbType.Int).Value = maXe;

                    command.Parameters.Add(
                        "@GioKhoiHanh",
                        SqlDbType.DateTime).Value = gioKhoiHanh;

                    command.Parameters.Add(
                        "@GioDen",
                        SqlDbType.DateTime).Value = coGioDen
                            ? (object)gioDen
                            : DBNull.Value;

                    SqlParameter giaVeParameter = command.Parameters.Add(
                        "@GiaVe",
                        SqlDbType.Decimal);
                    giaVeParameter.Precision = 12;
                    giaVeParameter.Scale = 0;
                    giaVeParameter.Value = giaVe;

                    connection.Open();

                    if (command.ExecuteNonQuery() != 1)
                    {
                        HienThongBao(
                            "Tuyến không hoạt động hoặc xe không ở trạng thái sẵn sàng.",
                            true);
                        return;
                    }
                }

                NapChuyenXe();
                HienThongBao("Đã thêm chuyến xe.", false);
            }
            catch (SqlException)
            {
                HienThongBao("Không thể tạo chuyến xe.", true);
            }
        }

        protected void BtnXoaChuyen_Click(
            object sender,
            EventArgs e)
        {
            if (!daXacThucAdmin)
            {
                HienThongBao("Bạn không có quyền thực hiện thao tác này.", true);
                return;
            }

            int maChuyen;

            if (!int.TryParse(ddlChuyenXoa.SelectedValue, out maChuyen))
            {
                HienThongBao("Vui lòng chọn chuyến xe cần xóa.", true);
                return;
            }

            // Chỉ xóa khi chuyến chưa có bất kỳ đơn đặt vé nào
            const string sql = @"
                DELETE FROM dbo.chuyen_xe
                WHERE ma_chuyen = @MaChuyen
                  AND NOT EXISTS (SELECT 1 FROM dbo.dat_ve
                                  WHERE ma_chuyen = @MaChuyen);";

            const string khongXoaDuoc =
                "Không thể xóa: chuyến không tồn tại hoặc đã có vé đặt. " +
                "Nếu chuyến đã có vé, hãy đổi trạng thái sang huy.";

            try
            {
                using (SqlConnection connection = new SqlConnection(ConnStr))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@MaChuyen", SqlDbType.Int).Value = maChuyen;

                    connection.Open();

                    if (command.ExecuteNonQuery() != 1)
                    {
                        HienThongBao(khongXoaDuoc, true);
                        return;
                    }
                }
            }
            catch (SqlException exception)
            {
                // 547: vi phạm khóa ngoại (còn dữ liệu liên quan)
                HienThongBao(
                    exception.Number == 547 ? khongXoaDuoc : "Không thể xóa chuyến xe.",
                    true);
                return;
            }

            // Bỏ trạng thái sửa/chọn vì chỉ số dòng đã thay đổi
            gvChuyenXe.EditIndex = -1;
            gvChuyenXe.SelectedIndex = -1;
            pnlKhachTrenChuyen.Visible = false;

            NapChuyenXe();
            HienThongBao("Đã xóa chuyến xe #" + maChuyen + ".", false);
        }

        protected void GvChuyenXe_SelectedIndexChanged(
            object sender,
            EventArgs e)
        {
            if (!daXacThucAdmin) { return; }

            int maChuyen = Convert.ToInt32(
                gvChuyenXe.SelectedDataKey.Value);

            lblChuyenDangChon.Text = "Mã chuyến: " + maChuyen;
            pnlKhachTrenChuyen.Visible = true;

            const string sql = @"
                SELECT dv.ma_ve AS [Mã vé],
                       dv.ten_khach AS [Tên khách],
                       dv.sdt_khach AS [Số điện thoại],
                       dv.email_khach AS [Email],
                       g.so_ghe AS [Số ghế],
                       dv.trang_thai AS [Trạng thái vé]
                FROM dbo.dat_ve AS dv
                INNER JOIN dbo.chi_tiet_ve AS ct
                    ON ct.ma_dat_ve = dv.ma_dat_ve
                INNER JOIN dbo.ghe AS g
                    ON g.ma_ghe = ct.ma_ghe
                WHERE ct.ma_chuyen = @MaChuyen
                  AND dv.trang_thai <> 'da_huy'
                ORDER BY dv.ten_khach, g.so_ghe;";

            DataTable data = new DataTable();

            using (SqlConnection connection = new SqlConnection(ConnStr))
            using (SqlCommand command = new SqlCommand(sql, connection))
            using (SqlDataAdapter adapter = new SqlDataAdapter(command))
            {
                command.Parameters.Add(
                    "@MaChuyen",
                    SqlDbType.Int).Value = maChuyen;

                adapter.Fill(data);
            }

            gvKhachTrenChuyen.DataSource = data;
            gvKhachTrenChuyen.DataBind();
        }

        // LIÊN HỆ 

        private void NapLienHe()
        {
            const string sql = @"
                SELECT ma_lien_he,
                       ngay_gui,
                       ho_ten,
                       email,
                       so_dien_thoai,
                       tieu_de,
                       noi_dung,
                       phan_hoi,
                       ngay_phan_hoi,
                       CASE trang_thai
                           WHEN 'moi' THEN N'Mới'
                           WHEN 'dang_xu_ly' THEN N'Đang xử lý'
                           WHEN 'da_phan_hoi' THEN N'Đã phản hồi'
                           ELSE trang_thai
                       END AS TrangThaiHienThi
                FROM dbo.lien_he
                ORDER BY ngay_gui DESC, ma_lien_he DESC;";

            DataTable data = LayBangDuLieu(sql);

            gvLienHe.ShowHeaderWhenEmpty = true;
            gvLienHe.EmptyDataText =
                data.Rows.Count == 0
                    ? "Không có tin nhắn trong database ứng dụng đang kết nối."
                    : string.Empty;

            gvLienHe.DataSource = data;
            gvLienHe.DataBind();
        }

        protected void GvLienHe_RowCommand(
            object sender,
            GridViewCommandEventArgs e)
        {
            if (e.CommandName != "PhanHoi")
            {
                return;
            }

            if (!daXacThucAdmin)
            {
                HienThongBao("Bạn không có quyền thực hiện thao tác này.", true);
                return;
            }

            int rowIndex;

            if (!int.TryParse(Convert.ToString(e.CommandArgument), out rowIndex)
                || rowIndex < 0
                || rowIndex >= gvLienHe.DataKeys.Count)
            {
                HienThongBao("Không xác định được tin nhắn cần phản hồi.", true);
                return;
            }

            GridViewRow row = gvLienHe.Rows[rowIndex];
            TextBox txtPhanHoi = row.FindControl("txtPhanHoi") as TextBox;

            if (txtPhanHoi == null)
            {
                HienThongBao("Không đọc được nội dung phản hồi.", true);
                return;
            }

            string phanHoi = txtPhanHoi.Text.Trim();

            if (string.IsNullOrWhiteSpace(phanHoi) || phanHoi.Length > 4000)
            {
                HienThongBao("Phản hồi không được để trống và tối đa 4.000 ký tự.", true);
                return;
            }

            int maAdmin;

            if (!int.TryParse(
                Convert.ToString(Session["MaNguoiDung"]),
                out maAdmin))
            {
                HienThongBao("Không xác định được tài khoản admin.", true);
                return;
            }

            const string sql = @"
                UPDATE dbo.lien_he
                SET phan_hoi = @PhanHoi,
                    trang_thai = 'da_phan_hoi',
                    admin_phan_hoi = @AdminPhanHoi,
                    ngay_phan_hoi = GETDATE()
                WHERE ma_lien_he = @MaLienHe;";

            try
            {
                using (SqlConnection connection = new SqlConnection(ConnStr))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@PhanHoi", SqlDbType.NVarChar, -1)
                        .Value = phanHoi;
                    command.Parameters.Add("@AdminPhanHoi", SqlDbType.Int)
                        .Value = maAdmin;
                    command.Parameters.Add("@MaLienHe", SqlDbType.Int)
                        .Value = gvLienHe.DataKeys[rowIndex].Value;

                    connection.Open();

                    if (command.ExecuteNonQuery() != 1)
                    {
                        HienThongBao("Không tìm thấy tin nhắn cần phản hồi.", true);
                        return;
                    }
                }

                NapLienHe();
                HienThongBao("Đã lưu phản hồi.", false);
            }
            catch (SqlException)
            {
                HienThongBao("Không thể lưu phản hồi vào cơ sở dữ liệu.", true);
            }
        }

        // HÀM DÙNG CHUNG 

        private static string GiaTriMoi(
            System.Collections.Specialized.IOrderedDictionary values,
            string tenCot)
        {
            object value = values[tenCot];
            return value == null ? string.Empty : Convert.ToString(value);
        }

        private void HienThongBao(string noiDung, bool laLoi)
        {
            lblThongBao.Text = Server.HtmlEncode(noiDung);
            lblThongBao.CssClass = laLoi
                ? "admin-message admin-error"
                : "admin-message admin-success";
            lblThongBao.Visible = true;
        }
    }
}
