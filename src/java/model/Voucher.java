package model;

import java.sql.Timestamp;

/**
 * Voucher model hợp nhất Admin + User side.
 */
public class Voucher {

    private int       voucherID;
    private String    code;
    private double    discountAmount;
    private double    minOrderValue;
    private int       quantity;
    private Timestamp startDate;
    private Timestamp endDate;
    private boolean   status;

    public Voucher() {}

    public Voucher(int voucherID, String code, double discountAmount, double minOrderValue,
                   int quantity, Timestamp startDate, Timestamp endDate, boolean status) {
        this.voucherID      = voucherID;
        this.code           = code;
        this.discountAmount = discountAmount;
        this.minOrderValue  = minOrderValue;
        this.quantity       = quantity;
        this.startDate      = startDate;
        this.endDate        = endDate;
        this.status         = status;
    }

    public int       getVoucherID()                    { return voucherID; }
    public void      setVoucherID(int v)               { voucherID = v; }

    public String    getCode()                         { return code; }
    public void      setCode(String v)                 { code = v; }

    public double    getDiscountAmount()               { return discountAmount; }
    public void      setDiscountAmount(double v)       { discountAmount = v; }

    public double    getMinOrderValue()                { return minOrderValue; }
    public void      setMinOrderValue(double v)        { minOrderValue = v; }

    public int       getQuantity()                     { return quantity; }
    public void      setQuantity(int v)                { quantity = v; }

    public Timestamp getStartDate()                    { return startDate; }
    public void      setStartDate(Timestamp v)         { startDate = v; }

    public Timestamp getEndDate()                      { return endDate; }
    public void      setEndDate(Timestamp v)           { endDate = v; }

    public boolean   isStatus()                        { return status; }
    public void      setStatus(boolean v)              { status = v; }
}
