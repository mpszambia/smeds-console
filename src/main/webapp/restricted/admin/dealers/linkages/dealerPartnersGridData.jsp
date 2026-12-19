<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    Statement statement = null;
    PreparedStatement contractPreparedStatement = null;
    PreparedStatement businessLinkPreparedStatement = null;
    PreparedStatement myLinkagePreparedStatement = null;
    ResultSet resultSet = null, countsResultSet = null, myLinkageResult = null;
    Long agroDealerId = Long.valueOf(request.getParameter("agroDealerId"));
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
        String organizationsQuery = "SELECT * from organizations o where o.organizationType <> '" + OrganizationType.AGRO_DEALER.getType() + "'";
        String userConstraint = "";
        organizationsQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT count(*) as cnt  FROM (" + organizationsQuery + ") as tbl";

        /*query for number of linkages this organization has*/
        String businessLinkQuery = "SELECT COUNT(*) as businessLinkCnt FROM contracts c " +
                " WHERE c.clientId = ? " +
                " OR c.contractorId = ? ";

        /*query for number of contracts this organization has*/
        String contractQuery = "SELECT COUNT(*) as contractCnt FROM contracts c " +
                " WHERE c.contractorId = ? " +
                " OR c.clientId = ? ";

        /*query for number of linkages that the SME retailer is providing to an organization*/
        String myLinkages = "SELECT COUNT(*) as myLinkageCnt FROM contracts c " +
                " WHERE c.contractorId = ? " +
                " AND c.clientId = ? ";


        businessLinkPreparedStatement = connection.prepareStatement(businessLinkQuery);
        contractPreparedStatement = connection.prepareStatement(contractQuery);
        myLinkagePreparedStatement = connection.prepareStatement(myLinkages);

        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }
        //add order by
        organizationsQuery += " ORDER BY organizationType,organizationName ASC  ";
        //and limit statements
        organizationsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(organizationsQuery);
        int number = Integer.parseInt(posStart) + 1;
        int businessLinkCnt = 0, contractCnt = 0, myLinkageCnt = 0;
        String organizationName, creationTime;
        long organizationId = 0;
        OrganizationType type = null;
        String contextPath = application.getContextPath();
        String img = null;
        int checked = 0;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        while (resultSet.next()) {
            organizationId = resultSet.getLong("organizationId");
            organizationName = resultSet.getString("organizationName");
            type = OrganizationType.resolve(resultSet.getString("organizationType"));
            creationTime = dateFormat.format(resultSet.getTimestamp("creationTime"));
            /*get the service link details*/
            businessLinkPreparedStatement.setLong(1, organizationId);
            businessLinkPreparedStatement.setLong(2, organizationId);
            countsResultSet = businessLinkPreparedStatement.executeQuery();
            while (countsResultSet.next()) {
                businessLinkCnt = countsResultSet.getInt("businessLinkCnt");
            }
            contractPreparedStatement.setLong(1, organizationId);
            contractPreparedStatement.setLong(2, organizationId);
            countsResultSet = contractPreparedStatement.executeQuery();
            while (countsResultSet.next()) {
                contractCnt = countsResultSet.getInt("contractCnt");
            }

            myLinkagePreparedStatement.setLong(1, agroDealerId);
            myLinkagePreparedStatement.setLong(2, organizationId);
            myLinkageResult = myLinkagePreparedStatement.executeQuery();
            while (myLinkageResult.next()) {
                myLinkageCnt = myLinkageResult.getInt("myLinkageCnt");
            }

            if (myLinkageCnt > 0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                checked = 1;
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                checked = 0;
            }

            out.println("<row id='" + organizationId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringCaseTag.title(organizationName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(type.getName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(businessLinkCnt);
            out.println("</cell>");
            out.println("<cell>");
            out.println(contractCnt);
            out.println("</cell>");
            out.println("<cell>");
            out.println(creationTime);
            out.println("</cell>");
            out.println("<cell>" + checked + "</cell>");
            out.println("</row>");
            number++;
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null) {
                resultSet.close();
            }
            if (countsResultSet != null) {
                countsResultSet.close();
            }
            if (statement != null)
                statement.close();
            if (contractPreparedStatement != null)
                contractPreparedStatement.close();
            if (connection != null)
                connection.close();

        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
