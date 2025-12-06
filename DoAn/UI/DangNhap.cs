using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace DoAn.UI
{
    public partial class DangNhap : Form
    {
        // Khai báo DAL.model_DangNhap để kết nối database
        DAL.DangNhap_DAL dn = new DAL.DangNhap_DAL();

        public DangNhap()
        {
            InitializeComponent();
            this.CenterToScreen();
            //rdo_NhanVien.Checked = true;
        }

        private void txt_TaiKhoan_Leave(object sender, EventArgs e)
        {
            if (txt_TaiKhoan.Text.Length == 0)
            {
                errorProvider1.SetError(txt_TaiKhoan, "Vui lòng nhập tài khoản!");
            }
            else
                errorProvider1.SetError(txt_TaiKhoan, null);
        }

        private void txt_MatKhau_Leave(object sender, EventArgs e)
        {
            if (txt_MatKhau.Text.Length == 0)
            {
                errorProvider1.SetError(txt_MatKhau, "Vui lòng nhập mật khẩu!");
            }
            else
                errorProvider1.SetError(txt_MatKhau, null);
        }

        //private void cbHienMK_CheckedChanged(object sender, EventArgs e)
        //{
        //    if (cbHienMK.Checked)
        //    {
        //        txt_MatKhau.UseSystemPasswordChar = true;
        //    }
        //    else
        //    {
        //        txt_MatKhau.UseSystemPasswordChar = false;
        //    }
        //}

        private void btn_DangNhap_Click(object sender, EventArgs e)
        {
            if (txt_TaiKhoan.Text == "" || txt_MatKhau.Text == "")
            {
                MessageBox.Show("Vui lòng nhập đầy đủ thông tin!");
                return;
            }

            BLL.DangNhap_BLL bll = new BLL.DangNhap_BLL();
            string role = bll.DangNhap(txt_TaiKhoan.Text, txt_MatKhau.Text);

            if (role == null)
            {
                MessageBox.Show("Sai tài khoản hoặc mật khẩu!");
                return;
            }

            MessageBox.Show("Đăng nhập thành công!");
            new ChuongTrinh(role).Show();

            this.Hide();
        }


        private void btn_DangNhap_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                btn_DangNhap.PerformClick();
            }
        }

        private void DangNhap_FormClosing(object sender, FormClosingEventArgs e)
        {
            DialogResult r;
            if (this.Visible == true)
            {
                r = MessageBox.Show("Bạn có muốn thoát chương trình?", "CHƯƠNG TRÌNH THÔNG BÁO", MessageBoxButtons.OKCancel, MessageBoxIcon.Warning, MessageBoxDefaultButton.Button1);
                if (r != DialogResult.OK && this.Visible == true)
                    e.Cancel = true;
            }
        }

        private void btn_Thoat_Click(object sender, EventArgs e)
        {
            this.Close();
        }

        private void cbGhiNhoTK_CheckedChanged(object sender, EventArgs e)
        {

            if (cbGhiNhoTK.Checked)
            {
                Properties.Settings.Default.User = txt_TaiKhoan.Text;
                Properties.Settings.Default.Pass = txt_MatKhau.Text;
                Properties.Settings.Default.Save();

            }
            else
            {
                Properties.Settings.Default.User = "";
                Properties.Settings.Default.Pass = "";
                Properties.Settings.Default.Save();
            }
        }

        private void DangNhap_Load(object sender, EventArgs e)
        {
            txt_TaiKhoan.Text = Properties.Settings.Default.User;
            txt_MatKhau.Text = Properties.Settings.Default.Pass;

            if (Properties.Settings.Default.User != "")
            {
                cbGhiNhoTK.Checked = true;
            }
        }
    }
}
