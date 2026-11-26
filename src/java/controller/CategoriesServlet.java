package controller;

import dal.CategoryDAO;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/category")
public class CategoriesServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if (action == null) action = "list";

        switch (action) {
            case "delete" -> deleteCategory(request, response);
            case "add"    -> showAddForm(request, response);
            default       -> listCategory(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if ("insert".equals(request.getParameter("action"))) {
            insertCategory(request, response);
        }
    }

    private void listCategory(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        CategoryDAO dao    = new CategoryDAO();
        int page           = parsePage(request);
        int total          = dao.countAll();
        int totalPages     = (int) Math.ceil((double) total / dao.getPageSize());
        request.setAttribute("categories", dao.getByPage(page));
        request.setAttribute("page",       page);
        request.setAttribute("totalPages", totalPages);
        request.getRequestDispatcher("/admin/category-list.jsp").forward(request, response);
    }

    private void showAddForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/admin/category-add.jsp").forward(request, response);
    }

    private void insertCategory(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        new CategoryDAO().insert(request.getParameter("name"));
        response.sendRedirect(request.getContextPath() + "/category");
    }

    private void deleteCategory(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        new CategoryDAO().delete(Integer.parseInt(request.getParameter("id")));
        response.sendRedirect(request.getContextPath() + "/category");
    }

    private int parsePage(HttpServletRequest req) {
        try { return Math.max(1, Integer.parseInt(req.getParameter("page"))); }
        catch (Exception e) { return 1; }
    }
}
