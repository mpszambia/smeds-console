<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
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

    Boolean issued = Boolean.valueOf(request.getParameter("issued"));
    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, YYYY");
        String farmerCardsQuery = "";
        if(issued) {
            farmerCardsQuery = " SELECT CONCAT(b.`firstName`,' ',b.`lastName`) as names,b.nrc,bc.`cardId`, bc.`cardNumber`,bc.`districtId`,IFNULL(d.`districtName`,'-') as districtName,bc.`issued`, bc.`storageType`,bc.`active`,bc.`creationTime`" +
                    " FROM beneficiary_cards bc " +
                    " LEFT JOIN beneficiaries b " +
                    " ON bc.`beneficiaryId` = b.`beneficiaryId` " +
                    " LEFT JOIN districts d " +
                    " ON d.`districtId` = bc.`districtId` " +
                    " WHERE bc.issued = TRUE ";
        }else{
            farmerCardsQuery = " SELECT bc.`cardId`, bc.`cardNumber`,bc.`districtId`,IFNULL(d.`districtName`,'-') as districtName,bc.`issued`, bc.`storageType`,bc.`active`,bc.`creationTime`" +
                    " FROM beneficiary_cards bc " +
                    " LEFT JOIN districts d " +
                    " ON d.`districtId` = bc.`districtId` " +
                    " WHERE bc.issued = FALSE ";
        }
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
        farmerCardsQuery += " ORDER BY cardNumber,districtName ASC  ";
        //and limit statements
        farmerCardsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(farmerCardsQuery);
        long cardId;
        String cardNumber,  districtName = "0", nrc = "-", names = "-", cardType = "-";
        BiometricStorageType storageType = null;
        boolean active = false;
        Timestamp creationTime = null;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            cardId = resultSet.getLong("cardId");
            cardNumber = resultSet.getString("cardNumber");
            storageType = BiometricStorageType.resolve(resultSet.getString("storageType"));
            if(issued) {
                names = resultSet.getString("names");
                nrc = resultSet.getString("nrc");
            }
            districtName = resultSet.getString("districtName");
            creationTime = resultSet.getTimestamp("creationTime");
            active = resultSet.getBoolean("active");
            if (issued) {
                if(active) {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                }else{
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/orange.gif";
                }
            } else {
                if(active) {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/orange.gif";
                }else{
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                }
            }
            out.println("<row id='" + cardId + "@"+issued+"'>");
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
            if(issued) {
                out.println("<cell>");
                out.println(names);
                out.println("</cell>");
                out.println("<cell>");
                out.println(nrc);
                out.println("</cell>");
            }

            out.println("<cell>");
            out.println(dateFormat.format(creationTime));
            out.println("</cell>");
            out.println("<cell>");
            out.println(active?"Yes":"No");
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


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
