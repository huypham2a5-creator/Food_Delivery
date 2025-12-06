using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace DoAn.UI
{
    public partial class ChuongTrinh : Form
    {
        private string userRole;
        public ChuongTrinh(string userRole)
        {
            InitializeComponent();
            this.userRole = userRole;
        }
        private void CheckUserPermissions()
        {
            NguoiDung.Visible= false;
            NhaHang.Visible= false;
            BaoCao.Visible= false;
            DonHang.Visible= false;
            DatHang.Visible= false;

            if (userRole == "R003") // Role Admin
            {
                txtTenDN.ForeColor = System.Drawing.Color.Red;
                txtTenDN.Text = "ADMIN";
                NguoiDung.Visible = true;
                NhaHang.Visible = true;
                BaoCao.Visible = true;
                DonHang.Visible = true;
                DatHang.Visible = true;
            }
            else if (userRole == "R002") // Role Nhà Hàng
            {
                txtTenDN.ForeColor = System.Drawing.Color.DarkBlue;
                txtTenDN.Text = "NHÀ HÀNG";
                DonHang.Visible = true;
                NhaHang.Visible = true;
                DatHang.Visible = true;
            }
            else if (userRole == "R001")
            {
                txtTenDN.Text = "KHÁCH HÀNG";
                txtTenDN.ForeColor = System.Drawing.Color.Green;
                DatHang.Visible = true;
            }
            else if (userRole == "R005")
            {
                txtTenDN.Text = "GIAO HÀNG";
                txtTenDN.ForeColor = System.Drawing.Color.Yellow;
                DatHang.Visible = true;
            }
        }
        string tenDn = "";
        private void ChuongTrinh_Load(object sender, EventArgs e)
        {
            CheckUserPermissions();
        }
        private void ChuongTrinh_FormClosing(object sender, FormClosingEventArgs e)
        {
            DialogResult r;
            if (this.Visible == true)
            {
                r = MessageBox.Show("Bạn có muốn thoát chương trình?", "CHƯƠNG TRÌNH THÔNG BÁO", MessageBoxButtons.OKCancel, MessageBoxIcon.Warning, MessageBoxDefaultButton.Button1);
                if (r != DialogResult.OK && this.Visible == true)
                    e.Cancel = true;
            }
        }

        private void DangXuat_Click(object sender, EventArgs e)
        {
            DangNhap dn = new DangNhap();
            this.Visible = false;
            dn.ShowDialog();
        }

        private void DoiMatKhau_Click(object sender, EventArgs e)
        {
            FormDoiMatKhau frmDoiMatKhau=new FormDoiMatKhau();
            this.Visible=false;
            frmDoiMatKhau.ShowDialog();
        }

        private void QLNguoiDung_Click(object sender, EventArgs e)
        {
            FormKhachHang frmKhachHang=new FormKhachHang();
            this.Visible = false;
            frmKhachHang.ShowDialog();
        }

        private void QLNhaHang_Click(object sender, EventArgs e)
        {
            FormNhaHang frmNhaHang= new FormNhaHang();
            this.Visible = false;
            frmNhaHang.ShowDialog();
        }

        private void qlDonHang_Click(object sender, EventArgs e)
        {
            FormGiaoHang frmGiaoHang=new FormGiaoHang();
            this.Visible = false;
            frmGiaoHang.ShowDialog();
        }

        private void DatHang_Click(object sender, EventArgs e)
        {
            FormDatHang frmDatHang = new FormDatHang();
            this.Visible = false;
            frmDatHang.ShowDialog();
        }

        private void thoátToolStripMenuItem_Click(object sender, EventArgs e)
        {
            if (this.Visible == true)
                this.Close();
        }
    }
}
