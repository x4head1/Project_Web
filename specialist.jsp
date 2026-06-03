<%@ page import="java.sql.*" %>
<%@ page import="db.JavaBean" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    Integer idUtilizator = (Integer) session.getAttribute("id_utilizator");
    String rolCurent = (String) session.getAttribute("rol");
    if (idUtilizator == null || !"Specialist".equals(rolCurent)) {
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
                double pret = Double.parseDouble(request.getParameter("pret_lunar"));
                int valabilitate = Integer.parseInt(request.getParameter("valabilitate_luni"));
                int campanii = Integer.parseInt(request.getParameter("campanii_maxime"));
                int reach = Integer.parseInt(request.getParameter("reach_estimat"));
                int platforme = Integer.parseInt(request.getParameter("platforme_suportate"));
                if (pret <= 0 || valabilitate <= 0 || campanii <= 0 || reach <= 0 || platforme <= 0) {
                    mesaj = "Package values must be greater than 0.";
                } else {
                    beanPost.adaugaPachet(request.getParameter("nume_pachet"), request.getParameter("descriere"),
                            pret, valabilitate, campanii, reach, platforme);
                    mesaj = "Package has been published.";
                }
            } else if ("arhiveaza".equals(actiune)) {
                beanPost.arhiveazaPachet(Integer.parseInt(request.getParameter("id_pachet")));
                mesaj = "Package has been archived.";
            } else if ("restore".equals(actiune) || "delete".equals(actiune)) {
                String statusNou = "restore".equals(actiune) ? "Published" : "Deleted";
                Class.forName("com.mysql.cj.jdbc.Driver");
                try (Connection con = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/reachly?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC",
                        "root", "12345");
                     PreparedStatement ps = con.prepareStatement("UPDATE pachete SET status = ? WHERE id_pachet = ?;")) {
                    ps.setString(1, statusNou);
                    ps.setInt(2, Integer.parseInt(request.getParameter("id_pachet")));
                    int updated = ps.executeUpdate();
                    if (updated > 0 && "restore".equals(actiune)) {
                        mesaj = "Package has been restored.";
                    } else if (updated > 0) {
                        mesaj = "Package has been deleted.";
                    } else {
                        mesaj = "Package could not be updated.";
                    }
                }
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
    <title>Specialist - Reachly</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
    <header class="topbar"><a class="brand" href="index.jsp">Reachly</a><%@ include file="meniu.jspf" %></header>
    <main class="layout two-column">
        <section class="panel">
            <h1>Create package</h1>
            <% if (!mesaj.equals("")) { %><p class="message"><%= mesaj %></p><% } %>
            <form method="post" action="specialist.jsp">
                <input type="hidden" name="actiune" value="adauga">
                <label>Package name<input name="nume_pachet" type="text"></label>
                <label>Benefits description<textarea name="descriere" rows="4"></textarea></label>
                <div class="form-grid">
                    <label>Monthly price<input name="pret_lunar" type="number" step="0.01"></label>
                    <label>Validity months<input name="valabilitate_luni" type="number" value="1"></label>
                    <label>Maximum campaigns<input name="campanii_maxime" type="number"></label>
                    <label>Reach estimat<input name="reach_estimat" type="number"></label>
                    <label>Supported platforms<input name="platforme_suportate" type="number"></label>
                </div>
                <button type="submit">Publish package</button>
            </form>
        </section>
        <section class="panel">
            <h1>Package administration</h1>
            <%
                JavaBean bean = new JavaBean();
                try {
                    bean.connect();
                    ResultSet rs = bean.vedePachete();
                    while (rs.next()) {
            %>
            <article class="list-card">
                <div>
                    <span class="pill <%= "Archived".equals(rs.getString("status")) ? "pill-archived" : "pill-active" %>"><%= rs.getString("status") %></span>
                    <h2><%= rs.getString("nume_pachet") %></h2>
                    <p><%= rs.getDouble("pret_lunar") %> RON · <%= rs.getInt("reach_estimat") %> reach · <%= rs.getInt("campanii_maxime") %> campaigns</p>
                </div>
                <div class="package-actions">
                    <form method="post" action="specialist.jsp">
                        <input type="hidden" name="actiune" value="arhiveaza">
                        <input type="hidden" name="id_pachet" value="<%= rs.getInt("id_pachet") %>">
                        <button class="warning-button" type="submit">Archive</button>
                    </form>
                    <form method="post" action="specialist.jsp">
                        <input type="hidden" name="actiune" value="restore">
                        <input type="hidden" name="id_pachet" value="<%= rs.getInt("id_pachet") %>">
                        <button class="success-button" type="submit">Restore</button>
                    </form>
                    <form method="post" action="specialist.jsp">
                        <input type="hidden" name="actiune" value="delete">
                        <input type="hidden" name="id_pachet" value="<%= rs.getInt("id_pachet") %>">
                        <button class="danger-button" type="submit">Delete</button>
                    </form>
                </div>
            </article>
            <%
                    }
                    double total = bean.venitTotal();
                    int utilizatori = bean.numara("utilizatori");
                    bean.disconnect();
            %>
            <div class="stats compact">
                <article><span>Users</span><strong><%= utilizatori %></strong></article>
                <article><span>Revenue</span><strong><%= total %> RON</strong></article>
            </div>
            <% } catch (Exception e) { %>
            <p class="message"><%= e.getMessage() %></p>
            <% } %>
        </section>
    </main>
</body>
</html>
