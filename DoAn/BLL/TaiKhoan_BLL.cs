using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using DoAn.DAL;
using DoAn.DTO;
namespace DoAn.BLL
{
    public class TaiKhoan_BLL
    {
        private TaiKhoan_DAL dal = new TaiKhoan_DAL();

        public bool kiemtra_MatKhau(TK_KhachHang tk)
        {
            return dal.kiemtra_MatKhau(tk);
        }
        public int capnhat_MatKhau(TK_KhachHang tk)
        {
            return dal.capnhat_MatKhau(tk);
        }
    }
}
