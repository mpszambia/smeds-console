<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.SchemeFundsDisbursement" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    Long schemeId = scheme.getSchemeId();

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    Long disbursementId = Long.valueOf(request.getParameter("disbursementId"));
    SchemeFundsDisbursement schemeFundsDisbursement = ConsoleApplicationCore.getInstance().getSchemeResource().getSchemeFundsDisbursement(disbursementId).getPayload();
    session.setAttribute(SchemeFundsDisbursement.class.getName(),schemeFundsDisbursement);
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/YYYY HH:mm");
        String issuedCredits = "";

        issuedCredits = "SELECT cc.creditId,b.firstName,t.`imei`, b.lastName,cc.active, b.nrc, cc.amount, cc.creationTime, cc.createdBy,cc.disbursed,cc.disbursalTime, l.`locationName` " +
                " FROM card_credits cc " +
                " LEFT JOIN locations l ON l.`locationId` = cc.`disbursedAt` " +
                " LEFT JOIN beneficiaries b ON b.`beneficiaryId` = cc.`beneficiaryId`  " +
                " LEFT JOIN terminals t ON t.`terminalId`= cc.`disbursalTerminal` " +
                " WHERE cc.disbursementId = " +disbursementId+" AND cc.schemeId = "+schemeId;

        String userConstraint = "";
        issuedCredits += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+issuedCredits+") as tbl ";
        // sqlCount += userConstraint;

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if (!searchValue.equals("")) {
            String fieldConstraint = " AND (b.nrc like '%" + searchValue + "%' OR b.lastName like '%"+searchValue+"%' OR b.firstName like '%"+searchValue+"%' )";
            issuedCredits += fieldConstraint;
            //sqlCount += fieldConstraint;
            sqlCount = "SELECT COUNT(*) as cnt FROM ("+issuedCredits+") as tbl ";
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
        issuedCredits += " ORDER BY creationTime DESC  ";
        //and limit statements
        statement = connection.createStatement();

        resultSet = statement.executeQuery(issuedCredits);
        long creditId = -1,contractId = -1;
        String firstName, lastName, nrc="0",amount = "0",duration="0", locationName,imei,disbursalTimeFormatted;
        String contextPath = application.getContextPath();
        Timestamp creationTime,disbursalTime;
        Boolean disbursed = null;
        Boolean active = null;
        String img = null;
        out.println("<rows>");
        int checked = 0;
        while (resultSet.next()) {
            creditId = resultSet.getLong("creditId");
            firstName = resultSet.getString("firstName");
            lastName = resultSet.getString("lastName");
            nrc = resultSet.getString("nrc");
            creationTime = resultSet.getTimestamp("creationTime");
            disbursed = resultSet.getBoolean("disbursed");
            active = resultSet.getBoolean("active");
            checked = active?1:0;
            amount = resultSet.getString("amount");
            if (disbursed) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                locationName = resultSet.getString("locationName");
                imei = resultSet.getString("imei");
                disbursalTime = resultSet.getTimestamp("disbursalTime");
                disbursalTimeFormatted = dateFormat.format(disbursalTime);

            } else {
                if(active) {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/orange.gif";
                }else{
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                }
                locationName = "-";
                imei = "-";
                disbursalTimeFormatted = "-";
            }
            out.println("<row id='" + creditId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(firstName+" "+lastName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");
            out.println("<cell>");
            out.println(amount);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(creationTime));
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(disbursalTimeFormatted);
            out.println("</cell>");
            out.println("<cell>"+checked+"</cell>");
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


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
