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
    String beneficiary_id = request.getParameter("memberId");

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
        saccoGroupQuery = "SELECT CONCAT(sm.first_name,' ',sm.last_name) AS fullName,sm.nrc_number,st.attendance_id,sm.beneficiary_id,sms.creation_time, sms.end_time\n" +
                "FROM sacco_members sm \n" +
                "LEFT JOIN sacco_attendance st ON  st.beneficiary_id = sm.beneficiary_id\n" +
                "LEFT JOIN sacco_meetings sms ON  sms.meeting_id = st.meeting_id\n" +
                "WHERE st.beneficiary_id = "+beneficiary_id+" AND sm.group_id ="+groupId;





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

        String attendance_id,fullName,nrc_number,end_time,creation_time;
        String contextPath = application.getContextPath();
        boolean active = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");

        while (resultSet.next()) {


            attendance_id = resultSet.getString("attendance_id");
            fullName = resultSet.getString("fullName");
            nrc_number = resultSet.getString("nrc_number");
            creation_time = dateFormat.format(resultSet.getDate("creation_time"));
            end_time = dateFormat.format(resultSet.getDate("end_time"));



            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + attendance_id + "'>");

            out.println("<cell>");
            out.println(img);
            out.println("</cell>");

            out.println("<cell>");
            out.println(fullName);
            out.println("</cell>");


            out.println("<cell>");
            out.println(nrc_number);
            out.println("</cell>");



            out.println("<cell>");
            out.println(creation_time);
            out.println("</cell>");


            out.println("<cell>");
            out.println(end_time);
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
