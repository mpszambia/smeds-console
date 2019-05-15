<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.mps.util.enumerations.Gender" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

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
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/YYYY HH:mm");
        String farmerAssetsQuery = "";
        int checked = 0;
            checked = 1;
            farmerAssetsQuery = "SELECT b.nrc,b.lastName,b.firstName, b.gender, d.districtName, pfa.assetId, pfa.assetReference, pfa.units, pfa.`creationTime`  " +
                    " FROM production_assets pfa " +
                    " LEFT JOIN districts d ON  pfa.districtId = d.districtId  "+
                    " LEFT JOIN production_assets pa ON pfa.`assetId` = pa.`assetId` " +
                    " LEFT JOIN beneficiaries b ON b.`beneficiaryId` = pfa.`farmerId` ";




        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE (NRC like '%" + fieldValue + "%' OR firstName like '%"+fieldValue+"%' OR lastName like '%"+fieldValue+"%' )";
            farmerAssetsQuery += fieldConstraint;
        }

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+farmerAssetsQuery+") as tbl ";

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
        farmerAssetsQuery += " ORDER BY creationTime DESC  ";
        //and limit statements
        statement = connection.createStatement();
        resultSet = statement.executeQuery(farmerAssetsQuery);
        long id;
         double units;
        String assetName,lastName, firstName, nrc, phoneNumber, districtName, gender,creationTime;
        String contextPath = application.getContextPath();
        Boolean hasBankAccount = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            id = resultSet.getLong("assetId");
            units = resultSet.getDouble("units");
            lastName = resultSet.getString("lastName");
            firstName = resultSet.getString("firstName");
            assetName = resultSet.getString("assetReference");
            gender = resultSet.getString("gender");
            nrc = resultSet.getString("nrc");
            districtName = resultSet.getString("districtName");
            if(districtName==null){
                districtName = "-";
            }
            creationTime = dateFormat.format(resultSet.getTimestamp("creationTime"));
            if(nrc==null||nrc.length()<1){
                nrc = "-";
            }
            if(gender==null||gender.length()<1){
                gender = "Unknown";
            }else{
                gender = Gender.resolve(gender).toString();
            }

            String fullName =  firstName +" "+lastName;
            out.println("<row id='" + id + "'>");

            out.println("<cell>");
            out.println(fullName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");

            out.println("<cell>");
            out.println(assetName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(units);
            out.println("</cell>");

            out.println("<cell>");
            out.println(0);
            out.println("</cell>");

            out.println("<cell>");
            out.println(districtName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(creationTime);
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
