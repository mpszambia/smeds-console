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
        Long organizationId = Long.valueOf(request.getParameter("organizationId"));

        String sql = " SELECT inp.inputName, SUM(sl.qty) AS totalVolume, inp.inputId " +
                " FROM stock_levels sl, inputs inp,inputs_catalog ic, organizations o " +
                " WHERE sl.productId = inp.inputId " +
                " AND ic.distributorId = o.organizationId " +
                " AND o.organizationId = ? " +
                " AND sl.qty > 0 " +
                " GROUP BY inp.inputName ";
        // Execute the query
        statement = connection.prepareStatement(sql);
        System.out.println("sql = " + sql);
        statement.setLong(1, organizationId);
        rs = statement.executeQuery();
        String inputName;
        Long inputId;
        long volume = 0;
        // output data in XML format
        out.println("<data>");

        while (rs.next()) {
            volume = rs.getLong("totalVolume");
            inputName = rs.getString("inputName");
            inputId = rs.getLong("inputId");
            out.println("<item id='" + inputId + "@" + inputName + "'>");
            out.println("<volume>");
            out.println(volume); //show millions of kwacha
            out.println("</volume>");
            out.println("<input>");
            out.println(inputName);
            out.println("</input>");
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