<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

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

    String deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy, HH:mm");
        String purchasesQuery =
                "select purchaseId, cnt.contractNumber, IFNULL(b.NRC, '-') as NRC, CONCAT(IFNULL(b.firstName,'-'),' ',IFNULL(b.lastName,'-')) as beneficiaryName," +
                        "  purchaseNumber, purchaseStatus, c.commodityName, qtyReceived, l.locationName,d.districtName," +
                        " cp.creationTime " +
                        " from commodity_purchases cp " +
                        " JOIN commodities c " +
                        " ON c.commodityId = cp.commodityId " +
                        " JOIN locations l " +
                        " ON cp.deliveredTo = l.locationId " +
                        " JOIN contracts cnt " +
                        " ON cnt.contractId = cp.contractId " +
                        " JOIN towns t " +
                        " ON l.townId = t.townId " +
                        " JOIN districts d " +
                        " ON t.districtId = d.districtId " +
                        " LEFT JOIN beneficiaries b ON cp.deliveredBy = b.beneficiaryId ";

        String userConstraint = "";
        purchasesQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt from ("+purchasesQuery+") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND purchaseNumber like '%" + fieldValue + "%' ";
            purchasesQuery += fieldConstraint;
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
        purchasesQuery += " ORDER BY purchaseId DESC  ";
        //and limit statements
        purchasesQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(purchasesQuery);
        long purchaseId, qty;
        int number = Integer.parseInt(posStart)+1;
        String prcnNumber, contractNumber,commodityName, satellite,districtName, nrc, beneficiaryName;
        Timestamp receiptDate;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            purchaseId = resultSet.getLong("purchaseId");
            contractNumber = resultSet.getString("contractNumber");
            qty = resultSet.getLong("qtyReceived");
            commodityName = resultSet.getString("commodityName");
            satellite = resultSet.getString("locationName");
            districtName = resultSet.getString("districtName");
            nrc = resultSet.getString("NRC");
            beneficiaryName = resultSet.getString("beneficiaryName");
            prcnNumber = resultSet.getString("purchaseNumber");
            receiptDate = resultSet.getTimestamp("cp.creationTime");

            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + purchaseId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(prcnNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(contractNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(commodityName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(qty);
            out.println("</cell>");
            out.println("<cell>");
            out.println(satellite);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(districtName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(beneficiaryName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(receiptDate));
            out.println("</cell>");
            out.println("</row>");
            number++;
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
