using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace webformmaster_exam
{
    public partial class TraCuuVe : System.Web.UI.Page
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
                // Nếu khách đã đăng nhập, có thể lấy sẵn số điện thoại
                if (Session["Sdt"] != null)
                {
                    txtSdt.Text = Convert.ToString(Session["Sdt"]);
                }
            }
        }

        protected override void OnPreRender(EventArgs e)
        {
            base.OnPreRender(e);

            if (Session["MaNguoiDung"] != null)
            {
                btnVeCuaToi.Visible = true;
            }
        }

        protected void btnTraCuu_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            pnlKetQua.Visible = false;
            pnlKhongThay.Visible = false;

            string maVe = txtMaVe.Text.Trim().ToUpper();
            string sdt = txtSdt.Text.Trim();

            const string sql = @"
                SELECT TOP 1
                    dv.ma_ve,
                    dv.ten_khach,
                    dv.trang_thai,
                    dv.tong_tien,
                    cx.gio_khoi_hanh,
                    x.bien_so,
                    b1.tinh_thanh + N' → ' + b2.tinh_thanh AS tuyen,
                    STRING_AGG(g.so_ghe, ', ') WITHIN GROUP (ORDER BY g.so_ghe) AS ghe
                FROM dbo.dat_ve AS dv
                INNER JOIN dbo.chuyen_xe AS cx
                    ON cx.ma_chuyen = dv.ma_chuyen
                INNER JOIN dbo.tuyen_xe AS tx
                    ON tx.ma_tuyen = cx.ma_tuyen
                INNER JOIN dbo.ben_xe AS b1
                    ON b1.ma_ben_xe = tx.ben_di
                INNER JOIN dbo.ben_xe AS b2
                    ON b2.ma_ben_xe = tx.ben_den
                INNER JOIN dbo.xe AS x
                    ON x.ma_xe = cx.ma_xe
                LEFT JOIN dbo.chi_tiet_ve AS ct
                    ON ct.ma_dat_ve = dv.ma_dat_ve
                LEFT JOIN dbo.ghe AS g
                    ON g.ma_ghe = ct.ma_ghe
                WHERE dv.ma_ve = @MaVe
                  AND dv.sdt_khach = @Sdt
                GROUP BY dv.ma_ve, dv.ten_khach, dv.trang_thai, dv.tong_tien,
                         cx.gio_khoi_hanh, x.bien_so, b1.tinh_thanh, b2.tinh_thanh;";
            lblMaVe.Text = maVe;
            lblSdt.Text = sdt;
            try
            {
                using (SqlConnection connection = new SqlConnection(ConnStr))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@MaVe", SqlDbType.VarChar, 12).Value = maVe;
                    command.Parameters.Add("@Sdt", SqlDbType.VarChar, 15).Value = sdt;

                    connection.Open();

                    using (SqlDataReader reader = command.ExecuteReader())
                    {
                        if (!reader.Read())
                        {
                            pnlKhongThay.Visible = true;
                            return;
                        }

                        lblMaVe.Text = Convert.ToString(reader["ma_ve"]);
                        lblKhach.Text = Convert.ToString(reader["ten_khach"]);
                        lblTuyen.Text = Convert.ToString(reader["tuyen"]);
                        lblGio.Text = Convert.ToDateTime(reader["gio_khoi_hanh"])
                            .ToString("HH:mm dd/MM/yyyy");
                        lblBienSo.Text = Convert.ToString(reader["bien_so"]);

                        object gheObj = reader["ghe"];
                        lblGhe.Text = (gheObj == null || gheObj == DBNull.Value)
                            ? string.Empty
                            : Convert.ToString(gheObj);

                        lblTien.Text = Convert.ToInt64(reader["tong_tien"])
                            .ToString("N0") + " đ";

                        HienTrangThai(Convert.ToString(reader["trang_thai"]));
                        pnlKetQua.Visible = true;
                    }
                }
            }
            catch (SqlException)
            {
                pnlKhongThay.Visible = true;
            }
        }

        protected void BtnVeCuaToi_Click(object sender, EventArgs e)
        {
            if (Session["MaNguoiDung"] == null)
            {
                return;
            }

            int maNguoiDung = Convert.ToInt32(Session["MaNguoiDung"]);

            const string sql = @"
                SELECT dv.ma_ve,
                       b1.tinh_thanh + N' → ' + b2.tinh_thanh AS tuyen,
                       cx.gio_khoi_hanh,
                       dv.trang_thai,
                       dv.tong_tien
                FROM dbo.dat_ve AS dv
                INNER JOIN dbo.chuyen_xe AS cx
                    ON cx.ma_chuyen = dv.ma_chuyen
                INNER JOIN dbo.tuyen_xe AS tx
                    ON tx.ma_tuyen = cx.ma_tuyen
                INNER JOIN dbo.ben_xe AS b1
                    ON b1.ma_ben_xe = tx.ben_di
                INNER JOIN dbo.ben_xe AS b2
                    ON b2.ma_ben_xe = tx.ben_den
                WHERE dv.ma_nguoi_dung = @MaNguoiDung
                ORDER BY cx.gio_khoi_hanh DESC;";

            try
            {
                using (SqlConnection connection = new SqlConnection(ConnStr))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@MaNguoiDung", SqlDbType.Int)
                        .Value = maNguoiDung;

                    DataTable data = new DataTable();
                    using (SqlDataAdapter adapter = new SqlDataAdapter(command))
                    {
                        adapter.Fill(data);
                    }

                    gvVeCuaToi.DataSource = data;
                    gvVeCuaToi.DataBind();
                    gvVeCuaToi.Visible = true;
                }
            }
            catch (SqlException)
            {
                // Xử lý lỗi nếu cần
            }
        }

        private void HienTrangThai(string tt)
        {
            switch (tt)
            {
                case "da_thanh_toan":
                    lblTrangThai.Text = "Đã thanh toán";
                    lblTrangThai.CssClass = "vx-badge ok";
                    break;
                case "cho_thanh_toan":
                    lblTrangThai.Text = "Chờ thanh toán";
                    lblTrangThai.CssClass = "vx-badge warn";
                    break;
                default:
                    lblTrangThai.Text = "Đã hủy";
                    lblTrangThai.CssClass = "vx-badge bad";
                    break;
            }
        }
    }
}
