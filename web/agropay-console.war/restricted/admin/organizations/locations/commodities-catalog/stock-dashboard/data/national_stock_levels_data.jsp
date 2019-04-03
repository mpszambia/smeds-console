<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%

    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Long commodityId = Long.valueOf(request.getParameter("commodityId"));
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Long traderId = currentUser.getOrganizationId();
    Connection connection = null;
    PreparedStatement statement = null;
    ResultSet rs = null;
    try {
        // connect to database
        connection = DatabaseConnector.getConnection();
        statement = null;
        rs = null;

        String sql =
                "select p.provinceName as province, sum(sl.qty) as totalVolume, p.provinceId as provinceId " +
                        " from stock_levels sl, locations l, provinces p, towns t, districts d " +
                        " where sl.locationId = l.locationId and d.provinceId = p.provinceId " +
                        " and l.townId = t.townId " +
                        " and t.districtId = d.districtId " +
                        " and sl.productId =  " + commodityId +
                        " and l.parentOrganizationId =  " + traderId +
                        " and sl.productType =  '" + ProductType.COMMODITY.getType() + "'" +
                        " group by p.provinceName";
        // Execute the query
        statement = connection.prepareStatement(sql);
        rs = statement.executeQuery();
        String province;
        long volume = 0;
        // output data in XML format
        out.println("<data>");

        while (rs.next()) {
            volume = rs.getLong("totalVolume");
            province = rs.getString("province");
            String provinceId = rs.getString("provinceId");
            out.println("<item id='" + provinceId + "@" + province + "'>");
            out.println("<volume>");
            out.println(volume); //show millions of kwacha
            out.println("</volume>");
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