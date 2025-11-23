package org.example;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;
import java.util.Properties;

public class LoadStagingToWarehouse {

    // === Phần loadConfig và getConnection giữ nguyên ===
    private static final String CONFIG_FILE = "config.properties";
    private static String DB_URL;
    private static String DB_USER;
    private static String DB_PASS;

    private static void loadConfig() throws Exception {
        Properties prop = new Properties();
        try (InputStream input = LoadStagingToWarehouse.class.getClassLoader().getResourceAsStream(CONFIG_FILE)) {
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
    // THAY ĐỔI 2: Thêm "throws Exception" để ném lỗi ra ngoài
    public static void runTask() throws Exception {
        System.out.println("Bắt đầu Nhiệm vụ 4: Load Staging to Warehouse...");

        // THAY ĐỔI 3: Xóa khối "try-catch(Exception e)" bên ngoài cùng
        // (Chúng ta vẫn giữ try-with-resources)
        try (
                Connection conn = getConnection();
                Statement stmt = conn.createStatement()
        ) {
            conn.setAutoCommit(false);
            try {
                // 1. TẮT KIỂM TRA KHÓA NGOẠI
                stmt.executeUpdate("SET FOREIGN_KEY_CHECKS=0");

                // 2. Xóa các bảng
                stmt.executeUpdate("TRUNCATE TABLE fact_phones");
                stmt.executeUpdate("TRUNCATE TABLE dim_brand");
                stmt.executeUpdate("TRUNCATE TABLE dim_phone_specs");

                // 3. BẬT LẠI KIỂM TRA KHÓA NGOẠI
                stmt.executeUpdate("SET FOREIGN_KEY_CHECKS=1");

                // 4. Load DIM_BRAND
                stmt.executeUpdate(
                        "INSERT INTO dim_brand (brandName) " +
                                "SELECT DISTINCT SUBSTRING_INDEX(name, ' ', 1) " +
                                "FROM db_staging.stg_phones " + //
                                "WHERE name IS NOT NULL AND name != ''"
                );

                // 5. Load DIM_PHONE_SPECS
                stmt.executeUpdate(
                        "INSERT INTO dim_phone_specs (screenSize, screenTechnology, " +
                                "screenResolution, camera, chipset, ram, storage, battery, nfc) " +
                                "SELECT DISTINCT s.screenSize, s.screenTechnology, s.screenResolution, " +
                                "s.camera, s.chipset, s.ram, s.storage, s.battery, s.nfc " +
                                "FROM db_staging.stg_phones s" //
                );

                // 6. Load FACT_PHONES
                stmt.executeUpdate(
                        // THÊM 1: Thêm cột "releaseDate" vào danh sách
                        "INSERT INTO fact_phones (brandID, specID, productName, version, " +
                                "color, price, oldPrice, rating, numReviews, link, releaseDate) " +

                                // THÊM 2: Lấy cột "s.releaseDate" từ staging
                                "SELECT b.brandID, sp.specID, s.name, s.version, s.color, s.price, " +
                                "s.oldPrice, s.rating, s.numReviews, s.link, s.releaseDate " +

                                "FROM db_staging.stg_phones s " + //
                                "JOIN dim_brand b ON b.brandName = SUBSTRING_INDEX(s.name, ' ', 1) " +
                                "JOIN dim_phone_specs sp ON " +
                                "    sp.screenSize <=> s.screenSize AND " +
                                // ... (phần join còn lại giữ nguyên) ...
                                "    sp.nfc <=> s.nfc"
                );

                conn.commit();
                System.out.println("-> Load Warehouse THÀNH CÔNG.");

            } catch (Exception e) {
                conn.rollback();
                // Bật lại khóa ngoại ngay cả khi bị lỗi
                stmt.executeUpdate("SET FOREIGN_KEY_CHECKS=1");
                System.err.println("-> Lỗi khi Load Warehouse, đang rollback...");
                throw e; // Ném lỗi ra ngoài để Main.java biết
            }
        }
        // Khối "catch (Exception e)" bên ngoài đã bị xóa
    }
}