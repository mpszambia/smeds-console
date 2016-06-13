<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.mps.transfers.domain.model.enums.TransferLifeCycleStates" %>
<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%

    // set content type and xml tag
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    int ST_CREATED = TransferLifeCycleStates.ST_CREATED;
    int ST_PENDING_DISPATCH = TransferLifeCycleStates.ST_PENDING_DISPATCH;
    int ST_PENDING_RECIPIENT_RCPT_PRINT = TransferLifeCycleStates.ST_PENDING_RECIPIENT_RCPT_PRINT;
    int ST_PENDING_DISBURSAL = TransferLifeCycleStates.ST_PENDING_DISBURSAL;
    int ST_DISBURSED = TransferLifeCycleStates.ST_DISBURSED;
    int ST_REVERSED = TransferLifeCycleStates.ST_REVERSED;
    int ST_CANCELLED = TransferLifeCycleStates.ST_CANCELLED;
    int ST_RE_DIRECTED = TransferLifeCycleStates.ST_RE_DIRECTED;
    int ST_EXPIRED = TransferLifeCycleStates.ST_EXPIRED;
    int ST_CANCELLATION = TransferLifeCycleStates.ST_ROLLBACK;
    int ST_ADJUSTED = TransferLifeCycleStates.ST_ADJUSTED;

    String transferNumber;
    String transferQuery = "SELECT tl.lifecycleId,td.transferNumber,td.transferId,tl.stateOut,tl.latest,u.firstName,u.lastName,tl.dateOut " +
            "FROM transfers_details td,transfers_lifecycle tl, users u " +
            "WHERE td.transferId = tl.transferId " +
            "AND tl.userId = u.userId " +
            "AND u.latest = true " +
            "AND td.latest = true ";
    String orderBy = "ORDER BY tl.dateOut ";
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy, hh:mm:ss a");

    transferNumber = request.getParameter("transferNumber");


    if (transferNumber != null && !transferNumber.trim().equals("")) {
        transferQuery += " AND td.transferNumber = '" + transferNumber + "' ";
    }

    transferQuery = transferQuery + orderBy;

    try {

        // if this is the first query - get total number of records in the query result
        hbmSession = DatabaseConnector.getSession();
        connection = hbmSession.connection();
        statement = connection.createStatement();
        resultSet = statement.executeQuery(transferQuery);


        String output;
        long transferId;
        long lifecycleId;
        String firstName;
        String lastName;
        Object creationTime;
        int state;
        String action = "";
        Boolean actionPerformed;

        out.println("<rows>");

        while (resultSet.next()) {

            transferId = resultSet.getLong("td.transferId");
            transferNumber = resultSet.getString("td.transferNumber");
            lifecycleId = resultSet.getLong("tl.lifecycleId");
            firstName = resultSet.getString("u.firstName");
            lastName = resultSet.getString("u.lastName");
            state = Integer.parseInt(resultSet.getString("tl.stateOut"));
            actionPerformed = resultSet.getBoolean("tl.latest");
            creationTime = resultSet.getObject("tl.dateOut");

            firstName = (firstName == null) ? "" : firstName;
            lastName = (lastName == null) ? "" : lastName;
            creationTime = (creationTime == null) ? "" : creationTime;

            if (state == ST_CREATED)
                action = "Transfer created";
            else if (state == ST_PENDING_DISPATCH) {

                action = "Pending approval";

                if (!actionPerformed)
                    action = "Submitted for approval";
            } else if (state == ST_PENDING_RECIPIENT_RCPT_PRINT) {
                action = "Pending receipt print";

                if (!actionPerformed)
                    action = "Approved for disbursal";
            } else if (state == ST_PENDING_DISBURSAL) {
                action = "Pending disbursal";

                if (!actionPerformed)
                    action = "Recipient receipt printed";
            } else if (state == ST_REVERSED) {
                action = "Reversed";
            } else if (state == ST_CANCELLED) {
                action = "Cancelled";
            } else if (state == ST_RE_DIRECTED) {
                action = "Re-Directed";
            } else if (state == ST_EXPIRED) {
                action = "Expired";
            } else if (state == ST_CANCELLATION) {
                action = "Transfer Cancellation";
            } else if (state == ST_DISBURSED) {
                action = "Disbursed";
            } else if (state == ST_ADJUSTED) {
                action = "Adjusted";
            }

            output = "<![CDATA[<b>" + action + "</b>" +
                    "<br/> &nbsp; > By: " + firstName + " " + lastName +
                    "<br/> &nbsp; > Time: " + dateFormat.format(creationTime) + "]]>";

            out.println("<row id='" + transferId + "*" + state + "*" + transferNumber + "*" + lifecycleId + "'>");

            out.println("<cell>");
            out.println(output);
            out.println("</cell>");

            out.println("</row>");
        }
        out.write("</rows>");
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
            if (hbmSession != null)
                hbmSession.close();

        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }


%>
