<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.persistence.DatabaseConnector" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    PreparedStatement preparedStatement = null;
    ResultSet resultSet = null;
    ResultSet collectedResultSet = null;

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    String schemeId = request.getParameter("schemeId");
    if (count == null) {
        count = "100";
    }

    String deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM yyyy, HH:mm");
        String allocationDisbursementsQuery = "SELECT sia.*, inp.productName, b.firstName, b.lastName, b.NRC, t.townName, d.districtName " +
                " FROM scheme_input_allocations sia, inputs inp, beneficiaries b, towns t, districts d " +
                " WHERE inp.productId =  sia.productId " +
                " AND t.townId = b.town " +
                " AND b.beneficiaryId = sia.farmerId " +
                " AND t.districtId = d.districtId " +
                " AND sia.schemeId =  "+schemeId;

        String collectedQtyQuery = "SELECT SUM(sid.disburseQty) AS collectedQty " +
                " FROM scheme_input_disbursements sid WHERE " +
                " sid.inputAllocationId = ?" ;
        String userConstraint = "";
        allocationDisbursementsQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt from ("+allocationDisbursementsQuery+") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND prcnNumber like '%" + fieldValue + "%' ";
            allocationDisbursementsQuery += fieldConstraint;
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
        allocationDisbursementsQuery += " ORDER BY productName ASC  ";
        //and limit statements
        allocationDisbursementsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        preparedStatement = connection.prepareStatement(collectedQtyQuery);
        resultSet = statement.executeQuery(allocationDisbursementsQuery);

        long id, qtyCollected,allocationQty;
        int number = Integer.parseInt(posStart)+1;
        String lastName, productName, satellite,districtName, nrc, firstName;
        Timestamp receiptDate;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            qtyCollected = 0;
            id = resultSet.getLong("id");
            allocationQty = resultSet.getInt("allocationQty");
            productName = resultSet.getString("productName");
            satellite = resultSet.getString("townName");
            districtName = resultSet.getString("districtName");
            nrc = resultSet.getString("NRC");
            firstName = resultSet.getString("firstName");
            lastName = resultSet.getString("lastName");
            receiptDate = resultSet.getTimestamp("creationTime");
            /*run the collected query*/
            preparedStatement.setLong(1,id);
            collectedResultSet = preparedStatement.executeQuery();
            while(collectedResultSet.next()){
                qtyCollected = collectedResultSet.getInt("collectedQty");
            }
            if (allocationQty==qtyCollected) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            firstName = firstName+" "+lastName;

            out.println("<row id='" + id + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(firstName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(allocationQty);
            out.println("</cell>");
            out.println("<cell>");
            out.println(qtyCollected);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(satellite));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(districtName));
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
            if(collectedResultSet!=null){
                collectedResultSet.close();
            }
            if (statement != null)
                statement.close();
            if(preparedStatement!=null){
                preparedStatement.close();
            }
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
