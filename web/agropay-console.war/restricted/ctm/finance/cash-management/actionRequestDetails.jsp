<%@ page import="com.mps.transfers.domain.model.enums.CashManagementRequestType" %>
<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ taglib prefix="util" uri="mps-util" %>


<util:noCache/>

<%
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    try {
        connection = DatabaseConnector.getConnection();

        Long requestId = new Long(request.getParameter("requestId"));

        String query = "SELECT ur.firstName,ur.lastName,uc.firstName,uc.lastName,r.amountRequested, r.requestType FROM cash_management_requests r " +
                " JOIN users ur ON r.requestedBy = ur.userId " +
                " JOIN users uc ON r.cashBoxId = uc.userId " +
                "WHERE r.requestId = " + requestId + " AND ur.latest = true AND ur.active = true ";

        String output = "";

        statement = connection.createStatement();
        resultSet = statement.executeQuery(query);

        while (resultSet.next()) {
            CashManagementRequestType type = CashManagementRequestType.fromValue(resultSet.getString("r.requestType"));
            output = resultSet.getString("ur.firstName") + " " + resultSet.getString("ur.lastName") +
                    "|" + resultSet.getString("uc.firstName") + " " + resultSet.getString("uc.lastName") +
                    "|" + resultSet.getDouble("r.amountRequested") +
                    "|" + type.toString();
        }

        out.print(output);
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {
        try {
            if (resultSet != null)
                resultSet.close();
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }

%>