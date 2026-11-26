package model;

import java.sql.Timestamp;

/**
 * UserAddress - FIXED
 *
 * LỖI GỐC: field tên "isDefault" (boolean) → JavaBean sinh getter isDefault()
 *   → EL expression ${a.default} hoặc ${a['default']} KHÔNG hoạt động vì
 *   "default" là từ khoá reserved trong Java/EL.
 *
 * ĐÃ SỬA: đổi field thành "defaultAddr", getter getDefaultAddr() / isDefaultAddr()
 *   → JSP dùng ${a.defaultAddr} hoạt động bình thường.
 *
 * address-form.jsp dùng ${addr.default ? 'checked' : ''} → luôn rỗng (lỗi 2)
 * address.jsp dùng ${a['default']} → cũng không ổn
 * Đều được fix khi đổi sang ${a.defaultAddr}
 */
public class UserAddress {
    private int addressID;
    private int userID;
    private String fullName;
    private String phone;
    private String addressLine;
    private boolean defaultAddr;   // ĐÃ ĐỔI TÊN: isDefault → defaultAddr
    private Timestamp createdAt;

    public UserAddress() {}

    public int getAddressID() { return addressID; }
    public void setAddressID(int addressID) { this.addressID = addressID; }

    public int getUserID() { return userID; }
    public void setUserID(int userID) { this.userID = userID; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getAddressLine() { return addressLine; }
    public void setAddressLine(String addressLine) { this.addressLine = addressLine; }

    // Getter chuẩn JavaBean: isDefaultAddr() + getDefaultAddr()
    // JSP EL dùng ${a.defaultAddr} sẽ gọi isDefaultAddr()
    public boolean isDefaultAddr() { return defaultAddr; }
    public boolean getDefaultAddr() { return defaultAddr; }

    // Giữ setDefault để AddressDAO không cần đổi
    public void setDefault(boolean d) { this.defaultAddr = d; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
