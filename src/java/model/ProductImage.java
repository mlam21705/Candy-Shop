package model;

public class ProductImage {
    private int imageID;
    private int productID;
    private String imageUrl;
    private boolean isMain;
    private Integer variantID; // null được

    public int getImageID() { return imageID; }
    public void setImageID(int imageID) { this.imageID = imageID; }

    public int getProductID() { return productID; }
    public void setProductID(int productID) { this.productID = productID; }

    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }

    public boolean isMain() { return isMain; }
    public void setMain(boolean main) { isMain = main; }

    public Integer getVariantID() { return variantID; }
    public void setVariantID(Integer variantID) { this.variantID = variantID; }
}