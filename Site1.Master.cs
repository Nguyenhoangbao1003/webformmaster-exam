using System;

namespace webformmaster_exam
{
    public partial class Site1 : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            bool daDangNhap = Session["MaNguoiDung"] != null;

            phChuaDangNhap.Visible = !daDangNhap;
            phDaDangNhap.Visible = daDangNhap;

            if (daDangNhap)
            {
                lblXinChao.Text = "Xin chào, " + Server.HtmlEncode(Convert.ToString(Session["HoTen"]));
            }
        }

        protected void LnkDangXuat_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("~/trangchu.aspx");
        }
    }
}
