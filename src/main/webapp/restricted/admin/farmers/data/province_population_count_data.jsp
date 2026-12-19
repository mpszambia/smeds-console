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


        String nationalCommodityPurchasesSql =
                "SELECT COUNT(beneficiaryId) AS totalFarmersRegistered,p.provinceId AS provinceId ,p.provinceName AS province\n" +
                        "                FROM beneficiaries b,towns t,districts d,provinces p\n" +
                        "                WHERE  b.town = t.townId\n" +
                        "                AND t.districtId = d.districtId\n" +
                        "                AND d.provinceId = p.provinceId\n" +
                        "                GROUP BY p.provinceId";
        // Execute the query
        statement = connection.prepareStatement(nationalCommodityPurchasesSql);
        rs = statement.executeQuery();
        String province;
        long volume = 0;
        // output data in XML format
        out.println("<data>");

        while (rs.next()) {
            volume = rs.getLong("totalFarmersRegistered");
            province = rs.getString("province");
            String provinceId = rs.getString("provinceId");
            out.println("<item id='" + provinceId + "@" + province + "'>");
            out.println("<volume>");
            out.println(volume);
            out.println("</volume>");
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