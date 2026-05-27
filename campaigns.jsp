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
            String actiune = request.getParameter("actiune");
            if ("adauga".equals(actiune)) {
                String dataStart = request.getParameter("data_start");
                String dataFinal = request.getParameter("data_final");
                if (dataStart == null || dataFinal == null || dataStart.compareTo(dataFinal) > 0) {
                    mesaj = "Campaign dates are invalid.";
                } else {
                    beanPost.adaugaCampanie(idUtilizator, request.getParameter("nume_campanie"), request.getParameter("descriere"),
                            request.getParameter("url_postare"), dataStart, dataFinal);
                    mesaj = "Campaign has been saved.";
                }
            } else if ("asociaza".equals(actiune)) {
                beanPost.asociazaSubscriptie(Integer.parseInt(request.getParameter("id_campanie")),
                        Integer.parseInt(request.getParameter("id_subscriptie")), idUtilizator);
                mesaj = "Subscription has been linked to the campaign.";
            } else if ("sterge".equals(actiune)) {
                beanPost.stergeCampanie(Integer.parseInt(request.getParameter("id_campanie")), idUtilizator);
                mesaj = "Inactive campaign has been deleted.";
            } else if ("raport".equals(actiune)) {
                beanPost.genereazaRaportDemo(Integer.parseInt(request.getParameter("id_campanie")), idUtilizator);
                mesaj = "Demo report generated.";
            }
            beanPost.disconnect();
        } catch (Exception e) {
            mesaj = e.getMessage();
        }
    }
%>
<!DOCTYPE html>
<html lang="ro">
<head>
    <meta charset="UTF-8">
    <title>Campaigns - Reachly</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
    <header class="topbar"><a class="brand" href="index.jsp">Reachly</a><%@ include file="meniu.jspf" %></header>
    <main class="layout two-column">
        <section class="panel">
            <h1>New campaign</h1>
            <% if (!mesaj.equals("")) { %><p class="message"><%= mesaj %></p><% } %>
            <form method="post" action="campaigns.jsp">
                <input type="hidden" name="actiune" value="adauga">
                <label>Campaign name<input name="nume_campanie" type="text"></label>
                <label>Description<textarea name="descriere" rows="4"></textarea></label>
                <label>Post URL<input name="url_postare" type="text"></label>
                <div class="form-grid">
                    <label>Start date<input name="data_start" type="date"></label>
                    <label>End date<input name="data_final" type="date"></label>
                </div>
                <button type="submit">Save campaign</button>
            </form>
        </section>

        <section class="panel">
            <h1>My campaigns</h1>
            <%
                JavaBean bean = new JavaBean();
                try {
                    bean.connect();
                    ResultSet rs = bean.vedeCampanii(idUtilizator);
                    while (rs.next()) {
            %>
            <article class="list-card">
                <div>
                    <span class="pill"><%= rs.getString("status") %></span>
                    <h2><%= rs.getString("nume_campanie") %></h2>
                    <p><%= rs.getString("descriere") %></p>
                    <small><%= rs.getString("data_start") %> - <%= rs.getString("data_final") %></small>
                </div>
                <div class="row-actions">
                    <form method="post" action="campaigns.jsp">
                        <input type="hidden" name="actiune" value="asociaza">
                        <input type="hidden" name="id_campanie" value="<%= rs.getInt("id_campanie") %>">
                        <select name="id_subscriptie">
                            <%
                                ResultSet subs = bean.vedeSubscriptii(idUtilizator);
                                while (subs.next()) {
                            %>
                            <option value="<%= subs.getInt("id_subscriptie") %>"><%= subs.getString("nume_pachet") %></option>
                            <% } %>
                        </select>
                        <button type="submit">Link</button>
                    </form>
                    <form method="post" action="campaigns.jsp">
                        <input type="hidden" name="actiune" value="raport">
                        <input type="hidden" name="id_campanie" value="<%= rs.getInt("id_campanie") %>">
                        <button type="submit">Report</button>
                    </form>
                    <form method="post" action="campaigns.jsp">
                        <input type="hidden" name="actiune" value="sterge">
                        <input type="hidden" name="id_campanie" value="<%= rs.getInt("id_campanie") %>">
                        <button type="submit">Delete</button>
                    </form>
                </div>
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
