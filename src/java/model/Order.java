package model;
import java.util.List;
import java.sql.Date;

public class Order {

    private int    orderID;
    private int    userID;
    private String customerName;
    private Date   orderDate;
    private String status;
    private double totalAmount;
    private double shippingFee;
    private double adminLoss;   // thiệt hại khi bom hàng
    private List<OrderItemView> items;
    public Order() {}

    public Order(int orderID, String customerName, Date orderDate, String status) {
        this.orderID      = orderID;
        this.customerName = customerName;
        this.orderDate    = orderDate;
        this.status       = status;
    }

    public Order(int orderID, String customerName, Date orderDate, String status,
                 double totalAmount, double shippingFee, double adminLoss) {
        this(orderID, customerName, orderDate, status);
        this.totalAmount = totalAmount;
        this.shippingFee = shippingFee;
        this.adminLoss   = adminLoss;
    }

    // ── Getters & Setters ──────────────────────────────────

    public int getOrderID()                       { return orderID; }
    public void setOrderID(int orderID)           { this.orderID = orderID; }

    public int getUserID()                        { return userID; }
    public void setUserID(int userID)             { this.userID = userID; }

    public String getCustomerName()               { return customerName; }
    public void setCustomerName(String n)         { this.customerName = n; }

    public Date getOrderDate()                    { return orderDate; }
    public void setOrderDate(Date orderDate)      { this.orderDate = orderDate; }

    public String getStatus()                     { return status; }
    public void setStatus(String status)          { this.status = status; }

    public double getTotalAmount()                { return totalAmount; }
    public void setTotalAmount(double v)          { this.totalAmount = v; }

    public double getShippingFee()                { return shippingFee; }
    public void setShippingFee(double v)          { this.shippingFee = v; }

    public double getAdminLoss()                  { return adminLoss; }
    public void setAdminLoss(double adminLoss)    { this.adminLoss = adminLoss; }
    public List<OrderItemView> getItems() {
    return items;
}

public void setItems(List<OrderItemView> items) {
    this.items = items;
}
}
