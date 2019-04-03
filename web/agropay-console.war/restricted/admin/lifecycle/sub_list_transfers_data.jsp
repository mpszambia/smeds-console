<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.mps.transfers.domain.business.TransferController" %>
<%@ page import="com.mps.transfers.domain.model.enums.TransferLifeCycleStates" %>
<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="com.mps.transfers.domain.model.views.TransferSearch" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    Boolean isHit = false;
    Boolean searching = false;

    try {
        hbmSession = DatabaseConnector.getSession();
        connection = hbmSession.connection();

        searching = Boolean.parseBoolean(request.getParameter("searching"));

        int ST_CREATED = TransferLifeCycleStates.ST_CREATED;
        int ST_PENDING_DISPATCH = TransferLifeCycleStates.ST_PENDING_DISPATCH;
        int ST_PENDING_RECIPIENT_RCPT_PRINT = TransferLifeCycleStates.ST_PENDING_RECIPIENT_RCPT_PRINT;
        int ST_PENDING_DISBURSAL = TransferLifeCycleStates.ST_PENDING_DISBURSAL;
        int ST_DISBURSED = TransferLifeCycleStates.ST_DISBURSED;
        int ST_REVERSED = TransferLifeCycleStates.ST_REVERSED;
        int ST_CANCELLED = TransferLifeCycleStates.ST_CANCELLED;
        int ST_RE_DIRECTED = TransferLifeCycleStates.ST_RE_DIRECTED;
        int ST_ROLLBACK = TransferLifeCycleStates.ST_ROLLBACK;
        int ST_ADJUSTED = TransferLifeCycleStates.ST_ADJUSTED;

        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String transferQuery = " SELECT td.transferId,td.transferNumber,tl.dateOut,td.collected, " +
                " l1.locationName as sendingBranch ,td.srcLocationId,td.destLocationId, " +
                " l2.locationName as pickUpBranch, td.collected, tl.stateOut " +
                " FROM transfers_details td,transfers_lifecycle tl,locations l1,locations l2 " +
                " WHERE tl.transferId = td.transferId " +
                " AND l1.locationId = td.srcLocationId " +
                " AND l2.locationId = td.destLocationId " +
                " AND td.latest = TRUE " +
                " AND tl.latest = TRUE ";
        String userConstraint = "";

        if (currentUser.isManager()) {
            userConstraint = " AND ( td.srcLocationId = " + currentUser.getLocationId() + " OR ((td.collected = true OR td.disbursementReceiptPrinted = true) AND td.destLocationId = " + currentUser.getLocationId() + ")) ";
        }

        transferQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM transfers_details td, transfers_lifecycle tl " +
                "WHERE tl.transferId = td.transferId AND tl.latest = true AND td.latest = true ";
        sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND td.transferNumber like '%" + fieldValue + "%' ";
            transferQuery += fieldConstraint;
            sqlCount += fieldConstraint;
        }

        String stateStr = "";
        stateStr = request.getParameter("state");
        stateStr = (stateStr == null || stateStr.trim().equals("*")) ? "" : stateStr.trim();

        if (!stateStr.equals("")) {
            String filterConstraint = " AND tl.stateOut = " + stateStr + " ";
            transferQuery += filterConstraint;
            sqlCount += filterConstraint;
        }
        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {

            statement = connection.createStatement();

            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }

        //add order by
        transferQuery += " ORDER BY tl.dateOut DESC  ";
        //and limit statements
        transferQuery += " LIMIT " + posStart + "," + count;

        statement = connection.createStatement();
        resultSet = statement.executeQuery(transferQuery);

        boolean collected = false;
        String transferNumber;
        long transferId;
        long srcLocationId;
        long disbursementLocationId = 0;
        int state = 0;
        String status = "";
        String sendingBranch, pickUpBranch, img;
        Timestamp creationTime;
        String contextPath = application.getContextPath();

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            isHit = true;
            transferId = resultSet.getLong("td.transferId");
            srcLocationId = resultSet.getLong("td.srcLocationId");
            disbursementLocationId = resultSet.getLong("td.destLocationId");
            creationTime = resultSet.getTimestamp("tl.dateOut");
            collected = resultSet.getBoolean("td.collected");

            transferNumber = resultSet.getString("td.transferNumber");
            sendingBranch = resultSet.getString("sendingBranch");

            pickUpBranch = resultSet.getString("pickUpBranch");
            state = resultSet.getInt("tl.stateOut");

            if (resultSet.getBoolean("collected")) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            transferNumber = (transferNumber == null) ? "" : transferNumber;

            if (currentUser.isManager()) {

                if (state == ST_CREATED) {
                    status = "Pending submission";
                } else if (state == ST_PENDING_DISPATCH) {
                    status = "Pending approval";
                } else if (state == ST_PENDING_RECIPIENT_RCPT_PRINT) {
                    status = "Dispatched";
                } else if (state == ST_PENDING_DISBURSAL || state == ST_DISBURSED || state == ST_REVERSED || state == ST_RE_DIRECTED) {
                    status = "Disbursed";
                } else if (state == ST_CANCELLED) {
                    status = "Deleted";
                } else if (state == ST_ROLLBACK) {
                    status = "Rolled back";
                }

            } else {
                if (state == ST_CREATED) {
                    status = "Pending submission";
                } else if (state == ST_PENDING_DISPATCH) {
                    status = "Pending approval";
                } else if (state == ST_PENDING_RECIPIENT_RCPT_PRINT) {
                    status = "Pending pick-up";
                } else if (state == ST_PENDING_DISBURSAL) {
                    status = "Pending disbursal";
                } else if (state == ST_DISBURSED) {
                    status = "Disbursed";
                } else if (state == ST_REVERSED) {
                    status = "Pending collection";
                } else if (state == ST_CANCELLED) {
                    status = "Deleted";
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/cross.gif";
                } else if (state == ST_RE_DIRECTED) {
                    status = "Re-Directed";
                } else if (state == ST_ROLLBACK) {
                    status = "Rolled back";
                } else if (state == ST_ADJUSTED) {
                    status = "Adjusted";
                }
            }

            //If the current user is a manager change the icon they see
            //for branch manager show incoming and outgoing transferValueses only.
            //Not interested in pending or disbursed transfers.
            if (currentUser.isManager()) {
                if (srcLocationId == currentUser.getLocationId()) {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/out.gif";
                } else {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/in.gif";
                }

            }

            out.println("<row id='" + transferId + "@" + transferNumber + "@" + status + "@" + collected + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(transferNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(creationTime));
            out.println("</cell>");
            out.println("<cell>");
            out.println(sendingBranch);
            out.println("</cell>");
            out.println("<cell>");
            out.println(pickUpBranch);
            out.println("</cell>");
            out.println("<cell>");
            out.println(status);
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

    if (searching) {
        try {

            TransferSearch transferSearch = new TransferSearch();
            transferSearch.setHit(isHit);

            String fieldValue = request.getParameter("searchField");

            transferSearch.setSearchString(fieldValue);
            transferSearch.setSearchTime(new Timestamp(System.currentTimeMillis()));
            transferSearch.setUserId(currentUser.getUserId());

            TransferController.getInstance().createTransferSearch(transferSearch);
        } catch (Exception ex) {
            ex.printStackTrace();
        }

    }

%>
