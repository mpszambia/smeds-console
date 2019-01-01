<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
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
    User user = (User) session.getAttribute(User.SessionAttributeName);
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    Connection connection = null;
    Statement statement = null;
    PreparedStatement districtPreparedStatement = null;
    ResultSet resultSet = null;
    ResultSet countResultSet = null;
    Long schemeId = scheme.getSchemeId();

    // define variables from incoming columnValuesArray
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
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/YYY HH:mm");
        String contributionsQuery = "";
        int checked = 0;
        checked = 1;
     /*   contributionsQuery = "SELECT DISTINCT(slc.terminalIMEI),s.schemeName,slc.`locationId`,l.`townId`, l.`locationName`, COUNT(slc.`contributionId`) AS submissions, SUM(slc.amount) as amount " +
                " FROM scheme_loan_contributions slc " +
                " LEFT JOIN terminals t ON t.`imei` = slc.`terminalIMEI`  " +
                " LEFT JOIN schemes s ON s.`schemeId` = slc.`schemeId`  " +
                " LEFT JOIN locations l ON l.`locationId` = t.`locationId` ";*/

        contributionsQuery = "SELECT DISTINCT(sl.`locationId`),s.schemeName, IFNULL(slc.`terminalIMEI`,'-') AS terminalIMEI, l.`locationName`,l.`townId`,COUNT(slc.`contributionId`) AS submissions, IFNULL(SUM(slc.amount),0) AS amount  " +
                " FROM scheme_locations sl " +
                " LEFT JOIN scheme_loan_contributions slc ON sl.`locationId` = slc.`locationId` " +
                " LEFT JOIN locations l ON l.`locationId` = sl.`locationId` " +
                " LEFT JOIN schemes s ON s.`schemeId` = sl.`schemeId`  " +
                " LEFT JOIN terminals t ON t.`imei` = slc.`terminalIMEI` " +
                " WHERE sl.`schemeId` =  " +schemeId+
                " AND l.parentOrganizationId = "+user.getOrganizationId()+
                " AND l.`active` = TRUE ";


        String districtCountQuery = " SELECT COUNT(sf.`farmerId`) AS targets " +
                " FROM beneficiaries b, scheme_farmers sf " +
                " WHERE b.`beneficiaryId` = sf.`farmerId` " +
                " AND sf.`schemeId` = ? " +
                " AND b.`town` = ? ";




        String fieldValue = request.getParameter("searchValue");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND ( l.locationName like '%"+fieldValue+"%' OR slc.terminalIMEI like '%" + fieldValue + "%' )";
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
        contributionsQuery +=   " GROUP BY locationName ";
        //and limit statements
        statement = connection.createStatement();
        resultSet = statement.executeQuery(contributionsQuery);
        districtPreparedStatement = connection.prepareStatement(districtCountQuery);
        long locationId,farmers,townId;
        String names, townName,schemeName, nrc, depositReference, imei,town, creationTime,locationName,lastName,terminalIMEI;
        String contextPath = application.getContextPath();
        Boolean remitted = false;
        int submissions = 0;
        double amount = 0;
        DepositStatus depositStatus = null;
        int farmerCount = 0;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            locationId = resultSet.getLong("locationId");
            townId = resultSet.getLong("townId");
            submissions = resultSet.getInt("submissions");
            amount = resultSet.getDouble("amount");
            locationName = resultSet.getString("locationName");
            schemeName = resultSet.getString("schemeName");
            terminalIMEI = resultSet.getString("terminalIMEI");

            districtPreparedStatement.setLong(1,schemeId);
            districtPreparedStatement.setLong(2,townId);
            countResultSet = districtPreparedStatement.executeQuery();
            while(countResultSet.next()){
                farmerCount = countResultSet.getInt("targets");
            }

            if(farmerCount > 0) {
                out.println("<row id='" + locationId + "'>");
                out.println("<cell>");
                out.println(schemeName);
                out.println("</cell>");
                out.println("<cell>");
                out.println(terminalIMEI);
                out.println("</cell>");
                out.println("<cell>");
                out.println(locationName);
                out.println("</cell>");
                out.println("<cell>");
                out.println(farmerCount);
                out.println("</cell>");
                out.println("<cell>");
                out.println(submissions);
                out.println("</cell>");
                out.println("<cell>");
                out.println(amount);
                out.println("</cell>");
                out.println("<cell>");
                out.println("-");
                out.println("</cell>");
                out.println("</row>");
                System.out.println("sub_scheme_collection_centers_grid_data.jsp==>locationId = " + locationId);
            }
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null)
                resultSet.close();
            if(countResultSet!=null){
                countResultSet.close();
            }
            if (statement != null)
                statement.close();
            if(districtPreparedStatement!=null){
                districtPreparedStatement.close();
            }
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
