package controller;

import dal.CategoryDAO;
import dal.ProductDAO;
import dal.VoucherDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import model.Voucher;

@WebServlet("/landing")
public class LandingServlet extends HttpServlet {

    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final ProductDAO productDAO = new ProductDAO();
    private final VoucherDAO voucherDAO = new VoucherDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html; charset=UTF-8");

        HttpSession session = req.getSession(false);
        System.out.println("LANDING URI = " + req.getRequestURI());
        System.out.println("LANDING SESSION = " + (session == null ? "null" : session.getId()));
        System.out.println("LANDING USER = " + (session == null ? null : session.getAttribute("user")));

        try {
            req.setAttribute("categories", categoryDAO.getAllActive());
            req.setAttribute("newProducts", productDAO.getTop8NewestProducts());
            req.setAttribute("bestSellers", productDAO.getTop8BestSellerProducts());

            List<Voucher> landingVouchers = voucherDAO.getLandingVouchers();
            if (landingVouchers == null) {
                landingVouchers = new ArrayList<>();
            }

            System.out.println("LANDING VOUCHERS SIZE = " + landingVouchers.size());
            req.setAttribute("landingVouchers", landingVouchers);

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("categories", new ArrayList<>());
            req.setAttribute("newProducts", new ArrayList<>());
            req.setAttribute("bestSellers", new ArrayList<>());
            req.setAttribute("landingVouchers", new ArrayList<>());
        }

        req.getRequestDispatcher("/landing.jsp").forward(req, resp);
    }
}