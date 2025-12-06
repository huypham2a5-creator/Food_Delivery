using DoAn.DTO;
using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace DoAn.DAL
{
    internal class TaiKhoan_DAL
    {
        // Khởi tạo đối tượng kết nối
        private Connect_DB db = new Connect_DB();

        // *** Hàm kiểm tra Mật khẩu cũ ***
        public bool kiemtra_MatKhau(TK_KhachHang tk)
        {
            string query = "SELECT COUNT(*) FROM TK_KhachHang WHERE KhachHangId = @ID AND MatKhau = @MK";
            SqlParameter[] parameters = new SqlParameter[]
            {
            new SqlParameter("@ID", tk.KhachHangId),
            new SqlParameter("@MK", tk.MatKhau)
            };

            // Sử dụng ExecuteScalar
            object result = db.ExecuteScalar(query, parameters);

            // Nếu kết quả khác null và lớn hơn 0 (tức là có bản ghi khớp) thì trả về true
            return (result != null && result != DBNull.Value && Convert.ToInt32(result) > 0);
        }

        // *** Hàm cập nhật Mật khẩu mới ***
        public int capnhat_MatKhau(TK_KhachHang tk)
        {
            string query = "UPDATE TK_KhachHang SET MatKhau = @MKMoi WHERE KhachHangId = @ID";
            SqlParameter[] parameters = new SqlParameter[]
            {
            new SqlParameter("@ID", tk.KhachHangId),
            new SqlParameter("@MKMoi", tk.MatKhau)
            };

            // Sử dụng ExecuteNonQuery
            return db.ExecuteNonQuery(query, parameters);
        }
    }
}
