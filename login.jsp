<%@ page import="java.sql.*" %>
<%@ page import="db.JavaBean" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String mesaj = "";
    String rolSelectat = request.getParameter("rol") == null ? "Antreprenor" : request.getParameter("rol");

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        JavaBean bean = new JavaBean();
        try {
            bean.connect();
            ResultSet rs = bean.autentifica(request.getParameter("email"), request.getParameter("parola"));
            if (rs.next() && rolSelectat.equals(rs.getString("rol"))) {
                String rolGasit = rs.getString("rol");
                session.setAttribute("id_utilizator", rs.getInt("id_utilizator"));
                session.setAttribute("nume_utilizator", rs.getString("prenume") + " " + rs.getString("nume"));
                session.setAttribute("rol", rolGasit);
                bean.disconnect();

                if ("Specialist".equals(rolGasit)) {
                    response.sendRedirect("specialist-dashboard.jsp");
                } else {
                    response.sendRedirect("client-dashboard.jsp");
                }
                return;
            } else {
                mesaj = "Incorrect data or selected role does not match the account.";
            }
            bean.disconnect();
        } catch (Exception e) {
            mesaj = e.getMessage();
        }
    }
%>
<!DOCTYPE html>
<html lang="ro">
<head>
    <meta charset="UTF-8">
    <title>Login - Reachly</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
    <header class="topbar">
        <a class="brand" href="index.jsp">Reachly</a>
        <%@ include file="meniu.jspf" %>
        <a class="link-button" href="index.jsp">Home</a>
    </header>
    <main class="layout login-layout">
        <section class="panel">
            <p class="eyebrow">Choose interface</p>
            <h1>Reachly login</h1>
            <% if (!mesaj.equals("")) { %><p class="message"><%= mesaj %></p><% } %>
            <div class="role-demo">
                <article>
                    <h2>Company client</h2>
                    <p>Manage campaigns, subscriptions, reports and invoices.</p>
                    <code>andrei@firma.ro / 12345</code>
                    <form method="post" action="login.jsp">
                        <input type="hidden" name="rol" value="Antreprenor">
                        <input type="hidden" name="email" value="andrei@firma.ro">
                        <input type="hidden" name="parola" value="12345">
                        <button type="submit">Enter as company</button>
                    </form>
                </article>
                <article>
                    <h2>Marketing specialist</h2>
                    <p>Manage packages, validity, revenue and global performance.</p>
                    <code>elena@reachly.ro / 12345</code>
                    <form method="post" action="login.jsp">
                        <input type="hidden" name="rol" value="Specialist">
                        <input type="hidden" name="email" value="elena@reachly.ro">
                        <input type="hidden" name="parola" value="12345">
                        <button type="submit">Enter as specialist</button>
                    </form>
                </article>
            </div>
            <form method="post" action="login.jsp">
                <label>Account type
                    <select name="rol" id="rolLogin">
                        <option value="Antreprenor">Company client</option>
                        <option value="Specialist">Marketing specialist</option>
                    </select>
                </label>
                <label>Email<input name="email" type="text" value="andrei@firma.ro"></label>
                <label>Password<input name="parola" type="password" value="12345"></label>
                <button type="submit">Enter interface</button>
            </form>
            <p><a href="reset-password.jsp">Am uitat parola</a></p>
        </section>
    </main>
</body>
</html>
