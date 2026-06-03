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
        try {
            String actiune = request.getParameter("actiune");
            int idSubscriptie = Integer.parseInt(request.getParameter("id_subscriptie"));
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/reachly?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC",
                    "root", "12345")) {
                if ("delete".equals(actiune)) {
                    con.setAutoCommit(false);
                    try (PreparedStatement unlinkCampaigns = con.prepareStatement(
                                "UPDATE campanii SET id_subscriptie = NULL, status = 'Inactive' WHERE id_subscriptie = ? AND id_utilizator = ?;");
                         PreparedStatement deleteInvoices = con.prepareStatement(
                                "DELETE FROM facturi WHERE id_subscriptie = ?;");
                         PreparedStatement deleteSubscription = con.prepareStatement(
                                "DELETE FROM subscriptii WHERE id_subscriptie = ? AND id_utilizator = ? AND recurenta_activa = 0;")) {
                        unlinkCampaigns.setInt(1, idSubscriptie);
                        unlinkCampaigns.setInt(2, idUtilizator);
                        unlinkCampaigns.executeUpdate();

                        deleteInvoices.setInt(1, idSubscriptie);
                        deleteInvoices.executeUpdate();

                        deleteSubscription.setInt(1, idSubscriptie);
                        deleteSubscription.setInt(2, idUtilizator);
                        int deleted = deleteSubscription.executeUpdate();
                        con.commit();
                        mesaj = deleted > 0 ? "Stopped subscription has been deleted." : "Only stopped subscriptions can be deleted.";
                    } catch (Exception e) {
                        con.rollback();
                        throw e;
                    }
                } else {
                    int recurentaActiva = "resume".equals(actiune) ? 1 : 0;
                    try (PreparedStatement ps = con.prepareStatement(
                            "UPDATE subscriptii SET recurenta_activa = ? WHERE id_subscriptie = ? AND id_utilizator = ?;")) {
                        ps.setInt(1, recurentaActiva);
                        ps.setInt(2, idSubscriptie);
                        ps.setInt(3, idUtilizator);
                        int updated = ps.executeUpdate();
                        if (updated > 0 && recurentaActiva == 1) {
                            mesaj = "Recurrence has been resumed.";
                        } else if (updated > 0) {
                            mesaj = "Recurrence has been disabled. The package remains active until the paid period ends.";
                        } else {
                            mesaj = "This subscription could not be updated.";
                        }
                    }
                }
            }
        } catch (Exception e) {
            mesaj = e.getMessage();
        }
    }
%>
<!DOCTYPE html>
<html lang="ro">
<head>
    <meta charset="UTF-8">
    <title>Billing - Reachly</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
    <header class="topbar"><a class="brand" href="index.jsp">Reachly</a><%@ include file="meniu.jspf" %></header>
    <main class="layout two-column">
        <section class="panel">
            <h1>Active subscriptions</h1>
            <% if (!mesaj.equals("")) { %><p class="message"><%= mesaj %></p><% } %>
            <%
                JavaBean bean = new JavaBean();
                try {
                    bean.connect();
                    ResultSet subs = bean.vedeSubscriptii(idUtilizator);
                    while (subs.next()) {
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
            <article class="list-card" id="subscription-<%= subs.getInt("id_subscriptie") %>">
                <div>
                    <span class="pill <%= subs.getInt("recurenta_activa") == 1 ? "pill-active" : "pill-stopped" %>"><%= subs.getInt("recurenta_activa") == 1 ? "Active" : "Stopped" %></span>
                    <h2 class="inline-status">
                        <%= subs.getString("nume_pachet") %>
                        <% if (pachetProblema) { %>
                            <span class="issue-dot" title="This package is no longer available">!</span>
                        <% } %>
                    </h2>
                    <p>Valid until <%= subs.getString("data_final") %>. Recurrence: <%= subs.getInt("recurenta_activa") == 1 ? "active" : "disabled" %></p>
                </div>
                <% if (subs.getInt("recurenta_activa") == 1) { %>
                    <form method="post" action="billing.jsp#subscription-<%= subs.getInt("id_subscriptie") %>">
                        <input type="hidden" name="actiune" value="disable">
                        <input type="hidden" name="id_subscriptie" value="<%= subs.getInt("id_subscriptie") %>">
                        <button class="danger-button" type="submit">Disable recurrence</button>
                    </form>
                <% } else { %>
                    <div class="row-actions">
                        <form method="post" action="billing.jsp#subscription-<%= subs.getInt("id_subscriptie") %>">
                            <input type="hidden" name="actiune" value="resume">
                            <input type="hidden" name="id_subscriptie" value="<%= subs.getInt("id_subscriptie") %>">
                            <button class="success-button" type="submit">Resume recurrence</button>
                        </form>
                        <form method="post" action="billing.jsp">
                            <input type="hidden" name="actiune" value="delete">
                            <input type="hidden" name="id_subscriptie" value="<%= subs.getInt("id_subscriptie") %>">
                            <button class="icon-button danger-button" type="submit" title="Delete subscription" aria-label="Delete subscription">&#128465;</button>
                        </form>
                    </div>
                <% } %>
            </article>
            <%
                    }
            %>
        </section>
        <section class="panel">
            <h1>Invoices</h1>
            <table>
                <thead><tr><th>Package</th><th>Date</th><th>Amount</th><th>PDF</th></tr></thead>
                <tbody>
                    <%
                        ResultSet facturi = bean.vedeFacturi(idUtilizator);
                        while (facturi.next()) {
                    %>
                    <tr>
                        <td><%= facturi.getString("nume_pachet") %></td>
                        <td><%= facturi.getString("data_factura") %></td>
                        <td><%= facturi.getDouble("suma") %> RON</td>
                        <td><a href="#"><%= facturi.getString("fisier_pdf") %></a></td>
                    </tr>
                    <%
                        }
                        bean.disconnect();
                    } catch (Exception e) {
                    %>
                    <p class="message"><%= e.getMessage() %></p>
                    <% } %>
                </tbody>
            </table>
        </section>
    </main>
</body>
</html>
