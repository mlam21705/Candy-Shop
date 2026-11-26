package controller;

import dal.CategoryDAO;
import dal.ProductDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * HomeServlet - FIXED
 * AuthFilter đã bảo vệ /home, nên không cần check user ở đây nữa.
 * Load categories + top 5 sản phẩm bán chạy để home.jsp render đúng.
 */
@WebServlet("/home")
public class HomeServlet extends HttpServlet {

    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final ProductDAO productDAO = new ProductDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        try {
            req.setAttribute("categories", categoryDAO.getAllActive());

            // Top 5 sản phẩm bán chạy
            req.setAttribute("topProducts", productDAO.getTop5BestSellerProducts());

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("categories", new java.util.ArrayList<>());
            req.setAttribute("topProducts", new java.util.ArrayList<>());
        }

        req.getRequestDispatcher("home.jsp").forward(req, resp);
    }
}