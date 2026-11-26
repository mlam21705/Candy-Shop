package model;

public class CartItemView {
    private int productID;
    private int variantID;
    private String productName;
    private String image;
    private String flavor;    
    private double unitPrice; 
    private int quantity;
    private boolean selected;

    public CartItemView() {}

    public double getLineTotal() {
        return unitPrice * quantity;
    }

    // Getters and Setters
    public int getProductID() { return productID; }
    public void setProductID(int productID) { this.productID = productID; }
    public int getVariantID() { return variantID; }
    public void setVariantID(int variantID) { this.variantID = variantID; }
    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }
    public String getImage() { return image; }
    public void setImage(String image) { this.image = image; }
    public String getFlavor() { return flavor; }
    public void setFlavor(String flavor) { this.flavor = flavor; }
    public double getUnitPrice() { return unitPrice; }
    public void setUnitPrice(double unitPrice) { this.unitPrice = unitPrice; }
    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }
    public boolean isSelected() { return selected; }
    public void setSelected(boolean selected) { this.selected = selected; }
}