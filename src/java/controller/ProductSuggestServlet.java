package controller;

import dal.ProductDAO;
import model.Product;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@WebServlet("/product-suggest")
public class ProductSuggestServlet extends HttpServlet {

    private ProductDAO productDAO;

    @Override
    public void init() {
        productDAO = new ProductDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        String q = request.getParameter("q");
        if (q == null) q = "";
        q = q.trim();

        PrintWriter out = response.getWriter();

        if (q.isEmpty()) {
            out.print("[]");
            return;
        }

        List<Product> list = productDAO.suggestProducts(q, 8);

        StringBuilder json = new StringBuilder("[");
        for (int i = 0; i < list.size(); i++) {
            Product p = list.get(i);

            String name = p.getProductName() == null ? "" : p.getProductName();
            String image = p.getImage() == null ? "" : p.getImage();

            json.append("{")
                .append("\"id\":").append(p.getProductID()).append(",")
                .append("\"name\":\"").append(escapeJson(name)).append("\",")
                .append("\"image\":\"").append(escapeJson(image)).append("\",")
                .append("\"price\":").append(p.getPrice())
                .append("}");

            if (i < list.size() - 1) {
                json.append(",");
            }
        }
        json.append("]");

        out.print(json.toString());
    }

    private String escapeJson(String s) {
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "")
                .replace("\r", "");
    }
}