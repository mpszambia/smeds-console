<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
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
    ResultSet resultSet = null;
    String output = "-4|Unknown error.";
    Long satelliteId = Long.valueOf(request.getParameter("satelliteId"));
    connection = DatabaseConnector.getConnection();

    String serviceLinkQuery = "SELECT b.organizationName, bb.locationName, bb.locationId " +
            " FROM business_links sl, locations bb, organizations b " +
            " WHERE sl.recipientId = ? " +
            " AND bb.locationId  = sl.providerId " +
            " AND b.organizationId  = bb.parentOrganizationId " +
            " AND sl.ServicesType = ?;";
    PreparedStatement serviceLinkPreparedStatement = null;
    try {
        serviceLinkPreparedStatement = connection.prepareStatement(serviceLinkQuery);
        /*get the service link details*/
        serviceLinkPreparedStatement.setLong(1, satelliteId);
        serviceLinkPreparedStatement.setString(2, ServicesType.FINANCIAL.getType());
        resultSet = serviceLinkPreparedStatement.executeQuery();
        String bankName = "";
        String branchName = "";
        String entry = null;
        String balance = "";
        String banks = "";
        long branchId = 0;
        output = "0|";
        while (resultSet.next()) {
            bankName = resultSet.getString("organizationName");
            branchName = resultSet.getString("locationName");
            branchId = resultSet.getLong("locationId");
            balance = CurrencyFormatter.format(System.currentTimeMillis());
            entry = bankName + "@" + branchName + "@" + branchId + "@" + balance + ";";
            banks = entry + banks;
        }
        output = output + banks;
    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null) {
                resultSet.close();
            }
            if (serviceLinkPreparedStatement != null) {
                serviceLinkPreparedStatement.close();
            }
            if (connection != null)
                connection.close();

        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }
    System.out.println("output = " + output);
    out.print(output);

%>
