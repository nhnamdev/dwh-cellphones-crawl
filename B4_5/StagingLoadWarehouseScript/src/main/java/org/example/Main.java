package org.example;

public class Main {

    public static void main(String[] args) {
        System.out.println("=== BẮT ĐẦU QUY TRÌNH ETL TỔNG THỂ ===");
        System.out.println("========================================");

        try {
            // Chạy tác vụ 1 (Nhiệm vụ 4)
            System.out.println("\n[TASK 1/2] Bắt đầu: Load Staging to Warehouse...");

            // THAY ĐỔI 1: Gọi hàm "runTask()"
            LoadStagingToWarehouse.runTask();

            System.out.println("[TASK 1/2] Hoàn thành: Load Staging to Warehouse.");

            System.out.println("----------------------------------------");

            // Chạy tác vụ 2 (Nhiệm vụ 5)
            // (Code này sẽ chỉ chạy nếu Task 1 thành công)
            System.out.println("[TASK 2/2] Bắt đầu: Create Aggregate Table...");

            // THAY ĐỔI 2: Gọi hàm "runTask()"
            CreateAggregateTable.runTask();

            System.out.println("[TASK 2/2] Hoàn thành: Create Aggregate Table.");

            System.out.println("\n========================================");
            System.out.println("=== QUY TRÌNH ETL TỔNG THỂ HOÀN TẤT THÀNH CÔNG ===");

        } catch (Exception e) {
            // THAY ĐỔI 3: Cập nhật thông báo lỗi
            // Nếu Task 1 (Load) hoặc Task 2 (Aggregate) ném lỗi,
            // chương trình sẽ nhảy vào đây và DỪNG LẠI.
            System.err.println("\n!!! QUY TRÌNH ETL ĐÃ DỪNG LẠI VÌ CÓ LỖI NGHIÊM TRỌNG !!!");
            System.err.println("LỖI CHI TIẾT:");
            e.printStackTrace();
        }
    }
}