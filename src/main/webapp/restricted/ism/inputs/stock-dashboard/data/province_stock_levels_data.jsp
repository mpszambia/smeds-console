<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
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


    Long productId = Long.valueOf(request.getParameter("productId"));

    Connection connection = null;
    PreparedStatement statement = null;
    ResultSet rs = null;
    try {
        // connect to database
        connection = DatabaseConnector.getConnection();
        statement = null;
        rs = null;

        String sql =
                "select l.locationName as location, l.locationCode as locationCode, sl.qty as totalVolume, " +
                        " l.locationId as locationId, p.provinceName as province " +
                        " from stock_levels sl, locations l, towns t, provinces p, districts d " +
                        " where sl.locationId = l.locationId and d.provinceId = p.provinceId " +
                        " and l.townId = t.townId and t.districtId = d.districtId " +
                        " and d.provinceId = " + provinceId +
                        " and sl.productId = " + productId +
                        " and sl.productType = '" + ProductType.INPUT.getType() + "'";

        // Execute the query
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
        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }
%>