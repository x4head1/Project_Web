<%@ page import="db.JavaBean" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String mesaj = "";
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String parola = request.getParameter("parola");
        String confirmare = request.getParameter("confirmare");
        if (!parola.equals(confirmare)) {
            mesaj = "Password confirmation does not match.";
        } else {
            JavaBean bean = new JavaBean();
            try {
                bean.connect();
                bean.adaugaUtilizator(request.getParameter("nume"), request.getParameter("prenume"),
                        request.getParameter("email"), request.getParameter("telefon"), parola,
                        request.getParameter("rol"));
                bean.disconnect();
                mesaj = "Account created and confirmed for the prototype.";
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
    <title>Register - Reachly</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
    <header class="topbar">
        <a class="brand" href="index.jsp">Reachly</a>
        <%@ include file="meniu.jspf" %>
        <a class="link-button" href="index.jsp">Home</a>
    </header>
    <main class="layout form-layout">
        <section class="panel">
            <h1>Register</h1>
            <% if (!mesaj.equals("")) { %><p class="message"><%= mesaj %></p><% } %>
            <form method="post" action="register.jsp">
                <div class="form-grid">
                    <label>Last name<input name="nume" type="text"></label>
                    <label>First name<input name="prenume" type="text"></label>
                    <label>Email<input name="email" type="text"></label>
                    <label>Telefon<input name="telefon" type="text"></label>
                    <label>Rol
                        <select name="rol">
                            <option value="Antreprenor">Antreprenor</option>
                            <option value="Specialist">Specialist</option>
                        </select>
                    </label>
                    <label>Password<input name="parola" type="password"></label>
                    <label>Confirm password<input name="confirmare" type="password"></label>
                </div>
                <button type="submit">Create account</button>
            </form>
        </section>
    </main>
</body>
</html>
