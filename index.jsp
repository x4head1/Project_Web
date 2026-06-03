<%@ page import="db.JavaBean" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    int totalPachete = 0;
    int totalCampanii = 0;
    double venit = 0;
    String mesajDb = "";
    Integer idUtilizatorIndex = (Integer) session.getAttribute("id_utilizator");
    JavaBean bean = new JavaBean();
    try {
        bean.connect();
        totalPachete = bean.numara("pachete");
        totalCampanii = bean.numara("campanii");
        venit = bean.venitTotal();
        bean.disconnect();
    } catch (Exception e) {
        mesajDb = e.getMessage();
    }
%>
<!DOCTYPE html>
<html lang="ro">
<head>
    <meta charset="UTF-8">
    <title>Reachly - Management campanii</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
    <header class="topbar">
        <a class="brand" href="index.jsp">Reachly</a>
        <%@ include file="meniu.jspf" %>
        <div class="auth-links">
            <% if (idUtilizatorIndex == null) { %>
                <a href="login.jsp">Login</a>
                <a class="button small" href="register.jsp">Register</a>
            <% } else { %>
                <a class="link-button" href="logout.jsp">Logout</a>
            <% } %>
        </div>
    </header>

    <main>
        <section class="hero">
            <div class="hero-copy">
                <p class="eyebrow">Web platform for social media promotion</p>
                <h1>Simple campaign management, boosting and recurring payments.</h1>
                <p>Reachly helps companies create promotion campaigns, buy monthly boosting subscriptions and track results through centralized reports and invoices.</p>
                <div class="hero-actions">
                    <a class="button" href="plans.jsp">Choose a plan</a>
                    <a class="link-button" href="campaigns.jsp">Create campaign</a>
                </div>
            </div>
            <div class="product-panel">
                <div class="metric-card">
                    <span>Reach estimat</span>
                    <strong>45k</strong>
                </div>
                <div class="campaign-card active">
                    <span>Active campaign</span>
                    <strong>Lansare colectie vara</strong>
                    <p>Instagram · Facebook · 20 days left</p>
                </div>
                <div class="mini-chart">
                    <span></span><span></span><span></span><span></span><span></span>
                </div>
            </div>
        </section>

        <section class="layout">
            <% if (!mesajDb.equals("")) { %>
                <p class="message">Database is not available: <%= mesajDb %></p>
            <% } %>
            <div class="stats">
                <article><span>Packages</span><strong><%= totalPachete %></strong></article>
                <article><span>Campaigns</span><strong><%= totalCampanii %></strong></article>
                <article><span>Revenue</span><strong><%= venit %> RON</strong></article>
            </div>
        </section>

        <section class="layout feature-grid">
            <article>
                <h2>For company clients</h2>
                <p>Create campaigns, link active subscriptions and track reach, clicks and spent budget.</p>
                <a class="button" href="login.jsp">Enter as company</a>
            </article>
            <article>
                <h2>For marketing specialists</h2>
                <p>Configure scalable packages, monitor revenue and adjust the offer based on global performance.</p>
                <a class="button" href="login.jsp">Enter as specialist</a>
            </article>
            <article>
                <h2>Complete flow</h2>
                <p>Registration, login, password reset, subscription purchase, campaigns, reports and billing.</p>
                <a class="link-button" href="register.jsp">Create account</a>
            </article>
        </section>
    </main>
</body>
</html>
