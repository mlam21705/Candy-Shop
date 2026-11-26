package model;

import java.sql.Timestamp;

/**
 * Review model hợp nhất:
 * - User side: fullName, userName (hiển thị danh sách)
 * - Admin side: adminReply, replyTime (quản trị phản hồi)
 */
public class Review {

    private int       reviewID;
    private int       userID;
    private int       productID;
    private int       rating;
    private String    comment;
    private Timestamp createTime;

    // User side
    private String    fullName;
    private String    userName;

    // Admin side
    private String    adminReply;
    private Timestamp replyTime;

    public Review() {}

    public Review(int reviewID, int userID, int productID,
                  int rating, String comment, Timestamp createTime) {
        this.reviewID   = reviewID;
        this.userID     = userID;
        this.productID  = productID;
        this.rating     = rating;
        this.comment    = comment;
        this.createTime = createTime;
    }

    public Review(int reviewID, int userID, int productID,
                  int rating, String comment, Timestamp createTime,
                  String adminReply, Timestamp replyTime) {
        this(reviewID, userID, productID, rating, comment, createTime);
        this.adminReply = adminReply;
        this.replyTime  = replyTime;
    }

    // ── Getters & Setters ───────────────────────────────

    public int       getReviewID()                    { return reviewID; }
    public void      setReviewID(int v)               { reviewID = v; }

    public int       getUserID()                      { return userID; }
    public void      setUserID(int v)                 { userID = v; }

    public int       getProductID()                   { return productID; }
    public void      setProductID(int v)              { productID = v; }

    public int       getRating()                      { return rating; }
    public void      setRating(int v)                 { rating = v; }

    public String    getComment()                     { return comment; }
    public void      setComment(String v)             { comment = v; }

    public Timestamp getCreateTime()                  { return createTime; }
    public void      setCreateTime(Timestamp v)       { createTime = v; }

    public String    getFullName()                    { return fullName; }
    public void      setFullName(String v)            { fullName = v; }

    public String    getUserName()                    { return userName; }
    public void      setUserName(String v)            { userName = v; }

    public String    getAdminReply()                  { return adminReply; }
    public void      setAdminReply(String v)          { adminReply = v; }

    public Timestamp getReplyTime()                   { return replyTime; }
    public void      setReplyTime(Timestamp v)        { replyTime = v; }

    public boolean   isReplied() {
        return adminReply != null && !adminReply.isBlank();
    }
}
