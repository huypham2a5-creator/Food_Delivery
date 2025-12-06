using DoAn.DTO;
using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace DoAn.DAL
{
    internal class Connect_DB
    {
        SqlConnection conn;
        public Connect_DB()
        {
            conn = new SqlConnection("Data Source=DESKTOP-2M0HBI8;Initial Catalog=QL_GIAOHANG;Integrated Security=True;Encrypt=False;User ID=SA;Password=123");
        }

        public SqlConnection get_connect()
        {
            return conn;
        }

        public void open_connect()
        {
            if (conn.State.ToString() == "Closed")
            {
                conn.Open();
            }
        }

        public void close_connect()
        {
            if (conn.State.ToString() == "Open")
            {
                conn.Close();
            }
        }

        public int ExecuteNonQuery(string query, SqlParameter[] parameters)
        {
            int result = 0;
            SqlCommand command = new SqlCommand(query, conn);

            if (parameters != null)
            {
                command.Parameters.AddRange(parameters);
            }

            try
            {
                open_connect();
                result = command.ExecuteNonQuery();
            }
            catch (Exception ex)
            {
                // Ghi log lỗi tại đây
                // Console.WriteLine(ex.Message);
                result = 0;
            }
            finally
            {
                close_connect();
            }
            return result;
        }

        // 2. Phương thức ExecuteScalar (Dùng cho KIỂM TRA MẬT KHẨU CŨ)
        // Dùng để lấy một giá trị duy nhất (Ví dụ: COUNT(*))
        public object ExecuteScalar(string query, SqlParameter[] parameters)
        {
            object result = null;
            SqlCommand command = new SqlCommand(query, conn);

            if (parameters != null)
            {
                command.Parameters.AddRange(parameters);
            }

            try
            {
                open_connect();
                result = command.ExecuteScalar();
            }
            catch (Exception ex)
            {
                // Ghi log lỗi tại đây
                // Console.WriteLine(ex.Message);
                result = null;
            }
            finally
            {
                close_connect();
            }
            return result;
        }

        // Bạn có thể thêm ExecuteReader ở đây nếu cần lấy nhiều dòng dữ liệu
    }
}
