package model;

public class InventorySummary {
    private int productID;
    private String productName;
    private String image;
    private int totalStock;
    private String warehouseLocation;
    private String updatedTime;

    public InventorySummary() {
    }

    public InventorySummary(int productID, String productName, String image, int totalStock,
                            String warehouseLocation, String updatedTime) {
        this.productID = productID;
        this.productName = productName;
        this.image = image;
        this.totalStock = totalStock;
        this.warehouseLocation = warehouseLocation;
        this.updatedTime = updatedTime;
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

    public String getImage() {
        return image;
    }

    public void setImage(String image) {
        this.image = image;
    }

    public int getTotalStock() {
        return totalStock;
    }

    public void setTotalStock(int totalStock) {
        this.totalStock = totalStock;
    }

    public String getWarehouseLocation() {
        return warehouseLocation;
    }

    public void setWarehouseLocation(String warehouseLocation) {
        this.warehouseLocation = warehouseLocation;
    }

    public String getUpdatedTime() {
        return updatedTime;
    }

    public void setUpdatedTime(String updatedTime) {
        this.updatedTime = updatedTime;
    }
}