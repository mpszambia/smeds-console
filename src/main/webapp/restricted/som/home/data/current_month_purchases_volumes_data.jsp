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

    Long productOwner = Long.valueOf(request.getParameter("productOwner"));

    Connection connection = null;
    PreparedStatement statement = null;
    ResultSet rs = null;
    try {
        // connect to database
        connection = DatabaseConnector.getConnection();
        statement = null;
        rs = null;

        String sql = "select sum(pr.qtyReceived) as totalVolume,DAYOFMONTH(creationTime) AS purchaseDate " +
                " from produce_receipts pr " +
                " where MONTH(NOW()) = MONTH(creationTime) " +
                " group by purchaseDate ORDER BY purchaseDate";

        sql = "SELECT DISTINCT(rti.productId) AS product, SUM(rti.quantity) AS totalVolume,DAYOFMONTH(creationTime) AS purchaseDate  " +
                " FROM retail_transaction_items rti " +
                " WHERE rti.productId IN (SELECT inp.inputId FROM inputs inp WHERE inp.productOwner = ?) " +
                " AND  MONTH(NOW()) = MONTH(creationTime) " +
                " GROUP BY purchaseDate,product";
        // Execute the query
        statement = connection.prepareStatement(sql);
        statement.setLong(1, productOwner);
        rs = statement.executeQuery();
        String paymentDate;
        long totalVolume = 0;
        // output data in XML format
        out.println("<data>");
        int i = 1;
        while (rs.next()) {
            totalVolume = rs.getLong("totalVolume");
            paymentDate = rs.getString("purchaseDate");
            out.println("<item id='" + i + "'>");
            out.println("<totalVolume>");
            out.println(totalVolume); //show thousands of kwacha
            out.println("</totalVolume>");
            out.println("<purchaseDate>");
            out.println(paymentDate);
            out.println("</purchaseDate>");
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