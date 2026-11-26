package model;

public class VariantStockView {
    private int variantID;
    private int productID;
    private String flavor;
    private double price;
    private int stock;
    private int status;

    public VariantStockView() {
    }

    public VariantStockView(int variantID, int productID, String flavor, double price, int stock, int status) {
        this.variantID = variantID;
        this.productID = productID;
        this.flavor = flavor;
        this.price = price;
        this.stock = stock;
        this.status = status;
    }

    public int getVariantID() {
        return variantID;
    }

    public void setVariantID(int variantID) {
        this.variantID = variantID;
    }

    public int getProductID() {
        return productID;
    }

    public void setProductID(int productID) {
        this.productID = productID;
    }

    public String getFlavor() {
        return flavor;
    }

    public void setFlavor(String flavor) {
        this.flavor = flavor;
    }

    public double getPrice() {
        return price;
    }

    public void setPrice(double price) {
        this.price = price;
    }

    public int getStock() {
        return stock;
    }

    public void setStock(int stock) {
        this.stock = stock;
    }

    public int getStatus() {
        return status;
    }

    public void setStatus(int status) {
        this.status = status;
    }
}