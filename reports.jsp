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

    String mesaj = "";
    if ("POST".equalsIgnoreCase(request.getMethod()) && "sterge_rapoarte".equals(request.getParameter("actiune"))
            && "Antreprenor".equals(rolCurent)) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/reachly?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC",
                    "root", "12345");
                 PreparedStatement ps = con.prepareStatement(
                    "DELETE r FROM rapoarte r INNER JOIN campanii c ON r.id_campanie = c.id_campanie WHERE c.id_utilizator = ?;")) {
                ps.setInt(1, idUtilizator);
                int deleted = ps.executeUpdate();
                mesaj = deleted + " reports have been deleted.";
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
            <% if ("Antreprenor".equals(rolCurent)) { %>
                <form method="post" action="reports.jsp">
                    <input type="hidden" name="actiune" value="sterge_rapoarte">
                    <button class="danger-button" type="submit">Clear reports</button>
                </form>
            <% } %>
        </section>
        <section class="panel">
            <% if (!mesaj.equals("")) { %><p class="message"><%= mesaj %></p><% } %>
            <table>
                <thead>
                    <tr>
                        <th>Campaign</th>
                        <th>Data</th>
                        <th>Reach</th>
                        <th>Clicks</th>
                        <th>Spent budget</th>
                        <% if ("Specialist".equals(rolCurent)) { %><th>Post</th><% } %>
                    </tr>
                </thead>
                <tbody>
                    <%
                        Connection conReports = null;
                        PreparedStatement psReports = null;
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            conReports = DriverManager.getConnection(
                                    "jdbc:mysql://localhost:3306/reachly?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC",
                                    "root", "12345");
                            String sqlReports = "Specialist".equals(rolCurent)
                                    ? "SELECT r.*, c.nume_campanie, c.url_postare FROM rapoarte r INNER JOIN campanii c ON r.id_campanie = c.id_campanie ORDER BY r.data_raport DESC;"
                                    : "SELECT r.*, c.nume_campanie, c.url_postare FROM rapoarte r INNER JOIN campanii c ON r.id_campanie = c.id_campanie WHERE c.id_utilizator = ? ORDER BY r.data_raport DESC;";
                            psReports = conReports.prepareStatement(sqlReports);
                            if (!"Specialist".equals(rolCurent)) {
                                psReports.setInt(1, idUtilizator);
                            }
                            ResultSet rs = psReports.executeQuery();
                            while (rs.next()) {
                                String postUrl = rs.getString("url_postare");
                    %>
                    <tr>
                        <td><%= rs.getString("nume_campanie") %></td>
                        <td><%= rs.getString("data_raport") %></td>
                        <td><%= rs.getInt("reach") %></td>
                        <td><%= rs.getInt("clickuri") %></td>
                        <td><%= rs.getDouble("buget_consumat") %> RON</td>
                        <% if ("Specialist".equals(rolCurent)) { %>
                            <td>
                                <% if (postUrl != null && !postUrl.trim().equals("")) { %>
                                    <a class="link-button small-link" href="<%= postUrl %>" target="_blank" rel="noopener noreferrer">Open post</a>
                                <% } else { %>
                                    -
                                <% } %>
                            </td>
                        <% } %>
                    </tr>
                    <%
                            }
                            if (psReports != null) { psReports.close(); }
                            if (conReports != null) { conReports.close(); }
                        } catch (Exception e) {
                    %>
                    <tr><td colspan="<%= "Specialist".equals(rolCurent) ? 6 : 5 %>" class="error"><%= e.getMessage() %></td></tr>
                    <% } %>
                </tbody>
            </table>
        </section>
    </main>
</body>
</html>
