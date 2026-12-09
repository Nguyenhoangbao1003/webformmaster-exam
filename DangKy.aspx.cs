using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;


namespace webformmaster_exam
{
    public partial class DangKy : System.Web.UI.Page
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
            // Đã đăng nhập thì không cần đăng ký nữa
            if (Session["MaNguoiDung"] != null)
            {
                Response.Redirect("~/trangchu.aspx");
                return;
            }

            if (!IsPostBack)
            {
                // Giữ returnUrl (ví dụ trang đặt vé) khi chuyển sang trang đăng nhập
                string ru = Request.QueryString["returnUrl"];
                if (LaUrlNoiBo(ru))
                {
                    lnkDangNhap.NavigateUrl = "~/DangNhap.aspx?returnUrl=" + Server.UrlEncode(ru);
                }
            }
        }

        protected void BtnDangKy_Click(object sender, EventArgs e)
        {
            Page.Validate("dangky");

            if (!Page.IsValid)
            {
                return;
            }

            pnlLoi.Visible = false;

            string hoTen = tbHoTen.Text.Trim();
            string email = tbEmail.Text.Trim().ToLowerInvariant();
            string soDienThoai = tbSdt.Text.Trim();
            string matKhau = tbMatKhau.Text;

            try
            {
                int maNguoiDung = TaoTaiKhoan(
                    hoTen,
                    email,
                    soDienThoai,
                    matKhau);

                Session["MaNguoiDung"] = maNguoiDung;
                Session["HoTen"] = hoTen;
                Session["VaiTro"] = "khach_hang";
                Session["Sdt"] = soDienThoai;
                Session["Email"] = email;

                string returnUrl = Request.QueryString["returnUrl"];

                Response.Redirect(
                    LaUrlNoiBo(returnUrl)
                        ? returnUrl
                        : "~/trangchu.aspx",
                    false);

                Context.ApplicationInstance.CompleteRequest();
            }
            catch (SqlException ex)
            {
                XuLyLoiSql(ex);
            }
            catch (Exception)
            {
                HienLoi("Không thể tạo tài khoản. Vui lòng kiểm tra lại dữ liệu.");
            }
        }

        private void HienLoi(string noiDung)
        {
            lblLoi.Text = Server.HtmlEncode(noiDung);
            pnlLoi.Visible = true;
        }

        // Chỉ cho chuyển hướng tới đường dẫn trong cùng website (chống open redirect)
        private static bool LaUrlNoiBo(string url)
        {
            return !string.IsNullOrEmpty(url)
                && url.StartsWith("/")
                && !url.StartsWith("//")
                && !url.StartsWith("/\\");
        }

        private int TaoTaiKhoan(
            string hoTen,
            string email,
            string soDienThoai,
            string matKhau)
        {
            const string sql = @"
                INSERT INTO dbo.nguoi_dung
                (
                    ho_ten,
                    email,
                    so_dien_thoai,
                    mat_khau
                )
                VALUES
                (
                    @HoTen,
                    @Email,
                    @SoDienThoai,
                    @MatKhau
                );

                SELECT CONVERT(INT, SCOPE_IDENTITY());";

            using (SqlConnection connection = new SqlConnection(ConnStr))
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                command.CommandType = CommandType.Text;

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
                    "@MatKhau",
                    SqlDbType.VarChar,
                    255).Value = matKhau;

                connection.Open();

                object result = command.ExecuteScalar();

                if (result == null || result == DBNull.Value)
                {
                    throw new InvalidOperationException(
                        "Không lấy được mã người dùng sau khi đăng ký.");
                }

                return Convert.ToInt32(result);
            }
        }

        private void XuLyLoiSql(SqlException ex)
        {
            if (ex.Number == 2601 || ex.Number == 2627)
            {
                HienLoi("Email hoặc số điện thoại đã được đăng ký.");
            }
            else if (ex.Number == 547)
            {
                HienLoi("Dữ liệu đăng ký không phù hợp với điều kiện của cơ sở dữ liệu.");
            }
            else if (ex.Number == 208)
            {
                HienLoi("Không tìm thấy bảng dbo.nguoi_dung.");
            }
            else if (ex.Number == 207)
            {
                HienLoi("Tên cột trong bảng nguoi_dung không chính xác.");
            }
            else
            {
                HienLoi("Lỗi SQL " + ex.Number + ": " + ex.Message);
            }
        }

        private void KiemTraKetNoi()
        {
            using (SqlConnection connection = new SqlConnection(ConnStr))
            using (SqlCommand command = new SqlCommand(
                "SELECT DB_NAME(), physical_name FROM sys.database_files",
                connection))
            {
                connection.Open();

                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        string tenDatabase = Convert.ToString(reader[0]);
                        string duongDanFile = Convert.ToString(reader[1]);

                        HienLoi(
                            "Database: " + tenDatabase +
                            "<br/>File: " + Server.HtmlEncode(duongDanFile));
                    }
                }
            }
        }
    }
}
