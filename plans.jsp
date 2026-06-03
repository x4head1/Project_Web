<%@ page import="java.sql.*" %>
<%@ page import="db.JavaBean" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    Integer idUtilizator = (Integer) session.getAttribute("id_utilizator");
    String rolCurent = (String) session.getAttribute("rol");
    if (idUtilizator == null || !"Antreprenor".equals(rolCurent)) {
        response.sendRedirect("login.jsp");
        return;
    }

    String mesaj = "";
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        JavaBean beanPost = new JavaBean();
        try {
            beanPost.connect();
            beanPost.cumparaSubscriptie(idUtilizator, Integer.parseInt(request.getParameter("id_pachet")));
            beanPost.disconnect();
            mesaj = "Subscription has been activated and invoice has been generated.";
        } catch (Exception e) {
            mesaj = e.getMessage();
        }
    }
%>
<!DOCTYPE html>
<html lang="ro">
<head>
    <meta charset="UTF-8">
    <title>Subscriptions - Reachly</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
    <header class="topbar"><a class="brand" href="index.jsp">Reachly</a><%@ include file="meniu.jspf" %></header>
    <main class="layout">
        <section class="page-head">
            <div>
                <p class="eyebrow">Subscriptions and plans</p>
                <h1>Boosting packages</h1>
            </div>
            <a class="link-button" href="billing.jsp">View invoices</a>
        </section>
        <% if (!mesaj.equals("")) { %><p class="message"><%= mesaj %></p><% } %>

        <section class="panel">
            <h2>My subscriptions</h2>
            <table>
                <thead>
                    <tr>
                        <th>Package</th>
                        <th>Status</th>
                        <th>Validity</th>
                        <th>Recurrence</th>
                        <th>Monthly price</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        boolean areSubscriptii = false;
                        JavaBean beanSub = new JavaBean();
                        try {
                            beanSub.connect();
                            ResultSet subs = beanSub.vedeSubscriptii(idUtilizator);
                            while (subs.next()) {
                                areSubscriptii = true;
                                String statusPachet = "";
                                try {
                                    Class.forName("com.mysql.cj.jdbc.Driver");
                                    try (Connection conStatus = DriverManager.getConnection(
                                            "jdbc:mysql://localhost:3306/reachly?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC",
                                            "root", "12345");
                                         PreparedStatement psStatus = conStatus.prepareStatement("SELECT status FROM pachete WHERE id_pachet = ?;")) {
                                        psStatus.setInt(1, subs.getInt("id_pachet"));
                                        ResultSet rsStatus = psStatus.executeQuery();
                                        if (rsStatus.next()) {
                                            statusPachet = rsStatus.getString("status");
                                        }
                                    }
                                } catch (Exception ignored) {
                                    statusPachet = "";
                                }
                                boolean pachetProblema = !"Published".equals(statusPachet);
                    %>
                    <tr>
                        <td>
                            <span class="inline-status">
                                <%= subs.getString("nume_pachet") %>
                                <% if (pachetProblema) { %>
                                    <span class="issue-dot" title="This package is no longer available">!</span>
                                <% } %>
                            </span>
                        </td>
                        <td><span class="pill <%= subs.getInt("recurenta_activa") == 1 ? "pill-active" : "pill-stopped" %>"><%= subs.getInt("recurenta_activa") == 1 ? "Active" : "Stopped" %></span></td>
                        <td><%= subs.getString("data_start") %> - <%= subs.getString("data_final") %></td>
                        <td><%= subs.getInt("recurenta_activa") == 1 ? "Active" : "Disabled" %></td>
                        <td><%= subs.getDouble("pret_lunar") %> RON</td>
                    </tr>
                    <%
                            }
                            beanSub.disconnect();
                        } catch (Exception e) {
                    %>
                    <tr><td colspan="5" class="error"><%= e.getMessage() %></td></tr>
                    <%
                        }
                        if (!areSubscriptii) {
                    %>
                    <tr><td colspan="5">There are no active subscriptions for this account.</td></tr>
                    <%
                        }
                    %>
                </tbody>
            </table>
        </section>

        <section class="plan-grid">
            <%
                JavaBean bean = new JavaBean();
                try {
                    bean.connect();
                    ResultSet rs = bean.vedePachetePublice();
                    while (rs.next()) {
            %>
            <article class="plan-card">
                <span><%= rs.getInt("reach_estimat") %> reach estimat</span>
                <h2><%= rs.getString("nume_pachet") %></h2>
                <p><%= rs.getString("descriere") %></p>
                <strong><%= rs.getDouble("pret_lunar") %> RON / month</strong>
                <ul>
                    <li><%= rs.getInt("campanii_maxime") %> active campaigns</li>
                    <li><%= rs.getInt("platforme_suportate") %> supported platforms</li>
                    <li>Validity <%= rs.getInt("valabilitate_luni") %> month</li>
                </ul>
                <form method="post" action="plans.jsp">
                    <input type="hidden" name="id_pachet" value="<%= rs.getInt("id_pachet") %>">
                    <button type="submit">Buy / Subscribe</button>
                </form>
            </article>
            <%
                    }
                    bean.disconnect();
                } catch (Exception e) {
            %>
            <p class="message"><%= e.getMessage() %></p>
            <% } %>
        </section>
    </main>
</body>
</html>
