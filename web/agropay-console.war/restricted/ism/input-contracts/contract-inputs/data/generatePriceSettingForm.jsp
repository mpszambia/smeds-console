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
    long inputId = Long.parseLong(request.getParameter("inputId"));

    Statement statement = null;
    ResultSet resultSet = null;
    String inputsQuery = "select inp.inputName,ic.catalogPrice  from inputs_catalog ic, inputs inp where inp.inputId = ic.inputId and inp.inputId =  "+inputId;
    try{
        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(inputsQuery);

        while(resultSet.next()) {
            String inputName = resultSet.getString("inputName");
            String catalogPrice = resultSet.getString("catalogPrice");
            out.println("<items>");
            out.println("<item type=\"settings\"  inputWidth=\"60\"  position=\"label-left\" labelWidth=\"150\" />");
            out.println("<item type=\"label\"  label=\"Input\"/>");
            out.println("<item type=\"label\"  label=\""+inputName+"\"  name=\"name\"    offsetLeft=\"15\" />");
            out.println("<item type=\"label\"  label=\"Catalog Price K"+catalogPrice+"\"   name=\"catalogPrice\"    offsetLeft=\"15\" />");
            out.println("<item type=\"input\"  label=\"Location Price\"   name=\"locationPrice\"  offsetLeft=\"15\" />");
            /*End location setup*/
            out.write("</items>");
        }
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
