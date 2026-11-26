package dal;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBContext {

    private static final String DB_URL =
            "jdbc:sqlserver://localhost:1434;databaseName=PRJ301_Assignment1;encrypt=true;trustServerCertificate=true";

    private static final String DB_USER = "sa";
    private static final String DB_PASS = "Manhlambk05@";

    public Connection getConnection() throws Exception {
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        return DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    }

    public static void main(String[] args) {
        try {
            DBContext db = new DBContext();
            Connection conn = db.getConnection();

            if (conn != null) {
                System.out.println("----------------------------------");
                System.out.println("KẾT NỐI DATABASE THÀNH CÔNG!");
                System.out.println("----------------------------------");
                conn.close();
            }

        } catch (Exception e) {
            System.out.println("KẾT NỐI DATABASE THẤT BẠI!");
            e.printStackTrace();
        }
    }
}