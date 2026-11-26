<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ page import="java.util.*" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Dashboard – Admin</title>
<%@ include file="_nav.jsp" %>
<script src="https://cdnjs.cloudflare.com/ajax/libs/Chart.js/4.4.1/chart.umd.min.js"></script>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css">
</head>
<body>
<div class="main-wrap">

  <div class="topbar">
    <h1>📊 Dashboard</h1>
    <div class="topbar-right"><span class="badge-role badge-admin">Admin</span></div>
  </div>

  <div class="content">

    <c:if test="${not empty sessionScope.msg}">
      <div class="msg-box msg-success">${sessionScope.msg}</div>
      <c:remove var="msg" scope="session"/>
    </c:if>

    <%
      @SuppressWarnings("unchecked")
      Map<String,Double> revMap = (Map<String,Double>) request.getAttribute("revenueByMonth");
      @SuppressWarnings("unchecked")
      Map<String,Double> costMap = (Map<String,Double>) request.getAttribute("costByMonth");
      @SuppressWarnings("unchecked")
      Map<String,Double> profMap = (Map<String,Double>) request.getAttribute("profitByMonth");

      if (revMap == null) revMap = new LinkedHashMap<>();
      if (costMap == null) costMap = new LinkedHashMap<>();
      if (profMap == null) profMap = new LinkedHashMap<>();

      List<String> months = new ArrayList<>(revMap.keySet());
      for (String k : costMap.keySet()) if (!months.contains(k)) months.add(k);
      for (String k : profMap.keySet()) if (!months.contains(k)) months.add(k);
      Collections.sort(months);

      StringBuilder jsLabels = new StringBuilder("[");
      StringBuilder jsRev = new StringBuilder("[");
      StringBuilder jsCost = new StringBuilder("[");
      StringBuilder jsProf = new StringBuilder("[");

      for (int i = 0; i < months.size(); i++) {
          String m = months.get(i);
          if (i > 0) {
              jsLabels.append(",");
              jsRev.append(",");
              jsCost.append(",");
              jsProf.append(",");
          }
          jsLabels.append("'").append(m).append("'");
          jsRev.append(revMap.getOrDefault(m, 0.0));
          jsCost.append(costMap.getOrDefault(m, 0.0));
          jsProf.append(profMap.getOrDefault(m, 0.0));
      }

      jsLabels.append("]");
      jsRev.append("]");
      jsCost.append("]");
      jsProf.append("]");

      boolean hasLine = !months.isEmpty();

      @SuppressWarnings("unchecked")
      Map<String,Integer> topMap = (Map<String,Integer>) request.getAttribute("topProducts");
      if (topMap == null) topMap = new LinkedHashMap<>();

      StringBuilder pLabels = new StringBuilder("[");
      StringBuilder pData = new StringBuilder("[");
      boolean pFirst = true;
      for (Map.Entry<String,Integer> e : topMap.entrySet()) {
          if (!pFirst) {
              pLabels.append(",");
              pData.append(",");
          }
          String nm = e.getKey().replace("'","\\'");
          if (nm.length() > 22) nm = nm.substring(0,22) + "…";
          pLabels.append("'").append(nm).append("'");
          pData.append(e.getValue());
          pFirst = false;
      }
      pLabels.append("]");
      pData.append("]");
      boolean hasBar = !topMap.isEmpty();
    %>

    <div class="stats-grid">
      <div class="stat-card stat-revenue">
        <div class="stat-icon">💰</div>
        <div>
          <div class="stat-label">Tổng doanh thu</div>
          <div class="stat-value"><fmt:formatNumber value="${revenue}" type="number" groupingUsed="true"/>₫</div>
        </div>
      </div>

      <div class="stat-card stat-cost">
        <div class="stat-icon">💵</div>
        <div>
          <div class="stat-label">Tổng tiền vốn</div>
          <div class="stat-value"><fmt:formatNumber value="${cost}" type="number" groupingUsed="true"/>₫</div>
        </div>
      </div>

      <div class="stat-card stat-profit">
        <div class="stat-icon">📈</div>
        <div>
          <div class="stat-label">Tổng lợi nhuận</div>
          <div class="stat-value"><fmt:formatNumber value="${profit}" type="number" groupingUsed="true"/>₫</div>
        </div>
      </div>
    </div>

    <div class="section-card">
      <div class="section-title">📈 Doanh thu, Tiền vốn &amp; Lợi nhuận theo tháng</div>
      <% if (!hasLine) { %>
        <div class="empty-chart">📭 Chưa có đơn hàng hoàn thành để hiển thị biểu đồ.</div>
      <% } else { %>
        <div class="chart-wrap"><canvas id="lineChart"></canvas></div>
      <% } %>
    </div>

    <div class="two-col">

      <div class="section-card" style="margin-bottom:0">
        <div class="section-title">🏆 Top 5 sản phẩm bán chạy</div>
        <% if (!hasBar) { %>
          <p style="color:#999;font-size:13px;">Chưa có dữ liệu.</p>
        <% } else { %>
          <table>
            <thead><tr><th>#</th><th>Sản phẩm</th><th>Đã bán</th><th></th></tr></thead>
            <tbody>
              <%
                int maxSold = topMap.values().stream().mapToInt(Integer::intValue).max().orElse(1);
                int rnk = 1;
                for (Map.Entry<String,Integer> e : topMap.entrySet()) {
                  int pct = (int)(e.getValue() * 100.0 / maxSold);
              %>
              <tr>
                <td><strong><%=rnk++%></strong></td>
                <td style="max-width:130px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;"><%=e.getKey()%></td>
                <td><strong><%=e.getValue()%></strong></td>
                <td><div class="bar-wrap"><div class="bar" style="width:<%=pct%>%"></div></div></td>
              </tr>
              <% } %>
            </tbody>
          </table>
        <% } %>
      </div>

      <div class="section-card" style="margin-bottom:0">
        <div class="section-title">📅 Chi tiết tài chính theo tháng</div>
        <% if (!hasLine) { %>
          <p style="color:#999;font-size:13px;">Chưa có dữ liệu.</p>
        <% } else { %>
          <div style="max-height:260px;overflow-y:auto;">
            <table>
              <thead>
                <tr>
                  <th>Tháng</th>
                  <th style="text-align:right">Doanh thu</th>
                  <th style="text-align:right">Tiền vốn</th>
                  <th style="text-align:right">Lợi nhuận</th>
                </tr>
              </thead>
              <tbody>
                <%
                  for (String m : months) {
                    double r = revMap.getOrDefault(m, 0.0);
                    double c = costMap.getOrDefault(m, 0.0);
                    double p = profMap.getOrDefault(m, 0.0);
                    String cl = p >= 0 ? "#2e7d32" : "#c62828";
                %>
                <tr>
                  <td><%=m%></td>
                  <td style="text-align:right"><fmt:formatNumber value="<%=r%>" type="number" groupingUsed="true"/>₫</td>
                  <td style="text-align:right"><fmt:formatNumber value="<%=c%>" type="number" groupingUsed="true"/>₫</td>
                  <td style="text-align:right;color:<%=cl%>;font-weight:600">
                    <%=p>=0?"+":""%><fmt:formatNumber value="<%=p%>" type="number" groupingUsed="true"/>₫
                  </td>
                </tr>
                <% } %>
              </tbody>
            </table>
          </div>
        <% } %>
      </div>

    </div>

    <% if (hasBar) { %>
    <div class="section-card">
      <div class="section-title">📊 Biểu đồ sản phẩm bán chạy</div>
      <div class="chart-wrap" style="height:230px;"><canvas id="barChart"></canvas></div>
    </div>
    <% } %>

    <div class="section-card">
      <div class="section-title">📉 Thiệt hại bom hàng</div>
      <div style="font-size:24px;font-weight:700;color:#c62828;">
        <fmt:formatNumber value="${totalLoss}" type="number" groupingUsed="true"/>₫
      </div>
      <div style="margin-top:6px;color:#777;font-size:13px;">
        Tổng giá trị thiệt hại từ các đơn hàng có trạng thái bom.
      </div>
    </div>

    <div class="section-card">
      <div class="section-title">🔗 Truy cập nhanh</div>
      <div class="quick-links">
        <a class="quick-link" style="background:#1a1a2e" href="${pageContext.request.contextPath}/admin-product">🍫 Sản phẩm</a>
        <a class="quick-link" style="background:#1565c0" href="${pageContext.request.contextPath}/order">📋 Đơn hàng</a>
        <a class="quick-link" style="background:#00695c" href="${pageContext.request.contextPath}/inventory">📦 Kho hàng</a>
        <a class="quick-link" style="background:#4527a0" href="${pageContext.request.contextPath}/shipment">🚚 Vận chuyển</a>
        <a class="quick-link" style="background:#6a1b9a" href="${pageContext.request.contextPath}/admin-control?action=listUser">👥 Người dùng</a>
        <a class="quick-link" style="background:#e65100" href="${pageContext.request.contextPath}/admin-control?action=listVoucher">🎟️ Voucher</a>
        <a class="quick-link" style="background:#c62828" href="${pageContext.request.contextPath}/admin-control?action=listReview">⭐ Đánh giá</a>
      </div>
    </div>

  </div>
</div>

<% if (hasLine) { %>
<script>

const hasLineChart = <%=hasLine%>;
const hasBarChart = <%=hasBar%>;

const chartLabels = <%=jsLabels%>;
const chartRevenue = <%=jsRev%>;
const chartCost = <%=jsCost%>;
const chartProfit = <%=jsProf%>;

const productLabels = <%=pLabels%>;
const productData = <%=pData%>;

</script>

<script src="${pageContext.request.contextPath}/js/dashboard.js"></script>
<% } %>

</body>
</html>