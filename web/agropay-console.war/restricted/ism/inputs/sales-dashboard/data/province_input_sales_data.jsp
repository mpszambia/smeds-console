<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%
    Long provinceId, productId;
    provinceId = Long.valueOf(request.getParameter("provinceId"));
    productId = Long.valueOf(request.getParameter("productId"));
    System.out.println("provinceId = " + provinceId);
    System.out.println("productId = " + productId);
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    PreparedStatement statement = null;
    ResultSet rs = null;
    Session hbSession = null;
    try {
        // connect to database
        connection = DatabaseConnector.getConnection();
        statement = null;
        rs = null;

        String sql =
                "select l.locationName as location, l.locationCode as locationCode, SUM(sl.quantity) as totalVolume, " +
                        " l.locationId as locationId, p.provinceName as province " +
                        " from retail_transaction_items sl, locations l, towns t, provinces p, districts d " +
                        " where sl.locationId = l.locationId " +
                        " and d.provinceId = p.provinceId " +
                        " and l.townId = t.townId and t.districtId = d.districtId " +
                        " and d.provinceId = " + provinceId +
                        " and sl.productId = " + productId +
                        " GROUP BY locationCode";

        // Execute the query
        System.out.println("sql = " + sql);
        statement = connection.prepareStatement(sql);
        rs = statement.executeQuery();
        String location;
        long volume = 0;
        // output data in XML format
        out.println("<data>");
        String locationId = null;
        String locationCode = null;
        while (rs.next()) {
            volume = rs.getLong("totalVolume");
            location = rs.getString("location");
            locationId = rs.getString("locationId");
            locationCode = rs.getString("locationCode");

            String province = rs.getString("province");

            out.println("<item id='" + locationId + "@" + location + "'>");
            out.println("<volume>");
            out.println(volume);
            out.println("</volume>");
            out.println("<location>");
            out.println(location);
            out.println("</location>");
            out.println("<locationCode>");
            out.println(locationCode);
            out.println("</locationCode>");
            out.println("<province>");
            out.println(province);
            out.println("</province>");
            out.println("</item>");

        }
        out.write("</data>");
    } catch (Exception ex) {

    } finally {
        try {
            if (rs != null)
                rs.close();
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();
            if (hbSession != null)
                hbSession.close();
        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }
%>