<%@ page import="db.JavaBean" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String mesaj = "";
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        if (!request.getParameter("parola").equals(request.getParameter("confirmare"))) {
            mesaj = "Passwords do not match.";
        } else {
            JavaBean bean = new JavaBean();
            try {
                bean.connect();
                bean.seteazaParola(request.getParameter("email"), request.getParameter("parola"));
                bean.disconnect();
                mesaj = "Password has been updated. The reset code is treated as valid in this prototype.";
            } catch (Exception e) {
                mesaj = e.getMessage();
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="ro">
<head>
    <meta charset="UTF-8">
    <title>Password reset - Reachly</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
    <header class="topbar"><a class="brand" href="index.jsp">Reachly</a><%@ include file="meniu.jspf" %></header>
    <main class="layout form-layout">
        <section class="panel">
            <h1>Password reset</h1>
            <% if (!mesaj.equals("")) { %><p class="message"><%= mesaj %></p><% } %>
            <form method="post" action="reset-password.jsp">
                <label>Email<input name="email" type="text" value="andrei@firma.ro"></label>
                <label>Email code<input name="cod" type="text" value="123456"></label>
                <label>New password<input name="parola" type="password"></label>
                <label>Confirm new password<input name="confirmare" type="password"></label>
                <button type="submit">Update password</button>
            </form>
        </section>
    </main>
</body>
</html>
