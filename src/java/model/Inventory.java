package model;

import java.sql.Date;

public class Inventory {

    private int inventoryID;
    private int productID;
    private String productName;   // chỉ dùng để hiển thị
    private int stockQty;

    // =================== THÊM CONSTRUCTOR NÀY ===================
    public Inventory() {
        // Constructor mặc định - bắt buộc phải có để servlet new Inventory()
    }

    // Constructor cho getAll / getById (có productName)
    public Inventory(int inventoryID, int productID, String productName, int stockQty) {
        this.inventoryID = inventoryID;
        this.productID = productID;
        this.productName = productName;
        this.stockQty = stockQty;
    }

    // Constructor đơn giản cho insert/update
    public Inventory(int productID, int stockQty) {
        this.productID = productID;
        this.stockQty = stockQty;
    }

    // Getters & Setters (bắt buộc phải có)
    public int getInventoryID() {
        return inventoryID;
    }

    public void setInventoryID(int inventoryID) {
        this.inventoryID = inventoryID;
    }

    public int getProductID() {
        return productID;
    }

    public void setProductID(int productID) {
        this.productID = productID;
    }

    public String getProductName() {
        return productName;
    }

    public void setProductName(String productName) {
        this.productName = productName;
    }

    public int getStockQty() {
        return stockQty;
    }

    public void setStockQty(int stockQty) {
        this.stockQty = stockQty;
    }
}
