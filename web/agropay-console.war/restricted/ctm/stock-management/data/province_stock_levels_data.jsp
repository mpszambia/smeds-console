<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%
    String provinceId;
    provinceId = request.getParameter("provinceId");
    provinceId = (provinceId != null) ? provinceId.trim() : "";
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    PreparedStatement statement = null;
    ResultSet rs = null;
    try {
        // connect to database
        connection = DatabaseConnector.getConnection();
        statement = null;
        rs = null;

        String provinceStockLevelsSQL =
                "SELECT l.locationName AS location, l.locationCode AS locationCode, SUM(cp.`qtyReceived`) AS totalVolume,  l.locationId AS locationId, p.provinceName AS province  " +
                        " FROM commodity_purchases cp, locations l, towns t, provinces p, districts d " +
                        " WHERE cp.`deliveredTo` = l.locationId " +
                        " AND d.provinceId = p.provinceId " +
                        " AND l.townId = t.townId " +
                        " AND t.districtId = d.districtId " +
                        " AND d.provinceId = " +provinceId+
                        " AND cp.`commodityId` = 24 " +
                        " AND cp.qtyReceived > 0 " +
                        " GROUP BY locationName";

        // Execute the query

        statement = connection.prepareStatement(provinceStockLevelsSQL);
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