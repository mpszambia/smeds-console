<%--
  Created by IntelliJ IDEA.
  User: Mutale Chanda
  Date: 9/23/2015
  Time: 9:08 AM
  To change this template use File | Settings | File Templates.
--%>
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
        // connect to agropay database
        connection = DatabaseConnector.getConnection();

        statement = null;
        rs = null;


        String sql = "SELECT DISTINCT(rti.productId) AS product, SUM(rti.quantity) AS totalVolume,MONTH(creationTime) AS purchaseMonth  " +
                " FROM retail_transaction_items rti " +
                " WHERE rti.productId IN (SELECT inp.inputId FROM inputs inp WHERE inp.productOwner = ?) " +
                " AND  YEAR(NOW()) = YEAR(creationTime) " +
                " GROUP BY purchaseMonth,product";
        // Execute the query
        statement = connection.prepareStatement(sql);
        statement.setLong(1, productOwner);
        rs = statement.executeQuery();
        int month;
        String paymentMonth = "";
        long totalVolume = 0;
        // output data in XML format
        out.println("<data>");
        int i = 1;
        while (rs.next()) {
            totalVolume = rs.getLong("totalVolume");
            month = rs.getInt("purchaseMonth");

            switch (month) {
                case 1:
                    paymentMonth = "Jan";
                    break;
                case 2:
                    paymentMonth = "Feb";
                    break;
                case 3:
                    paymentMonth = "Mar";
                    break;
                case 4:
                    paymentMonth = "Apr";
                    break;
                case 5:
                    paymentMonth = "May";
                    break;
                case 6:
                    paymentMonth = "Jun";
                    break;
                case 7:
                    paymentMonth = "Jul";
                    break;
                case 8:
                    paymentMonth = "Aug";
                    break;
                case 9:
                    paymentMonth = "Sep";
                    break;
                case 10:
                    paymentMonth = "Oct";
                    break;
                case 11:
                    paymentMonth = "Nov";
                    break;
                case 12:
                    paymentMonth = "Dec";
                    break;

                default:
                    break;

            }
            out.println("<item id='" + i + "'>");
            out.println("<totalYearVolume>");
            out.println(totalVolume); //show thousands of kwacha
            out.println("</totalYearVolume>");
            out.println("<purchaseMonth>");
            out.println(paymentMonth);
            out.println("</purchaseMonth>");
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