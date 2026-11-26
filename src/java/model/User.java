package model;

import java.sql.Timestamp;

/**
 * User model thống nhất cho cả Admin và User side.
 * - roleID: 1=Admin, 2=Customer, 3=Staff
 * - isBanned / isLocked: trạng thái bị khóa
 */
public class User {

    private int userID;
    private String fullName;
    private String userName;
    private String email;
    private String phone;
    private String address;
    private String password;
    private int roleID;           // 1=Admin, 2=Customer, 3=Staff
    private boolean isBanned;     // true = bị khóa
    private int bombCount;
    private String banReason;
    private Timestamp bannedAt;

    public User() {
    }

    public User(int userID, String fullName, String userName, String email) {
        this.userID = userID;
        this.fullName = fullName;
        this.userName = userName;
        this.email = email;
    }

    public User(int userID, String fullName, String userName, String email,
                String phone, String address) {
        this(userID, fullName, userName, email);
        this.phone = phone;
        this.address = address;
    }

    public int getUserID() {
        return userID;
    }

    public void setUserID(int v) {
        userID = v;
    }

    public String getFullName() {
        return fullName;
    }

    public void setFullName(String v) {
        fullName = v;
    }

    public String getUserName() {
        return userName;
    }

    public void setUserName(String v) {
        userName = v;
    }

    public String getUsername() {
        return userName;
    }

    public void setUsername(String v) {
        userName = v;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String v) {
        email = v;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String v) {
        phone = v;
    }

    public String getAddress() {
        return address;
    }

    public void setAddress(String v) {
        address = v;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String v) {
        password = v;
    }

    public int getRoleID() {
        return roleID;
    }

    public void setRoleID(int v) {
        roleID = v;
    }

    public boolean isBanned() {
        return isBanned;
    }

    public void setBanned(boolean v) {
        isBanned = v;
    }

    // Alias nghiệp vụ: locked = banned
    public boolean isLocked() {
        return isBanned;
    }

    public void setLocked(boolean v) {
        isBanned = v;
    }

    /** Alias dùng cho Admin JSP: status=true nghĩa là KHÔNG bị ban */
    public boolean isStatus() {
        return !isBanned;
    }

    public void setStatus(boolean active) {
        isBanned = !active;
    }

    public int getBombCount() {
        return bombCount;
    }

    public void setBombCount(int v) {
        bombCount = v;
    }

    public String getBanReason() {
        return banReason;
    }

    public void setBanReason(String v) {
        banReason = v;
    }

    public Timestamp getBannedAt() {
        return bannedAt;
    }

    public void setBannedAt(Timestamp v) {
        bannedAt = v;
    }

    /** Tên role để hiển thị */
    public String getRoleName() {
        return switch (roleID) {
            case 1 -> "Admin";
            case 2 -> "Customer";
            case 3 -> "Staff";
            default -> "Unknown";
        };
    }
}