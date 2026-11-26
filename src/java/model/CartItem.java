package model;

public class CartItem {
    private int productId;
    private Integer variantId; // null/0 = mặc định
    private String productName;
    private String flavor;
    private String image;
    private double price;
    private int quantity;

    public CartItem() {}

    public CartItem(int productId, Integer variantId, String productName, String flavor,
                    String image, double price, int quantity) {
        this.productId = productId;
        this.variantId = variantId;
        this.productName = productName;
        this.flavor = flavor;
        this.image = image;
        this.price = price;
        this.quantity = quantity;
    }

    public double getTotal() {
        return price * quantity;
    }

    public int getProductId() { return productId; }
    public void setProductId(int productId) { this.productId = productId; }

    public Integer getVariantId() { return variantId; }
    public void setVariantId(Integer variantId) { this.variantId = variantId; }

    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }

    public String getFlavor() { return flavor; }
    public void setFlavor(String flavor) { this.flavor = flavor; }

    public String getImage() { return image; }
    public void setImage(String image) { this.image = image; }

    public double getPrice() { return price; }
    public void setPrice(double price) { this.price = price; }

    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }
}