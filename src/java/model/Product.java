package model;

import java.sql.Timestamp;

/**
 * Product model (giá nằm ở ProductVariants)
 */
public class Product {

    private int       productID;
    private String    productName;
    private String    description;
    private double    price;       // giá nhỏ nhất của variant
    private double    minPrice;
    private double    maxPrice;
    private String    image;
    private Timestamp createDate;
    private boolean   status;
    private boolean   deleted;
    private int       categoryID;

    // ===== THÔNG TIN HIỂN THỊ =====
    private double avgRating;
    private int reviewCount;
    private int soldCount;

    public Product() {}

    /** Constructor cơ bản */
    public Product(int productID, String productName, double price, int categoryID) {
        this.productID   = productID;
        this.productName = productName;
        this.price       = price;
        this.categoryID  = categoryID;
    }

    // ── Getters & Setters ───────────────────────────────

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

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    /** giá nhỏ nhất */
    public double getPrice() {
        return price;
    }

    public void setPrice(double price) {
        this.price = price;
    }

    public double getMinPrice() {
        return minPrice;
    }

    public void setMinPrice(double minPrice) {
        this.minPrice = minPrice;
    }

    public double getMaxPrice() {
        return maxPrice;
    }

    public void setMaxPrice(double maxPrice) {
        this.maxPrice = maxPrice;
    }

    public String getImage() {
        return image;
    }

    public void setImage(String image) {
        this.image = image;
    }

    public Timestamp getCreateDate() {
        return createDate;
    }

    public void setCreateDate(Timestamp createDate) {
        this.createDate = createDate;
    }

    public boolean isStatus() {
        return status;
    }

    public void setStatus(boolean status) {
        this.status = status;
    }

    public boolean isDeleted() {
        return deleted;
    }

    public void setDeleted(boolean deleted) {
        this.deleted = deleted;
    }

    public int getCategoryID() {
        return categoryID;
    }

    public void setCategoryID(int categoryID) {
        this.categoryID = categoryID;
    }

    // ===== REVIEW INFO =====

    public double getAvgRating() {
        return avgRating;
    }

    public void setAvgRating(double avgRating) {
        this.avgRating = avgRating;
    }

    public int getReviewCount() {
        return reviewCount;
    }

    public void setReviewCount(int reviewCount) {
        this.reviewCount = reviewCount;
    }

    public int getSoldCount() {
        return soldCount;
    }

    public void setSoldCount(int soldCount) {
        this.soldCount = soldCount;
    }
}