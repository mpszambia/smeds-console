<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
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

    String groupId = request.getParameter("groupId");
    String meetingId = request.getParameter("meetingId");
    System.out.println("boos"+groupId+"|"+meetingId);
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
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/YYYY");
        String saccoGroupQuery = "";
        saccoGroupQuery = "SELECT CONCAT(b.firstName,' ',b.lastName) AS fullName,b.NRC,st.attendanceId,sm.beneficiaryId,sms.creationTime, sms.endTime " +
        "FROM sacco_members sm ,beneficiaries b " +
        "LEFT JOIN sacco_attendance st ON  st.beneficiaryId = b.beneficiaryId " +
        "LEFT JOIN sacco_meetings sms ON  sms.meetingId = st.meetingId " +
        "WHERE st.meetingId = "+meetingId+" AND sm.groupId = "+groupId;




        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+ saccoGroupQuery +") as tbl ";



        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }

        //and limit statements
        statement = connection.createStatement();
        resultSet = statement.executeQuery(saccoGroupQuery);

        String attendanceId,fullName,nrcNumber,endTime,creationTime;
        String contextPath = application.getContextPath();
        boolean active = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");

        while (resultSet.next()) {


            attendanceId = resultSet.getString("attendanceId");
            fullName = resultSet.getString("fullName");
            nrcNumber = resultSet.getString("NRC");
            creationTime = dateFormat.format(resultSet.getDate("creationTime"));
            endTime = dateFormat.format(resultSet.getDate("endTime"));



            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + attendanceId + "'>");

            out.println("<cell>");
            out.println(img);
            out.println("</cell>");

            out.println("<cell>");
            out.println(fullName);
            out.println("</cell>");


            out.println("<cell>");
            out.println(nrcNumber);
            out.println("</cell>");



            out.println("<cell>");
            out.println(creationTime);
            out.println("</cell>");


            out.println("<cell>");
            out.println(endTime);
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
