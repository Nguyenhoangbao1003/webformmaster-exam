using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace webformmaster_exam
{
    public partial class LienHe : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void btnGui_Click(object sender, EventArgs e)
        {
            Page.Validate("lienhe");

            if (!Page.IsValid)
            {
                return;
            }

            string hoTen = txtHoTen.Text.Trim();
            string email = txtEmail.Text.Trim();
            string sdt = txtSdt.Text.Trim();
            string tieuDe = txtTieuDe.Text.Trim();
            string noiDung = txtNoiDung.Text.Trim();

            int maNguoiDung;
            object nguoiDung = int.TryParse(
                Convert.ToString(Session["MaNguoiDung"]),
                out maNguoiDung)
                    ? (object)maNguoiDung
                    : DBNull.Value;

            const string sql = @"
                INSERT INTO dbo.lien_he
                    (ma_nguoi_dung, ho_ten, email, so_dien_thoai, tieu_de, noi_dung)
                VALUES
                    (@MaNguoiDung, @HoTen, @Email, @SoDienThoai, @TieuDe, @NoiDung);";

            try
            {
                string connectionString = ConfigurationManager
                    .ConnectionStrings["BanVeXeKhach"]
                    .ConnectionString;

                using (SqlConnection connection = new SqlConnection(connectionString))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@MaNguoiDung", SqlDbType.Int).Value =
                        nguoiDung;
                    command.Parameters.Add("@HoTen", SqlDbType.NVarChar, 100).Value =
                        hoTen;
                    command.Parameters.Add("@Email", SqlDbType.VarChar, 150).Value =
                        email;
                    command.Parameters.Add("@SoDienThoai", SqlDbType.VarChar, 15).Value =
                        string.IsNullOrWhiteSpace(sdt) ? (object)DBNull.Value : sdt;
                    command.Parameters.Add("@TieuDe", SqlDbType.NVarChar, 200).Value =
                        tieuDe;
                    command.Parameters.Add("@NoiDung", SqlDbType.NVarChar, -1).Value =
                        noiDung;

                    connection.Open();
                    command.ExecuteNonQuery();
                }

                lblThongBao.Text =
                    "Cảm ơn " + Server.HtmlEncode(hoTen)
                    + "! Chúng tôi đã nhận được tin nhắn và sẽ phản hồi sớm.";
                pnlThongBao.Visible = true;

                txtHoTen.Text = string.Empty;
                txtEmail.Text = string.Empty;
                txtSdt.Text = string.Empty;
                txtTieuDe.Text = string.Empty;
                txtNoiDung.Text = string.Empty;
            }
            catch (Exception)
            {
                lblThongBao.Text = "Chưa gửi được tin nhắn. Vui lòng thử lại sau.";
                pnlThongBao.Visible = true;
            }
        }
    }
}
