using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace webformmaster_exam
{
    public partial class LichTrinh : Page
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
                txtNgay.Text = DateTime.Today.ToString("yyyy-MM-dd");
                NapChuyen();
            }
        }

        protected void BtnTim_Click(object sender, EventArgs e)
        {
            NapChuyen();
        }

        private void NapBenXe()
        {
            ddlDiemDi.Items.Clear();
            ddlDiemDen.Items.Clear();

            ddlDiemDi.Items.Add(new ListItem("Tất cả điểm đi", string.Empty));
            ddlDiemDen.Items.Add(new ListItem("Tất cả điểm đến", string.Empty));

            const string sql = @"
                SELECT DISTINCT tinh_thanh
                FROM dbo.ben_xe
                ORDER BY tinh_thanh;";

            using (SqlConnection connection = new SqlConnection(ConnStr))
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                connection.Open();

                using (SqlDataReader reader = command.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        string tinhThanh = Convert.ToString(reader["tinh_thanh"]);

                        ddlDiemDi.Items.Add(new ListItem(tinhThanh, tinhThanh));
                        ddlDiemDen.Items.Add(new ListItem(tinhThanh, tinhThanh));
                    }
                }
            }
        }

        private void NapChuyen()
        {
            DateTime ngay;

            if (!DateTime.TryParseExact(
                txtNgay.Text,
                "yyyy-MM-dd",
                CultureInfo.InvariantCulture,
                DateTimeStyles.None,
                out ngay))
            {
                rptChuyen.Visible = false;
                lblTrong.Text = "Vui lòng chọn ngày hợp lệ.";
                lblTrong.Visible = true;
                return;
            }

            const string sql = @"
                SELECT
                    cx.ma_chuyen AS MaChuyen,
                    ben_di.tinh_thanh AS DiemDi,
                    ben_den.tinh_thanh AS DiemDen,
                    cx.gio_khoi_hanh AS GioKhoiHanh,
                    cx.gio_den_du_kien AS GioDen,
                    lx.ten_loai AS LoaiXe,
                    cx.gia_ve AS GiaVe,
                    CASE
                        WHEN lx.so_cho - dat.SoGheDaDat > 0
                            THEN lx.so_cho - dat.SoGheDaDat
                        ELSE 0
                    END AS ChoTrong
                FROM dbo.chuyen_xe AS cx
                INNER JOIN dbo.tuyen_xe AS tx
                    ON tx.ma_tuyen = cx.ma_tuyen
                INNER JOIN dbo.ben_xe AS ben_di
                    ON ben_di.ma_ben_xe = tx.ben_di
                INNER JOIN dbo.ben_xe AS ben_den
                    ON ben_den.ma_ben_xe = tx.ben_den
                INNER JOIN dbo.xe AS x
                    ON x.ma_xe = cx.ma_xe
                INNER JOIN dbo.loai_xe AS lx
                    ON lx.ma_loai_xe = x.ma_loai_xe
                OUTER APPLY
                (
                    SELECT COUNT(DISTINCT ct.ma_ghe) AS SoGheDaDat
                    FROM dbo.chi_tiet_ve AS ct
                    INNER JOIN dbo.dat_ve AS dv
                        ON dv.ma_dat_ve = ct.ma_dat_ve
                    WHERE ct.ma_chuyen = cx.ma_chuyen
                      AND dv.trang_thai <> 'da_huy'
                ) AS dat
                WHERE cx.gio_khoi_hanh >= @TuNgay
                  AND cx.gio_khoi_hanh < @DenNgay
                  AND cx.trang_thai IN ('mo_ban', 'het_cho')
                  AND (@DiemDi = N'' OR ben_di.tinh_thanh = @DiemDi)
                  AND (@DiemDen = N'' OR ben_den.tinh_thanh = @DiemDen)
                ORDER BY cx.gio_khoi_hanh;";

            DateTime denNgay = ngay.AddDays(1);
            DataTable data = new DataTable();

            try
            {
                using (SqlConnection connection = new SqlConnection(ConnStr))
                using (SqlCommand command = new SqlCommand(sql, connection))
                using (SqlDataAdapter adapter = new SqlDataAdapter(command))
                {
                    command.Parameters.Add("@TuNgay", SqlDbType.DateTime)
                        .Value = ngay.Date;
                    command.Parameters.Add("@DenNgay", SqlDbType.DateTime)
                        .Value = denNgay.Date;
                    command.Parameters.Add("@DiemDi", SqlDbType.NVarChar, 100)
                        .Value = ddlDiemDi.SelectedValue;
                    command.Parameters.Add("@DiemDen", SqlDbType.NVarChar, 100)
                        .Value = ddlDiemDen.SelectedValue;

                    adapter.Fill(data);
                }

                rptChuyen.DataSource = data;
                rptChuyen.DataBind();
                rptChuyen.Visible = data.Rows.Count > 0;

                lblTrong.Text =
                    "Không tìm thấy chuyến phù hợp trong ngày đã chọn.";
                lblTrong.Visible = data.Rows.Count == 0;
            }
            catch (SqlException)
            {
                rptChuyen.Visible = false;
                lblTrong.Text = "Không thể tải lịch trình. Vui lòng thử lại.";
                lblTrong.Visible = true;
            }
        }
    }
}
