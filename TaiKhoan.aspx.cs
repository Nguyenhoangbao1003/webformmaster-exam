using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace webformmaster_exam
{
    public partial class TaiKhoan : Page
    {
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
            if (Session["MaNguoiDung"] == null)
            {
                Response.Redirect(
                    "~/DangNhap.aspx?returnUrl=/TaiKhoan.aspx",
                    false);

                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!IsPostBack)
            {
                NapThongTin();
                DatTrangThaiXem();
            }
        }

        private void NapThongTin()
        {
            int maNguoiDung = Convert.ToInt32(
                Session["MaNguoiDung"]);

            const string sql = @"
                SELECT ho_ten,
                       email,
                       so_dien_thoai,
                       vai_tro
                FROM dbo.nguoi_dung
                WHERE ma_nguoi_dung = @MaNguoiDung
                  AND trang_thai = 'hoat_dong';";

            try
            {
                using (SqlConnection connection =
                    new SqlConnection(ConnStr))
                using (SqlCommand command =
                    new SqlCommand(sql, connection))
                {
                    command.Parameters.Add(
                        "@MaNguoiDung",
                        SqlDbType.Int).Value = maNguoiDung;

                    connection.Open();

                    using (SqlDataReader reader =
                        command.ExecuteReader())
                    {
                        if (!reader.Read())
                        {
                            DangXuatVeDangNhap();
                            return;
                        }

                        txtHoTen.Text =
                            Convert.ToString(reader["ho_ten"]);

                        txtEmail.Text =
                            Convert.ToString(reader["email"]);

                        txtSoDienThoai.Text =
                            Convert.ToString(
                                reader["so_dien_thoai"]);

                        lblVaiTro.Text =
                            Convert.ToString(reader["vai_tro"]);
                    }
                }
            }
            catch (SqlException)
            {
                HienLoi(
                    "Không thể tải thông tin tài khoản.");
            }
        }

        protected void BtnChinhSua_Click(
            object sender,
            EventArgs e)
        {
            XoaThongBao();

            txtHoTen.ReadOnly = false;
            txtEmail.ReadOnly = false;
            txtSoDienThoai.ReadOnly = false;

            btnChinhSua.Visible = false;
            btnLuu.Visible = true;
            btnHuy.Visible = true;
        }

        protected void BtnHuy_Click(
            object sender,
            EventArgs e)
        {
            NapThongTin();
            XoaThongBao();
            DatTrangThaiXem();
        }

        protected void BtnLuu_Click(
            object sender,
            EventArgs e)
        {
            Page.Validate("thongTin");

            if (!Page.IsValid)
            {
                DatTrangThaiSua();
                return;
            }

            int maNguoiDung = Convert.ToInt32(
                Session["MaNguoiDung"]);

            string hoTen = txtHoTen.Text.Trim();
            string email = txtEmail.Text.Trim()
                .ToLowerInvariant();
            string soDienThoai =
                txtSoDienThoai.Text.Trim();

            const string sql = @"
                UPDATE dbo.nguoi_dung
                SET ho_ten = @HoTen,
                    email = @Email,
                    so_dien_thoai = @SoDienThoai
                WHERE ma_nguoi_dung = @MaNguoiDung
                  AND trang_thai = 'hoat_dong';";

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
                        100).Value = hoTen;

                    command.Parameters.Add(
                        "@Email",
                        SqlDbType.VarChar,
                        150).Value = email;

                    command.Parameters.Add(
                        "@SoDienThoai",
                        SqlDbType.VarChar,
                        15).Value = soDienThoai;

                    command.Parameters.Add(
                        "@MaNguoiDung",
                        SqlDbType.Int).Value = maNguoiDung;

                    connection.Open();

                    if (command.ExecuteNonQuery() != 1)
                    {
                        HienLoi(
                            "Không thể cập nhật thông tin tài khoản.");
                        DatTrangThaiSua();
                        return;
                    }
                }

                Session["HoTen"] = hoTen;
                Session["Email"] = email;
                Session["Sdt"] = soDienThoai;

                lblThanhCong.Text =
                    "Lưu thay đổi thành công.";

                lblThanhCong.Visible = true;
                lblLoi.Visible = false;

                DatTrangThaiXem();
            }
            catch (SqlException exception)
            {
                if (exception.Number == 2601
                    || exception.Number == 2627)
                {
                    HienLoi(
                        "Email hoặc số điện thoại đã được sử dụng.");
                }
                else
                {
                    HienLoi(
                        "Có lỗi xảy ra khi lưu thông tin tài khoản.");
                }

                DatTrangThaiSua();
            }
        }

        protected void BtnDoiMatKhau_Click(
            object sender,
            EventArgs e)
        {
            XoaThongBao();
            Page.Validate("doiMatKhau");

            if (!Page.IsValid)
            {
                return;
            }

            string matKhauHienTai = txtMatKhauHienTai.Text;
            string matKhauMoi = txtMatKhauMoi.Text;

            if (matKhauMoi.Length < 6 || matKhauMoi.Length > 255)
            {
                HienLoi("Mật khẩu mới phải có từ 6 đến 255 ký tự.");
                return;
            }

            if (!string.Equals(
                matKhauMoi,
                txtXacNhanMatKhau.Text,
                StringComparison.Ordinal))
            {
                HienLoi("Mật khẩu xác nhận không khớp.");
                return;
            }

            if (string.Equals(
                matKhauHienTai,
                matKhauMoi,
                StringComparison.Ordinal))
            {
                HienLoi("Mật khẩu mới phải khác mật khẩu hiện tại.");
                return;
            }

            int maNguoiDung = Convert.ToInt32(Session["MaNguoiDung"]);

            const string sql = @"
                UPDATE dbo.nguoi_dung
                SET mat_khau = @MatKhauMoi
                WHERE ma_nguoi_dung = @MaNguoiDung
                  AND trang_thai = 'hoat_dong'
                  AND mat_khau = @MatKhauHienTai;";

            try
            {
                using (SqlConnection connection = new SqlConnection(ConnStr))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add(
                        "@MatKhauMoi",
                        SqlDbType.VarChar,
                        255).Value = matKhauMoi;

                    command.Parameters.Add(
                        "@MaNguoiDung",
                        SqlDbType.Int).Value = maNguoiDung;

                    command.Parameters.Add(
                        "@MatKhauHienTai",
                        SqlDbType.VarChar,
                        255).Value = matKhauHienTai;

                    connection.Open();

                    if (command.ExecuteNonQuery() != 1)
                    {
                        HienLoi("Mật khẩu hiện tại không đúng hoặc tài khoản không hoạt động.");
                        return;
                    }
                }

                txtMatKhauHienTai.Text = string.Empty;
                txtMatKhauMoi.Text = string.Empty;
                txtXacNhanMatKhau.Text = string.Empty;

                lblThanhCong.Text = "Đổi mật khẩu thành công.";
                lblThanhCong.Visible = true;
                lblLoi.Visible = false;
            }
            catch (SqlException)
            {
                HienLoi("Không thể đổi mật khẩu. Vui lòng thử lại.");
            }
        }

        private void DatTrangThaiXem()
        {
            txtHoTen.ReadOnly = true;
            txtEmail.ReadOnly = true;
            txtSoDienThoai.ReadOnly = true;

            btnChinhSua.Visible = true;
            btnLuu.Visible = false;
            btnHuy.Visible = false;
        }

        private void DatTrangThaiSua()
        {
            txtHoTen.ReadOnly = false;
            txtEmail.ReadOnly = false;
            txtSoDienThoai.ReadOnly = false;

            btnChinhSua.Visible = false;
            btnLuu.Visible = true;
            btnHuy.Visible = true;
        }

        private void XoaThongBao()
        {
            lblLoi.Visible = false;
            lblThanhCong.Visible = false;
        }

        private void HienLoi(string noiDung)
        {
            lblLoi.Text = Server.HtmlEncode(noiDung);
            lblLoi.Visible = true;
            lblThanhCong.Visible = false;
        }

        private void DangXuatVeDangNhap()
        {
            Session.Clear();
            Session.Abandon();

            Response.Redirect(
                "~/DangNhap.aspx",
                false);

            Context.ApplicationInstance.CompleteRequest();
        }

        protected void BtnDangXuat_Click(
            object sender,
            EventArgs e)
        {
            Session.Clear();
            Session.Abandon();

            Response.Redirect(
                "~/trangchu.aspx",
                false);

            Context.ApplicationInstance.CompleteRequest();
        }

        protected void Page_PreRender(
            object sender,
            EventArgs e)
        {
            lnkQuanTri.Visible = string.Equals(
                Convert.ToString(Session["VaiTro"]),
                "admin",
                StringComparison.OrdinalIgnoreCase);
        }
    }
}