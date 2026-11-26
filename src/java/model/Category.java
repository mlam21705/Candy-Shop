package model;

public class Category {
    private int     categoryID;
    private String  categoryName;
    private boolean status;

    public Category() {}

    public Category(int categoryID, String categoryName) {
        this.categoryID   = categoryID;
        this.categoryName = categoryName;
        this.status       = true;
    }

    public int    getCategoryID()                    { return categoryID; }
    public void   setCategoryID(int v)               { categoryID = v; }

    public String getCategoryName()                  { return categoryName; }
    public void   setCategoryName(String v)          { categoryName = v; }

    public boolean isStatus()                        { return status; }
    public void    setStatus(boolean v)              { status = v; }
}
