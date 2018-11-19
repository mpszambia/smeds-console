<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DepositStatus" %>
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
    PreparedStatement reasonStatement = null;
    ResultSet resultSet = null;
    ResultSet reasonResultSet = null;
    Long schemeId = scheme.getSchemeId();

    // define variables from incoming columnValuesArray
    String atdNumber = request.getParameter("atdNumber");
    String param = request.getParameter("accepted");
    DepositStatus depositStatus = null;
    if(param!=null) {
        Boolean accepted = Boolean.valueOf(param);
        if (accepted) {
            depositStatus = DepositStatus.DEPOSIT_ACKNOWLEDGEMENT_SUCCESS;
        } else {
            depositStatus = DepositStatus.DEPOSIT_ACKNOWLEDGEMENT_FAILURE;
        }
    }else{
        depositStatus = DepositStatus.DEPOSIT_CONFIRMED;
    }
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy HH:mm");
        String contributionsQuery = "";
        int checked = 0;
        checked = 1;
        contributionsQuery = "SELECT slc.*,l.`locationName`,b.`firstName`, b.`lastName`,b.`NRC`,CONCAT(u.firstName,' ',u.lastName) as usernames " +
                " FROM scheme_loan_contributions slc " +
                " LEFT JOIN beneficiaries b ON slc.`beneficiaryId` = b.`beneficiaryId` " +
                " LEFT JOIN terminals t ON slc.`terminalIMEI` = t.`imei` " +
                " LEFT JOIN locations l ON slc.`locationId` = l.`locationId` " +
                " LEFT JOIN users u ON slc.createdBy = u.userId " +
                " WHERE slc.depositReference = '"+atdNumber+"'"+
                " AND  slc.`schemeId` = "+schemeId+
                " AND  slc.depositStatus = '"+depositStatus.getStatus()+"'";

        String reasonQuery = "Select message,farmerId from scheme_loan_contributions_errors slce where beneficiaryId = ? ";



        String fieldValue = request.getParameter("searchValue");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND ( slc.depositReference like '%"+fieldValue+"%' OR b.NRC like '%" + fieldValue + "%' OR b.firstName like '%"+fieldValue+"%' OR b.lastName like '%"+fieldValue+"%' )";
            contributionsQuery += fieldConstraint;
        }

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+contributionsQuery+") as tbl ";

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
        contributionsQuery += " ORDER BY creationTime DESC  ";
        //and limit statements
        statement = connection.createStatement();
        reasonStatement = connection.prepareStatement(reasonQuery);

        resultSet = statement.executeQuery(contributionsQuery);
        long contributionId,farmers,beneficiaryId;
        String names, message,usernames, nrc, depositReference, imei,town, creationTime,locationName,lastName,firstName,amount;
        String contextPath = application.getContextPath();
        boolean remitted = false;
        int approved = 0;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            message = "";
            contributionId = resultSet.getLong("contributionId");
            beneficiaryId = resultSet.getLong("beneficiaryId");
            //farmers = resultSet.getLong("farmers");
            depositReference = resultSet.getString("depositReference");
            if(depositReference==null || depositReference.length()<1 ){
                depositReference = "-";
            }
            depositStatus = DepositStatus.resolve(resultSet.getString("depositStatus"));
            locationName = resultSet.getString("locationName");
            firstName = resultSet.getString("firstName");
            lastName = resultSet.getString("lastName");
            amount = resultSet.getString("amount");
            usernames = resultSet.getString("usernames");
            remitted = resultSet.getBoolean("remitted");
            nrc = resultSet.getString("NRC");
            imei = resultSet.getString("terminalIMEI");
            creationTime =dateFormat.format(resultSet.getTimestamp("creationTime"));
            //townName = resultSet.getString("townName");
            names = firstName+" "+lastName;
            if (remitted) {
                if(depositStatus == DepositStatus.DEPOSIT_ACKNOWLEDGEMENT_SUCCESS) {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                }else if(depositStatus == DepositStatus.DEPOSIT_CONFIRMED){
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/orange.gif";
                }else{
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                }
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/orange.gif";
            }

            if(depositStatus==DepositStatus.DEPOSIT_ACKNOWLEDGEMENT_FAILURE){
                reasonStatement.setLong(1,beneficiaryId);
                reasonResultSet = reasonStatement.executeQuery();
                while(reasonResultSet.next()){
                    message = reasonResultSet.getString("message");
                }
            }

            out.println("<row id='" + contributionId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(depositReference);
            out.println("</cell>");
            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");
            out.println("<cell>");
            out.println(names);
            out.println("</cell>");
            out.println("<cell>");
            out.println(depositStatus);
            out.println("</cell>");
            if(depositStatus!=DepositStatus.DEPOSIT_CONFIRMED) {
                out.println("<cell>0</cell>");
            }
            out.println("<cell>");
            out.println(amount);
            out.println("</cell>");
            out.println("<cell>");
            out.println(creationTime);
            out.println("</cell>");
            if(depositStatus==DepositStatus.DEPOSIT_ACKNOWLEDGEMENT_FAILURE) {
                out.println("<cell>");
                out.println(message);
                out.println("</cell>");
            }
            out.println("</row>");
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null)
                resultSet.close();
            if(reasonResultSet!=null){
                reasonResultSet.close();
            }
            if (statement != null)
                statement.close();
            if(reasonStatement!=null){
                reasonStatement.close();
            }
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
