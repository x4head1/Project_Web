<%@ page import="java.sql.*" %>
<%@ page import="db.JavaBean" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    Integer idUtilizator = (Integer) session.getAttribute("id_utilizator");
    String rolCurent = (String) session.getAttribute("rol");
    if (idUtilizator == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="ro">
<head>
    <meta charset="UTF-8">
    <title>Reports - Reachly</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
    <header class="topbar"><a class="brand" href="index.jsp">Reachly</a><%@ include file="meniu.jspf" %></header>
    <main class="layout">
        <section class="page-head">
            <div>
                <p class="eyebrow">Campaign performance</p>
                <h1>Reports</h1>
            </div>
        </section>
        <section class="panel">
            <table>
                <thead>
                    <tr>
                        <th>Campaign</th>
                        <th>Data</th>
                        <th>Reach</th>
                        <th>Clicks</th>
                        <th>Spent budget</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        JavaBean bean = new JavaBean();
                        try {
                            bean.connect();
                            ResultSet rs = "Specialist".equals(rolCurent) ? bean.vedeRapoarteGlobale() : bean.vedeRapoarte(idUtilizator);
                            while (rs.next()) {
                    %>
                    <tr>
                        <td><%= rs.getString("nume_campanie") %></td>
                        <td><%= rs.getString("data_raport") %></td>
                        <td><%= rs.getInt("reach") %></td>
                        <td><%= rs.getInt("clickuri") %></td>
                        <td><%= rs.getDouble("buget_consumat") %> RON</td>
                    </tr>
                    <%
                            }
                            bean.disconnect();
                        } catch (Exception e) {
                    %>
                    <tr><td colspan="5" class="error"><%= e.getMessage() %></td></tr>
                    <% } %>
                </tbody>
            </table>
        </section>
    </main>
</body>
</html>
