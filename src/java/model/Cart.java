package model;

import java.util.LinkedHashMap;
import java.util.Map;

public class Cart {
    // key = productId-variantId
    private final Map<String, CartItem> items = new LinkedHashMap<>();

    public Map<String, CartItem> getItems() { return items; }

    public boolean isEmpty() { return items.isEmpty(); }

    public void clear() { items.clear(); }

    public double total() {
        double sum = 0;
        for (CartItem it : items.values()) sum += it.getTotal();
        return sum;
    }

    public static String buildKey(int productId, Integer variantId) {
        int vid = (variantId == null ? 0 : variantId);
        return productId + "-" + vid;
    }

    public void add(int productId, Integer variantId, String productName, String flavor,
                    String image, double price, int qty) {
        if (productId <= 0) return;
        if (qty <= 0) qty = 1;

        String key = buildKey(productId, variantId);
        CartItem it = items.get(key);

        if (it == null) {
            items.put(key, new CartItem(productId, variantId, productName, flavor, image, price, qty));
        } else {
            it.setQuantity(it.getQuantity() + qty);
            it.setPrice(price);
            it.setFlavor(flavor);
            it.setImage(image);
            it.setProductName(productName);
        }
    }

    public void updateOne(String key, int qty) {
        if (key == null) return;
        CartItem it = items.get(key);
        if (it == null) return;

        if (qty <= 0) items.remove(key);
        else it.setQuantity(qty);
    }

    public void removeMany(String[] keys) {
        if (keys == null) return;
        for (String k : keys) items.remove(k);
    }
}