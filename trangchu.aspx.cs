using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI.WebControls;

namespace webformmaster_exam
{
    public partial class WebForm1 : System.Web.UI.Page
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
            if (!IsPostBack)
            {
                NapBenXe();

                txtNgay.Text = DateTime.Today.ToString(
                    "yyyy-MM-dd",
                    CultureInfo.InvariantCulture);

                NapChuyenSapChay();
            }
        }

        protected void BtnTim_Click(object sender, EventArgs e)
        {
            string url = "LichTrinh.aspx?di="
                + Server.UrlEncode(ddlDiemDi.SelectedValue)
                + "&den="
                + Server.UrlEncode(ddlDiemDen.SelectedValue)
                + "&ngay="
                + Server.UrlEncode(txtNgay.Text);

            Response.Redirect(url);
        }

        private void NapBenXe()
        {
            const string sql = @"
                SELECT DISTINCT tinh_thanh
                FROM dbo.ben_xe
                ORDER BY tinh_thanh;";

            using (SqlConnection connection = new SqlConnection(ConnStr))
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                connection.Open();

                ddlDiemDi.Items.Clear();
                ddlDiemDen.Items.Clear();

                ddlDiemDi.Items.Add(
                    new ListItem("-- Tất cả --", string.Empty));

                ddlDiemDen.Items.Add(
                    new ListItem("-- Tất cả --", string.Empty));

                using (SqlDataReader reader = command.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        string tinhThanh =
                            Convert.ToString(reader["tinh_thanh"]);

                        ddlDiemDi.Items.Add(
                            new ListItem(tinhThanh, tinhThanh));

                        ddlDiemDen.Items.Add(
                            new ListItem(tinhThanh, tinhThanh));
                    }
                }
            }
        }

        private void NapChuyenSapChay()
        {
            DataTable data = LayChuyen(
                string.Empty,
                string.Empty,
                null);

            DataTable ketQua = data.Clone();
            DateTime hienTai = DateTime.Now;
            int soLuong = 0;

            foreach (DataRow row in data.Rows)
            {
                DateTime gioKhoiHanh =
                    Convert.ToDateTime(row["GioKhoiHanh"]);

                int choTrong =
                    Convert.ToInt32(row["ChoTrong"]);

                if (gioKhoiHanh < hienTai || choTrong <= 0)
                {
                    continue;
                }

                ketQua.ImportRow(row);
                soLuong++;

                if (soLuong >= 5)
                {
                    break;
                }
            }

            rptChuyen.DataSource = ketQua;
            rptChuyen.DataBind();

            lblKhongCoChuyen.Visible = ketQua.Rows.Count == 0;
        }

        private DataTable LayChuyen(
            string diemDi,
            string diemDen,
            DateTime? ngay)
        {
            DataTable data = new DataTable();

            using (SqlConnection connection = new SqlConnection(ConnStr))
            using (SqlCommand command = new SqlCommand(
                "sp_TimChuyen",
                connection))
            {
                command.CommandType = CommandType.StoredProcedure;

                command.Parameters.Add(
                    "@DiemDi",
                    SqlDbType.NVarChar,
                    100).Value = string.IsNullOrWhiteSpace(diemDi)
                        ? (object)DBNull.Value
                        : diemDi;

                command.Parameters.Add(
                    "@DiemDen",
                    SqlDbType.NVarChar,
                    100).Value = string.IsNullOrWhiteSpace(diemDen)
                        ? (object)DBNull.Value
                        : diemDen;

                command.Parameters.Add(
                    "@Ngay",
                    SqlDbType.Date).Value = ngay.HasValue
                        ? (object)ngay.Value.Date
                        : DBNull.Value;

                using (SqlDataAdapter adapter =
                    new SqlDataAdapter(command))
                {
                    adapter.Fill(data);
                }
            }

            return data;
        }
    }
}
