<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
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
    Long productId = Long.valueOf(request.getParameter("productId"));
    if (count == null) {
        count = "100";
    }

    String deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM yyyy, HH:mm");
        String allocationDisbursementsQuery = "SELECT sia.*,inp.uom, inp.inputName, b.firstName, b.lastName, b.NRC, t.townName, d.districtName " +
                " FROM scheme_input_allocations sia, inputs inp, beneficiaries b, towns t, districts d " +
                " WHERE inp.inputId =  sia.inputId " +
                " AND t.townId = b.town " +
                " AND b.beneficiaryId = sia.farmerId " +
                " AND t.districtId = d.districtId " +
                " AND sia.inputId =  "+ productId;

        String collectedQtyQuery = "SELECT SUM(sid.disburseQty) AS collectedQty, MAX(sid.creationTime) AS lastCollectionDate, l.locationName " +
                " FROM scheme_input_disbursements sid, locations l " +
                " WHERE l.locationId = sid.disbursedAt " +
                " AND sid.inputAllocationId = ?" ;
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
        allocationDisbursementsQuery += " ORDER BY inputName ASC  ";
        //and limit statements
        allocationDisbursementsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        preparedStatement = connection.prepareStatement(collectedQtyQuery);
        resultSet = statement.executeQuery(allocationDisbursementsQuery);

        long id, qtyCollected,allocationQty;
        String lastName, inputName, satellite,districtName,uom, nrc,locationName, buyer,firstName,lastCollectionDate;
        Timestamp allocationDate;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            qtyCollected = 0;
            lastCollectionDate = "-";
            locationName = "-";
            id = resultSet.getLong("id");
            allocationQty = resultSet.getInt("allocationQty");
            uom = resultSet.getString("uom");
            inputName = resultSet.getString("inputName");
            satellite = resultSet.getString("townName");
            districtName = resultSet.getString("districtName");
            nrc = resultSet.getString("NRC");
            firstName = resultSet.getString("firstName");
            lastName = resultSet.getString("lastName");
            allocationDate = resultSet.getTimestamp("creationTime");
            /*run the collected query*/

            preparedStatement.setLong(1,id);
            collectedResultSet = preparedStatement.executeQuery();
            while(collectedResultSet.next()){
                qtyCollected = collectedResultSet.getInt("collectedQty");
                Timestamp temp = collectedResultSet.getTimestamp("lastCollectionDate");
                if(temp!=null){
                    lastCollectionDate = dateFormat.format(temp);
                    locationName = collectedResultSet.getString("locationName");
                }
            }
            preparedStatement.clearParameters();
            /*end collected query*/
            if (allocationQty==qtyCollected) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            buyer = firstName+" "+lastName;

            out.println("<row id='" + id + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(buyer);
            out.println("</cell>");
            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(satellite));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(districtName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(inputName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(allocationQty+" "+uom);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(allocationDate));
            out.println("</cell>");
            out.println("<cell>");
            out.println(qtyCollected+" "+uom);
            out.println("</cell>");
            out.println("<cell>");
            out.println(lastCollectionDate);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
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
