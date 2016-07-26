<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.LocationType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationServiceType" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.sql.*" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    Statement statement = null;
    PreparedStatement prcnCountPreparedStatement = null;
    PreparedStatement serviceLinkPreparedStatement = null;
    ResultSet resultSet = null, countsResultSet = null;
    Long branchId = Long.valueOf(request.getParameter("branchId"));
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
        String districtQuery = "SELECT l.*,d.districtName  FROM locations l , towns t, districts d  " +
                " WHERE l.townId = t.townId  " +
                " AND t.districtId = d.districtId  " +
                " AND d.districtId = (SELECT d.districtId FROM locations l, towns t, districts d " +
                " WHERE l.townId = t.townId " +
                " AND t.districtId = d.districtId " +
                " AND l.locationId = "+branchId+") " +
                " AND l.locationType = '"+ LocationType.SATELLITE_DEPOT+"'";
        String userConstraint = "";
        districtQuery += userConstraint;


        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT count(l.locationId) as cnt  FROM locations l , towns t, districts d  " +
                " WHERE l.townId = t.townId  " +
                " AND t.districtId = d.districtId  " +
                " AND d.districtId = (SELECT d.districtId FROM locations l, towns t, districts d " +
                " WHERE l.townId = t.townId " +
                " AND t.districtId = d.districtId " +
                " AND l.locationId = "+branchId+") " +
                " AND l.locationType = '"+ LocationType.SATELLITE_DEPOT+"'";
        // if this is the first query - get total number of records in the query result

        String prcnCountQuery = "SELECT COUNT(*) as prcnCount, sum(pr.cropValue) as prcnValue " +
                " FROM produce_receipts pr " +
                " WHERE pr.bclId < 0 " +
                " AND pr.deliveredTo = ? ";

        prcnCountPreparedStatement = connection.prepareStatement(prcnCountQuery);

        /*query for a service link with the bank for this satellite*/
        String serviceLinkQuery = "SELECT COUNT(*) AS serviceLinkCnt FROM business_links sl " +
                " WHERE sl.providerId = (SELECT parentBankId FROM bank_branches bb " +
                " WHERE bb.branchId = ?) " +
                " AND sl.recipientId = ? " +
                " AND sl.OrganizationServiceType = ? ";
        serviceLinkPreparedStatement = connection.prepareStatement(serviceLinkQuery);

        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }
        //add order by
        districtQuery += " ORDER BY locationName ASC  ";
        //and limit statements
        districtQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        System.out.println("districtQuery = " + districtQuery);
        resultSet = statement.executeQuery(districtQuery);
        int number = Integer.parseInt(posStart)+1;
        int prcnCount = 0;
        int prcnValue = 0;
        int serviceLinkCount = 0;
        String satelliteName;
        long satelliteId = 0;
        String contextPath = application.getContextPath();
        Boolean active = true;
        int checkBoxValue = 0;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            satelliteId = resultSet.getLong("locationId");
            satelliteName = resultSet.getString("locationName");
            /*get the prcn details*/
            prcnCountPreparedStatement.setLong(1,satelliteId);
            countsResultSet = prcnCountPreparedStatement.executeQuery();
            while(countsResultSet.next()){
                prcnCount = countsResultSet.getInt("prcnCount");
                prcnValue = countsResultSet.getInt("prcnValue");
            }
            /*get the service link details*/
            serviceLinkPreparedStatement.setLong(1,branchId);
            serviceLinkPreparedStatement.setLong(2, satelliteId);
            serviceLinkPreparedStatement.setString(3, OrganizationServiceType.FINANCIAL.getType());
            countsResultSet = serviceLinkPreparedStatement.executeQuery();
            while(countsResultSet.next()){
                serviceLinkCount = countsResultSet.getInt("serviceLinkCnt");
            }

            if (serviceLinkCount > 0) {
                checkBoxValue = 1;
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                checkBoxValue = 0;
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + satelliteId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringCaseTag.title(satelliteName) +" Satellite");
            out.println("</cell>");
            out.println("<cell>");
            out.println(prcnCount);
            out.println("</cell>");
            out.println("<cell>");
            out.println("K"+ CurrencyFormatter.format(prcnValue));
            out.println("</cell>");
            out.println("<cell>"+checkBoxValue+"</cell>");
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
            if (prcnCountPreparedStatement != null)
                prcnCountPreparedStatement.close();
            if (connection != null)
                connection.close();

        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
