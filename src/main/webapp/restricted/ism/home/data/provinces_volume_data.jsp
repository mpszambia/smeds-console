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

    Connection connection = null;
    PreparedStatement statement = null;
    ResultSet rs = null;
    try {
        // connect to database
        connection = DatabaseConnector.getConnection();
        statement = null;
        rs = null;

        String sql =
                "select sum(pr.qtyReceived) as totalVolume,p.provinceName as province " +
                        " from produce_receipts pr, provinces p,districts d, locations l, towns t " +
                        " where pr.deliveredTo = l.locationId " +
                        " and l.townId = t.townId " +
                        " and t.districtId = d.districtId " +
                        " and d.provinceId = p.provinceId " +
                        " group by p.provinceName";
        // Execute the query
        statement = connection.prepareStatement(sql);
        rs = statement.executeQuery();
        String province;
        long volume = 0;
        // output data in XML format
        out.println("<data>");
        int i = 1;
        while (rs.next()) {
            volume = rs.getLong("totalVolume");
            province = rs.getString("province");
            out.println("<item id='" + i + "'>");
            out.println("<volume>");
            out.println(volume); //show millions of kwacha
            out.println("</volume>");
            out.println("<province>");
            out.println(province);
            out.println("</province>");
            out.println("</item>");
            i++;
        }
        out.write("</data>");
    } catch (Exception ex) {
        ex.printStackTrace();
        // Return empty XML data on error
        out.println("<data></data>");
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