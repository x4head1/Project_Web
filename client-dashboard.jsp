<%@ page import="java.sql.*" %>
<%@ page import="db.JavaBean" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    Integer idClient = (Integer) session.getAttribute("id_utilizator");
    String rolClient = (String) session.getAttribute("rol");
    if (idClient == null || !"Antreprenor".equals(rolClient)) {
        response.sendRedirect("login.jsp");
        return;
    }

    String numeClient = (String) session.getAttribute("nume_utilizator");
    int campanii = 0;
    int subscriptii = 0;
    int facturi = 0;
%>
<!DOCTYPE html>
<html lang="ro">
<head>
    <meta charset="UTF-8">
    <title>Client dashboard - Reachly</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
    <header class="topbar">
        <a class="brand" href="index.jsp">Reachly</a>
        <%@ include file="meniu.jspf" %>
        <a class="link-button" href="logout.jsp">Logout</a>
    </header>

    <main class="layout">
        <section class="page-head">
            <div>
                <p class="eyebrow">Company client</p>
                <h1>Welcome, <%= numeClient %></h1>
            </div>
            <a class="button" href="campaigns.jsp">New campaign</a>
        </section>

        <%
            JavaBean bean = new JavaBean();
            try {
                bean.connect();
                ResultSet rsCampanii = bean.vedeCampanii(idClient);
                while (rsCampanii.next()) { campanii++; }
                ResultSet rsSub = bean.vedeSubscriptii(idClient);
                while (rsSub.next()) { subscriptii++; }
                ResultSet rsFacturi = bean.vedeFacturi(idClient);
                while (rsFacturi.next()) { facturi++; }
                bean.disconnect();
            } catch (Exception e) {
        %>
            <p class="message"><%= e.getMessage() %></p>
        <%
            }
        %>

        <section class="stats">
            <article><span>Campaigns</span><strong><%= campanii %></strong></article>
            <article><span>Subscriptions</span><strong><%= subscriptii %></strong></article>
            <article><span>Invoices</span><strong><%= facturi %></strong></article>
        </section>

        <section class="dashboard-grid">
            <article class="panel">
                <h2>1. Choose a plan</h2>
                <p>Compare boosting packages by price, estimated reach and number of platforms.</p>
                <a class="button" href="plans.jsp">View subscriptions</a>
            </article>
            <article class="panel">
                <h2>2. Create campaigns</h2>
                <p>Define name, description, post URL and promotion period.</p>
                <a class="button" href="campaigns.jsp">Manage campaigns</a>
            </article>
            <article class="panel">
                <h2>3. Monitor results</h2>
                <p>Check reach, clicks and spent budget for active campaigns.</p>
                <a class="button" href="reports.jsp">Open reports</a>
            </article>
            <article class="panel">
                <h2>4. Billing</h2>
                <p>Review completed transactions and disable recurrence when needed.</p>
                <a class="button" href="billing.jsp">Payments and invoices</a>
            </article>
        </section>
    </main>
</body>
</html>
