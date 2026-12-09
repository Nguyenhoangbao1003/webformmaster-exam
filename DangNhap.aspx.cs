using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace webformmaster_exam
{
    public partial class DangNhap1 : Page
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
        }

        protected void BtnLogin_Click(object sender, EventArgs e)
        {
            Page.Validate("dangnhap");

            if (!Page.IsValid)
            {
                return;
            }

            lblLoi.Visible = false;

            string taiKhoan = userName.Text.Trim().ToLowerInvariant();
            string matKhau = pass.Text;

            try
            {
                using (SqlConnection connection = new SqlConnection(ConnStr))
                using (SqlCommand command = new SqlCommand(
                    @"
                    SELECT TOP 1
                        ma_nguoi_dung,
                        ho_ten,
                        email,
                        so_dien_thoai,
                        vai_tro
                    FROM dbo.nguoi_dung
                    WHERE
                        (LOWER(email) = @TaiKhoan
                         OR so_dien_thoai = @TaiKhoan)
                        AND mat_khau = @MatKhau",
                    connection))
                {
                    command.CommandType = CommandType.Text;

                    command.Parameters.Add(
                        "@TaiKhoan",
                        SqlDbType.VarChar,
                        150).Value = taiKhoan;

                    command.Parameters.Add(
                        "@MatKhau",
                        SqlDbType.VarChar,
                        255).Value = matKhau;

                    connection.Open();

                    using (SqlDataReader reader = command.ExecuteReader())
                    {
                        if (!reader.Read())
                        {
                            HienLoi(
                                "Email, số điện thoại hoặc mật khẩu không đúng.");
                            return;
                        }

                        Session["MaNguoiDung"] =
                            Convert.ToInt32(reader["ma_nguoi_dung"]);

                        Session["HoTen"] =
                            Convert.ToString(reader["ho_ten"]);

                        Session["Email"] =
                            Convert.ToString(reader["email"]);

                        Session["Sdt"] =
                            Convert.ToString(reader["so_dien_thoai"]);

                        Session["VaiTro"] =
                            Convert.ToString(reader["vai_tro"]);
                    }
                }

                ChuyenTrangSauDangNhap();
            }
            catch (SqlException)
            {
                HienLoi(
                    "Không thể kết nối hoặc truy vấn cơ sở dữ liệu.");
            }
        }

        private void ChuyenTrangSauDangNhap()
        {
            string returnUrl = Request.QueryString["returnUrl"];

            Response.Redirect(
                LaUrlNoiBo(returnUrl)
                    ? returnUrl
                    : "~/trangchu.aspx",
                false);

            Context.ApplicationInstance.CompleteRequest();
        }

        private void HienLoi(string noiDung)
        {
            lblLoi.Text = Server.HtmlEncode(noiDung);
            lblLoi.Visible = true;
        }

        private static bool LaUrlNoiBo(string url)
        {
            return !string.IsNullOrWhiteSpace(url)
                && url.StartsWith("/")
                && !url.StartsWith("//")
                && !url.StartsWith("/\\");
        }
    }
}