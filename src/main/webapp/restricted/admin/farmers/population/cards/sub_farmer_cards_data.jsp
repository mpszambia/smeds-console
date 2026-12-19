<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Beneficiary" %>
<%@ page import="com.ads.agropay.persistence.views.enums.BiometricStorageType" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    // Get beneficiaryId from parameter or session
    String farmerIdParam = request.getParameter("farmerId");
    Long beneficiaryId = null;

    if (farmerIdParam != null && !farmerIdParam.isEmpty()) {
        beneficiaryId = Long.valueOf(farmerIdParam);
    } else {
        Beneficiary beneficiary = (Beneficiary) session.getAttribute(Beneficiary.class.getName());
        if (beneficiary != null) {
            beneficiaryId = beneficiary.getBeneficiaryId();
        }
    }
    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, YYYY HH:mm:ss");
        String farmerCardsQuery = "";
        farmerCardsQuery = " SELECT CONCAT(b.`firstName`,' ',b.`lastName`) as names," +
                " b.nrc,bc.`cardId`, bc.`cardNumber`,bc.`districtId`, LENGTH(bc.`userMetaFile`) AS personal , LENGTH(bc.`financialFile`) as financial," +
                " IFNULL(d.`districtName`,'-') as districtName," +
                " bc.`issued`, bc.`storageType`,bc.`active`,bc.valid, bc.`creationTime`" +
                " FROM beneficiary_cards bc " +
                " LEFT JOIN beneficiaries b " +
                " ON bc.`beneficiaryId` = b.`beneficiaryId` " +
                " LEFT JOIN districts d " +
                " ON d.`districtId` = bc.`districtId` " +
                " WHERE bc.beneficiaryId =  "+beneficiaryId;

        String userConstraint = "";
        farmerCardsQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM (" + farmerCardsQuery + ") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND (cardNumber like '%" + fieldValue + "%' OR lastName like '%"+fieldValue+"%') ";
            farmerCardsQuery += fieldConstraint;
            sqlCount += fieldConstraint;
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
        farmerCardsQuery += " ORDER BY financial DESC  ";
        //and limit statements
        farmerCardsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(farmerCardsQuery);
        long cardId;
        int check,financialData = 0;
        String cardNumber,  districtName = "0",  cardType = "-";
        int financial = 0;
        int personal = 0;
        BiometricStorageType storageType = null;
        boolean active = false;
        boolean valid = false;
        Timestamp creationTime = null;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            cardId = resultSet.getLong("cardId");
            cardNumber = resultSet.getString("cardNumber");
            storageType = BiometricStorageType.resolve(resultSet.getString("storageType"));
            personal = resultSet.getInt("personal");
            financial = resultSet.getInt("financial");
            districtName = resultSet.getString("districtName");
            creationTime = resultSet.getTimestamp("creationTime");
            active = resultSet.getBoolean("active");
            valid = resultSet.getBoolean("valid");
            check = valid?1:0;
            if(active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            }else{
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/orange.gif";
            }

            out.println("<row id='" + cardId+"'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(cardNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(districtName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(storageType.getCardDescription());
            out.println("</cell>");
            out.println("<cell>");
            out.println(personal);
            out.println("</cell>");
            out.println("<cell>");
            out.println(financial);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(creationTime));
            out.println("</cell>");
            out.println("<cell>");
            out.println(active?"Yes":"No");
            out.println("</cell>");
            out.println("<cell>"+check+"</cell>");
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
