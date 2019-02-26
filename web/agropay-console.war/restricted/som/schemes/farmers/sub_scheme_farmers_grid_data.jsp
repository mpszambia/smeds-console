<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="com.mps.util.enumerations.Gender" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());

    Double schemeCreditAmount = scheme.getCreditAmount();
    Double creditedAmount = 0D;

    Connection connection = null;
    Statement statement = null;
    PreparedStatement preparedStatement = null;
    ResultSet resultSet = null;
    ResultSet creditResultSet = null;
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
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, YYYY");
        String farmersQuery = "";
        String creditQuery = "";

        farmersQuery = "SELECT sum(rt.transactionTotal) as expenditure, sf.creationTime as regDate,l.locationName, b.beneficiaryId, firstName,b.bankAccountReferenceId, lastName,b.gender, NRC,  t.townName AS town, b.active,sf.creationTime "+
                " FROM beneficiaries b "+
                " LEFT JOIN towns t ON t.townId = b.town "+
                " LEFT JOIN locations l ON l.locationId = b.registrationLocationId " +
                " LEFT JOIN retail_transactions rt ON rt.payeeId = b.beneficiaryId " +
                " LEFT JOIN scheme_farmers sf ON sf.farmerId = b.beneficiaryId "+
                " WHERE sf.schemeId = "+schemeId;

        creditQuery = "SELECT SUM(cc.`amount`) as credits " +
                " FROM card_credits cc " +
                " WHERE cc.`beneficiaryId` = ? ";
                //" AND cc.`disbursed` = TRUE ";


        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND (NRC like '%" + fieldValue + "%' OR firstName like '%"+fieldValue+"%' OR lastName like '%"+fieldValue+"%' )";
            farmersQuery += fieldConstraint;
        }

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+farmersQuery+") as tbl ";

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
        farmersQuery += " GROUP BY nrc  ";
        farmersQuery += " ORDER BY town,lastName ASC  ";
        //and limit statements
        statement = connection.createStatement();
        preparedStatement = connection.prepareStatement(creditQuery);


        resultSet = statement.executeQuery(farmersQuery);

        long beneficiaryId,bankAccountReferenceId;
        String lastName, firstName, nrc,locationName, phoneNumber, town, gender,creationTime;
        String contextPath = application.getContextPath();
        Double expenditure = 0d;
        Boolean hasBankAccount = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            beneficiaryId = resultSet.getLong("beneficiaryId");

            preparedStatement.setLong(1,beneficiaryId);
            creditResultSet = preparedStatement.executeQuery();
            while(creditResultSet.next()){
                creditedAmount = creditResultSet.getDouble("credits");
            }
            bankAccountReferenceId = resultSet.getLong("bankAccountReferenceId");
            lastName = resultSet.getString("lastName");
            firstName = resultSet.getString("firstName");
            gender = resultSet.getString("gender");
            nrc = resultSet.getString("nrc");
            town = resultSet.getString("town");
            expenditure = resultSet.getDouble("expenditure");
            if(expenditure > schemeCreditAmount){
                expenditure = schemeCreditAmount;
            }
            locationName = resultSet.getString("locationName");
            creationTime = dateFormat.format(resultSet.getDate("regDate"));
            if(nrc==null||nrc.length()<1){
                nrc = "-";
            }
            if(gender==null||gender.length()<1){
                gender = "Unknown";
            }else{
                gender = Gender.resolve(gender).toString();
            }

            if (expenditure==0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/orange.gif";
            } else if(creditedAmount==0){
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            }
            String fullName =  firstName +" "+lastName;
            out.println("<row id='" + beneficiaryId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(fullName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(gender);
            out.println("</cell>");
            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");
            out.println("<cell>");
            out.println(town);
            out.println("</cell>");
            out.println("<cell>" + creationTime + "</cell>");
            out.println("<cell>" + CurrencyFormatter.format(creditedAmount,true)+ "</cell>");
            out.println("<cell>" + CurrencyFormatter.format(expenditure,true)+ "</cell>");
            out.println("<cell>" + CurrencyFormatter.format((schemeCreditAmount - expenditure),true)  + "</cell>");
            out.println("</row>");
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (creditResultSet != null)
                creditResultSet.close();
            if (preparedStatement != null)
                preparedStatement.close();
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
