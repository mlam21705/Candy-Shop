package controller;

import dal.ProductDAO;
import dal.CategoryDAO;
import model.Product;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet(name = "ProductServlet", urlPatterns = {"/admin-product"})
public class ProductServlet extends HttpServlet {

    private ProductDAO productDAO;
    private CategoryDAO categoryDAO;

    @Override
    public void init() {
        productDAO = new ProductDAO();
        categoryDAO = new CategoryDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if (action == null) action = "list";

        try {
            switch (action) {
                case "search" -> searchProduct(request, response);
                case "add" -> showAddForm(request, response);
                case "edit" -> showEditForm(request, response);
                case "delete" -> deleteProduct(request, response);
                default -> listProduct(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin-product");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        try {
            if ("insert".equals(action)) {
                insertProduct(request, response);
            } else if ("update".equals(action)) {
                updateProduct(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/admin-product");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin-product");
        }
    }

    private void listProduct(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int page = parsePage(request);
        int total = productDAO.countAll();
        int totalPages = (int) Math.ceil((double) total / productDAO.getPageSize());

        request.setAttribute("products", productDAO.getByPage(page));
        request.setAttribute("page", page);
        request.setAttribute("totalPages", totalPages);

        request.getRequestDispatcher("/admin/product.jsp").forward(request, response);
    }

    private void searchProduct(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");
        if (keyword == null) keyword = "";

        int page = parsePage(request);
        int total = productDAO.countSearch(keyword);
        int totalPages = (int) Math.ceil((double) total / productDAO.getPageSize());

        request.setAttribute("products", productDAO.searchByPage(keyword, page));
        request.setAttribute("page", page);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("keyword", keyword);

        request.getRequestDispatcher("/admin/product.jsp").forward(request, response);
    }

    private void showAddForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute("categories", categoryDAO.getAll());
        request.getRequestDispatcher("/admin/product-add.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            int id = Integer.parseInt(request.getParameter("id"));
            Product product = productDAO.getByIdAdmin(id);

            if (product == null) {
                response.sendRedirect(request.getContextPath() + "/admin-product");
                return;
            }

            request.setAttribute("product", product);
            request.setAttribute("categories", categoryDAO.getAll());
            request.getRequestDispatcher("/admin/product-edit.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin-product");
        }
    }

    private void insertProduct(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        try {
            String name = request.getParameter("name");
            int categoryID = Integer.parseInt(request.getParameter("categoryID"));

            productDAO.insert(name, categoryID);
            response.sendRedirect(request.getContextPath() + "/admin-product");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin-product");
        }
    }

    private void updateProduct(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        try {
            int id = Integer.parseInt(request.getParameter("id"));
            String name = request.getParameter("name");
            int categoryID = Integer.parseInt(request.getParameter("categoryID"));

            productDAO.update(id, name, categoryID);
            response.sendRedirect(request.getContextPath() + "/admin-product");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin-product");
        }
    }

    private void deleteProduct(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        try {
            int id = Integer.parseInt(request.getParameter("id"));
            productDAO.delete(id);
            response.sendRedirect(request.getContextPath() + "/admin-product");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin-product");
        }
    }

    private int parsePage(HttpServletRequest req) {
        try {
            return Math.max(1, Integer.parseInt(req.getParameter("page")));
        } catch (Exception e) {
            return 1;
        }
    }
}