<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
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
    PreparedStatement preparedStatement = null;
    ResultSet resultSet = null;
    ResultSet preparedResultSet = null;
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
        String farmerDistrictsQuery = "";
        int checked = 0;
        checked = 1;
        farmerDistrictsQuery = "SELECT d.districtName, d.districtId, t.townName, COUNT(b.beneficiaryId) AS farmers " +
                " FROM districts d " +
                " LEFT JOIN towns t ON t.districtId = d.districtId " +
                " LEFT JOIN beneficiaries b ON b.town = t.townId " +
                " GROUP BY districtName ";

        String schemeFarmersQuery = "SELECT COUNT(sf.`farmerId`) AS schemeFarmers, sch.`schemeName`, t.`townName` , d.`districtName` " +
                " FROM scheme_farmers sf " +
                " LEFT JOIN beneficiaries bf ON bf.`beneficiaryId` = sf.`farmerId` " +
                " LEFT JOIN towns t ON bf.`town` = t.townId  " +
                " LEFT JOIN districts d ON t.districtId = d.districtId   " +
                " LEFT JOIN schemes sch ON sch.`schemeId` = sf.`schemeId` " +
                " WHERE sch.`schemeId` =  ? " +
                " AND d.`districtId` = ?" +
                " GROUP BY schemeName,townName,districtName ";

        preparedStatement = connection.prepareStatement(schemeFarmersQuery);

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND (NRC like '%" + fieldValue + "%' OR firstName like '%"+fieldValue+"%' OR lastName like '%"+fieldValue+"%' )";
            farmerDistrictsQuery += fieldConstraint;
        }

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+farmerDistrictsQuery+") as tbl ";

        System.out.println("farmerDistrictsQuery ==> " + farmerDistrictsQuery);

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
        farmerDistrictsQuery += " ORDER BY districtName ASC  ";
        //and limit statements
        statement = connection.createStatement();
        resultSet = statement.executeQuery(farmerDistrictsQuery);
        long districtId,farmers;
        String districtName, townName, nrc, phoneNumber, town, gender,creationTime;
        String contextPath = application.getContextPath();
        Boolean hasBankAccount = false;
        String img = null;
        int add = 0;
        int schemeFarmers = 0;
        preparedStatement.setLong(1,schemeId);
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            districtId = resultSet.getLong("districtId");
            farmers = resultSet.getLong("farmers");
            districtName = resultSet.getString("districtName");
            townName = resultSet.getString("townName");
            schemeFarmers = 0;
            preparedStatement.setLong(2,districtId);
            preparedResultSet = preparedStatement.executeQuery();
            if (preparedResultSet != null) {
                while (preparedResultSet.next()) {
                    schemeFarmers = preparedResultSet.getInt("schemeFarmers");
                }
            }
            if (schemeFarmers > 0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + districtId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(townName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(districtName);
            out.println("</cell>");
            out.println("<cell>" + farmers + "</cell>");
            out.println("<cell>" + schemeFarmers + "</cell>");
            out.println("<cell>" + add + "</cell>");
            out.println("</row>");
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null)
                resultSet.close();
            if (preparedResultSet != null)
                preparedResultSet.close();
            if (statement != null)
                statement.close();
            if (preparedStatement != null)
                preparedStatement.close();
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
