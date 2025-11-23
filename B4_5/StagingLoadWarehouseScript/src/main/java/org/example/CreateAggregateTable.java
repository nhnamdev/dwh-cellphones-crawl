package org.example;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;
import java.util.Properties;

public class CreateAggregateTable {

    // === Phần loadConfig và getConnection giữ nguyên ===
    private static final String CONFIG_FILE = "config.properties";
    private static String DB_URL;
    private static String DB_USER;
    private static String DB_PASS;

    private static void loadConfig() throws Exception {
        Properties prop = new Properties();
        try (InputStream input = CreateAggregateTable.class.getClassLoader().getResourceAsStream(CONFIG_FILE)) {
            if (input == null) {
                throw new Exception("Không tìm thấy file " + CONFIG_FILE + " trong thư mục resources");
            }
            prop.load(input);
        }
        DB_URL = prop.getProperty("db.url");
        DB_USER = prop.getProperty("db.user");
        DB_PASS = prop.getProperty("db.password");
        if (DB_URL == null || DB_USER == null || DB_PASS == null) {
            throw new Exception("File " + CONFIG_FILE + " thiếu: db.url, db.user, hoặc db.password.");
        }
    }

    private static Connection getConnection() throws Exception {
        if (DB_URL == null) {
            loadConfig();
        }
        return DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    }
    // ===================================

    // THAY ĐỔI 1: Đổi tên hàm "main" -> "runTask"
    // THAY ĐỔI 2: Thêm "throws Exception"
    public static void runTask() throws Exception {
        System.out.println("Bắt đầu Nhiệm vụ 5: Create Aggregate Table...");

        // SQL (Giữ nguyên)
        String sqlCreateAggTable = "CREATE TABLE IF NOT EXISTS agg_brand_summary (" +
                "brandID INT PRIMARY KEY, " +
                "brandName VARCHAR(100), " +
                "averagePrice DECIMAL(15, 2), " +
                "totalReviews INT, " +
                "averageRating FLOAT, " +
                "phoneCount INT)";
        String sqlTruncateAgg = "TRUNCATE TABLE agg_brand_summary";
        String sqlInsertAgg = "INSERT INTO agg_brand_summary (brandID, brandName, averagePrice, " +
                "totalReviews, averageRating, phoneCount) " +
                "SELECT " +
                "    b.brandID, " +
                "    b.brandName, " +
                "    AVG(f.price) AS averagePrice, " +
                "    SUM(f.numReviews) AS totalReviews, " +
                "    AVG(f.rating) AS averageRating, " +
                "    COUNT(f.phoneID) AS phoneCount " +
                "FROM fact_phones f " +
                "JOIN dim_brand b ON f.brandID = b.brandID " +
                "GROUP BY b.brandID, b.brandName";

        // THAY ĐỔI 3: Xóa khối "try-catch(Exception e)" bên ngoài cùng
        try (
                Connection conn = getConnection();
                Statement stmt = conn.createStatement()
        ) {
            // Tắt khóa ngoại (để TRUNCATE)
            stmt.executeUpdate("SET FOREIGN_KEY_CHECKS=0");

            // 1. Đảm bảo bảng tồn tại
            stmt.executeUpdate(sqlCreateAggTable);
            // 2. Dọn dẹp bảng
            stmt.executeUpdate(sqlTruncateAgg);
            // 3. Tải dữ liệu tổng hợp
            stmt.executeUpdate(sqlInsertAgg);

            // Bật lại khóa ngoại
            stmt.executeUpdate("SET FOREIGN_KEY_CHECKS=1");

            System.out.println("-> Create Aggregate THÀNH CÔNG.");
        }
        // Khối "catch (Exception e)" bên ngoài đã bị xóa
    }
}