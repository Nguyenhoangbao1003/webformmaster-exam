using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace webformmaster_exam
{
    public partial class DatVe : System.Web.UI.Page
    {
        private int maChuyen;

        private string ConnStr
        {
            get { return ConfigurationManager.ConnectionStrings["BanVeXeKhach"].ConnectionString; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            //  Bắt buộc đăng nhập mới được đặt vé
            if (Session["MaNguoiDung"] == null)
            {
                Response.Redirect("DangNhap.aspx?returnUrl=" + Server.UrlEncode(Request.RawUrl));
                return;
            }

            //  Phải có mã chuyến hợp lệ
            if (!int.TryParse(Request.QueryString["id"], out maChuyen))
            {
                Response.Redirect("LichTrinh.aspx");
                return;
            }

            DataRow chuyen = LayChuyen();
            if (chuyen == null)
            {
                Response.Redirect("LichTrinh.aspx");
                return;
            }

            HienThiChuyen(chuyen);

            if (!IsPostBack)
            {
                txtHoTen.Text = Convert.ToString(Session["HoTen"]);
                txtSdt.Text = Convert.ToString(Session["Sdt"]);
                txtEmail.Text = Convert.ToString(Session["Email"]);
                NapGhe(null);
            }
        }

        protected void BtnDat_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            pnlLoi.Visible = false;

            // Các ghế được chọn (checkbox name="ghe")
            HashSet<int> chon = new HashSet<int>();
            string[] ds = Request.Form.GetValues("ghe");
            if (ds != null)
            {
                foreach (string s in ds)
                {
                    int g;
                    if (int.TryParse(s, out g))
                    {
                        chon.Add(g);
                    }
                }
            }

            if (chon.Count == 0)
            {
                BaoLoi("Vui lòng chọn ít nhất một ghế.");
                NapGhe(chon);
                return;
            }
            if (chon.Count > 6)
            {
                BaoLoi("Mỗi lần chỉ được đặt tối đa 6 ghế.");
                NapGhe(chon);
                return;
            }

            string maVe;
            try
            {
                using (SqlConnection cn = new SqlConnection(ConnStr))
                using (SqlCommand cmd = new SqlCommand("sp_DatVe", cn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@MaChuyen", maChuyen);
                    cmd.Parameters.AddWithValue("@MaNguoiDung", Convert.ToInt32(Session["MaNguoiDung"]));
                    cmd.Parameters.Add("@TenKhach", SqlDbType.NVarChar, 100).Value = txtHoTen.Text.Trim();
                    cmd.Parameters.Add("@Sdt", SqlDbType.VarChar, 15).Value = txtSdt.Text.Trim();
                    cmd.Parameters.Add("@Email", SqlDbType.VarChar, 150).Value =
                        string.IsNullOrWhiteSpace(txtEmail.Text) ? (object)DBNull.Value : txtEmail.Text.Trim();
                    cmd.Parameters.Add("@DanhSachGhe", SqlDbType.VarChar, 200).Value = string.Join(",", chon);

                    SqlParameter pMaVe = new SqlParameter("@MaVe", SqlDbType.VarChar, 12)
                    {
                        Direction = ParameterDirection.Output
                    };

                    cmd.Parameters.Add(pMaVe);

                    cn.Open();
                    cmd.ExecuteNonQuery();
                    maVe = Convert.ToString(pMaVe.Value);
                }
            }
            catch (SqlException ex)
            {
                if (ex.Number >= 50001 && ex.Number <= 50009)
                    BaoLoi(ex.Message);                       // thông báo do procedure tự đặt
                else if (ex.Number == 2627 || ex.Number == 2601)
                    BaoLoi("Có ghế vừa được người khác đặt. Vui lòng chọn ghế khác.");
                else
                    BaoLoi("Không thể đặt vé lúc này. Vui lòng thử lại sau.");

                NapGhe(chon);
                return;
            }

            // Thành công
            decimal gia = Convert.ToDecimal(hfGia.Value);
            lblMaVe.Text = maVe;
            lblTenTC.Text = Server.HtmlEncode(txtHoTen.Text.Trim());
            lblSdtTC.Text = Server.HtmlEncode(txtSdt.Text.Trim());
            lblSoGheTC.Text = chon.Count.ToString();
            lblTienTC.Text = (gia * chon.Count).ToString("N0") + " đ";

            pnlForm.Visible = false;
            pnlThanhCong.Visible = true;
        }

        // Hàm hỗ trợ

        private DataRow LayChuyen()
        {
            using (SqlConnection cn = new SqlConnection(ConnStr))
            using (SqlDataAdapter da = new SqlDataAdapter("sp_LayChuyenTheoMa", cn))
            {
                da.SelectCommand.CommandType = CommandType.StoredProcedure;
                da.SelectCommand.Parameters.AddWithValue("@MaChuyen", maChuyen);
                DataTable dt = new DataTable();
                da.Fill(dt);
                return dt.Rows.Count > 0 ? dt.Rows[0] : null;
            }
        }

        private void HienThiChuyen(DataRow r)
        {
            DateTime gio = (DateTime)r["GioKhoiHanh"];
            decimal gia = (decimal)r["GiaVe"];

            lblTuyen.Text = r["DiemDi"] + " → " + r["DiemDen"];
            lblGio.Text = gio.ToString("HH:mm dd/MM/yyyy");
            lblLoaiXe.Text = Convert.ToString(r["LoaiXe"]);
            lblBienSo.Text = Convert.ToString(r["BienSo"]);
            lblGia.Text = gia.ToString("N0") + " đ";
            hfGia.Value = gia.ToString("0");

            // Chuyến đã đóng bán hoặc đã chạy
            if (Convert.ToString(r["TrangThai"]) != "mo_ban" || gio <= DateTime.Now)
            {
                BaoLoi("Chuyến xe này không còn mở bán.");
                pnlForm.Visible = false;
            }
        }

        private void NapGhe(HashSet<int> chon)
        {
            DataTable dt = new DataTable();
            using (SqlConnection cn = new SqlConnection(ConnStr))
            using (SqlDataAdapter da = new SqlDataAdapter("sp_LayGheChuyen", cn))
            {
                da.SelectCommand.CommandType = CommandType.StoredProcedure;
                da.SelectCommand.Parameters.AddWithValue("@MaChuyen", maChuyen);
                da.Fill(dt);
            }

            // Cột đánh dấu ghế đang chọn (giữ lại khi trang tải lại do lỗi)
            dt.Columns.Add("DuocChon", typeof(bool));
            foreach (DataRow r in dt.Rows)
            {
                bool daDat = Convert.ToBoolean(r["DaDat"]);
                r["DuocChon"] = !daDat && chon != null && chon.Contains(Convert.ToInt32(r["MaGhe"]));
            }

            rptGhe.DataSource = dt;
            rptGhe.DataBind();
        }

        private void BaoLoi(string noiDung)
        {
            lblLoi.Text = Server.HtmlEncode(noiDung);
            pnlLoi.Visible = true;
        }
    }
}
