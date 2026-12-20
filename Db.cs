using System.Data;
using Microsoft.Data.SqlClient;

namespace CinemaDataEntry.Data;

public static class Db
{
    // Đổi chuỗi kết nối ở đây hoặc đặt biến môi trường CINEMA_CONN
    public static string ConnectionString =
        Environment.GetEnvironmentVariable("CINEMA_CONN")
        ??"Server=(localdb)\\MSSQLLocalDB;Database=CinemaDB;Trusted_Connection=True;TrustServerCertificate=True;";

    public static SqlConnection Open()
    {
        var cn = new SqlConnection(ConnectionString);
        cn.Open();
        return cn;
    }

    public static DataTable Query(string sql)
    {
        using var cn = Open();
        using var da = new SqlDataAdapter(sql, cn);
        var dt = new DataTable();
        da.Fill(dt);
        return dt;
    }

    public static int GetInt(string tenThamSo, int macDinh)
    {
        using var cn = Open();
        using var cmd = new SqlCommand("SELECT GiaTri FROM ThamSo WHERE TenThamSo=@n", cn);
        cmd.Parameters.AddWithValue("@n", tenThamSo);
        var v = cmd.ExecuteScalar();
        return v == null ? macDinh : Convert.ToInt32(v);
    }

    public static int Exec(SqlConnection cn, SqlTransaction? tx, string sql, params (string Name, object? Value)[] ps)
    {
        using var cmd = new SqlCommand(sql, cn, tx);
        foreach (var (n, v) in ps) cmd.Parameters.AddWithValue(n, v ?? DBNull.Value);
        return cmd.ExecuteNonQuery();
    }
}
