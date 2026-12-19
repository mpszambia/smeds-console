<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="org.joda.time.Duration" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    // define variables from incoming columnValuesArray
    Long satelliteId = Long.valueOf(request.getParameter("satelliteId"));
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
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String prcnQuery =
                " select prcnId,bclId, prcnNumber, prcnStatus,ba.accountNumber, p.productName, qtyReceived,cropValue, l.locationName, b.NRC, concat(b.firstName,' ',b.lastName) as beneficiaryName, pr.creationTime " +
                        " from produce_receipts pr, commodities p, locations l, beneficiaries b, beneficiary_mpower_accounts ba " +
                        " where p.commodityId = pr.commodityId " +
                        " AND pr.deliveredTo = l.locationId " +
                        " AND b.beneficiaryId = ba.beneficiaryId " +
                        " AND l.locationId = " + satelliteId +
                        " AND pr.deliveredBy = b.beneficiaryId " +
                        " AND pr.bclId < 1 ";
        String userConstraint = "";
        prcnQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = " select count(*) as cnt " +
                " from (" + prcnQuery + ") as tbl ";


        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND prcnNumber like '%" + fieldValue + "%' ";
            prcnQuery += fieldConstraint;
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
        prcnQuery += " ORDER BY prcnId ASC  ";
        //and limit statements
        prcnQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(prcnQuery);
        boolean selected = true;
        long prcnId, qty, bclId;
        double cropValue = 0;
        int number = Integer.parseInt(posStart) + 1;
        String prcnNumber, productName, locationName, nrc, beneficiaryName, accountNumber;
        DateTime receiptDate;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String img = null;
        Duration age = null;
        Timestamp now = new Timestamp(System.currentTimeMillis());
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            prcnId = resultSet.getLong("prcnId");
            bclId = resultSet.getLong("bclId");
            qty = resultSet.getLong("qtyReceived");
            cropValue = resultSet.getDouble("cropValue");
            productName = resultSet.getString("productName");
            accountNumber = resultSet.getString("accountNumber");
            locationName = resultSet.getString("locationName");
            nrc = resultSet.getString("NRC");
            beneficiaryName = resultSet.getString("beneficiaryName");
            prcnNumber = resultSet.getString("prcnNumber");
            receiptDate = new DateTime(resultSet.getTimestamp("creationTime"));
            age = new Duration(receiptDate.getMillis(), now.getTime());
            if (bclId > 0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + prcnId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(StringCaseTag.title(locationName)) + " Satellite");
            out.println("</cell>");
            out.println("<cell>");
            out.println(prcnNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(qty);
            out.println("</cell>");
            out.println("<cell>");
            out.println("K" + CurrencyFormatter.format(cropValue));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(beneficiaryName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");
            out.println("<cell>");
            out.println(accountNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(receiptDate.toDate()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(age.getStandardDays());
            out.println("</cell>");
            out.println("<cell>0</cell>");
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
