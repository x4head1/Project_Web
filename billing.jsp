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
            beanPost.dezactiveazaRecurenta(Integer.parseInt(request.getParameter("id_subscriptie")), idUtilizator);
            beanPost.disconnect();
            mesaj = "Recurrence has been disabled. The package remains active until the paid period ends.";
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
            %>
            <article class="list-card">
                <div>
                    <span class="pill"><%= subs.getString("status") %></span>
                    <h2><%= subs.getString("nume_pachet") %></h2>
                    <p>Valid until <%= subs.getString("data_final") %>. Recurrence: <%= subs.getInt("recurenta_activa") == 1 ? "active" : "disabled" %></p>
                </div>
                <form method="post" action="billing.jsp">
                    <input type="hidden" name="id_subscriptie" value="<%= subs.getInt("id_subscriptie") %>">
                    <button type="submit">Disable recurrence</button>
                </form>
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
