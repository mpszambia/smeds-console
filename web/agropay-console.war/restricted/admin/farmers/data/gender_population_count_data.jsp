<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%

    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    String provinceId = request.getParameter("provinceId");
    Connection connection = null;
    PreparedStatement statement = null;
    ResultSet rs = null;
    try {
        // connect to database
        connection = DatabaseConnector.getConnection();
        statement = null;
        rs = null;


        String nationalCommodityPurchasesSql =
                "SELECT b.gender AS gender,COUNT(beneficiaryId) AS totalFarmersRegistered, d.districtId ,d.districtName AS district\n" +
                        " FROM beneficiaries b, locations l, provinces p, towns t, districts d  \n" +
                        " WHERE b.registrationLocationId = l.locationId \n" +
                        " AND d.provinceId = p.provinceId \n" +
                        " AND l.townId = t.townId \n" +
                        " AND t.districtId = 3\n" +
                        " GROUP BY b.gender   ";
        // Execute the query
        statement = connection.prepareStatement(nationalCommodityPurchasesSql);
        rs = statement.executeQuery();
        String gender;
        long volume = 0;
        // output data in XML format
        out.println("<data>");

        while (rs.next()) {
            volume = rs.getLong("totalFarmersRegistered");
            gender = rs.getString("gender");
            String districtId = rs.getString("districtId");
            out.println("<item id='" + districtId + "@" + gender + "'>");
            out.println("<volume>");
            out.println(volume);
            out.println("</volume>");
            out.println("<gender>");
            out.println(gender);
            out.println("</gender>");
            out.println("</item>");

        }
        out.write("</data>");
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {
        try {
            if (rs != null)
                rs.close();
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();

        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }
%>