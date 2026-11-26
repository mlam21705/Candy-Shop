package model;

import java.sql.Timestamp;

public class Shipment {

    private int       shipmentID;
    private int       orderID;
    private String    trackingNo;
    private String    carrierName;
    private Timestamp shipTime;
    private Timestamp deliverTime;
    private String    receiverName;
    private String    receiverPhone;
    private String    addressText;
    private String    status;       // Preparing / Shipping / Delivered / Failed

    // Dùng để hiển thị
    private String    customerName;
    private String    orderCode;

    public Shipment() {}

    public Shipment(int shipmentID, int orderID, String trackingNo,
                    String carrierName, Timestamp shipTime, Timestamp deliverTime,
                    String receiverName, String receiverPhone,
                    String addressText, String status) {
        this.shipmentID   = shipmentID;
        this.orderID      = orderID;
        this.trackingNo   = trackingNo;
        this.carrierName  = carrierName;
        this.shipTime     = shipTime;
        this.deliverTime  = deliverTime;
        this.receiverName = receiverName;
        this.receiverPhone = receiverPhone;
        this.addressText  = addressText;
        this.status       = status;
    }

    // ── Getters & Setters ──────────────────────────────────

    public int getShipmentID()                        { return shipmentID; }
    public void setShipmentID(int shipmentID)         { this.shipmentID = shipmentID; }

    public int getOrderID()                           { return orderID; }
    public void setOrderID(int orderID)               { this.orderID = orderID; }

    public String getTrackingNo()                     { return trackingNo; }
    public void setTrackingNo(String trackingNo)      { this.trackingNo = trackingNo; }

    public String getCarrierName()                    { return carrierName; }
    public void setCarrierName(String carrierName)    { this.carrierName = carrierName; }

    public Timestamp getShipTime()                    { return shipTime; }
    public void setShipTime(Timestamp shipTime)       { this.shipTime = shipTime; }

    public Timestamp getDeliverTime()                 { return deliverTime; }
    public void setDeliverTime(Timestamp deliverTime) { this.deliverTime = deliverTime; }

    public String getReceiverName()                   { return receiverName; }
    public void setReceiverName(String receiverName)  { this.receiverName = receiverName; }

    public String getReceiverPhone()                  { return receiverPhone; }
    public void setReceiverPhone(String p)            { this.receiverPhone = p; }

    public String getAddressText()                    { return addressText; }
    public void setAddressText(String addressText)    { this.addressText = addressText; }

    public String getStatus()                         { return status; }
    public void setStatus(String status)              { this.status = status; }

    public String getCustomerName()                   { return customerName; }
    public void setCustomerName(String customerName)  { this.customerName = customerName; }

    public String getOrderCode()                      { return orderCode; }
    public void setOrderCode(String orderCode)        { this.orderCode = orderCode; }
}
