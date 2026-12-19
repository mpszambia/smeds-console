<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionClass" %>
<%@ page import="org.hibernate.Session" %>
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
    Session hbSession = null;
    try {
        // connect to database
        connection = DatabaseConnector.getConnection();
        statement = null;
        rs = null;

        String sql =
                "SELECT  gt.globalTransactionClass AS transactionClass,gt.globalTransactionType AS transactionType, SUM(gt.globalTransactionId) AS totalVolume " +
                        " FROM global_transactions gt " +
                        " GROUP BY transactionClass ";
        // Execute the query
        statement = connection.prepareStatement(sql);
        rs = statement.executeQuery();
        String transactionClass;
        long volume = 0;
        // output data in XML format
        out.println("<data>");

        while (rs.next()) {
            volume = rs.getLong("totalVolume");
            transactionClass = GlobalTransactionClass.resolve(rs.getString("transactionClass")).getReadableValue();
            String transactionType = rs.getString("transactionType");
            out.println("<item id='" + transactionType + "@" + transactionClass + "'>");
            out.println("<volume>");
            out.println(volume); //show millions of kwacha
            out.println("</volume>");
            out.println("<class>");
            out.println(transactionClass);
            out.println("</class>");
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