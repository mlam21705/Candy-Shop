package controller;

import dal.CategoryDAO;
import dal.ProductDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.ArrayList;

@WebServlet("/products")
public class ProductListServlet extends HttpServlet {

    private final CategoryDAO cdao = new CategoryDAO();
    private final ProductDAO pdao = new ProductDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        Integer cid = parseInt(request.getParameter("cid"));
        Double min = parseDouble(request.getParameter("min"));
        Double max = parseDouble(request.getParameter("max"));
        String sort = request.getParameter("sort");
        String q = request.getParameter("q");

        if (q != null) {
            q = q.trim();
            if (q.isEmpty()) {
                q = null;
            }
        }

        if (min != null && max != null && min > max) {
            double temp = min;
            min = max;
            max = temp;
        }

        if (sort == null || sort.trim().isEmpty()) {
            sort = "relevant";
        }

        try {
            request.setAttribute("categories", cdao.getAllActive());
            request.setAttribute("products", pdao.filter(cid, min, max, q, sort));
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("categories", new ArrayList<>());
            request.setAttribute("products", new ArrayList<>());
        }

        request.setAttribute("selectedCid", cid);
        request.setAttribute("min", min);
        request.setAttribute("max", max);
        request.setAttribute("q", q);
        request.setAttribute("sort", sort);

        request.getRequestDispatcher("/products.jsp").forward(request, response);
    }

    private Integer parseInt(String s) {
        try {
            return (s == null || s.trim().isEmpty()) ? null : Integer.parseInt(s.trim());
        } catch (Exception e) {
            return null;
        }
    }

    private Double parseDouble(String s) {
        try {
            return (s == null || s.trim().isEmpty()) ? null : Double.parseDouble(s.trim());
        } catch (Exception e) {
            return null;
        }
    }
}