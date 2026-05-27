<%@ page import="db.JavaBean" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    Integer idSpecialist = (Integer) session.getAttribute("id_utilizator");
    String rolSpecialist = (String) session.getAttribute("rol");
    if (idSpecialist == null || !"Specialist".equals(rolSpecialist)) {
        response.sendRedirect("login.jsp");
        return;
    }

    String numeSpecialist = (String) session.getAttribute("nume_utilizator");
    int pachete = 0;
    int clienti = 0;
    double venit = 0;
    JavaBean bean = new JavaBean();
    try {
        bean.connect();
        pachete = bean.numara("pachete");
        clienti = bean.numara("utilizatori");
        venit = bean.venitTotal();
        bean.disconnect();
    } catch (Exception e) {
    }
%>
<!DOCTYPE html>
<html lang="ro">
<head>
    <meta charset="UTF-8">
    <title>Specialist dashboard - Reachly</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
    <header class="topbar">
        <a class="brand" href="index.jsp">Reachly</a>
        <%@ include file="meniu.jspf" %>
        <a class="link-button" href="logout.jsp">Logout</a>
    </header>

    <main class="layout">
        <section class="page-head specialist-head">
            <div>
                <p class="eyebrow">Marketing specialist</p>
                <h1>Control panel, <%= numeSpecialist %></h1>
            </div>
            <a class="button" href="specialist.jsp">Create package</a>
        </section>

        <section class="stats">
            <article><span>Defined packages</span><strong><%= pachete %></strong></article>
            <article><span>Total users</span><strong><%= clienti %></strong></article>
            <article><span>Generated revenue</span><strong><%= venit %> RON</strong></article>
        </section>

        <section class="dashboard-grid">
            <article class="panel">
                <h2>Package administration</h2>
                <p>Create, update or archive boosting packages available to clients.</p>
                <a class="button" href="specialist.jsp">Manage packages</a>
            </article>
            <article class="panel">
                <h2>Validity and resources</h2>
                <p>Configure monthly price, number of active campaigns, included reach and supported platforms.</p>
                <a class="button" href="specialist.jsp">Configure offer</a>
            </article>
            <article class="panel">
                <h2>Global performance</h2>
                <p>Analyze revenue and package popularity for the commercial strategy.</p>
                <a class="button" href="reports.jsp">View performance</a>
            </article>
        </section>
    </main>
</body>
</html>
