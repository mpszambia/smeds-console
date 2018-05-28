<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%

    // set content type and xml tag
    response.setContentType("text/xml");
    response.addHeader("Expires","-1");
    response.addHeader("Pragma", "no-cache");
    Connection connection = DatabaseConnector.getConnection();
    // define variables from incoming values

    Statement statement = null;
    ResultSet resultSet = null;
    String organizationsQuery = "select o.organizationId, o.organizationName from organizations o where o.active = true ";
    try{
        organizationsQuery = organizationsQuery +" order by organizationName";
        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(organizationsQuery);

        String organizationName = "";
        String organizationId = "";

        out.println("<items>");
        out.println("<item type=\"settings\"  inputWidth=\"220\"  position=\"label-left\" labelWidth=\"70\" />");
        out.println("<item type=\"label\"  label=\"Personal\"/>");
        out.println("<item type=\"input\"  label=\"First Name\"  name=\"fname\"    offsetLeft=\"15\" />");
        out.println("<item type=\"input\"  label=\"Last Name\"   name=\"lname\"    offsetLeft=\"15\" />");
        out.println("<item type=\"input\"  label=\"Mobile\"   name=\"cellphone\"    offsetLeft=\"15\" />");
        out.println("<item type=\"input\"  label=\"Email\"   name=\"email\"    offsetLeft=\"15\" />");
        /*Organizations next*/
        out.println("<item type=\"label\"  label=\"Organization\"/>");
        out.println("<item type=\"combo\" label=\"Organization\" name=\"organizations\"  offsetLeft=\"15\" inputWidth=\"360\" >");
        out.println("<option text=\"---Select Organization---\" value=\"-1\" selected=\"true\" />");
        while (resultSet.next()) {
            organizationName = resultSet.getString("organizationName");
            organizationId =  resultSet.getString("organizationId");
            out.println("<option text=\""+organizationName+"\" value=\""+organizationId+"\" />");
        }
        out.write("</item>");
        /*End organization setup*/
        /*Now start location setup*/
        out.println("<item type=\"combo\" label=\"Location\" name=\"locations\"  offsetLeft=\"15\" inputWidth=\"360\" >");
        out.write("</item>");
        /*End location setup*/
        /*New column*/
        out.println("<item type=\"newcolumn\" />");
        /*Start the modules here*/
        out.println("<item type=\"fieldset\" name=\"admin\" inputWidth=\"250\" label=\"Administration\">");
        out.println("<item type=\"checkbox\" name=\"type\" labelWidth=\"auto\" position=\"label-right\" checked=\"true\" label=\"Administration Module\" >");
        out.println("<item type=\"checkbox\" checked=\"true\" position=\"label-right\" labelWidth=\"auto\" label=\"Home\"/>");
        out.println("</item>");
        out.println("</item>");

        out.println("<item type=\"newcolumn\" />");
        out.println("<item type=\"fieldset\" name=\"ism\" inputWidth=\"250\" label=\"Input Management\">");
        out.println("<item type=\"checkbox\" name=\"type\" labelWidth=\"auto\" position=\"label-right\" checked=\"true\" label=\"Input Management Module\" >");
        out.println("<item type=\"checkbox\" checked=\"true\" position=\"label-right\" labelWidth=\"auto\" label=\"Home\"/>");
        out.println("</item>");
        out.println("</item>");

        out.println("<item type=\"newcolumn\" />");
        out.println("<item type=\"fieldset\" name=\"ctm\" inputWidth=\"250\" label=\"Commodity Management\">");
        out.println("<item type=\"checkbox\" name=\"type\" labelWidth=\"auto\" position=\"label-right\" checked=\"true\" label=\"Commodity Management Module\" >");
        out.println("<item type=\"checkbox\" checked=\"true\" position=\"label-right\" labelWidth=\"auto\" label=\"Home\"/>");
        out.println("</item>");
        out.println("</item>");

        out.println("<item type=\"newcolumn\" />");
        out.println("<item type=\"fieldset\" name=\"csm\" inputWidth=\"250\" label=\"Credit Management\">");
        out.println("<item type=\"checkbox\" name=\"type\" labelWidth=\"auto\" position=\"label-right\" checked=\"true\" label=\"Credit Management Module\" >");
        out.println("<item type=\"checkbox\" checked=\"true\" position=\"label-right\" labelWidth=\"auto\" label=\"Home\"/>");
        out.println("</item>");
        out.println("</item>");

        out.println("<item type=\"newcolumn\" />");
        out.println("<item type=\"fieldset\" name=\"smm\" inputWidth=\"250\" label=\"Scheme Management\">");
        out.println("<item type=\"checkbox\" name=\"type\" labelWidth=\"auto\" position=\"label-right\" checked=\"true\" label=\"Scheme Management Module\" >");
        out.println("<item type=\"checkbox\" checked=\"true\" position=\"label-right\" labelWidth=\"auto\" label=\"Home\"/>");
        out.println("</item>");
        out.println("</item>");
       
        out.write("</items>");
    }catch(Exception ex){
        ex.printStackTrace();

    }finally{

        try {
            if(resultSet!=null)
                resultSet.close();
            if(statement!=null)
                statement.close();
            if(connection!=null)
                connection.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>
