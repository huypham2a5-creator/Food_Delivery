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

// Thêm các using mới cho BLL và DTO
using DoAn.BLL; // Thay thế bằng namespace chứa TaiKhoan_BLL
using DoAn.DAL;
using DoAn.DTO; // Thay thế bằng namespace chứa TK_KhachHang

namespace DoAn.UI
{
    public partial class FormDoiMatKhau : Form
    {
        // Khai báo đối tượng BLL chung
        private TaiKhoan_BLL TK = new TaiKhoan_BLL();

        public FormDoiMatKhau()
        {
            InitializeComponent();
        }

        public FormDoiMatKhau(string giatrinhan) : this()
        {
            txt_TaiKhoan.Text = giatrinhan;
        }

        private void FormDoiMatKhau_Load(object sender, EventArgs e)
        {
            txt_TaiKhoan.Enabled = false;
        }

        // --- HÀM 1: SỬA txt_MKCu_Leave (Kiểm tra mật khẩu cũ) ---
        private void txt_MKCu_Leave(object sender, EventArgs e)
        {
            if (txt_MKCu.Text.Length != 0)
            {
                // **LOẠI BỎ KIỂM TRA ROLE (QL/NV) và dùng DTO chung**

                TK_KhachHang tk = new TK_KhachHang();
                tk.KhachHangId = txt_TaiKhoan.Text; // Lấy ID tài khoản
                tk.MatKhau = txt_MKCu.Text; // Lấy mật khẩu cũ

                // Gọi hàm kiểm tra chung
                if (!TK.kiemtra_MatKhau(tk))
                {
                    errorProvider1.SetError(txt_MKCu, "Mật khẩu cũ không chính xác!");
                }
                else
                    errorProvider1.SetError(txt_MKCu, null);
            }
        }

        private void txt_MKMoi_Leave(object sender, EventArgs e)
        {
            if (txt_MKMoi.Text.Length == 0)
            {
                errorProvider1.SetError(txt_MKMoi, "Vui lòng nhập mật khẩu mới!");
            }
            else if (txt_MKMoi.Text.Length < 6 || txt_MKMoi.Text.Length > 60)
                errorProvider1.SetError(txt_MKMoi, "Vui lòng nhập không dưới 6 và không quá 60 kí tự!");
            else
                errorProvider1.SetError(txt_MKMoi, null);
        }

        private void txt_ReMKMoi_Leave(object sender, EventArgs e)
        {
            if (txt_ReMKMoi.Text.Length == 0)
            {
                errorProvider1.SetError(txt_ReMKMoi, "Vui lòng nhập lại mật khẩu mới!");
            }
            else if (!txt_ReMKMoi.Text.Equals(txt_MKMoi.Text))
                errorProvider1.SetError(txt_ReMKMoi, "Mật khẩu nhập lại không đúng!");
            else
                errorProvider1.SetError(txt_ReMKMoi, null);
        }

        private void btnDoiMK_Click(object sender, EventArgs e)
        {
            errorProvider1.Clear();

            if (txt_MKMoi.Text.Length == 0 || txt_MKCu.Text.Length == 0 || txt_ReMKMoi.Text.Length == 0)
            {
                MessageBox.Show("Vui lòng nhập đầy đủ thông tin");
                return; 
            }

            if (txt_MKMoi.Text.Length < 6 || txt_MKMoi.Text.Length > 60)
            {
                MessageBox.Show("Mật khẩu mới phải tối thiếu 6 ký tự và tối đa 60 ký tự!");
                return;
            }

            if (txt_MKMoi.Text != txt_ReMKMoi.Text)
            {
                errorProvider1.SetError(txt_ReMKMoi, "Mật khẩu nhập lại không đúng!");
                return;
            }

            if (txt_MKCu.Text == txt_MKMoi.Text) // Chỉ cần so sánh với MKMoi, vì ReMKMoi đã khớp MKMoi
            {
                MessageBox.Show("Mật khẩu mới trùng mật khẩu cũ! Vui lòng nhập lại mật khẩu mới!");
                return;
            }

            // 2. Thực hiện Logic Đổi Mật Khẩu CHUNG

            // **LOẠI BỎ KIỂM TRA ROLE (QL/NV) và dùng DTO chung**

            // A. Kiểm tra lại Mật khẩu cũ
            TK_KhachHang kt_tk = new TK_KhachHang
            {
                KhachHangId = txt_TaiKhoan.Text,
                MatKhau = txt_MKCu.Text
            };

            if (!TK.kiemtra_MatKhau(kt_tk))
            {
                errorProvider1.SetError(txt_MKCu, "Mật khẩu cũ không chính xác!");
                return;
            }
            else
            {
                // B. Cập nhật Mật khẩu mới
                TK_KhachHang tk_moi = new TK_KhachHang
                {
                    KhachHangId = txt_TaiKhoan.Text,
                    MatKhau = txt_MKMoi.Text
                };

                int check = TK.capnhat_MatKhau(tk_moi);

                if (check != 0)
                {
                    MessageBox.Show("Cập nhật mật khẩu thành công!");
                    txt_MKCu.Clear();
                    txt_MKMoi.Clear();
                    txt_ReMKMoi.Clear();
                    this.Visible = false;
                }
                else
                {
                    MessageBox.Show("Cập nhật mật khẩu không thành công!");
                }
            }

            // **LOẠI BỎ các khối else if (TK.kiemtra_tenDNQL(...)) và else if (TK.kiemtra_tenDNNV(...)) cũ**
        }

        // --- Các hàm khác giữ nguyên ---
        private void FormDoiMatKhau_FormClosing(object sender, FormClosingEventArgs e)
        {
            DialogResult r;
            if (this.Visible == true)
            {
                r = MessageBox.Show("Bạn có muốn thoát ?", "CHƯƠNG TRÌNH THÔNG BÁO", MessageBoxButtons.OKCancel, MessageBoxIcon.Warning, MessageBoxDefaultButton.Button1);
                if (r != DialogResult.OK && this.Visible == true)
                    e.Cancel = true;
                else
                {
                    this.Hide();
                }
            }
        }

        private void btn_Thoat_Click(object sender, EventArgs e)
        {
            this.Close();
        }

        private void btnDoi_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                btnDoi.PerformClick();
            }
        }
    }
}